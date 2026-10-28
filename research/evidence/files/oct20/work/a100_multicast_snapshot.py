"""Read-only snapshot of GA100 HBM IEEE1500 multicast/broadcast windows."""
import json
import mmap
import os
import struct

BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"

offsets = (0x3C90, 0x3C98, 0x3C9C, 0x3CB4, 0x3CB8, 0x3CBC, 0x3CC8)
regions = {
    "active_fbpa0": 0x900000,
    "active_fbpa14": 0x938000,
    "active_fbpa20": 0x950000,
    "multicast_98bc": 0x988000,
    "broadcast_9a": 0x9A0000,
}
fd = os.open(f"{DEV}/resource0", os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        data = {}
        for name, base in regions.items():
            data[name] = {hex(offset): hex(struct.unpack_from("<I", bar, base + offset)[0])
                          for offset in offsets}
        print(json.dumps(data, indent=2))
finally:
    os.close(fd)
