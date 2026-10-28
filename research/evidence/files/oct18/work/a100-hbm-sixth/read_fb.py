"""Inspect a bounded GPU framebuffer range via the published PRAMIN window."""
import argparse,ctypes as C,json,mmap,os,struct
from pathlib import Path
from a100_rm import Session,BDF
from read_dmem import Op,Params

def read_fb(s,bar,phys,size):
    assert phys%4==size%4==0 and 0<=phys<phys+size<=0x1400000000
    assert size<=0x300000
    # The live PMU code image is protected. Reading it returned BAD0ACxx
    # poison and was followed by loss of NVML device access; do not repeat.
    assert not (phys < 0x13f5720000 and phys+size > 0x13f56e0000), 'protected PMU firmware region'
    read=lambda a:struct.unpack_from('<I',bar,a)[0]
    old=read(0x1700)
    assert old>>16!=0xbadf
    data=bytearray()
    try:
        while len(data)<size:
            ptr=phys+len(data)
            n=min(1024,0x10000-(ptr&0xffff),size-len(data))//4
            ops=(Op*(n+3))()
            ops[0].op=1;ops[0].offset=0x1700
            ops[0].lo=ptr>>16;ops[0].masklo=0xffffffff
            ops[1].offset=0x1700
            for i,o in enumerate(ops[2:-1]):o.offset=0x700000+(ptr&0xffff)+4*i
            ops[-1].op=1;ops[-1].offset=0x1700
            ops[-1].lo=old;ops[-1].masklo=0xffffffff
            status=s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
            assert status==0 and all(o.status==0 for o in ops),(hex(ptr),status,[o.status for o in ops])
            assert ops[1].lo==ptr>>16,(hex(ops[1].lo),hex(ptr))
            assert read(0x1700)==old
            data.extend(struct.pack('<'+'I'*n,*[o.lo for o in ops[2:-1]]))
        return bytes(data)
    finally:
        if read(0x1700)!=old:
            ops=(Op*1)();ops[0].op=1;ops[0].offset=0x1700
            ops[0].lo=old;ops[0].masklo=0xffffffff
            s.control(0x20800122,Params(count=1,ops=C.addressof(ops)))
        assert read(0x1700)==old

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('phys',type=lambda s:int(s,0))
    ap.add_argument('size',type=lambda s:int(s,0));ap.add_argument('output',type=Path)
    args=ap.parse_args();s=Session()
    fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
    bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
    try:
        data=read_fb(s,bar,args.phys,args.size);args.output.write_bytes(data)
        print(json.dumps({'address':hex(args.phys),'bytes':len(data),'first64':data[:64].hex()}),flush=True)
    finally:bar.close();os.close(fd);s.close()
