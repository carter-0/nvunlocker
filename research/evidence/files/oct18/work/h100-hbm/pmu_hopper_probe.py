"""Read PMU queue registers around a native heap query; no MMIO writes."""
import ctypes as C
import json,mmap,os,struct
from access import Session
p=Session();fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
addresses=(0x10a108,0x10a040,0x10a044,0x10a1c0,0x10a7b0,0x10a800,0x10a820,0x10a4c8,0x10a4cc)
def snapshot():return {hex(a):hex(struct.unpack_from('<I',bar,a)[0]) for a in addresses}
try:
    print(json.dumps({'before':snapshot()}),flush=True)
    b=(C.c_uint32*3)(0x29,0,0);s=p.control(0x20803101,b)
    print(json.dumps({'query_status':s,'heap':list(b),'after':snapshot()}),flush=True)
finally:bar.close();os.close(fd);p.close()
