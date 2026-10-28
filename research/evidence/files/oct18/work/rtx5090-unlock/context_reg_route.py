import ctypes as C
import sys
sys.path.insert(0, '/root/tensor-unlock')
from read_gsp_regops import RegOp, RegParams
from tinygrad.runtime import ops_nv
from tinygrad.device import Device

allocations = []
original = ops_nv.NVKIface.rm_alloc
def record(self, parent, clss, params=None, root=None):
    result = original(self, parent, clss, params, root)
    allocations.append((clss, result, parent))
    return result
ops_nv.NVKIface.rm_alloc = record
dev = Device['NV']
dev.fifos
dev.synchronize()
channels = [h for clss, h, parent in allocations if clss == dev.iface.gpfifo_class]
print('channels', [hex(h) for h in channels], flush=True)
for channel in channels[:1]:
    for kind in (1, 2, 4):
        op = RegOp(regOp=0, regType=kind, regOffset=0x823820, regValueLo=0xa5a5a5a5)
        params = RegParams(hClientTarget=dev.iface.root, hChannelTarget=channel,
                          regOpCount=1, regOps=C.addressof(op))
        try:
            dev.iface.rm_control(dev.subdevice, 0x20800122, params)
            print('route', kind, 'status', op.regStatus, 'value', hex(op.regValueLo), flush=True)
        except RuntimeError as exc:
            print('route', kind, str(exc), 'op_status', op.regStatus, flush=True)
