"""Bounded PMU PL2 write probe of the GSP fuse-gate prerequisite register.

The first run uses --value 0 (same as the verified initial value). A value of
1 is a separate, explicit short-lived experiment; it is restored immediately.
"""

import argparse
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb


ap = argparse.ArgumentParser()
ap.add_argument('--value', type=int, choices=(0, 1), default=0)
args = ap.parse_args()
TARGET = 0x82013C
WATCH = (0x820040, TARGET, 0x8200F8, 0x820084, 0x820814, 0x820C14, 0x820D38)


def rpc():
    for _ in range(4):
        r = subprocess.run(
            [sys.executable, 'pmu_raw_rpc.py', '--vfe-set'],
            capture_output=True, text=True, timeout=15,
        )
        if r.returncode == 0:
            return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)


def patched(saved, value):
    b = bytearray(saved)
    off = 0x30 + 9 * 0x1E0
    e = bytearray(b[off:off + 0x1E0])
    assert e[0] == 7
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14D:0x152] = bytes(5)
    e[0x15C:] = bytes(0x1E0 - 0x15C)
    for section in (0x160, 0x1A0):
        e[section] = 1
        e[section + 4] = 1
        e[section + 8:section + 10] = bytes((0, 31))
        struct.pack_into('<I', e, section + 12, TARGET)
    e[0x164] = 2
    struct.pack_into('<II', e, 0x170, TARGET, value)
    b[off:off + 0x1E0] = e
    return b


p = PmuAccess()
saved = status_saved = None
submitted = False
try:
    heap_query(p)
    assert p.read_reg(0x10A7B0) == 0
    before = {hex(a): hex(p.read_reg(a)) for a in WATCH}
    assert before[hex(TARGET)] == '0x0', before
    assert before['0x820040'] == '0x0' and before['0x820084'] == '0x1', before
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    write_fb(SET, patched(saved, args.value))
    submitted = True
    rpc()
    after = {hex(a): hex(p.read_reg(a)) for a in WATCH}
    print(json.dumps({'value': args.value, 'before': before, 'after': after,
                      'pmu_error': hex(p.read_reg(0x10A7B0))}), flush=True)
finally:
    if saved is not None:
        if p.read_reg(TARGET) != 0 and p.read_reg(0x10A7B0) == 0:
            write_fb(SET, patched(saved, 0))
            rpc()
        write_fb(SET, saved)
        if submitted and p.read_reg(0x10A7B0) == 0:
            rpc()
    if status_saved is not None:
        write_fb(STATUS, status_saved)
    print(json.dumps({'restored': {hex(a): hex(p.read_reg(a)) for a in WATCH},
                      'pmu_error': hex(p.read_reg(0x10A7B0))}), flush=True)
    try:
        heap_query(p)
    finally:
        p.close()
