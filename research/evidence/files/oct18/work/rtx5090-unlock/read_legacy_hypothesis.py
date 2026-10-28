#!/usr/bin/env python3
"""Read sparse BAR0 values. Offsets are hypotheses, NOT GB202 field definitions."""
import json,mmap,os,struct,time
from pathlib import Path
base=Path('/sys/bus/pci/devices/0000:00:07.0')
assert (base/'vendor').read_text().strip()=='0x10de'
assert (base/'device').read_text().strip()=='0x2b85'
addrs=[0x0,0x8203f0]+list(range(0x823800,0x823844,4))
fd=os.open(base/'resource0',os.O_RDONLY|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as bar:
 print(json.dumps({'time':time.time(),'hypothesis':'Legacy GA102 FEAT_OVR offsets; not authoritative GB202 definitions','hardware_writes':0,'registers':{f'0x{x:08x}':f'0x{struct.unpack_from("<I",bar,x)[0]:08x}' for x in addrs}},indent=2))
os.close(fd)
