#!/bin/bash
set -Eeuo pipefail
root=/root/tensor-unlock
out="$root/ss0-nvlog-trial-1"
guard=tensor-5090-ss0-nvlog-restore
mkdir "$out"
exec > >(tee "$out/run.log") 2>&1
[ "$(cat /sys/module/nvidia/version)" = 580.95.05 ]
[ "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea ]
[ -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)" ]
printf '%s  %s\n' c4ffb9c45b6565b0cd5405b3621747253e9fbca404f3cdbf16cd53488c066826 /lib/modules/6.8.0-59-generic/updates/dkms/nvidia.ko | sha256sum -c -
printf '%s  %s\n' e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0 "$root/ss0_probe_canonical" | sha256sum -c -
cat /proc/driver/nvidia/params > "$out/params-before.txt"
dmesg > "$out/dmesg-before.txt"
cleanup() {
  local code=$?
  trap - EXIT
  set +e
  if ! python3 - "$out/guard-result.json" "$out/trial-result.json" <<'PY'
import json,sys
try:
    data=json.load(open(sys.argv[1]))
    assert data.get('stock_verified') is True and not data.get('exception') and not data.get('close_exception')
    main=json.load(open(sys.argv[2]))
    assert main.get('stock_verified') is True and not main.get('restoration_or_health_exception')
except Exception:raise SystemExit(1)
PY
  then
    timeout -k 3 20 python3 "$root/ss0_nvlog_guard.py" --now "$out"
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
  timeout -k 1 5 journalctl -u "$guard.service" --no-pager > "$out/guard-journal-after.txt" || code=1
  exit "$code"
}
trap cleanup EXIT
systemd-run --unit="$guard" --property=Type=exec --property=RuntimeMaxSec=95 --property=TimeoutStopSec=5 /usr/bin/python3 "$root/ss0_nvlog_guard.py" "$out"
for i in $(seq 1 100); do [ -e "$out/guard-ready.json" ] && break; sleep .1; done
[ -e "$out/guard-ready.json" ]
systemctl is-active --quiet "$guard.service"
systemctl show "$guard.service" -p RuntimeMaxUSec -p TimeoutStopUSec -p ActiveState > "$out/guard-active.txt"
python3 - "$out/guard-active.txt" <<'PY'
import sys
p=dict(line.rstrip().split('=',1)for line in open(sys.argv[1]))
assert p.get('ActiveState')=='active',p
assert p.get('RuntimeMaxUSec')in('1min 35s','95s','95000000'),p
assert p.get('TimeoutStopUSec')in('5s','5000000'),p
PY
timeout -k 3 45 python3 "$root/ss0_nvlog_trial.py" "$out"
