#!/usr/bin/env bash
set -Eeuo pipefail
# Run as a transient service with RuntimeMaxSec and ExecStopPost=restore.sh.
test -n "${INVOCATION_ID:-}"
stage=${1:?Expected ss1, ss0, or both}
case "$stage" in ss1|ss0|both) ;; *) exit 2 ;; esac
root=/root/rtx4090-unlock/volatile-selectors
tag=${RUN_TAG:-$stage}
[[ "$tag" =~ ^[a-z0-9-]+$ ]]
out="$root/evidence/$tag"
test ! -e "$out"
mkdir -p "$out"
exec > >(tee "$out/run.log") 2>&1
exec 8>"$root/run.lock"
flock -n 8
export AD102_RUN_LOCKED=1
printf '%s\n' "$INVOCATION_ID" > "$root/active-invocation"
base=/sys/bus/pci/devices/0000:00:07.0
probe=/root/crossgen-validation/build/sm_89/precision_cycles_probe
baseline=${STOCK_BASELINE:-/root/crossgen-validation/evidence/rtx4090-baseline-current.tsv}
keep=${LEAVE_ENABLED:-0}
[[ "$keep" = 0 || "$keep" = 1 ]]
if [[ "$keep" = 1 ]]; then
    test "$stage" = both
    test "${FULL_VALIDATE:-0}" = 1
fi
gemm_probe=/root/rtx4090-unlock/tensor_probe_sm89
if [[ ${GEMM_TIMING:-0} = 1 ]]; then
    test "$(sha256sum "$gemm_probe" | cut -d' ' -f1)" = 387337c1e662b1219069bed9a3e960a82521c1f2b621f25a31f6e6572a669fdc
    sha256sum "$gemm_probe" > "$out/gemm-probe.sha256"
    ldd "$gemm_probe" > "$out/gemm-probe.ldd.txt"
fi
if [[ ${FULL_VALIDATE:-0} = 1 ]]; then
    test -f "$baseline"
    test -f "$baseline.runtime-fingerprint"
    test -x "$root/format_sentinels"
    (cd "$root" && sha256sum -c format_sentinels.sha256)
    printf '%s\n' "$baseline" > "$out/stock-baseline-path.txt"
    sha256sum "$baseline" "$baseline.runtime-fingerprint" > "$out/stock-baseline.sha256"
fi
test "$(cat /sys/module/nvidia/version)" = 575.51.03
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-147ee936-c7a6-9291-e31b-a100c9b275e5
sha256sum "$probe" > "$out/probe-sha256.txt"
test "$(sha256sum "$probe" | cut -d' ' -f1)" = cfb4b93175f3ef7f18ae145a98f9d908c04d0984779042ec9629808d9bd9f6c8
/bin/bash "$root/module_hashes.sh" > "$out/modules-before.sha256"
date -u +'%Y-%m-%dT%H:%M:%SZ'
python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$out/before.json"
python3 "$root/verify_snapshot.py" "$out/before.json" stock
"$probe" 8 8191 2 > "$out/precision-before.jsonl"
if [[ ${FULL_VALIDATE:-0} = 1 ]]; then
    "$root/format_sentinels" > "$out/formats-before.jsonl"
fi
if [[ ${GEMM_TIMING:-0} = 1 ]]; then
    for run in 1 2 3; do "$gemm_probe" > "$out/gemm-before-$run.jsonl"; done
fi
sampler=''
cleanup() {
    local rc=$?
    trap - EXIT
    if [[ -n "$sampler" ]]; then kill "$sampler" 2>/dev/null || true; wait "$sampler" 2>/dev/null || true; fi
    if [[ "$keep" = 1 && $rc = 0 ]]; then
        python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$out/committed.json"
        python3 "$root/verify_snapshot.py" "$out/committed.json" both
        /bin/bash "$root/module_hashes.sh" > "$out/modules-after.sha256"
        diff -u "$out/modules-before.sha256" "$out/modules-after.sha256"
        nvidia-smi -q > "$out/nvidia-smi-committed.txt"
        mkdir -p "$root/committed"
        printf '%s\n' "$out" > "$root/committed/$INVOCATION_ID.ok"
        echo 'VALIDATED_AND_LEFT_ENABLED; performance restore remains available'
        exit 0
    fi
    if /bin/bash "$root/restore.sh"; then
        "$probe" 8 8191 2 > "$out/precision-restored.jsonl"
        if [[ ${FULL_VALIDATE:-0} = 1 ]]; then
            "$root/format_sentinels" > "$out/formats-restored.jsonl"
        fi
        python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$out/restored.json"
        python3 "$root/verify_snapshot.py" "$out/restored.json" stock
        nvidia-smi -q > "$out/nvidia-smi-restored.txt"
        /bin/bash "$root/module_hashes.sh" > "$out/modules-after.sha256"
        diff -u "$out/modules-before.sha256" "$out/modules-after.sha256"
        if [[ ${FULL_VALIDATE:-0} = 1 && $rc = 0 ]]; then
            /bin/bash /root/crossgen-validation/run_validation.sh compare-restored \
                "$out/full-restored" "$baseline" \
                /root/crossgen-validation/build/sm_89
        fi
    else
        echo 'RECOVERY_FAILED; service ExecStopPost will retry restoration' >&2
        rc=40
    fi
    dmesg > "$out/dmesg-final.txt"
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 124' TERM INT HUP
timeout -k 3 20 systemctl mask --runtime --now nvidia-persistenced.service
if fuser /dev/nvidia0 /dev/nvidiactl 2>"$out/users.txt"; then
    echo 'GPU still has clients' >&2
    exit 3
fi
for mod in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
    if grep -q "^$mod " /proc/modules; then timeout -k 3 15 modprobe -r "$mod"; fi
done
python3 "$root/selectors.py" "$stage" > "$out/applied.json"
echo 1 > "$base/reset"
sleep 1
python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$out/after-flr.json"
python3 "$root/verify_snapshot.py" "$out/after-flr.json" "$stage"
modprobe nvidia
modprobe nvidia_uvm
nvidia-smi -q > "$out/nvidia-smi-candidate.txt"
python3 /root/rtx4090-unlock/ad102-candidate/read_ad102_bar0.py > "$out/candidate.json"
python3 "$root/verify_snapshot.py" "$out/candidate.json" "$stage"
nvidia-smi --query-gpu=timestamp,clocks.sm,power.draw,temperature.gpu --format=csv -lms 100 > "$out/telemetry.csv" &
sampler=$!
set +e
timeout -k 3 30 "$probe" 8 8191 3 > "$out/precision-candidate.jsonl" 2>"$out/precision-candidate.err"
probe_rc=$?
set -e
kill "$sampler" 2>/dev/null || true
wait "$sampler" 2>/dev/null || true
sampler=''
test "$probe_rc" = 0
if [[ "$stage" = both ]]; then
    python3 "$root/verify_rates.py" "$out/precision-candidate.jsonl"
fi
if [[ ${FULL_VALIDATE:-0} = 1 ]]; then
    "$root/format_sentinels" > "$out/formats-candidate.jsonl"
    phase=compare-unlocked
    if [[ "$keep" = 1 ]]; then phase=compare-reapplied; fi
    /bin/bash /root/crossgen-validation/run_validation.sh "$phase" \
        "$out/full-candidate" "$baseline" \
        /root/crossgen-validation/build/sm_89
fi
if [[ ${GEMM_TIMING:-0} = 1 ]]; then
    for run in 1 2 3; do "$gemm_probe" > "$out/gemm-candidate-$run.jsonl"; done
fi
echo 'STAGE_MEASURED; finalizing requested state'
