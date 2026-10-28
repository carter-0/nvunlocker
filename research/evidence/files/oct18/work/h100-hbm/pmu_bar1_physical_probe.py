"""Briefly bind BAR1 to physical video memory, read only, then restore."""

import argparse
import json
import struct
import subprocess
import sys
import time

from pmu_fb_read import heap_query, read_fb
from pmu_transport import PmuAccess
from pmu_vfe_probe import SET, STATUS, SIZE, SS, write_fb

LOW, HIGH = 0xB80F60, 0xB80F64
EXPECTED_LOW, EXPECTED_HIGH = 0xDBD30200, 0x13
ap = argparse.ArgumentParser()
ap.add_argument('--write-test', action='store_true')
ap.add_argument('--scan-sixth', action='store_true')
args = ap.parse_args()


def rpc():
    for _ in range(4):
        r = subprocess.run([sys.executable, 'pmu_raw_rpc.py', '--vfe-set'],
                           capture_output=True, text=True, timeout=15)
        if r.returncode == 0:
            return
        if 'queue moved before submit' not in r.stderr:
            raise RuntimeError(r.stdout + r.stderr)
    raise RuntimeError(r.stdout + r.stderr)


def patched(saved, low, high):
    b = bytearray(saved)
    off = 0x30 + 9 * 0x1E0
    e = bytearray(b[off:off + 0x1E0])
    assert e[0] == 7
    struct.pack_into('<ff', e, 4, 0., 4294967296.)
    e[0x14D:0x152] = bytes(5)
    e[0x15C:] = bytes(0x1E0 - 0x15C)
    e[0x160] = 2
    for i, (target, value) in enumerate(((LOW, low), (HIGH, high))):
        segment = 0x164 + 20 * i
        e[segment] = 2
        e[segment + 4:segment + 6] = bytes((0, 31))
        struct.pack_into('<III', e, segment + 8, target, target, value)
    e[0x1A0] = 1
    e[0x1A4] = 1
    e[0x1A8:0x1AA] = bytes((0, 31))
    struct.pack_into('<I', e, 0x1AC, 0x148C)
    b[off:off + 0x1E0] = e
    return b


def read_bar1(offset):
    r = subprocess.run([sys.executable, 'bar1_read_raw.py', hex(offset)],
                       capture_output=True, text=True, timeout=3)
    return {'offset': hex(offset), 'returncode': r.returncode,
            'value': r.stdout.strip(), 'error': r.stderr.strip()[:160]}


def write_bar1(offset, data):
    r = subprocess.run([sys.executable, 'bar1_write_raw.py', hex(offset), data],
                       capture_output=True, text=True, timeout=3)
    return {'offset': hex(offset), 'returncode': r.returncode,
            'readback_in_writer': r.stdout.strip(), 'error': r.stderr.strip()[:160]}


def wait_bind(p, mode):
    deadline = time.monotonic() + 1.0
    while time.monotonic() < deadline:
        low, high = p.read_reg(LOW), p.read_reg(HIGH)
        if low & 3 == 0 and (low >> 9) & 1 == mode:
            return low, high
        time.sleep(.001)
    raise TimeoutError((hex(low), hex(high), mode))


p = PmuAccess()
saved = status_saved = None
bound = False
try:
    apps = subprocess.run(['nvidia-smi', '--query-compute-apps=pid',
                           '--format=csv,noheader'], capture_output=True,
                          text=True, check=True)
    assert not apps.stdout.strip(), apps.stdout
    heap_query(p)
    assert p.read_reg(0x10A7B0) == 0
    low, high = p.read_reg(LOW), p.read_reg(HIGH)
    assert (low, high) == (EXPECTED_LOW, EXPECTED_HIGH)
    expected = read_fb(p, SET, 8).hex()
    assert expected != '0000000000000000'
    scratch = SET + SIZE - 8
    scratch_original = read_fb(p, scratch, 8).hex()
    saved = read_fb(p, SET, SIZE)
    status_saved = read_fb(p, STATUS, 0x3000)
    assert saved[:12] == bytes.fromhex('02ff190013000000ffff0700')
    write_fb(SET, patched(saved, low & ~0x200, high))
    bound = True
    rpc()
    physical = wait_bind(p, 0)
    control = read_bar1(SET)
    result = {'physical_binding': [hex(x) for x in physical],
              'known_vram': control, 'expected_known_vram': expected}
    if control['returncode'] == 0 and control['value'] == expected:
        scratch_before = read_bar1(scratch)
        assert scratch_before['returncode'] == 0 and scratch_before['value'] == scratch_original
        positive = {'offset': hex(scratch), 'original': scratch_original}
        marker = '65d4e2a71c9b08f3'
        assert marker != scratch_original
        try:
            positive['write'] = write_bar1(scratch, marker)
            positive['fresh_bar1_read'] = read_bar1(scratch)
            positive['bar0_read'] = read_fb(p, scratch, 8).hex()
        finally:
            positive['restore'] = write_bar1(scratch, scratch_original)
            positive['restored_bar1_read'] = read_bar1(scratch)
            positive['restored_bar0_read'] = read_fb(p, scratch, 8).hex()
        result['write_positive_control'] = positive
        assert positive['restored_bar1_read']['value'] == scratch_original
        assert positive['restored_bar0_read'] == scratch_original
        write_path_works = (positive['fresh_bar1_read']['value'] == marker and
                            positive['bar0_read'] == marker)
        offsets = ((79 << 30), ((79 << 30) + (1 << 29)),
                   (80 << 30) - 4096, (80 << 30),
                   (80 << 30) + (1 << 29), (81 << 30),
                   (95 << 30), (96 << 30), (120 << 30))
        result['physical_samples'] = [read_bar1(offset) for offset in offsets]
        if args.write_test and write_path_works:
            result['write_tests'] = []
            for offset, marker in (((81 << 30), '954c3f7da2b1e8c6'),
                                   ((120 << 30), '48d26e91b37a5c04')):
                original = read_bar1(offset)
                assert original['returncode'] == 0 and len(original['value']) == 16
                trial = {'offset': hex(offset), 'original': original['value']}
                if original['value'] != '0000000000000000':
                    trial['skipped'] = 'nonzero or fault-marker readback'
                    result['write_tests'].append(trial)
                    continue
                try:
                    trial['write'] = write_bar1(offset, marker)
                    trial['fresh_read'] = read_bar1(offset)
                finally:
                    trial['restore'] = write_bar1(offset, original['value'])
                    trial['restored_read'] = read_bar1(offset)
                result['write_tests'].append(trial)
        if args.scan_sixth and write_path_works:
            result['sixth_region_scan'] = []
            for gib in range(80, 96):
                offset = (gib << 30) + (1 << 27)
                original = read_bar1(offset)
                trial = {'gib': gib, 'offset': hex(offset),
                         'original': original['value'],
                         'read_returncode': original['returncode']}
                if original['returncode'] != 0 or original['value'] != '0000000000000000':
                    trial['skipped'] = 'nonzero or fault-marker readback'
                    result['sixth_region_scan'].append(trial)
                    continue
                marker = (0xD471C30A00000000 | gib).to_bytes(8, 'little').hex()
                try:
                    trial['write'] = write_bar1(offset, marker)
                    trial['fresh_read'] = read_bar1(offset)
                finally:
                    trial['restore'] = write_bar1(offset, original['value'])
                    trial['restored_read'] = read_bar1(offset)
                assert trial['restored_read']['value'] == original['value'], trial
                result['sixth_region_scan'].append(trial)
                if trial['fresh_read']['value'] == marker:
                    result['sixth_region_writable_candidate'] = trial
                    break
    print(json.dumps(result), flush=True)
finally:
    if saved is not None:
        if bound and p.read_reg(0x10A7B0) == 0:
            write_fb(SET, patched(saved, EXPECTED_LOW, EXPECTED_HIGH))
            rpc()
            print(json.dumps({'restored_binding': [hex(x) for x in wait_bind(p, 1)]}), flush=True)
        write_fb(SET, saved)
        if p.read_reg(0x10A7B0) == 0:
            rpc()
    if status_saved is not None:
        write_fb(STATUS, status_saved)
    try:
        heap_query(p)
    finally:
        p.close()
