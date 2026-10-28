#!/usr/bin/env python3
"""Read-only integrity checks for the collected GPU research publication tree."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]


def sha256(path):
    h = hashlib.sha256()
    with path.open('rb') as stream:
        for chunk in iter(lambda: stream.read(4 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--with-originals', action='store_true')
    args = parser.parse_args()
    errors = []
    checked = 0
    for line in (ROOT / 'SHA256SUMS.txt').read_text().splitlines():
        expected, rel = line.split('  ', 1)
        path = ROOT / rel
        if not path.is_file():
            errors.append('Missing: ' + rel)
        elif sha256(path) != expected:
            errors.append('Checksum mismatch: ' + rel)
        checked += 1

    for path in (ROOT / 'inventory').glob('*.json'):
        try:
            json.loads(path.read_text())
        except (ValueError, OSError) as exc:
            errors.append(f'Invalid inventory: {path.name}: {exc}')
    for path in (ROOT / 'inventory').glob('*.jsonl.gz'):
        try:
            with gzip.open(path, 'rt') as stream:
                for line in stream:
                    json.loads(line)
        except (ValueError, OSError) as exc:
            errors.append(f'Invalid inventory stream: {path.name}: {exc}')

    event_count = 0
    try:
        with gzip.open(ROOT / 'evidence/history/events.jsonl.gz', 'rt') as stream:
            for line in stream:
                record = json.loads(line)
                if record['event']['type'] not in {'commandExecution', 'fileChange', 'webSearch'}:
                    errors.append('Unexpected history event type')
                event_count += 1
    except (ValueError, OSError, KeyError) as exc:
        errors.append('Invalid history: ' + str(exc))

    docs = list(ROOT.glob('*.md')) + list((ROOT / 'notes').glob('*.md'))
    for path in docs:
        for target in re.findall(r'\]\(([^)]+)\)', path.read_text()):
            target = target.strip('<>').split('#', 1)[0]
            if not target or re.match(r'[a-zA-Z][a-zA-Z0-9+.-]*:', target):
                continue
            if not (path.parent / unquote(target)).exists():
                errors.append(f'Broken navigation in {path.relative_to(ROOT)}: {target}')

    secret_patterns = [
        re.compile(r'\b(?:sntryu_|phx_|cfat_|ghp_|github_pat_|sk-proj-)[A-Za-z0-9_-]{15,}'),
        re.compile(r'\bAKIA[A-Z0-9]{16}\b'),
        re.compile(r'-----BEGIN (?:OPENSSH |RSA |EC )?PRIVATE KEY-----'),
        re.compile(r'\bssh\s+\w+:(?!\[REDACTED)[^\s@`]+@'),
    ]
    for path in ROOT.rglob('*'):
        if not path.is_file() or 'local-only' in path.relative_to(ROOT).parts:
            continue
        try:
            txt = gzip.open(path, 'rt').read() if path.name.endswith('.jsonl.gz') else path.read_text()
        except (UnicodeError, OSError):
            continue
        if any(pattern.search(txt) for pattern in secret_patterns):
            errors.append('Credential pattern in ' + str(path.relative_to(ROOT)))

    if args.with_originals:
        for item in json.loads((ROOT / 'inventory/original-backups.json').read_text()):
            path = ROOT / item['local_file']
            if not path.is_file():
                errors.append('Missing original backup: ' + item['archive'])
            elif path.stat().st_size != item['bytes'] or sha256(path) != item['sha256']:
                errors.append('Original backup mismatch: ' + item['archive'])
        seen = set()
        for item in json.loads((ROOT / 'inventory/bulk-artifacts.json').read_text()):
            storage = item['storage']
            if storage['kind'] != 'local_blob' or item['sha256'] in seen:
                continue
            seen.add(item['sha256'])
            path = ROOT / storage['local_file']
            if not path.is_file():
                errors.append('Missing local artifact: ' + storage['local_file'])
            elif path.stat().st_size != item['bytes'] or sha256(path) != item['sha256']:
                errors.append('Local artifact mismatch: ' + storage['local_file'])

    if errors:
        print('\n'.join(errors), file=sys.stderr)
        return 1
    print(f'OK: {checked} publication files; {event_count} history events; inventories, navigation and credential checks passed.'
          + (' Original backups verified.' if args.with_originals else ''))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
