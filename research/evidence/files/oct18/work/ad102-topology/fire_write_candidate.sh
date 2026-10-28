#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
    echo "usage: $0 CANDIDATE TARGET_HEX VALUE_HEX" >&2
    exit 2
fi
root=/root/ad102-topology
bdf=0000:00:07.0
candidate=$1
target=$2
value=$3
tag=${target#0x}-${value#0x}-$(date -u +%Y%m%dT%H%M%SZ)
evidence="$root/write-$tag"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1

systemctl stop ad102-topology-recovery.timer ad102-topology-recovery.service 2>/dev/null || true
systemctl reset-failed ad102-topology-recovery.service 2>/dev/null || true
systemd-run --unit=ad102-topology-recovery --on-active=90s --timer-property=AccuracySec=1s "$root/recover_stock.sh"

systemctl mask --runtime --now nvidia-persistenced.service 2>/dev/null || true
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > "/sys/bus/pci/devices/$bdf/reset"
python3 /root/read_ad102_topology.py > "$evidence/before.json"
dmesg --clear > /dev/null 2>&1 || true
modprobe ecdh_generic
modprobe ecdsa_generic
insmod "$candidate"
set +e
timeout --kill-after=3s 20s bash -c \
  'exec -a ad102-topology-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print(fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "trigger_rc=$trigger_rc"
dmesg > "$evidence/candidate-dmesg.txt"
pkill -KILL -f '^ad102-topology-trigger ' 2>/dev/null || true
rmmod nvidia
python3 /root/read_ad102_topology.py > "$evidence/after-write.json"

python3 - "$target" "$evidence/before.json" "$evidence/after-write.json" <<'PY'
import json, sys
off = int(sys.argv[1], 0)
for path in sys.argv[2:]:
    j=json.load(open(path))
    match=[(k,v["value"]) for k,v in j["registers"].items() if int(v["offset"],0)==off]
    print(path, match)
PY
grep 'AD102:' "$evidence/candidate-dmesg.txt" || true

"$root/recover_stock.sh" | tee "$evidence/recovery.txt"
systemctl stop ad102-topology-recovery.timer 2>/dev/null || true
systemctl reset-failed ad102-topology-recovery.service 2>/dev/null || true
