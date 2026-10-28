"""Bounded read-only JEDEC HBM2 DEVICE_ID transaction on active GH100 FBPA 0."""
import argparse
import json
import mmap
import os
import struct
import time

from pmu_fb_read import heap_query
from pmu_transport import PmuAccess

ap = argparse.ArgumentParser()
ap.add_argument('--mode-only', action='store_true')
args = ap.parse_args()

TOKEN, RELEASE, OWNER = 0xDF00, 0xDF04, 0xDF4C
BASE = 0x900000
CFG, INSTR, LENGTH = (BASE + x for x in (0x3C9C, 0x3CB4, 0x3CB8))
DATA, SHADOW, STATUS = (BASE + x for x in (0x3CBC, 0x3CC4, 0x3CC8))

p = PmuAccess()
fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)

def rd(addr):
    return struct.unpack_from('<I', bar, addr)[0]

def wr(addr, value):
    struct.pack_into('<I', bar, addr, value)
    return rd(addr)

def snapshot():
    return {hex(a): hex(rd(a)) for a in (OWNER, CFG, INSTR, LENGTH, DATA, SHADOW, STATUS)}

token = None
locked = False
original = None
try:
    heap_query(p)
    original = (rd(CFG), rd(INSTR), rd(LENGTH))
    print(json.dumps({'before': snapshot(), 'mode_only': args.mode_only}), flush=True)
    assert original == (0x80000017, 15, 8), original
    assert rd(OWNER) == 0
    token = rd(TOKEN) & 255
    assert 0 < token < 255, token
    locked = (wr(OWNER, token) & 255) == token
    assert locked, hex(rd(OWNER))

    manual = original[0] & ~0x6
    got = wr(CFG, manual)
    print(json.dumps({'manual_requested': hex(manual), 'manual_readback': hex(got)}), flush=True)
    assert got == manual, 'manual HBM bridge mode did not stick'

    if not args.mode_only:
        # JEDEC JESD235C DEVICE_ID WIR opcode 0x0e and 82-bit WDR length.
        # This is a read-only DRAM instruction, unlike MBIST or repair opcodes.
        got = wr(INSTR, 0x0E)
        print(json.dumps({'instruction_requested': '0xe', 'instruction_readback': hex(got)}), flush=True)
        assert got == 0x0E, 'DEVICE_ID instruction did not stick'
        got = wr(LENGTH, 82)
        print(json.dumps({'length_requested': 82, 'length_readback': hex(got)}), flush=True)
        assert got == 82, 'DEVICE_ID length did not stick'
        time.sleep(0.001)
        print(json.dumps({'transaction': snapshot(),
                          'data_reads': [hex(rd(DATA)) for _ in range(3)]}), flush=True)
finally:
    try:
        if locked and original is not None:
            for addr, value in ((INSTR, original[1]), (LENGTH, original[2]), (CFG, original[0])):
                got = wr(addr, value)
                print(json.dumps({'restore': hex(addr), 'requested': hex(value), 'readback': hex(got)}), flush=True)
            assert (rd(CFG), rd(INSTR), rd(LENGTH)) == original
    finally:
        if locked:
            wr(OWNER, 0)
        if token is not None and 0 < token < 255:
            wr(RELEASE, token)
        print(json.dumps({'after': snapshot(), 'pmu_error': hex(rd(0x10A7B0))}), flush=True)
        bar.close()
        os.close(fd)
        try:
            heap_query(p)
        finally:
            p.close()
