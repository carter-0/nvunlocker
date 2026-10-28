"""Query standard hardware access-bit buffer allocation through the RM ABI.

No direct hardware writes. Free each ordinary RM object before the next query.
"""
import ctypes as C
import json
from pmu_transport import PmuAccess
from read_gsp_regops import q

class Allocation(C.Structure):
    _fields_ = [('dirty', C.c_uint8), ('granularity', C.c_uint32),
               ('mask', C.c_uint64 * 64), ('entries', C.c_uint32),
               ('space', C.c_uint32)]

class Dump(C.Structure):
    _fields_ = [('metadata', C.c_uint8), ('op', C.c_uint32),
               ('bits', C.c_uint64 * 64), ('gpc_disable', C.c_uint64),
               ('hub_disable', C.c_uint32), ('hsce_disable', C.c_uint16),
               ('link_disable', C.c_uint8)]

assert C.sizeof(Allocation) == 528 and C.sizeof(Dump) == 536
p = PmuAccess()
try:
    for cls in (0xc863, 0xc763):
        params = Allocation()
        handle = None
        try:
            handle = q.rm_alloc(p.s.fd, p.s.root, p.s.sub, cls, params)
            print(json.dumps({'class': hex(cls), 'allocated': True,
                'dirty': params.dirty, 'granularity': params.granularity,
                'reserved_bits': sum(x.bit_count() for x in params.mask),
                'entries': params.entries, 'space': params.space}), flush=True)
            dump = Dump(metadata=1, op=2)
            ctl = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=handle,
                cmd=0xc7630103, params=C.addressof(dump), paramsSize=C.sizeof(dump))
            q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, ctl)
            print(json.dumps({'class': hex(cls), 'dump_status': ctl.status,
                'set_bits': sum(x.bit_count() for x in dump.bits),
                'gpc_disable': hex(dump.gpc_disable), 'hub_disable': hex(dump.hub_disable)}), flush=True)
        except Exception as e:
            print(json.dumps({'class': hex(cls), 'error': str(e)}), flush=True)
        finally:
            if handle:
                print(json.dumps({'free': q.rm_free(p.s.fd, p.s.root, p.s.sub, handle)}), flush=True)
finally:
    p.close()
