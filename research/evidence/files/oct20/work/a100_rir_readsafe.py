"""Bounded GA100 RIR read through CMD_READ only; never sends CMD_WRITE.

Restores the fuse-controller address and DEBUGCTRL gate. Pinned to this card.
"""
import json
import mmap
import os
import struct
import time

BDF = "0000:01:00.0"
DEV = f"/sys/bus/pci/devices/{BDF}"
assert open(f"{DEV}/vendor", encoding="ascii").read().strip() == "0x10de"
assert open(f"{DEV}/device", encoding="ascii").read().strip() == "0x20b2"

fd = os.open(f"{DEV}/resource0", os.O_RDWR | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                   prot=mmap.PROT_READ | mmap.PROT_WRITE) as bar:
        def read(address):
            return struct.unpack_from("<I", bar, address)[0]

        def write(address, value):
            struct.pack_into("<I", bar, address, value)

        ctrl_addr, addr_addr, data_addr, debug_addr = (
            0x820000, 0x820004, 0x820008, 0x820060)
        old_ctrl = read(ctrl_addr)
        old_addr = read(addr_addr)
        old_debug = read(debug_addr)
        assert (old_ctrl & 3) == 0 and (old_debug & 2) == 0
        rows = []
        try:
            write(ctrl_addr, 0)  # CMD_IDLE
            write(debug_addr, old_debug | 2)  # RIR read-window select
            if (read(debug_addr) & 2) != 2:
                raise RuntimeError("RIR read gate did not latch")
            for index in range(8):
                write(addr_addr, index)
                write(ctrl_addr, 1)  # CMD_READ, never CMD_WRITE
                deadline = time.monotonic() + 0.1
                while (read(ctrl_addr) & 0x1F0000) != 0x40000:
                    if time.monotonic() > deadline:
                        raise RuntimeError(f"RIR read timeout at row {index}")
                rows.append(read(data_addr))
        finally:
            write(debug_addr, old_debug)
            write(addr_addr, old_addr)
            write(ctrl_addr, 0)
            assert read(debug_addr) == old_debug
            assert (read(ctrl_addr) & 3) == 0
        print(json.dumps({
            "bdf": BDF,
            "old_ctrl": hex(old_ctrl),
            "old_addr": hex(old_addr),
            "old_debug": hex(old_debug),
            "rir_rows": [hex(value) for value in rows],
            "debug_after": hex(read(debug_addr)),
            "ctrl_after": hex(read(ctrl_addr)),
        }, indent=2))
finally:
    os.close(fd)
