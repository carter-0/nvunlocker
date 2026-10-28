#!/usr/bin/env python3
import ctypes as C
import json
import mmap
import os
from pathlib import Path
import struct
import subprocess
import time

root=Path('/tmp/l40-validation')
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as bar:
 def read(a):return C.c_uint32.from_buffer(bar,a).value
 def write(a,v):C.c_uint32.from_buffer(bar,a).value=v
 ctl,data=0x10a1c8,0x10a1cc
 old=read(ctl)
 def capture(label):
  start=time.monotonic();buf=bytearray(0x80000)
  write(ctl,1<<25)
  for offset in range(0,len(buf),4):struct.pack_into('<I',buf,offset,read(data))
  (root/('pmu-'+label+'.bin')).write_bytes(buf)
  print(json.dumps({'capture':label,'bytes':len(buf),'seconds':time.monotonic()-start,'nonzero_words':sum(x[0]!=0 for x in struct.iter_unpack('<I',buf))}),flush=True)
  return buf
 try:
  a=capture('power300')
  subprocess.run(['nvidia-smi','-pl','250'],check=True)
  time.sleep(.3)
  b=capture('power250')
 finally:
  subprocess.run(['nvidia-smi','-pl','300'],check=False)
  write(ctl,old)
 candidates=[]
 for offset in range(0,len(a),4):
  before=struct.unpack_from('<I',a,offset)[0];after=struct.unpack_from('<I',b,offset)[0]
  if (before,after) in [(300000,250000),(300,250),(3000000,2500000),(300<<16,250<<16),(300<<8,250<<8)]:
   candidates.append({'offset':hex(offset),'before':before,'after':after})
 (root/'pmu-power-candidates.json').write_text(json.dumps(candidates,indent=2))
 print(json.dumps({'power_candidates':candidates}),flush=True)
