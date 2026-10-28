"""Bounded volatile override of the two previously mapped lower feature fields."""
import argparse
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

ap = argparse.ArgumentParser()
ap.add_argument('mode', choices=('restore', 'field0', 'field0_1', 'field0_2', 'field0_3', 'field2', 'both'))
mode = ap.parse_args().mode
states = {'restore': (0x900080, 0x333), 'field0': (0x900088, 0x330),
          'field0_1': (0x900089, 0x331), 'field0_2': (0x90008a, 0x332), 'field0_3': (0x90008b, 0x333),
          'field2': (0x900880, 0x303), 'both': (0x900888, 0x300)}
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
    assert original in {x[0] for x in states.values()}, hex(original)
    target, readout = states[mode]
    write(target)
    actual, actual_readout = p.read_reg(0x823808), p.read_reg(0x823814)
    print(json.dumps({'mode': mode, 'feature_override': hex(actual), 'feature_readout': hex(actual_readout)}), flush=True)
    assert (actual, actual_readout) == (target, readout)
    assert (p.read_reg(0x82381c), p.read_reg(0x823820)) == (0x88888088, 8)
    applied = True
finally:
    if saved is not None:
        if original is not None and not applied:
            write(original)
            assert p.read_reg(0x823808) == original
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    heap_query(p)
    p.close()
