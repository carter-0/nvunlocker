import ctypes as C,json,struct
from pmu_transport import PmuAccess
from read_gsp_regops import q
p=PmuAccess()
try:
 for kind in (1,13,17,18):
  b=(C.c_ubyte*3848)();struct.pack_into('<H',b,0,1);struct.pack_into('<H',b,8,kind)
  if kind in (1,18):struct.pack_into('<I',b,16,0xffffffff)
  ctl=q.NVOS54_PARAMETERS(hClient=p.s.root,hObject=p.s.sub,cmd=0x20801346,params=C.addressof(b),paramsSize=len(b))
  q.ioctl_struct(p.s.fd,q.NV_ESC_RM_CONTROL,ctl)
  print(json.dumps({'kind':kind,'status':ctl.status,'query_status':struct.unpack_from('<I',b,12)[0],'data':bytes(b[16:40]).hex()}))
finally:p.close()
