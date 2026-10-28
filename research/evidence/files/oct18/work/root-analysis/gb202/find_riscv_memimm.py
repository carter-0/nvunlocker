#!/usr/bin/env python3
from pathlib import Path
import struct,sys
from capstone import *
p=Path(sys.argv[1]).read_bytes(); base=int(sys.argv[2],0); limit=min(int(sys.argv[3],0),len(p)); want={int(x,0) for x in sys.argv[4:]}
md=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64|CS_MODE_RISCVC)
def sx(v,b): return v-(1<<b) if v&(1<<(b-1)) else v
hits=[]
for off in range(0,limit-4,2):
 w=struct.unpack_from('<I',p,off)[0]; op=w&0x7f
 imm=None
 if op in (0x03,0x13,0x1b,0x67): imm=sx(w>>20,12)
 elif op==0x23: imm=sx(((w>>25)<<5)|((w>>7)&0x1f),12)
 if imm in want: hits.append((off,imm,w))
print('hits',len(hits))
for off,imm,w in hits:
 print('\nHIT',hex(base+off),'imm',imm,'word',hex(w))
 s=max(0,off-28);e=min(limit,off+48)
 for x in md.disasm(p[s:e],base+s): print(('>>' if x.address==base+off else '  '),f'{x.address:#x}: {x.mnemonic:10} {x.op_str:28} {x.bytes.hex()}')
