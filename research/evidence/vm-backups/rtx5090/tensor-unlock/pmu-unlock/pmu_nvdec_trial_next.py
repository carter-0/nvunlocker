"""Test one volatile NVDEC disable-mask bit, then restore it immediately."""
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

p = PmuAccess()
saved = None
address, original, target = 0x820c24, 6, 4

def snapshot():
    return {hex(a): hex(p.read_reg(a)) for a in
            (address, 0x84c108, 0x823808, 0x82381c, 0x823820)}

def write(value):
    assert value in (original, target)
    descriptor = bytearray(saved)
    struct.pack_into('<II', descriptor, 0x30 + 0x170, address, value)
    write_fb(SET, descriptor)
    assert rpc('--vfe-set') == 0
    assert rpc('--vfe-status') == 0

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    assert p.read_reg(address) == original
    before = snapshot()
    print(json.dumps({'before': before}), flush=True)
    write(target)
    print(json.dumps({'requested': hex(target), 'after': snapshot()}), flush=True)
finally:
    if saved is not None:
        if p.read_reg(address) != original:
            write(original)
        # Restore the shared descriptor even when the controller rejected the write.
        write_fb(SET, saved)
        print(json.dumps({'final': snapshot()}), flush=True)
    p.close()
