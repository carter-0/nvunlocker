#!/usr/bin/env python3
"""Read a small explicit AD102 BAR0 register set without hardware writes."""

import json
import mmap
import os
import struct
import time
from pathlib import Path

base = Path('/sys/bus/pci/devices/0000:00:07.0')
expected = {
    'vendor': '0x10de',
    'device': '0x2684',
    'subsystem_vendor': '0x196e',
    'subsystem_device': '0x13b3',
}
actual = {name: (base / name).read_text().strip() for name in expected}
if actual != expected:
    raise SystemExit(f'Refusing unexpected PCI identity: {actual!r}')

registers = {
    'FUSE_EN_SW_OVERRIDE': 0x00820040,
    'FUSE_FEAT_OVR_DIS': 0x008203F0,
    'FEAT_OVR_PLM': 0x00823804,
    'FEATURE_READOUT_1': 0x00823818,
    'SS0': 0x0082381C,
    'SS1': 0x00823820,
}

result = {
    'time_unix': time.time(),
    'bdf': base.name,
    'identity': actual,
    'hardware_writes': 0,
}
fd = os.open(base / 'resource0', os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x01000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        result['registers'] = {
            name: {
                'offset': f'0x{offset:08x}',
                'value': f'0x{struct.unpack_from("<I", bar, offset)[0]:08x}',
            }
            for name, offset in registers.items()
        }
finally:
    os.close(fd)

print(json.dumps(result, indent=2, sort_keys=True))
