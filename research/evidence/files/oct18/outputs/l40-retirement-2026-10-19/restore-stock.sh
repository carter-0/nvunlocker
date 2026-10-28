#!/bin/bash
set -Eeuo pipefail
python3 /opt/l40-power-unlock/clock-limit.py 2490
nvidia-smi -pl 300
nvidia-smi -rac
nvidia-smi -rgc
nvidia-smi -rmc || true
systemctl mask --runtime --now nvidia-persistenced.service
recover() {
 modprobe nvidia
 modprobe nvidia_uvm
 systemctl unmask --runtime nvidia-persistenced.service
 systemctl start nvidia-persistenced.service
}
trap recover EXIT
if fuser /dev/nvidia0 /dev/nvidiactl; then echo 'GPU clients remain' >&2; exit 2; fi
for module in nvidia_drm nvidia_uvm nvidia_modeset nvidia_peermem nvidia; do
 if test -d /sys/module/$module; then timeout -k 3 15 modprobe -r "$module"; fi
done
python3 /opt/l40-unlock/scripts/select_l40.py stock-raw
python3 - <<'PY'
import ctypes, mmap, os, struct
p='/sys/bus/pci/devices/0000:01:00.0/resource0'
fd=os.open(p,os.O_RDWR|os.O_SYNC)
with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as bar:
 a=0x823804
 before=struct.unpack_from('<I',bar,a)[0]
 assert before==0xffffffff,hex(before)
 ctypes.c_uint32.from_buffer(bar,a).value=0xffffff8f
 after=struct.unpack_from('<I',bar,a)[0]
 print('Access mask:',hex(before),'->',hex(after),flush=True)
 assert after==0xffffff8f,hex(after)
os.close(fd)
PY
echo 1 > /sys/bus/pci/devices/0000:01:00.0/reset
sleep 1
recover
trap - EXIT
cat /proc/driver/nvidia/version
nvidia-smi --query-gpu=name,uuid,power.limit,clocks.max.sm,clocks.applications.graphics,clocks.applications.memory --format=csv
python3 /opt/l40-unlock/scripts/select_l40.py read
