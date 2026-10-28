import ctypes as C, mmap, os, sys, struct
sys.path.insert(0,'/root/tensor-unlock')
from ss1_api import Session
from read_gsp_regops import q, RegOp, RegParams
s=Session()
port=0 if '--port0' in sys.argv else 3
ctrl=0x8f41c0+8*port
data=ctrl+4
fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDONLY|os.O_SYNC)
m=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
v=memoryview(m).cast('I')
def batch(spec):
 a=(RegOp*len(spec))()
 for r,(addr,value) in zip(a,spec):
  r.regOffset=addr
  if value is not None:
   assert addr==ctrl
   r.regOp=1;r.regValueLo=value;r.regAndNMaskLo=0xffffffff
 p=RegParams(regOpCount=len(a),regOps=C.addressof(a))
 r=q.NVOS54_PARAMETERS(hClient=s.root,hObject=s.sub,cmd=0x20800122,params=C.addressof(p),paramsSize=C.sizeof(p))
 q.ioctl_struct(s.fd,q.NV_ESC_RM_CONTROL,r)
 return r.status,a
old=v[ctrl//4]
assert old>>16!=0xbadf
try:
 live=v[0x8f41c0//4]
 assert live>>16!=0xbadf
 offset=max(0,((live&0xfffffc)-64)&~3)
 assert offset+64<=0x3b000
 print('port0-cursor',hex(live),'port',port,'old',hex(old),'sample',hex(offset),flush=True)
 status,ops=batch([(ctrl,0x02000000|offset),(ctrl,None)]+[(data,None)]*16+[(ctrl,None),(ctrl,old),(ctrl,None)])
 print('status',hex(status),'ops',[(hex(o.regOffset),o.regStatus,hex(o.regValueLo)) for o in ops],flush=True)
finally:
 actual=v[ctrl//4]
 if actual!=old:batch([(ctrl,old)])
 print('restored',hex(v[ctrl//4]),flush=True)
 v.release();m.close();os.close(fd);s.close()
