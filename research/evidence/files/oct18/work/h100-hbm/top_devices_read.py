"""Read and decode GH100 PTOP DEVICE_INFO2 routing rows without writes."""
import json
import mmap
import os
import struct
from collections import Counter

fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDONLY | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)
try:
    def rd(address):
        return struct.unpack_from('<I', bar, address)[0]

    config = rd(0x224FC)
    rows = (config >> 20) & 0xFFF
    assert 1 <= rows <= 256, hex(config)
    devices = []
    accum = 0
    shift = 0
    for index in range(rows):
        word = rd(0x22800 + 4 * index)
        if shift or word:
            accum |= word << shift
            shift += 32
        if not (word >> 31) and accum:
            devices.append({
                'row': index,
                'type': (accum >> 24) & 0x7F,
                'instance': (accum >> 16) & 0xFF,
                'pri_base': ((accum >> 40) & 0x3FFFF) << 8,
                'engine': (accum >> 62) & 1,
                'raw': hex(accum),
            })
            accum = shift = 0
    print(json.dumps({'config': hex(config), 'rows': rows,
                      'types': dict(Counter(str(d['type']) for d in devices)),
                      'devices': devices}), flush=True)
finally:
    bar.close()
    os.close(fd)
