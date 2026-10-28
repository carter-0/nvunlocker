"""Ask the installed unmodified nvJPEG library for hardware backend support."""
import ctypes as C
import json

cu = C.CDLL('libcuda.so.1')
assert cu.cuInit(0) == 0
nv = C.CDLL('/usr/local/cuda/lib64/libnvjpeg.so')
for backend in (0, 3, 5):
    handle = C.c_void_p()
    status = nv.nvjpegCreateEx(backend, None, None, 0, C.byref(handle))
    row = {'backend': backend, 'create_status': status}
    if status == 0:
        try:
            engines, cores = C.c_uint(), C.c_uint()
            row['info_status'] = nv.nvjpegGetHardwareDecoderInfo(
                handle, C.byref(engines), C.byref(cores))
            row['engines'] = engines.value
            row['cores_per_engine'] = cores.value
        finally:
            row['destroy_status'] = nv.nvjpegDestroy(handle)
    print(json.dumps(row), flush=True)
