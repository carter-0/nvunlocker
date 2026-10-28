#!/bin/bash
set -Eeuo pipefail
cd "$(dirname "$0")"
tag=${1:?tag}; arm=${2:?baseline|0|1}; shape=${3:-full}
[[ "$tag" =~ ^[a-z0-9-]+$ ]] || exit 2
[[ "$arm" == baseline || "$arm" == 0 || "$arm" == 1 ]] || exit 2
[[ "$shape" == full || "$shape" == smoke ]] || exit 2
control="evidence/$tag-control"
mkdir "$control"
cp run_context.py native_cubin.py audit_build.py native_probe.cu build.sh "$control/"
sha256sum build/*.cubin > "$control/cubins.sha256"
cp build/audit.json "$control/build-audit.json"
cat /proc/sys/kernel/random/boot_id > "$control/boot-id.txt"
cat /proc/driver/nvidia/params > "$control/params-before.txt"
dmesg > "$control/dmesg-before.txt"
timeout -k 2 10 nvidia-smi -q > "$control/smi-before.txt"
timeout -k 2 10 nvidia-smi --query-compute-apps=pid,process_name,used_memory --format=csv > "$control/processes-before.txt"
extra=();[[ "$arm" == baseline ]] || extra+=(--throttle "$arm")
if [[ "$shape" == smoke ]];then extra+=(--smoke --iters 255 --samples 2 --warmup 0);fi
set +e
timeout --signal=TERM --kill-after=5 180 env \
  PATH="$PWD/compiler/root/usr/bin:$PATH" \
  LD_LIBRARY_PATH="$PWD/compiler/root/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
  CC="$PWD/compiler/root/usr/bin/clang-15" \
  PYTHONPATH="$PWD/tinygrad" DEV=NVK+NV:CC HCQ_RUNTIME_DEV=CPU:CLANG \
  XDG_CACHE_HOME="$PWD/cache" TMPDIR="$PWD/tmp" \
  .venv/bin/python run_context.py --out "evidence/$tag" "${extra[@]}" > "$control/run.log" 2>&1
status=$?
set -e
printf '%s\n' "$status" > "$control/exit-status.txt"
dmesg > "$control/dmesg-after.txt"
cat /proc/driver/nvidia/params > "$control/params-after.txt"
timeout -k 2 10 nvidia-smi -q > "$control/smi-after.txt"
timeout -k 2 10 nvidia-smi --query-compute-apps=pid,process_name,used_memory --format=csv > "$control/processes-after.txt"
cmp "$control/params-before.txt" "$control/params-after.txt"
.venv/bin/python - "$control" <<'PY'
import sys,pathlib,json
p=pathlib.Path(sys.argv[1]);before=(p/'dmesg-before.txt').read_text();after=(p/'dmesg-after.txt').read_text()
new=after[len(before):] if after.startswith(before) else after
(p/'dmesg-new.txt').write_text(new)
errors=[s for s in new.splitlines() if any(k in s.lower() for k in ('xid','error','fault','assert','timeout'))]
(p/'health.json').write_text(json.dumps({'params_unchanged':True,'new_driver_error_lines':errors},indent=2)+'\n')
if errors:raise RuntimeError('New driver error: '+repr(errors))
PY
cat "$control/run.log"
exit "$status"
