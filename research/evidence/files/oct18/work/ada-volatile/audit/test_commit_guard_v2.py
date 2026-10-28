#!/usr/bin/env python3
"""Inert branch tests for the real current post-stop wrapper.

All hardware/system commands are replaced by local shims. flock checks that the
descriptor is inherited, but is otherwise a no-op for macOS portability.
"""
from pathlib import Path
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / "restore_unless_committed.sh"
source = SOURCE.read_text()
v1 = HERE / "commit_guard_test.json"
if v1.exists() and not (HERE / "commit_guard_test_v1.json").exists():
    shutil.copyfile(v1, HERE / "commit_guard_test_v1.json")

SHIM = r'''import json, os, pathlib, subprocess, sys
name = pathlib.Path(sys.argv[0]).name
args = sys.argv[1:]
c = json.loads(pathlib.Path(os.environ['AUDIT_CONTEXT']).read_text())
log = pathlib.Path(c['log'])
old = [json.loads(line) for line in log.read_text().splitlines()] if log.exists() else []
with log.open('a') as f: f.write(json.dumps({'command': name, 'args': args}) + '\n')
if name == 'flock':
    try: os.fstat(int(args[-1]))
    except OSError: sys.exit(70)
elif name == 'cat':
    if args == ['/sys/module/nvidia/version']: print(c.get('driver', '575.51.03'))
    else: sys.exit(subprocess.run(['/bin/cat', *args]).returncode)
elif name == 'timeout':
    assert args[0] == '-k'
    args = args[3:]
    if args[0] not in ('nvidia-smi', 'modprobe', 'systemctl'): sys.exit(71)
    os.execvpe(args[0], args, os.environ)
elif name == 'nvidia-smi':
    if args == ['-L']:
        if c.get('fail_final_health'): sys.exit(1)
        print('GPU 0: NVIDIA GeForce RTX 4090 (UUID: GPU-147ee936-c7a6-9291-e31b-a100c9b275e5)')
    elif args[0].startswith('--query-gpu=uuid'):
        print(c.get('uuid', 'GPU-147ee936-c7a6-9291-e31b-a100c9b275e5'))
    else: sys.exit(72)
elif name == 'python3':
    if args[0].endswith('/read_ad102_bar0.py'):
        n = 1 + sum(x['command'] == 'python3' and x['args'][0].endswith('/read_ad102_bar0.py') for x in old)
        if c.get('fail_read_number') == n: sys.exit(1)
        print(json.dumps({'mock_snapshot': n}))
    elif args[0].endswith('/verify_snapshot.py'):
        which = 'final' if args[1].endswith('.final.json') else 'post'
        if c.get('fail_verification') == which: sys.exit(1)
    else: sys.exit(73)
elif name == 'modprobe':
    if c.get('fail_module') == args[0]: sys.exit(1)
elif name == 'systemctl':
    if c.get('fail_startup') and args[0] == 'start': sys.exit(1)
else: sys.exit(74)
'''

CASES = [
    ('clean_success', {}, 'commit'),
    ('timeout', {'service_result': 'timeout', 'exit_code': 'killed', 'exit_status': '15'}, 'restore'),
    ('failed_exit', {'service_result': 'exit-code', 'exit_status': '1'}, 'restore'),
    ('missing_service_result', {'service_result': None}, 'restore'),
    ('no_marker', {'marker': False}, 'restore'),
    ('stale_owner', {'owner': 'newer-invocation'}, 'skip'),
    ('stale_owner_failed_service', {'owner': 'newer-invocation', 'service_result': 'timeout'}, 'skip'),
    ('missing_owner', {'owner': None}, 'skip'),
    ('module_startup_failure', {'fail_module': 'nvidia_uvm'}, 'restore'),
    ('persistence_startup_failure', {'fail_startup': True}, 'restore'),
    ('initial_read_failure', {'fail_read_number': 1}, 'restore'),
    ('initial_verification_failure', {'fail_verification': 'post'}, 'restore'),
    ('final_read_failure', {'fail_read_number': 2}, 'restore'),
    ('final_verification_failure', {'fail_verification': 'final'}, 'restore'),
    ('final_health_failure', {'fail_final_health': True}, 'restore'),
    ('driver_mismatch', {'driver': 'wrong'}, 'restore'),
    ('uuid_mismatch', {'uuid': 'wrong'}, 'restore'),
]

results = []
with tempfile.TemporaryDirectory(prefix='commit-v2-', dir=HERE) as temporary:
    temp = Path(temporary)
    for name, overrides, expected in CASES:
        root = temp / name
        root.mkdir()
        (root / 'committed').mkdir()
        settings = {'owner': 'mock-invocation', 'marker': True, 'service_result': 'success',
                    'exit_code': 'exited', 'exit_status': '0', 'log': str(root / 'calls.jsonl'), **overrides}
        if settings['owner'] is not None:
            (root / 'active-invocation').write_text(settings['owner'] + '\n')
        if settings['marker']:
            (root / 'committed/mock-invocation.ok').write_text('mock evidence\n')
        (root / 'restore.sh').write_text('#!/bin/bash\nset -eu\ntest "$AD102_RUN_LOCKED" = 1\ntest -e /dev/fd/8\necho RESTORE_CALLED\n')
        wrapper = root / 'wrapper.sh'
        wrapper.write_text(source.replace('root=/root/rtx4090-unlock/volatile-selectors', f'root={root}'))
        (root / 'context.json').write_text(json.dumps(settings))
        shims = root / 'bin'
        shims.mkdir()
        for command in ('flock', 'cat', 'timeout', 'nvidia-smi', 'python3', 'modprobe', 'systemctl'):
            shim = shims / command
            shim.write_text('#!' + sys.executable + '\n' + SHIM)
            shim.chmod(0o755)
        env = {**os.environ, 'PATH': str(shims) + ':/usr/bin:/bin', 'INVOCATION_ID': 'mock-invocation',
               'AUDIT_CONTEXT': str(root / 'context.json')}
        for key, setting in (('SERVICE_RESULT', 'service_result'), ('EXIT_CODE', 'exit_code'), ('EXIT_STATUS', 'exit_status')):
            if settings[setting] is None: env.pop(key, None)
            else: env[key] = settings[setting]
        run = subprocess.run(['/bin/bash', str(wrapper)], env=env, capture_output=True, text=True, timeout=15)
        calls = [json.loads(line) for line in Path(settings['log']).read_text().splitlines()]
        outcome = 'commit' if 'COMMIT_PASS:' in run.stdout else 'restore' if 'RESTORE_CALLED' in run.stdout else 'skip' if 'COMMIT_SKIP:' in run.stdout else 'other'
        if run.returncode != 0 or outcome != expected:
            raise AssertionError((name, expected, run.returncode, run.stdout, run.stderr))
        if outcome == 'skip':
            assert all(x['command'] in ('flock', 'cat') for x in calls), calls
        results.append({'name': name, 'expected': expected, 'observed': outcome, 'returncode': run.returncode,
                        'stdout': run.stdout.strip(), 'stderr': run.stderr.strip(), 'calls': calls})

record = {'source': str(SOURCE), 'source_sha256': hashlib.sha256(source.encode()).hexdigest(),
          'pass_count': len(results), 'limitations': ['flock is an inert fd-inheritance check; this does not test real Linux lock contention',
          'restore.sh is an inert stub; actual GPU recovery remains covered by separate recorded hardware evidence'], 'results': results}
(HERE / 'commit_guard_test_v2.json').write_text(json.dumps(record, indent=2) + '\n')
print(json.dumps({'source_sha256': record['source_sha256'], 'pass_count': len(results),
                  'outcomes': {r['name']: r['observed'] for r in results}}, indent=2))
