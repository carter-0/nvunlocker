"""Read PMU queue registers around a native heap query; no MMIO writes."""
import ctypes as C
import json,mmap,os,struct
from access import Session
p=Session();fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
addresses=(0x8f4040,0x8f4044,0x8f41c0,0x8f5420,0x8f6800,0x8f6820,0x8f64c8,0x8f64cc)
def snapshot():return {hex(a):hex(struct.unpack_from('<I',bar,a)[0]) for a in addresses}
try:
    print(json.dumps({'before':snapshot()}),flush=True)
    b=(C.c_uint32*3)(0x29,0,0);s=p.control(0x20803101,b)
    print(json.dumps({'query_status':s,'heap':list(b),'after':snapshot()}),flush=True)
finally:bar.close();os.close(fd);p.close()
