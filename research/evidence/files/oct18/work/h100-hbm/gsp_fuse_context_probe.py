"""Try the signed GSP-RM regop path on one volatile fuse-gate prerequisite."""

import ctypes as C
import json
import mmap
import os

from access import RegOp, RegParams, Session


TARGET = 0x82013C
WATCH = (0x820040, TARGET, 0x8200F8, 0x820084, 0x820814, 0x820C14, 0x820D38)
s = Session()
fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDONLY | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)


def read(addr):
    return int.from_bytes(bar[addr:addr + 4], 'little')


def snapshot():
    return {hex(a): hex(read(a)) for a in WATCH}


def write(value):
    assert value in (0, 1)
    op = RegOp(regOp=1, regType=0, regOffset=TARGET,
               regValueLo=value, regAndNMaskLo=0xFFFFFFFF)
    params = RegParams(regOpCount=1, regOps=C.addressof(op))
    status = s.control(0x20800122, params)
    print(json.dumps({'requested': value, 'rm_status': hex(status),
                      'op_status': op.regStatus, 'readback': hex(read(TARGET))}), flush=True)


try:
    before = snapshot()
    assert before['0x820040'] == '0x0' and before[hex(TARGET)] == '0x0'
    print(json.dumps({'before': before}), flush=True)
    write(1)
finally:
    if read(TARGET) != 0:
        write(0)
    after = snapshot()
    print(json.dumps({'after': after, 'restored': after == before}), flush=True)
    assert after == before
    bar.close()
    os.close(fd)
    s.close()
