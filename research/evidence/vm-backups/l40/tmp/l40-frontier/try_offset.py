import ctypes as C,json,subprocess,time,sys
n=C.CDLL('libnvidia-ml.so.1');n.nvmlErrorString.restype=C.c_char_p
h=C.c_void_p();assert n.nvmlInit_v2()==0;assert n.nvmlDeviceGetHandleByIndex_v2(0,C.byref(h))==0
before=C.c_int();assert n.nvmlDeviceGetGpcClkVfOffset(h,C.byref(before))==0
rc=n.nvmlDeviceSetGpcClkVfOffset(h,30)
print('set +30 MHz:',rc,n.nvmlErrorString(rc).decode(),flush=True)
after=C.c_int();q=n.nvmlDeviceGetGpcClkVfOffset(h,C.byref(after));print('read offset:',q,after.value,flush=True)
if rc==0:
 try:
  with open('/tmp/l40-unlock/offset-plus30.csv','w') as f:
   sampler=subprocess.Popen(['nvidia-smi','--query-gpu=timestamp,clocks.sm,power.draw,power.limit','--format=csv','-lms','100'],stdout=f)
   try:
    with open('/tmp/l40-unlock/offset-plus30.jsonl','w') as out:
     for _ in range(3): subprocess.run(['/tmp/l40-unlock/extra_jit'],cwd='/tmp/l40-unlock',stdout=out,check=True)
   finally:sampler.terminate();sampler.wait()
 finally:
  rr=n.nvmlDeviceSetGpcClkVfOffset(h,before.value);print('restore offset:',rr,n.nvmlErrorString(rr).decode(),flush=True)
n.nvmlShutdown()
