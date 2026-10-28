"""One bounded IEEE 1500 DEVICE_ID read on an active A100 FBPA.

This selects the read-only JEDEC opcode 0x0e, reads 82 output bits, and
restores the bridge registers and PMGR mutex. It never requests a repair,
training, mode-register, fuse, or OTP command.
"""
import argparse
import ctypes as C
import json
import mmap
import os
import struct
import time

from a100_rm import BDF, Session
from read_dmem import Op, Params

parser = argparse.ArgumentParser()
parser.add_argument("--fbpa", type=int, default=14)
parser.add_argument("--channel", type=int, default=0)
args = parser.parse_args()
assert args.fbpa in tuple(range(0, 12)) + tuple(range(14, 22))
assert 0 <= args.channel <= 7

session = Session()
fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                prot=mmap.PROT_READ | mmap.PROT_WRITE)
base = 0x900000 + args.fbpa * 0x4000

def read(address):
    return struct.unpack_from("<I", bar, address)[0]

def write(address, value):
    struct.pack_into("<I", bar, address, value)

def execute(items):
    operations = (Op * len(items))()
    for operation, (offset, value) in zip(operations, items):
        assert offset in (0x3C9C, 0x3CB4, 0x3CB8, 0x3CBC, 0x3CC0, 0x3CC4, 0x3CC8)
        operation.offset = base + offset
        if value is not None:
            assert offset in (0x3C9C, 0x3CB4, 0x3CB8)
            operation.op = 1
            operation.lo = value
            operation.masklo = 0xFFFFFFFF
    status = session.control(0x20800122,
                             Params(count=len(operations), ops=C.addressof(operations)))
    if status or any(operation.status for operation in operations):
        raise RuntimeError((status, [operation.status for operation in operations]))
    return [operation.lo for operation in operations]

saved = {offset: read(base + offset) for offset in (0x3C9C, 0x3CB4, 0x3CB8)}
assert saved[0x3CB4] == 0xF and saved[0x3CB8] == 8, saved
assert read(0x820C14) & (1 << args.fbpa) == 0
deadline = time.monotonic() + 2.0
while read(base + 0x3CC8) != 0:
    if time.monotonic() > deadline:
        raise TimeoutError("HBM bridge status stayed nonzero before mutex")
    time.sleep(0.005)

token = None
locked = False
try:
    token = read(0xDF00) & 0xFF
    assert 0 < token < 255, token
    deadline = time.monotonic() + 0.5
    while True:
        write(0xDF4C, token)
        if read(0xDF4C) & 0xFF == token:
            locked = True
            break
        if time.monotonic() > deadline:
            raise TimeoutError("PMGR HBM mutex busy")

    if read(base + 0x3CC8) != 0:
        raise RuntimeError("HBM bridge became busy after mutex acquisition")

    before = {hex(offset): hex(read(base + offset))
              for offset in (0x3C9C, 0x3CB4, 0x3CB8, 0x3CBC, 0x3CC0, 0x3CC4, 0x3CC8)}
    execute([(0x3C9C, 0x11), (0x3C9C, None)])
    assert read(base + 0x3C9C) == 0x11
    opcode = (args.channel << 8) | 0x0E
    output = execute([
        (0x3CB4, opcode), (0x3CB8, 82),
        (0x3CB4, None), (0x3CB8, None), (0x3CC8, None),
        (0x3CBC, None), (0x3CBC, None), (0x3CBC, None),
        (0x3CC0, None), (0x3CC4, None),
    ])
    print(json.dumps({"fbpa": args.fbpa, "channel": args.channel,
                      "opcode": hex(opcode), "before": before,
                      "output": [hex(value) for value in output],
                      "after": {hex(offset): hex(read(base + offset))
                                for offset in (0x3C9C, 0x3CB4, 0x3CB8,
                                               0x3CBC, 0x3CC0, 0x3CC4, 0x3CC8)}},
                     indent=2), flush=True)
finally:
    try:
        if locked:
            execute([(0x3CB4, saved[0x3CB4]), (0x3CB8, saved[0x3CB8]),
                     (0x3C9C, saved[0x3C9C])])
            assert all(read(base + offset) == value for offset, value in saved.items())
    finally:
        if locked:
            assert read(0xDF4C) & 0xFF == token
            write(0xDF4C, 0)
        if token is not None and 0 < token < 255:
            write(0xDF04, token)
        bar.close()
        os.close(fd)
        session.close()
