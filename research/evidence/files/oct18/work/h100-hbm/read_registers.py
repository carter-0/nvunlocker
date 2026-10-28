"""Read only the identified GH100 fuse/config registers; no writes."""
import ctypes as C
import json
import mmap
import os
import struct

nv=C.CDLL('libnvidia-ml.so.1');assert nv.nvmlInit_v2()==0
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
try:
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
        addresses=(0,0x820000,0x820040,0x820084,0x820368,0x82036c,0x820814,0x820c14,0x820c18,0x820c1c,0x2243c,0x22458)
        print(json.dumps({hex(a):hex(struct.unpack_from('<I',bar,a)[0]) for a in addresses}))
        for i in range(24):
            address=0x900000+i*0x4000+0x20c
            print(json.dumps({'fbpa':i,'cstatus_address':hex(address),'cstatus':hex(struct.unpack_from('<I',bar,address)[0])}))
finally:
    os.close(fd);nv.nvmlShutdown()
