"""Read-only comparison of per-FBPA config and candidate HBM test-status offsets."""
import ctypes as C,json,mmap,os,struct
from access import Session
s=Session();fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
try:
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
        offsets=(0x3cbc,0x3cc4)
        for fbpa in range(24):
            vals={hex(x):hex(struct.unpack_from('<I',bar,0x900000+fbpa*0x4000+x)[0]) for x in offsets}
            print(json.dumps({'fbpa':fbpa,'registers':vals}),flush=True)
finally:os.close(fd);s.close()
