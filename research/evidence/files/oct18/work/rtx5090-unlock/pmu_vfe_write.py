"""Use the initialized type7 variable's indexed descriptor for bounded tests."""
import argparse
import struct
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,STATUS,write_fb,rpc

TARGETS = {'scratch': (0x148c,0x50905124), 'ss0': (0x82381c,0x88888888),
           'ss1': (0x823820,8), 'mask': (0x823804,0xffffffff)}

ap=argparse.ArgumentParser()
ap.add_argument('target',choices=TARGETS)
ap.add_argument('--stock',action='store_true')
args=ap.parse_args()
addr,value=TARGETS[args.target]
if args.stock:
    assert args.target in ('ss0','ss1')
    value={'ss0':0x73776045,'ss1':0x5007}[args.target]
p=PmuAccess()
saved=None
try:
    heap_query(p)
    saved=read_fb(p,SET,SIZE)
    assert saved[:12]==bytes.fromhex('02ff19004b000000ffffffff')
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    original=p.read_reg(addr)
    print('target',hex(addr),'before',hex(original),'requested',hex(value),flush=True)
    modified=bytearray(saved)
    struct.pack_into('<II',modified,0x30+0x170,addr,value)
    write_fb(SET,modified)
    print('SET-status',hex(rpc('--vfe-set')),flush=True)
    print('GET-status',hex(rpc('--vfe-status')),flush=True)
    time.sleep(.1)
    after=p.read_reg(addr)
    print('target-after',hex(after),flush=True)
    expected=0x88888088 if args.target=='ss0' and not args.stock else value
    assert after==expected, (hex(after),hex(expected))
    print('variable0-status',read_fb(p,STATUS+0x30,0x30).hex(),flush=True)
    print('selectors',hex(p.read_reg(0x82381c)),hex(p.read_reg(0x823820)),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        try: print('restore-descriptor-status',hex(rpc('--vfe-set')),flush=True)
        except Exception as exc: print('restore descriptor RPC failed',str(exc),flush=True)
    heap_query(p)
    p.close()
