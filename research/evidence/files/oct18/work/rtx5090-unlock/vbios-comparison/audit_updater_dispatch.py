from pathlib import Path
from elftools.elf.elffile import ELFFile
from capstone import *
from capstone.x86 import *
p=Path('work/root-analysis/gb202/dell-pro6000-98.02.8d/RTXPRO6000_98.02.8D.00.01_FW_upgrade.bin')
b=p.read_bytes();f=p.open('rb');e=ELFFile(f)
segments=[s for s in e.iter_segments() if s['p_type']=='PT_LOAD']
def va(off):
 for s in segments:
  if s['p_offset']<=off<s['p_offset']+s['p_filesz']:return s['p_vaddr']+off-s['p_offset']
def raw(addr,size):
 for s in segments:
  if s['p_vaddr']<=addr<s['p_vaddr']+s['p_filesz']:return b[s['p_offset']+addr-s['p_vaddr']:s['p_offset']+addr-s['p_vaddr']+size]
strings={va(b.index(v)):v for v in (b'nvflash_eng\0',b'nvuflash\0',b'--save',b'--help')}
print('targets',[(hex(k),v) for k,v in strings.items()])
c=Cs(CS_ARCH_X86,CS_MODE_64);c.detail=True;c.skipdata=True
for s in segments:
 if not s['p_flags']&1:continue
 for ins in c.disasm(s.data(),s['p_vaddr']):
  if ins.id==0:continue
  targets=[]
  for op in ins.operands:
   if op.type==X86_OP_MEM and op.mem.base==X86_REG_RIP:targets.append(ins.address+ins.size+op.mem.disp)
   if op.type==X86_OP_IMM:targets.append(op.imm)
  hit=set(targets)&strings.keys()
  if hit:
   print('\nXREF',[(hex(t),strings[t]) for t in hit],hex(ins.address))
   for j in c.disasm(raw(ins.address-64,200),ins.address-64):print(hex(j.address),j.mnemonic,j.op_str)
