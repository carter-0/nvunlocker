"""Map active GH100 FBPA HBM identities through the reversible VFE transaction."""
import json
import subprocess
import sys

DISABLED = {12, 13, 22, 23}

for fbpa in range(24):
    if fbpa in DISABLED:
        continue
    result = subprocess.run([sys.executable, 'hbm_vfe_multislot_window.py',
                             '--device-id-words', '--fbpa', str(fbpa)],
                            capture_output=True, text=True, timeout=20)
    if result.returncode:
        print(json.dumps({'fbpa': fbpa, 'error': result.stderr[-1500:],
                          'stdout_tail': result.stdout[-1500:]}), flush=True)
        raise SystemExit(1)
    lines = [json.loads(line) for line in result.stdout.splitlines() if line.startswith('{')]
    slots = {line['slot']: line for line in lines if 'slot' in line}
    after = next(line['after'] for line in lines if 'after' in line)
    assert after == ['0x0', '0x80000017', '0xf', '0x8'], (fbpa, after)
    assert 'heap 0x0' in result.stdout, (fbpa, result.stdout[-500:])
    w0, w1, w2 = (int(slots[slot]['status_words'][6], 16) for slot in (5, 7, 9))
    record = w0 | (w1 << 32) | ((w2 >> 14) << 64)
    print(json.dumps({
        'fbpa': fbpa,
        'words': [hex(w0), hex(w1), hex(w2)],
        'id82': hex(record),
        'serial': hex((record >> 18) & ((1 << 34) - 1)),
        'vendor': (record >> 72) & 15,
        'density': (record >> 76) & 15,
        'channels': (record >> 8) & 255,
        'mode': (record >> 16) & 3,
        'height8': (record >> 7) & 1,
        'ecc': (record >> 80) & 1,
    }), flush=True)
