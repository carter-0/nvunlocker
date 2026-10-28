"""Bounded volatile PCI ID register probe; restore before any driver reload."""
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

p = PmuAccess()
saved = None
original = 0x2b8510de
address = 0x92000

def snapshot():
    return {hex(a): hex(p.read_reg(a)) for a in
            (0x88000, address, 0x8802c, 0x9202c, 0x823808, 0x82381c, 0x823820)}

def write(value):
    assert value in (original, 0x2bb110de)
    descriptor = bytearray(saved)
    struct.pack_into('<II', descriptor, 0x30 + 0x170, address, value)
    write_fb(SET, descriptor)
    assert rpc('--vfe-set') == 0
    assert rpc('--vfe-status') == 0

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    assert p.read_reg(address) == original and p.read_reg(0x88000) == original
    before = snapshot()
    print(json.dumps({'baseline': before}), flush=True)
    write(0x2bb110de)
    print(json.dumps({'requested': '0x2bb110de', 'observed': snapshot()}), flush=True)
finally:
    if saved is not None:
        write(original)
        assert snapshot() == before
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    print(json.dumps({'restored': snapshot()}), flush=True)
    heap_query(p)
    p.close()
