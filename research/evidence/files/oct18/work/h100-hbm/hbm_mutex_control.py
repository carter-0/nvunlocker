"""Bounded GH100 HBM-bridge mutex control; no HBM commands are issued."""
import json
import mmap
import os
import struct

from pmu_fb_read import heap_query
from pmu_transport import PmuAccess

TOKEN = 0xDF00
RELEASE = 0xDF04
OWNER = 0xDF4C
CFG = 0x903C9C
INSTR = 0x903CB4
LENGTH = 0x903CB8

p = PmuAccess()
fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)

def rd(addr):
    return struct.unpack_from('<I', bar, addr)[0]

def wr(addr, value):
    struct.pack_into('<I', bar, addr, value)
    return rd(addr)

token = None
locked = False
try:
    heap_query(p)
    before = {hex(a): hex(rd(a)) for a in (OWNER, CFG, INSTR, LENGTH)}
    print(json.dumps({'before': before}), flush=True)
    assert (rd(OWNER), rd(CFG), rd(INSTR), rd(LENGTH)) == (0, 0x80000017, 15, 8)
    token = rd(TOKEN) & 255
    assert 0 < token < 255, token
    locked = wr(OWNER, token) & 255 == token
    print(json.dumps({'token': token, 'locked': locked, 'owner': hex(rd(OWNER))}), flush=True)
    assert locked
    assert wr(CFG, 0x80000017) == 0x80000017
    assert (rd(INSTR), rd(LENGTH)) == (15, 8)
finally:
    if locked:
        wr(OWNER, 0)
    if token is not None and 0 < token < 255:
        wr(RELEASE, token)
    print(json.dumps({'after': {hex(a): hex(rd(a)) for a in (OWNER, CFG, INSTR, LENGTH)}}), flush=True)
    bar.close()
    os.close(fd)
    try:
        heap_query(p)
    finally:
        p.close()
