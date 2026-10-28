#!/usr/bin/env python3
"""Fixed-address ordinary RM operations for the bounded SS0 experiment."""
import ctypes
import os
from types import SimpleNamespace
from read_gsp_regops import q, RegOp, RegParams

SS0 = 0x82381c
STOCK = 0x73776045
TEST = 0x88888888


class Session:
    def __init__(self):
        self.fd = self.devfd = None
        self.root = self.dev = self.sub = 0
        self.events = []
        self.identity = q.verify_identity(SimpleNamespace(bdf='0000:00:07.0',
            uuid='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea',driver='580.95.05',memory_mib=32607))
        params = open('/proc/driver/nvidia/params').read().splitlines()
        if 'RegistryDwords: ""' not in params or 'RegistryDwordsPerDevice: ""' not in params:
            raise RuntimeError('refuse non-default override parameters')
        self.fd = os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
        self.root = q.rm_alloc(self.fd,0,0,q.NV01_ROOT_CLIENT,None)
        self.devfd = os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
        q.ioctl_struct(self.devfd,q.NV_ESC_REGISTER_FD,ctypes.c_int(self.fd))
        alloc = q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=self.root,hTargetClient=0,
            hTargetDevice=0,flags=0,vaSpaceSize=0,vaStartInternal=0,vaLimitInternal=0,
            vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
        self.dev = q.rm_alloc(self.fd,self.root,self.root,q.NV01_DEVICE_0,alloc)
        self.sub = q.rm_alloc(self.fd,self.root,self.dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))

    def operation(self, *, write=None, label):
        if write is not None and write not in (STOCK,TEST):
            raise ValueError('fixed experiment only permits stock/test values')
        op = RegOp(regOp=0 if write is None else 1,regType=0,regOffset=SS0,
            regValueLo=0xa5a5a5a5 if write is None else write,
            regAndNMaskLo=0 if write is None else 0xffffffff)
        assert op.regOffset==SS0 and op.regType==0 and op.regValueHi==0 and op.regAndNMaskHi==0
        assert ctypes.sizeof(op)==32
        params=RegParams(regOpCount=1,regOps=ctypes.addressof(op))
        req=q.NVOS54_PARAMETERS(hClient=self.root,hObject=self.sub,cmd=0x20800122,
            flags=0,params=ctypes.addressof(params),paramsSize=ctypes.sizeof(params),status=0)
        event={'label':label,'address':hex(SS0),'operation':'READ32' if write is None else 'WRITE32',
            'request_hex':bytes(op).hex()}
        self.events.append(event)
        q.ioctl_struct(self.fd,q.NV_ESC_RM_CONTROL,req)
        event.update(rm_status=f'0x{req.status:08x}',op_status=f'0x{op.regStatus:02x}',
            response_hex=bytes(op).hex(),value=f'0x{op.regValueLo:08x}')
        if req.status or op.regStatus:
            raise RuntimeError(f'ordinary API denied/failed: {event}')
        return op.regValueLo

    def read(self,label):
        return self.operation(label=label)

    def restore(self,force=False):
        try:value=self.read('restore-preimage')
        except Exception:
            # The guard captured the original exact preimage before enabling
            # the test. After write-intent, a failed read must not prevent one
            # attempt to restore that known original via the same API.
            if not force:raise
            self.operation(write=STOCK,label='restore-stock-write-after-read-error')
            value=self.read('restore-verify-after-read-error')
            if value!=STOCK:raise RuntimeError(f'restoration failed: {value:#x}')
            return value
        if value not in (TEST,STOCK):
            raise RuntimeError(f'unknown SS0 state {value:#x}; refuse unplanned write')
        if value==TEST or force:
            self.operation(write=STOCK,label='restore-stock-write')
            value=self.read('restore-verify')
        if value!=STOCK:
            raise RuntimeError(f'restoration failed: {value:#x}')
        return value

    def close(self):
        if self.sub:q.rm_free(self.fd,self.root,self.dev,self.sub)
        if self.dev:q.rm_free(self.fd,self.root,self.root,self.dev)
        if self.root:q.rm_free(self.fd,self.root,0,self.root)
        if self.devfd is not None:os.close(self.devfd)
        if self.fd is not None:os.close(self.fd)
