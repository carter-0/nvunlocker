"""Bounded ECC enable/read/restore, with no CUDA work or reload while enabled."""
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

p = PmuAccess()
saved = None
touched = False
original = 0x2a2aaa
candidate = 0x3a2aaa

def write(value):
    assert value in (original, candidate)
    data = bytearray(saved)
    struct.pack_into('<II', data, 0x30 + 0x170, 0x823810, value)
    write_fb(SET, data)
    assert rpc('--vfe-set') == 0
    assert rpc('--vfe-status') == 0

def snapshot(label):
    regs = (0x823810, 0x823814, 0x500310, 0x500314, 0x500318,
            0x50031c, 0x500320, 0x500324)
    print(json.dumps({'state': label,
                      'registers': {hex(a): hex(p.read_reg(a)) for a in regs}}),
          flush=True)

try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    assert p.read_reg(0x823810) == original
    assert p.read_reg(0x823814) == 0x330
    snapshot('before')
    touched = True
    write(candidate)
    snapshot('enabled_idle')
finally:
    if saved is not None:
        if touched:
            write(original)
            assert p.read_reg(0x823810) == original
            assert p.read_reg(0x823814) == 0x330
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    snapshot('restored')
    heap_query(p)
    p.close()
