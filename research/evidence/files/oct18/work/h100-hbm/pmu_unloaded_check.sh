#!/bin/bash
set -eu
restore() {
    modprobe nvidia || true
    systemctl start nvidia-persistenced || true
}
trap restore EXIT
systemctl stop nvidia-persistenced
modprobe -r nvidia_uvm nvidia_drm nvidia_modeset nvidia
cd /home/Ubuntu/h100-hbm
python3 - <<'PY'
import json
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query, read_fb
from pmu_vfe_probe import SET
p=PmuAccess()
try:
    heap_query(p)
    q=[p.read_reg(a) for a in (0x8f2c20,0x8f2c24,0x8f2ca0,0x8f2ca4)]
    print(json.dumps({'channel4_queue':list(map(hex,q)),
                      'vfe_header':read_fb(p,SET,12).hex(),
                      'pmu_error':hex(p.read_reg(0x10a7b0))}),flush=True)
finally:p.close()
PY
