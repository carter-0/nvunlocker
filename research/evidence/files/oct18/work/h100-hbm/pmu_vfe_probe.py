"""One unreferenced legacy fuse variable, with a PBUS scratch-only descriptor."""
import argparse
import mmap
import os
import struct
import subprocess
import sys
import time
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query

SS = 0x13daaae000
SET = SS + 0x1a23b0
STATUS = SS + 0x1d9540
SIZE = 0x1de50
SLOT = 19
SCRATCH = 0x148c

def write_fb(phys, data):
    assert phys % 4 == len(data) % 4 == 0
    assert (SET <= phys and phys + len(data) <= SET + SIZE or
            STATUS <= phys and phys + len(data) <= STATUS + 0x3000 or
            phys == SS + 0x206f60 and len(data) == 8)
    fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
    mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
    v = memoryview(mm).cast('I')
    old = v[0x10fd40//4]
    try:
        for off in range(0, len(data), 4):
            ptr = phys + off
            if off == 0 or ptr % 0x10000 == 0:
                v[0x10fd40//4] = (old & ~0x7fffff) | (ptr >> 16)
                _ = v[0x10fd40//4]
            idx = (0x700000 + (ptr & 0xffff)) // 4
            v[idx] = struct.unpack_from('<I', data, off)[0]
            assert v[idx] == struct.unpack_from('<I', data, off)[0]
    finally:
        v[0x10fd40//4] = old
        v.release(); mm.close(); os.close(fd)

def rpc(mode):
    r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', mode, '--output', 'pmu-vfe-last-reply.bin'], check=True)
    return Path('pmu-vfe-last-reply.bin').read_bytes()[5]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--indexed', action='store_true')
    ap.add_argument('--clone', action='store_true', help='add an existing supported variable type as a control')
    ap.add_argument('--existing', action='store_true', help='use unreferenced variable zero, preserving group membership')
    ap.add_argument('--range-only', action='store_true', help='control: only change unused variable zero upper clamp')
    args = ap.parse_args()
    assert not args.range_only or args.existing
    slot = 0 if args.existing else SLOT
    p = PmuAccess()
    original = status_original = original_scratch = None
    submitted = False
    try:
        heap_query(p)
        original = read_fb(p, SET, SIZE)
        status_original = read_fb(p, STATUS, 0x3000)
        assert original[:12] == bytes.fromhex('02ff190013000000ffff0700')
        assert struct.unpack_from('<I', original, 8)[0] == 0x7ffff and not any(original[12:40])
        offset = 0x30 + slot * 0x1e0
        if args.existing:
            assert original[offset] == 13
            assert int.from_bytes(original[offset+0xc:offset+0x2c], 'little') == 1
            assert not any(original[offset+0x2c:offset+0x12c])
        else:
            assert not any(original[offset:offset+0x1e0])
        original_scratch = p.read_reg(SCRATCH)
        print('scratch-before', hex(original_scratch), 'indexed', args.indexed, flush=True)
        modified = bytearray(original)
        entry = bytearray(original[0x30:0x30+0x1e0])
        entry[0] = 7
        entry[0xc:0x130] = bytes(0x124)
        struct.pack_into('<I', entry, 0xc + (slot//32)*4, 1 << (slot%32))
        struct.pack_into('<ff', entry, 4, 0., 4294967296.)
        entry[0x14d:0x152] = bytes(5)
        entry[0x15c:] = bytes(0x1e0-0x15c)
        for off in (0x160, 0x1a0):
            entry[off] = 1  # one segment
            entry[off+4] = 1  # REG type
            entry[off+8:off+10] = bytes([0, 31])
            struct.pack_into('<I', entry, off+12, SCRATCH)
        if args.indexed:
            entry[0x164] = 2
            struct.pack_into('<II', entry, 0x170, SCRATCH, 0x50905123)
        if args.clone:
            entry = bytearray(original[0x30:0x30+0x1e0])
            entry[0xc:0x130] = bytes(0x124)
            struct.pack_into('<I', entry, 0xc + (slot//32)*4, 1 << (slot%32))
        if args.range_only:
            entry = bytearray(original[0x30:0x30+0x1e0])
            struct.pack_into('<f', entry, 8, 128.)
        modified[offset:offset+0x1e0] = entry
        if not args.existing:
            struct.pack_into('<I', modified, 4, SLOT+1)
            raise RuntimeError('Only existing unused variable zero is allowed on H100')
        Path('pmu-vfe-set-before.bin').write_bytes(original)
        Path('pmu-vfe-set-test.bin').write_bytes(modified)
        write_fb(SET, modified)
        submitted = True
        code = rpc('--vfe-set')
        print('SET-status', hex(code), 'scratch', hex(p.read_reg(SCRATCH)), flush=True)
        if code == 0:
            status = bytearray(status_original)
            if not args.existing:
                struct.pack_into('<I', status, 4, SLOT+1)
                raise RuntimeError('Only existing unused variable zero is allowed on H100')
            write_fb(STATUS, status)
            code = rpc('--vfe-status')
            time.sleep(.1)
            got = read_fb(p, STATUS+0x30+slot*0x30, 0x30)
            print('new-variable-status', hex(code), got.hex(), 'scratch', hex(p.read_reg(SCRATCH)), flush=True)
        print('selectors', hex(p.read_reg(0x82381c)), hex(p.read_reg(0x823820)), flush=True)
    finally:
        # Restore original table and submit it; a reboot removes any newly
        # instantiated object if this firmware retains objects outside the mask.
        if original is not None:
            write_fb(SET, original)
        if submitted:
            try:
                print('restore-SET-status', hex(rpc('--vfe-set')), flush=True)
            except Exception as exc:
                print('restore command failed; table bytes restored:', str(exc), flush=True)
        if status_original is not None:
            write_fb(STATUS, status_original)
        if args.indexed and original_scratch is not None:
            fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
            mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
            struct.pack_into('<I', mm, SCRATCH, original_scratch)
            mm.close(); os.close(fd)
            print('scratch-restored', hex(p.read_reg(SCRATCH)), flush=True)
        heap_query(p)
        p.close()

if __name__ == '__main__':
    main()
