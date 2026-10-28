#!/usr/bin/env python3
"""Single bounded read-only ROM RPC on documented GB202 FSP MNOC port 1."""
import hashlib,json,mmap,os,pathlib,struct,sys,time
from types import SimpleNamespace
sys.path.insert(0,'/root/tensor-unlock/gpu-admin-tools')
from nvidia_gpu_tools import FspRpc
from gpu.fsp_mctp import MctpHeader,MctpMessageHeader
from gpu.error import GpuError,GpuPollTimeout
BDF='0000:00:07.0';BASE=pathlib.Path('/sys/bus/pci/devices')/BDF
for name,value in dict(vendor=0x10de,device=0x2b85,subsystem_vendor=0x1043,subsystem_device=0x89e3).items():
 assert int((BASE/name).read_text(),16)==value,(name,'identity mismatch')
def emit(**kw):print(json.dumps(kw,sort_keys=True),flush=True)
class Device:
 def __init__(self):
  self.f=os.open(BASE/'resource0',os.O_RDWR|os.O_SYNC);self.m=mmap.mmap(self.f,0x900000,access=mmap.ACCESS_WRITE);self.v=memoryview(self.m).cast('I');self.writes=[];self.index=0
 def __str__(self):return 'authorized GB202'
 def read(self,a):
  if a%4:raise ValueError('unaligned')
  x=self.v[a//4]
  if x&0xffff0000==0xbadf0000:raise GpuError(f'bad register {a:#x}={x:#x}')
  return x
 def read_bad_ok(self,a):return self.read(a)
 def write(self,a,x):
  allowed=[(0x8f1f90,0x00100014)]+[(0x8f1f94,w) for w in packet]
  if self.index>=len(allowed) or (a,x)!=allowed[self.index]:raise RuntimeError(f'unexpected write {a:#x}={x:#x}')
  self.writes.append((a,x));self.index+=1;self.v[a//4]=x
 def poll_register(self,name,offset,value,timeout,mask=0xffffffff,sleep_interval=.001,**kw):
  deadline=time.monotonic()+timeout
  while True:
   got=self.read(offset)
   if got&mask==value&mask:return got
   if time.monotonic()>=deadline:raise GpuPollTimeout(f'{name} {offset:#x}={got:#x} wanted {value:#x}/{mask:#x}')
   time.sleep(sleep_interval)
 def state(self):return {hex(a):hex(self.read(a)) for a in [0x8f1f04,0x8f1f84,0x8f1f10,0x8f1f90]}
 def close(self):self.v.release();self.m.close();os.close(self.f)
h=MctpHeader();h.seid=1;mh=MctpMessageHeader();mh.nvdm_type=0x1a
packet=[h.to_int(),mh.to_int(),0,64,0]
d=Device();error=None
try:
 pre=d.state();emit(event='pre',registers=pre,packet=[hex(w) for w in packet])
 if d.read(0x8f1f10)&(1<<24):raise RuntimeError('port1 pending outgoing message')
 if not d.read(0x8f1f90)&(1<<24):raise RuntimeError('port1 receiver not ready')
 rpc=FspRpc(SimpleNamespace(device=d),'mnoc',1)
 result=rpc.rom_read_nvdm(0,64,receive_ready_timeout=2)
 if len(result)!=16:raise RuntimeError(f'expected16dwords got{len(result)}')
 raw=b''.join(struct.pack('<I',w) for w in result)
 out=pathlib.Path('/root/tensor-unlock/vbios-comparison/fsp-port1-rom-first64.bin');out.write_bytes(raw)
 emit(event='rom_read_success',size=len(raw),head=raw.hex(),sha256=hashlib.sha256(raw).hexdigest())
except Exception as e:error=e;emit(event='error',type=type(e).__name__,detail=str(e))
finally:
 emit(event='post',registers=d.state(),writes=[(hex(a),hex(x)) for a,x in d.writes]);d.close()
if error:raise SystemExit(2)
