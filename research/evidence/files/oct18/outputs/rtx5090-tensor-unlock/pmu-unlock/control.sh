#!/bin/bash
set -eu
cd -- "$(dirname -- "$0")"
action=${1:-status}
case "$action" in
  status)
    python3 - <<'PY'
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query,read_fb
p=PmuAccess()
heap_query(p)
print({name:hex(p.read_reg(addr)) for name,addr in [('ss0',0x82381c),('ss1',0x823820),('mask',0x823804)]})
print('VFE variable0 type:',int.from_bytes(read_fb(p,0x7f4dc13e0,4),'little'))
p.close()
PY
    ;;
  bootstrap)
    bash run_vfe_boot_probe.sh
    ;;
  enable|restore)
    python3 - <<'PY'
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query,read_fb
p=PmuAccess();heap_query(p)
assert read_fb(p,0x7f4dc13e0,4)==bytes.fromhex('07000000'), 'Run control.sh bootstrap first'
p.close()
PY
    if [ "$action" = enable ]; then
      python3 pmu_vfe_write.py ss1
      python3 pmu_vfe_write.py ss0
    else
      python3 pmu_vfe_write.py ss0 --stock
      python3 pmu_vfe_write.py ss1 --stock
    fi
    bash control.sh status
    ;;
  *) echo 'Usage: bash control.sh {status|bootstrap|enable|restore}' >&2; exit 2;;
esac
