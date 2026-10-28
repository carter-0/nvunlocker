#!/bin/bash
set -Eeuo pipefail

root=/root/rtx4090-unlock
base="$root/baseline"
nvcc=/usr/local/cuda-12.8/bin/nvcc
cuobjdump=/usr/local/cuda-12.8/bin/cuobjdump
export PATH=/usr/local/cuda-12.8/bin:$PATH
mkdir -p "$base"

test "$(cat /sys/bus/pci/devices/0000:00:07.0/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/0000:00:07.0/device)" = 0x2684
test "$(nvidia-smi --query-gpu=driver_version --format=csv,noheader,nounits)" = 575.51.03

printf '%s\n' \
  "$nvcc -std=c++17 -O3 -arch=sm_89 tensor_probe_sm89.cu -lcublas -o tensor_probe_sm89" \
  "$nvcc -std=c++17 -O3 -arch=sm_89 precision_cycles_probe.cu -o precision_cycles_probe_sm89" \
  > "$base/build-commands.txt"

cd "$root"
"$nvcc" -std=c++17 -O3 -arch=sm_89 tensor_probe_sm89.cu -lcublas -o tensor_probe_sm89 2> "$base/tensor-build-stderr.txt"
"$nvcc" -std=c++17 -O3 -arch=sm_89 precision_cycles_probe.cu -o precision_cycles_probe_sm89 2> "$base/precision-build-stderr.txt"
sha256sum tensor_probe.cu tensor_probe_sm89.cu precision_cycles_probe.cu tensor_probe_sm89 precision_cycles_probe_sm89 > "$base/benchmark-sha256.txt"
"$cuobjdump" --dump-resource-usage tensor_probe_sm89 > "$base/tensor-resource-usage.txt" 2>&1
"$cuobjdump" --dump-sass tensor_probe_sm89 > "$base/tensor-sass.txt" 2>&1
"$cuobjdump" --dump-resource-usage precision_cycles_probe_sm89 > "$base/precision-resource-usage.txt" 2>&1
"$cuobjdump" --dump-sass precision_cycles_probe_sm89 > "$base/precision-sass.txt" 2>&1

timeout --signal=TERM --kill-after=5s 180s nvidia-smi \
  --query-gpu=timestamp,clocks.sm,clocks.mem,power.draw,power.limit,temperature.gpu,utilization.gpu,utilization.memory \
  --format=csv,noheader,nounits --loop-ms=100 > "$base/telemetry.csv" 2> "$base/telemetry-stderr.txt" &
telemetry_pid=$!
trap 'kill "$telemetry_pid" 2>/dev/null || true; wait "$telemetry_pid" 2>/dev/null || true' EXIT

for run in 1 2 3; do
  LD_LIBRARY_PATH=/usr/local/cuda-12.8/lib64 ./tensor_probe_sm89 > "$base/tensor-stock-run-$run.jsonl" 2> "$base/tensor-stock-run-$run.stderr"
done
LD_LIBRARY_PATH=/usr/local/cuda-12.8/lib64 ./precision_cycles_probe_sm89 8 8191 5 > "$base/precision-stock.jsonl" 2> "$base/precision-stock.stderr"

kill "$telemetry_pid" 2>/dev/null || true
wait "$telemetry_pid" 2>/dev/null || true
trap - EXIT
nvidia-smi --query-gpu=name,uuid,driver_version,temperature.gpu,power.draw,clocks.sm --format=csv,noheader,nounits > "$base/gpu-after-benchmarks.csv"
echo PASS > "$base/benchmark-status.txt"
