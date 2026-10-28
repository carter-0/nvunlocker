"""Read the published GA100 PMU DMEM aperture; restore its cursor each batch."""
import ctypes as C
import json, mmap, os, struct
from pathlib import Path
from a100_rm import Session, BDF, NV2080_CTRL_GR_ROUTE_INFO

class Op(C.Structure):
    _fields_=[('op',C.c_uint8),('kind',C.c_uint8),('status',C.c_uint8),('quad',C.c_uint8),
              ('group',C.c_uint32),('subgroup',C.c_uint32),('offset',C.c_uint32),
              ('hi',C.c_uint32),('lo',C.c_uint32),('maskhi',C.c_uint32),('masklo',C.c_uint32)]
class Params(C.Structure):
    _fields_=[('client',C.c_uint32),('channel',C.c_uint32),('non_transactional',C.c_uint32),
              ('reserved',C.c_uint32*2),('count',C.c_uint32),('ops',C.c_uint64),
              ('route',NV2080_CTRL_GR_ROUTE_INFO)]

def main():
    s=Session()
    fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
    bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
    read=lambda a:struct.unpack_from('<I',bar,a)[0]
    old=read(0x10a1c0)
    size=(read(0x10a278)>>16)*256
    assert size==0x20000 and old>>16!=0xbadf,(size,hex(old))
    result=bytearray()
    try:
        for offset in range(0,size,1024):
            n=min(1024,size-offset)//4
            ops=(Op*(n+3))()
            ops[0].op=1;ops[0].offset=0x10a1c0
            ops[0].lo=0x02000000|offset;ops[0].masklo=0xffffffff
            ops[1].offset=0x10a1c0
            for o in ops[2:-1]:o.offset=0x10a1c4
            ops[-1].op=1;ops[-1].offset=0x10a1c0
            ops[-1].lo=old;ops[-1].masklo=0xffffffff
            status=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
            assert status==0 and all(o.status==0 for o in ops),(offset,status)
            assert ops[1].lo==0x02000000|offset,hex(ops[1].lo)
            assert read(0x10a1c0)==old
            result.extend(struct.pack('<'+'I'*n,*[o.lo for o in ops[2:-1]]))
        Path('pmu-dmem.bin').write_bytes(result)
        regs={hex(a):hex(read(a)) for a in [0x10a044,0x10a108,0x10a480,
            0x10a4c8,0x10a4cc,0x10a7b0]+list(range(0x10a800,0x10a840,4))}
        heap=(C.c_uint32*3)(0x29,0,0)
        hs=s.control(0x20803101,heap)
        print(json.dumps({'bytes':len(result),'nonzero':sum(x!=0 for x in result),
            'registers':regs,'heap':[hs,*heap]}),flush=True)
    finally:
        if read(0x10a1c0)!=old:
            ops=(Op*1)();ops[0].op=1;ops[0].offset=0x10a1c0
            ops[0].lo=old;ops[0].masklo=0xffffffff
            s.control(0x20800122,Params(count=1,ops=C.addressof(ops)))
        assert read(0x10a1c0)==old
        bar.close();os.close(fd);s.close()

if __name__=='__main__':main()
