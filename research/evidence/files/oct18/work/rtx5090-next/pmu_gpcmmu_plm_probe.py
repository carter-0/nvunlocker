"""Test only GPC0 ECC PLM's PL0-write bit with ECC disabled, then restore.

The PLM itself is a different access target from the rejected ECC_CONTROL.
This tests whether its low privilege field follows the mutable LTC/FUSE rule.
Source masks and injection controls are untouched.
"""
raise SystemExit('Closed experiment: PMU write500328 faults; do not repeat')

import ctypes as C
import json
from pmu_transport import PmuAccess
from pmu_vfe_live_next import VfeLive
from pmu_fb_read import heap_query

p = PmuAccess()
t = VfeLive(p)
lib = C.CDLL('/root/tensor-unlock/libsm_read_pulse_next.so')
lib.start_pulse.restype = lib.stop_pulse.restype = C.c_int
started = touched = False
original, candidate = 0x0884cbcf, 0x0884cbdf
try:
    assert p.read_reg(0x823810) == 0x2a2aaa
    assert lib.start_pulse() == 0
    started = True
    assert p.read_reg(0x504330) == 0xa04a0460
    assert p.read_reg(0x500328) == original
    assert p.read_reg(0x500310) == 0
    touched = True
    t._descriptor_write(0x500328, candidate)
    print(json.dumps({'requested_plm': hex(candidate),
                      'actual_plm': hex(p.read_reg(0x500328))}), flush=True)
finally:
    if touched and p.read_reg(0x500328) == candidate:
        t._descriptor_write(0x500328, original, pending_ok=True)
    print(json.dumps({'restored_plm': hex(p.read_reg(0x500328))}), flush=True)
    assert p.read_reg(0x500328) == original
    t.restore_descriptor(pending_ok=True)
    if started:
        assert lib.stop_pulse() == 0
    t.close()
    heap_query(p)
    p.close()
