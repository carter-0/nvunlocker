"""Ordered PMU VFE HBM-mutex window; --manual tests only a reversible mode bit."""
import argparse
import json
import mmap
import os
import struct
import subprocess
import sys

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, write_fb

ap = argparse.ArgumentParser()
ap.add_argument('--manual', action='store_true')
ap.add_argument('--instruction', action='store_true')
ap.add_argument('--device-id', action='store_true')
ap.add_argument('--device-id-control', action='store_true')
ap.add_argument('--extended-control', action='store_true')
ap.add_argument('--device-id-words', action='store_true')
ap.add_argument('--device-id-fourth', action='store_true')
ap.add_argument('--chain-length', action='store_true')
ap.add_argument('--chain-id-fourth', action='store_true')
ap.add_argument('--chain-tail', action='store_true')
ap.add_argument('--temperature-words', action='store_true')
ap.add_argument('--fbpa', type=int, default=0)
args = ap.parse_args()
assert sum((args.manual, args.instruction, args.device_id, args.device_id_control,
            args.extended_control, args.device_id_words, args.device_id_fourth,
            args.chain_length, args.chain_id_fourth, args.chain_tail, args.temperature_words)) <= 1
assert 0 <= args.fbpa < 24 and args.fbpa not in (12, 13, 22, 23)

TOKEN, RELEASE, OWNER = 0xDF00, 0xDF04, 0xDF4C
BASE = 0x900000 + args.fbpa * 0x4000
CFG, INSTR, LENGTH, DATA = (BASE + x for x in (0x3C9C, 0x3CB4, 0x3CB8, 0x3CBC))
OLD, MANUAL = 0x80000017, 0x80000011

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

def set_slot(data, slot, steps):
    off = 0x30 + slot * 0x1e0
    entry = bytearray(data[off:off+0x1e0])
    assert entry[0] == 7 and 1 <= len(steps) <= 3
    struct.pack_into('<ff', entry, 4, 0., 4294967296.)
    entry[0x14d:0x152] = bytes(5)
    entry[0x15c:] = bytes(0x1e0-0x15c)
    entry[0x160] = len(steps)
    for n, step in enumerate(steps):
        addr, value, *bit_range = step
        segment = 0x164 + n * 20
        entry[segment] = 1 if value is None else 2
        entry[segment+4:segment+6] = bytes(bit_range if bit_range else ((0, 31) if value is None else (31, 31)))
        struct.pack_into('<III', entry, segment+8, addr,
                         0 if value is None else addr,
                         0 if value is None else value)
    entry[0x1a0] = 1
    entry[0x1a4] = 1
    entry[0x1a8:0x1aa] = bytes((0, 31))
    struct.pack_into('<I', entry, 0x1ac, 0x148c)
    data[off:off+0x1e0] = entry

saved = status_saved = None
token = None
try:
    heap_query(p)
    assert (rd(OWNER), rd(CFG), rd(INSTR), rd(LENGTH)) == (0, OLD, 15, 8)
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    token = rd(TOKEN) & 255
    assert 0 < token < 255, token
    target, original, replacement = (CFG, OLD, MANUAL) if args.manual else (INSTR, 15, 14)
    print(json.dumps({'token': token, 'fbpa': args.fbpa, 'base': hex(BASE), 'manual': args.manual,
                      'instruction': args.instruction,
                      'device_id': args.device_id,
                      'device_id_control': args.device_id_control,
                      'extended_control': args.extended_control,
                      'device_id_words': args.device_id_words,
                      'device_id_fourth': args.device_id_fourth,
                      'chain_length': args.chain_length,
                      'chain_id_fourth': args.chain_id_fourth,
                      'chain_tail': args.chain_tail,
                      'temperature_words': args.temperature_words,
                      'before': [hex(rd(x)) for x in (OWNER, CFG, INSTR, LENGTH)]}), flush=True)

    data = bytearray(saved)
    if args.extended_control or args.device_id_words or args.device_id_fourth or args.chain_length or args.chain_id_fourth or args.chain_tail or args.temperature_words:
        if args.chain_tail:
            set_slot(data, 3, ((OWNER, token), (INSTR, 14)))
            set_slot(data, 4, ((LENGTH, 164), (DATA, None, 31, 31), (DATA, None, 31, 31)))
            for slot in (5, 7, 9, 11):
                set_slot(data, slot, ((DATA, None),))
            set_slot(data, 14, ((INSTR, 15), (LENGTH, 8), (OWNER, 0)))
        elif args.extended_control:
            set_slot(data, 4, ((OWNER, token), (OWNER, None)))
            for slot in (5, 7, 9, 11):
                set_slot(data, slot, ((OWNER, None),))
            set_slot(data, 14, ((OWNER, 0),))
        else:
            opcode, length = ((14, 164) if (args.chain_length or args.chain_id_fourth)
                              else (14, 82) if (args.device_id_words or args.device_id_fourth)
                              else (15, 8))
            set_slot(data, 4, ((OWNER, token), (INSTR, opcode), (INSTR, None)))
            set_slot(data, 5, ((LENGTH, length), (DATA, None)))
            for slot in (7, 9):
                set_slot(data, slot, ((DATA, None),))
            set_slot(data, 11, (((LENGTH if args.chain_length else DATA if args.device_id_fourth or args.chain_id_fourth else BASE+0x3CC4), None),))
            set_slot(data, 14, ((INSTR, 15), (LENGTH, 8), (OWNER, 0)))
    elif args.device_id or args.device_id_control:
        opcode, length = (14, 82) if args.device_id else (15, 8)
        set_slot(data, 4, ((OWNER, token), (INSTR, opcode), (INSTR, None)))
        set_slot(data, 5, ((LENGTH, length), (DATA, None)))
        set_slot(data, 9, ((INSTR, 15), (LENGTH, 8), (OWNER, 0)))
    else:
        set_slot(data, 4, ((OWNER, token), (OWNER, None)))
        set_slot(data, 5, ((target, replacement), (target, None)) if (args.manual or args.instruction) else ((OWNER, None),))
        set_slot(data, 9, ((target, original), (OWNER, 0)) if (args.manual or args.instruction) else ((OWNER, 0),))
    write_fb(SET, data)
    rpc('--vfe-set')
    print(json.dumps({'after_set': [hex(rd(x)) for x in (OWNER, CFG, INSTR, LENGTH)],
                      'pmu_error': hex(rd(0x10A7B0))}), flush=True)
    rpc('--vfe-status')
    for slot in ((3, 4, 5, 7, 9, 11, 14) if args.chain_tail else (4, 5, 7, 9, 11, 14) if (args.extended_control or args.device_id_words or args.device_id_fourth or args.chain_length or args.chain_id_fourth or args.temperature_words) else (4, 5, 9)):
        payload = read_fb(p, STATUS+0x30+slot*0x30, 0x30)
        print(json.dumps({'slot': slot,
                          'status_words': [hex(x) for x in struct.unpack('<12I', payload)]}), flush=True)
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
        print(json.dumps({'after': [hex(rd(x)) for x in (OWNER, CFG, INSTR, LENGTH)],
                          'pmu_error': hex(rd(0x10A7B0))}), flush=True)
        bar.close()
        os.close(fd)
        try:
            heap_query(p)
        finally:
            p.close()
