#!/usr/bin/env python3
from pathlib import Path
p=Path('/tmp/l40-frontier/legacy/extracted-complete/kernel/nvidia/nv-kernel.o_binary')
b=bytearray(p.read_bytes());off=0x18e14f+0x40
assert b[off:off+2]==bytes.fromhex('7c2c'),b[off:off+2].hex()
assert b[0x955df3+0x40]==0xeb, '350W patch missing'
b[off:off+2]=bytes.fromhex('9090')
p.write_bytes(b)
print('Clock-delta upper-range rejection bypassed;350W patch retained')
