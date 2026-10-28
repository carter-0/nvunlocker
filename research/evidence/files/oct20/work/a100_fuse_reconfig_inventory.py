"""Read-only, card-pinned inventory of GA100 fuse reconfiguration words."""

import json
import mmap
import os
import struct
import subprocess

BDF = "0000:01:00.0"
ROOT = f"/sys/bus/pci/devices/{BDF}"
UUID = "GPU-fee1c896-51e9-b8da-033c-891168d1683b"
assert open(f"{ROOT}/vendor").read().strip() == "0x10de"
assert open(f"{ROOT}/device").read().strip() == "0x20b2"
assert subprocess.check_output(
    ["nvidia-smi", "--query-gpu=uuid", "--format=csv,noheader"], text=True
).strip() == UUID

fd = os.open(f"{ROOT}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x821000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        words = {
            f"0x{addr:08x}": f"0x{struct.unpack_from('<I', bar, addr)[0]:08x}"
            for addr in range(0x820800, 0x820c00, 4)
        }
        print(json.dumps({"bdf": BDF, "uuid": UUID, "words": words}, indent=2))
finally:
    os.close(fd)
