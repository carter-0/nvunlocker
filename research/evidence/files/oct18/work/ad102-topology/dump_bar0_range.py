#!/usr/bin/env python3
"""Read a BAR0 dword range while the NVIDIA modules are unloaded."""
import argparse
import json
import mmap
import os
import struct
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument("start", type=lambda x: int(x, 0))
p.add_argument("end", type=lambda x: int(x, 0))
p.add_argument("--bdf", default="0000:00:07.0")
p.add_argument("--all", action="store_true")
a = p.parse_args()
base = Path("/sys/bus/pci/devices") / a.bdf
if (base / "vendor").read_text().strip() != "0x10de":
    raise SystemExit("unexpected device")
fd = os.open(base / "resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x01000000, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ) as bar:
        vals = []
        for off in range(a.start, a.end, 4):
            value = struct.unpack_from("<I", bar, off)[0]
            if a.all or value:
                vals.append({"offset": f"0x{off:08x}",
                             "value": f"0x{value:08x}"})
finally:
    os.close(fd)
print(json.dumps(vals, indent=2))
