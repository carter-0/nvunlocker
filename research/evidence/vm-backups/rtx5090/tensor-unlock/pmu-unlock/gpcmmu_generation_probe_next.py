"""Compare fresh translation fills with GPCMMU checking enabled/disabled.

Only the previously mapped ECC selector is changed; no diagnostic register,
counter, status, IRQ mask, or privilege register writes.
"""
import ctypes as C
import json
import os
import threading
import time
from sm_init_session_next import SmInitPmuAccess
from pmu_vfe_live_next import VfeLive

p = SmInitPmuAccess()
t = VfeLive(p)
lib = C.CDLL('/root/tensor-unlock/libgpcmmu_memory_probe_next.so')
fault = False
initialized = False
def state(label):
    count = p.read_reg(0x50031c)
    print(json.dumps({'state': label, 'selector': hex(p.read_reg(0x823810)),
        'count': hex(count), 'status': hex(p.read_reg(0x500314)),
        'esr': hex(p.read_reg(0x500324)), 'address': hex(p.read_reg(0x500320))}), flush=True)
    return count

def checked(label, fn):
    global fault
    result = []
    worker = threading.Thread(target=lambda: result.append(fn()), daemon=True)
    worker.start()
    deadline = time.monotonic() + 3
    pending = None
    while worker.is_alive() and time.monotonic() < deadline:
        status, esr = p.read_reg(0x500314), p.read_reg(0x500324)
        if status or esr:
            if pending is None: pending = time.monotonic()
            if time.monotonic() - pending > .05:
                fault = True
                break
        else:
            pending = None
        worker.join(.002)
    fault |= worker.is_alive() or result != [0]
    state(label)
    if fault: raise RuntimeError(label + ' failed: ' + repr(result))

def selector(enabled):
    value = 0x3a2aaa if enabled else 0x2a2aaa
    t.index_write(0x823810, value)
    assert p.read_reg(0x823810) == value

try:
    assert p.read_reg(0x823810) == 0x2a2aaa
    assert lib.setup() == 0
    initialized = True
    assert lib.run(359) == 0
    selector(True)
    for i in range(2):
        checked('warm_map_' + str(i), lib.remap)
        checked('warm_read_' + str(i), lambda i=i: lib.run(367+i))
    for i in range(4):
        before = state('cycle_' + str(i) + '_start')
        selector(False)
        checked('disabled_map_' + str(i), lib.remap)
        checked('disabled_fill_' + str(i), lambda i=i: lib.run(379+i))
        selector(True)
        checked('reenabled_existing_' + str(i), lambda i=i: lib.run(389+i))
        middle = state('cycle_' + str(i) + '_reenabled')
        checked('enabled_map_' + str(i), lib.remap)
        checked('enabled_fill_' + str(i), lambda i=i: lib.run(397+i))
        after = state('cycle_' + str(i) + '_end')
        print(json.dumps({'cycle': i,
            'off_fill_then_on_delta': ((middle & 0xffff)-(before & 0xffff)) & 0xffff,
            'on_fill_delta': ((after & 0xffff)-(middle & 0xffff)) & 0xffff}), flush=True)
finally:
    selector(False)
    t.restore_descriptor(pending_ok=True)
    state('restored')
    t.close()
    if fault: os._exit(71)
    if initialized: assert lib.cleanup() == 0
    p.close()
