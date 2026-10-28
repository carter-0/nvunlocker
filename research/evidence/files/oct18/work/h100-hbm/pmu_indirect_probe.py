"""Bounded, read-only target probe of the PMU BAR0 indirect engine."""
import mmap
import os
import struct
import time

SCRATCH = 0x148c
ADDR, DATA, TIMEOUT, CTRL, ERR = (0x10a7a0, 0x10a7a4, 0x10a7a8, 0x10a7ac, 0x10a7b0)
fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)

def read(a):
    return struct.unpack_from('<I', bar, a)[0]

def write(a, v):
    struct.pack_into('<I', bar, a, v)
    return read(a)

try:
    saved = {a: read(a) for a in (ADDR, DATA, TIMEOUT, CTRL)}
    assert all(v == 0 for v in saved.values()), saved
    assert read(ERR) == 0 and read(SCRATCH) == 0
    print('initial', {hex(a): hex(v) for a, v in saved.items()}, flush=True)
    for access_point in (0, 1):
        target = SCRATCH | (access_point << 27)
        got_addr = write(ADDR, target)
        print('address', access_point, hex(got_addr), flush=True)
        if got_addr != target:
            print('address rejected; no command issued', flush=True)
            break
        got_ctl = write(CTRL, 0x100f1)
        deadline = time.monotonic() + 0.2
        while (got_ctl & 0x7000) and time.monotonic() < deadline:
            got_ctl = read(CTRL)
        print('result', access_point, 'ctl', hex(got_ctl), 'data', hex(read(DATA)),
              'err', hex(read(ERR)), flush=True)
        if read(ERR) or (got_ctl & 0x6000):
            break
finally:
    # Only restore address/data. CTRL is a command register, not configuration.
    for a in (ADDR, DATA, TIMEOUT):
        if read(a) != saved[a]:
            write(a, saved[a])
    bar.close()
    os.close(fd)
