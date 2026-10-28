#!/bin/bash
# Apply or restore the tensor selectors, then remove the temporary PMU helper.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
mode=${1:-enable}
case "$mode" in enable|restore|status) ;; *) echo 'Usage: manage.sh {enable|restore|status}' >&2; exit 2;; esac
cd /root/tensor-unlock/pmu-unlock
state=$(python3 - "$mode" <<'PY'
import contextlib,json,sys
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query,read_fb
p=PmuAccess()
try:
    with contextlib.redirect_stdout(sys.stderr):heap_query(p)
    selectors=(p.read_reg(0x82381c),p.read_reg(0x823820))
    kind=int.from_bytes(read_fb(p,0x7f4dc13e0,4),'little')
    assert kind in (7,13),f'Unexpected PMU variable type {kind}'
    mode=sys.argv[1]
    if mode=='status':
        print(json.dumps({'tensor': 'enabled' if selectors==(0x88888088,8) else
                         'stock' if selectors==(0x73776045,0x5007) else 'other',
                         'selectors':[hex(x) for x in selectors],
                         'temporary_helper_active':kind==7}))
    else:
        target=(0x88888088,8) if mode=='enable' else (0x73776045,0x5007)
        print('done' if selectors==target and kind==13 else
              'cleanup' if selectors==target else 'apply' if kind==7 else 'bootstrap')
finally:p.close()
PY
)
if [ "$mode" = status ]; then printf '%s\n' "$state"; exit 0; fi
if [ "$state" = done ]; then echo 'Requested state already active; no driver reload needed.'; exit 0; fi
test -z "$(nvidia-smi --query-compute-apps=pid --format=csv,noheader)"
if [ "$state" = bootstrap ]; then bash control.sh bootstrap; fi
if [ "$state" != cleanup ]; then bash control.sh "$mode"; fi
bash "$here/finish_unlock.sh" "$mode"
