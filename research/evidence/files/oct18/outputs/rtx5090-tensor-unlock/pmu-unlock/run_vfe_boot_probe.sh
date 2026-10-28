#!/bin/bash
set -eu
cd -- "$(dirname -- "$0")"
gcc -O2 -Wall -Wextra vfe_boot_probe.c -o vfe_boot_probe
systemctl stop nvidia-persistenced.service
timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
timeout -k 3 15 modprobe -r nvidia
./vfe_boot_probe >vfe-boot-monitor.log 2>&1 &
monitor_pid=$!
modprobe nvidia
modprobe nvidia_uvm
timeout 35s nvidia-smi -pm 1 || true
wait "$monitor_pid"
cat vfe-boot-monitor.log
timeout 12s python3 - <<'PY'
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query,read_fb
p=PmuAccess()
heap_query(p)
print('scratch',hex(p.read_reg(0x148c)))
print('selectors',hex(p.read_reg(0x82381c)),hex(p.read_reg(0x823820)))
assert read_fb(p,0x7f4dc13e0,4) == bytes.fromhex('07000000')
assert p.read_reg(0x148c) == 0x50905123
p.close()
PY
