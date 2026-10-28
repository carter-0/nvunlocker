import ctypes as C,json
from pmu_transport import PmuAccess
from access import RegOp,RegParams
p=PmuAccess()
try:
    print(json.dumps({'before':{hex(a):hex(p.read_reg(a)) for a in [0x820040,0x820084,0x820814,0x820c14,0x10a7b0,0x10a7b4,0x10a7b8,0x10a7bc]}}),flush=True)
    op=RegOp(regOp=1,regOffset=0x820814,regValueLo=0,regAndNMaskLo=0xffffffff)
    r=p.s.control(0x20800122,RegParams(regOpCount=1,regOps=C.addressof(op)))
    print(json.dumps({'restore_status':r,'op_status':op.regStatus,'ctrl':hex(p.read_reg(0x820814)),'effective':hex(p.read_reg(0x820c14))}),flush=True)
finally:p.close()
