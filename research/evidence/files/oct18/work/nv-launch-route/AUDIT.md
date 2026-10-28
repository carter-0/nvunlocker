# Normal NV compute-queue helper audit

Scope: `native_cubin.py` against tinygrad commit `ae0d6439cd82fbfd7b6e67a915d134f6b0869b73`. This was a local source and offline encoding review. No GPU device was opened, no VM was accessed, and no hardware behavior is claimed from these checks.

## Conclusion

The helper uses one stock RM-backed tinygrad compute context and submits the published `0x07fc` boolean on the same compute FIFO used by its kernels. No source-controlled overwrite of that method appears between the explicit write and launch. `time_call` returns a GPU timestamp interval, excluding the host submission time. The binary call and pointer/int32 packing pass offline tests.

The route is suitable for a controlled experiment with a verified, single-entry SM120 cubin. It is not sufficient by itself to establish that the GPU implements the method, that the method affects Tensor instructions, or that a null result excludes a different undocumented policy. Several measurement controls below are necessary to avoid overinterpreting either result.

## Context, queue, and state lifetime

- `NVKIface` opens the installed driver's `/dev/nvidiactl` and `/dev/nvidia-uvm` interfaces. It selects `nv_580` bindings for a driver major of 580 or newer; it obtains CEC0 from RM's class list. See [ops_nv.py:335](tinygrad/tinygrad/runtime/ops_nv.py#L335).
- `NVDevice` allocates its own channel group, context share, and `COMPUTE:0` FIFO. That FIFO binds subchannel 1 to `self.iface.compute_class` using SET_OBJECT. See [ops_nv.py:588](tinygrad/tinygrad/runtime/ops_nv.py#L588) and [ops_nv.py:609](tinygrad/tinygrad/runtime/ops_nv.py#L609).
- `set_throttle_sm` requires the stock NVKIface, excludes MOCKIface, and requires CEC0. `nvm(1, 0x07fc, 1)` encodes the ordinary packet `[0x200121ff, 1]`; the zero arm substitutes only the last word.
- `_submit_cmds` waits for the device timeline, writes the method on the requested FIFO, signals completion, and runs with `wait=True`. Subsequent HCQ kernels select the same `COMPUTE:0` FIFO. See [ops_nv.py:673](tinygrad/tinygrad/runtime/ops_nv.py#L673) and [hcq2.py:319](tinygrad/tinygrad/runtime/support/hcq2.py#L319).
- FIFO initialization occurs before the explicit method write, even when lazy FIFO creation is triggered by that write. Later cubin loading may provision local memory with methods at `0x0790` and `0x02e4`; it does not rebind the compute class or write `0x07fc`.
- Searches of `ops_nv.py`, `runtime/support/nv`, and the NVIDIA binding files found no THROTTLE_SM execution site in the runtime. A newer-class definition exists in `nv_610.py`, but it is only a constant. The ordinary launch's actual encoded packets were also checked offline: subchannel 1 cache invalidation at `0x1698`, subchannel 0 semaphore packets at `0x005c`, and subchannel 1 launch packets at `0x02b4`/`0x02c0`. No `0x07fc` occurs there.

Use `DEV=NVK+NV:CC` to select the installed kernel/RM interface explicitly. The renderer name is **CC**, because `Compiled._renderer_name` removes the device's `NV` prefix from `NVCCRenderer`; the earlier `NV:NVCC` recommendation was incorrect and failed before dispatch. Run omitted/0/1 arms in fresh processes, record both the requested value and that submission completed, and keep all arms on this same backend. A successful timeline completion is evidence of queue progress, not a readback of the throttle bit. No readback of this bit is implemented here.

Use `HCQ_RUNTIME_DEV=CPU:CLANG` and `CC=/absolute/path/to/clang` for host queue-stub compilation. A workspace-extracted clang 15 plus its `libclang-cpp15` dependency is sufficient for the C compilation path; add its extracted library directory to `LD_LIBRARY_PATH` if the executable needs it. `ClangCompiler` invokes `CC` with `-c -x c -O2 -fPIC -ffreestanding -fno-math-errno -nostdlib -fno-ident --target=x86_64-none-unknown-elf -march=native`, producing an in-memory ELF object for tinygrad's loader. No system package/library replacement is required. See [compiler_cpu.py:5](tinygrad/tinygrad/runtime/support/compiler_cpu.py#L5).

Although tinygrad's library search includes LLVM 15, the worker's initial LLVM backend failed to parse the generated queue-stub IR (`i8*` versus `i64*`) before native kernel dispatch. Library discovery and a basic CPU smoke test do not establish compatibility with this more complex stub. The CLANG path generates C with pointer casts and does not use that LLVM IR parser. The worker is verifying the extracted clang path with the stock smoke test; this audit does not claim that the unsuccessful LLVM attempt dispatched a kernel.

Tinygrad requests a long-lived CUDA performance boost when it constructs NVDevice. This occurs before the method and is common to all helper arms, but an absolute comparison with a different CUDA harness also compares runtime policy and launch details. See [ops_nv.py:576](tinygrad/tinygrad/runtime/ops_nv.py#L576).

## Timing

`time_call` compiles/links once, enables profiling, and repeats the linked call. It invokes execution with `wait=True`, then discards the first returned value for HCQ calls. That first value is the CPU submission-program time; the remaining value is computed from GPU timestamp slots. See [realize.py:290](tinygrad/tinygrad/engine/realize.py#L290) and [realize.py:185](tinygrad/tinygrad/engine/realize.py#L185).

The queue puts a start timestamp before the kernel. Its end timestamp uses the kernel QMD's four-word release semaphore; the device-timeline completion uses its other release slot. The source reads the timestamp word, subtracts start from end, and converts nanoseconds to seconds. An offline encoder check confirmed release0 uses FOUR_WORDS and release1 uses TWO_WORDS, with a 512-byte QMD slot on this QMD-v5 backend. See [ops_nv.py:80](tinygrad/tinygrad/runtime/ops_nv.py#L80), [ops_nv.py:121](tinygrad/tinygrad/runtime/ops_nv.py#L121), and [hcq2.py:274](tinygrad/tinygrad/runtime/support/hcq2.py#L274).

This is whole-kernel GPU elapsed time, including launch-side scheduling, barriers, and final output stores. It is not a pure MMA issue-cycle count. Retain per-CTA `clock64` intervals and SM IDs from the canonical benchmark as an independent view. Compare long enough loops, medians/distributions, and the same grid/block dimensions. Check that doubling the iteration count approximately doubles the work-dependent interval; use cycle-normalized results to distinguish issue changes from clock changes. Do not equate clocks on different SMs to one global synchronized counter.

## Output and ABI

`Buffer("NV", nbytes, options=BufferSpec(cpu_access=True), preallocate=True)` uses a byte size. It allocates device memory, maps it to the CPU, and limits the exposed host view to the requested bytes; the low-level allocation rounds up to page size. The helper fills that view before the first launch. `as_memoryview` synchronizes before copying the mapped data. See [device.py:115](tinygrad/tinygrad/device.py#L115), [device.py:223](tinygrad/tinygrad/device.py#L223), and [ops_nv.py:445](tinygrad/tinygrad/runtime/ops_nv.py#L445).

`UOp.from_buffer(..., uint32)` changes metadata, not the raw bytes; float outputs can be decoded as float32 afterward. The typed scalar is a bound int32 variable. Offline checks confirmed the signature and pointer/int32 packing at constant-buffer offsets `0x380` and `0x388`, and that a supplied BINARY program bypasses GPU compilation entirely.

The helper's CLI initializes output once and reads after its final sample. The integrated benchmark should validate every recorded sample, or re-fill a canary before each sample outside the timed interval. Validate all deterministic numeric lanes against the canonical expected values, plus fresh positive timing intervals and valid SM IDs. Hash the numeric region separately: hashing the complete output with timestamps cannot be used for equality across runs. For a packed timing trailer, preserve 8-byte alignment and C struct padding: `{uint64 start, end; uint32 sm;}` normally occupies 24 bytes, not 20.

## CUDA ELF handling and gates

`NVProgramData` reads `.text.<entry>`, `.nv.shared.<entry>`, `.nv.info.<entry>` parameter-bank base, module REGCOUNT/MIN_STACK_SIZE, and constant sections; it supports three CUDA relocation types. It provides the Blackwell driver constant area and allocates program prefetch padding. See [ops_nv.py:230](tinygrad/tinygrad/runtime/ops_nv.py#L230).

Require one kernel entry per cubin. The loader does not filter all module register/constant metadata by entry, and the helper does not enforce single-entry count. This is a real reason not to extract and launch a random entry from the old multi-entry CUDA executable. Check the finished cubin's text entry, SM120 target, register count, static shared amount, lack of unresolved external/global references, and parameter metadata before launch. Its expected ABI is `out` at parameter offset 0 and `iters` at offset 8, following a `0x380` driver area. The runtime packs from its supplied signature rather than consulting each KPARAM_INFO record.

**Native CUDA builtin limitation discovered by the stock smoke:** QMD grid dimensions are programmed, but the loader does not fill CUDA's full constant-buffer driver ABI. The compiled benchmark's `gridDim.x` read uses `c[0][0x370]` (entry 220), which is left zero by the loader. Its computed timing-trailer pointer therefore targeted the start of the output, and the final numerical stores overwrote those timing writes. The runner rejected the unchanged trailer. Pass the grid count as an explicit int32 kernel argument (after `iters`, at `0x38c`) or compile it as a constant; do not infer that arbitrary CUDA builtins are initialized from QMD dimensions. `threadIdx.x` and `blockIdx.x` in this probe are special-register reads and do not use that missing slot.

An offline extraction of the existing SM120 canonical executable showed `.nv.shared.<throughput>` size 1536 bytes, although its source declares a 512-byte user array. Tinygrad adds another 1024 bytes and programs 2560 bytes of QMD shared memory. This over-reservation is safe for the small benchmark, but record it and do not claim identical resource configuration to CUDA. The existing 40/45-register, 128-thread kernels still fit their register-limited resident blocks within the runtime's minimum 32 KiB shared configuration. Inspect the newly compiled single-entry cubin rather than assuming its metadata matches the old one.

## Interpretation controls

1. Preserve the canonical precision sentinel and exact finite-output checks. Distinguish actual FP32 accumulation from an accidentally compiled FP16 accumulator.
2. Inspect SASS for the intended HMMA precision, four independent live chains, and absence of local spills. Use the same binary for the omitted/0/1 arms of each mode.
3. Include a register-resident scalar FFMA control if feasible. A Tensor-only null result does not determine whether the published MULTIPLY_ADD field affects another instruction family.
4. Alternate independent process arms and repeat them to limit warmup, temperature, power, and clock drift. Report distributions and cycle-normalized data, not only a favorable minimum.
5. Phrase a null result narrowly: no measured effect of those method values on those kernels under the recorded conditions. Method acceptance, bit persistence, and Tensor semantics have not been established by public documentation or readback.

The source/encoding checks passed. Hardware results and the newly compiled cubin validation remain the VM worker's responsibility.
