#!/usr/bin/env python3
"""Toggle only the two volatile SM selectors on this exact experimental GPU.

Requires the driver unloaded and FEAT_OVR_PLM already opened by the bootstrap.
Never writes any OTP fuse, firmware, power, clock, or memory configuration.
"""
import json
import mmap
import os
import struct
import sys
from pathlib import Path

mode = sys.argv[1]
if mode not in ('stock', 'unlocked'):
    raise SystemExit('Expected stock or unlocked')
root = Path(__file__).resolve().parent
base = Path('/sys/bus/pci/devices/0000:00:07.0')
for name, value in dict(vendor='0x10de', device='0x2204', subsystem_vendor='0x10de', subsystem_device='0x1454').items():
    if (base / name).read_text().strip() != value:
        raise SystemExit('Refusing unexpected GPU identity')
if Path('/sys/module/nvidia').exists():
    raise SystemExit('Unload NVIDIA driver before changing selectors')
baseline = json.loads((root / 'baseline/registers.json').read_text())['registers']
stock = tuple(int(baseline[n]['value'], 16) for n in ('SS0', 'SS1'))
full = (0x88888888, 8)
target = full if mode == 'unlocked' else stock
fd = os.open(base / 'resource0', os.O_RDWR | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE) as bar:
        def read(off): return struct.unpack_from('<I', bar, off)[0]
        if read(0x823804) != 0xffffffff:
            raise SystemExit('Protected selectors are locked; run the bootstrap first')
        before = (read(0x82381c), read(0x823820))
        if before not in (stock, full):
            raise SystemExit('Unexpected selector state; refusing to guess')
        # Match the demonstrated GA102 ordering: SS1 first, then SS0.
        struct.pack_into('<I', bar, 0x823820, target[1])
        if read(0x823820) != target[1]: raise SystemExit('SS1 write failed')
        struct.pack_into('<I', bar, 0x82381c, target[0])
        after = (read(0x82381c), read(0x823820))
        if after != target: raise SystemExit('Selector readback mismatch')
        print(json.dumps(dict(mode=mode, before=[hex(v) for v in before], after=[hex(v) for v in after], feature_readout_1=hex(read(0x823818)))))
finally:
    os.close(fd)
