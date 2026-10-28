#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo "Usage: $0 <stock|candidate|restored> RUN_DIR [BUILD_DIR]" >&2
  exit 1
fi
phase=$1
run_dir=$2
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
build_dir=${3:-"$script_dir/build/sm_120a-selector"}
case "$phase" in stock|candidate|restored) ;; *) echo "Invalid phase: $phase" >&2; exit 1;; esac
blocks_per_sm=${BLOCKS_PER_SM:-4}
mma_iterations=${MMA_ITERS:-2047}
mma_repetitions=${MMA_REPEATS:-3}

[[ -x "$build_dir/sm120_selector_probe" ]] || { echo "Missing selector probe" >&2; exit 2; }
[[ -f "$build_dir/BINARY_SHA256SUMS" ]] || { echo "Missing binary checksum" >&2; exit 2; }
if [[ -e "$run_dir" ]] && [[ -n "$(find "$run_dir" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]]; then
  echo "Refusing non-empty run directory: $run_dir" >&2
  exit 3
fi
mkdir -p -- "$run_dir"
run_dir=$(cd -- "$run_dir" && pwd)
build_dir=$(cd -- "$build_dir" && pwd)
(cd -- "$build_dir" && sha256sum -c BINARY_SHA256SUMS) > "$run_dir/binary-integrity.txt"
cp -- "$build_dir/BINARY_SHA256SUMS" "$run_dir/"
cp -- "$build_dir/sm120_selector_probe.sass" "$run_dir/"
cp -- "$build_dir/sm120_selector_probe.resources.txt" "$run_dir/"
cp -- "$build_dir/sm120_selector_probe.mma-sass-lines.txt" "$run_dir/"

cat > "$run_dir/run-metadata.txt" <<EOF
phase=$phase
utc_start=$(date -u +%Y-%m-%dT%H:%M:%SZ)
hostname=$(hostname)
kernel=$(uname -srmo)
blocks_per_sm=$blocks_per_sm
mma_iterations=$mma_iterations
mma_repetitions=$mma_repetitions
command=$build_dir/sm120_selector_probe $blocks_per_sm $mma_iterations $mma_repetitions
EOF
nvidia-smi > "$run_dir/nvidia-smi-before.txt"
nvidia-smi -q > "$run_dir/nvidia-smi-q-before.txt"

telemetry_pid=""
stop_telemetry() {
  if [[ -n "$telemetry_pid" ]]; then
    kill "$telemetry_pid" 2>/dev/null || true
    wait "$telemetry_pid" 2>/dev/null || true
    telemetry_pid=""
  fi
}
trap stop_telemetry EXIT INT TERM
telemetry_fields='timestamp,index,name,uuid,pci.bus_id,pstate,temperature.gpu,power.draw,power.limit,clocks.current.graphics,clocks.current.sm,clocks.current.memory,utilization.gpu,utilization.memory,memory.used'
if nvidia-smi --query-gpu="$telemetry_fields" --format=csv,noheader,nounits > /dev/null 2> "$run_dir/telemetry-probe.stderr.txt"; then
  nvidia-smi --query-gpu="$telemetry_fields" --format=csv,nounits -lms 250 \
    > "$run_dir/telemetry.csv" 2> "$run_dir/telemetry.stderr.txt" &
else
  nvidia-smi dmon -s pucvmet -d 1 -o DT \
    > "$run_dir/telemetry-dmon.txt" 2> "$run_dir/telemetry.stderr.txt" &
fi
telemetry_pid=$!
"$build_dir/sm120_selector_probe" "$blocks_per_sm" "$mma_iterations" "$mma_repetitions" \
  > "$run_dir/selector.jsonl" 2> "$run_dir/selector.stderr.txt"
stop_telemetry
trap - EXIT INT TERM
nvidia-smi > "$run_dir/nvidia-smi-after.txt"
nvidia-smi -q > "$run_dir/nvidia-smi-q-after.txt"
printf 'utc_end=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$run_dir/run-metadata.txt"
(
  cd -- "$run_dir"
  # The output file is explicitly excluded from the input file set.
  # shellcheck disable=SC2094
  find . -maxdepth 1 -type f ! -name EVIDENCE_SHA256SUMS -print0 | LC_ALL=C sort -z | \
    xargs -0 sha256sum > EVIDENCE_SHA256SUMS
)
echo "SM120 selector phase '$phase' passed; evidence: $run_dir"

