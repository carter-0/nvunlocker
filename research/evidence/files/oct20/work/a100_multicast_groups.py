"""Read-only comparison of GA100 FBPA multicast apertures and HBM bridge state."""

import json
import mmap
import os
import struct


BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"

# NVIDIA's Pascal-and-later FBPA address map assigns three multicast windows
# at 0x980000 + i*0x4000.  Compare them with the ordinary broadcast window and
# two known-good per-FBPA windows.  Reads only; no HBM command is issued.
regions = {
    "fbpa0": 0x900000,
    "fbpa14": 0x938000,
    "mc0": 0x980000,
    "mc1": 0x984000,
    "mc2": 0x988000,
    "broadcast": 0x9A0000,
}
offsets = (0x20C, 0x3C90, 0x3C98, 0x3C9C, 0x3CB4, 0x3CB8, 0x3CBC, 0x3CC8)

fd = os.open(f"{DEV}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        data = {
            name: {
                f"0x{offset:04x}": f"0x{struct.unpack_from('<I', bar, base + offset)[0]:08x}"
                for offset in offsets
            }
            for name, base in regions.items()
        }
        print(json.dumps(data, indent=2))
finally:
    os.close(fd)
