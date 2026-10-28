"""Test reversible PMU level-2 access to FSP channel-4 EMEM cursor."""
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, SIZE, write_fb

TARGET = 0x8f2ae0
NEW = 0x03001000

def rpc(arg):
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', arg],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0: return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

def pmu_read():
    r = subprocess.run([sys.executable, 'pmu_read_probe.py', hex(TARGET)],
                       capture_output=True, text=True, timeout=30)
    if r.returncode:
        raise RuntimeError(r.stdout + r.stderr)
    line = next(x for x in r.stdout.splitlines() if x.startswith('{"address"'))
    return int(json.loads(line)['words'][6], 16)

def table_with_write(saved, value):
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
        struct.pack_into('<I', e, s+12, TARGET)
    e[0x164] = 2
    struct.pack_into('<II', e, 0x170, TARGET, value)
    b[off:off+0x1e0] = e
    return b

p = PmuAccess()
saved = old = None
try:
    heap_query(p)
    assert [p.read_reg(0x8f2c20+i*4) for i in (0,1)] == [0x1000,0x1000]
    assert [p.read_reg(0x8f2ca0+i*4) for i in (0,1)] == [0x1200,0x1200]
    old = pmu_read()
    assert old & 0xff00 == 0x1000, hex(old)
    saved = read_fb(p, SET, SIZE)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    print('before',hex(old),flush=True)
    write_fb(SET, table_with_write(saved, NEW))
    rpc('--vfe-set')
    after = pmu_read()
    print('after-pl2-write',hex(after),flush=True)
finally:
    if saved is not None and old is not None:
        try:
            write_fb(SET, table_with_write(saved, old))
            rpc('--vfe-set')
            print('restored-cursor',hex(pmu_read()),flush=True)
        finally:
            write_fb(SET,saved)
            if p.read_reg(0x10a7b0)==0: rpc('--vfe-set')
    try: heap_query(p)
    finally: p.close()
