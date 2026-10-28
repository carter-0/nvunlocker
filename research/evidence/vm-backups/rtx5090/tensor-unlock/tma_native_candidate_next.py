"""Create narrowly scoped native-multicast candidates in our own SM120 cubin.

SM90a/SM120a compile-only samples identify identical UBLKCP encodings, with
MULTICAST at high-qword bit11 and {mask16,size_in_16B16} packed in its UR.
No architecture-header change, driver patch, or firmware patch.
"""
from pathlib import Path
import json
import re
import struct

source = Path('/root/tensor-unlock/tma-sm120-reference.cubin')
original = source.read_bytes()
assert original[:5] == b'\x7fELF\x02'
shoff = struct.unpack_from('<Q', original, 40)[0]
entsize, count, strings_index = struct.unpack_from('<HHH', original, 58)
assert entsize == 64
sections = [struct.unpack_from('<IIQQQQIIQQ', original, shoff+i*64) for i in range(count)]
strings = original[sections[strings_index][4]:sections[strings_index][4]+sections[strings_index][5]]
text_sections = [s for s in sections if strings[s[0]:].split(b'\0',1)[0] == b'.text._Z5probePKjPjS1_i']
assert len(text_sections)==1
base, size = text_sections[0][4:6]
lines = Path('/root/tensor-unlock/tma-sm120-reference.sass').read_text().splitlines()
ops = {}
for i,line in enumerate(lines):
    m=re.search(r'/\*([0-9a-f]+)\*/\s+(.*?)\s*/\* 0x([0-9a-f]{16}) \*/',line)
    if not m:continue
    hi=re.search(r'0x([0-9a-f]{16})',lines[i+1]);assert hi
    addr=int(m[1],16);words=(int(m[3],16),int(hi[1],16))
    assert struct.unpack_from('<QQ',original,base+addr)==words
    ops[addr]=(m[2],words)
assert 'LEPC R20' in ops[0x4d0][0]
assert 'CALL.ABS.NOINC R2' in ops[0x4e0][0]
assert 'UMOV UR8, 0x100' in ops[0x520][0]
assert 'UBLKCP.S.G [UR4], [UR6], UR8' in ops[0x540][0]
move=ops[0x520][1];copy=ops[0x540][1]
assert move[0]>>32 == 0x100 and not (copy[1]&0x800)
for label,mask,move_at,copy_at in [('single',1,0x520,0x540),('two',3,0x4d0,0x4e0),('two-local',1,0x4d0,0x4e0),('two-remote',2,0x4d0,0x4e0)]:
    data=bytearray(original)
    packed=(mask<<16)|0x100
    struct.pack_into('<QQ',data,base+move_at,(move[0]&0xffffffff)|(packed<<32),move[1])
    struct.pack_into('<QQ',data,base+copy_at,copy[0],copy[1]|0x800)
    dest=source.with_name('tma-sm120-native-'+label+'.cubin')
    dest.write_bytes(data)
    changed=[i for i,(a,b) in enumerate(zip(data,original)) if a!=b]
    assert all(base+move_at<=i<base+move_at+16 or base+copy_at<=i<base+copy_at+16 for i in changed)
    print(json.dumps({'candidate':label,'mask':mask,'packed_size_mask':hex(packed),
        'instructions':[hex(move_at),hex(copy_at)],'changed_bytes':len(changed)}))
