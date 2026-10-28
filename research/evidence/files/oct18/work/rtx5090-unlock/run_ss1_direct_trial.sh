#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/ss1-direct-trial-1"
guard=tensor-5090-ss1-restore
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
printf '%s  %s\n' c4ffb9c45b6565b0cd5405b3621747253e9fbca404f3cdbf16cd53488c066826 /lib/modules/6.8.0-59-generic/updates/dkms/nvidia.ko | sha256sum -c -
printf '%s  %s\n' e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0 "$root/ss1_probe_canonical" | sha256sum -c -
cat /proc/driver/nvidia/params > "$out/params-before.txt"
dmesg > "$out/dmesg-before.txt"
cleanup() {
  local code=$?
  trap - EXIT
  set +e
  if [ ! -e "$out/finish-requested" ]; then
    timeout -k 3 20 python3 "$root/ss1_restore_guard.py" --now "$out"
    if [ $? -eq 0 ]; then touch "$out/finish-requested"; fi
  fi
  for i in $(seq 1 300); do [ -e "$out/guard-result.json" ] && break; sleep .1; done
  python3 - "$out/guard-result.json" <<'PY'
import json,sys
data=json.load(open(sys.argv[1]))
assert data.get('stock_verified') is True and not data.get('exception') and not data.get('close_exception'), data
PY
  [ $? -eq 0 ] || code=1
  cat /proc/driver/nvidia/params > "$out/params-after.txt"
  cmp -s "$out/params-before.txt" "$out/params-after.txt" || code=1
  dmesg > "$out/dmesg-after.txt"
  timeout -k 3 20 nvidia-smi --query-gpu=uuid,driver_version --format=csv,noheader > "$out/identity-after.txt" || code=1
  systemctl show "$guard.service" -p ActiveState -p SubState -p Result > "$out/guard-final.txt"
  exit "$code"
}
trap cleanup EXIT
systemd-run --unit="$guard" --property=Type=exec --property=RuntimeMaxSec=95 --property=TimeoutStopSec=5 /usr/bin/python3 "$root/ss1_restore_guard.py" "$out"
for i in $(seq 1 100); do [ -e "$out/guard-ready.json" ] && break; sleep .1; done
[ -e "$out/guard-ready.json" ]
systemctl is-active --quiet "$guard.service"
timeout -k 3 45 python3 "$root/ss1_direct_trial.py" "$out"
