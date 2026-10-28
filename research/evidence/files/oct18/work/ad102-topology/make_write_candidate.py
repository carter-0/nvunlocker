#!/usr/bin/env python3
"""Specialize the validated AD102 bootstrap for one HS BAR0 dword write."""
import hashlib
import sys
from pathlib import Path

if len(sys.argv) != 5:
    raise SystemExit(f"usage: {sys.argv[0]} BASE OLD_TARGET NEW_TARGET VALUE")
base = Path(sys.argv[1])
old_target = int(sys.argv[2], 0) & 0xffffffff
new_target = int(sys.argv[3], 0) & 0xffffffff
value = int(sys.argv[4], 0) & 0xffffffff
data = base.read_bytes()

old = old_target.to_bytes(4, "little")
new = new_target.to_bytes(4, "little")
target_count = data.count(old)
if target_count != 2:
    raise SystemExit(f"expected two target constants, found {target_count}")
data = data.replace(old, new)

# `_kgspAd102FillOpenPlmPayload`: mov dword [rdi+0xf948], imm32
prefix = bytes.fromhex("c7 87 48 f9 00 00")
patterns = [i for i in range(len(data)) if data.startswith(prefix, i)]
if len(patterns) != 1:
    raise SystemExit(f"expected one payload-value instruction, found {len(patterns)}")
i = patterns[0] + len(prefix)
old_value = int.from_bytes(data[i:i+4], "little")
if old_value != 0xffffffff:
    raise SystemExit(f"unexpected base payload value 0x{old_value:08x}")
data = data[:i] + value.to_bytes(4, "little") + data[i+4:]

# The original bootstrap retries unless the readback is 0xffffffff.  Topology
# writes legitimately have other readbacks and a second Booter fire can wait a
# full Falcon timeout after the first write has already landed.  Convert both
# expected-value branches to unconditional single-fire success branches.
for old_branch, new_branch in (
    (bytes.fromhex("41 83 ff ff 74 0a"), bytes.fromhex("90 90 90 90 eb 0a")),
    (bytes.fromhex("83 fb ff 74 54"), bytes.fromhex("90 90 90 eb 54")),
):
    count = data.count(old_branch)
    if count != 1:
        raise SystemExit(f"expected one control branch {old_branch.hex()}, found {count}")
    data = data.replace(old_branch, new_branch)

output = base.with_name(f"nvidia-hswrite-{new_target:08x}-{value:08x}.ko")
output.write_bytes(data)
print(output)
print(f"target_replacements={target_count}")
print(f"write_value=0x{value:08x}")
print("single_fire=1")
print(f"sha256={hashlib.sha256(data).hexdigest()}")
