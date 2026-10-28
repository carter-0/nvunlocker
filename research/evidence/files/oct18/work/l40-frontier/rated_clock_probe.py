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
 class Tdp(C.Structure):
  _fields_=[('client',C.c_uint32),('action',C.c_uint32),('vpstate',C.c_uint32)]
 for i in range(5):
  v=Tdp(client=i)
  try:q.rm_control(fd,root,sub,0x2080206e,v);print('rated_tdp_client',i,'action',v.action,'vpstate',v.vpstate,flush=True)
  except RuntimeError as e:print(str(e),flush=True)
 v=q.NV2080_CTRL_GR_GET_SM_ISSUE_RATE_MODIFIER_PARAMS()
 try:
  q.rm_control(fd,root,sub,0x20801230,v)
  print('issue_rate_modifiers', {k:getattr(v,k) for k in ['imla0','fmla16','dp','fmla32','ffma','imla1','imla2','imla3','imla4']},flush=True)
 except RuntimeError as e:print(str(e),flush=True)
finally:
 q.rm_free(fd,root,dev,sub);q.rm_free(fd,root,root,dev)
 q.rm_free(fd,root,0,root);os.close(devfd);os.close(fd)
