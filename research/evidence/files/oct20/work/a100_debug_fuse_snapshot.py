"""Read-only secure-boot debug fuse snapshot on the second A100."""

import mmap
import os
import struct

BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"

addresses = (0x82074C, 0x820748, 0x820750, 0x820040, 0x820084, 0x820D38)
fd = os.open(f"{DEV}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        for address in addresses:
            value = struct.unpack_from("<I", bar, address)[0]
            print(f"0x{address:06x} 0x{value:08x}")
finally:
    os.close(fd)
