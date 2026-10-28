"""Child-process read of eight BAR1 bytes, so a bus fault cannot skip parent restore."""

import mmap
import os
import sys

offset = int(sys.argv[1], 0)
assert 0 <= offset <= (128 << 30) - 8
path = '/sys/bus/pci/devices/0000:01:00.0/resource2'
fd = os.open(path, os.O_RDONLY | os.O_SYNC)
try:
    base = offset & ~(mmap.PAGESIZE - 1)
    delta = offset - base
    with mmap.mmap(fd, mmap.PAGESIZE, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ, offset=base) as view:
        print(bytes(view[delta:delta + 8]).hex(), flush=True)
finally:
    os.close(fd)
