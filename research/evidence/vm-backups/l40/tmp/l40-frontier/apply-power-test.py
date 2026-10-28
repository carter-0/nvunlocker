#!/usr/bin/env python3
from pathlib import Path
import hashlib
p=Path('/tmp/l40-frontier/legacy/extracted-complete/kernel/nvidia/nv-kernel.o_binary')
b=bytearray(p.read_bytes())
off=0x955df3+0x40
assert b[off:off+2] == bytes.fromhex('763b'), b[off:off+2].hex()
b[off]=0xeb
p.write_bytes(b)
print('Host RM maximum request validation branch patched; no other bytes changed')
