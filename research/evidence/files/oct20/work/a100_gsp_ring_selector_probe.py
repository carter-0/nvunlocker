"""Bounded GSP write of ring selector bits with CMD=NO_CMD, then restore.

This tests whether GSP RM can reach the ringmaster command register. It
never sends a ring enumeration/start/reset command.
"""
import ctypes as C
import json
import mmap
import os
import struct

from a100_rm import BDF, Session
from read_dmem import Op, Params

RING_COMMAND = 0x12004C
RING_INTERRUPT = 0x120058
RING_FBP_COUNT = 0x120074

session = Session()
fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDONLY | os.O_SYNC)
bar = mmap.mmap(fd, 0x200000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)

def read(address):
    return struct.unpack_from("<I", bar, address)[0]

def gsp_write(value):
    operation = (Op * 1)()
    operation[0].op = 1
    operation[0].offset = RING_COMMAND
    operation[0].lo = value
    operation[0].masklo = 0xFFFFFFFF
    status = session.control(0x20800122, Params(
        count=1, ops=C.addressof(operation)))
    return {"rm_status": f"0x{status:08x}",
            "operation_status": f"0x{operation[0].status:02x}"}

before = {"command": read(RING_COMMAND), "interrupt": read(RING_INTERRUPT),
          "fbp_count": read(RING_FBP_COUNT)}
assert before["command"] == 0 and before["interrupt"] == 0, before
result = {"before": before}
try:
    result["write_selector"] = gsp_write(0x80)  # FBP group, CMD=0 NO_CMD
    result["during"] = {"command": read(RING_COMMAND),
                        "interrupt": read(RING_INTERRUPT),
                        "fbp_count": read(RING_FBP_COUNT)}
finally:
    result["restore"] = gsp_write(before["command"])
    result["after"] = {"command": read(RING_COMMAND),
                       "interrupt": read(RING_INTERRUPT),
                       "fbp_count": read(RING_FBP_COUNT)}
    print(json.dumps(result, indent=2), flush=True)
    bar.close()
    os.close(fd)
    session.close()
