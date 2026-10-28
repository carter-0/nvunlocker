"""Probe one active FBPA IEEE 1500 control write without any HBM opcode.

The PMGR HBM mutex is acquired, bridge status must be idle, and all saved
registers are restored. No INSTR, MODE, DATA, STATUS, repair, OTP or training
command is written.
"""
import ctypes as C
import json
import mmap
import os
import struct
import time

from a100_rm import BDF, Session
from read_dmem import Op, Params

BASE = 0x900000  # active FBPA0
CONTROL = BASE + 0x3C9C
INSTR = BASE + 0x3CB4
MODE = BASE + 0x3CB8
DATA = BASE + 0x3CBC
SHADOW_WIR = BASE + 0x3CC0
SHADOW_WDR = BASE + 0x3CC4
STATUS = BASE + 0x3CC8
REGS = (CONTROL, INSTR, MODE, DATA, SHADOW_WIR, SHADOW_WDR, STATUS)

session = Session()
fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                prot=mmap.PROT_READ | mmap.PROT_WRITE)

def read(address):
    return struct.unpack_from("<I", bar, address)[0]

def write(address, value):
    struct.pack_into("<I", bar, address, value)

def gsp_control(value):
    operation = (Op * 1)()
    operation[0].op = 1
    operation[0].offset = CONTROL
    operation[0].lo = value
    operation[0].masklo = 0xFFFFFFFF
    result = session.control(0x20800122, Params(
        count=1, ops=C.addressof(operation)))
    return {"rm_status": f"0x{result:08x}",
            "op_status": f"0x{operation[0].status:02x}"}

def snapshot():
    return {f"0x{address:08x}": f"0x{read(address):08x}"
            for address in REGS}

saved = snapshot()
assert read(CONTROL) == 0x13 and read(INSTR) == 0xF and read(MODE) == 8
assert read(0x820C14) & 1 == 0  # FBPA0 enabled
deadline = time.monotonic() + 2.0
while read(STATUS) != 0:
    if time.monotonic() > deadline:
        raise TimeoutError("active bridge status did not become idle")
    time.sleep(0.005)

token = None
locked = False
result = {"before": snapshot()}
try:
    token = read(0xDF00) & 0xFF
    assert 0 < token < 255
    deadline = time.monotonic() + 0.5
    while True:
        write(0xDF4C, token)
        if read(0xDF4C) & 0xFF == token:
            locked = True
            break
        if time.monotonic() > deadline:
            raise TimeoutError("PMGR HBM mutex busy")
    assert read(STATUS) == 0, "bridge became busy after mutex"
    result["write_0x10"] = gsp_control(0x10)
    result["immediate"] = snapshot()
    time.sleep(0.02)
    result["after_20ms"] = snapshot()
finally:
    try:
        if locked:
            result["restore_0x13"] = gsp_control(0x13)
            result["after_restore"] = snapshot()
    finally:
        if locked:
            write(0xDF4C, 0)
        if token is not None and 0 < token < 255:
            write(0xDF04, token)
        print(json.dumps(result, indent=2), flush=True)
        bar.close()
        os.close(fd)
        session.close()
