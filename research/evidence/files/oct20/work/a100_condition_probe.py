"""Read-only correlation of the GA100 VBIOS FB conditions with live BAR0.

Run as root on the pinned second A100. No MMIO writes or fuse commands.
"""
import json
import mmap
import os
import struct

BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"

fd = os.open(f"{DEV}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        read = lambda offset: struct.unpack_from("<I", bar, offset)[0]
        result = {
            "bdf": BDF,
            "status_fbio": hex(read(0x820C14)),
            "status_fbp": hex(read(0x820D38)),
            "fbpas": [],
        }
        for index in range(24):
            base = 0x900000 + index * 0x4000
            pll = read(base + 0x3C90)
            training = read(base + 0x3C10)
            result["fbpas"].append({
                "index": index,
                "pll_cfg": hex(pll),
                "pll_condition": (pll & 0x20) == 0x20,
                "training_cfg": hex(training),
                "training_condition": (training & 0x80000000) == 0x80000000,
                "fbio_condition": (read(0x820C14) & (1 << index)) == 0,
            })
        print(json.dumps(result, indent=2))
finally:
    os.close(fd)
