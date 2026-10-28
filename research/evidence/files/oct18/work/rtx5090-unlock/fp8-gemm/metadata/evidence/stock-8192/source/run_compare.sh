#!/usr/bin/env bash
set -euo pipefail

here=$(cd -- "$(dirname -- "$0")" && pwd)
build_dir=${1:-"$here/build"}
evidence=${2:-"$here/evidence/$(date -u +%Y%m%dT%H%M%SZ)"}
build_dir=$(cd -- "$build_dir" && pwd)
mkdir -p -- "$(dirname -- "$evidence")"
mkdir -- "$evidence"
evidence=$(cd -- "$evidence" && pwd)

plain="$build_dir/fp8_gemm_plain"
unit="$build_dir/fp8_gemm_unit"
[[ -x "$plain" && -x "$unit" ]] || { echo "build the two binaries first" >&2; exit 1; }

correct_m=${CORRECT_M:-256}
correct_n=${CORRECT_N:-256}
correct_k=${CORRECT_K:-256}
perf_m=${M:-4096}
perf_n=${N:-4096}
perf_k=${K:-4096}
warmup=${WARMUP:-5}
iterations=${ITERS:-30}
seed=${SEED:-0x1205090}
rounds=${ROUNDS:-3}
if [[ ! $rounds =~ ^[1-9][0-9]*$ ]]; then echo "ROUNDS must be a positive integer" >&2; exit 1; fi

(cd "$build_dir" && sha256sum -c SHA256SUMS) >"$evidence/build-check.txt"
(cd "$build_dir" && sha256sum -c source-SHA256SUMS) >"$evidence/source-check.txt"
python3 "$here/audit_sass.py" "$build_dir/fp8_gemm_plain.sass" \
  "$build_dir/fp8_gemm_unit.sass" >"$evidence/sass-audit.json"

cp "$build_dir/SHA256SUMS" "$evidence/build-SHA256SUMS"
cp "$build_dir"/*.sass "$build_dir"/*.resources.txt "$build_dir"/*-version.txt "$evidence/"
cp "$build_dir/overlay-generation.txt" "$build_dir/source-SHA256SUMS" "$evidence/"
cp "$build_dir/validation-tests.txt" "$evidence/"
cp "$build_dir/cutlass-include.diff" "$evidence/"
mkdir "$evidence/source"
cp "$here/fp8_gemm.cu" "$here/build.sh" "$here/run_compare.sh" \
  "$here/make_unit_overlay.py" "$here/audit_sass.py" "$here/summarize.py" \
  "$here/test_validation.py" "$evidence/source/"
cp "$build_dir/unit-overlay/cute/arch/mma_sm120.hpp" "$evidence/mma_sm120.unit-overlay.hpp"
if [[ -f "$build_dir/cutlass-commit.txt" ]]; then cp "$build_dir/cutlass-commit.txt" "$evidence/"; fi
nvidia-smi -q >"$evidence/nvidia-smi-before.txt"
nvidia-smi --query-gpu=timestamp,name,uuid,pstate,temperature.gpu,power.draw,clocks.current.graphics,clocks.current.sm,clocks.current.memory,utilization.gpu,utilization.memory \
  --format=csv -lms 50 >"$evidence/telemetry.csv" 2>"$evidence/telemetry.stderr.txt" &
telemetry_pid=$!
cleanup() { kill "$telemetry_pid" 2>/dev/null || true; wait "$telemetry_pid" 2>/dev/null || true; }
trap cleanup EXIT

: >"$evidence/correctness.jsonl"
"$plain" --m "$correct_m" --n "$correct_n" --k "$correct_k" --warmup 1 --iterations 1 \
  --seed "$seed" --verify --output "$evidence/correctness-plain.bin" >>"$evidence/correctness.jsonl"
"$unit" --m "$correct_m" --n "$correct_n" --k "$correct_k" --warmup 1 --iterations 1 \
  --seed "$seed" --verify --output "$evidence/correctness-unit.bin" >>"$evidence/correctness.jsonl"
cmp "$evidence/correctness-plain.bin" "$evidence/correctness-unit.bin"
python3 "$here/summarize.py" --kind correctness "$evidence/correctness.jsonl" \
  >"$evidence/correctness-summary.json"

# ABBA ordering exposes first/last-run clock or thermal drift instead of hiding it.
: >"$evidence/performance.jsonl"
for ((round=0; round<rounds; ++round)); do
for spec in plain:1 unit:1 unit:2 plain:2; do
  mode=${spec%%:*}
  index=$((round * 2 + ${spec##*:}))
  binary=$plain
  [[ $mode == unit ]] && binary=$unit
  "$binary" --m "$perf_m" --n "$perf_n" --k "$perf_k" \
    --warmup "$warmup" --iterations "$iterations" --seed "$seed" --verify-tiles \
    --output "$evidence/performance-$mode-$index.bin" >>"$evidence/performance.jsonl"
done
done

for output in "$evidence"/performance-*.bin; do
  cmp "$evidence/performance-plain-1.bin" "$output"
done
python3 "$here/summarize.py" --kind performance "$evidence/performance.jsonl" \
  >"$evidence/performance-summary.json"

cleanup
trap - EXIT
nvidia-smi -q >"$evidence/nvidia-smi-after.txt"
sha256sum "$evidence"/*.bin >"$evidence/output-SHA256SUMS"
(cd "$evidence" && find . -type f ! -name EVIDENCE_SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >EVIDENCE_SHA256SUMS)
cat "$evidence/correctness-summary.json"
cat "$evidence/performance-summary.json"
echo "evidence=$evidence"

