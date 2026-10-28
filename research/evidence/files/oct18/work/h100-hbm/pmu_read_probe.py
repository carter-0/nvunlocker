"""Read selected fuse/status registers using the existing unused VFE slot 9."""
import argparse,json,struct,subprocess
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,STATUS,SIZE,write_fb
ap=argparse.ArgumentParser();ap.add_argument('addresses',nargs='+',type=lambda x:int(x,0));a=ap.parse_args()
allowed={0x820040,0x820084,0x820368,0x82036c,0x820814,0x820c14,0x820c18,0x820c1c,0x820d38,0x823814,0x90020c,0x93020c,0x93420c,0x95820c,0x95c20c,
         0x10a100,0x10a240,0x10a250,0x10a600,0x10a604,0x10a608,0x10a60c,0x10a7a0,0x10a7a4,0x10a7a8,0x10a7ac,
         0x8f0388,0x8f0400,0x8f2ac8,0x8f2c20,0x8f2c24,0x8f2ca0,0x8f2ca4,0x8f2ae0,0x8f2ae4,
         0x8f2ae8,0x8f2af0}
assert set(a.addresses)<=allowed
p=PmuAccess();saved=ss=None;submitted=False

def rpc(x):
    for attempt in range(4):
        r=subprocess.run(['/usr/bin/python3','pmu_raw_rpc.py',x],capture_output=True,text=True,timeout=15)
        if r.returncode==0:return
        if 'queue moved before submit' not in r.stderr:raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)
try:
    heap_query(p);saved=read_fb(p,SET,SIZE);ss=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    for addr in a.addresses:
        entry=bytearray(saved[0x30+9*0x1e0:0x30+10*0x1e0]);assert entry[0]==7
        struct.pack_into('<ff',entry,4,0.,4294967296.)
        entry[0x14d:0x152]=bytes(5);entry[0x15c:]=bytes(0x1e0-0x15c)
        for section in (0x160,0x1a0):
            entry[section]=1;entry[section+4]=1;entry[section+8:section+10]=bytes((0,31));struct.pack_into('<I',entry,section+12,addr)
        b=bytearray(saved);b[0x30+9*0x1e0:0x30+10*0x1e0]=entry
        write_fb(SET,b);submitted=True;rpc('--vfe-set');rpc('--vfe-status')
        st=read_fb(p,STATUS+0x30+9*0x30,0x30)
        print(json.dumps({'address':hex(addr),'cpu':hex(p.read_reg(addr)),'status':st.hex(),'words':[hex(x) for x in struct.unpack('<12I',st)],'floats':struct.unpack('<12f',st)}),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if submitted:
            try:rpc('--vfe-set')
            except Exception as e:print('restore submit failed',repr(e),flush=True)
    if ss is not None:write_fb(STATUS,ss)
    try:heap_query(p)
    finally:p.close()
