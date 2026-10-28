#!/usr/bin/env python3
"""Perform one explicit BAR0 dword write, gated to an AD102 at 00:07.0."""
import mmap, os, struct, sys
from pathlib import Path

if len(sys.argv) != 3:
    raise SystemExit(f"usage: {sys.argv[0]} OFFSET VALUE")
offset = int(sys.argv[1], 0)
value = int(sys.argv[2], 0) & 0xffffffff
bdf = os.environ.get("BDF", "0000:00:07.0")
base = Path("/sys/bus/pci/devices") / bdf
identity = [(base / n).read_text().strip() for n in ("vendor", "device")]
if identity != ["0x10de", "0x2684"]:
    raise SystemExit(f"unexpected device: {identity}")
if offset & 3 or not 0 <= offset <= 0x00fffffc:
    raise SystemExit("offset must be an aligned BAR0 dword")
fd = os.open(base / "resource0", os.O_RDWR | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x01000000, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ | mmap.PROT_WRITE) as bar:
        before = struct.unpack_from("<I", bar, offset)[0]
        struct.pack_into("<I", bar, offset, value)
        bar.flush(offset & ~0xfff, 0x1000)
        after = struct.unpack_from("<I", bar, offset)[0]
finally:
    os.close(fd)
print(f"offset=0x{offset:08x} before=0x{before:08x} wrote=0x{value:08x} after=0x{after:08x}")
