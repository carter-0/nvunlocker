#!/usr/bin/env python3
from pathlib import Path
import sys
p=Path(sys.argv[1])
b=bytearray(p.read_bytes())
off=0x955df3+0x40
assert b[off:off+2] == bytes.fromhex('763b'), b[off:off+2].hex()
b[off]=0xeb
clock=0x1a047e+0x40
assert b[clock:clock+9] == bytes.fromhex('410fb7842448010000')
b[clock:clock+9]=bytes.fromhex('b81e00000090909090')
p.write_bytes(b)
print('350W request validation and +30MHz clock-domain allowance patched')
