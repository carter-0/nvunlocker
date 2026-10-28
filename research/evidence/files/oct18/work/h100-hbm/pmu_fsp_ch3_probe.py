"""Submit an already-staged read-only FSP ch3 query with PMU PL2 writes."""
import mmap
import os
import struct
import subprocess
import sys
import time

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

QH, QT, MH, MT = 0x8f2c18, 0x8f2c1c, 0x8f2c98, 0x8f2c9c
EC, ED = 0x8f2ad8, 0x8f2adc
BASE = 0xc00

def rpc(arg):
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', arg],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0:
            return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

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

def staged_words():
    fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
    bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                    prot=mmap.PROT_READ | mmap.PROT_WRITE)
    def rd(a): return struct.unpack_from('<I', bar, a)[0]
    def wr(a,v): struct.pack_into('<I', bar, a, v)
    old = rd(EC)
    try:
        wr(EC, BASE | (1 << 25))
        assert rd(EC) == BASE | (1 << 25)
        return [rd(ED) for _ in range(3)]
    finally:
        wr(EC, old)
        bar.close()
        os.close(fd)

p = PmuAccess()
saved = None
try:
    heap_query(p)
    assert p.read_reg(0x200bc) == 0xff
    assert [p.read_reg(a) for a in (QH, QT, MH, MT)] == [BASE, BASE, 0, 0]
    words = staged_words()
    assert words == [0xc0000000, 0x1610de7e, 0x13], [hex(w) for w in words]
    saved = read_fb(p, SET, SIZE)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    for addr, value in ((QT, BASE + 8), (QH, BASE)):
        write_fb(SET, table_with_write(saved, addr, value))
        rpc('--vfe-set')
        print('pl2-write', hex(addr), hex(value),
              'queues', [hex(p.read_reg(a)) for a in (QH, QT, MH, MT)], flush=True)
        if addr == QT:
            assert p.read_reg(QT) == BASE + 8
    until = time.monotonic() + 2
    while p.read_reg(MH) == p.read_reg(MT) and time.monotonic() < until:
        time.sleep(.01)
    print('final-queues', [hex(p.read_reg(a)) for a in (QH, QT, MH, MT)],
          'pmu-error', hex(p.read_reg(0x10a7b0)), flush=True)
    if p.read_reg(MH) != p.read_reg(MT):
        print('FSP replied on channel 3', flush=True)
finally:
    if saved is not None:
        write_fb(SET, saved)
        if p.read_reg(0x10a7b0) == 0:
            try: rpc('--vfe-set')
            except Exception as exc: print('restoration RPC failed:', exc, flush=True)
    try: heap_query(p)
    finally: p.close()
