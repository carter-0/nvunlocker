"""Read/write/restore one ch4 EMEM word using ordered PMU VFE segments."""
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

EC, ED, BASE = 0x8f2ae0, 0x8f2ae4, 0x1000
MARKER = 0x76321509

def rpc(arg):
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', arg],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0: return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

def make_table(saved, steps):
    b = bytearray(saved)
    off = 0x30 + 9 * 0x1e0
    e = bytearray(b[off:off+0x1e0])
    assert e[0] == 7 and 1 <= len(steps) <= 3
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14d:0x152] = bytes(5)
    e[0x15c:] = bytes(0x1e0-0x15c)
    e[0x160] = len(steps)
    for i, (addr, value) in enumerate(steps):
        s = 0x164 + i * 20
        e[s] = 1 if value is None else 2
        e[s+4:s+6] = bytes((0, 31))
        struct.pack_into('<III', e, s+8, addr,
                         0 if value is None else addr,
                         0 if value is None else value)
    e[0x1a0] = 1
    e[0x1a4] = 1
    e[0x1a8:0x1aa] = bytes((0, 31))
    struct.pack_into('<I', e, 0x1ac, 0x148c)
    b[off:off+0x1e0] = e
    return b

p = PmuAccess()
saved = ss = None
old_word = old_cursor = None
def run(steps):
    write_fb(SET, make_table(saved, steps))
    rpc('--vfe-set')
    rpc('--vfe-status')
    st = read_fb(p, STATUS + 0x30 + 9*0x30, 0x30)
    return struct.unpack_from('<I', st, 0x18)[0]

try:
    heap_query(p)
    assert [p.read_reg(0x8f2c20+i*4) for i in (0,1)] == [BASE,BASE]
    assert [p.read_reg(0x8f2ca0+i*4) for i in (0,1)] == [0x1200,0x1200]
    saved = read_fb(p, SET, SIZE)
    ss = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    if '--dump' in sys.argv:
        old_cursor = run([(EC,None)])
        for offset in (0,4,8,12,16,20,24,28,0x200,0x204,0x208,0x20c,0x210):
            value = run([(EC,BASE+offset),(ED,None)])
            print(json.dumps({'offset':hex(offset),'word':hex(value)}),flush=True)
    else:
        old_word = run([(EC,BASE),(ED,None)])
        print(json.dumps({'phase':'before','word':hex(old_word)}),flush=True)
        got = run([(EC,BASE),(ED,MARKER),(ED,None)])
        print(json.dumps({'phase':'after-write','readback':hex(got)}),flush=True)
        assert got == MARKER,hex(got)
finally:
    if saved is not None:
        try:
            if old_word is not None and p.read_reg(0x10a7b0)==0:
                result = run([(EC,BASE),(ED,old_word),(ED,None)])
                print(json.dumps({'phase':'restore','readback':hex(result),
                                  'expected':hex(old_word)}),flush=True)
                assert result == old_word
            if old_cursor is not None and p.read_reg(0x10a7b0)==0:
                run([(EC,old_cursor)])
                print(json.dumps({'phase':'cursor-restored','value':hex(old_cursor)}),flush=True)
        finally:
            write_fb(SET,saved)
            if p.read_reg(0x10a7b0)==0: rpc('--vfe-set')
            if ss is not None: write_fb(STATUS,ss)
    try: heap_query(p)
    finally: p.close()
