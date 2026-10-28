"""Test existing controller-disable masks while the volatile override gate is on."""
import argparse,ctypes as C,json,mmap,os,struct
from a100_rm import Session,BDF
from read_dmem import Op,Params
ap=argparse.ArgumentParser();ap.add_argument('--firmware-gate',action='store_true')
args=ap.parse_args()
s=Session();fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
pairs=[(0x820814,0x820c14,0x30c),(0x820818,0x820c18,0x30c),(0x820938,0x820d38,0x12)]
watch=[0x820040,0x820084,0x82013c,0x820c1c]+[a for c,r,v in pairs for a in (c,r)]
before={a:read(a) for a in watch}
assert before[0x820040]==0
assert before[0x82013c]==0
assert all(before[c]==0 and before[r]==v for c,r,v in pairs)
allow={0x820040:(0,1),**{c:(0,v) for c,r,v in pairs}}
if args.firmware_gate:allow[0x82013c]=(0,1)
def batch(spec):
    ops=(Op*len(spec))()
    for o,(a,v) in zip(ops,spec):
        o.offset=a
        if v is not None:
            assert a in allow and v in allow[a]
            o.op=1;o.lo=v;o.masklo=0xffffffff
    code=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    return code,ops
try:
    spec=[(0x820040,1),(0x820040,None)]
    if args.firmware_gate:spec += [(0x82013c,1),(0x82013c,None),(0x820d38,None),(0x820c1c,None)]
    for c,r,v in pairs:spec += [(c,v),(c,None),(r,None)]
    spec += [(c,0) for c,r,v in reversed(pairs)]
    if args.firmware_gate:spec += [(0x82013c,0),(0x82013c,None)]
    spec += [(0x820040,0)]
    code,ops=batch(spec)
    print(json.dumps({'control_status':code,'ops':[{'addr':hex(o.offset),'status':o.status,'value':hex(o.lo)} for o in ops]}),flush=True)
finally:
    restore=[(c,0) for c,r,v in reversed(pairs) if read(c)!=0]
    if restore:batch(restore)
    if args.firmware_gate and read(0x82013c)!=0:batch([(0x82013c,0)])
    if read(0x820040)!=0:batch([(0x820040,0)])
    after={a:read(a) for a in watch}
    print(json.dumps({'after':{hex(a):hex(v) for a,v in after.items()},'restored':after==before}),flush=True)
    assert after==before
    bar.close();os.close(fd);s.close()
