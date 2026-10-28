#!/usr/bin/env python3
import os,mmap,json
fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDONLY|os.O_SYNC)
m=mmap.mmap(fd,0x900000,access=mmap.ACCESS_READ);v=memoryview(m).cast('I')
print(json.dumps({hex(a):hex(v[a//4]) for a in [0x8f1f04,0x8f1f84,0x8f1f10,0x8f1f90,0x823804,0x82381c,0x823820]},sort_keys=True))
v.release();m.close();os.close(fd)
