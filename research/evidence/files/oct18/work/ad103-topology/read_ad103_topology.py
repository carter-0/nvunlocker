#!/usr/bin/env python3
"""Read a small, explicit Ada fuse/topology register set without writes."""

import json
import mmap
import os
import struct
import time
from pathlib import Path

BDF = os.environ.get("BDF", "0000:00:07.0")
base = Path("/sys/bus/pci/devices") / BDF
expected = {
    "vendor": "0x10de",
    "device": "0x2705",
    "subsystem_vendor": "0x19da",
    "subsystem_device": "0x5712",
}
actual = {name: (base / name).read_text().strip() for name in expected}
if actual != expected:
    raise SystemExit(f"Refusing unexpected PCI identity: {actual!r}")

registers = {
    "PMC_BOOT_0": 0x00000000,
    "PBUS_SW_SCRATCH_1": 0x00001404,
    "PTOP_SCAL_NUM_GPCS": 0x00022430,
    "PTOP_SCAL_TPC_PER_GPC": 0x00022434,
    "RING_ENUM_GPC": 0x00120078,
    "FUSE_EN_SW_OVERRIDE": 0x00820040,
    "FUSE_DIS_SW_OVR": 0x00820084,
    "FUSE_FEAT_OVR_DIS": 0x008203F0,
    "FUSE_OPT_GPC_DISABLE": 0x00820350,
    "FUSE_OPT_GPC_DEFECTIVE": 0x008205C4,
    "FUSE_CTRL_OPT_GPC": 0x0082081C,
    "FUSE_STATUS_OPT_GPC": 0x00820C1C,
    "FEAT_OVR_ECC_PLM": 0x00823800,
    "FEAT_OVR_PLM": 0x00823804,
    "FEAT_OVR_ECC": 0x0082380C,
    "FEAT_OVR_ECC_1": 0x00823810,
    "FEAT_OVR_READOUT": 0x00823814,
    "FEAT_OVR_READOUT_1": 0x00823818,
    "FEAT_OVR_SS0": 0x0082381C,
    "FEAT_OVR_SS1": 0x00823820,
    "FEAT_OVR_ROW_REMAP": 0x00823824,
    "FEAT_OVR_ECC_2": 0x0082382C,
    "PGRAPH_CWD_FS": 0x00405800,
    "PGRAPH_GPC_MASK": 0x00408970,
}

# Ada follows the same contiguous per-GPC fuse-array convention as the
# published Ampere/Blackwell headers.  Eight entries cover full AD103 plus one
# sentinel; values are retained raw until independently decoded.
for i in range(8):
    registers[f"FUSE_OPT_TPC_GPC{i}"] = 0x00820760 + i * 4
    registers[f"FUSE_CTRL_OPT_TPC_GPC{i}"] = 0x00820838 + i * 4
    registers[f"FUSE_RECONF_OVR_TPC_GPC{i}"] = 0x00820A40 + i * 4
    registers[f"FUSE_STATUS_OPT_TPC_GPC{i}"] = 0x00820C38 + i * 4

result = {
    "time_unix": time.time(),
    "bdf": BDF,
    "identity": actual,
    "hardware_writes": 0,
}

fd = os.open(base / "resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x01000000, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ) as bar:
        result["registers"] = {
            name: {
                "offset": f"0x{offset:08x}",
                "value": f"0x{struct.unpack_from('<I', bar, offset)[0]:08x}",
            }
            for name, offset in registers.items()
        }
finally:
    os.close(fd)

print(json.dumps(result, indent=2, sort_keys=True))
