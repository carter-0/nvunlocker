"""Map six ECC override data fields briefly, restoring each before proceeding.

The existing override-enable bits stay unchanged. No driver reload or ECC-mode
setting is performed while a candidate is present.
"""
import contextlib
import io
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

p = PmuAccess()
saved = original = None
address = 0x82380c
guard = (0x900080, 0x88888088, 8)

def registers():
    return {hex(a): hex(p.read_reg(a)) for a in
            (0x823800, 0x823808, address, 0x823810, 0x823814, 0x823818,
             0x82381c, 0x823820, 0x823828, 0x82382c, 0x823830)}

def write(value):
    assert (value ^ original) & ~0x111111 == 0
    descriptor = bytearray(saved)
    struct.pack_into('<II', descriptor, 0x30 + 0x170, address, value)
    write_fb(SET, descriptor)
    for operation in ('--vfe-set', '--vfe-status'):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            status = rpc(operation)
        if status:
            print(out.getvalue(), flush=True)
            raise RuntimeError((operation, status))

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    assert tuple(p.read_reg(a) for a in (0x823808, 0x82381c, 0x823820)) == guard
    original = p.read_reg(address)
    assert original == 0x888888, hex(original)
    baseline = registers()
    print(json.dumps({'baseline': baseline}), flush=True)
    for bit in (16, 0, 4, 8, 12, 20):
        value = original | (1 << bit)
        write(value)
        print(json.dumps({'data_bit': bit, 'requested': hex(value),
                          'registers': registers()}), flush=True)
        write(original)
        assert registers() == baseline
finally:
    if saved is not None:
        if original is not None:
            write(original)
            assert registers() == baseline
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    heap_query(p)
    p.close()
