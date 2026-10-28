#!/usr/bin/env bash
set -Eeuo pipefail
root=/root/ad103-topology
bdf=0000:00:07.0
bar=/sys/bus/pci/devices/$bdf/resource0
candidate="$root/source-580.95.05/kernel-open/nvidia.ko"
evidence="$root/posted-scratch-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$evidence"
exec > >(tee "$evidence/run.log") 2>&1
original_scratch=

mmio_write() {
  python3 - "$bar" "$1" "$2" <<'PY2'
import mmap,os,struct,sys
p,off,val=sys.argv[1],int(sys.argv[2],0),int(sys.argv[3],0)
fd=os.open(p,os.O_RDWR|os.O_SYNC)
try:
 with mmap.mmap(fd,0x01000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as bar:
  struct.pack_into('<I',bar,off,val)
  got=struct.unpack_from('<I',bar,off)[0]
finally: os.close(fd)
print(f'mmio[{off:#010x}]={got:#010x}')
if got != val: raise SystemExit(2)
PY2
}
recover() {
  set +e
  pkill -KILL -f '^ad103-posted-trigger ' 2>/dev/null
  timeout 12s modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
  if test -n "${original_scratch:-}" && test -e "$bar"; then mmio_write 0x1404 "$original_scratch"; fi
  echo 1 > /sys/bus/pci/devices/$bdf/reset
  modprobe nvidia
  nvidia-smi -L
}
trap recover EXIT

test "$(cat /sys/bus/pci/devices/$bdf/vendor)" = 0x10de
test "$(cat /sys/bus/pci/devices/$bdf/device)" = 0x2705
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_vendor)" = 0x19da
test "$(cat /sys/bus/pci/devices/$bdf/subsystem_device)" = 0x5712
test "$(sha256sum "$candidate" | awk '{print $1}')" = e7fe0b1d90e761250553e3abc4310ba29b52aba5cd12fe67776d0926cffea5ab
"$root/validate_posted_rop.py" --target 0x1404 --value 0x5aa5c33c
nvidia-smi -L
"$root/cuda_topology"
original_scratch=$(python3 "$root/read_ad103_topology.py" | python3 -c 'import json,sys; print(json.load(sys.stdin)["registers"]["PBUS_SW_SCRATCH_1"]["value"])')
echo "original_scratch=$original_scratch"

systemctl stop ad103-topology-recovery.timer ad103-topology-recovery.service 2>/dev/null || true
systemctl reset-failed ad103-topology-recovery.service 2>/dev/null || true
systemd-run --unit=ad103-topology-recovery --on-active=60s --timer-property=AccuracySec=1s "$root/recover_stock.sh" > "$evidence/recovery-timer.txt"
systemctl mask --runtime --now nvidia-persistenced.service 2>/dev/null || true
for _ in {1..20}; do
  ! fuser /dev/nvidia0 /dev/nvidiactl /dev/nvidia-modeset >/dev/null 2>&1 && break
  sleep .25
done
modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
echo 1 > /sys/bus/pci/devices/$bdf/reset
mmio_write 0x1404 0x31415926
python3 "$root/read_ad103_topology.py" > "$evidence/topology-before.json"
dmesg --clear >/dev/null 2>&1 || true
modprobe ecdh_generic
modprobe ecdsa_generic
insmod "$candidate"
set +e
timeout --kill-after=2s 12s bash -c \
 'exec -a ad103-posted-trigger python3 -c '\''import os; fd=os.open("/dev/nvidia0", os.O_RDWR); print(fd); os.close(fd)'\'''
trigger_rc=$?
set -e
echo "trigger_rc=$trigger_rc"
dmesg > "$evidence/candidate-dmesg.txt"
pkill -KILL -f '^ad103-posted-trigger ' 2>/dev/null || true
timeout 12s modprobe -r nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia
python3 "$root/read_ad103_topology.py" > "$evidence/topology-after.json"
python3 - "$evidence/topology-before.json" "$evidence/topology-after.json" <<'PY2'
import json,sys
for f in sys.argv[1:]:
 j=json.load(open(f))["registers"]
 print(f, 'SCRATCH='+j['PBUS_SW_SCRATCH_1']['value'], 'GPC_OPT='+j['FUSE_OPT_GPC_DISABLE']['value'])
if json.load(open(sys.argv[2]))['registers']['PBUS_SW_SCRATCH_1']['value'] != '0x5aa5c33c':
 raise SystemExit('posted scratch write did not land')
PY2
grep 'AD103:' "$evidence/candidate-dmesg.txt" || true
mmio_write 0x1404 "$original_scratch"
echo 1 > /sys/bus/pci/devices/$bdf/reset
modprobe nvidia
nvidia-smi -L
"$root/cuda_topology"
trap - EXIT
systemctl stop ad103-topology-recovery.timer 2>/dev/null || true
printf '%s\n' "$evidence"
