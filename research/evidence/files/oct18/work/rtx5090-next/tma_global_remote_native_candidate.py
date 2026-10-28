"""Create narrowly scoped native-multicast candidates in our own SM120 cubin.

SM90a/SM120a compile-only samples identify identical UBLKCP encodings, with
MULTICAST at high-qword bit11 and {mask16,size_in_16B16} packed in its UR.
No architecture-header change, driver patch, or firmware patch.
"""
from pathlib import Path
import json
import re
import struct

source = Path('/root/tensor-unlock/tma-global-remote-sm120-reference.cubin')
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
lines = Path('/root/tensor-unlock/tma-global-remote-sm120-reference.sass').read_text().splitlines()
ops = {}
for i,line in enumerate(lines):
    m=re.search(r'/\*([0-9a-f]+)\*/\s+(.*?)\s*/\* 0x([0-9a-f]{16}) \*/',line)
    if not m:continue
    hi=re.search(r'0x([0-9a-f]{16})',lines[i+1]);assert hi
    addr=int(m[1],16);words=(int(m[3],16),int(hi[1],16))
    assert struct.unpack_from('<QQ',original,base+addr)==words
    ops[addr]=(m[2],words)
assert '@!P0 BRA 0x5e0' in ops[0x4f0][0]
assert 'LEPC R20' in ops[0x5b0][0]
assert 'CALL.ABS.NOINC R2' in ops[0x5c0][0]
assert 'UMOV UR8, 0x100' in ops[0x600][0]
assert 'UBLKCP.S.G [UR6], [UR4], UR8' in ops[0x620][0]
data=bytearray(original)
nop=(0x7918,0x000fea0000000000)
copy=ops[0x620][1]
# Retain the old helper-call wait dependencies as well as native-copy waits.
copy=(copy[0],copy[1]|(ops[0x5c0][1][1]&0x03f0000000000000))
for addr,words in ((0x4f0,nop),(0x5b0,ops[0x600][1]),(0x5c0,copy)):
    struct.pack_into('<QQ',data,base+addr,*words)
dest=source.with_name('tma-global-remote-sm120-native.cubin')
dest.write_bytes(data)
changed=[i for i,(a,b) in enumerate(zip(data,original)) if a!=b]
assert all(any(base+a<=i<base+a+16 for a in (0x4f0,0x5b0,0x5c0)) for i in changed)
print(json.dumps({'changed_bytes':len(changed),'multicast':False,'force_same_site_local_control':True}))
