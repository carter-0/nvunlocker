"""Insert an encoding-derived native tensor multicast into our own SM120 cubin.

Compile-only SM90 samples establish UTMALDG's explicit mask operand encoding;
the mask is the upper 16 bits of the operand. Preserve the SM120 ELF metadata.
"""
from pathlib import Path
import json
import re
import struct

source = Path('/root/tensor-unlock/tma-tensor-sm120-reference.cubin')
original = source.read_bytes()
assert original[:5] == b'\x7fELF\x02'
shoff = struct.unpack_from('<Q', original, 40)[0]
entsize, count, strings_index = struct.unpack_from('<HHH', original, 58)
assert entsize == 64
sections = [struct.unpack_from('<IIQQQQIIQQ', original, shoff+i*64) for i in range(count)]
strings = original[sections[strings_index][4]:sections[strings_index][4]+sections[strings_index][5]]
matches = [s for s in sections if strings[s[0]:].split(b'\0',1)[0] == b'.text.tma_tensor_probe']
assert len(matches) == 1
base, size = matches[0][4:6]
lines = source.with_suffix('.sass').read_text().splitlines()
ops = {}
for i, line in enumerate(lines):
    m = re.search(r'/\*([0-9a-f]+)\*/\s+(.*?)\s*/\* 0x([0-9a-f]{16}) \*/', line)
    if not m: continue
    hi = re.search(r'0x([0-9a-f]{16})', lines[i+1]); assert hi
    addr = int(m[1],16); words = (int(m[3],16), int(hi[1],16))
    assert struct.unpack_from('<QQ', original, base+addr) == words
    ops[addr] = (m[2], words)
for addr, text in {
    0x2b0:'NOP', 0x3d0:'UMOV UR4, 0x400', 0x430:'BRA P1, 0x520',
    0x500:'CALL.ABS.NOINC R2', 0x510:'BRA 0x5b0',
    0x520:'PLOP3.LUT P0', 0x530:'LDCU.64 UR8', 0x540:'UMOV UR6, URZ',
    0x550:'UMOV UR7, URZ', 0x560:'ELECT P1',
    0x570:'UTMALDG.2D [UR4], [UR8]', 0x590:'PLOP3.LUT P1',
}.items():
    assert text in ops[addr][0], (hex(addr), ops[addr])
assert ops[0x570][1][0] == 0x00000004080075b4
assert ops[0x570][1][1] == 0x0013d80008008000
for mask in (1, 2, 3):
    data = bytearray(original)
    replacements = {a: ops[0x2b0][1] for a in range(0x430, 0x510, 16)}
    # Existing UR4/5 = destination/barrier. Set descriptor UR8:9, coords UR6:7,
    # and explicit mask UR10, then use the same ELECT arrangement as native local TMA.
    for dst, src in ((0x440,0x520),(0x450,0x530),(0x460,0x540),
                     (0x470,0x550),(0x490,0x560),(0x4b0,0x580),(0x4c0,0x590)):
        replacements[dst] = ops[src][1]
    replacements[0x480] = ((mask << 48) | 0x000a7882, ops[0x3d0][1][1])
    # Explicit UR operand: opcode 73b4 vs implicit 75b4; MULTICAST high bit 11.
    replacements[0x4a0] = (0x00000004080073b4, 0x0013d8000800880a)
    for addr, words in replacements.items(): struct.pack_into('<QQ',data,base+addr,*words)
    dest = source.with_name(f'tma-tensor-sm120-native-mask{mask}.cubin')
    dest.write_bytes(data)
    changed = [i for i, (a,b) in enumerate(zip(original,data)) if a!=b]
    assert all(base+0x430 <= i < base+0x510 for i in changed)
    print(json.dumps({'mask':mask,'instructions_changed':len(replacements),'changed_bytes':len(changed)}))
