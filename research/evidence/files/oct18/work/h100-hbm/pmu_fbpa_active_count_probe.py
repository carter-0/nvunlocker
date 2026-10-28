"""Briefly request FBPA active FBP count through PMU VFE and restore it.

Only exact H100 baseline is accepted. --count 10 is a same-value control;
--count 12 requests all 12 FBP groups; --count 9 tests lower-bound writability.
"""
import argparse
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

parser = argparse.ArgumentParser()
parser.add_argument('--unit', choices=('fbpa','fbpa_channels','fbhub'), default='fbpa')
parser.add_argument('--count', type=int, required=True)
args = parser.parse_args()
if args.unit=='fbpa':
    assert args.count in (9,10,12)
    COUNT, PLM, LTC_COUNT = 0x9a0164, 0x9a0168, 0x100800
    BASELINE = (10, 0xffffffcf, 20)
elif args.unit=='fbpa_channels':
    assert args.count in (19,20,24)
    COUNT, PLM, LTC_COUNT = 0x9a016c, 0x9a0170, 0x9a0164
    BASELINE = (20, 0xffffffcf, 10)
else:
    assert args.count in (19,20,24)
    COUNT, PLM, LTC_COUNT = 0x100800, 0x100b10, 0x100ec0
    BASELINE = (20, 0xffffff8f, 0x40000014)

def rpc(option):
    for attempt in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', option],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0:
            return
        before_submit = ('queue moved before submit' in r.stderr or
                         ('AssertionError' in r.stderr and 'submit' not in r.stdout))
        if not before_submit:
            raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)

def slot(data, number, steps):
    off = 0x30 + number*0x1e0
    e = bytearray(data[off:off+0x1e0])
    assert e[0] == 7 and 1 <= len(steps) <= 3
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152] = bytes(5)
    e[0x15c:] = bytes(0x1e0-0x15c)
    e[0x160] = len(steps)
    for n,(addr,value) in enumerate(steps):
        pos=0x164+n*20
        e[pos]=1 if value is None else 2
        e[pos+4:pos+6]=bytes((0,31) if value is None else (31,31))
        struct.pack_into('<III',e,pos+8,addr,0 if value is None else addr,
                         0 if value is None else value)
    e[0x1a0]=1;e[0x1a4]=1
    e[0x1a8:0x1aa]=bytes((0,31))
    struct.pack_into('<I',e,0x1ac,0x148c)
    data[off:off+0x1e0]=e

p=PmuAccess()
saved=status_saved=None
submitted=False
try:
    heap_query(p)
    before=tuple(p.read_reg(x) for x in (COUNT,PLM,LTC_COUNT))
    assert before == BASELINE, tuple(map(hex,before))
    assert p.read_reg(0x820c14)==0xc03000
    assert p.read_reg(0x10a7b0)==0
    saved=read_fb(p,SET,SIZE)
    status_saved=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    b=bytearray(saved)
    slot(b,4,((COUNT,None),))
    slot(b,5,((COUNT,args.count),(COUNT,None)))
    slot(b,7,((LTC_COUNT,None),))
    slot(b,9,((COUNT,BASELINE[0]),(COUNT,None)))
    slot(b,11,((COUNT,None),))
    write_fb(SET,b)
    submitted=True
    rpc('--vfe-set')
    assert p.read_reg(0x10a7b0)==0
    rpc('--vfe-status')
    samples={}
    for n in (4,5,7,9,11):
        raw=read_fb(p,STATUS+0x30+n*0x30,0x30)
        samples[str(n)]=hex(struct.unpack_from('<I',raw,0x18)[0])
    after=tuple(p.read_reg(x) for x in (COUNT,PLM,LTC_COUNT))
    print(json.dumps({'unit':args.unit,'requested_count':args.count,'before':list(map(hex,before)),
                      'samples':samples,'after':list(map(hex,after)),
                      'pmu_error':hex(p.read_reg(0x10a7b0))}),flush=True)
    assert after==BASELINE, tuple(map(hex,after))
finally:
    if saved is not None:
        # The count restore is also present in slot 9, inside the first RPC.
        # Re-run a sole restore if that RPC failed before completing.
        if p.read_reg(COUNT)!=BASELINE[0] and p.read_reg(0x10a7b0)==0:
            recovery=bytearray(saved)
            slot(recovery,9,((COUNT,BASELINE[0]),))
            write_fb(SET,recovery)
            rpc('--vfe-set')
        write_fb(SET,saved)
        if submitted and p.read_reg(0x10a7b0)==0:
            rpc('--vfe-set')
    if status_saved is not None:
        write_fb(STATUS,status_saved)
    try:
        print(json.dumps({'final_count':hex(p.read_reg(COUNT)),
                          'final_plm':hex(p.read_reg(PLM)),
                          'pmu_error':hex(p.read_reg(0x10a7b0))}),flush=True)
        if p.read_reg(0x10a7b0)==0:
            heap_query(p)
    finally:
        p.close()
