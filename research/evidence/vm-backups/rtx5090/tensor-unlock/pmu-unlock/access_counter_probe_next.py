"""Allocate ordinary access-counter object and read capabilities only."""
import ctypes as C
import json
import struct
from pmu_transport import PmuAccess
from read_gsp_regops import q

p = PmuAccess()
obj = None
def ctl(handle, cmd, size, payload=None):
    b = (C.c_ubyte * size)()
    if payload: C.memmove(b, payload, len(payload))
    req = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=handle, cmd=cmd,
        params=C.addressof(b), paramsSize=size)
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, req)
    return req.status, bytes(b)

try:
    status, data = ctl(p.s.sub, 0x20801303, 0x404, struct.pack('<III',1,0x39,0))
    count = struct.unpack_from('<I', data, 8)[0]
    print(json.dumps({'counter_count_status': status, 'count': count}), flush=True)
    assert status == 0
    if count:
        try:
            obj = q.rm_alloc(p.s.fd, p.s.root, p.s.sub, 0xc365, C.c_uint32(0))
            print(json.dumps({'allocated': True}), flush=True)
            for cmd, size in ((0xc3650101,4),(0xc3650103,4),(0xc3650105,4),(0xc3650107,1)):
                status, data = ctl(obj,cmd,size)
                print(json.dumps({'cmd': hex(cmd), 'status': status,
                                  'value': int.from_bytes(data, 'little')}), flush=True)
        except Exception as e:
            print(json.dumps({'error': str(e)}), flush=True)
finally:
    if obj: print(json.dumps({'free': q.rm_free(p.s.fd,p.s.root,p.s.sub,obj)}),flush=True)
    p.close()
