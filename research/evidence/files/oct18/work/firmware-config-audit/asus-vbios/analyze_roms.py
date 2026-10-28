#!/usr/bin/env python3
"""Read-only, reproducible ASUS/Dell ROM observations; writes audit receipts only.

No updater is executed. No unknown payload is interpreted as instructions.
"""
import hashlib
import json
import struct
import sys
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "work/arch-source-audit/vix-editor/src"))
from nvidia_vbios.rom.blackwell import BlackwellRom


def digest(data):
    return hashlib.sha256(data).hexdigest()


def positions(data, needle):
    pos = data.find(needle)
    while pos >= 0:
        yield pos
        pos = data.find(needle, pos + 1)


def owners(rom, at, size):
    return {
        kind: [dict(id=f"0x{o['id']:02x}", relative_offset=at - o['data'])
               for o in rows if o['data'] <= at and at + size <= o['data'] + o['size']]
        for kind, rows in (("data", rom.objects), ("legacy", rom.legacy_objects))
    }


def hex_dump(data, base=0):
    return "".join(f"{base + i:08x}  {data[i:i + 16].hex(' ')}\n"
                   for i in range(0, len(data), 16))


patterns = {
    "MMIO_SS0_u32le": struct.pack("<I", 0x82381c),
    "MMIO_SS1_u32le": struct.pack("<I", 0x823820),
    "relative_SS0_u32le": struct.pack("<I", 0x381c),
    "relative_SS1_u32le": struct.pack("<I", 0x3820),
    "relative_SS0_u16le": struct.pack("<H", 0x381c),
    "relative_SS1_u16le": struct.pack("<H", 0x3820),
    "observed_SS0_u32le": struct.pack("<I", 0x73776045),
    "observed_SS1_u32le": struct.pack("<I", 0x5007),
    "observed_mask_u32le": struct.pack("<I", 0x80842bcf),
    "repeated_8_u32le": struct.pack("<I", 0x88888888),
    "repeated_1_u32le": struct.pack("<I", 0x11111111),
}

paths = sorted((HERE / "chains").glob("*.rom"))
paths.append(ROOT / "work/root-analysis/gb202/dell-pro6000-98.02.8d/RTXPRO6000_98.02.8D.00.01_vbios.rom")
receipts = HERE / "receipts"
receipts.mkdir(exist_ok=True)
all_rows = []
object_data = {}
for path in paths:
    raw = path.read_bytes()
    rom = BlackwellRom(raw, str(path))
    integrity = rom.integrity()
    assert integrity['valid'], str(path)
    obj = next(o for o in rom.objects if o['id'] == 0x89)
    data = raw[obj['data']:obj['data'] + obj['size']]
    object_data[path.name] = data
    name = "dell-pro6000" if path == paths[-1] else path.stem
    (receipts / f"{name}.object89.bin").write_bytes(data)
    (receipts / f"{name}.object89.hex").write_text(hex_dump(data))
    row = dict(path=str(path.relative_to(ROOT)), sha256=digest(raw), size=len(raw),
               device=f"{rom.legacy['vendor']:04x}:{rom.legacy['device']:04x}",
               object_count=len(rom.objects), legacy_object_count=len(rom.legacy_objects),
               integrity=integrity,
               object89=dict(offset=obj['data'], size=obj['size'], sha256=digest(data),
                             first_16_bytes=data[:16].hex()))
    row['literal_patterns_not_semantics'] = {}
    for label, needle in patterns.items():
        hits = [dict(file_offset=at, owners=owners(rom, at, len(needle)))
                for at in positions(raw, needle)]
        row['literal_patterns_not_semantics'][label] = dict(bytes=needle.hex(), count=len(hits), hits=hits)

    # The EFI-excluding pointer translation matches the existing Vix parser.
    virtual = obj['data'] - rom.legacy['start'] - rom.efi['size']
    refs = []
    for at in positions(raw, struct.pack('<I', virtual)):
        refs.append(dict(file_offset=at, owners=owners(rom, at, 4),
                         bit_tokens=[dict(token=k, relative_offset=at - t['data'])
                                     for k, t in rom.tokens.items()
                                     if t['data'] <= at and at + 4 <= t['data'] + t['size']]))
    row['object89']['pointer_value'] = virtual
    row['object89']['pointer_references_not_field_schema'] = refs
    row['BIT_I'] = dict(rom.tokens['I'], raw=raw[rom.tokens['I']['data']:
                                              rom.tokens['I']['data'] + rom.tokens['I']['size']].hex())
    row['BIT_i'] = dict(rom.tokens['i'], raw=raw[rom.tokens['i']['data']:
                                              rom.tokens['i']['data'] + rom.tokens['i']['size']].hex())
    try:
        row['decoded_fans'] = rom.fan_coolers()
    except Exception as err:
        row['decoded_fans'] = dict(error=str(err))
    all_rows.append(row)

groups = defaultdict(list)
for row in all_rows[:-1]:
    groups[row['object89']['sha256']].append(Path(row['path']).name)
representatives = [names[0] for names in groups.values()]
assert len(representatives) == 2
a, b = (object_data[name] for name in representatives)
assert len(a) == len(b)
delta = [dict(offset=i, left=f"0x{x:02x}", right=f"0x{y:02x}")
         for i, (x, y) in enumerate(zip(a, b)) if x != y]
result = dict(
    caveats=[
        "Integrity validates known-format SHA384 object/directory hashes and image checksums; cryptographic signatures were not verified.",
        "Literal matches and pointer-shaped fields do not establish an instruction, field identity, active choice or hardware write.",
        "No local decoder establishes object 0x89 as NVINIT or defines a compact MMIO register scheme for its payload.",
        "Absence of literal addresses cannot exclude derived or compressed addresses.",
        "These are official ASUS package ROMs, not a readback of the user's installed board.",
    ],
    object89_groups=groups,
    object89_two_group_delta=dict(left=representatives[0], right=representatives[1], bytes=delta),
    roms=all_rows,
)
(HERE / 'analysis.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(dict(roms=len(all_rows), object89_groups=groups, group_delta=delta), indent=2))
