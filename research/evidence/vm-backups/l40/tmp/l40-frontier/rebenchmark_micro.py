#!/usr/bin/env python3
"""Repeat the original instruction probes at matched 300/350 W settings."""
import ctypes as C
import json
from pathlib import Path
import statistics
import subprocess
import time

root = Path('/opt/l40-unlock')
out = Path('/tmp/l40-micro-rerun')
out.mkdir(exist_ok=True)
n = C.CDLL('libnvidia-ml.so.1')
h = C.c_void_p()
assert n.nvmlInit_v2() == 0
assert n.nvmlDeviceGetHandleByIndex_v2(0, C.byref(h)) == 0
original = C.c_uint()
assert n.nvmlDeviceGetPowerManagementLimit(h, C.byref(original)) == 0
summaries = []
try:
    subprocess.run(['python3', '/opt/l40-power-unlock/await-selectors.py'], check=True)
    for phase, watts in enumerate((300, 350, 300)):
        assert n.nvmlDeviceSetPowerManagementLimit(h, watts * 1000) == 0
        time.sleep(0.5)
        actual = C.c_uint()
        assert n.nvmlDeviceGetEnforcedPowerLimit(h, C.byref(actual)) == 0
        assert actual.value == watts * 1000
        groups = {}
        checked = 0
        for rep in range(3):
            for kind, args in [('native', ['./precision_cycles_probe', '8', '8191', '3']),
                               ('extra', ['./extra_jit'])]:
                result = subprocess.run(args, cwd=root, check=True, capture_output=True, text=True)
                (out / f'phase{phase}-{watts}w-{kind}-{rep}.jsonl').write_text(result.stdout)
                records = [json.loads(line) for line in result.stdout.splitlines()]
                if kind == 'native':
                    # The first pair in each process warms the F16 kernels.
                    samples = [x for x in records if x.get('test') == 'direct_sample'][2:]
                    for row in samples:
                        groups.setdefault(row['mode'], []).append(row['tflops_dense'])
                        checked += row['checked_elements']
                    sentinel = next(x for x in records if x.get('test') == 'precision_sentinel')
                    assert sentinel['f32_max_abs_error'] == 0
                else:
                    for row in records:
                        assert row['errors'] == 0
                        groups.setdefault(row['type'], []).append(row['dense_teraops'])
                        checked += row['checked_elements']
        clocks = {}
        for label, selector in [('sm_max', 1), ('mem_max', 2)]:
            value = C.c_uint()
            assert n.nvmlDeviceGetMaxClockInfo(h, selector, C.byref(value)) == 0
            clocks[label] = value.value
        summary = dict(phase=phase, watts=watts,
                       rates={key: statistics.median(values) for key, values in groups.items()},
                       checked_elements=checked, clocks=clocks)
        summaries.append(summary)
        print(json.dumps(summary), flush=True)
finally:
    restored = n.nvmlDeviceSetPowerManagementLimit(h, original.value)
    time.sleep(0.5)
    n.nvmlShutdown()
    assert restored == 0
(out / 'summary.json').write_text(json.dumps(summaries, indent=2) + '\n')
