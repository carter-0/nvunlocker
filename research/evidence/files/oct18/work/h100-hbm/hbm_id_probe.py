"""Bounded active-FBPA HBM DEVICE_ID probe, restoring temperature-read setup.

JEDEC HBM2 DEVICE_ID is opcode 0x0e; selector 0xf addresses all channels.
The NVIDIA bridge MODE=82 interpretation is a hypothesis corroborated by
independent GA100 DEVICE_ID captures. Never send reset, MBIST or repair opcodes.
"""
import json,mmap,os,struct,time
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
p=PmuAccess();fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
b=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
base=0x900000
def rd(a):return struct.unpack_from('<I',b,a)[0]
def wr(a,v):struct.pack_into('<I',b,a,v);return rd(a)
def snap(label):print(json.dumps({'label':label,'regs':{hex(o):hex(rd(base+o)) for o in range(0x3cb4,0x3ccc,4)}}),flush=True)
old_i=rd(base+0x3cb4);old_m=rd(base+0x3cb8)
try:
    heap_query(p);assert (old_i,old_m)==(15,8),(old_i,old_m)
    snap('before')
    result=wr(base+0x3cb4,0xf0e)
    print('instruction_readback',hex(result),flush=True)
    if result==0xf0e:
        print('mode_readback',hex(wr(base+0x3cb8,82)),flush=True)
        for i in range(3):
            time.sleep(.001);snap('id '+str(i))
finally:
    # Restore the previously running read-only temperature instruction.
    if rd(base+0x3cb4)!=old_i:wr(base+0x3cb4,old_i)
    if rd(base+0x3cb8)!=old_m:wr(base+0x3cb8,old_m)
    snap('restored');b.close();os.close(fd)
    try:heap_query(p)
    finally:p.close()
