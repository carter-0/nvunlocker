import struct,json
from pmu_transport import PmuAccess
p=PmuAccess()
try:
    for off in [0x1000,0x8000,0x10000,0x18000,0x20000,0x28000,0x2c000,0x30000]:
        d=p.read_dmem(off,256)
        print(json.dumps({'offset':hex(off),'nonzero':sum(x!=0 for x in d),'words':[hex(x) for x in struct.unpack('<64I',d)]}),flush=True)
finally:p.close()
