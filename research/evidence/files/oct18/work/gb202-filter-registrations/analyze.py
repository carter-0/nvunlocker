"""Read-only RISC-V ELF inspection using PT_LOAD addresses, not stale sections."""
from pathlib import Path
import hashlib,struct,json,sys
from capstone import Cs,CS_ARCH_RISCV,CS_MODE_RISCV64,CS_MODE_RISCVC
PATH=Path('work/root-analysis/gb202/gsp_rm_inner_1a0040.elf')
DATA=PATH.read_bytes(); HDR=struct.unpack_from('<16sHHIQQQIHHHHHH',DATA)
SEG=[struct.unpack_from('<IIQQQQQQ',DATA,HDR[5]+i*HDR[9]) for i in range(HDR[10])]
LOAD=[x for x in SEG if x[0]==1]
C=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64|CS_MODE_RISCVC);C.detail=True

def offset(va,n=1):
 for _,flags,off,base,pa,sz,memsz,align in LOAD:
  if base<=va and va+n<=base+sz:return off+va-base
 raise ValueError(hex(va))
def blob(a,n):return DATA[offset(a,n):offset(a,n)+n]
def dis(a,n):
 return '\n'.join(f'{i.address:08x} {i.bytes.hex():10} {i.mnemonic:10} {i.op_str}' for i in C.disasm(blob(a,n),a))+'\n'
def sx(x,n):return x-(1<<n) if x&(1<<(n-1)) else x

def calls(targets):
 out={hex(t):[] for t in targets}
 for _,flags,fo,va,pa,fs,ms,al in LOAD:
  if not flags&1:continue
  b=memoryview(DATA)[fo:fo+fs]
  for pos in range(0,len(b)-8,2):
   w=struct.unpack_from('<I',b,pos)[0]
   if w&127==0x17: # auipc
    rd=(w>>7)&31;n=struct.unpack_from('<I',b,pos+4)[0]
    if n&0x707f==0x67 and ((n>>15)&31)==rd:
     t=(va+pos+sx(w&0xfffff000,32)+sx(n>>20,12))&~1
     if t in targets:out[hex(t)].append({'at':hex(va+pos),'jalr':hex(va+pos+4),'link':(n>>7)&31})
   if w&127==0x6f:
    imm=((w>>31)<<20)|(((w>>12)&255)<<12)|(((w>>20)&1)<<11)|(((w>>21)&1023)<<1)
    t=va+pos+sx(imm,21)
    if t in targets:out[hex(t)].append({'at':hex(va+pos),'jal':True,'link':(w>>7)&31})
 return out

def stores():
 out=[]
 for _,flags,fo,va,pa,fs,ms,al in LOAD:
  if not flags&1:continue
  b=memoryview(DATA)[fo:fo+fs]
  for pos in range(0,len(b)-4,2):
   h=struct.unpack_from('<H',b,pos)[0]
   if h&3==3:
    w=struct.unpack_from('<I',b,pos)[0]
    if w&127==0x23 and ((w>>12)&7) in (2,3):
     out.append((va+pos,(w>>15)&31,sx(((w>>25)<<5)|((w>>7)&31),12),((w>>20)&31),4 if ((w>>12)&7)==2 else 8))
   elif h&3==0 and h>>13 in (6,7):
    imm=((h>>10)&7)<<3
    imm|=(((h>>6)&1)<<2)|(((h>>5)&1)<<6) if h>>13==6 else ((h>>5)&3)<<6
    out.append((va+pos,8+((h>>7)&7),imm,8+((h>>2)&7),4 if h>>13==6 else 8))
 return out
if __name__=='__main__':
 cmd=sys.argv[1]
 if cmd=='dis':print(dis(int(sys.argv[2],0),int(sys.argv[3],0)))
 elif cmd=='calls':print(json.dumps(calls(set(int(x,0) for x in sys.argv[2:])),indent=2))
 elif cmd=='stores':
  ss=stores();wanted={8,12,16,20,24,32,40,48};results=[]
  for i,(a,base,imm,src,width) in enumerate(ss):
   if imm!=48 or base in (2,8):continue
   near=[s for s in ss[max(0,i-45):i+45] if abs(s[0]-a)<=160 and s[1]==base and s[2] in wanted]
   score=len(set(s[2] for s in near))
   if score>=6:results.append({'at':hex(a),'base':base,'score':score,'stores':[(hex(x[0]),*x[1:]) for x in near]})
  print(json.dumps(results,indent=2))
