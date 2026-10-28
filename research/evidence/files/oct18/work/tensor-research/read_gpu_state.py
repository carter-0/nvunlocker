#!/usr/bin/env python3
"""Read a small, explicit GA102 register set. Never writes PCI registers."""
import json, mmap, os, struct, sys, time

bdf = sys.argv[1] if len(sys.argv) > 1 else "0000:00:07.0"
base = "/sys/bus/pci/devices/" + bdf
vendor = open(base + "/vendor").read().strip()
device = open(base + "/device").read().strip()
if (vendor, device) != ("0x10de", "0x2204"):
    raise SystemExit("Refusing unexpected PCI device: " + repr((vendor, device)))
registers = {
    "FUSE_EN_SW_OVERRIDE": 0x00820040,
    "FUSE_FEAT_OVR_DIS": 0x008203f0,
    "FUSE_SS_FMLA16": 0x008207d4,
    "FUSE_SS_FMLA32": 0x008207d8,
    "FUSE_SS_IMLA4": 0x008207ec,
    "FEAT_OVR_PLM": 0x00823804,
    "FEATURE_READOUT_1": 0x00823818,
    "SS0": 0x0082381c,
    "SS1": 0x00823820,
}
result = {"time": time.time(), "bdf": bdf, "vendor": vendor, "device": device}
try:
    fd = os.open(base + "/resource0", os.O_RDONLY | os.O_SYNC)
    with mmap.mmap(fd, 0x01000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        result["registers"] = {
            name: {"offset": f"0x{offset:08x}",
                   "value": f"0x{struct.unpack_from('<I', bar, offset)[0]:08x}"}
            for name, offset in registers.items()
        }
    os.close(fd)
except OSError as exc:
    result["read_error"] = str(exc)
print(json.dumps(result, indent=2))
