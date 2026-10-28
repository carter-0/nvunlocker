from pathlib import Path
import struct
from capstone import Cs,CS_ARCH_RISCV,CS_MODE_RISCV64,CS_MODE_RISCVC

ROOT=Path(__file__).parent
OUTER=(ROOT/'gsp_ga10x-580.126.09.bin').read_bytes()
BASE=0x1a1040
BIN=OUTER[BASE:]
C=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64|CS_MODE_RISCVC);C.detail=True
phoff=struct.unpack_from('<Q',BIN,32)[0];phsize,phcount=struct.unpack_from('<HH',BIN,54)
SEG=[struct.unpack_from('<IIQQQQQQ',BIN,phoff+i*phsize) for i in range(phcount)]
def off(va):
    for typ,flags,fo,start,pa,size,mem,align in SEG:
        if typ==1 and start<=va<start+size:return fo+va-start
    raise ValueError(hex(va))
def dis(addr,size):
    for ins in C.disasm(BIN[off(addr):off(addr)+size],addr):print(f'{ins.address:08x} {ins.mnemonic:10} {ins.op_str}')
if __name__=='__main__':
    import sys
    dis(int(sys.argv[1],0),int(sys.argv[2],0))
