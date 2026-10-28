"""Read-only GA100 privilege-ring master inventory, pinned to the test card."""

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
        data = {
            f"0x{address:06x}": f"0x{struct.unpack_from('<I', bar, address)[0]:08x}"
            for address in range(0x120000, 0x120200, 4)
        }
        print(json.dumps(data, indent=2))
finally:
    os.close(fd)
