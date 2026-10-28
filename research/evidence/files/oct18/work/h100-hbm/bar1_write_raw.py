"""Child-process eight-byte BAR1 write at one specified offset."""

import mmap
import os
import sys

offset = int(sys.argv[1], 0)
data = bytes.fromhex(sys.argv[2])
assert len(data) == 8 and 0 <= offset <= (128 << 30) - 8
path = '/sys/bus/pci/devices/0000:01:00.0/resource2'
fd = os.open(path, os.O_RDWR | os.O_SYNC)
try:
    base = offset & ~(mmap.PAGESIZE - 1)
    delta = offset - base
    with mmap.mmap(fd, mmap.PAGESIZE, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ | mmap.PROT_WRITE, offset=base) as view:
        view[delta:delta + 8] = data
        print(bytes(view[delta:delta + 8]).hex(), flush=True)
finally:
    os.close(fd)
