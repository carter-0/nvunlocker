#!/usr/bin/env python3
"""Change only the two volatile performance words on the recorded AD102.

Requires the normal NVIDIA driver to be unloaded and the existing access mask
already open. This tool neither opens that mask nor changes firmware or OTP.
The signed-firmware address audit is in work/firmware-config-audit/REPORT.md.
"""
import ctypes
import json
import mmap
import os
import sys
from pathlib import Path

BASE = Path('/sys/bus/pci/devices/0000:01:00.0')
IDENTITY = dict(vendor='0x10de', device='0x26b5',
                subsystem_vendor='0x10de', subsystem_device='0x169d')
STOCK = (0x40803088, 0x00000007)
MODES = {'stock': STOCK, 'ss1': (STOCK[0], 8),
         'ss0': (0x88888888, STOCK[1]), 'both': (0x88888888, 8)}
OFFSETS = (0x82381c, 0x823820)


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in MODES:
        raise SystemExit('Expected stock, ss1, ss0, or both')
    actual = {k: (BASE / k).read_text().strip() for k in IDENTITY}
    if actual != IDENTITY:
        raise SystemExit(f'Unexpected physical GPU: {actual!r}')
    if Path('/sys/module/nvidia').exists():
        raise SystemExit('NVIDIA driver must be unloaded')
    fd = os.open(BASE / 'resource0', os.O_RDWR | os.O_SYNC)
    try:
        with mmap.mmap(fd, 0x824000, flags=mmap.MAP_SHARED,
                       prot=mmap.PROT_READ | mmap.PROT_WRITE) as bar:
            # Typed, naturally aligned volatile-aperture accesses; no byte copy.
            def read(offset):
                return ctypes.c_uint32.from_buffer(bar, offset).value

            before = tuple(read(offset) for offset in OFFSETS)
            target = MODES[sys.argv[1]]
            if before != target and read(0x823804) != 0xffffffff:
                raise SystemExit('Existing access mask is not open; refusing')
            if sys.argv[1] != 'stock' and before not in [*MODES.values(), (0x40903099, 7)]:
                raise SystemExit(f'Unexpected selector preimage: {before!r}')
            changed = []
            for index in (1, 0):
                if before[index] == target[index]:
                    continue
                ctypes.c_uint32.from_buffer(bar, OFFSETS[index]).value = target[index]
                if read(OFFSETS[index]) != target[index]:
                    raise SystemExit(f'Readback failed for word {index}')
                changed.append(hex(OFFSETS[index]))
            after = tuple(read(offset) for offset in OFFSETS)
            if after != target:
                raise SystemExit('Final selector readback mismatch')
            print(json.dumps(dict(mode=sys.argv[1], identity=actual,
                  before=[hex(x) for x in before], after=[hex(x) for x in after],
                  changed_addresses=changed, access_mask=hex(read(0x823804)),
                  feature_readout_1=hex(read(0x823818)))))
    finally:
        os.close(fd)


if __name__ == '__main__':
    main()
