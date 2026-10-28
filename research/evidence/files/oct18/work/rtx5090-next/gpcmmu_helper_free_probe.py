"""GPCMMU mode with original PMU object and a gap with no GPU clients/polling."""
import ctypes as C
import json
import subprocess
import sys
import time
from sm_init_session_next import SmInitPmuAccess
from pmu_fb_read import read_fb, heap_query

def capture(label):
    p = SmInitPmuAccess()
    try:
        kind = int.from_bytes(read_fb(p, 0x7f4dc13e0, 4), 'little')
        assert kind == 13, kind
        assert p.read_reg(0x823810) == 0x3a2aaa
        assert p.read_reg(0x823814) == 0x80000330
        heap_query(p)
        vals = {hex(a): hex(p.read_reg(a)) for a in
                (0x823810, 0x823814, 0x500314, 0x50031c, 0x500320, 0x500324)}
        print(json.dumps({'state': label, 'helper_type': kind, 'registers': vals}), flush=True)
    finally:
        p.close()

if sys.argv[1:2] == ['worker']:
    lib = C.CDLL('/root/tensor-unlock/libgpcmmu_memory_probe_next.so')
    assert lib.setup() == 0
    for i, seed in enumerate(sys.argv[2:]):
        if i: assert lib.remap() == 0
        assert lib.run(int(seed)) == 0
    capture('worker_' + sys.argv[2])
    assert lib.cleanup() == 0
else:
    capture('original_helper_before_work')
    subprocess.run([sys.executable, '-u', __file__, 'worker', '347', '349'], check=True, timeout=8)
    print('no owned RM/CUDA client and no BAR polling for 5 seconds', flush=True)
    time.sleep(5)
    subprocess.run([sys.executable, '-u', __file__, 'worker', '353'], check=True, timeout=8)
