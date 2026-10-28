"""Decode NVIDIA's documented raw-DEFLATE bindata catalogue offline."""
import io,json,struct,zlib
from pathlib import Path
import zstandard
from elftools.elf.elffile import ELFFile
root=Path(__file__).resolve().parent
with (root/'stock-nv-kernel.o.zst').open('rb') as f:
    with zstandard.ZstdDecompressor().stream_reader(f) as r:binary=r.read()
elf=ELFFile(io.BytesIO(binary));symtab=elf.get_section_by_name('.symtab')
table=next(s for s in symtab.iter_symbols() if s.name=='_nv029047rm')
section=elf.get_section(table['st_shndx']);base=table['st_value']
relocs={r['r_offset']:r for r in elf.get_section_by_name('.rela.rodata').iter_relocations()}
initial=(root/'pmu-dmem.bin').read_bytes()
patterns={hex(o):initial[o:o+32] for o in (0x168,0x328,0x528,0x900,0x9e0,0xa30,0xa80,0xab0)}
counts={'entries':table['st_size']//24,'decoded':0,'invalid':0,'matches':0}
matches=[]
for index in range(1,counts['entries']):
    desc=base+index*24
    actual,compressed,ptr,flags=struct.unpack_from('<IIQI',binary,section['sh_offset']+desc)
    if not actual:continue
    rel=relocs.get(desc+8)
    if rel is None:continue
    target=symtab.get_symbol(rel['r_info_sym'])
    if not isinstance(target['st_shndx'],int):continue
    dataoff=elf.get_section(target['st_shndx'])['sh_offset']+target['st_value']+rel['r_addend']
    data=binary[dataoff:dataoff+(compressed if flags&1 else actual)]
    try:
        if flags&1:data=zlib.decompress(data,-15)
        assert len(data)==actual
    except (zlib.error,AssertionError):counts['invalid']+=1;continue
    counts['decoded']+=1
    hits={name:hex(data.find(pattern)) for name,pattern in patterns.items() if pattern in data}
    if hits:
        counts['matches']+=1
        path=root/f'bindata-{index:04d}.bin';path.write_bytes(data)
        result={'index':index,'size':actual,'compressed':compressed,'data_offset':hex(dataoff),'hits':hits}
        matches.append(result);print(json.dumps(result),flush=True)
print(json.dumps(counts),flush=True)
(root/'bindata-matches.json').write_text(json.dumps(matches,indent=2)+'\n')
