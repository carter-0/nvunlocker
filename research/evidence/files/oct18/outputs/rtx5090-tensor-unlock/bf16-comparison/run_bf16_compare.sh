#!/bin/bash
set -eu
cd /root/tensor-unlock
mkdir -p bf16-comparison
monitor_pid=
cleanup() {
  if [ -n "$monitor_pid" ]; then kill "$monitor_pid" 2>/dev/null || true; fi
  nvidia-smi -rgc > bf16-comparison/clock-reset.log 2>&1 || true
  bash pmu-unlock/control.sh enable > bf16-comparison/final-enable.log 2>&1 || true
}
trap cleanup EXIT
nvidia-smi -lgc 2400,2400 > bf16-comparison/clock-lock.log
nvidia-smi --query-gpu=timestamp,clocks.current.sm,clocks.current.memory,power.draw,temperature.gpu --format=csv -lms 200 > bf16-comparison/telemetry.csv &
monitor_pid=$!
for phase in stock unlocked stock2 unlocked2; do
  case "$phase" in stock*) action=restore;; *) action=enable;; esac
  bash pmu-unlock/control.sh "$action" > "bf16-comparison/$phase-control.log"
  date -u +%FT%TZ > "bf16-comparison/$phase-start.txt"
  ./bf16_gemm_probe > "bf16-comparison/$phase-gemm.jsonl"
  (
    cd cec0-context-throttle
    export LD_LIBRARY_PATH=$PWD/compiler/root/usr/lib/x86_64-linux-gnu
    export CC=$PWD/compiler/root/usr/bin/clang-15 PYTHONPATH=$PWD/tinygrad
    export DEV=NVK+NV:CC HCQ_RUNTIME_DEV=CPU:CLANG XDG_CACHE_HOME=$PWD/cache
    .venv/bin/python fast_loop_full.py --mode b32 --cubin variants/wmma-bf16.cubin --op-factor 2 > "../bf16-comparison/$phase-peak.jsonl"
  )
  printf '%s finished\n' "$phase"
done
