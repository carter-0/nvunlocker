#!/bin/bash
# Discard the temporary PMU VFE object while retaining the volatile speed override.
set -euo pipefail
cd /root/tensor-unlock/pmu-unlock
mode=${1:-enable}
case "$mode" in enable|restore) ;; *) echo 'Expected enable or restore' >&2; exit 2;; esac
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
python3 - "$mode" <<'PY'
import sys
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
p=PmuAccess(); heap_query(p)
expected=(0x88888088,8) if sys.argv[1]=='enable' else (0x73776045,0x5007)
assert (p.read_reg(0x82381c),p.read_reg(0x823820)) == expected
p.close()
PY
systemctl stop nvidia-persistenced.service
trap 'modprobe nvidia; modprobe nvidia_uvm; nvidia-smi -pm 1' EXIT
timeout -k 3 15 modprobe -r nvidia_uvm nvidia_drm nvidia_modeset
timeout -k 3 15 modprobe -r nvidia
modprobe nvidia
modprobe nvidia_uvm
timeout 35 nvidia-smi -pm 1
python3 - "$mode" <<'PY'
import sys
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query,read_fb
p=PmuAccess(); heap_query(p)
expected=(0x88888088,8) if sys.argv[1]=='enable' else (0x73776045,0x5007)
assert (p.read_reg(0x82381c),p.read_reg(0x823820)) == expected
assert read_fb(p,0x7f4dc13e0,4) == bytes.fromhex('0d000000')
print('Requested selectors retained; original PMU variable restored by stock initialization.')
p.close()
PY
trap - EXIT
