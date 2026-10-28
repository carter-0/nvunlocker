"""Read-only scan of known GA100 fuse control/status neighborhoods.

No writes, fuse commands, or broad BAR0 traversal. Pinned to the second
A100 by PCI ID and UUID. Reports words that exactly equal the known FBP,
FBPA, or cleared mask values, with immediate neighbor values for context.
"""

import json
import mmap
import os
import struct
import subprocess

BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
UUID = "GPU-fee1c896-51e9-b8da-033c-891168d1683b"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"
live_uuid = subprocess.check_output(
    ["nvidia-smi", "--query-gpu=uuid", "--format=csv,noheader"], text=True
).strip()
assert live_uuid == UUID, live_uuid

ranges = ((0x820800, 0x820A80), (0x820C00, 0x820E00))
targets = {0x840: "FBP6+11", 0xC03000: "FBPA12+13+22+23"}
fd = os.open(f"{DEV}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x824000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        rd = lambda addr: struct.unpack_from("<I", bar, addr)[0]
        result = {"bdf": BDF, "uuid": UUID, "hits": []}
        for start, end in ranges:
            for addr in range(start, end, 4):
                val = rd(addr)
                if val in targets:
                    result["hits"].append({
                        "address": f"0x{addr:08x}",
                        "value": f"0x{val:08x}",
                        "meaning": targets[val],
                        "previous": f"0x{rd(addr - 4):08x}",
                        "next": f"0x{rd(addr + 4):08x}",
                    })
        print(json.dumps(result, indent=2))
finally:
    os.close(fd)
