#!/usr/bin/env python3
"""Assert recorded physical identity and measured selector state offline."""
import json
import sys
from selectors import IDENTITY, MODES, OFFSETS

path, mode = sys.argv[1:]
state = json.load(open(path))
if state['identity'] != IDENTITY:
    raise SystemExit('Snapshot identity mismatch')
for index, name in enumerate(('SS0', 'SS1')):
    field = state['registers'][name]
    if int(field['offset'], 16) != OFFSETS[index] or int(field['value'], 16) != MODES[mode][index]:
        raise SystemExit(f'{mode}: {name} snapshot mismatch: {field!r}')
print(f'SNAPSHOT_PASS {mode} {path}')
