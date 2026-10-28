#!/usr/bin/env python3
import os,mmap,struct,json,pathlib,hashlib
p='/sys/bus/pci/devices/0000:00:07.0/resource0';off=0x300000;n=4096
fd=os.open(p,os.O_RDONLY|os.O_SYNC)
m=mmap.mmap(fd,off+n,access=mmap.ACCESS_READ)
v=memoryview(m).cast('I')
b=b''.join(struct.pack('<I',v[(off+i)//4]) for i in range(0,n,4))
v.release();m.close();os.close(fd)
pathlib.Path('/root/tensor-unlock/vbios-comparison/prom-head.bin').write_bytes(b)
print(json.dumps(dict(method='Aligned 32-bit read-only PROM aperture read',bar=p,offset=off,size=n,head=b[:128].hex(),sha256=hashlib.sha256(b).hexdigest()),indent=2))
