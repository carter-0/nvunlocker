#!/usr/bin/env python3
"""Disassemble selected host RM functions with ELF relocation annotations."""
import argparse
import bisect
from pathlib import Path
from elftools.elf.elffile import ELFFile
from capstone import Cs, CS_ARCH_X86, CS_MODE_64

ap = argparse.ArgumentParser()
ap.add_argument('targets', nargs='+')
ap.add_argument('--binary', default=str(Path(__file__).with_name('nv-kernel_580.126.09.o')))
args = ap.parse_args()
with open(args.binary, 'rb') as fh:
    elf = ELFFile(fh)
    sections = list(elf.iter_sections())
    symbols = list(elf.get_section_by_name('.symtab').iter_symbols())
    textsec = elf.get_section_by_name('.text')
    code = textsec.data()
    funcs = sorted((s['st_value'], s['st_size'], s.name) for s in symbols
                   if s['st_info']['type'] == 'STT_FUNC' and s['st_shndx'] == 1)
    starts = [f[0] for f in funcs]
    relocs = {r['r_offset']: r for r in elf.get_section_by_name('.rela.text').iter_relocations()}

    def reloc_label(r):
        s = symbols[r['r_info_sym']]
        addend = r['r_addend']
        si = s['st_shndx']
        label = s.name or (sections[si].name if isinstance(si, int) else si)
        if addend:
            label += f'{addend:+#x}'
        if isinstance(si, int) and sections[si].name in ('.rodata', '.data'):
            sec = sections[si]
            p = s['st_value'] + addend
            if r['r_info_type'] in (2, 4):
                p += 4
            if s['st_info']['type'] != 'STT_SECTION' and p >= sec['sh_addr']:
                p -= sec['sh_addr']
            raw = sec.data()[p:p+180].split(b'\0', 1)[0]
            if len(raw) >= 3 and all(32 <= c < 127 or c in (9, 10, 13) for c in raw):
                label += ' ' + repr(raw.decode())
        return label

    cs = Cs(CS_ARCH_X86, CS_MODE_64)
    for arg in args.targets:
        named = next((f for f in funcs if f[2] == arg), None)
        if named is None:
            addr = int(arg, 0)
            named = funcs[bisect.bisect_right(starts, addr)-1]
        addr, size, name = named
        print(f'\n=== {name} @{addr:#x} size={size:#x} ===')
        for ins in cs.disasm(code[addr:addr+size], addr):
            notes = [reloc_label(relocs[p]) for p in range(ins.address, ins.address+ins.size)
                     if p in relocs]
            print(f'{ins.address:08x}  {ins.mnemonic:8} {ins.op_str:42}' +
                  (' ; ' + ' | '.join(notes) if notes else ''))
