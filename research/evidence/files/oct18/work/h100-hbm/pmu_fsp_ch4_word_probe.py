"""Reversibly test PMU PL2 read/write of one FSP channel-4 EMEM word."""
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, SIZE, write_fb

EC, ED = 0x8f2ae0, 0x8f2ae4
BASE = 0x1000
MARKER = 0x76321509

def rpc(arg):
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', arg],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0: return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

def pmu_read(addr):
    r = subprocess.run([sys.executable, 'pmu_read_probe.py', hex(addr)],
                       capture_output=True, text=True, timeout=30)
    if r.returncode: raise RuntimeError(r.stdout + r.stderr)
    line = next(x for x in r.stdout.splitlines() if x.startswith('{"address"'))
    return int(json.loads(line)['words'][6], 16)

def table_with_write(saved, addr, value):
    b = bytearray(saved)
    off = 0x30 + 9 * 0x1e0
    e = bytearray(b[off:off+0x1e0])
    assert e[0] == 7
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14d:0x152] = bytes(5)
    e[0x15c:] = bytes(0x1e0-0x15c)
    for s in (0x160, 0x1a0):
        e[s] = 1
        e[s+4] = 1
        e[s+8:s+10] = bytes((0, 31))
        struct.pack_into('<I', e, s+12, addr)
    e[0x164] = 2
    struct.pack_into('<II', e, 0x170, addr, value)
    b[off:off+0x1e0] = e
    return b

p = PmuAccess()
saved = old_cursor = old_word = None
try:
    heap_query(p)
    assert [p.read_reg(0x8f2c20+i*4) for i in (0,1)] == [BASE,BASE]
    assert [p.read_reg(0x8f2ca0+i*4) for i in (0,1)] == [0x1200,0x1200]
    old_cursor = pmu_read(EC)
    assert old_cursor & 0xff00 == BASE, hex(old_cursor)
    saved = read_fb(p, SET, SIZE)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    write_fb(SET, table_with_write(saved, EC, BASE))
    rpc('--vfe-set')
    old_word = pmu_read(ED)
    print('original-word',hex(old_word),'cursor',hex(pmu_read(EC)),flush=True)
    write_fb(SET, table_with_write(saved, ED, MARKER))
    rpc('--vfe-set')
    got = pmu_read(ED)
    print('after-pl2-write',hex(got),'cursor',hex(pmu_read(EC)),flush=True)
    assert got == MARKER, hex(got)
finally:
    if saved is not None:
        try:
            if old_word is not None:
                write_fb(SET, table_with_write(saved, ED, old_word))
                rpc('--vfe-set')
                print('restored-word',hex(pmu_read(ED)),flush=True)
            if old_cursor is not None:
                write_fb(SET, table_with_write(saved, EC, old_cursor))
                rpc('--vfe-set')
                print('restored-cursor',hex(pmu_read(EC)),flush=True)
        finally:
            write_fb(SET,saved)
            if p.read_reg(0x10a7b0)==0: rpc('--vfe-set')
    try: heap_query(p)
    finally: p.close()
