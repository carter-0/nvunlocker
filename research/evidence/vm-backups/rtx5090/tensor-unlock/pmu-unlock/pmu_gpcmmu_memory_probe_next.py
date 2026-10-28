"""One pre-initialized CUDA context trial; restore ECC before driver cleanup."""
import ctypes as C
import json
import os
import struct
import subprocess
import sys
import threading
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb, rpc

lib = C.CDLL('/root/tensor-unlock/libgpcmmu_memory_probe_next.so')
for name in ('setup', 'run', 'cleanup'):
    getattr(lib, name).restype = C.c_int
lib.run.argtypes = [C.c_uint]
p = PmuAccess()
saved = None
touched = False
initialized = False
worker = None
original, candidate = 0x2a2aaa, 0x3a2aaa

def write(value):
    assert value in (original, candidate)
    data = bytearray(saved)
    struct.pack_into('<II', data, 0x30 + 0x170, 0x823810, value)
    write_fb(SET, data)
    assert rpc('--vfe-set') == 0
    assert rpc('--vfe-status') == 0

def snapshot(label):
    regs = (0x823810, 0x823814, 0x500310, 0x500314, 0x500318,
            0x50031c, 0x500320, 0x500324)
    print(json.dumps({'state': label,
                      'registers': {hex(a): hex(p.read_reg(a)) for a in regs}}),
          flush=True)

result = []
try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2
    assert p.read_reg(0x823810) == original and p.read_reg(0x823814) == 0x330
    assert lib.setup() == 0
    initialized = True
    assert lib.run(17) == 0
    snapshot('baseline_loaded')
    touched = True
    write(candidate)
    snapshot('enabled_before_work')
    start = time.monotonic()
    def work():
        if os.environ.get('GPCMMU_FRESH_CONTEXT') == '1':
            code = ('import ctypes as C; '
                    'p=C.CDLL("/root/tensor-unlock/libgpcmmu_memory_probe_next.so"); '
                    'assert p.setup()==0; assert p.run(103)==0; assert p.cleanup()==0')
            result.append(subprocess.run([sys.executable, '-c', code], timeout=4).returncode)
        else:
            result.append(lib.run(103))
    worker = threading.Thread(target=work, daemon=True)
    worker.start()
    worker.join(timeout=2.0)
    print(json.dumps({'run_status': result, 'still_running': worker.is_alive(),
                      'elapsed': time.monotonic() - start}), flush=True)
    snapshot('after_work_or_timeout')
finally:
    if saved is not None:
        if touched:
            write(original)
            assert p.read_reg(0x823810) == original
            assert p.read_reg(0x823814) == 0x330
        write_fb(SET, saved)
        assert rpc('--vfe-set') == 0
    snapshot('restored')
    if worker is not None:
        worker.join(timeout=2.0)
    if initialized and (worker is None or not worker.is_alive()):
        print(json.dumps({'cuda_cleanup': lib.cleanup()}), flush=True)
    heap_query(p)
    p.close()
assert result == [0], result
