#!/usr/bin/env python3
"""Retarget the already built AD102 bootstrap from the prior card to this ASUS card."""
import hashlib
import sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit(f"usage: {sys.argv[0]} INPUT OUTPUT")
source = Path(sys.argv[1]).read_bytes()
old = (0x13B3196E).to_bytes(4, "little")
new = (0x89321043).to_bytes(4, "little")
count = source.count(old)
if count != 2:
    raise SystemExit(f"expected exactly two old subsystem constants, found {count}")
if source.count(new):
    raise SystemExit("new subsystem constant unexpectedly already present")
patched = source.replace(old, new)
Path(sys.argv[2]).write_bytes(patched)
print(f"replacements={count}")
print(f"input_sha256={hashlib.sha256(source).hexdigest()}")
print(f"output_sha256={hashlib.sha256(patched).hexdigest()}")
