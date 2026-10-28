"""Offline PE64 inspection of this card's decompressed GOP."""
import bisect, struct, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent/'re-python'))
import pefile
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_IMM, X86_OP_MEM, X86_REG_RIP

B = Path(__file__).with_name('gop-EfiDecompress.efi').read_bytes()
P = pefile.PE(data=B)
C = Cs(CS_ARCH_X86, CS_MODE_64); C.detail = True; C.skipdata = True
FNS = sorted((x.struct.BeginAddress, x.struct.EndAddress) for x in getattr(P,'DIRECTORY_ENTRY_EXCEPTION',[]))
START = [a for a,b in FNS]
def fn(a):
    if not FNS: return (a,a)
    lo, hi = FNS[bisect.bisect_right(START,a)-1]
    return (lo,hi) if lo<=a<hi else (a,a)
def instructions(a,n):
    off = P.get_offset_from_rva(a)
    return C.disasm(B[off:off+n], a)
def dis(a,n):
    for i in instructions(a,n): print(hex(i.address),i.mnemonic,i.op_str)
def refs(targets):
    for s in P.sections:
        if not s.Characteristics&0x20000000:continue
        for i in C.disasm(s.get_data(),s.VirtualAddress):
            if i.id == 0:continue
            for o in i.operands:
                value = o.imm if o.type==X86_OP_IMM else i.address+i.size+o.mem.disp if o.type==X86_OP_MEM and o.mem.base==X86_REG_RIP else None
                if value in targets:print(hex(value),hex(i.address),i.mnemonic,i.op_str,'fn',tuple(hex(x) for x in fn(i.address)))
    for target in targets:
        at=0
        while (at:=B.find(struct.pack('<Q',target),at))>=0:
            print(hex(target),'qword',hex(P.get_rva_from_offset(at)));at+=1
if __name__=='__main__':
    cmd=sys.argv[1];a=int(sys.argv[2],0)
    if cmd=='dis':dis(a,int(sys.argv[3],0))
    elif cmd=='fn':
        lo,hi=fn(a);print('fn',hex(lo),hex(hi));dis(lo,hi-lo)
    elif cmd=='refs':refs(set(int(x,0) for x in sys.argv[2:]))
