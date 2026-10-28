import json,struct
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
p=PmuAccess()
try:
    heap_query(p)
    b=read_fb(p,0x13dac503b0,0x1de50);Path('vfe-set-original.bin').write_bytes(b)
    count=struct.unpack_from('<I',b,4)[0]
    print(json.dumps({'header':b[:48].hex(),'count':count,'entries':[{'id':i,'type':b[0x30+i*0x1e0],'first16':b[0x30+i*0x1e0:0x40+i*0x1e0].hex(),'payload':b[0x30+i*0x1e0+0x130:0x30+(i+1)*0x1e0].hex()} for i in range(count)]}),flush=True)
    heap_query(p)
finally:p.close()
