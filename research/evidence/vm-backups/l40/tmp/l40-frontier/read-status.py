import mmap,os,struct,time
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as b:
 print({hex(a):hex(struct.unpack_from('<I',b,a)[0]) for a in [0x820040,0x8203f0,0x823804,0x823814,0x823818,0x82381c,0x823820,0x823828]},flush=True)
os.close(fd)
