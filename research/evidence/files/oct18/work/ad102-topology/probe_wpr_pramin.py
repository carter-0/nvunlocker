#!/usr/bin/env python3
import json
import mmap
import os
import struct


RESOURCE = "/sys/bus/pci/devices/0000:00:07.0/resource0"
BAR0_WINDOW = 0x1700
PRAMIN = 0x700000
WPR2_LO = 0x1FA824
WPR2_HI = 0x1FA828


def rd32(mm, offset):
    return struct.unpack_from("<I", mm, offset)[0]


def wr32(mm, offset, value):
    struct.pack_into("<I", mm, offset, value & 0xFFFFFFFF)


fd = os.open(RESOURCE, os.O_RDWR | os.O_SYNC)
mm = mmap.mmap(fd, 0x800000, mmap.MAP_SHARED,
               mmap.PROT_READ | mmap.PROT_WRITE)
try:
    old_window = rd32(mm, BAR0_WINDOW)
    lo = rd32(mm, WPR2_LO)
    hi = rd32(mm, WPR2_HI)
    result = {
        "bar0_window_before": f"0x{old_window:08x}",
        "wpr2_lo": f"0x{lo:08x}",
        "wpr2_hi": f"0x{hi:08x}",
        "wpr_cfg_plm": f"0x{rd32(mm, 0x1FA7CC):08x}",
        "wpr_plm": f"0x{rd32(mm, 0x1FA7C4):08x}",
    }
    start = lo << 12
    end = hi << 12
    result["wpr2_start"] = f"0x{start:x}"
    result["wpr2_end"] = f"0x{end:x}"
    if hi != 0 and start < end:
        wr32(mm, BAR0_WINDOW, start >> 16)
        mm.flush(BAR0_WINDOW & ~0xFFF, 0x1000)
        result["first_64_bytes"] = bytes(mm[PRAMIN:PRAMIN + 64]).hex()
        result["first_16_dwords"] = [
            f"0x{rd32(mm, PRAMIN + i * 4):08x}" for i in range(16)
        ]
    else:
        result["error"] = "WPR2 is not live"
finally:
    wr32(mm, BAR0_WINDOW, old_window)
    mm.flush(BAR0_WINDOW & ~0xFFF, 0x1000)
    mm.close()
    os.close(fd)

print(json.dumps(result, indent=2))
