import json
from pmu_transport import PmuAccess
p=PmuAccess()
try:
    before=p.read_reg(0x10a1c0)
    vals=p.batch([(0x10a1c0,0x0202c000),(0x10a1c0,None),(0x10a1c4,None),(0x10a1c0,None),(0x10a1c0,before)])
    print(json.dumps({'cursor_test':[hex(x) for x in vals],'cursor_restored':hex(p.read_reg(0x10a1c0)),
       'registers':{hex(a):hex(p.read_reg(a)) for a in [0x10a100,0x10a108,0x10a10c,0x10a104,0x10a480,0x10a47c,0x10a48c,0x10a7b0,0x10fd40,0x1700]}}))
finally:p.close()
