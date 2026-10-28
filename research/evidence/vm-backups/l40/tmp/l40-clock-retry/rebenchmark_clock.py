import ctypes as C,json,statistics,subprocess
from pathlib import Path
n=C.CDLL('libnvidia-ml.so.1');h=C.c_void_p()
assert n.nvmlInit_v2()==0
assert n.nvmlDeviceGetHandleByIndex_v2(0,C.byref(h))==0
out=Path('/tmp/l40-clock-retry');summaries=[];success=False
try:
 for mhz in (2490,2520,2490):
  subprocess.run(['python3','/opt/l40-power-unlock/clock-limit.py',str(mhz)],check=True)
  assert n.nvmlDeviceSetGpuLockedClocks(h,mhz,mhz)==0
  timing=subprocess.check_output(['/tmp/l40-frontier/clock_measure','observe'],text=True)
  print(timing,flush=True)
  values={};checked=0
  for rep in range(3):
   for name,args in [('native',['./precision_cycles_probe','8','8191','3']),('extra',['./extra_jit'])]:
    result=subprocess.run(args,cwd='/opt/l40-unlock',text=True,capture_output=True,check=True)
    (out/f'paired-{len(summaries)}-{mhz}-{name}-{rep}.jsonl').write_text(result.stdout)
    rows=[json.loads(line) for line in result.stdout.splitlines()]
    if name=='native':
     assert next(x for x in rows if x.get('test')=='precision_sentinel')['f32_max_abs_error']==0
     for row in [x for x in rows if x.get('test')=='direct_sample'][2:]:
      values.setdefault(row['mode'],[]).append(row['tflops_dense']);checked+=row['checked_elements']
    else:
     for row in rows:
      assert row['errors']==0
      values.setdefault(row['type'],[]).append(row['dense_teraops']);checked+=row['checked_elements']
  summary={'clock_mhz':mhz,'rates':{k:statistics.median(v) for k,v in values.items()},'checked_elements':checked}
  summaries.append(summary);print(json.dumps(summary),flush=True)
 success=True
finally:
 n.nvmlDeviceResetGpuLockedClocks(h)
 subprocess.run(['python3','/opt/l40-power-unlock/clock-limit.py','2520' if success else '2490'],check=True)
 n.nvmlShutdown()
(out/'paired-clock-summary.json').write_text(json.dumps(summaries,indent=2)+'\n')
