"""Extract embedded bindata from the already downloaded 580.95.05 GSP image.

The separate rm.bindata.bin mapping is absent from RM's PT_LOAD entries.
Its virtual base is 0x04400000, at offset 0x01129000 in our RM-tail file.
Validate candidates by the public BINDATA_STORAGE_PVT layout and exact
decompressed size; do not treat arbitrary ELF magic inside ciphertext as code.
"""
from pathlib import Path
import json, struct, zlib

B = Path('work/root-analysis/gb202/gsp_rm_inner_1a0040.elf').read_bytes()
BIAS = 0x32d7000
OUT = Path('work/rtx5090-unlock/bindata580')

def get(va):
    actual, compressed, ptr, flags = struct.unpack_from('<IIQI', B, va-BIAS)
    assert 0 < actual < 0x4000000 and 0 < compressed <= actual+1024
    assert flags in (2, 3, 6, 7) and 0x4400000 <= ptr < va
    raw = B[ptr-BIAS:ptr-BIAS+compressed]
    data = zlib.decompress(raw, -15) if flags & 1 else raw
    assert len(data) == actual
    return data, dict(descriptor=hex(va), pointer=hex(ptr), actual=actual,
                      compressed=compressed, flags=flags,
                      file=f'{va:08x}-{actual:x}.bin')

if __name__ == '__main__':
    OUT.mkdir(exist_ok=True)
    rows = []
    for va in range(0x7870000, 0x7890000, 8):
        if not 0 <= va-BIAS < len(B)-24: continue
        try: data, row = get(va)
        except (AssertionError, zlib.error): continue
        rows.append(row)
        if len(data) >= 1024: (OUT/row['file']).write_bytes(data)
    (OUT/'index-all.json').write_text(json.dumps(rows, indent=2))
    print(f'{len(rows)} validated entries')
