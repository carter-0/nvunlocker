#!/usr/bin/env python3
"""One fixed READ32 batch through the ordinary exported RM regops API.

No NOPTRS/plugin API, write operation, permission override, or raw BAR access.
"""
import argparse
import ctypes
import json
import os
import pathlib
import sys
from types import SimpleNamespace

sys.path.insert(0, '/root/tensor-unlock')
import query_rates_v2_throttle as q

ADDRESSES = ((0x000000, 'PMC_BOOT_0_control'), (0x82381C, 'SM_SPEED_SELECT_0'),
             (0x823820, 'SM_SPEED_SELECT_1'), (0x823804, 'FUSE_PRIV_LEVEL_MASK'),
             (0x820040, 'FUSE_EN_SW_OVERRIDE'), (0x8203F0, 'FUSE_FEAT_OVR_DISABLE'),
             (0x1381E4, 'JTAG_predicate'))


class RegOp(ctypes.Structure):
    _fields_ = [(name, typ) for name, typ in (
        ('regOp', ctypes.c_uint8), ('regType', ctypes.c_uint8),
        ('regStatus', ctypes.c_uint8), ('regQuad', ctypes.c_uint8),
        ('regGroupMask', ctypes.c_uint32), ('regSubGroupMask', ctypes.c_uint32),
        ('regOffset', ctypes.c_uint32), ('regValueHi', ctypes.c_uint32),
        ('regValueLo', ctypes.c_uint32), ('regAndNMaskHi', ctypes.c_uint32),
        ('regAndNMaskLo', ctypes.c_uint32))]


class RegParams(ctypes.Structure):
    _fields_ = [('hClientTarget', ctypes.c_uint32), ('hChannelTarget', ctypes.c_uint32),
                ('bNonTransactional', ctypes.c_uint32), ('reserved00', ctypes.c_uint32*2),
                ('regOpCount', ctypes.c_uint32), ('regOps', ctypes.c_uint64),
                ('grRouteInfo', q.NV2080_CTRL_GR_ROUTE_INFO)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('output', type=pathlib.Path)
    args = ap.parse_args()
    if args.output.exists():
        raise SystemExit('refuse to overwrite existing result')
    assert ctypes.sizeof(RegOp) == 32 and ctypes.sizeof(RegParams) == 48
    ident = q.verify_identity(SimpleNamespace(bdf='0000:00:07.0',
        uuid='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea', driver='580.95.05', memory_mib=32607))
    if q.command_output(['nvidia-smi', '--query-compute-apps=pid', '--format=csv,noheader']):
        raise SystemExit('compute client present')
    report = {'identity': ident, 'api': '0x20800122', 'api_name': 'GPU_EXEC_REG_OPS',
              'hardware_writes': 0, 'bNonTransactional': 0, 'operations': []}
    op_array = (RegOp * len(ADDRESSES))()
    for op, (address, name) in zip(op_array, ADDRESSES):
        op.regOp = 0  # NV2080_CTRL_GPU_REG_OP_READ_32
        op.regType = 0  # NV2080_CTRL_GPU_REG_OP_TYPE_GLOBAL
        op.regOffset = address
        op.regValueLo = 0xA5A5A5A5  # retained on failure, ignored as READ32 input
        report['operations'].append({'offset': hex(address), 'name': name, 'op': 'READ32'})
    assert all(op.regOp == 0 and op.regType == 0 and op.regAndNMaskHi == 0 and op.regAndNMaskLo == 0 for op in op_array)
    report['request_array_hex'] = bytes(op_array).hex()
    fd = os.open('/dev/nvidiactl', os.O_RDWR | os.O_CLOEXEC)
    devfd = None
    root = dev = subdev = 0
    try:
        root = q.rm_alloc(fd, 0, 0, q.NV01_ROOT_CLIENT, None)
        devfd = os.open('/dev/nvidia0', os.O_RDWR | os.O_CLOEXEC)
        q.ioctl_struct(devfd, q.NV_ESC_REGISTER_FD, ctypes.c_int(fd))
        alloc = q.NV0080_ALLOC_PARAMETERS(deviceId=0, hClientShare=root, hTargetClient=0,
                    hTargetDevice=0, flags=0, vaSpaceSize=0, vaStartInternal=0,
                    vaLimitInternal=0, vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
        dev = q.rm_alloc(fd, root, root, q.NV01_DEVICE_0, alloc)
        subdev = q.rm_alloc(fd, root, dev, q.NV20_SUBDEVICE_0, q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
        params = RegParams(regOpCount=len(ADDRESSES), regOps=ctypes.addressof(op_array))
        req = q.NVOS54_PARAMETERS(hClient=root, hObject=subdev, cmd=0x20800122, flags=0,
                    params=ctypes.addressof(params), paramsSize=ctypes.sizeof(params), status=0)
        # Exactly one ordinary RM control; preserve error instead of falling back.
        q.ioctl_struct(fd, q.NV_ESC_RM_CONTROL, req)
        report['rm_status'] = f'0x{req.status:08x}'
        report['response_array_hex'] = bytes(op_array).hex()
        for item, op in zip(report['operations'], op_array):
            item.update(status=f'0x{op.regStatus:02x}', value_lo=f'0x{op.regValueLo:08x}',
                        value_hi=f'0x{op.regValueHi:08x}')
    except Exception as exc:
        report['exception'] = repr(exc)
    finally:
        if subdev:
            report['free_subdevice'] = q.rm_free(fd, root, dev, subdev)
        if dev:
            report['free_device'] = q.rm_free(fd, root, root, dev)
        if root:
            report['free_root'] = q.rm_free(fd, root, 0, root)
        if devfd is not None:
            os.close(devfd)
        os.close(fd)
        args.output.write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()
