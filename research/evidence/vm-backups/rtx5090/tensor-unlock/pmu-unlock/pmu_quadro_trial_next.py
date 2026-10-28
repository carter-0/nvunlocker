"""Test only feature-override nibble 5, then restore its exact preimage."""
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
        (addr, 0x823814, 0x82381c, 0x823820)}}), flush=True)

def write_value(value):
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
    assert original == 0x100080, hex(original)
    snapshot('original')
    for pair in (2, 3):
        value = (original & ~(0xf << 20)) | ((pair + 6) << 20)
        write_value(value)
        snapshot('nibble5=' + str(pair + 6))
        write_value(original)
        assert p.read_reg(addr) == original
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
