import bisect, json, struct, sys
from pathlib import Path
from elftools.elf.elffile import ELFFile
from elftools.dwarf.callframe import FDE
from capstone import Cs, CS_ARCH_X86, CS_MODE_64

PATH = Path('work/ad102-topology/nvflash-linux/x64/nvflash')
B = PATH.read_bytes()
with PATH.open('rb') as f:
    e = ELFFile(f)
    SEG = [dict(s.header) for s in e.iter_segments() if s['p_type'] == 'PT_LOAD']
    cache = Path('work/h100-hbm/nvflash-fde-index.json')
    if cache.exists(): FNS = json.loads(cache.read_text())
    else:
        FNS = sorted((x['initial_location'], x['address_range']) for x in e.get_dwarf_info().EH_CFI_entries() if isinstance(x, FDE))
        cache.write_text(json.dumps(FNS))
START = [x[0] for x in FNS]
C = Cs(CS_ARCH_X86, CS_MODE_64)
def offset(va):
    for s in SEG:
        if s['p_vaddr'] <= va < s['p_vaddr']+s['p_filesz']: return va-s['p_vaddr']+s['p_offset']
    raise ValueError(hex(va))
def fn(va):
    a,n = FNS[bisect.bisect_right(START, va)-1]
    return (a,n) if a <= va < a+n else (va, 0)
def dis(a,n):
    off = offset(a)
    for i in C.disasm(B[off:off+n], a): print(hex(i.address), i.mnemonic, i.op_str)
if __name__ == '__main__':
    cmd = sys.argv[1]; a = int(sys.argv[2], 0)
    if cmd == 'dis': dis(a, int(sys.argv[3], 0))
    elif cmd == 'fn':
        a,n = fn(a); print('function',hex(a),hex(n)); dis(a,min(n,0x1200))
    elif cmd == 'calls':
        for s in SEG:
            if not s['p_flags']&1: continue
            p=s['p_offset']; end=p+s['p_filesz']
            while (p:=B.find(b'\xe8',p,end-4)) >= 0:
                va=p-s['p_offset']+s['p_vaddr']
                if va+5+struct.unpack_from('<i',B,p+1)[0] == a:
                    print(hex(va), 'function', tuple(hex(x) for x in fn(va)))
                p+=1

    elif cmd == 'refs':
        for s in SEG:
            if not s['p_flags']&1: continue
            p=s['p_offset']; end=p+s['p_filesz']; needle=struct.pack('<I',a)
            while (p:=B.find(needle,p,end-4)) >= 0:
                va=p-s['p_offset']+s['p_vaddr']; print(hex(va),'function',tuple(hex(x) for x in fn(va)));p+=1
    elif cmd == 'learefs':
        for s in SEG:
            if not s['p_flags']&1: continue
            p=s['p_offset'];end=p+s['p_filesz']
            while (p:=B.find(b'\x8d',p,end-6))>=0:
                if B[p+1]&0xc7==5:
                    va=p-s['p_offset']+s['p_vaddr']
                    if va+6+struct.unpack_from('<i',B,p+2)[0]==a:print(hex(va),'function',tuple(hex(x) for x in fn(va)))
                p+=1
