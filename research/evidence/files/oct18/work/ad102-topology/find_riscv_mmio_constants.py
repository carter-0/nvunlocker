#!/usr/bin/env python3
from pathlib import Path
import argparse, struct
from elftools.elf.elffile import ELFFile
from capstone import *
from capstone.riscv import *

TARGETS = {
  0x405b00, 0x405b60, 0x405ba0, 0x4064d0,
  0x405870, 0x406028, 0x40803c,
  0x500c10, 0x418910, 0x418914, 0x418918, 0x41bfd4,
}

def sext(v,n):
    s=1<<(n-1); return (v^s)-s

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('elf',type=Path)
    ap.add_argument('--target',action='append')
    args=ap.parse_args()
    targets=set(int(x,0) for x in args.target) if args.target else TARGETS
    md=Cs(CS_ARCH_RISCV, CS_MODE_RISCV64|CS_MODE_RISCVC)
    md.detail=True
    with args.elf.open('rb') as f:
      elf=ELFFile(f)
      for seg in elf.iter_segments():
        if seg['p_type']!='PT_LOAD' or not (seg['p_flags']&1): continue
        data=seg.data(); va0=seg['p_vaddr']
        for off in range(0,len(data)-32,2):
          w=struct.unpack_from('<I',data,off)[0]
          if (w&0x7f)!=0x37: continue
          rd=(w>>7)&31
          base=sext(w&0xfffff000,32)
          if not any((t-base) in range(-2048,2048) for t in targets): continue
          insns=list(md.disasm(data[off:off+32],va0+off,count=8))
          if not insns or insns[0].mnemonic!='lui': continue
          cap_rd = insns[0].operands[0].reg
          for ins in insns[1:]:
            if ins.mnemonic in ('addi','addiw') and len(ins.operands)>=3:
              d,s,imm=ins.operands[:3]
              if d.type==RISCV_OP_REG and s.type==RISCV_OP_REG and imm.type==RISCV_OP_IMM and s.reg==cap_rd:
                value=(base+imm.imm)&0xffffffff
                if value in targets:
                  print(f'target={value:#010x} lui={va0+off:#010x} finish={ins.address:#010x} :: '+
                        ' ; '.join(f'{x.address:#x}: {x.mnemonic} {x.op_str}' for x in insns[:insns.index(ins)+1]))
                break
            # Stop if instruction definitely replaces rd before ADDI.  The common
            # sequences here are adjacent, so keep this intentionally conservative.
            if ins.mnemonic in ('lui','auipc','li','c.li','mv','c.mv','ld','lw','lwu') and ins.operands and ins.operands[0].type==RISCV_OP_REG and ins.operands[0].reg==cap_rd:
              break

if __name__=='__main__': main()
