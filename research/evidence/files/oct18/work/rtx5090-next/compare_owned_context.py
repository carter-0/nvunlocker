"""Identify repeatable context words associated with only the workstation flag."""
from pathlib import Path
import json
import struct
import sys
root=Path(sys.argv[1])
for kind in (0,2):
    paths=[root/name/f'buffer-{kind}.bin' for name in ('pro-0','pro-1','stock-0','stock-1','pro-2')]
    data=[p.read_bytes() for p in paths]
    assert len({len(d) for d in data})==1
    words=[struct.unpack('<'+'I'*(len(d)//4),d) for d in data]
    stable=[]; dynamic=0
    for i,(p0,p1,s0,s1,p2) in enumerate(zip(*words)):
        if p0==p1==p2 and s0==s1:
            if p0!=s0:stable.append({'offset':hex(i*4),'pro':hex(p0),'stock':hex(s0),'xor':hex(p0^s0)})
        else:dynamic+=1
    result={'buffer_type':kind,'size':len(data[0]),'dynamic_words':dynamic,
            'repeatable_workstation_differences':len(stable),'differences':stable}
    (root/f'comparison-{kind}.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({**result,'differences':stable[:100]}))
