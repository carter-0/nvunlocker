#!/usr/bin/env python3
import sys
import bisect
from pathlib import Path
from elftools.elf.elffile import ELFFile
from capstone import Cs, CS_ARCH_X86, CS_MODE_64
from capstone.x86_const import X86_OP_MEM, X86_REG_RIP

p = Path(__file__).with_name('libnvidia-ml_580.126.09.so')
with p.open('rb') as f:
    elf = ELFFile(f)
    raw = p.read_bytes()
    text = elf.get_section_by_name('.text')
    code, base = text.data(), text['sh_addr']
    ranges = sorted((x['initial_location'], x['address_range'])
                    for x in elf.get_dwarf_info().EH_CFI_entries()
                    if hasattr(x, 'header') and 'initial_location' in x.header)
    starts = [x[0] for x in ranges]
    cs = Cs(CS_ARCH_X86, CS_MODE_64)
    cs.detail = True

    def string_at(va):
        for s in elf.iter_segments():
            if s['p_type'] == 'PT_LOAD' and s['p_vaddr'] <= va < s['p_vaddr']+s['p_filesz']:
                off = va-s['p_vaddr']+s['p_offset']
                s = raw[off:off+180].split(b'\0', 1)[0]
                if len(s) > 2 and all(32 <= c < 127 or c in (9, 10, 13) for c in s):
                    return repr(s.decode())
        return ''

    for arg in sys.argv[1:]:
        addr = int(arg, 0)
        a, n = ranges[bisect.bisect_right(starts, addr)-1]
        print(f'\n=== {a:#x} size={n:#x} ===')
        for ins in cs.disasm(code[a-base:a-base+n], a):
            notes = []
            for op in ins.operands:
                if op.type == X86_OP_MEM and op.mem.base == X86_REG_RIP:
                    s = string_at(ins.address+ins.size+op.mem.disp)
                    if s:
                        notes.append(s)
            print(f'{ins.address:08x}  {ins.mnemonic:8} {ins.op_str:40}' +
                  (' ; ' + ' '.join(notes) if notes else ''))
