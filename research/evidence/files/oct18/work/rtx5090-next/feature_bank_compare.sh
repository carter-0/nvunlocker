#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
trap 'bash /root/tensor-unlock/next-step/manage.sh enable' EXIT
PYTHONPATH=/root/tensor-unlock/pmu-unlock python3 feature_bank_state_next.py > /tmp/next-bank-unlocked-before.jsonl
bash next-step/manage.sh restore > /tmp/next-bank-stock-control.log 2>&1
PYTHONPATH=/root/tensor-unlock/pmu-unlock python3 feature_bank_state_next.py > /tmp/next-bank-stock.jsonl
bash next-step/manage.sh enable > /tmp/next-bank-enabled-control.log 2>&1
PYTHONPATH=/root/tensor-unlock/pmu-unlock python3 feature_bank_state_next.py > /tmp/next-bank-unlocked-after.jsonl
python3 - <<'READ'
import json
from pathlib import Path
rows=[json.loads(Path('/tmp/next-bank-'+s+'.jsonl').read_text().splitlines()[-1]) for s in ('unlocked-before','stock','unlocked-after')]
print(json.dumps({'baseline':rows[0]}))
for name,row in zip(('unlocked_before','stock','unlocked_after'),rows):print(json.dumps({'state':name,'sm_issue_rates':row['sm_issue_rates']}))
rows=[r['registers'] for r in rows]
for a in rows[0]:
 if len({r[a] for r in rows})>1:print(json.dumps({'register':a,'unlocked_before':rows[0][a],'stock':rows[1][a],'unlocked_after':rows[2][a]}))
assert rows[0]==rows[2]
READ
