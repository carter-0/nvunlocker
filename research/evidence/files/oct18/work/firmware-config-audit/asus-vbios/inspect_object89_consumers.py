#!/usr/bin/env python3
"""Offline container and GSP parser receipts, without interpreting unknown data."""
import hashlib
import json
import re
import struct
import sys
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / 'work/arch-source-audit/vix-editor/src'))
from nvidia_vbios.rom.blackwell import BlackwellRom
from capstone import Cs, CS_ARCH_RISCV, CS_MODE_RISCV64, CS_MODE_RISCVC

OUT = HERE / 'receipts'
OUT.mkdir(exist_ok=True)
paths = sorted((HERE / 'chains').glob('*.rom'))
paths += [ROOT / 'work/root-analysis/gb202/dell-pro6000-98.02.8d/RTXPRO6000_98.02.8D.00.01_vbios.rom']

def u32(raw, at):
    return struct.unpack_from('<I', raw, at)[0]

rows = []
for path in paths:
    raw = path.read_bytes()
    rom = BlackwellRom(raw)
    assert rom.integrity()['valid']
    def translate(value):
        return rom.legacy['start'] + value + (rom.efi['size'] if value >= rom.legacy['size'] else 0)
    table = translate(u32(raw, rom.tokens['p']['data']))
    assert raw[table:table + 6] == bytes.fromhex('01 06 06 23 01 30')
    entries = []
    for index in range(raw[table + 3]):
        at = table + raw[table + 1] + index * raw[table + 2]
        app, target, ptr = struct.unpack_from('<BBI', raw, at)
        entries.append(dict(index=index, application_id=app, target_id=target,
                            pointer=ptr, file_offset=translate(ptr)))
    obj87 = next(o for o in rom.objects if o['id'] == 0x87)
    obj89 = next(o for o in rom.objects if o['id'] == 0x89)
    entry = entries[23]
    assert (entry['application_id'], entry['target_id'], entry['file_offset']) == (0x19, 1, obj87['data'])
    h = raw[obj87['data']:obj87['data'] + 0x80]
    desc = u32(h, 0)
    assert desc == 0x00500605
    obj89_pointer = u32(h, 0x68)
    assert translate(obj89_pointer) == obj89['data']
    assert u32(h, 0x70) == u32(h, 0x74) == obj89['size']
    assert u32(raw, rom.tokens['i']['data'] + 0x6e) == obj89_pointer
    rows.append(dict(
        file=str(path.relative_to(ROOT)), sha256=hashlib.sha256(raw).hexdigest(),
        falcon_table=dict(offset=table, header=raw[table:table + 6].hex(), entries=entries),
        object87=dict(offset=obj87['data'], size=obj87['size'], prefix_128=h.hex(),
                      mapped_entry=entry,
                      recognized_descriptor_header=dict(raw=desc, version_available=bool(desc & 1),
                                                        encrypted=bool(desc & 4), version=(desc >> 8) & 255,
                                                        descriptor_size=desc >> 16)),
        object89=dict(offset=obj89['data'], size=obj89['size'],
                      prefix_16=raw[obj89['data']:obj89['data'] + 16].hex(),
                      reference_from_bit_i_relative_offset=0x6e,
                      reference_from_object87_relative_offset=0x68),
        attachment_words_without_field_names={f'0x{x:x}':u32(h, x) for x in (0x50,0x54,0x58,0x5c,0x60,0x64,0x68,0x6c,0x70,0x74,0x78,0x7c)}))

elf_path = ROOT / 'work/root-analysis/gb202/gsp_rm_inner_1a0040.elf'
elf = elf_path.read_bytes()
def off(va):
    if 0x1000000 <= va < 0x1e64000:
        return va - 0x1000000
    if 0x4000000 <= va < 0x419c000:
        return va - 0x4000000 + 0xe64000
    raise ValueError(hex(va))

c = Cs(CS_ARCH_RISCV, CS_MODE_RISCV64 | CS_MODE_RISCVC)
windows = [
    ('bit-signature-scan', 0x11889c8, 0x206),
    ('bit-token-dispatch', 0x118d088, 0x196),
    ('bit-info-entry', 0x118d918, 0x220),
    ('bit-info-long-format', 0x118f29e, 0x1e),
    ('bit-info-version-tail', 0x118f752, 0x118),
    ('falcon-descriptor-version-dispatch', 0x118e04c, 0xc8),
    ('falcon-version6-app-selection', 0x118f8e4, 0x72),
    ('falcon-app89-not-object89', 0x119003e, 0x66),
    ('falcon-load-descriptor-version6-limit', 0x1bc6678, 0x166),
]
for name, va, size in windows:
    instructions = list(c.disasm(elf[off(va):off(va)+size], va))
    text = '\n'.join(f'{i.address:08x} {i.bytes.hex():10} {i.mnemonic:10} {i.op_str}' for i in instructions)
    (OUT / f'object89-{name}.dis').write_text(text + '\n')

fmt_va = 0x1de1770
fmt = elf[off(fmt_va):].split(b'\0', 1)[0].decode()
packed = expanded = 0
field_map = []
for count, kind in re.findall(r'(\d*)([bwd])', fmt):
    for _ in range(int(count or 1)):
        field_map.append(dict(packed_offset=packed, kind=kind, expanded_offset=expanded))
        packed += {'b':1,'w':2,'d':4}[kind]
        expanded += 4
assert next(f for f in field_map if f['packed_offset']==0x6e)['expanded_offset']==0x120

report = dict(
    conclusion='Object 0x89 is referenced by a PMU-targeted Falcon application 0x19 with an encrypted version-6 descriptor. Its exact payload schema remains unproved.',
    non_conclusions=[
        'Neither the object ID 0x89 nor the attachment words establish a legacy NVINIT opcode stream.',
        'The microcode application ID 0x89 encountered in GSP code is a separate ID namespace from VBIOS data-object ID 0x89.',
        'No Tensor-rate field, target-register write, or live execution of this object has been established.',
        'Generic descriptor encryption flags identify the code container; they do not imply that the separate object 0x89 byte payload is encrypted.',
    ],
    roms=rows,
    gsp=dict(file=str(elf_path.relative_to(ROOT)), sha256=hashlib.sha256(elf).hexdigest(),
             bit_signature_scanner=0x11889c8, bit_dispatch=0x118d088,
             token_i_dispatch=dict(table_address=0x1c32838, index=0x69-0x32, target=0x118d918),
             info_format=dict(address=fmt_va, text=fmt, packed_size=packed,
                              expanded_size=expanded, field_map=field_map),
             info_pointer_limit='The format parses packed offset 0x6e into expanded offset 0x120. This audit did not establish a subsequent field-specific consumer of that slot.',
             disassembly_receipts=[f'object89-{name}.dis' for name,_,_ in windows]),
    authoritative_source=dict(
        file='work/arch-source-audit/open-gpu-main/src/nvidia/src/kernel/gpu/gsp/kernel_gsp_fwsec.c',
        structures='FALCON_UCODE_TABLE_HDR_V1, FALCON_UCODE_TABLE_ENTRY_V1, FALCON_UCODE_DESC_HEADER (lines 100-146)',
        header_limit='Published source enumerates descriptor versions 1-4 and decodes version-2/3 bodies. It does not define version 6 or application 0x19.',
        table_target_reference='work/root-analysis/envytools/nvbios/bios.h: ENVY_BIOS_FALCON_UCODE_TARGET_ID_PMU = 0x01',
        public_BIT_spec='https://download.nvidia.com/open-gpu-doc/BIOS-Information-Table/1/BIOS-Information-Table.html'),
)
(HERE / 'object89-consumer-audit.json').write_text(json.dumps(report, indent=2) + '\n')
print(json.dumps(dict(rom_count=len(rows), gsp_sha256=report['gsp']['sha256'],
                     recognized_container=report['conclusion'], info_format=report['gsp']['info_format']['text']), indent=2))
