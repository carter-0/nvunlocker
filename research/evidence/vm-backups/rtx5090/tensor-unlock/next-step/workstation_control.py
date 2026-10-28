"""Set the validated GB202 workstation override; preserve all other fields."""
import argparse
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

ap = argparse.ArgumentParser()
ap.add_argument('mode', choices=('enable', 'restore'))
mode = ap.parse_args().mode
p = PmuAccess()
saved = original = None
applied = False

def write(value):
    descriptor = bytearray(saved)
    struct.pack_into('<II', descriptor, 0x30 + 0x170, 0x823808, value)
    write_fb(SET, descriptor)
    assert rpc('--vfe-set') == 0
    assert rpc('--vfe-status') == 0

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    original = p.read_reg(0x823808)
    assert original in (0x100080, 0x900080, 0x100088, 0x900088), hex(original)
    target = original | 0x800000 if mode == 'enable' else original & ~0x800000
    readout = (0x333 if mode == 'enable' else 0x233) & (~3 if original & 8 else 0xffffffff)
    write(target)
    assert p.read_reg(0x823808) == target
    assert p.read_reg(0x823814) == readout
    assert (p.read_reg(0x82381c), p.read_reg(0x823820)) == (0x88888088, 8)
    applied = True
    print(json.dumps({'mode': mode, 'feature_override': hex(target),
                      'feature_readout': hex(readout)}), flush=True)
finally:
    if saved is not None:
        if original is not None and not applied:
            write(original)
            assert p.read_reg(0x823808) == original
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    heap_query(p)
    p.close()
