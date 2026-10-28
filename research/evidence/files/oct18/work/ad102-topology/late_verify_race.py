#!/usr/bin/env python3
"""Busy-poll an AD102 Booter ROP marker, then update WPR metadata via PRAMIN."""

import json
import mmap
import os
import struct
import sys
import time


RESOURCE = "/sys/bus/pci/devices/0000:00:07.0/resource0"
BAR0_WINDOW = 0x1700
PRAMIN = 0x700000
TRIGGER = 0x1FA818
WPR_START = int(sys.argv[1], 0) if len(sys.argv) > 1 else 0x5F2800000
LOG = sys.argv[2] if len(sys.argv) > 2 else "/root/ad102-late-verify.jsonl"

REGS = (
    0x1100F4, 0x111388, 0x111668, 0x1180F8,
    0x1F9070, 0x1F9074, 0x1FA814, 0x1FA818,
    0x1FA824, 0x1FA828, 0x8400D0, 0x840100,
)


def rd32(mm, offset):
    return struct.unpack_from("<I", mm, offset)[0]


def wr32(mm, offset, value):
    struct.pack_into("<I", mm, offset, value & 0xFFFFFFFF)


def snapshot(mm, event):
    return {
        "event": event,
        "monotonic_ns": time.monotonic_ns(),
        "regs": {f"0x{x:08x}": f"0x{rd32(mm, x):08x}" for x in REGS},
    }


try:
    os.nice(-20)
except OSError:
    pass

fd = os.open(RESOURCE, os.O_RDWR | os.O_SYNC)
mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
               prot=mmap.PROT_READ | mmap.PROT_WRITE)
log_file = open(LOG, "w", encoding="utf-8", buffering=1)


def emit(record, sync=False):
    log_file.write(json.dumps(record, sort_keys=True) + "\n")
    log_file.flush()
    if sync:
        os.fsync(log_file.fileno())


emit(snapshot(mm, "armed"), sync=True)
deadline = time.monotonic_ns() + 30_000_000_000
triggered = False
trigger_record = None
seen_stage_open = False
seen_stage_close = False

try:
    while time.monotonic_ns() < deadline:
        trigger_value = rd32(mm, TRIGGER)
        is_open = (trigger_value & 0xF0000000) == 0xF0000000
        if not seen_stage_open:
            seen_stage_open = is_open
        elif not seen_stage_close:
            seen_stage_close = not is_open
        elif is_open:
            triggered = True
            trigger_record = snapshot(mm, "trigger")
            trigger_record["trigger_value"] = f"0x{trigger_value:08x}"
            break

    if triggered:
        old_window = rd32(mm, BAR0_WINDOW)
        try:
            wr32(mm, BAR0_WINDOW, (WPR_START >> 16) & 0xFFFFFF)
            base = PRAMIN + (WPR_START & 0xFFFF)
            before = {
                "signature_ptr_lo": f"0x{rd32(mm, base + 0x48):08x}",
                "signature_ptr_hi": f"0x{rd32(mm, base + 0x4C):08x}",
                "verified_lo": f"0x{rd32(mm, base + 0xF8):08x}",
                "verified_hi": f"0x{rd32(mm, base + 0xFC):08x}",
            }
            wr32(mm, base + 0x48, 0)
            wr32(mm, base + 0x4C, 0)
            wr32(mm, base + 0xF8, 0xA0A0A0A0)
            wr32(mm, base + 0xFC, 0xA0A0A0A0)
            after = {
                "signature_ptr_lo": f"0x{rd32(mm, base + 0x48):08x}",
                "signature_ptr_hi": f"0x{rd32(mm, base + 0x4C):08x}",
                "verified_lo": f"0x{rd32(mm, base + 0xF8):08x}",
                "verified_hi": f"0x{rd32(mm, base + 0xFC):08x}",
            }
        finally:
            wr32(mm, BAR0_WINDOW, old_window)
        rec = snapshot(mm, "wpr_write")
        rec["before"] = before
        rec["after"] = after
        emit(trigger_record)
        emit(rec, sync=True)

        last = None
        end = time.monotonic_ns() + 2_000_000_000
        while time.monotonic_ns() < end:
            cur = tuple(rd32(mm, x) for x in REGS)
            if cur != last:
                emit(snapshot(mm, "change"))
                last = cur
    else:
        emit(snapshot(mm, "timeout"), sync=True)
finally:
    log_file.flush()
    os.fsync(log_file.fileno())
    log_file.close()
    mm.close()
    os.close(fd)

