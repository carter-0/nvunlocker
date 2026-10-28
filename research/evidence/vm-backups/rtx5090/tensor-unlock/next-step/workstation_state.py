"""Read hardware and cached driver state for this VM's workstation override."""
import contextlib
import ctypes as C
import json
import sys
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query, read_fb
from read_gsp_regops import q

mode = sys.argv[1] if len(sys.argv) > 1 else 'status'
assert mode in ('status', 'enable', 'restore')
p = PmuAccess()
try:
    with contextlib.redirect_stdout(sys.stderr):
        heap_query(p)
    selectors = (p.read_reg(0x82381c), p.read_reg(0x823820))
    assert selectors == (0x88888088, 8), 'Enable the tensor unlock first.'
    word, readout = p.read_reg(0x823808), p.read_reg(0x823814)
    kind = int.from_bytes(read_fb(p, 0x7f4dc13e0, 4), 'little')
    assert word in (0x100080, 0x900080, 0x100088, 0x900088), hex(word)
    assert kind in (7, 13), kind
    enabled = bool(word & 0x800000)
    graphics = bool(word & 8)
    expected_readout = (0x333 if enabled else 0x233) & (~3 if graphics else 0xffffffff)
    assert readout == expected_readout, hex(readout)
    caps = (C.c_ubyte * 48)()
    req = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=p.s.sub,
        cmd=0x20801227, params=C.addressof(caps), paramsSize=C.sizeof(caps))
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, req)
    assert req.status == 0, hex(req.status)
    cached = bool(caps[1] & 4)
    if mode == 'status':
        print(json.dumps({'workstation_override': enabled,
                          'smooth_line_unlock': graphics,
                          'driver_workstation_capability': cached,
                          'feature_override': hex(word), 'feature_readout': hex(readout),
                          'temporary_helper_active': kind == 7,
                          'tensor': 'enabled'}))
    else:
        target = mode == 'enable'
        print('done' if enabled == target and cached == target and kind == 13 else
              'cleanup' if enabled == target else 'apply' if kind == 7 else 'bootstrap')
finally:
    p.close()
