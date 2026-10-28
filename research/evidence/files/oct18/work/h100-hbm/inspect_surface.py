import json,struct
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
SS=0x13daaae000
p=PmuAccess()
try:
    heads=[p.read_reg(a) for a in (0x10a800,0x10a820,0x10a4c8,0x10a4cc)]
    heap_query(p)
    new=[p.read_reg(a) for a in (0x10a800,0x10a820,0x10a4c8,0x10a4cc)]
    packet=read_fb(p,SS+0x200+((new[0]-1)&15)*0x800,0x800)
    reply=read_fb(p,SS+0x8200+((new[2]-1)&15)*0x800,0x800)
    desc=read_fb(p,SS,0x200)
    Path('pmu-descriptors.bin').write_bytes(desc)
    print(json.dumps({'heads_before':heads,'heads_after':new,'cmd_header':packet[:32].hex(),'reply_header':reply[:32].hex(),
       'heap_reply':[struct.unpack_from('<I',reply,o)[0] for o in (0x214,0x414)],'descriptors':[struct.unpack_from('<4I',desc,i) for i in range(0,len(desc),16)]}),flush=True)
    heap_query(p)
finally:p.close()
