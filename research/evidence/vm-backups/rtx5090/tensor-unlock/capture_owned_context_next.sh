#!/bin/bash
set -euo pipefail
cd /root/tensor-unlock
label=${1:?capture label}
[[ "$label" =~ ^[a-z0-9-]+$ ]]
dest=/root/tensor-unlock/next-context-state/$label
mkdir -p "$dest"
timeout -k 3 50 bpftrace -q -B line \
    -c "/bin/bash /root/tensor-unlock/owned_context_inventory_next.sh --capture $dest/trace.jsonl $dest" \
    owned_context_resources.bt > "$dest/trace.jsonl" 2> "$dest/trace.err"
python3 - "$dest" <<'PY'
from pathlib import Path
import json,sys,struct
p=Path(sys.argv[1]);m=json.loads((p/'manifest.json').read_text())
raw=(p/'buffer-0.bin').read_bytes()
words=struct.unpack_from('<128I',raw)
assert len(set(words))>8 and not all(x>>16==0xbadf for x in words)
print(json.dumps({'capture':p.name,'buffers':[{k:b[k] for k in ('type','size','sha256','nonzero_bytes')} for b in m['buffers']],
    'header_words':{hex(i*4):hex(v) for i,v in enumerate(words) if v in (0x600dc0de,0xdeadce11,0xfaceb00c)}}),flush=True)
PY
