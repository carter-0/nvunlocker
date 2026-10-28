"""Inspect local userspace ELF code without changing it."""
import sys
from pathlib import Path
from elftools.elf.elffile import ELFFile
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86 import X86_OP_MEM, X86_REG_RIP

with open(sys.argv[1], 'rb') as f:
    elf = ELFFile(f)
    loads = [(s['p_vaddr'], s.data(), s['p_flags']) for s in elf.iter_segments()
             if s['p_type'] == 'PT_LOAD']
    text = elf.get_section_by_name('.text')
    code, base = text.data(), text['sh_addr']
    symbols = [(s.name, s['st_value'], s['st_size'])
               for sec in elf.iter_sections() if sec['sh_type'] in ('SHT_DYNSYM', 'SHT_SYMTAB')
               for s in sec.iter_symbols()]
md = Cs(CS_ARCH_X86, CS_MODE_64)
cmd = sys.argv[2]
if cmd == 'dis':
    start, count = int(sys.argv[3], 0), int(sys.argv[4], 0)
    for va, data, flags in loads:
        if va <= start < va + len(data):
            for i in md.disasm(data[start-va:start-va+count], start):
                print(f'{i.address:x}: {i.mnemonic:8} {i.op_str}')
elif cmd == 'xref':
    targets = {int(t, 0) for t in sys.argv[3:]}
    md.detail = True
    md.skipdata = True
    for i in md.disasm(code, base):
        if i.id == 0:
            continue
        for o in i.operands:
            if o.type == X86_OP_MEM and o.mem.base == X86_REG_RIP:
                dest = i.address + i.size + o.mem.disp
                if dest in targets:
                    print(f'{i.address:x}: {i.mnemonic:8} {i.op_str} -> {dest:x}')
elif cmd == 'symbols':
    for name, va, size in symbols:
        if sys.argv[3].lower() in name.lower():
            print(hex(va), hex(size), name)
