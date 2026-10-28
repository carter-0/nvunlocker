"""Single-field PMU write/read/restore probe; no fuse programming commands."""
import argparse
import json
import struct
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc

ap=argparse.ArgumentParser()
ap.add_argument('target',choices=['sw_override','mig_disable','gpc_disable','lts_disable'])
args=ap.parse_args()
addr,expected,value={'sw_override':(0x820040,0,1),'mig_disable':(0x82029c,1,0),
                     'gpc_disable':(0x820c1c,2,0),
                     'lts_disable':(0x822900,0x12,0)}[args.target]
p=PmuAccess();saved=None;original=None
def snapshot(label):
    print(json.dumps({'label':label,'target':hex(addr),'registers':{hex(a):hex(p.read_reg(a)) for a in
        (addr,0x820040,0x820084,0x82029c,0x820c1c,0x82381c,0x823820,
         0x140480,0x142480,0x17e480)}}),flush=True)
def write_value(v):
    modified=bytearray(saved)
    struct.pack_into('<II',modified,0x30+0x170,addr,v)
    write_fb(SET,modified)
    assert rpc('--vfe-set')==0
    assert rpc('--vfe-status')==0
try:
    heap_query(p)
    saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    original=p.read_reg(addr)
    assert original==expected,hex(original)
    snapshot('original')
    write_value(value)
    snapshot('request '+hex(value))
finally:
    if saved is not None:
        if original is not None:
            write_value(original)
            assert p.read_reg(addr)==original
            snapshot('restored')
        write_fb(SET,saved)
        assert rpc('--vfe-set')==0
    heap_query(p)
    p.close()
