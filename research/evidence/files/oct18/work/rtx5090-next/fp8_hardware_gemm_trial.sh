#!/bin/bash
set -euo pipefail
out=/root/tensor-unlock/next-fp8-gemm-hardware
build=/root/tensor-unlock/crossgen-validation/fp8-gemm/build
mkdir "$out"
run_state() {
    local state=$1 mode
    for mode in plain unit; do
        "$build/fp8_gemm_$mode" --m 4096 --n 4096 --k 4096 \
          --iterations 1000 --warmup 10 --verify-tiles \
          --output "$out/$state-$mode.bin" > "$out/$state-$mode.jsonl"
    done
    cmp "$out/$state-plain.bin" "$out/$state-unit.bin"
}
run_state unlocked-before
trap 'bash /root/tensor-unlock/next-step/manage.sh enable > /tmp/next-fp8-gemm-final-enable.log 2>&1' EXIT
bash /root/tensor-unlock/next-step/manage.sh restore > /tmp/next-fp8-gemm-stock.log 2>&1
run_state stock
bash /root/tensor-unlock/next-step/manage.sh enable > /tmp/next-fp8-gemm-enable.log 2>&1
run_state unlocked-after
cmp "$out/stock-plain.bin" "$out/unlocked-before-plain.bin"
cmp "$out/stock-plain.bin" "$out/unlocked-after-plain.bin"
python3 - "$out" <<'PY'
import json,pathlib,sys
for p in sorted(pathlib.Path(sys.argv[1]).glob('*.jsonl')):
    r=json.loads(p.read_text())
    assert r['host_reference_bit_mismatches']==0 and r['nonfinite_outputs']==0
    print(json.dumps({'state':p.stem, 'tflops':r['tflops_dense'],
                      'reference_values':r['host_reference_elements_checked'],
                      'reference_errors':r['host_reference_bit_mismatches'],
                      'output_hash':r['output_fnv1a64']}))
PY
