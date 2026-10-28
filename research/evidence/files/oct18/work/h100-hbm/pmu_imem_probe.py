"""Read one whitelisted Falcon control register from PMU VFE PL2.

This deliberately leaves IMEMC unchanged and restores the VFE table/status.
"""
import json
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

TARGET = int(sys.argv[1], 0) if len(sys.argv) == 2 else 0x10a180
assert TARGET == 0x10a180, 'SEC2 CPUCTL and IMEMD stalled PMU on this H100; do not repeat'

def rpc(option):
    for attempt in range(4):
        result = subprocess.run([sys.executable, 'pmu_raw_rpc.py', option],
                                capture_output=True, text=True, timeout=15)
        if result.returncode == 0:
            return
        if 'queue moved before submit' not in result.stderr:
            raise RuntimeError(result.stdout + result.stderr)
    raise RuntimeError(result.stdout + result.stderr)

p = PmuAccess()
saved = status_saved = None
try:
    heap_query(p)
    assert p.read_reg(0x10a7b0) == 0
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    entry_off = 0x30 + 9 * 0x1e0
    b = bytearray(saved)
    e = bytearray(b[entry_off:entry_off+0x1e0])
    assert e[0] == 7
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14d:0x152] = bytes(5)
    e[0x15c:] = bytes(0x1e0-0x15c)
    for s in (0x160, 0x1a0):
        e[s] = 1
        e[s+4] = 1
        e[s+8:s+10] = bytes((0, 31))
        struct.pack_into('<I', e, s+12, TARGET)
    b[entry_off:entry_off+0x1e0] = e
    write_fb(SET, b)
    rpc('--vfe-set')
    if p.read_reg(0x10a7b0) != 0:
        raise RuntimeError('PMU fault after IMEMC read')
    rpc('--vfe-status')
    raw = read_fb(p, STATUS+0x30+9*0x30, 0x30)
    print(json.dumps({'target':hex(TARGET), 'value':hex(struct.unpack_from('<I',raw,0x18)[0]),
                      'pmu_error':hex(p.read_reg(0x10a7b0))}),flush=True)
finally:
    if saved is not None:
        write_fb(SET,saved)
        if p.read_reg(0x10a7b0) == 0:
            rpc('--vfe-set')
    if status_saved is not None:
        write_fb(STATUS,status_saved)
    try:
        if p.read_reg(0x10a7b0) == 0:
            heap_query(p)
    finally:
        p.close()
