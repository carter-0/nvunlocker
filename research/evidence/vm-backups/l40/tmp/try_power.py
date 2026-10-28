import ctypes as C
n=C.CDLL('libnvidia-ml.so.1');n.nvmlErrorString.restype=C.c_char_p
h=C.c_void_p();assert n.nvmlInit_v2()==0;assert n.nvmlDeviceGetHandleByIndex_v2(0,C.byref(h))==0
old=C.c_uint();assert n.nvmlDeviceGetPowerManagementLimit(h,C.byref(old))==0
r=n.nvmlDeviceSetPowerManagementLimit(h,350000)
print('direct NVML request 350W:',r,n.nvmlErrorString(r).decode(),flush=True)
for name in ['nvmlDeviceGetPowerManagementLimit','nvmlDeviceGetEnforcedPowerLimit']:
 v=C.c_uint();r=n.__getattr__(name)(h,C.byref(v));print(name,r,v.value/1000,'W',flush=True)
r=n.nvmlDeviceSetPowerManagementLimit(h,old.value);print('restore power:',r,n.nvmlErrorString(r).decode(),flush=True)
n.nvmlShutdown()
