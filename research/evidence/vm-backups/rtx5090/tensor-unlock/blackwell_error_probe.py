"""One selector trial with GB202's RISC-V error-register offsets."""
import ctypes as C
import sys
sys.path.insert(0, '/root/tensor-unlock')
from ss1_api import Session, q, RegOp, RegParams

s = Session()
def read(address):
    op = RegOp(regOp=0, regType=0, regOffset=address)
    p = RegParams(regOpCount=1, regOps=C.addressof(op))
    r = q.NVOS54_PARAMETERS(hClient=s.root, hObject=s.sub, cmd=0x20800122,
                          params=C.addressof(p), paramsSize=C.sizeof(p))
    q.ioctl_struct(s.fd, q.NV_ESC_RM_CONTROL, r)
    return f'{op.regValueLo:08x}' if not (r.status or op.regStatus) else f'ERROR:{r.status:x}/{op.regStatus:x}'

def snap(label):
    offsets = [0x388, 0x3ec, 0x420, 0x424, 0x428, 0x42c, 0x430]
    print(label, {f'{base+off:x}': read(base+off)
                  for base in (0x111000, 0x841000) for off in offsets}, flush=True)
try:
    snap('before')
    print('selector-before', hex(s.read('before')), flush=True)
    s.operation(write=8, label='test')
    snap('after-write')
    print('selector-after', hex(s.read('after')), flush=True)
finally:
    print('selector-restored', hex(s.restore()), flush=True)
    s.close()
