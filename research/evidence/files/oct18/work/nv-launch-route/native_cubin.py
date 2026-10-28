"""Normal tinygrad NVK compute launch for a single-entry native CUDA cubin.

Pinned to tinygrad ae0d6439cd82fbfd7b6e67a915d134f6b0869b73 (HCQ2 API).
No GPU code is run when importing this module. The optional THROTTLE_SM write
is an ordinary class-CEC0 method on this process's compute queue.

Example (kernel ABI: extern "C" void bench(uint32_t *out, int32_t iters, int32_t blocks)):
  DEV=NVK+NV:CC HCQ_RUNTIME_DEV=CPU:CLANG CC=/path/to/clang \
    PYTHONPATH=/path/to/tinygrad \
    python native_cubin.py bench.cubin bench --output-bytes 8216 --iters 8191 \
      --blocks-arg 1 --grid 1 1 1 --block 128 1 1
Add --throttle 0 or --throttle 1 for explicit context-state trials. Use a new
process for each omitted/0/1 arm. Use the CPU CLANG backend for the host queue
stub; the default LLVM backend failed on LLVM 15's pointer-type handling.
NV's CC selector chooses NVCCRenderer without eager NVRTC initialization;
supplied cubins do not invoke nvcc. The selector is CC, not NVCC, because
tinygrad removes the NV device prefix from the renderer class name.
Native kernels must not assume CUDA's full driver-parameter ABI: this backend
does not populate gridDim.x at constant-buffer offset 0x370. Pass dimensions
explicitly or bake them into the cubin. threadIdx/blockIdx special registers
work independently of that constant-buffer slot.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import statistics

from tinygrad.device import Buffer, BufferSpec, Device
from tinygrad.dtype import AddrSpace, dtypes
from tinygrad.engine.realize import time_call
from tinygrad.helpers import Target
from tinygrad.uop.ops import KernelInfo, Ops, ProgramInfo, UOp

PIN = "ae0d6439cd82fbfd7b6e67a915d134f6b0869b73"


def native_call(cubin: bytes, name: str, args: tuple[UOp, ...], *,
                arch: str = "sm_120", grid=(1, 1, 1), block=(32, 1, 1),
                output_slots=(0,)) -> UOp:
    """Construct a compiled kernel call without compiling or loading GPU code.

    Buffer args are UOp.from_buffer(Buffer(...), dtype). Scalar args should be
    bound, distinctly named UOp.variable values with concrete 32/64-bit dtypes.
    Their order, alignment, and widths must match the cubin kernel ABI exactly.
    grid is a count of CTAs, block is a count of threads per CTA.
    """
    if not cubin.startswith(b"\x7fELF"):
        raise ValueError("Expected a native ELF cubin, not PTX or a fatbin")
    if not name or any(c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_" for c in name):
        raise ValueError("Use an extern-C kernel name containing only ASCII letters, digits, and underscores")
    if not args or args[0].addrspace is AddrSpace.ALU:
        raise ValueError("The first argument must be a GPU buffer (HCQ device selection)")
    for arg in args:
        if arg.addrspace is AddrSpace.ALU and not arg.is_bound_var:
            raise ValueError("Scalar arguments must be bound UOp.variable values")
    params = tuple(arg.param_like(i, name=arg.arg.name if arg.is_variable else None) for i, arg in enumerate(args))
    buffers = tuple(i for i, p in enumerate(params) if p.addrspace is not AddrSpace.ALU)
    info = ProgramInfo(global_size=tuple(grid), local_size=tuple(block), params=params,
                       globals=buffers, outs=tuple(output_slots),
                       ins=tuple(i for i in buffers if i not in output_slots), target=Target("NV", arch=arch))
    program = UOp(Ops.PROGRAM, arg=info, src=(
        UOp.sink(*params, arg=KernelInfo(name)), UOp(Ops.LINEAR, src=params),
        UOp(Ops.SOURCE, arg=""), UOp(Ops.BINARY, arg=cubin)))
    return program.call(*args)


def set_throttle_sm(dev, value: int) -> None:
    """Send only the published CEC0 THROTTLE_SM.MULTIPLY_ADD boolean."""
    from tinygrad.runtime import ops_nv
    if value not in (0, 1):
        raise ValueError("THROTTLE_SM value must be 0 or 1")
    if not isinstance(dev.iface, ops_nv.NVKIface) or isinstance(dev.iface, ops_nv.MOCKIface):
        raise RuntimeError("This helper requires the stock NVK/RM interface")
    if dev.iface.compute_class != 0xCEC0:
        raise RuntimeError(f"Expected BLACKWELL_COMPUTE_B/CEC0, got {dev.iface.compute_class:#x}")
    dev._submit_cmds("COMPUTE:0", *ops_nv.nvm(1, 0x07FC, value))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cubin", type=Path)
    parser.add_argument("kernel")
    parser.add_argument("--output-bytes", type=int, required=True)
    parser.add_argument("--iters", type=int, help="Optional second int32 kernel parameter")
    parser.add_argument("--blocks-arg", type=int, help="Optional third int32 kernel parameter; not inferred from --grid")
    parser.add_argument("--grid", type=int, nargs=3, default=(1, 1, 1))
    parser.add_argument("--block", type=int, nargs=3, default=(32, 1, 1))
    parser.add_argument("--throttle", type=int, choices=(0, 1), default=None)
    parser.add_argument("--warmup", type=int, default=2)
    parser.add_argument("--samples", type=int, default=7)
    parser.add_argument("--output", type=Path, help="Optional raw output dump")
    opt = parser.parse_args()
    if opt.output_bytes <= 0 or opt.output_bytes % 4 or opt.samples <= 0 or opt.warmup < 0:
        parser.error("output-bytes must be positive and divisible by 4; samples positive; warmup nonnegative")
    if opt.iters is not None and not 1 <= opt.iters < 2**31:
        parser.error("iters must be a positive int32")
    if opt.blocks_arg is not None and (opt.iters is None or not 1 <= opt.blocks_arg < 2**31):
        parser.error("blocks-arg requires iters and must be a positive int32")
    dev = Device["NV"]
    if dev.arch != "sm_120" or dev.iface.compute_class != 0xCEC0:
        raise RuntimeError(f"Expected SM120/CEC0, got {dev.arch}/{dev.iface.compute_class:#x}")
    output = Buffer("NV", opt.output_bytes, options=BufferSpec(cpu_access=True), preallocate=True)
    output.host[:] = bytes(opt.output_bytes)
    args = (UOp.from_buffer(output, dtypes.uint32),)
    if opt.iters is not None:
        args += (UOp.variable("iterations", 1, 2**31-1, dtypes.int32).bind(opt.iters),)
    if opt.blocks_arg is not None:
        args += (UOp.variable("blocks", 1, 2**31-1, dtypes.int32).bind(opt.blocks_arg),)
    call = native_call(opt.cubin.read_bytes(), opt.kernel, args, arch=dev.arch,
                       grid=opt.grid, block=opt.block)
    if opt.throttle is not None:
        set_throttle_sm(dev, opt.throttle)
    timer = time_call(call)
    for _ in range(opt.warmup):
        next(timer)
    seconds = [next(timer) for _ in range(opt.samples)]
    raw = bytes(output.as_memoryview())
    if opt.output:
        opt.output.write_bytes(raw)
    print(json.dumps({"tinygrad_commit": PIN, "arch": dev.arch, "compute_class": hex(dev.iface.compute_class),
                      "throttle": opt.throttle, "kernel": opt.kernel, "grid": opt.grid, "block": opt.block,
                      "seconds": seconds, "median_seconds": statistics.median(seconds), "min_seconds": min(seconds),
                      "output_sha256": hashlib.sha256(raw).hexdigest(), "output_prefix_hex": raw[:64].hex()}))


if __name__ == "__main__":
    main()
