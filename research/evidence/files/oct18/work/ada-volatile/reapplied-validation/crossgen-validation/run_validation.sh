#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage:
  run_validation.sh capture-stock RUN_DIR BASELINE_TSV BUILD_DIR
  run_validation.sh compare-unlocked RUN_DIR BASELINE_TSV BUILD_DIR
  run_validation.sh compare-restored RUN_DIR BASELINE_TSV BUILD_DIR
  run_validation.sh compare-reapplied RUN_DIR BASELINE_TSV BUILD_DIR

Optional environment:
  SUSTAIN_SECONDS=120  BATCH_GEMMS=100  MATRIX_N=4096
  BLOCKS_PER_SM=8      MMA_ITERS=8191   MMA_REPEATS=5
EOF
  exit 1
}

[[ $# -eq 4 ]] || usage
phase=$1
run_dir=$2
baseline=$3
build_dir=$4
case "$phase" in
  capture-stock|compare-unlocked|compare-restored|compare-reapplied) ;;
  *) usage ;;
esac

sustain_seconds=${SUSTAIN_SECONDS:-120}
batch_gemms=${BATCH_GEMMS:-100}
matrix_n=${MATRIX_N:-4096}
blocks_per_sm=${BLOCKS_PER_SM:-8}
mma_iters=${MMA_ITERS:-8191}
mma_repeats=${MMA_REPEATS:-5}

[[ -x "$build_dir/precision_cycles_probe" ]] || { echo "Missing precision_cycles_probe in $build_dir" >&2; exit 2; }
[[ -x "$build_dir/correctness_sustained" ]] || { echo "Missing correctness_sustained in $build_dir" >&2; exit 2; }
[[ -f "$build_dir/BINARY_SHA256SUMS" ]] || { echo "Missing BINARY_SHA256SUMS in $build_dir" >&2; exit 2; }
if [[ -e "$run_dir" ]] && [[ -n "$(find "$run_dir" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]]; then
  echo "Refusing non-empty run directory: $run_dir" >&2
  exit 3
fi
if [[ "$phase" == capture-stock ]]; then
  [[ ! -e "$baseline" ]] || { echo "Refusing to overwrite baseline: $baseline" >&2; exit 3; }
  [[ ! -e "$baseline.runtime-fingerprint" ]] || { echo "Refusing to overwrite baseline runtime fingerprint" >&2; exit 3; }
else
  [[ -f "$baseline" ]] || { echo "Missing stock baseline: $baseline" >&2; exit 3; }
  [[ -f "$baseline.runtime-fingerprint" ]] || { echo "Missing stock runtime fingerprint" >&2; exit 3; }
fi
mkdir -p -- "$run_dir" "$(dirname -- "$baseline")"
run_dir=$(cd -- "$run_dir" && pwd)
build_dir=$(cd -- "$build_dir" && pwd)
baseline_dir=$(cd -- "$(dirname -- "$baseline")" && pwd)
baseline="$baseline_dir/$(basename -- "$baseline")"

(
  cd -- "$build_dir"
  sha256sum -c BINARY_SHA256SUMS
) > "$run_dir/binary-integrity.txt"
cp -- "$build_dir/BINARY_SHA256SUMS" "$run_dir/BINARY_SHA256SUMS"
cp -- "$build_dir/precision_cycles_probe.sass" "$run_dir/precision_cycles_probe.sass"
cp -- "$build_dir/precision_cycles_probe.resources.txt" "$run_dir/precision_cycles_probe.resources.txt"
cp -- "$build_dir/precision_cycles_probe.mma-sass-lines.txt" "$run_dir/precision_cycles_probe.mma-sass-lines.txt"

{
  echo "phase=$phase"
  echo "utc_start=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "hostname=$(hostname)"
  echo "kernel=$(uname -srmo)"
  echo "cuda_visible_devices=${CUDA_VISIBLE_DEVICES-<unset>}"
  echo "cublas_workspace_config=${CUBLAS_WORKSPACE_CONFIG-<unset>}"
  echo "sustain_seconds=$sustain_seconds"
  echo "batch_gemms=$batch_gemms"
  echo "matrix_n=$matrix_n"
  echo "blocks_per_sm=$blocks_per_sm"
  echo "mma_iters=$mma_iters"
  echo "mma_repeats=$mma_repeats"
  echo "precision_command=$build_dir/precision_cycles_probe $blocks_per_sm $mma_iters $mma_repeats"
  if [[ "$phase" == capture-stock ]]; then
    echo "correctness_command=$build_dir/correctness_sustained --write-baseline $baseline --seconds $sustain_seconds --batch-gemms $batch_gemms --matrix-n $matrix_n"
  else
    echo "correctness_command=$build_dir/correctness_sustained --expect-baseline $baseline --seconds $sustain_seconds --batch-gemms $batch_gemms --matrix-n $matrix_n"
  fi
} > "$run_dir/run-metadata.txt"

{
  for variable in CUDA_VISIBLE_DEVICES CUBLAS_WORKSPACE_CONFIG CUDA_HOME CUDA_PATH LD_LIBRARY_PATH NVIDIA_VISIBLE_DEVICES PATH; do
    if [[ -v "$variable" ]]; then printf '%s=%s\n' "$variable" "${!variable}"; else printf '%s=<unset>\n' "$variable"; fi
  done
} > "$run_dir/runtime-environment.txt"
uname -a > "$run_dir/uname.txt"
cat /proc/cmdline > "$run_dir/proc-cmdline.txt"
cat /proc/driver/nvidia/version > "$run_dir/nvidia-loaded-driver-version.txt" 2> "$run_dir/nvidia-loaded-driver-version.stderr.txt" || true
grep -E '^nvidia(_[^[:space:]]*)?[[:space:]]' /proc/modules > "$run_dir/nvidia-loaded-modules.txt" || true
modinfo nvidia > "$run_dir/nvidia-module-modinfo.txt" 2> "$run_dir/nvidia-module-modinfo.stderr.txt" || true
nvidia-smi > "$run_dir/nvidia-smi-before.txt"
nvidia-smi -q > "$run_dir/nvidia-smi-q-before.txt"
nvidia-smi -q -x > "$run_dir/nvidia-smi-q-before.xml"
nvidia-smi --query-compute-apps=gpu_uuid,pid,process_name,used_memory --format=csv \
  > "$run_dir/compute-apps-before.csv" 2> "$run_dir/compute-apps-before.stderr.txt" || true

runtime_fingerprint="$run_dir/runtime-fingerprint"
invariant_fingerprint="$run_dir/invariant-fingerprint"
{
  echo "suite=crossgen-validation-v1"
  echo "kernel_release=$(uname -r)"
  echo "cuda_visible_devices=${CUDA_VISIBLE_DEVICES-<unset>}"
  echo "cublas_workspace_config=${CUBLAS_WORKSPACE_CONFIG-<unset>}"
  echo "sustain_seconds=$sustain_seconds"
  echo "batch_gemms=$batch_gemms"
  echo "matrix_n=$matrix_n"
  echo "blocks_per_sm=$blocks_per_sm"
  echo "mma_iters=$mma_iters"
  echo "mma_repeats=$mma_repeats"
  nvidia-smi --query-gpu=uuid,pci.bus_id,name,driver_version,vbios_version --format=csv,noheader
  sha256sum "$build_dir/precision_cycles_probe" "$build_dir/correctness_sustained"
  while IFS= read -r library; do sha256sum "$library"; done < <(
    ldd "$build_dir/correctness_sustained" | awk '$2=="=>" && $3 ~ /^\// {print $3} $1 ~ /^\// {print $1}' | LC_ALL=C sort -u
  )
  module_path=$(modinfo -n nvidia 2>/dev/null || true)
  if [[ -n "$module_path" && -f "$module_path" ]]; then sha256sum "$module_path"; fi
} > "$runtime_fingerprint"

# The NVIDIA kernel module is the intentional experimental variable for a
# driver/RM candidate. Preserve its exact hash in runtime-fingerprint and its
# diff, but exclude only that one file from the invariant control. Executables,
# parameters, GPU identity, driver version, and every linked userspace library
# remain strict invariants.
grep -vE '[[:space:]]+/.*nvidia\.ko([.][^[:space:]]*)?$' \
  "$runtime_fingerprint" > "$invariant_fingerprint"

if [[ "$phase" != capture-stock ]]; then
  baseline_invariant="$baseline.invariant-fingerprint"
  if [[ ! -f "$baseline_invariant" ]]; then
    # Backward-compatible derivation for stock captures made by v1 of this
    # script, whose full fingerprint already contains the module hash.
    baseline_invariant="$run_dir/baseline-invariant-derived.txt"
    grep -vE '[[:space:]]+/.*nvidia\.ko([.][^[:space:]]*)?$' \
      "$baseline.runtime-fingerprint" > "$baseline_invariant"
  fi
  if ! cmp -s -- "$invariant_fingerprint" "$baseline_invariant"; then
    diff -u -- "$baseline_invariant" "$invariant_fingerprint" > "$run_dir/invariant-fingerprint.diff" || true
    echo "Invariant executable/runtime controls differ from stock; see invariant-fingerprint.diff" >&2
    exit 4
  fi
  if ! cmp -s -- "$runtime_fingerprint" "$baseline.runtime-fingerprint"; then
    diff -u -- "$baseline.runtime-fingerprint" "$runtime_fingerprint" \
      > "$run_dir/runtime-state-fingerprint.diff" || true
  fi
fi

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

"$build_dir/precision_cycles_probe" "$blocks_per_sm" "$mma_iters" "$mma_repeats" \
  > "$run_dir/precision-cycles.jsonl" 2> "$run_dir/precision-cycles.stderr.txt"

if [[ "$phase" == capture-stock ]]; then
  "$build_dir/correctness_sustained" --write-baseline "$baseline" \
    --seconds "$sustain_seconds" --batch-gemms "$batch_gemms" --matrix-n "$matrix_n" \
    > "$run_dir/correctness.jsonl" 2> "$run_dir/correctness.stderr.txt"
else
  "$build_dir/correctness_sustained" --expect-baseline "$baseline" \
    --seconds "$sustain_seconds" --batch-gemms "$batch_gemms" --matrix-n "$matrix_n" \
    > "$run_dir/correctness.jsonl" 2> "$run_dir/correctness.stderr.txt"
fi

stop_telemetry
trap - EXIT INT TERM
nvidia-smi > "$run_dir/nvidia-smi-after.txt"
nvidia-smi -q > "$run_dir/nvidia-smi-q-after.txt"
nvidia-smi -q -x > "$run_dir/nvidia-smi-q-after.xml"
if [[ "$phase" == capture-stock ]]; then
  cp -- "$runtime_fingerprint" "$baseline.runtime-fingerprint"
  cp -- "$invariant_fingerprint" "$baseline.invariant-fingerprint"
fi
cp -- "$baseline" "$run_dir/baseline-used.tsv"
cp -- "$baseline.runtime-fingerprint" "$run_dir/baseline-runtime-fingerprint-used.txt"
if [[ -f "$baseline.invariant-fingerprint" ]]; then
  cp -- "$baseline.invariant-fingerprint" "$run_dir/baseline-invariant-fingerprint-used.txt"
else
  cp -- "$run_dir/baseline-invariant-derived.txt" "$run_dir/baseline-invariant-fingerprint-used.txt"
fi
{
  echo "utc_end=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  sha256sum "$baseline" "$baseline.runtime-fingerprint"
  if [[ -f "$baseline.invariant-fingerprint" ]]; then sha256sum "$baseline.invariant-fingerprint"; fi
} >> "$run_dir/run-metadata.txt"
(
  cd -- "$run_dir"
  # The output file is explicitly excluded from the input file set.
  # shellcheck disable=SC2094
  find . -maxdepth 1 -type f ! -name EVIDENCE_SHA256SUMS -print0 | LC_ALL=C sort -z | xargs -0 sha256sum > EVIDENCE_SHA256SUMS
)
echo "Validation phase '$phase' passed; evidence: $run_dir"
