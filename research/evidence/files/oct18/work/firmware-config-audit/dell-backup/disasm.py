from pathlib import Path
from elftools.elf.elffile import ELFFile
from capstone import *
P=Path('work/root-analysis/gb202/dell-pro6000-98.02.8d/RTXPRO6000_98.02.8D.00.01_FW_upgrade.bin')
B=P.read_bytes()
with P.open('rb') as f:
 E=ELFFile(f); SEG=[dict(p.header) for p in E.iter_segments() if p['p_type']=='PT_LOAD']; TXT=E.get_section_by_name('.text').header
C=Cs(CS_ARCH_X86,CS_MODE_64);C.detail=True

def off(a):
 for p in SEG:
  if p['p_vaddr']<=a<p['p_vaddr']+p['p_filesz']:return a-p['p_vaddr']+p['p_offset']
 raise ValueError(hex(a))
def va(o):
 for p in SEG:
  if p['p_offset']<=o<p['p_offset']+p['p_filesz']:return o-p['p_offset']+p['p_vaddr']
 raise ValueError(hex(o))
def dis(a,n):
 o=off(a)
 for i in C.disasm(B[o:o+n],a):print(f'{i.address:08x} {i.bytes.hex():30} {i.mnemonic:8} {i.op_str}')
if __name__=='__main__':
 import sys;dis(int(sys.argv[1],0),int(sys.argv[2],0))
