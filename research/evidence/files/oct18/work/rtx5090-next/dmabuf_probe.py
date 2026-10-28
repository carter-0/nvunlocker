"""Compare RM/CUDA sharing capability reports and try exporting owned memory."""
import ctypes as C
import json
import os
import struct
from ss1_api import Session
from read_gsp_regops import q

s = Session()
try:
    data = bytearray(4 + 70 * 8)
    struct.pack_into('<III', data, 0, 1, 0x3d, 0)
    buf = (C.c_ubyte * len(data)).from_buffer_copy(data)
    req = q.NVOS54_PARAMETERS(hClient=s.root, hObject=s.sub,
        cmd=0x20800102, params=C.addressof(buf), paramsSize=len(data))
    q.ioctl_struct(s.fd, q.NV_ESC_RM_CONTROL, req)
    print(json.dumps({'rm_dmabuf_status': req.status,
                     'rm_dmabuf_supported': struct.unpack_from('<I', bytes(buf), 8)[0]}), flush=True)
finally:
    s.close()

cu = C.CDLL('libcuda.so.1')
def call(name, *args, required=True):
    status = getattr(cu, name)(*args)
    label = C.c_char_p()
    cu.cuGetErrorName(status, C.byref(label))
    print(json.dumps({'api': name, 'status': status,
                     'name': label.value.decode() if label.value else None}), flush=True)
    if required and status:
        raise RuntimeError(name)
    return status

call('cuInit', 0)
for attr in (107, 110, 116, 124):
    value = C.c_int()
    status = cu.cuDeviceGetAttribute(C.byref(value), attr, 0)
    print(json.dumps({'cuda_attribute': attr, 'status': status, 'value': value.value}), flush=True)
ctx = C.c_void_p()
ptr = C.c_uint64()
size = 2 * 1024 * 1024
call('cuDevicePrimaryCtxRetain', C.byref(ctx), 0)
try:
    call('cuCtxSetCurrent', ctx)
    call('cuMemAlloc_v2', C.byref(ptr), C.c_size_t(size))
    call('cuMemsetD32_v2', ptr, C.c_uint32(0x31415926), C.c_size_t(size // 4))
    call('cuCtxSynchronize')
    for flags in (0, 1):
        fd = C.c_int(-1)
        status = call('cuMemGetHandleForAddressRange', C.byref(fd), ptr,
                      C.c_size_t(size), 1, C.c_uint64(flags), required=False)
        print(json.dumps({'export_flags': flags, 'fd': fd.value}), flush=True)
        if status == 0:
            print(json.dumps({'exported_bytes': os.fstat(fd.value).st_size}), flush=True)
            os.close(fd.value)
finally:
    if ptr.value:
        call('cuMemFree_v2', ptr, required=False)
    call('cuDevicePrimaryCtxRelease_v2', 0, required=False)
