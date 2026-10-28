import ctypes as C,json
n=C.CDLL('libnvidia-ml.so.1');n.nvmlErrorString.restype=C.c_char_p
h=C.c_void_p()
def call(name,*args):
 try:r=getattr(n,name)(*args)
 except AttributeError:print(name,'missing');return -1
 print(name,r,n.nvmlErrorString(r).decode(),flush=True);return r
assert call('nvmlInit_v2')==0
assert call('nvmlDeviceGetHandleByIndex_v2',0,C.byref(h))==0
for name in ['nvmlDeviceGetGpcClkVfOffset','nvmlDeviceGetMemClkVfOffset']:
 v=C.c_int();r=call(name,h,C.byref(v))
 if r==0: print('offset',v.value)
for name in ['nvmlDeviceGetGpcClkMinMaxVfOffset','nvmlDeviceGetMemClkMinMaxVfOffset']:
 lo=C.c_int();hi=C.c_int();r=call(name,h,C.byref(lo),C.byref(hi))
 if r==0: print('range',lo.value,hi.value)
lo=C.c_uint();hi=C.c_uint();r=call('nvmlDeviceGetMinMaxClockOfPState',h,0,0,C.byref(lo),C.byref(hi))
if r==0:print('pstate0 graphic clocks',lo.value,hi.value)
call('nvmlShutdown')
