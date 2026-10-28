from pathlib import Path
p=Path('/tmp/l40-frontier/legacy/extracted-complete/kernel/nvidia/nv-kernel.o_binary')
b=bytearray(Path('/tmp/l40-frontier/legacy/nv-kernel-power350-working.o').read_bytes())
a=0x1a047e+0x40
assert b[a:a+9]==bytes.fromhex('410fb7842448010000'),b[a:a+9].hex()
assert b[0x18e14f+0x40:0x18e14f+0x42]==bytes.fromhex('7c2c')
assert b[0x955df3+0x40]==0xeb
# Give programmable clock-domain objects a +30 MHz permitted offset.
# Keep the normal request validation; no actual offset is applied at load.
b[a:a+9]=bytes.fromhex('b81e00000090909090')
p.write_bytes(b)
print('Allowed positive domain offset initialized to30MHz; normal validator retained')
