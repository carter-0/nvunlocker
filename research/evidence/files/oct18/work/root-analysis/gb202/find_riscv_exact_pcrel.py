#!/usr/bin/env python3
from pathlib import Path
import struct,sys
from capstone import *
p=Path(sys.argv[1]).read_bytes(); base=int(sys.argv[2],0); limit=min(int(sys.argv[3],0),len(p)); targets={int(x,0) for x in sys.argv[4:]}
md=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64|CS_MODE_RISCVC)
def sx(v,b): return v-(1<<b) if v&(1<<(b-1)) else v
for off in range(0,limit-8,2):
 w=struct.unpack_from('<I',p,off)[0]
 if w&0x7f != 0x17: continue
 rd=(w>>7)&31; imm=sx(w>>12,20)<<12; hi=base+off+imm
 # linear next up to 4 32-bit instructions/no branch; handle direct addi at offsets 4,6,8,10,12
 for d in (4,6,8,10,12,14,16):
  if off+d+4>limit: continue
  q=struct.unpack_from('<I',p,off+d)[0]
  if q&0x7f==0x13 and ((q>>12)&7)==0 and ((q>>15)&31)==rd:
   lo=sx(q>>20,12); val=hi+lo
   if val in targets:
    print('HIT target',hex(val),'auipc',hex(base+off),'addi',hex(base+off+d),'rd',rd,'hi',hex(hi),'lo',lo)
    s=max(0,off-32); e=min(limit,off+d+64)
    for x in md.disasm(p[s:e],base+s): print(('>>' if x.address in (base+off,base+off+d) else '  '),f'{x.address:#x}: {x.mnemonic:10} {x.op_str:28} {x.bytes.hex()}')
