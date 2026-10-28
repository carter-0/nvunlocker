"""One GSP-issued FBP ring enumeration; restore command selector.

This sends ring CMD=3, BC_GRP=FBP (0x83), or no-tag FBP (0x283) once.
A separate shell wrapper restores the stock driver and PCI function.
"""
import ctypes as C
import argparse
import json
import mmap
import os
import struct
import time

from a100_rm import BDF, Session
from read_dmem import Op, Params

parser = argparse.ArgumentParser()
parser.add_argument("--no-tag", action="store_true")
args = parser.parse_args()

RING_COMMAND = 0x12004C
RING_START_RESULTS = 0x120050
RING_INTERRUPT = 0x120058
RING_FBP_COUNT = 0x120074
FBP_STATUS = 0x820D38
FBPA12_CFG1 = 0x930204
REGISTERS = (RING_COMMAND, RING_START_RESULTS, RING_INTERRUPT,
             RING_FBP_COUNT, FBP_STATUS, FBPA12_CFG1)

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
    operation[0].offset = RING_COMMAND
    operation[0].lo = value
    operation[0].masklo = 0xFFFFFFFF
    status = session.control(0x20800122, Params(
        count=1, ops=C.addressof(operation)))
    return {"rm_status": f"0x{status:08x}",
            "operation_status": f"0x{operation[0].status:02x}"}

before = snapshot()
assert read(RING_COMMAND) == 0 and read(RING_INTERRUPT) == 0, before
assert read(RING_FBP_COUNT) == 10 and read(FBP_STATUS) == 0x840, before
result = {"before": before}
try:
    result["enumerate_fbp_no_tag" if args.no_tag else "enumerate_fbp"] = gsp_write(
        0x283 if args.no_tag else 0x83)
    result["immediate"] = snapshot()
    time.sleep(0.05)
    result["after_50ms"] = snapshot()
finally:
    try:
        result["restore_selector"] = gsp_write(0)
        result["after_restore"] = snapshot()
    finally:
        print(json.dumps(result, indent=2), flush=True)
        bar.close()
        os.close(fd)
        session.close()
