"""Disassemble bounded ranges of this A100's unmodified stock GSP image."""
import io,struct,sys
from pathlib import Path
from elftools.elf.elffile import ELFFile
from capstone import Cs,CS_ARCH_RISCV,CS_MODE_RISCV64

IMAGE=Path(__file__).with_name('gsp_tu10x-580.126.09.bin').read_bytes()
ELF=ELFFile(io.BytesIO(IMAGE[0x40:]))
DIS=Cs(CS_ARCH_RISCV,CS_MODE_RISCV64)

def section_for(address):
    for s in ELF.iter_sections():
        if s['sh_addr']<=address<s['sh_addr']+s['sh_size'] and s['sh_type']=='SHT_PROGBITS':
            return s
    raise ValueError(hex(address))

def dis(address,size=0x100):
    s=section_for(address);offset=address-s['sh_addr']
    for ins in DIS.disasm(s.data()[offset:offset+size],address):
        print(f'{ins.address:08x} {ins.mnemonic:9} {ins.op_str}')

def constants(targets):
    wanted=set(targets)
    for s in ELF.iter_sections():
        if not s['sh_flags']&4:continue
        raw=s.data();base=s['sh_addr']
        for off in range(0,len(raw)-36,4):
            word=struct.unpack_from('<I',raw,off)[0]
            if word&127!=0x37:continue
            rd=(word>>7)&31;upper=word&0xfffff000
            if not any(-2048<=t-upper<2048 for t in wanted):continue
            for step in range(4,36,4):
                w=struct.unpack_from('<I',raw,off+step)[0]
                op=w&127;src=(w>>15)&31;dst=(w>>7)&31
                if op in (0x13,0x1b) and (w>>12)&7==0 and src==rd:
                    imm=w>>20;imm=imm-4096 if imm&2048 else imm
                    target=(upper+imm)&0xffffffff
                    if target in wanted:print(hex(target),hex(base+off),hex(base+off+step))
                    break
                if dst==rd and op in (0x13,0x1b,0x37,0x17,0x03,0x33,0x3b):break

def mmio(targets):
    wanted=set(targets);found=set()
    for s in ELF.iter_sections():
        if not s['sh_flags']&4:continue
        raw=s.data();base=s['sh_addr']
        for off in range(0,len(raw)-256,4):
            w=struct.unpack_from('<I',raw,off)[0]
            if w&127!=0x37:continue
            upper=w&0xfffff000
            if not any(-2048<=t-upper<2048 for t in wanted):continue
            vals={(w>>7)&31:upper}
            for step in range(4,256,4):
                w=struct.unpack_from('<I',raw,off+step)[0]
                op=w&127;rd=(w>>7)&31;rs1=(w>>15)&31;rs2=(w>>20)&31
                f=(w>>12)&7;imm=w>>20;imm=imm-4096 if imm&2048 else imm
                value=None
                if op in (0x13,0x1b) and f==0 and rs1 in vals:value=vals[rs1]+imm
                if op in (0x33,0x3b) and f==0 and w>>25==0 and (rs1 in vals or rs2 in vals):value=vals.get(rs1,0)+vals.get(rs2,0)
                if op in (3,0x23) and rs1 in vals:
                    if op==0x23:
                        imm=((w>>25)<<5)|((w>>7)&31);imm=imm-4096 if imm&2048 else imm
                    addr=(vals[rs1]+imm)&0xffffffff;loc=base+off+step
                    if addr in wanted and loc not in found:
                        found.add(loc);print(hex(addr),hex(loc),'read' if op==3 else 'write','base',hex(base+off))
                if op in (0x13,0x1b,0x33,0x3b,3,0x37,0x17):
                    vals.pop(rd,None)
                    if value is not None:vals[rd]=value
                if op in (0x67,0x6f):break

if __name__=='__main__':
    if sys.argv[1]=='find':constants([int(v,0) for v in sys.argv[2:]])
    elif sys.argv[1]=='mmio':mmio([int(v,0) for v in sys.argv[2:]])
    else:dis(int(sys.argv[1],0),int(sys.argv[2],0) if len(sys.argv)>2 else 0x100)
