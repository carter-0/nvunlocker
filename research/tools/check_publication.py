#!/usr/bin/env python3
"""Read-only privacy checks against the exact files a normal Git add includes."""
import gzip
import json
from pathlib import Path
import re
import subprocess
import sys

REPO=Path(__file__).resolve().parents[2]
PATTERNS={
 'credential':re.compile(rb'\b(?:sntryu_|phx_|cfat_|ghp_|github_pat_|sk-proj-)[A-Za-z0-9_-]{15,}'),
 'aws_access_key':re.compile(rb'\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'),
 'private_key':re.compile(rb'-----BEGIN (?:OPENSSH |RSA |EC |DSA )?PRIVATE KEY-----'),
 'personal_mac_path':re.compile(rb'/Users/[A-Za-z0-9_.-]{1,80}'),
 'personal_home_path':re.compile(rb'(?<![A-Za-z0-9/_-])/home/(?!(?:Ubuntu|ubuntu|researcher|user|nvidia|YOUR_USER|username)(?:/|\b))[A-Za-z0-9_.-]{1,80}/'),
 'private_workspace_location':re.compile(rb'[~]/Documents/Codex/'),
 'ssh_password':re.compile(rb'\bssh\s+\w+:(?!\[REDACTED)[^\s@`]{1,120}@'),
}


def main():
    raw=subprocess.check_output(['git','-C',str(REPO),'ls-files','--cached','--others','--exclude-standard','-z'])
    files=sorted({p.decode() for p in raw.split(b'\0') if p})
    errors=[];checked=0;compressed=0;binary=0
    for rel in files:
        if rel.startswith('research/local-only/') and rel!='research/local-only/README.md':
            errors.append('Raw local-only data is in Git payload: '+rel)
            continue
        path=REPO/rel
        if path.is_symlink():
            errors.append('Review symlink before publication: '+rel)
            continue
        if not path.is_file():
            errors.append('Missing publication file: '+rel)
            continue
        data=path.read_bytes()
        if rel.endswith('.jsonl.gz'):
            data=gzip.decompress(data);compressed+=1
        if b'\0' in data:binary+=1
        for name,pattern in PATTERNS.items():
            if pattern.search(data):errors.append(name+' in '+rel)
        checked+=1
    if errors:
        print('\n'.join(errors),file=sys.stderr)
        return 1
    print(json.dumps({'status':'passed','git_publication_files':checked,'compressed_streams_decoded':compressed,'binary_files_checked':binary,'raw_local_only_files_in_git':0,'personal_path_or_credential_matches':0}))
    return 0


if __name__=='__main__':raise SystemExit(main())
