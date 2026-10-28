#!/usr/bin/env python3
"""Apply the tested L40 runtime clock-table settings for 2490 or 2520 MHz."""
import argparse
import ctypes as C
import json
import os
from pathlib import Path
import struct
import time
import rm_api as q

parser=argparse.ArgumentParser()
parser.add_argument('mhz',type=int,choices=(2490,2520),nargs='?',default=2520)
target=parser.parse_args().mhz
base=Path('/sys/bus/pci/devices/0000:01:00.0')
assert (base/'vendor').read_text().strip()=='0x10de'
assert (base/'device').read_text().strip()=='0x26b5'

n=C.CDLL('libnvidia-ml.so.1')
h=C.c_void_p()
assert n.nvmlInit_v2()==0
assert n.nvmlDeviceGetHandleByIndex_v2(0,C.byref(h))==0
old_offset=C.c_int()
assert n.nvmlDeviceGetGpcClkVfOffset(h,C.byref(old_offset))==0
lo,hi=C.c_int(),C.c_int()
assert n.nvmlDeviceGetGpcClkMinMaxVfOffset(h,C.byref(lo),C.byref(hi))==0
assert lo.value<=target-2490<=hi.value, 'Load the clock-capability driver first'

fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
root=q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,C.c_int(fd))
dev=q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,vaMode=0))
sub=q.rm_alloc(fd,root,dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
Buf=C.c_ubyte*34720

def get_table():
    data=bytearray(34720)
    struct.pack_into('<II',data,0,3,0x3f)
    buf=Buf.from_buffer_copy(data)
    q.rm_control(fd,root,sub,0x2080a0a6,buf)
    return bytes(buf)

def set_table(data):
    q.rm_control(fd,root,sub,0x2080e0a6,Buf.from_buffer_copy(data))

original=None
changed=False
try:
    original=get_table()
    data=bytearray(original)
    for slot in (0,1,3):
        for address in (0x2e+136*slot,0x30+136*slot):
            assert struct.unpack_from('<H',data,address)[0] in (2490,2520), 'Unexpected clock-table layout'
            struct.pack_into('<H',data,address,target)
    changed=True
    set_table(data)
    assert n.nvmlDeviceSetGpcClkVfOffset(h,target-2490)==0
    time.sleep(2)
    actual=get_table()
    for slot in (0,1,3):
        assert struct.unpack_from('<HH',actual,0x2e+136*slot)==(target,target)
    offset=C.c_int()
    assert n.nvmlDeviceGetGpcClkVfOffset(h,C.byref(offset))==0 and offset.value==target-2490
    print(json.dumps({'requested_clock_mhz':target,'offset_mhz':offset.value,'updated_vpstate_slots':[0,1,3]}))
except BaseException:
    if changed:
        n.nvmlDeviceSetGpcClkVfOffset(h,old_offset.value)
        set_table(original)
    raise
finally:
    q.rm_free(fd,root,dev,sub)
    q.rm_free(fd,root,root,dev)
    q.rm_free(fd,root,0,root)
    os.close(devfd)
    os.close(fd)
    n.nvmlShutdown()
