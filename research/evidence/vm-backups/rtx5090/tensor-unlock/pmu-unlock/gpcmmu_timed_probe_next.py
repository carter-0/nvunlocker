"""Equal-duration ECC trials with pre-opened restoration transport."""
import ctypes as C
import json
import os
import select
import subprocess
import sys
import threading
import time
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
from pmu_vfe_live_next import VfeLive

mode = sys.argv[1]
assert mode in ('idle', 'repeat', 'prewarm', 'remap', 'switches', 'new_maps', 'precision')
if os.environ.get('GPCMMU_SM_INIT') == '1':
    from sm_init_session_next import SmInitPmuAccess
    p = SmInitPmuAccess()
else:
    p = PmuAccess()
t = VfeLive(p)
library = os.environ.get('GPCMMU_LIBRARY', 'libgpcmmu_memory_probe_next.so')
assert library in ('libgpcmmu_memory_probe_next.so', 'libgpcmmu_memory_prime_next.so')
library_path = '/root/tensor-unlock/' + library
lib = C.CDLL(library_path)
lib.run.argtypes = [C.c_uint]
for name in ('setup', 'run', 'cleanup'):
    getattr(lib, name).restype = C.c_int
assert p.read_reg(0x823810) == 0x2a2aaa
assert p.read_reg(0x823814) == 0x330
assert lib.setup() == 0
assert lib.run(17) == 0
if mode in ('remap', 'new_maps'):
    lib.remap.restype = C.c_int
    assert lib.remap() == 0
    assert lib.run(29) == 0
child = None
def child_until(marker, seconds):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        if select.select([child.stdout], [], [], 0.05)[0]:
            line = child.stdout.readline().decode()
            if not line: raise RuntimeError('child exited before ' + marker)
            print('child: ' + line.rstrip(), flush=True)
            if line.strip() == marker: return
    raise TimeoutError(marker)

if mode in ('prewarm', 'switches'):
    child_code = '''import ctypes as C,sys
p=C.CDLL(sys.argv[1])
assert p.setup()==0
assert p.run(41)==0
print('CHILD_READY',flush=True)
for index,line in enumerate(sys.stdin):
 if line.strip()=='exit': break
 assert line.strip()=='run'
 assert p.run(103+index)==0
 print('CHILD_DONE',flush=True)
assert p.cleanup()==0
'''
    child = subprocess.Popen([sys.executable, '-u', '-c', child_code, library_path],
                             stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                             bufsize=0)
    child_until('CHILD_READY', 10)
    assert lib.run(59) == 0

def state(label):
    regs = (0x823810, 0x823814, 0x500314, 0x500318, 0x50031c, 0x500320, 0x500324)
    print(json.dumps({'state': label, 'mode': mode,
                      'registers': {hex(a): hex(p.read_reg(a)) for a in regs}}), flush=True)

stop = threading.Event()
results = []
worker = None
fault = False
pending_error_since = None
transient_observations = 0
try:
    state('before')
    t.index_write(0x823810, 0x3a2aaa)
    assert p.read_reg(0x823814) == 0x80000330
    start = time.monotonic()
    def repeated_work():
        n = 0
        while not stop.is_set():
            result = lib.run(103 + n)
            results.append(result)
            if result: return
            n += 1
    if mode == 'repeat':
        worker = threading.Thread(target=repeated_work, daemon=True)
        worker.start()
    elif mode in ('prewarm', 'switches'):
        def child_work():
            for index in range(8 if mode == 'switches' else 1):
                child.stdin.write(b'run\n')
                child.stdin.flush()
                child_until('CHILD_DONE', 4)
                results.append(0)
                state('child_round_' + str(index))
                if mode == 'switches':
                    results.append(lib.run(211 + index))
                    state('parent_round_' + str(index))
                    if results[-1] or stop.is_set(): return
        worker = threading.Thread(target=child_work, daemon=True)
        worker.start()
    elif mode in ('remap', 'new_maps'):
        def remap_work():
            for index in range(8 if mode == 'new_maps' else 1):
                result = lib.remap()
                if result == 0:
                    result = lib.run(103 + index)
                results.append(result)
                state('new_mapping_' + str(index))
                if result or stop.is_set(): return
                if mode == 'new_maps':
                    results.append(lib.run(173 + index))
                    state('repeat_mapping_' + str(index))
                    if results[-1] or stop.is_set(): return
        worker = threading.Thread(target=remap_work, daemon=True)
        worker.start()
    elif mode == 'precision':
        def precision_work():
            result = subprocess.run(['/root/tensor-unlock/precision_cycles_probe',
                                     '4', '8191', '1'], timeout=8)
            results.append(result.returncode)
        worker = threading.Thread(target=precision_work, daemon=True)
        worker.start()
    while time.monotonic() - start < 3.0:
        if p.read_reg(0x500314) or p.read_reg(0x500324):
            transient_observations += 1
            if pending_error_since is None: pending_error_since = time.monotonic()
            if os.environ.get('GPCMMU_SM_INIT') != '1' or time.monotonic() - pending_error_since >= 0.05:
                fault = True
                break
        else:
            pending_error_since = None
        if results and results[-1]:
            fault = True
            break
        time.sleep(0.005)
    stop.set()
    state('after_hold')
    print(json.dumps({'held_seconds': time.monotonic() - start, 'fault': fault,
                      'runs': len(results), 'mode': mode,
                      'transient_observations': transient_observations}), flush=True)
    if worker is not None:
        worker.join(timeout=0.2)
        fault |= worker.is_alive()
        if mode in ('prewarm', 'remap', 'precision'):
            fault |= results != [0]
        elif mode in ('switches', 'new_maps'):
            fault |= len(results) != 16 or any(results)
    if not fault:
        # A launch after the idle period tests resumption in the same context.
        result = []
        worker = threading.Thread(target=lambda: result.append(lib.run(239)), daemon=True)
        worker.start()
        deadline = time.monotonic() + 1
        pending_error_since = None
        while worker.is_alive() and time.monotonic() < deadline:
            if p.read_reg(0x500314) or p.read_reg(0x500324):
                transient_observations += 1
                if pending_error_since is None: pending_error_since = time.monotonic()
                if os.environ.get('GPCMMU_SM_INIT') != '1' or time.monotonic() - pending_error_since >= 0.05:
                    fault = True
                    break
            else:
                pending_error_since = None
            worker.join(timeout=0.005)
        fault |= worker.is_alive() or result != [0]
        state('after_resumption')
finally:
    stop.set()
    before_restore = time.monotonic()
    t.index_write(0x823810, 0x2a2aaa, pending_ok=True)
    t.restore_descriptor(pending_ok=True)
    assert p.read_reg(0x823810) == 0x2a2aaa and p.read_reg(0x823814) == 0x330
    state('restored')
    print(json.dumps({'restoration_seconds': time.monotonic() - before_restore,
                      'fault': fault}), flush=True)
    t.close()
    if fault:
        # Avoid another synchronous RM/NVML call on a faulted GPU.
        os._exit(71)
    if child is not None:
        child.stdin.write(b'exit\n')
        child.stdin.flush()
        assert child.wait(timeout=5) == 0
    assert lib.cleanup() == 0
    heap_query(p)
    p.close()
print('timed comparison passed', flush=True)
