"""Issue only the HBM2 read-only DEVICE_ID instruction through PMU VFE."""
import argparse,json,struct,subprocess,time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,STATUS,SIZE,write_fb
ap=argparse.ArgumentParser();ap.add_argument('--atomic',action='store_true');ap.add_argument('--atomic-control',action='store_true');args=ap.parse_args()
p=PmuAccess();saved=ss=None
I,M=0x903cb4,0x903cb8
def rpc(arg):
    for attempt in range(4):
        r=subprocess.run(['python3','pmu_raw_rpc.py',arg],capture_output=True,text=True,timeout=15)
        if r.returncode==0:return
        if 'queue moved before submit' not in r.stderr:raise RuntimeError(r.stdout+r.stderr)
    raise RuntimeError(r.stdout+r.stderr)
def write(addr,val):
    assert (addr==I and val in (0xf,0xf0e)) or (addr==M and val in (8,82))
    b=bytearray(saved);o=0x30+9*0x1e0;e=bytearray(b[o:o+0x1e0]);assert e[0]==7
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152]=bytes(5);e[0x15c:]=bytes(0x1e0-0x15c)
    for s in (0x160,0x1a0):
        e[s]=1;e[s+4]=1;e[s+8:s+10]=bytes((0,31));struct.pack_into('<I',e,s+12,addr)
    e[0x164]=2;struct.pack_into('<II',e,0x170,addr,val)
    b[o:o+0x1e0]=e;write_fb(SET,b);rpc('--vfe-set');rpc('--vfe-status')
    raw=read_fb(p,STATUS+0x30+9*0x30,0x30)
    print(json.dumps({'write_address':hex(addr),'requested':hex(val),
                      'immediate_pmu_read':hex(struct.unpack_from('<I',raw,0x18)[0])}),flush=True)
def snap(label):
    print(json.dumps({'label':label,'regs':{hex(a):hex(p.read_reg(a)) for a in range(I,I+24,4)},'pmu_error':hex(p.read_reg(0x10a7b0))}),flush=True)
def atomic_read():
    b=bytearray(saved);o=0x30+9*0x1e0;e=bytearray(b[o:o+0x1e0]);assert e[0]==7
    struct.pack_into('<ff',e,4,0.,4294967296.)
    e[0x14d:0x152]=bytes(5);e[0x15c:]=bytes(0x1e0-0x15c)
    e[0x160]=3
    instruction,mode=(15,8) if args.atomic_control else (0xf0e,82)
    print(json.dumps({'atomic-control':args.atomic_control,'instruction':hex(instruction),'mode':hex(mode)}),flush=True)
    for n,(data,idx,val,low,high) in enumerate(((I,I,instruction,0,0),(M,M,mode,0,0),(0x903cbc,0,0,0,29))):
        off=0x164+n*20;e[off]=2 if idx else 1;e[off+4:off+6]=bytes((low,high))
        struct.pack_into('<III',e,off+8,data,idx,val)
    e[0x1a0]=1;e[0x1a4]=1;e[0x1a8:0x1aa]=bytes((0,31));struct.pack_into('<I',e,0x1ac,0x148c)
    b[o:o+0x1e0]=e;write_fb(SET,b);rpc('--vfe-set')
    for n in range(3):
        rpc('--vfe-status')
        raw=read_fb(p,STATUS+0x30+9*0x30,0x30)
        value=struct.unpack_from('<I',raw,0x18)[0]
        print(json.dumps({'atomic_sample':n,'raw':hex(value),'possible_data_low30':hex(value>>2),'status_words':[hex(x) for x in struct.unpack('<12I',raw)]}),flush=True)
try:
    heap_query(p);saved=read_fb(p,SET,SIZE);ss=read_fb(p,STATUS,0x3000)
    assert saved[:12]==bytes.fromhex('02ff190013000000ffff0700')
    assert (p.read_reg(I),p.read_reg(M))==(15,8)
    snap('before')
    if args.atomic or args.atomic_control:atomic_read();snap('atomic complete')
    else:
        write(I,0xf0e);snap('instruction')
        if p.read_reg(I)==0xf0e:
            write(M,82);snap('device-id')
finally:
    try:
        if saved is not None and p.read_reg(0x10a7b0)==0:
            if p.read_reg(I)!=15:write(I,15)
            if p.read_reg(M)!=8:write(M,8)
    finally:
        if saved is not None:
            write_fb(SET,saved)
            if p.read_reg(0x10a7b0)==0:rpc('--vfe-set')
        if ss is not None:write_fb(STATUS,ss)
        snap('restored');p.close()
