"""Bounded GSP-origin FBP ring-count write/readback, then restore.

No HBM operation is issued. The shell wrapper reloads stock after this.
"""
import ctypes as C
import json
import mmap
import os
import struct

from a100_rm import BDF, Session
from read_dmem import Op, Params

COUNT = 0x120074
INTERRUPT = 0x120058
FBP_STATUS = 0x820D38
REGISTERS = (COUNT, INTERRUPT, FBP_STATUS, 0x930204, 0x934204,
             0x958204, 0x95C204)

session = Session()
fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDONLY | os.O_SYNC)
bar = mmap.mmap(fd, 0xA00000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)

def read(address):
    return struct.unpack_from("<I", bar, address)[0]

def snapshot():
    return {f"0x{address:08x}": f"0x{read(address):08x}"
            for address in REGISTERS}

def gsp_write(value):
    operation = (Op * 1)()
    operation[0].op = 1
    operation[0].offset = COUNT
    operation[0].lo = value
    operation[0].masklo = 0xFFFFFFFF
    status = session.control(0x20800122, Params(
        count=1, ops=C.addressof(operation)))
    return {"rm_status": f"0x{status:08x}",
            "operation_status": f"0x{operation[0].status:02x}"}

before = snapshot()
assert read(COUNT) == 10 and read(INTERRUPT) == 0
assert read(FBP_STATUS) == 0x840
result = {"before": before}
try:
    result["write_12"] = gsp_write(12)
    result["during"] = snapshot()
finally:
    try:
        result["restore_10"] = gsp_write(10)
        result["after"] = snapshot()
    finally:
        print(json.dumps(result, indent=2), flush=True)
        bar.close()
        os.close(fd)
        session.close()
