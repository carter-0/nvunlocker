#!/usr/bin/env python3
"""Read-only GB202 PRC inventory using NVIDIA gpu-admin-tools transport code.

The only BAR0 writes this program permits are the two FSP MNOC receive-mailbox
registers needed to transmit a PRC *read* request.  It has no PRC write action.
It refuses every GPU other than the exact authorized RTX 5090 board identity.

Expected source: NVIDIA/gpu-admin-tools v2026.09.29
  commit 44f261a7ebff96559488230b420e4a3035b30d58
"""

from __future__ import annotations

import argparse
import json
import mmap
import os
from pathlib import Path
import re
import sys
import time
from types import SimpleNamespace


EXPECTED_VERSION = "v2026.09.29o"
EXPECTED_IDS = {
    "vendor": 0x10DE,
    "device": 0x2B85,
    "subsystem_vendor": 0x1043,
    "subsystem_device": 0x89E3,
}
FSP_MNOC_BASE = 0x008F1E00
FSP_MNOC_PORT = 0
FSP_RX_INFO = FSP_MNOC_BASE + 0x184 + FSP_MNOC_PORT * 12
FSP_RX_DATA = FSP_RX_INFO + 4
ALLOWED_MMIO_WRITES = frozenset((FSP_RX_INFO, FSP_RX_DATA))
FEAT_OVR_READ_START = 0x00823800
FEAT_OVR_READ_END = 0x00823840
BDF_RE = re.compile(r"^[0-9a-fA-F]{4}:[0-9a-fA-F]{2}:[0-1][0-9a-fA-F]\.[0-7]$")


def emit(**record: object) -> None:
    print(json.dumps(record, sort_keys=True), flush=True)


def read_hex(path: Path) -> int:
    return int(path.read_text(encoding="ascii").strip(), 0)


def resource_size(device_path: Path, bar: int) -> int:
    line = (device_path / "resource").read_text(encoding="ascii").splitlines()[bar]
    start_s, end_s, _flags_s = line.split()
    start, end = int(start_s, 16), int(end_s, 16)
    if end < start:
        raise RuntimeError(f"invalid BAR{bar} bounds {start:#x}..{end:#x}")
    return end - start + 1


class SysfsBar:
    """Minimum sysfs BAR mapper; mapped writable only for the FSP mailbox RPC."""

    def __init__(self, device_path: Path, bar: int) -> None:
        self.size = resource_size(device_path, bar)
        self._file = (device_path / f"resource{bar}").open("r+b", buffering=0)
        self._map = mmap.mmap(
            self._file.fileno(),
            self.size,
            flags=mmap.MAP_SHARED,
            prot=mmap.PROT_READ | mmap.PROT_WRITE,
        )
        # A Python mmap slice is a sequence of byte accesses.  MMIO registers
        # require one aligned 32-bit transaction, matching gpu-admin-tools'
        # FileMap implementation.
        self._map32 = memoryview(self._map).cast("I")

    def read32(self, offset: int) -> int:
        if offset < 0 or offset + 4 > self.size or offset & 3:
            raise ValueError(f"invalid BAR0 dword read at {offset:#x}")
        return self._map32[offset // 4]

    def write32(self, offset: int, value: int) -> None:
        if offset < 0 or offset + 4 > self.size or offset & 3:
            raise ValueError(f"invalid BAR0 dword write at {offset:#x}")
        self._map32[offset // 4] = int(value)

    def close(self) -> None:
        self._map32.release()
        self._map.close()
        self._file.close()


class ProbeDevice:
    """Narrow device adapter accepted by gpu-admin-tools' FSP RPC classes."""

    def __init__(self, bdf: str, bar0: object, gpu_error: type[Exception], poll_error: type[Exception]) -> None:
        self.bdf = bdf
        self.bar0 = bar0
        self._gpu_error = gpu_error
        self._poll_error = poll_error
        self.mmio_write_count = 0

    def __str__(self) -> str:
        return f"GB202 {self.bdf}"

    def read_bad_ok(self, reg: int) -> int:
        return self.bar0.read32(reg)

    def read(self, reg: int) -> int:
        value = self.read_bad_ok(reg)
        if value >> 16 == 0xBADF:
            raise self._gpu_error(f"{self}: BAR0 {reg:#010x} returned {value:#010x}")
        return value

    def write(self, reg: int, value: int) -> None:
        if reg not in ALLOWED_MMIO_WRITES:
            raise self._gpu_error(
                f"{self}: blocked unexpected MMIO write {value:#010x} -> {reg:#010x}"
            )
        self.bar0.write32(reg, value & 0xFFFFFFFF)
        self.mmio_write_count += 1

    def poll_register(
        self,
        name: str,
        offset: int,
        value: int,
        timeout: float,
        sleep_interval: float = 0.01,
        mask: int = 0xFFFFFFFF,
        **_kwargs: object,
    ) -> int:
        deadline = time.monotonic() + timeout
        while True:
            observed = self.read(offset)
            if observed & mask == value & mask:
                return observed
            if time.monotonic() >= deadline:
                raise self._poll_error(
                    f"{self}: timeout in {name}: {offset:#010x} "
                    f"was {observed:#010x}, wanted {value:#010x}/{mask:#010x}"
                )
            time.sleep(sleep_interval)


def dump_candidate_range(device: ProbeDevice, phase: str) -> None:
    for address in range(FEAT_OVR_READ_START, FEAT_OVR_READ_END + 1, 4):
        emit(
            event="mmio_read",
            phase=phase,
            address=f"0x{address:08x}",
            value=f"0x{device.read_bad_ok(address):08x}",
        )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Read GB202 PRC knob IDs 0x0000..0x00ff and dump the legacy "
            "0x00823800..0x00823840 candidate range before/after. No setting action exists."
        )
    )
    parser.add_argument("--bdf", required=True, help="full PCI BDF, for example 0000:01:00.0")
    parser.add_argument(
        "--mmio-access-type",
        choices=("sysfs", "vfio"),
        default="sysfs",
        help="BAR access backend; VFIO requires a pre-existing verified vfio-pci binding",
    )
    parser.add_argument(
        "--delay-ms",
        type=float,
        default=1.0,
        help="delay between PRC reads (default: 1.0 ms; minimum: 1.0 ms)",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    bdf = args.bdf.lower()
    if not BDF_RE.fullmatch(bdf):
        raise SystemExit("--bdf must use full DDDD:BB:DD.F form")
    if args.delay_ms < 1.0:
        raise SystemExit("--delay-ms must be at least 1.0")

    script_dir = Path(__file__).resolve().parent
    tools_dir = Path(os.environ.get("GPU_ADMIN_TOOLS_DIR", script_dir / "gpu-admin-tools"))
    if not (tools_dir / "nvidia_gpu_tools.py").is_file():
        raise SystemExit(
            f"gpu-admin-tools not found at {tools_dir}; set GPU_ADMIN_TOOLS_DIR to its checkout"
        )
    sys.path.insert(0, str(tools_dir))

    # NVIDIA's module calls cli.main.init() when imported, which parses an empty
    # argument list only.  It does not discover or touch hardware at import time.
    from cli.main import VERSION  # type: ignore
    from gpu.error import FspRpcError, GpuError, GpuPollTimeout  # type: ignore
    from gpu.prc import PrcKnob  # type: ignore
    from nvidia_gpu_tools import FspRpc  # type: ignore

    if VERSION != EXPECTED_VERSION:
        raise SystemExit(
            f"refusing unreviewed gpu-admin-tools version {VERSION!r}; expected {EXPECTED_VERSION!r}"
        )

    device_path = Path("/sys/bus/pci/devices") / bdf
    if not device_path.is_dir():
        raise SystemExit(f"PCI device {bdf} does not exist")
    observed_ids = {name: read_hex(device_path / name) for name in EXPECTED_IDS}
    if observed_ids != EXPECTED_IDS:
        expected = ", ".join(f"{k}={v:#06x}" for k, v in EXPECTED_IDS.items())
        observed = ", ".join(f"{k}={v:#06x}" for k, v in observed_ids.items())
        raise SystemExit(f"identity gate failed; expected {expected}; observed {observed}")

    driver_link = device_path / "driver"
    driver = driver_link.resolve().name if driver_link.exists() else None
    required_driver = None if args.mmio_access_type == "sysfs" else "vfio-pci"
    if driver != required_driver:
        state = driver or "unbound"
        wanted = required_driver or "unbound"
        raise SystemExit(
            f"{bdf} is {state}; --mmio-access-type {args.mmio_access_type} requires {wanted}"
        )

    if args.mmio_access_type == "sysfs":
        bar0 = SysfsBar(device_path, 0)
    else:
        from utils.vfio import VfioBar  # type: ignore

        bar0 = VfioBar(bdf, 0)

    device = ProbeDevice(bdf, bar0, GpuError, GpuPollTimeout)
    rpc = FspRpc(SimpleNamespace(device=device), "mnoc", channel_num=0)
    unexpected: BaseException | None = None

    emit(
        event="start",
        bdf=bdf,
        backend=args.mmio_access_type,
        tool_version=VERSION,
        ids={key: f"0x{value:04x}" for key, value in observed_ids.items()},
        prc_operation="read_only",
        scan="0x0000..0x00ff",
    )
    try:
        dump_candidate_range(device, "pre")

        # 0x29 (41) is the published vGPU-mode knob and is valid on this GeForce
        # target.  PPCIE 0x2d is legitimately absent here, so it cannot serve as
        # the protocol control.
        try:
            control_value = rpc.prc_knob_read(0x29)
        except FspRpcError as error:
            emit(
                event="prc_control",
                knob_id="0x0029",
                status="error",
                error_code=f"0x{error.error:x}",
            )
            raise RuntimeError("known PRC control read 0x29 failed") from error
        emit(
            event="prc_control",
            knob_id="0x0029",
            knob_name=PrcKnob.str_from_knob_id(0x29),
            status="ok",
            value=f"0x{control_value:04x}",
        )

        for knob_id in range(0x100):
            try:
                knob_value = rpc.prc_knob_read(knob_id)
                emit(
                    event="prc_read",
                    knob_id=f"0x{knob_id:04x}",
                    knob_name=PrcKnob.str_from_knob_id(knob_id),
                    status="ok",
                    value=f"0x{knob_value:04x}",
                )
            except FspRpcError as error:
                if error.is_invalid_knob_error:
                    emit(
                        event="prc_read",
                        knob_id=f"0x{knob_id:04x}",
                        knob_name=PrcKnob.str_from_knob_id(knob_id),
                        status="invalid",
                        error_code=f"0x{error.error:x}",
                    )
                else:
                    emit(
                        event="prc_read",
                        knob_id=f"0x{knob_id:04x}",
                        knob_name=PrcKnob.str_from_knob_id(knob_id),
                        status="unexpected_error",
                        error_code=f"0x{error.error:x}",
                    )
                    raise
            time.sleep(args.delay_ms / 1000.0)
    except BaseException as error:
        unexpected = error
    finally:
        try:
            dump_candidate_range(device, "post")
        except BaseException as error:
            emit(event="mmio_read", phase="post", status="error", detail=str(error))
            if unexpected is None:
                unexpected = error
        emit(event="finish", mmio_mailbox_writes=device.mmio_write_count)
        close = getattr(bar0, "close", None)
        if close is not None:
            close()

    if unexpected is not None:
        emit(event="fatal", error_type=type(unexpected).__name__, detail=str(unexpected))
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
