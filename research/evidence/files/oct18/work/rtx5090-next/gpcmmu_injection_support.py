"""Read-only native R580 ECC injection-support query, no error injection."""
import ctypes as C
import json
import struct
from pmu_transport import PmuAccess
from read_gsp_regops import q
p = PmuAccess()
try:
    b = (C.c_ubyte * 8)()
    struct.pack_into('<I', b, 0, 11)
    ctl = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=p.s.sub,
                             cmd=0x2080b408, params=C.addressof(b), paramsSize=8)
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, ctl)
    print(json.dumps({'unit': 11, 'status': ctl.status, 'returned': bytes(b).hex(),
                      'correctable': b[4], 'uncorrectable': b[5],
                      'gpc0_plm': hex(p.read_reg(0x500328))}), flush=True)
finally:
    p.close()
