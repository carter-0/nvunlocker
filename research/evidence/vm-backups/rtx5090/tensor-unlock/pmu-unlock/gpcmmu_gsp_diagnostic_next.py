"""Exact native GB202 diagnostic sequence via GSP, never via PMU.

Only GPC0 ECC_CONTROL bit5 and the native temporary FE_CG1 value are used.
No writes to status, counters, interrupt masks, or privilege masks.
"""
import ctypes as C
import json
from read_gsp_regops import q, RegOp, RegParams

class GpcDiagnostic:
    def __init__(self, p):
        self.p = p

    def batch(self, specs):
        ops = (RegOp * len(specs))()
        for op, (address, value) in zip(ops, specs):
            assert address in (0x4041f4, 0x500310)
            op.regOffset = address
            if value is not None:
                assert value in ((0, 0x2000) if address == 0x4041f4 else (0, 0x20))
                op.regOp = 1
                op.regValueLo = value
                op.regAndNMaskLo = 0xffffffff
        params = RegParams(regOpCount=len(ops), regOps=C.addressof(ops))
        ctl = q.NVOS54_PARAMETERS(hClient=self.p.s.root, hObject=self.p.s.sub,
            cmd=0x20800122, params=C.addressof(params), paramsSize=C.sizeof(params))
        q.ioctl_struct(self.p.s.fd, q.NV_ESC_RM_CONTROL, ctl)
        print(json.dumps({'gsp_diagnostic': ctl.status, 'ops': [
            [hex(o.regOffset), o.regOp, o.regStatus, hex(o.regValueLo)]
            for o in ops]}), flush=True)
        assert ctl.status == 0 and all(o.regStatus == 0 for o in ops)
        return [o.regValueLo for o in ops]

    def arm(self):
        assert self.p.read_reg(0x823814) == 0x80000330
        assert self.p.read_reg(0x500310) == self.p.read_reg(0x4041f4) == 0
        try:
            self.batch([(0x4041f4, 0x2000), (0x4041f4, None),
                        (0x500310, 0x20), (0x500310, None), (0x4041f4, 0)])
        finally:
            if self.p.read_reg(0x4041f4) == 0x2000:
                self.batch([(0x4041f4, 0)])
        assert self.p.read_reg(0x4041f4) == 0

    def clear(self):
        ctrl, cg = self.p.read_reg(0x500310), self.p.read_reg(0x4041f4)
        assert ctrl in (0, 0x20) and cg in (0, 0x2000), (hex(ctrl), hex(cg))
        if ctrl:
            self.batch([(0x4041f4, 0x2000), (0x500310, 0), (0x4041f4, 0)])
        elif cg:
            self.batch([(0x4041f4, 0)])
        assert self.p.read_reg(0x500310) == self.p.read_reg(0x4041f4) == 0
