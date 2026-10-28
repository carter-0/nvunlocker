"""Bounded GSP-origin write to the RIR read gate, then restore; no fuse command."""
import ctypes as C
import json
import mmap
import os
import struct

from a100_rm import BDF, Session
from read_dmem import Op, Params

GATE = 0x820060
FUSECTRL = 0x820000
FBP_STATUS = 0x820D38
session = Session()
fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDONLY | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)

def read(address):
    return struct.unpack_from("<I", bar, address)[0]

def write_gate(value):
    operation = (Op * 1)()
    operation[0].op = 1
    operation[0].offset = GATE
    operation[0].lo = value
    operation[0].masklo = 0xFFFFFFFF
    status = session.control(0x20800122, Params(
        count=1, ops=C.addressof(operation)))
    return {"rm_status": f"0x{status:08x}",
            "operation_status": f"0x{operation[0].status:02x}"}

before = {"gate": read(GATE), "fusectrl": read(FUSECTRL),
          "fbp_status": read(FBP_STATUS)}
assert before["gate"] == 0 and before["fbp_status"] == 0x840, before
result = {"before": before}
try:
    result["open_read_gate"] = write_gate(2)
    result["during"] = {"gate": read(GATE), "fusectrl": read(FUSECTRL),
                        "fbp_status": read(FBP_STATUS)}
finally:
    try:
        result["restore"] = write_gate(before["gate"])
        result["after"] = {"gate": read(GATE), "fusectrl": read(FUSECTRL),
                           "fbp_status": read(FBP_STATUS)}
    finally:
        print(json.dumps(result, indent=2), flush=True)
        bar.close()
        os.close(fd)
        session.close()
