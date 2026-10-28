"""Read-only comparison of per-FBPA config and candidate HBM test-status offsets."""
import ctypes as C,json,mmap,os,struct
from access import Session
s=Session();fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
try:
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
        offsets=(0x200,0x204,0x20c,0x3cb4,0x3cb8,0x3cbc,0x3cc0,0x3cc4,0x3cc8)
        for fbpa in (0,1,10,11,12,13,20,21,22,23):
            vals={hex(x):hex(struct.unpack_from('<I',bar,0x900000+fbpa*0x4000+x)[0]) for x in offsets}
            print(json.dumps({'fbpa':fbpa,'registers':vals}),flush=True)
finally:os.close(fd);s.close()
