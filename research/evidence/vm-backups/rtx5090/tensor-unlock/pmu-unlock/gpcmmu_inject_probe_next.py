"""One native GPC0 parity diagnostic, on this process's memory workload."""
import ctypes as C
import json
import os
import threading
import time
from sm_init_session_next import SmInitPmuAccess
from pmu_vfe_live_next import VfeLive
from pmu_fb_read import heap_query
from gpcmmu_gsp_diagnostic_next import GpcDiagnostic

p = SmInitPmuAccess()
t = VfeLive(p)
diag = GpcDiagnostic(p)
lib = C.CDLL('/root/tensor-unlock/libgpcmmu_memory_probe_next.so')
for name in ('setup', 'run', 'remap', 'cleanup'):
    getattr(lib, name).restype = C.c_int
lib.run.argtypes = [C.c_uint]
fault = False
initialized = False
injection_attempted = False

def snapshot(label):
    regs = (0x823810, 0x823814, 0x4041f4, 0x500310, 0x500314,
            0x500318, 0x50031c, 0x500320, 0x500324)
    values = {hex(a): hex(p.read_reg(a)) for a in regs}
    print(json.dumps({'state': label, 'registers': values}), flush=True)
    return p.read_reg(0x50031c)

def checked_stage(label, fn):
    global fault
    results = []
    worker = threading.Thread(target=lambda: results.append(fn()), daemon=True)
    worker.start()
    deadline = time.monotonic() + 3
    pending_since = None
    while worker.is_alive() and time.monotonic() < deadline:
        if p.read_reg(0x500314) or p.read_reg(0x500324):
            if pending_since is None: pending_since = time.monotonic()
            if time.monotonic() - pending_since > 0.05:
                fault = True
                break
        else:
            pending_since = None
        worker.join(timeout=0.002)
    fault |= worker.is_alive() or results != [0]
    print(json.dumps({'stage': label, 'results': results, 'fault': fault}), flush=True)
    snapshot(label)
    if fault: raise RuntimeError(label + ' failed or stalled')

try:
    assert p.read_reg(0x823810) == 0x2a2aaa and p.read_reg(0x823814) == 0x330
    assert p.read_reg(0x500310) == p.read_reg(0x4041f4) == 0
    assert lib.setup() == 0
    initialized = True
    assert lib.run(17) == 0
    t.index_write(0x823810, 0x3a2aaa)
    for i in range(2):
        checked_stage('warm_map_' + str(i), lib.remap)
        checked_stage('warm_read_' + str(i), lambda i=i: lib.run(103 + i))
    checked_stage('prepare_fresh_mapping', lib.remap)
    before = snapshot('before_injection')
    injection_attempted = True
    diag.arm()
    snapshot('after_arm')
    checked_stage('diagnostic_read', lambda: lib.run(211))
    after = snapshot('after_diagnostic_read')
    diag.clear()
    delta = ((after & 0xffff) - (before & 0xffff)) & 0xffff
    print(json.dumps({'injected_uncorrected_count_delta': delta,
                      'diagnostic_observed': delta > 0}), flush=True)
    assert delta > 0, 'No diagnostic error was observed; do not claim active checking'
    checked_stage('post_diagnostic_read', lambda: lib.run(239))
finally:
    try:
        if injection_attempted:
            diag.clear()
    finally:
        t.index_write(0x823810, 0x2a2aaa, pending_ok=True)
        t.restore_descriptor(pending_ok=True)
    snapshot('restored')
    t.close()
    if fault: os._exit(71)
    if initialized: assert lib.cleanup() == 0
    heap_query(p)
    p.close()
