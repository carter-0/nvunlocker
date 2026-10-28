"""Bounded mapping of the lower ten bits of volatile feature override 0.

Preserves all upper fields, including the identified poison override, and
restores the exact original word after each write. Does not run GPU workloads.
"""
import contextlib
import io
import json
import struct
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

p = PmuAccess()
saved = original = None
addr = 0x823808

def regs():
    return {hex(a): hex(p.read_reg(a)) for a in
            (addr, 0x823814, 0x823828, 0x82381c, 0x823820)}

def write_value(value):
    assert ((value ^ original) & ~0x3ff) == 0
    modified = bytearray(saved)
    struct.pack_into('<II', modified, 0x30 + 0x170, addr, value)
    write_fb(SET, modified)
    for action in ('--vfe-set', '--vfe-status'):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            status = rpc(action)
        if status:
            print(out.getvalue(), flush=True)
            raise RuntimeError((action, status))
    time.sleep(.02)

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    original = p.read_reg(addr)
    assert original == 0x100080, hex(original)
    baseline = regs()
    print(json.dumps({'original': baseline}), flush=True)
    for bit in range(2, 10):
        for data_bit in (0, 1):
            value = (original ^ (1 << bit)) | data_bit
            write_value(value)
            print(json.dumps({'bit': bit, 'data_bit': data_bit,
                              'request': hex(value), 'registers': regs()}), flush=True)
            write_value(original)
            assert regs() == baseline, ('restore mismatch', regs())
finally:
    if saved is not None:
        if original is not None:
            write_value(original)
            assert p.read_reg(addr) == original
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    print(json.dumps({'restored': regs()}), flush=True)
    heap_query(p)
    p.close()
