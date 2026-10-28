"""Observe HBM bridge status while an RM client is open; no MMIO writes."""
import mmap
import os
import struct
import time
from a100_rm import BDF, Session

fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        read = lambda a: struct.unpack_from("<I", bar, a)[0]
        addresses = [0x900000 + i * 0x4000 + 0x3CC8 for i in (0, 14, 20)]
        print("before", [hex(read(a)) for a in addresses], flush=True)
        session = Session()
        try:
            for sample in range(20):
                print(sample, [hex(read(a)) for a in addresses], flush=True)
                time.sleep(0.05)
        finally:
            session.close()
        print("after", [hex(read(a)) for a in addresses], flush=True)
finally:
    os.close(fd)
