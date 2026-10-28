"""Framebuffer access and RPC helpers for the initialized VFE variable."""
import argparse
import mmap
import os
import struct
import subprocess
import sys
import time
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query

SS = 0x7f4c1f000
SET = SS + 0x1a23b0
STATUS = SS + 0x1d9540
SIZE = 0x1de50
SLOT = 75
SCRATCH = 0x148c

def write_fb(phys, data):
    assert phys % 4 == len(data) % 4 == 0
    assert (SET <= phys and phys + len(data) <= SET + SIZE or
            STATUS <= phys and phys + len(data) <= STATUS + 0x3000 or
            phys == SS + 0x206f60 and len(data) == 8)
    fd = os.open('/sys/bus/pci/devices/0000:00:07.0/resource0', os.O_RDWR | os.O_SYNC)
    mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
    v = memoryview(mm).cast('I')
    old = v[0x10fd40//4]
    try:
        for off in range(0, len(data), 4):
            ptr = phys + off
            if off == 0 or ptr % 0x10000 == 0:
                v[0x10fd40//4] = (old & ~0x7fffff) | (ptr >> 16)
                _ = v[0x10fd40//4]
            idx = (0x700000 + (ptr & 0xffff)) // 4
            v[idx] = struct.unpack_from('<I', data, off)[0]
            assert v[idx] == struct.unpack_from('<I', data, off)[0]
    finally:
        v[0x10fd40//4] = old
        v.release(); mm.close(); os.close(fd)

def rpc(mode):
    # Use the matching transport even when a probe was launched elsewhere.
    here = Path(__file__).resolve().parent
    for attempt in range(4):
        r = subprocess.run([sys.executable, str(here / 'pmu_raw_rpc.py'), mode,
                            '--output', str(here / 'pmu-vfe-last-reply.bin')], cwd=here)
        if r.returncode == 75 and attempt < 3:
            # This exit is reserved for a changed queue before any slot write.
            time.sleep(0.02)
            continue
        r.check_returncode()
        return (here / 'pmu-vfe-last-reply.bin').read_bytes()[5]
