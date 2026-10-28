import sys,struct
from pathlib import Path
from capstone import *
BIN=Path('work/root-analysis/gb202/gsp_rm_inner_1a0040.elf').read_bytes()
C=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64|CS_MODE_RISCVC)
C.detail=True

def off(va):
 if 0x1000000 <= va < 0x1e64000: return va-0x1000000
 if 0x4000000 <= va < 0x419c000: return va-0x4000000+0xe64000
 raise ValueError(hex(va))
def dis(a,n):
 o=off(a)
 for i in C.disasm(BIN[o:o+n],a): print(f'{i.address:08x} {i.bytes.hex():10} {i.mnemonic:10} {i.op_str}')
if __name__=='__main__': dis(int(sys.argv[1],0),int(sys.argv[2],0) if len(sys.argv)>2 else 0x100)
