"""Probe the PMU's documented MMIO address latch, then a known read if writable."""
import ctypes as C,json,mmap,os,struct,time
from a100_rm import Session,BDF
from read_dmem import Op,Params
s=Session();fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
ADDR,DATA,CTL,ERR=0x10a7a0,0x10a7a4,0x10a7ac,0x10a7b0
old={a:read(a) for a in (ADDR,DATA,CTL,ERR)}
assert old=={ADDR:0,DATA:0,CTL:0,ERR:0},old
def batch(spec):
    ops=(Op*len(spec))()
    for o,(a,v) in zip(ops,spec):
        assert a in (ADDR,DATA,CTL,ERR)
        o.offset=a
        if v is not None:
            assert (a==ADDR and v in (0,0x820d38) or a==CTL and v in (0,0x100f1) or a==DATA and v==0)
            o.op=1;o.lo=v;o.masklo=0xffffffff
    code=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    assert code==0 and all(o.status==0 for o in ops),(code,[o.status for o in ops])
    return [o.lo for o in ops]
try:
    vals=batch([(ADDR,0x820d38),(ADDR,None),(ADDR,0)])
    print(json.dumps({'address_latch':list(map(hex,vals))}),flush=True)
    if vals[1]==0x820d38:
        vals=batch([(ADDR,0x820d38),(CTL,0x100f1),(CTL,None),(DATA,None),(ERR,None)])
        deadline=time.monotonic()+.1
        while read(CTL)&0x1000 and time.monotonic()<deadline:time.sleep(.001)
        print(json.dumps({'read_request':list(map(hex,vals)),
            'after':{hex(a):hex(read(a)) for a in (ADDR,DATA,CTL,ERR)},'expected':hex(read(0x820d38))}),flush=True)
    else:print('Address latch ignored the write; no request submitted.',flush=True)
finally:
    if read(CTL)&0x1000:raise RuntimeError('MMIO engine remained busy; reset is required')
    batch([(ADDR,0),(DATA,0),(CTL,0)])
    print(json.dumps({'restored':{hex(a):hex(read(a)) for a in (ADDR,DATA,CTL,ERR)}}),flush=True)
    bar.close();os.close(fd);s.close()
