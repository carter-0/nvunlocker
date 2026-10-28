"""Map only the two middle nibbles of feature override 0; restore after each candidate."""
import json
import struct
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

p = PmuAccess()
saved = original = None
addr = 0x823808

def snapshot(label):
    print(json.dumps({'label': label, 'registers': {
        hex(a): hex(p.read_reg(a)) for a in
        (addr, 0x823814, 0x823818, 0x823828, 0x823834, 0x823854, 0x82381c, 0x823820)}}), flush=True)

def write_value(value):
    assert ((value ^ original) & ~0x000ff000) == 0
    modified = bytearray(saved)
    struct.pack_into('<II', modified, 0x30 + 0x170, addr, value)
    write_fb(SET, modified)
    assert rpc('--vfe-set') == 0
    assert rpc('--vfe-status') == 0
    time.sleep(.05)

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    original = p.read_reg(addr)
    assert original == 0x900088, hex(original)
    snapshot('original')
    for nibble in (3, 4):
        for data in (0, 1, 2, 3):
            value = (original & ~(0xf << (4*nibble))) | ((8+data) << (4*nibble))
            write_value(value)
            snapshot('nibble%d=%x' % (nibble,8+data))
            assert (p.read_reg(0x82381c),p.read_reg(0x823820)) == (0x88888088,8)
            write_value(original)
            assert p.read_reg(addr) == original
            assert p.read_reg(0x823814) == 0x330
finally:
    if saved is not None:
        if original is not None:
            write_value(original)
            assert p.read_reg(addr) == original
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    snapshot('restored')
    heap_query(p)
    p.close()
