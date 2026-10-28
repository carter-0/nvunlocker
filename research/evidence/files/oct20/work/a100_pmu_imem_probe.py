"""Read-only instruction-window probe; never writes code or instruction tags."""
import ctypes as C,json,mmap,os,struct
from a100_rm import Session,BDF
from read_dmem import Op,Params
s=Session();fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
old=read(0x10a180);assert old==0,hex(old)
def batch(spec):
    ops=(Op*len(spec))()
    for o,(a,v) in zip(ops,spec):
        assert a in (0x10a180,0x10a184,0x10a188)
        o.offset=a
        if v is not None:
            assert a==0x10a180 and v in (0,0x02000000,0x02005900)
            o.op=1;o.lo=v;o.masklo=0xffffffff
    code=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    return code,ops
try:
    for offset in (0,0x5900):
        code,ops=batch([(0x10a180,0x02000000|offset),(0x10a180,None)]+
            [(0x10a184,None)]*16+[(0x10a180,None),(0x10a188,None),(0x10a180,0)])
        print(json.dumps({'offset':hex(offset),'status':code,'op_status':[o.status for o in ops],
            'selected_cursor':hex(ops[1].lo),'words':[hex(o.lo) for o in ops[2:18]],
            'ending_cursor':hex(ops[18].lo),'tag':hex(ops[19].lo)}),flush=True)
        assert read(0x10a180)==0
        if ops[1].lo!=(0x02000000|offset):break
finally:
    if read(0x10a180)!=old:batch([(0x10a180,old)])
    assert read(0x10a180)==old
    bar.close();os.close(fd);s.close()
