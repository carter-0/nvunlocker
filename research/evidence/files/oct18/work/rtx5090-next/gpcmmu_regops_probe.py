"""Read native GB202 GPC0 registers through ordinary GSP RM regops.

Optional zero-write checks transport only; it does not prove the write latched.
Optional pl0-map tries only the defined PL0 write-enable bit and restores it.
No injection bits are set by this probe.
"""
import ctypes as C
import json
import sys
from pmu_transport import PmuAccess
from read_gsp_regops import q, RegOp, RegParams

p = PmuAccess()
lib = C.CDLL('/root/tensor-unlock/libsm_read_pulse_next.so')
lib.start_pulse.restype = lib.stop_pulse.restype = C.c_int
started = False

def batch(specs):
    ops = (RegOp * len(specs))()
    for op, (address, value) in zip(ops, specs):
        op.regOffset = address
        op.regValueLo = 0xa5a5a5a5 if value is None else value
        if value is not None:
            assert (address == 0x500310 and value == 0 or
                    address == 0x500328 and value in (0x0884cbcf, 0x0884cbdf))
            op.regOp = 1
            op.regAndNMaskLo = 0xffffffff
    params = RegParams(regOpCount=len(ops), regOps=C.addressof(ops))
    ctl = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=p.s.sub,
        cmd=0x20800122, params=C.addressof(params), paramsSize=C.sizeof(params))
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, ctl)
    result = {'status': ctl.status, 'operations': [
        {'offset': hex(o.regOffset), 'op': o.regOp,
         'status': o.regStatus, 'value': hex(o.regValueLo),
         'bar': hex(p.read_reg(o.regOffset))} for o in ops]}
    print(json.dumps(result), flush=True)
    assert ctl.status == 0 and all(o.regStatus == 0 for o in ops)
    return result

try:
    assert p.read_reg(0x823810) == 0x2a2aaa
    assert lib.start_pulse() == 0
    started = True
    assert p.read_reg(0x504330) == 0xa04a0460
    assert p.read_reg(0x500310) == 0
    batch([(a, None) for a in (0x504330, 0x4041f4, 0x500310,
                               0x500314, 0x50031c, 0x500324, 0x500328)])
    if sys.argv[1:] == ['zero-write']:
        batch([(0x500310, 0), (0x500310, None)])
    elif sys.argv[1:] == ['pl0-map']:
        assert p.read_reg(0x500328) == 0x0884cbcf
        try:
            batch([(0x500328, 0x0884cbdf), (0x500328, None)])
        finally:
            if p.read_reg(0x500328) == 0x0884cbdf:
                batch([(0x500328, 0x0884cbcf), (0x500328, None)])
            assert p.read_reg(0x500328) == 0x0884cbcf
    elif sys.argv[1:]:
        raise ValueError('optional argument: zero-write or pl0-map')
finally:
    if started:
        assert lib.stop_pulse() == 0
    p.close()
