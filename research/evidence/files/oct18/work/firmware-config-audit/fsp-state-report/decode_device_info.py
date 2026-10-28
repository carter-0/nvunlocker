#!/usr/bin/env python3
"""Decode already-captured GB202 PTOP data; performs no device access.

Input JSON: {"cfg":"0x...", "rows":["0x...", ...]}. Values may also be ints.
Matches GpuTopHopper.device_info_instances from official gpu-admin-tools.
"""
import argparse
import json
from pathlib import Path

def integer(v):
    return int(v, 0) if isinstance(v, str) else int(v)

def decode(capture):
    cfg = integer(capture['cfg'])
    if not 0 <= cfg <= 0xffffffff:
        raise ValueError('Configuration register must be an unsigned DWORD')
    count = (cfg >> 20) & 0xfff
    max_chain = (cfg >> 16) & 0xf
    if (cfg & 0xf) != 2:
        raise ValueError('Only published DEVICE_INFO2 version 2 is supported')
    if not 0 < count <= 152:
        raise ValueError('Row count exceeds the published GB202 array bound or is zero')
    if not 0 < max_chain <= 3:
        raise ValueError('Unsupported maximum rows per device')
    rows = [integer(v) for v in capture['rows']]
    if len(rows) != count or any(not 0 <= v <= 0xffffffff for v in rows):
        raise ValueError('Need exactly NUM_ROWS unsigned DWORDs')
    if any((v & 0xffff0000) == 0xbadf0000 for v in [cfg] + rows):
        raise ValueError('A read returned the bad-register sentinel')
    entries = []
    chain = []
    start = None
    for index, row in enumerate(rows):
        if chain or row != 0:
            if not chain:
                start = index
            chain.append(row)
            if len(chain) > max_chain:
                raise ValueError('Entry chain exceeds MAX_ROWS_PER_DEVICE')
        if (row >> 31) == 0 and chain:
            value = sum(v << (32 * i) for i,v in enumerate(chain))
            entries.append(dict(
                first_row=start, rows=[f'0x{v:08x}' for v in chain],
                type_enum=(value >> 24) & 0x7f,
                instance_id=(value >> 16) & 0xff,
                group_id=(value >> 11) & 0x1f,
                fault_id=value & 0x7ff,
                reset_id=(value >> 32) & 0xff,
                device_pri_base=f'0x{((value >> 40) & 0x3ffff) << 8:08x}',
                is_engine=(value >> 62) & 1,
                rl_eng_id=(value >> 64) & 3,
                runlist_pri_base=f'0x{((value >> 74) & 0xffff) << 10:08x}',
            ))
            chain = []
    if chain:
        raise ValueError('Unterminated entry chain')
    return dict(cfg=f'0x{cfg:08x}', version=cfg&15, num_rows=count,
                max_rows_per_device=max_chain, max_devices=(cfg>>4)&0xfff,
                entries=entries,
                target_entries=[r for r in entries if r['type_enum'] in (0x22,0x33)],
                note='No aperture span is present in these rows. All instances are retained.')

def self_test():
    # Two chained rows encode type 0x22, instance 7 and base 0x00820000.
    one = (0x22 << 24) | (7 << 16) | (1 << 31)
    two = (0x8200 << 8) | 0xff
    cfg = (3 << 20) | (3 << 16) | (1 << 4) | 2
    result = decode({'cfg':cfg, 'rows':[0,one,two]})
    assert len(result['entries']) == 1
    assert result['target_entries'][0]['device_pri_base'] == '0x00820000'
    assert result['target_entries'][0]['instance_id'] == 7
    try:
        decode({'cfg':cfg, 'rows':[0,0,one]})
    except ValueError:
        pass
    else:
        raise AssertionError('unterminated chain was accepted')
    print('Offline decoder checks passed')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('capture', nargs='?', type=Path)
    parser.add_argument('--self-test', action='store_true')
    args = parser.parse_args()
    if args.self_test:
        self_test()
    elif args.capture:
        print(json.dumps(decode(json.loads(args.capture.read_text())),indent=2))
    else:
        parser.error('provide a saved capture or --self-test')
