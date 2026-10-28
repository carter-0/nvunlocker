"""Test PMU PL2 reachability of GH100 PF BAR1 bind control with a same-value write."""

import argparse
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb


LOW, HIGH = 0xB80F60, 0xB80F64
ap = argparse.ArgumentParser()
ap.add_argument('--toggle-without-commit', action='store_true')
ap.add_argument('--high-noop', action='store_true')
args = ap.parse_args()
assert not (args.toggle_without_commit and args.high_noop)


def rpc():
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', '--vfe-set'],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0:
            return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)


def patched(saved, target, value):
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
        struct.pack_into('<I', e, section + 12, target)
    e[0x164] = 2
    struct.pack_into('<II', e, 0x170, target, value)
    b[off:off + 0x1E0] = e
    return b


p = PmuAccess()
saved = status_saved = None
submitted = False
try:
    heap_query(p)
    assert p.read_reg(0x10A7B0) == 0
    low, high = p.read_reg(LOW), p.read_reg(HIGH)
    assert low == 0xDBD30200 and high == 0x13, (hex(low), hex(high))
    assert (low >> 9) & 1 == 1 and (low >> 10) & 3 == 0
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    target = HIGH if args.high_noop else LOW
    requested = high if args.high_noop else low & ~0x200 if args.toggle_without_commit else low
    write_fb(SET, patched(saved, target, requested))
    submitted = True
    rpc()
    print(json.dumps({'before': [hex(low), hex(high)],
                      'requested_low': hex(requested),
                      'target': hex(target),
                      'after': [hex(p.read_reg(LOW)), hex(p.read_reg(HIGH))],
                      'pmu_error': hex(p.read_reg(0x10A7B0))}), flush=True)
finally:
    if saved is not None:
        if p.read_reg(target) != (high if target == HIGH else low) and p.read_reg(0x10A7B0) == 0:
            write_fb(SET, patched(saved, target, high if target == HIGH else low))
            rpc()
        write_fb(SET, saved)
        if submitted and p.read_reg(0x10A7B0) == 0:
            rpc()
    if status_saved is not None:
        write_fb(STATUS, status_saved)
    try:
        print(json.dumps({'restored_bar1': [hex(p.read_reg(LOW)), hex(p.read_reg(HIGH))],
                          'pmu_error': hex(p.read_reg(0x10A7B0))}), flush=True)
        heap_query(p)
    finally:
        p.close()
