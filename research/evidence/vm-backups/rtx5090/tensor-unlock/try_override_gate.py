"""Short, reversible tests of the inherited override-enable/access-mask hypothesis."""
import ctypes as C
import os
import sys
sys.path.insert(0, '/root/tensor-unlock')
from read_gsp_regops import q, RegOp, RegParams

fd = os.open('/dev/nvidiactl', os.O_RDWR | os.O_CLOEXEC)
root = dev = sub = 0
gpu_fd = None
allowed = {0x820040, 0x823804, 0x82381c, 0x823820}

def op(address, value=None):
    assert address in allowed
    a = (RegOp * 1)()
    a[0].regOffset = address
    a[0].regOp = 0 if value is None else 1
    if value is not None:
        a[0].regValueLo = value
        a[0].regAndNMaskLo = 0xffffffff
    p = RegParams(regOpCount=1, regOps=C.addressof(a))
    r = q.NVOS54_PARAMETERS(hClient=root, hObject=sub, cmd=0x20800122,
                            params=C.addressof(p), paramsSize=C.sizeof(p))
    q.ioctl_struct(fd, q.NV_ESC_RM_CONTROL, r)
    if r.status or a[0].regStatus:
        raise RuntimeError((hex(address), hex(r.status), hex(a[0].regStatus)))
    return a[0].regValueLo

def snapshot():
    return {hex(a): hex(op(a)) for a in sorted(allowed)}

try:
    root = q.rm_alloc(fd, 0, 0, q.NV01_ROOT_CLIENT, None)
    gpu_fd = os.open('/dev/nvidia0', os.O_RDWR | os.O_CLOEXEC)
    q.ioctl_struct(gpu_fd, q.NV_ESC_REGISTER_FD, C.c_int(fd))
    dev = q.rm_alloc(fd, root, root, q.NV01_DEVICE_0,
        q.NV0080_ALLOC_PARAMETERS(deviceId=0, hClientShare=root,
            vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES))
    sub = q.rm_alloc(fd, root, dev, q.NV20_SUBDEVICE_0,
                    q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
    print('before', snapshot(), flush=True)
    # The first test changes only bit 0 of the inherited SW-override register.
    # The second changes only PL0-write permission in the inherited mask layout.
    for address, bit in [(0x820040, 1), (0x823804, 0x10)]:
        old = op(address)
        candidate = old | bit
        try:
            op(address, candidate)
            print('test', hex(address), 'wanted', hex(candidate),
                  'observed', hex(op(address)), 'selectors', snapshot(), flush=True)
        finally:
            op(address, old)
            restored = op(address)
            print('restored', hex(address), hex(restored), flush=True)
            if restored != old:
                raise RuntimeError('restore mismatch')
finally:
    if sub: q.rm_free(fd, root, dev, sub)
    if dev: q.rm_free(fd, root, root, dev)
    if root: q.rm_free(fd, root, 0, root)
    if gpu_fd is not None: os.close(gpu_fd)
    os.close(fd)
