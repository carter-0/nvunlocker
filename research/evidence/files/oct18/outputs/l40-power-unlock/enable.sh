#!/bin/bash
# Current replacement L40: 580.126.09 / 6.8.0-90-generic, stock selectors 67813188/0.
set -Eeuo pipefail
test "$(id -u)" = 0
root=$(cd -- "$(dirname -- "$0")" && pwd)
if test "$(python3 /opt/l40-unlock/scripts/select_l40.py mask)" != 0xffffffff; then
 bash /opt/l40-unlock/scripts/bootstrap.sh
fi
bash "$root/switch-driver.sh" preunlock
# Retain the limit after the setting process exits and between CUDA applications.
systemctl unmask --runtime nvidia-persistenced.service
systemctl start nvidia-persistenced.service
nvidia-smi -pm 1
python3 - <<'PY'
import ctypes as C
import time
n=C.CDLL('libnvidia-ml.so.1')
h=C.c_void_p()
assert n.nvmlInit_v2()==0
assert n.nvmlDeviceGetHandleByIndex_v2(0,C.byref(h))==0
assert n.nvmlDeviceSetPowerManagementLimit(h,350000)==0
time.sleep(.5)
limit=C.c_uint()
assert n.nvmlDeviceGetEnforcedPowerLimit(h,C.byref(limit))==0
assert limit.value==350000, limit.value
n.nvmlShutdown()
PY
nvidia-smi --query-gpu=name,power.limit,clocks.max.sm --format=csv
# The driver briefly reinstates half-rate fields during initialization.
# Allow an idle transition before starting CUDA workloads.
python3 "$root/await-selectors.py"
# Permit the L40S-range boost after both the offset and clock-table limits agree.
python3 "$root/clock-limit.py" 2520
