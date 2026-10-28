#!/usr/bin/env python3
"""Hold one normal RM device client across two read-only FUSE snapshots and CUDA."""
import argparse
import ctypes
import json
import os
import pathlib
import subprocess
from types import SimpleNamespace

from read_gsp_regops import q, RegOp, RegParams

BASE = 0x820000  # Proven by the captured GB202 PTOP type22 instance0 entry.
OFFSETS = (0x40, 0x3f0, 0x3804, 0x381c, 0x3820)
ROOT = pathlib.Path('/root/tensor-unlock')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('output', type=pathlib.Path)
    args = ap.parse_args()
    args.output.mkdir(exist_ok=False)
    report = {'api':'0x20800122','hardware_writes':0,'actual_type22_base':hex(BASE),'snapshots':[]}
    report['identity'] = q.verify_identity(SimpleNamespace(bdf='0000:00:07.0',
        uuid='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea',driver='580.95.05',memory_mib=32607))
    fd = os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
    devfd = None
    root = dev = subdev = 0

    def snapshot(name):
        arr = (RegOp * len(OFFSETS))()
        for op,offset in zip(arr,OFFSETS):
            op.regOp = 0
            op.regType = 0
            op.regOffset = BASE+offset
            op.regValueLo = 0xa5a5a5a5
        params = RegParams(regOpCount=len(arr),regOps=ctypes.addressof(arr))
        req = q.NVOS54_PARAMETERS(hClient=root,hObject=subdev,cmd=0x20800122,flags=0,
                params=ctypes.addressof(params),paramsSize=ctypes.sizeof(params),status=0)
        snap = {'name':name,'request_hex':bytes(arr).hex()}
        report['snapshots'].append(snap)
        q.ioctl_struct(fd,q.NV_ESC_RM_CONTROL,req)
        snap.update(rm_status=f'0x{req.status:08x}',response_hex=bytes(arr).hex(),
            operations=[{'relative_offset':hex(off),'address':hex(op.regOffset),'status':f'0x{op.regStatus:02x}','value':f'0x{op.regValueLo:08x}'}for off,op in zip(OFFSETS,arr)])
        print(json.dumps(snap),flush=True)
        if req.status or any(op.regStatus for op in arr):
            raise RuntimeError('READ32 batch denied/failed; stop without fallback')

    def capture(name):
        with (args.output/f'{name}.log').open('w') as log:
            subprocess.run(['python3',str(ROOT/'capture_gsp_nvlog.py'),str(args.output/name)],check=True,timeout=25,stdout=log,stderr=subprocess.STDOUT)

    try:
        root = q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
        devfd = os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
        q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,ctypes.c_int(fd))
        alloc = q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,hTargetClient=0,
                hTargetDevice=0,flags=0,vaSpaceSize=0,vaStartInternal=0,vaLimitInternal=0,
                vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
        dev = q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,alloc)
        subdev = q.rm_alloc(fd,root,dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
        report['held_client_handles'] = {'root':root,'device':dev,'subdevice':subdev}
        snapshot('early')
        capture('raw-early')
        with (args.output/'precision.jsonl').open('w') as log:
            subprocess.run([str(ROOT/'precision_cycles_probe'),'2','255','1'],check=True,timeout=25,stdout=log,stderr=subprocess.STDOUT)
        snapshot('postcompute')
        capture('raw-postcompute')
        with (args.output/'rates.txt').open('w') as log:
            subprocess.run(['python3',str(ROOT/'query_rates_v2_throttle.py'),'--bdf','0000:00:07.0','--uuid','GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea','--driver','580.95.05','--memory-mib','32607','--expect','locked'],check=True,timeout=25,stdout=log,stderr=subprocess.STDOUT)
    except Exception as exc:
        report['exception'] = repr(exc)
        raise
    finally:
        if subdev:report['free_subdevice'] = q.rm_free(fd,root,dev,subdev)
        if dev:report['free_device'] = q.rm_free(fd,root,root,dev)
        if root:report['free_root'] = q.rm_free(fd,root,0,root)
        if devfd is not None:os.close(devfd)
        os.close(fd)
        (args.output/'result.json').write_text(json.dumps(report,indent=2)+'\n')


if __name__=='__main__':main()
