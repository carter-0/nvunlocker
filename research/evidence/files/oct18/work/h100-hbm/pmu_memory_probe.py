"""Test the proven PMU index-write against one volatile memory-disable control."""
import argparse,ctypes as C,json,struct,subprocess
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,STATUS,SIZE,write_fb
from access import RegOp,RegParams
ap=argparse.ArgumentParser();ap.add_argument('target',choices=['status','gate','ctrl','disable']);a=ap.parse_args()
target,value={'status':(0x820c14,0xc00000),'gate':(0x820040,1),'ctrl':(0x820814,0xc03000),'disable':(0x820084,0)}[a.target]
p=PmuAccess();saved=status_saved=None;original=None;ctrl_original=None;submitted=False

def rpc(action):
    for attempt in range(4):
        r=subprocess.run(['/usr/bin/python3','pmu_raw_rpc.py',action],capture_output=True,text=True,timeout=15)
        if r.returncode==0:return
        if 'queue moved before submit' not in r.stderr:raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)
def snapshot(label):
    print(json.dumps({'label':label,'registers':{hex(x):hex(p.read_reg(x)) for x in [0x820040,0x820084,0x820814,0x820c14,0x820c1c,0x93020c,0x93420c,0x95820c,0x95c20c]}}),flush=True)
def write(addr,val):
    b=bytearray(saved);off=0x30+9*0x1e0;e=bytearray(saved[off:off+0x1e0]);assert e[0]==7
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152]=bytes(5);e[0x15c:]=bytes(0x1e0-0x15c)
    for section in (0x160,0x1a0):
        e[section]=1;e[section+4]=1;e[section+8:section+10]=bytes((0,31));struct.pack_into('<I',e,section+12,addr)
    e[0x164]=2;struct.pack_into('<II',e,0x170,addr,val)
    b[off:off+0x1e0]=e;write_fb(SET,b);rpc('--vfe-set');rpc('--vfe-status')
try:
    heap_query(p);saved=read_fb(p,SET,SIZE);status_saved=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    original=p.read_reg(target)
    assert original=={'status':0xc03000,'gate':0,'ctrl':0,'disable':1}[a.target],hex(original)
    snapshot('before');submitted=True
    if a.target in ('gate','disable'):
        ctrl_original=p.read_reg(0x820814)
        write(0x820814,0xc03000)
        assert p.read_reg(0x820814)==0xc03000
        snapshot('controller mask preserved before override gate')
    write(target,value);snapshot('after request '+hex(value))
finally:
    if saved is not None:
        if original is not None and p.read_reg(target)!=original:
            try:write(target,original)
            except Exception as e:print('PMU restore failed',repr(e),flush=True)
        if ctrl_original is not None and p.read_reg(0x820814)!=ctrl_original:
            try:write(0x820814,ctrl_original)
            except Exception as e:
                print('PMU CTRL restore unavailable; using RM regops',repr(e),flush=True)
                op=RegOp(regOp=1,regOffset=0x820814,regValueLo=ctrl_original,regAndNMaskLo=0xffffffff)
                par=RegParams(regOpCount=1,regOps=C.addressof(op))
                p.s.control(0x20800122,par)
        write_fb(SET,saved)
        if submitted:
            try:rpc('--vfe-set')
            except Exception as e:print('table bytes restored but SET failed',repr(e),flush=True)
    if status_saved is not None:write_fb(STATUS,status_saved)
    snapshot('restored')
    try:heap_query(p)
    finally:p.close()
