"""Test if the known PMU VFE write can operate the PMU BAR0 engine."""
import mmap
import os
import struct
import subprocess
import sys

from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

ADDR, DATA, TIMEOUT, CTRL, ERR = (0x10a7a0, 0x10a7a4, 0x10a7a8, 0x10a7ac, 0x10a7b0)
SCRATCH = 0x148c
MARKER = 0x15924680

def rpc(arg):
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', arg],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0:
            return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)

def make_table(saved, addr, value):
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
saved = ss = None
original_scratch = None
try:
    heap_query(p)
    saved = read_fb(p, SET, SIZE)
    ss = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    assert all(p.read_reg(a) == 0 for a in (ADDR, DATA, TIMEOUT, CTRL, ERR))
    original_scratch = p.read_reg(SCRATCH)
    assert original_scratch == 0
    for access_point in (0, 1):
        print('access-point', access_point, flush=True)
        for a, v in ((DATA, MARKER), (ADDR, SCRATCH | (access_point << 27)),
                     (CTRL, 0x100f2)):
            write_fb(SET, make_table(saved, a, v))
            rpc('--vfe-set')
            rpc('--vfe-status')
            print('step', hex(a), 'readback', hex(p.read_reg(a)),
                  'scratch', hex(p.read_reg(SCRATCH)),
                  'ctrl', hex(p.read_reg(CTRL)), 'err', hex(p.read_reg(ERR)), flush=True)
            if p.read_reg(SCRATCH) != original_scratch or p.read_reg(ERR):
                break
        if p.read_reg(SCRATCH) != original_scratch or p.read_reg(ERR):
            break
finally:
    if saved is not None:
        try:
            if p.read_reg(ERR) == 0:
                for a in (ADDR, DATA):
                    write_fb(SET, make_table(saved, a, 0))
                    rpc('--vfe-set')
                    rpc('--vfe-status')
            write_fb(SET, saved)
            if p.read_reg(ERR) == 0:
                rpc('--vfe-set')
        except Exception as exc:
            print('table restoration failed:', exc, flush=True)
    if ss is not None:
        write_fb(STATUS, ss)
    if original_scratch is not None and p.read_reg(SCRATCH) != original_scratch:
        fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
        bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                        prot=mmap.PROT_READ | mmap.PROT_WRITE)
        struct.pack_into('<I', bar, SCRATCH, original_scratch)
        print('scratch-restored', hex(p.read_reg(SCRATCH)), flush=True)
        bar.close()
        os.close(fd)
    p.close()
