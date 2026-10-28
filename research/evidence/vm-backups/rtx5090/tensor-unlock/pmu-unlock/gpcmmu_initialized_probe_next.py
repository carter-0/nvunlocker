"""Fresh CUDA workload after GR initializes with both hardware and software ECC."""
import json
import os
import subprocess
import sys
import threading
import time
from sm_init_session_next import SmInitPmuAccess
from pmu_vfe_live_next import VfeLive

p = SmInitPmuAccess()
t = VfeLive(p)
fault = False
result = []
regs = (0x823810, 0x823814, 0x500310, 0x500314, 0x50031c, 0x500320, 0x500324)
def state(label):
    print(json.dumps({'state': label, 'registers': {hex(a): hex(p.read_reg(a)) for a in regs}}), flush=True)

def workload():
    code = '''import ctypes as C
p=C.CDLL('/root/tensor-unlock/libgpcmmu_memory_probe_next.so')
assert p.setup()==0
for i in range(4):
 assert p.run(313+i)==0
 assert p.remap()==0
assert p.run(331)==0
assert p.cleanup()==0
'''
    try:
        subprocess.run([sys.executable, '-u', '-c', code], check=True, timeout=8)
        subprocess.run(['/root/tensor-unlock/precision_cycles_probe', '4', '8191', '1'], check=True, timeout=8)
        result.append(0)
    except Exception as e:
        print(repr(e), flush=True)
        result.append(1)

try:
    assert p.read_reg(0x823810) == 0x3a2aaa
    assert p.read_reg(0x823814) == 0x80000330
    state('before_first_cuda')
    worker = threading.Thread(target=workload, daemon=True)
    worker.start()
    deadline = time.monotonic() + 18
    pending = None
    while worker.is_alive() and time.monotonic() < deadline:
        status, esr = p.read_reg(0x500314), p.read_reg(0x500324)
        valid = status >> 16 != 0xbadf and esr >> 16 != 0xbadf
        if valid and (status or esr):
            if pending is None: pending = time.monotonic()
            if time.monotonic() - pending > 0.05:
                fault = True
                break
        else:
            pending = None
        worker.join(0.005)
    fault |= worker.is_alive() or result != [0]
    state('after_fresh_processes')
    print(json.dumps({'initialized_ecc_workload': result, 'fault': fault}), flush=True)
finally:
    t.index_write(0x823810, 0x2a2aaa, pending_ok=True)
    t.restore_descriptor(pending_ok=True)
    state('restored')
    t.close()
    if fault: os._exit(71)
    p.close()
