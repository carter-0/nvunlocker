"""Read hardware state for the validated GB202 smooth-line throughput override."""
import contextlib
import json
import sys
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query, read_fb

mode = sys.argv[1] if len(sys.argv) > 1 else 'status'
assert mode in ('status', 'enable', 'restore')
p = PmuAccess()
try:
    with contextlib.redirect_stdout(sys.stderr): heap_query(p)
    assert (p.read_reg(0x82381c), p.read_reg(0x823820)) == (0x88888088, 8), 'Enable the tensor unlock first.'
    word, readout = p.read_reg(0x823808), p.read_reg(0x823814)
    kind = int.from_bytes(read_fb(p, 0x7f4dc13e0, 4), 'little')
    assert word in (0x100080, 0x900080, 0x100088, 0x900088), hex(word)
    assert kind in (7, 13), kind
    enabled, workstation = bool(word & 8), bool(word & 0x800000)
    expected = (0x333 if workstation else 0x233) & (~3 if enabled else 0xffffffff)
    assert readout == expected, hex(readout)
    if mode == 'status':
        print(json.dumps({'smooth_line_unlock': enabled, 'workstation_override': workstation,
                          'feature_override': hex(word), 'feature_readout': hex(readout),
                          'temporary_helper_active': kind == 7, 'tensor': 'enabled'}))
    else:
        target = mode == 'enable'
        print('done' if enabled == target and kind == 13 else 'cleanup' if enabled == target else
              'apply' if kind == 7 else 'bootstrap')
finally:
    p.close()
