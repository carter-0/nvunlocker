import os,mmap,struct,json
from pathlib import Path
p=Path('/sys/bus/pci/devices/0000:01:00.0')
ident={k:(p/k).read_text().strip() for k in ['vendor','device','subsystem_vendor','subsystem_device']}
assert ident['vendor']=='0x10de' and ident['device']=='0x26b5',ident
fd=os.open(p/'resource0',os.O_RDONLY|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as m:
 print(json.dumps({'identity':ident,'registers':{hex(a):hex(struct.unpack_from('<I',m,a)[0]) for a in [0,0x820040,0x8203f0,0x823804,0x823818,0x82381c,0x823820]}},indent=2))
os.close(fd)
