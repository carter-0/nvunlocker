#!/usr/bin/env python3
"""Source-bounded GB202 PTOP enumeration via ordinary RM READ32 regops."""
import argparse
import ctypes
import json
import os
import pathlib
from types import SimpleNamespace

from read_gsp_regops import q, RegOp, RegParams


def decode_rows(rows, maximum_chain=3):
    entries, words, start = [], [], None
    for index, word in enumerate(rows):
        if words or word != 0:
            if start is None:
                start = index
            words.append(word)
            if len(words) > maximum_chain:
                raise ValueError('chain exceeds source-derived maximum')
        continued = bool(word & (1 << 31))
        if not continued and words:
            raw = sum(word << (32*i) for i, word in enumerate(words))
            entries.append({'start_row': start, 'row_count': len(words),
                'raw_rows': [f'0x{x:08x}' for x in words], 'raw_entry': hex(raw),
                'type': (raw >> 24) & 0x7f, 'instance': (raw >> 16) & 0xff,
                'device_pri_base': ((raw >> 40) & 0x3ffff) << 8})
            words, start = [], None
    if words:
        raise ValueError('unterminated final chain')
    return entries


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('output', type=pathlib.Path)
    args = ap.parse_args()
    if args.output.exists():
        raise SystemExit('refuse existing output')
    report = {'api': '0x20800122', 'hardware_writes': 0, 'batches': []}
    report['identity'] = q.verify_identity(SimpleNamespace(bdf='0000:00:07.0',
        uuid='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea', driver='580.95.05', memory_mib=32607))
    if q.command_output(['nvidia-smi','--query-compute-apps=pid','--format=csv,noheader']):
        raise SystemExit('compute client present')
    # BAR extent is PCI metadata, not a register read.
    resource_line = pathlib.Path('/sys/bus/pci/devices/0000:00:07.0/resource').read_text().splitlines()[0].split()
    bar_start, bar_end = (int(x,16) for x in resource_line[:2])
    bar_size = bar_end - bar_start + 1
    report['bar0_size'] = bar_size
    fd = os.open('/dev/nvidiactl', os.O_RDWR | os.O_CLOEXEC)
    devfd = None
    root = dev = subdev = 0

    def read_batch(name, addresses):
        assert 0 < len(addresses) <= 152
        assert all(0 <= a <= bar_size-4 and a % 4 == 0 for a in addresses)
        arr = (RegOp * len(addresses))()
        for op, address in zip(arr, addresses):
            op.regOp = 0
            op.regType = 0
            op.regOffset = address
            op.regValueLo = 0xa5a5a5a5
        params = RegParams(regOpCount=len(arr), regOps=ctypes.addressof(arr))
        req = q.NVOS54_PARAMETERS(hClient=root, hObject=subdev, cmd=0x20800122, flags=0,
                params=ctypes.addressof(params), paramsSize=ctypes.sizeof(params), status=0)
        batch = {'name': name, 'addresses': [hex(a) for a in addresses], 'request_hex': bytes(arr).hex()}
        report['batches'].append(batch)
        q.ioctl_struct(fd, q.NV_ESC_RM_CONTROL, req)
        batch.update(rm_status=f'0x{req.status:08x}', response_hex=bytes(arr).hex(),
            operations=[{'address': hex(op.regOffset), 'status': f'0x{op.regStatus:02x}',
                'value': f'0x{op.regValueLo:08x}'} for op in arr])
        if req.status or any(op.regStatus for op in arr):
            raise RuntimeError('read denied or failed; no fallback/retry')
        return [op.regValueLo for op in arr]

    try:
        root = q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
        devfd = os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
        q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,ctypes.c_int(fd))
        alloc = q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,hTargetClient=0,
            hTargetDevice=0,flags=0,vaSpaceSize=0,vaStartInternal=0,vaLimitInternal=0,
            vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
        dev = q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,alloc)
        subdev = q.rm_alloc(fd,root,dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
        config = read_batch('PTOP_DEVICE_INFO_CFG',[0x224fc])[0]
        version, count, chainmax = config & 15, (config >> 20) & 0xfff, (config >> 16) & 15
        report['config'] = {'raw':hex(config),'version':version,'num_rows':count,'max_rows_per_device':chainmax}
        if version != 2 or not 1 <= count <= 152 or not 1 <= chainmax <= 3:
            raise RuntimeError('CFG outside verified GB202 layout; stop')
        rows = read_batch('PTOP_DEVICE_INFO2_rows',[0x22800 + 4*i for i in range(count)])
        entries = decode_rows(rows,chainmax)
        report['entries'] = entries
        fuse = sorted((e for e in entries if e['type']==0x22),key=lambda e:e['instance'])
        report['type_22_fuse_instances'] = fuse
        report['type_33_instances'] = sorted((e for e in entries if e['type']==0x33),key=lambda e:e['instance'])
        if not fuse or len({e['instance'] for e in fuse}) != len(fuse):
            raise RuntimeError('missing/ambiguous FUSE instance; stop before derived reads')
        base = fuse[0]['device_pri_base']
        if not base or base%0x100 or base+0x6000>bar_size:
            raise RuntimeError('FUSE aperture outside verified bounds; stop')
        offsets = [0x40,0x3f0,0x3804,0x381c,0x3820]
        values = read_batch('lowest_type22_instance_derived_registers',[base+o for o in offsets])
        report['selected_fuse_base'] = hex(base)
        report['derived_values'] = {hex(o):hex(v) for o,v in zip(offsets,values)}
    except Exception as exc:
        report['exception'] = repr(exc)
    finally:
        if subdev:report['free_subdevice'] = q.rm_free(fd,root,dev,subdev)
        if dev:report['free_device'] = q.rm_free(fd,root,root,dev)
        if root:report['free_root'] = q.rm_free(fd,root,0,root)
        if devfd is not None:os.close(devfd)
        os.close(fd)
        args.output.write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k not in ('batches','entries')},indent=2))


if __name__=='__main__':main()
