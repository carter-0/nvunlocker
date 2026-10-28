#!/usr/bin/env python3
"""Read explicit AD102 fuse and graphics-topology registers without writes.

The NVIDIA modules must be unloaded so resource0 can be mapped.  Several
addresses are named from public headers; the per-GPC fuse layout follows the
published Ampere layout and is recorded as a hypothesis until cross-checked on
AD102.
"""

import json
import mmap
import os
import struct
import time
from pathlib import Path

BDF = os.environ.get("BDF", "0000:00:07.0")
base = Path("/sys/bus/pci/devices") / BDF

identity = {
    name: (base / name).read_text().strip()
    for name in ("vendor", "device", "subsystem_vendor", "subsystem_device")
}
if identity["vendor"] != "0x10de" or identity["device"] != "0x2684":
    raise SystemExit(f"Refusing unexpected PCI identity: {identity!r}")

registers = {
    "PMC_BOOT_0": 0x00000000,
    "PBUS_SW_SCRATCH_1": 0x00001404,
    "PTOP_SCAL_NUM_GPCS": 0x00022430,
    "RING_ENUM_GPC": 0x00120078,
    "FUSE_FUSECTRL": 0x00820000,
    "FUSE_FUSEADDR_HYP": 0x00820004,
    "FUSE_FUSERDATA_HYP": 0x00820008,
    "FUSE_FUSEWDATA_HYP": 0x0082000C,
    "FUSE_FUSEBYPASS_HYP": 0x00820024,
    "FUSE_DISABLEREGPROGRAM_HYP": 0x0082002C,
    "FUSE_WRITE_ACCESS_SW_HYP": 0x00820030,
    "FUSE_PWR_GOOD_SW_HYP": 0x00820034,
    "FUSE_EN_SW_OVERRIDE": 0x00820040,
    "FUSE_ENABLE_PROGRAM_STATUS": 0x00820078,
    "FUSE_DISABLE_PROGRAM_STATUS": 0x0082007C,
    "FUSE_BYPASS_FUSES_STATUS": 0x00820080,
    "FUSE_DIS_SW_OVR": 0x00820084,
    "FUSE_FEAT_OVR_DIS": 0x008203F0,
    "FUSE_OPT_GPC_DISABLE": 0x00820350,
    "FUSE_OPT_GPC_DEFECTIVE": 0x008205C4,
    "FUSE_STATUS_OPT_GPC": 0x00820C1C,
    "FUSE_CTRL_OPT_GPC": 0x0082081C,
    "FUSE_RECONF_OVR_GPC_HYP": 0x00820A24,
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
}

for i in range(16):
    registers[f"FUSE_CTRL_OPT_TPC_GPC{i}"] = 0x00820838 + i * 4
    registers[f"FUSE_RECONF_OVR_TPC_GPC{i}"] = 0x00820A40 + i * 4
    registers[f"FUSE_STATUS_OPT_TPC_GPC{i}"] = 0x00820C38 + i * 4

result = {
    "time_unix": time.time(),
    "bdf": BDF,
    "identity": identity,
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
