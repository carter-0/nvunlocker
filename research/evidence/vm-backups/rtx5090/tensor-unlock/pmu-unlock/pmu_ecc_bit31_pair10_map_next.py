"""Test ECC1 data bit20, whose enable bit21 is already set.

Native getters use readout26/27/31 for the final three old-bank ECC fields;
ECC1 pair7 is reserved and pair13 maps the newer readout. Pair10 is the next
specific supported-unit candidate. Restore immediately after observing it.
"""
import json,struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc
p=PmuAccess();saved=None;touched=False
original=0x2a2aaa;candidate=original|0x00100000
def write(v):
    assert v in (original,candidate)
    d=bytearray(saved);struct.pack_into('<II',d,0x30+0x170,0x823810,v)
    write_fb(SET,d);assert rpc('--vfe-set')==0;assert rpc('--vfe-status')==0
def state(label):
    print(json.dumps({'state':label,'registers':{hex(a):hex(p.read_reg(a)) for a in
        (0x823808,0x82380c,0x823810,0x823814,0x823818,0x82381c,0x823820,0x823824,0x823828,0x82382c)}}),flush=True)
try:
    heap_query(p);saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    assert (p.read_reg(0x823808),p.read_reg(0x82380c),p.read_reg(0x823810),p.read_reg(0x823814))==(0x900088,0x888888,original,0x330)
    state('original');touched=True;write(candidate);state('candidate')
finally:
    if saved is not None:
        if touched:write(original);assert p.read_reg(0x823810)==original;assert p.read_reg(0x823814)==0x330
        write_fb(SET,saved);assert rpc('--vfe-set')==0
    state('restored');heap_query(p);p.close()
