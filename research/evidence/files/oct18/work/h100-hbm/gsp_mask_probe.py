"""Compare GSP regops with PMU writes to the same volatile fuse masks."""
import ctypes as C, json
from pmu_transport import PmuAccess
from access import RegOp, RegParams
p=PmuAccess()
def write(a,v):
    op=RegOp(regOp=1,regOffset=a,regValueLo=v,regAndNMaskLo=0xffffffff)
    par=RegParams(regOpCount=1,regOps=C.addressof(op))
    r=p.s.control(0x20800122,par)
    assert r==0 and op.regStatus==0,(r,op.regStatus)
try:
    for a,old,v in ((0x8200d4,0xfffffffc,0xffffffff),
                    (0x8200d8,0xffffff8f,0xffffff9f)):
        assert p.read_reg(a)==old
        try:
            write(a,v)
            print(json.dumps({'address':hex(a),'before':hex(old),'requested':hex(v),'after':hex(p.read_reg(a))}),flush=True)
        finally:
            write(a,old); assert p.read_reg(a)==old
finally:p.close()
