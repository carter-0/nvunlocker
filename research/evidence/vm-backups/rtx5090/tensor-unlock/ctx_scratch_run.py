import subprocess,ctypes as C
exec(open('/root/tensor-unlock/cec0-context-throttle/fast_loop.py').read())
sys.path.insert(0,'/root/tensor-unlock')
import query_rates_v2_throttle as q
from ss1_api import Session,RegOp,RegParams
session=Session()
def reg(value=None):
    op=RegOp(regOp=0 if value is None else 1,regOffset=0x148c)
    if value is not None:op.regValueLo=value;op.regAndNMaskLo=0xffffffff
    p=RegParams(regOpCount=1,regOps=C.addressof(op))
    r=q.NVOS54_PARAMETERS(hClient=session.root,hObject=session.sub,cmd=0x20800122,
                         params=C.addressof(p),paramsSize=C.sizeof(p))
    q.ioctl_struct(session.fd,q.NV_ESC_RM_CONTROL,r)
    assert not(r.status or op.regStatus)
    return op.regValueLo
original=reg()
def trigger():dev.iface.rm_control(dev.subdevice,0x20801230,q.NV2080_CTRL_GR_GET_SM_ISSUE_RATE_MODIFIER_PARAMS())
try:
    print('scratch-before',hex(original),flush=True)
    trigger()
    subprocess.run([sys.executable,'fast_loop.py','--cubin','variants/wmma.cubin','--op-factor','2'],check=True,timeout=25)
    trigger()
    print('scratch-after-injection-before-dispatch',hex(reg()),flush=True)
    print('parent-dispatch',next(timer),flush=True)
    print('scratch-after-dispatch',hex(reg()),flush=True)
    trigger()
finally:
    reg(original)
    session.close()
