"""Read one byte from a selected offset of the H100's BAR1 aperture."""

import argparse
import mmap
import os


ap = argparse.ArgumentParser()
ap.add_argument('offset_gib', type=int, choices=(0, 79, 80, 81, 96, 120))
args = ap.parse_args()
bar_path = '/sys/bus/pci/devices/0000:01:00.0/resource2'
offset = args.offset_gib << 30
fd = os.open(bar_path, os.O_RDONLY | os.O_SYNC)
try:
    assert os.stat(bar_path).st_size == 128 << 30
    print(f'BAR1 read offset={args.offset_gib}GiB', flush=True)
    with mmap.mmap(fd, mmap.PAGESIZE, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ, offset=offset) as mapping:
        print(f'value={mapping[0]:#04x}', flush=True)
finally:
    os.close(fd)
