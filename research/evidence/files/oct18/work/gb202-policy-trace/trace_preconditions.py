from pathlib import Path
import sys, struct
sys.path.insert(0,'work/firmware-config-audit')
from disasm import BIN,C,off

def va(o): return o+0x1000000 if o<0xe64000 else o-0xe64000+0x4000000

def text(a):
 try:
  o=off(a); b=BIN[o:o+180].split(b'\0',1)[0]
  return b.decode() if b and all(31 < v < 127 or v in [9,10] for v in b) else None
 except Exception:return None

def dis(a,n):
 prev=None
 for i in C.disasm(BIN[off(a):off(a)+n],a):
  ann=''
  p=i.operands
  if prev is not None and prev.mnemonic=='auipc' and i.address==prev.address+prev.size and len(p)>2 and p[1].reg==prev.operands[0].reg and i.mnemonic in ('addi','jalr'):
   imm=prev.operands[1].imm
   v=prev.address+((imm-(1<<20) if imm&(1<<19) else imm)<<12)+p[2].imm
   ann=f' # 0x{v:x}'
   st=text(v)
   if st:ann+=' '+repr(st)
  print(f'{i.address:08x} {i.bytes.hex():10} {i.mnemonic:10} {i.op_str}{ann}')
  prev=i

def xref(target):
 print('Target',hex(target))
 needle=struct.pack('<Q',target); pos=0
 while (pos:=BIN.find(needle,pos))>=0:
  print('data64',hex(va(pos)));pos+=1
 for o in range(0,0xe64000-24,2):
  w=struct.unpack_from('<I',BIN,o)[0]
  if w&0x7f!=0x17:continue
  pc=va(o); rd=w>>7&31; up=(w&0xfffff000);up=up-(1<<32) if up>>31 else up
  for gap in [4,6,8,10,12,14,16]:
   x=struct.unpack_from('<I',BIN,o+gap)[0]
   if x&0x7f not in [0x13,0x67,0x03] or (x>>15&31)!=rd:continue
   im=x>>20;im-=4096 if im&2048 else 0
   if pc+up+im==target:print('auipc',hex(pc),'use',hex(pc+gap),'opcode',hex(x&127))
if sys.argv[1]=='dis':dis(int(sys.argv[2],0),int(sys.argv[3],0))
elif sys.argv[1]=='xref':
 for t in sys.argv[2:]:xref(int(t,0))
