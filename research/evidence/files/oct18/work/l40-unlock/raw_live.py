import os,mmap,ctypes as C
p='/sys/bus/pci/devices/0000:01:00.0'
assert open(p+'/device').read().strip()=='0x26b5'
f=os.open(p+'/resource0',os.O_RDWR|os.O_SYNC)
with mmap.mmap(f,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as m:
 assert C.c_uint32.from_buffer(m,0x823804).value==0xffffffff
 C.c_uint32.from_buffer(m,0x823820).value=8
 C.c_uint32.from_buffer(m,0x82381c).value=0x88888888
os.close(f)
