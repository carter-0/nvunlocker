"""Check an ordered PMU VFE acquire/release of the HBM PMGR mutex only."""
import json
import mmap
import os
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

TOKEN, RELEASE, OWNER = 0xDF00, 0xDF04, 0xDF4C
p = PmuAccess()
fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)

def rd(addr):
    return struct.unpack_from('<I', bar, addr)[0]

def wr(addr, value):
    struct.pack_into('<I', bar, addr, value)
    return rd(addr)

def rpc(mode):
    for _ in range(4):
        result = subprocess.run([sys.executable, 'pmu_raw_rpc.py', mode, '--no-heap'],
                                capture_output=True, text=True, timeout=10)
        if result.returncode == 0:
            return
        if 'queue moved before submit' not in result.stderr:
            raise RuntimeError(result.stdout + result.stderr)
    raise RuntimeError(result.stdout + result.stderr)

saved = status_saved = None
token = None
try:
    heap_query(p)
    assert rd(OWNER) == 0
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    token = rd(TOKEN) & 255
    assert 0 < token < 255, token
    print(json.dumps({'token': token, 'owner_before': hex(rd(OWNER))}), flush=True)

    data = bytearray(saved)
    off = 0x30 + 9 * 0x1e0
    entry = bytearray(data[off:off+0x1e0])
    assert entry[0] == 7
    struct.pack_into('<ff', entry, 4, 0., 4294967296.)
    entry[0x14d:0x152] = bytes(5)
    entry[0x15c:] = bytes(0x1e0-0x15c)
    entry[0x160] = 3
    for n, value in enumerate((token, None, 0)):
        segment = 0x164 + n * 20
        entry[segment] = 1 if value is None else 2
        entry[segment+4:segment+6] = bytes((0, 31) if value is None else (31, 31))
        struct.pack_into('<III', entry, segment+8, OWNER,
                         0 if value is None else OWNER,
                         0 if value is None else value)
    entry[0x1a0] = 1
    entry[0x1a4] = 1
    entry[0x1a8:0x1aa] = bytes((0, 31))
    struct.pack_into('<I', entry, 0x1ac, 0x148c)
    data[off:off+0x1e0] = entry
    write_fb(SET, data)
    rpc('--vfe-set')
    rpc('--vfe-status')
    status = read_fb(p, STATUS+0x30+9*0x30, 0x30)
    print(json.dumps({'owner_after_vfe': hex(rd(OWNER)),
                      'vfe_status_words': [hex(x) for x in struct.unpack('<12I', status)],
                      'pmu_error': hex(rd(0x10A7B0))}), flush=True)
finally:
    try:
        if saved is not None:
            write_fb(SET, saved)
            if rd(0x10A7B0) == 0:
                try:
                    rpc('--vfe-set')
                except Exception as exc:
                    print(json.dumps({'table_restore_rpc_error': str(exc)[:300]}), flush=True)
        if status_saved is not None:
            write_fb(STATUS, status_saved)
    finally:
        if token is not None and 0 < token < 255:
            if rd(OWNER) & 255 == token:
                wr(OWNER, 0)
            wr(RELEASE, token)
        print(json.dumps({'owner_final': hex(rd(OWNER)),
                          'pmu_error': hex(rd(0x10A7B0))}), flush=True)
        bar.close()
        os.close(fd)
        try:
            heap_query(p)
        finally:
            p.close()
