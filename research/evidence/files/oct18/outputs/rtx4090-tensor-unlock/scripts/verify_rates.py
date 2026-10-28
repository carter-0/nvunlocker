#!/usr/bin/env python3
"""Fail if the unchanged precision probe did not deliver the validated rates."""
import json
import statistics
import sys

def require(condition, detail):
    if not condition:
        raise SystemExit(f'RATE_FAIL {detail}')

rows = [json.loads(line) for line in open(sys.argv[1]) if line.strip()]
sentinels = [r for r in rows if r.get('test') == 'precision_sentinel']
require(len(sentinels) == 1, 'sentinel count')
require(sentinels[0]['f32_max_abs_error'] == 0, 'FP32 precision sentinel')
require(sentinels[0]['min_f16_separation'] >= 0.5, 'FP16 negative control')
for mode, threshold in [('f16_f16', 900), ('f16_f32', 850),
                        ('bf16_f32', 850), ('tf32_f32', 400)]:
    samples = [r for r in rows if r.get('test') == 'direct_sample' and r['mode'] == mode]
    require(len(samples) >= 3, (mode, 'sample count'))
    require(all(r['used_sms'] == 128 and r['checked_elements'] == 2097152 for r in samples),
            (mode, 'coverage'))
    rate = statistics.median(r['observed_sm_span_flops_per_cycle'] for r in samples)
    require(rate > threshold, (mode, rate, threshold))
    print(f'RATE_PASS {mode} {rate:.6f} FLOP/SM/cycle')
