"""Momentarily test the volatile software-override enable; restore immediately.

No fuse sensing/programming commands or OTP registers are written.
"""
import ctypes as C,json,mmap,os,struct
from a100_rm import Session,BDF
from read_dmem import Op,Params
s=Session();fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
gate=0x820040
watch=[gate,0x820084,0x8200f8,0x82013c,0x820938,0x820d38,0x820c18,0x820c1c]
before={a:read(a) for a in watch}
assert before[gate]==0 and before[0x820938]==0 and before[0x820d38]==0x12
def batch(spec):
    ops=(Op*len(spec))()
    for o,(a,v) in zip(ops,spec):
        o.offset=a
        if v is not None:
            assert a==gate and v in (0,1)
            o.op=1;o.lo=v;o.masklo=0xffffffff
    code=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    return code,ops
try:
    code,ops=batch([(gate,1)]+[(a,None) for a in watch]+[(gate,0),(gate,None)])
    print(json.dumps({'before':{hex(a):hex(v) for a,v in before.items()},'control_status':code,
        'ops':[{'addr':hex(o.offset),'status':o.status,'value':hex(o.lo)} for o in ops]}),flush=True)
finally:
    if read(gate)!=0:batch([(gate,0)])
    after={a:read(a) for a in watch}
    print(json.dumps({'after':{hex(a):hex(v) for a,v in after.items()},'restored':after==before}),flush=True)
    assert after==before
    bar.close();os.close(fd);s.close()
