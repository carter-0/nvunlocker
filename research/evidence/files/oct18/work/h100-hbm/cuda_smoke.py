import ctypes as C,json
cu=C.CDLL('libcuda.so.1')

def check(name,*args):
    ret=getattr(cu,name)(*args)
    assert ret==0,(name,ret)
check('cuInit',0)
dev=C.c_int();check('cuDeviceGet',C.byref(dev),0)
ctx=C.c_void_p();check('cuDevicePrimaryCtxRetain',C.byref(ctx),dev)
ptr=C.c_uint64()
try:
    check('cuCtxSetCurrent',ctx)
    free=C.c_size_t();total=C.c_size_t();check('cuMemGetInfo_v2',C.byref(free),C.byref(total))
    size=64*1024*1024
    check('cuMemAlloc_v2',C.byref(ptr),C.c_size_t(size))
    check('cuMemsetD8_v2',ptr,C.c_ubyte(0x5a),C.c_size_t(size))
    for off in (0,size-4096):
        buf=(C.c_ubyte*4096)();check('cuMemcpyDtoH_v2',buf,C.c_uint64(ptr.value+off),C.c_size_t(4096))
        assert bytes(buf)==b'\x5a'*4096
    print(json.dumps({'cuda_smoke':'passed','bytes_written':size,'checked':'first and last 4096 bytes',
      'reported_total_bytes':total.value,'free_bytes_before_test':free.value}),flush=True)
finally:
    if ptr.value:check('cuMemFree_v2',ptr)
    check('cuDevicePrimaryCtxRelease_v2',dev)
