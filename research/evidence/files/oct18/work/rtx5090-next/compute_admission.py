"""Test real independent CUDA context admission in default/exclusive mode."""
import ctypes as C
import json
import select
import subprocess
import sys

if '--child' in sys.argv:
    cu = C.CDLL('libcuda.so.1')
    ctx, ptr = C.c_void_p(), C.c_uint64()
    retained = allocated = False
    try:
        calls = [('init', lambda: cu.cuInit(0)),
                 ('retain', lambda: cu.cuDevicePrimaryCtxRetain(C.byref(ctx), 0)),
                 ('current', lambda: cu.cuCtxSetCurrent(ctx)),
                 ('allocate', lambda: cu.cuMemAlloc_v2(C.byref(ptr), C.c_size_t(4096)))]
        for name, fn in calls:
            rc = fn()
            if name == 'retain' and rc == 0:
                retained = True
            if name == 'allocate' and rc == 0:
                allocated = True
            if rc:
                error = C.c_char_p()
                cu.cuGetErrorName(rc, C.byref(error))
                print(json.dumps({'ok': False, 'stage': name, 'rc': rc,
                                  'error': error.value.decode() if error.value else None}), flush=True)
                sys.exit(0)
        print(json.dumps({'ok': True}), flush=True)
        sys.stdin.readline()
    finally:
        if allocated:
            cu.cuMemFree_v2(ptr)
        if retained:
            cu.cuDevicePrimaryCtxRelease_v2(0)
    sys.exit(0)

nv = C.CDLL('libnvidia-ml.so.1')
assert nv.nvmlInit_v2() == 0
device, original = C.c_void_p(), C.c_uint()
assert nv.nvmlDeviceGetHandleByIndex_v2(0, C.byref(device)) == 0
assert nv.nvmlDeviceGetComputeMode(device, C.byref(original)) == 0
assert original.value == 0, 'Expected default mode and no other workloads'
children = []

def start():
    p = subprocess.Popen([sys.executable, __file__, '--child'], stdin=subprocess.PIPE,
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    children.append(p)
    assert select.select([p.stdout], [], [], 20)[0], 'CUDA child initialization timed out'
    line = p.stdout.readline()
    assert line, p.stderr.read()
    return p, json.loads(line)

def stop(p):
    if p.poll() is None:
        p.stdin.write('\n')
        p.stdin.flush()
    p.communicate(timeout=10)

try:
    for mode in (0, 3):
        rc = nv.nvmlDeviceSetComputeMode(device, mode)
        row = {'mode': mode, 'set_rc': rc}
        if rc == 0:
            actual = C.c_uint()
            assert nv.nvmlDeviceGetComputeMode(device, C.byref(actual)) == 0
            row['reported_mode'] = actual.value
            first, row['first'] = start()
            second, row['second_while_first_holds'] = start()
            stop(second)
            stop(first)
            third, row['after_first_exits'] = start()
            stop(third)
        print(json.dumps(row), flush=True)
finally:
    for p in children:
        if p.poll() is None:
            p.kill()
        p.wait()
    rc = nv.nvmlDeviceSetComputeMode(device, original.value)
    print(json.dumps({'restore_mode': original.value, 'restore_rc': rc}), flush=True)
    nv.nvmlShutdown()
    assert rc == 0
