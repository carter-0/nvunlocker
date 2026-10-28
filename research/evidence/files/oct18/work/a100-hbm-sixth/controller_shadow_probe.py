"""Test whether a volatile controller override accepts the existing disable mask."""
import ctypes as C,json,mmap,os,struct
from a100_rm import Session,BDF
from read_dmem import Op,Params
s=Session();fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
ctrl,statusreg=0x820938,0x820d38
old=read(ctrl);existing=read(statusreg)
assert old==0 and existing==0x12 and read(0x820040)==0
def batch(spec):
    ops=(Op*len(spec))()
    for o,(a,v) in zip(ops,spec):
        o.offset=a
        if v is not None:
            assert a==ctrl and v in (old,existing)
            o.op=1;o.lo=v;o.masklo=0xffffffff
    code=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    return code,ops
try:
    code,ops=batch([(ctrl,existing),(ctrl,None),(statusreg,None),(ctrl,old),(ctrl,None)])
    print(json.dumps({'control_status':code,'ops':[{'addr':hex(o.offset),'status':o.status,'value':hex(o.lo)} for o in ops],
        'effective':hex(read(statusreg)),'sw_enable':hex(read(0x820040))}),flush=True)
finally:
    if read(ctrl)!=old:batch([(ctrl,old)])
    assert read(ctrl)==old and read(statusreg)==existing
    print('controller restored',flush=True)
    bar.close();os.close(fd);s.close()
