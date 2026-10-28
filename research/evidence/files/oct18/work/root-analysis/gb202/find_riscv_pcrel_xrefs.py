#!/usr/bin/env python3
from pathlib import Path
import struct,sys
from capstone import *
p=Path(sys.argv[1]).read_bytes()
base=int(sys.argv[2],0); limit=int(sys.argv[3],0); targets=[int(x,0) for x in sys.argv[4:]]
md=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64|CS_MODE_RISCVC); md.detail=True
for target in targets:
 print('TARGET',hex(target))
 hits=[]
 for off in range(0,min(limit,len(p))-3,2):
  w=struct.unpack_from('<I',p,off)[0]
  if w & 0x7f != 0x17: continue
  rd=(w>>7)&31
  imm=w&0xfffff000
  if imm&0x80000000: imm-=1<<32
  pc=base+off
  hi=pc+imm
  delta=target-hi
  if -2048 <= delta <= 2047:
   hits.append((off,rd,hi,delta))
 for off,rd,hi,delta in hits:
  start=max(0,off-16); code=p[start:off+48]
  print('candidate off',hex(off),'pc',hex(base+off),'rd',rd,'hi',hex(hi),'lo',delta)
  for ins in md.disasm(code,base+start):
   mark='>>' if ins.address==base+off else '  '
   print(mark,hex(ins.address),ins.mnemonic,ins.op_str,ins.bytes.hex())
 print('count',len(hits))
