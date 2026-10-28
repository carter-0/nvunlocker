from disasm import *
from capstone.x86 import *
import sys
W={int(v,0) for v in sys.argv[1:]}
for i in C.disasm(B[TXT['sh_offset']:TXT['sh_offset']+TXT['sh_size']],TXT['sh_addr']):
 for o in i.operands:
  a=o.imm if o.type==X86_OP_IMM else i.address+i.size+o.mem.disp if o.type==X86_OP_MEM and o.mem.base==X86_REG_RIP else None
  if a in W: print(hex(a),f'{i.address:08x} {i.mnemonic} {i.op_str}')
