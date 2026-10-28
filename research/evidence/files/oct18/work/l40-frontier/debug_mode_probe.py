#!/usr/bin/env python3
import ctypes as C
import os
import query_rates_v2_throttle as q

fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
root=q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,C.c_int(fd))
alloc=q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,
 vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
dev=q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,alloc)
sub=q.rm_alloc(fd,root,dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
try:
 value=C.c_uint32()
 q.rm_control(fd,root,sub,0x20800144,value)
 print('Public GPU debug mode:',value.value,flush=True)
 if value.value==1:
  value.value=2
  q.rm_control(fd,root,sub,0x20800143,value)
  q.rm_control(fd,root,sub,0x20800144,value)
  print('Disabled public GPU debug mode:',value.value,flush=True)
finally:
 q.rm_free(fd,root,dev,sub);q.rm_free(fd,root,root,dev)
 q.rm_free(fd,root,0,root);os.close(devfd);os.close(fd)
