#!/usr/bin/env python3
import ctypes as C,os,struct,subprocess,time,json
from pathlib import Path
import query_rates_v2_throttle as q
fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
root=q.rm_alloc(fd,0,0,q.NV01_ROOT_CLIENT,None)
devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
q.ioctl_struct(devfd,q.NV_ESC_REGISTER_FD,C.c_int(fd))
dev=q.rm_alloc(fd,root,root,q.NV01_DEVICE_0,q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=root,vaMode=0))
sub=q.rm_alloc(fd,root,dev,q.NV20_SUBDEVICE_0,q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
inputs=[x for x in Path('/tmp/l40-clock-retry/app2400-full.log').read_text().splitlines() if 'before cmd=2080a0a6' in x]
seed=bytes.fromhex(inputs[0].split('data=')[1]);assert len(seed)==34720
Buf=C.c_ubyte*len(seed)
def get():
 b=Buf.from_buffer_copy(seed);q.rm_control(fd,root,sub,0x2080a0a6,b);return bytes(b)
def set_table(data):q.rm_control(fd,root,sub,0x2080e0a6,Buf.from_buffer_copy(data))
original=get();Path('/tmp/l40-clock-retry/vpstate-original.bin').write_bytes(original)
n=C.CDLL('libnvidia-ml.so.1');h=C.c_void_p();assert n.nvmlInit_v2()==0;assert n.nvmlDeviceGetHandleByIndex_v2(0,C.byref(h))==0
changed=False
try:
 for slots in [(0,1,3)]:
  data=bytearray(original)
  for slot in slots:
   for address in (0x2e+136*slot,0x30+136*slot):
    assert struct.unpack_from('<H',data,address)[0]==2490
    struct.pack_into('<H',data,address,2520)
  print('request_vpstate_slots',slots,flush=True)
  changed=True
  try:set_table(data)
  except RuntimeError as e:print('set_failed',str(e),flush=True);continue
  actual=get();print('readback',[(slot,struct.unpack_from('<HH',actual,0x2e+136*slot)) for slot in slots],flush=True)
  for delta in (0,30):
   assert n.nvmlDeviceSetGpcClkVfOffset(h,delta)==0
   time.sleep(2)
   subprocess.run(['/tmp/l40-frontier/clock_measure','0',str(delta)],check=True)
  assert n.nvmlDeviceSetGpcClkVfOffset(h,30)==0
  for label,args in [('native',['./precision_cycles_probe','8','8191','3']),('extra',['./extra_jit'])]:
   result=subprocess.run(args,cwd='/opt/l40-unlock',capture_output=True,text=True,check=True)
   Path('/tmp/l40-clock-retry/2520-'+label+'.jsonl').write_text(result.stdout)
   rows=[json.loads(line) for line in result.stdout.splitlines()]
   if label=='extra':print(result.stdout,flush=True)
   else:
    import statistics
    rows=[x for x in rows if x.get('test')=='direct_sample'][2:]
    print('native2520',{key:statistics.median(x['tflops_dense'] for x in rows if x['mode']==key) for key in ['f16_f16','f16_f32','bf16_f32','tf32_f32']},flush=True)
  set_table(original)
finally:
 n.nvmlDeviceSetGpcClkVfOffset(h,0);n.nvmlDeviceResetGpuLockedClocks(h)
 if changed:set_table(original)
 n.nvmlShutdown()
 q.rm_free(fd,root,dev,sub);q.rm_free(fd,root,root,dev);q.rm_free(fd,root,0,root);os.close(devfd);os.close(fd)
 print('restored_original_vpstate_table',flush=True)
