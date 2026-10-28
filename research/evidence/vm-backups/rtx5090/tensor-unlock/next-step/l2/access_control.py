"""Bounded PL0-write permission for LTC registers, preserving all other bits."""
import argparse,json,struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc

ap=argparse.ArgumentParser();ap.add_argument('mode',choices=('enable','restore'));mode=ap.parse_args().mode
p=PmuAccess();saved=None;original=None;applied=False
unicast=[0x140390+0x2000*i for i in range(16)]
target=0xffffffdf if mode=='enable' else 0xffffffcf
def write(value):
    assert value in (0xffffffcf,0xffffffdf)
    modified=bytearray(saved)
    struct.pack_into('<II',modified,0x30+0x170,0x17e390,value)
    write_fb(SET,modified);assert rpc('--vfe-set')==0;assert rpc('--vfe-status')==0
try:
    heap_query(p);saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    assert (p.read_reg(0x823808),p.read_reg(0x82381c),p.read_reg(0x823820))==(0x900088,0x88888088,8)
    original=p.read_reg(0x17e390);assert original in (0xffffffcf,0xffffffdf)
    assert all(p.read_reg(a)==original for a in unicast)
    if original!=target:write(target)
    actual=[p.read_reg(a) for a in unicast]
    print(json.dumps({'mode':mode,'requested':hex(target),'unicast':[hex(x) for x in actual]}),flush=True)
    assert all(x==target for x in actual);applied=True
finally:
    if saved is not None:
        if original is not None and not applied:write(original)
        write_fb(SET,saved);assert rpc('--vfe-set')==0
    heap_query(p);p.close()
