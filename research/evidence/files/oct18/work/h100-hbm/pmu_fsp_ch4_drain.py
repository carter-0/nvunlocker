"""Acknowledge one verified pending FSP channel-4 reply via PMU PL2."""
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

MT = 0x8f2ca4
QH, QT, MH = 0x8f2c20, 0x8f2c24, 0x8f2ca0
BASE, MSG = 0x1000, 0x1200

def rpc():
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', '--vfe-set', '--no-heap'],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0:
            return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

def one_write(saved, value):
    b = bytearray(saved)
    off = 0x30 + 9 * 0x1e0
    e = bytearray(b[off:off+0x1e0])
    assert e[0] == 7
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14d:0x152] = bytes(5)
    e[0x15c:] = bytes(0x1e0-0x15c)
    e[0x160] = 1
    e[0x164] = 2
    e[0x168:0x16a] = bytes((0, 31))
    struct.pack_into('<III', e, 0x16c, MT, MT, value)
    e[0x1a0] = 1
    e[0x1a4] = 1
    e[0x1a8:0x1aa] = bytes((0, 31))
    struct.pack_into('<I', e, 0x1ac, 0x148c)
    b[off:off+0x1e0] = e
    return b

p = PmuAccess()
saved = status_saved = None
submitted = False
try:
    heap_query(p)
    state = [p.read_reg(a) for a in (QH, QT, MH, MT)]
    assert state in ([BASE, BASE, MSG, MSG+16],
                     [BASE, BASE, MSG, MSG+20]), state
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    write_fb(SET, one_write(saved, MSG))
    submitted = True
    rpc()
    print('after-ack', [hex(p.read_reg(a)) for a in (QH, QT, MH, MT)],
          'pmu-error', hex(p.read_reg(0x10a7b0)), flush=True)
    assert p.read_reg(MT) == MSG
finally:
    if saved is not None:
        write_fb(SET, saved)
        if submitted and p.read_reg(0x10a7b0) == 0:
            rpc()
    if status_saved is not None:
        write_fb(STATUS, status_saved)
    try:
        heap_query(p)
    finally:
        p.close()
