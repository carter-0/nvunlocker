#!/usr/bin/env python3
"""Volatile L40 performance selectors. Initialize CUDA before changing them."""
import ctypes as C
import json
import mmap
import os
import struct
import subprocess
import statistics
import sys
from pathlib import Path
BASE=Path('/sys/bus/pci/devices/0000:01:00.0')
EXPECTED={'vendor':'0x10de','device':'0x26b5','subsystem_vendor':'0x10de','subsystem_device':'0x169d'}
TARGETS={"enabled-raw":(0x88888888,8),'enabled':(0x88888888,8),'stock':(0x67813188,0),'stock-raw':(0x67813188,0)}
actual={key:(BASE/key).read_text().strip() for key in EXPECTED}
if actual!=EXPECTED: raise SystemExit('Unexpected physical GPU: '+repr(actual))
mode=sys.argv[1] if len(sys.argv)==2 else 'read'
if mode not in [*TARGETS,'read','mask']: raise SystemExit('Expected enabled, stock, read, or mask')
lib=None; ctx=C.c_void_p()
def check(rc):
 if rc: raise RuntimeError('CUDA error '+str(rc))
try:
 if mode.endswith('-raw') and Path('/sys/module/nvidia').exists(): raise SystemExit('Unload the driver first')
 if mode in TARGETS and not mode.endswith('-raw'):
  lib=C.CDLL('libcuda.so.1')
  check(lib.cuInit(0)); check(lib.cuCtxCreate_v2(C.byref(ctx),0,0))
  root=Path(__file__).resolve().parent.parent
  # Materialize compute engines with stock selectors before overriding anything.
  with (root/'stock-initialization-warmup.jsonl').open('wb') as out:
   subprocess.run([str(root/'precision_cycles_probe'),'8','8191','1'],stdout=out,check=True)
   subprocess.run([str(root/'extra_jit')],cwd=root,stdout=out,check=True)
 fd=os.open(BASE/'resource0',(os.O_RDWR if mode in TARGETS else os.O_RDONLY)|os.O_SYNC)
 try:
  with mmap.mmap(fd,0x824000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|(mmap.PROT_WRITE if mode in TARGETS else 0)) as bar:
   def read(a): return struct.unpack_from('<I',bar,a)[0]
   before=(read(0x82381c),read(0x823820)); mask=read(0x823804)
   if mode=='mask': print(hex(mask))
   else:
    if mode in TARGETS:
     if mask!=0xffffffff: raise RuntimeError('Access mask is closed; bootstrap first')
     target=TARGETS[mode]
     for a,v in [(0x823820,target[1]),(0x82381c,target[0])]:
      C.c_uint32.from_buffer(bar,a).value=v
      if read(a)!=v: raise RuntimeError('Selector readback failed')
    if mode=='enabled':
     root=Path(__file__).resolve().parent.parent
     for attempt in range(4):
      C.c_uint32.from_buffer(bar,0x823820).value=8
      C.c_uint32.from_buffer(bar,0x82381c).value=0x88888888
      output=subprocess.check_output([str(root/'precision_cycles_probe'),'8','8191','1'])
      (root/f'enabled-validation-{attempt}.jsonl').write_bytes(output)
      rows=[json.loads(line) for line in output.splitlines()]
      rates={name:statistics.median(x['observed_sm_span_flops_per_cycle'] for x in rows if x.get('test')=='direct_sample' and x.get('mode')==name) for name in ['f16_f16','f16_f32','bf16_f32','tf32_f32']}
      extra=subprocess.check_output([str(root/'extra_jit')],cwd=root)
      (root/f'enabled-extra-{attempt}.jsonl').write_bytes(extra)
      irates={x['type']:x['dense_teraops'] for x in map(json.loads,extra.splitlines())}
      if all(rates[n]>800 for n in ['f16_f16','f16_f32','bf16_f32']) and rates['tf32_f32']>400 and irates['int8_s32']>600 and irates['int4_s32']>1200:
       print(json.dumps({'validation_attempt':attempt,'native_flops_per_sm_cycle':rates,'extra_rates':irates}),flush=True)
       break
     else: raise RuntimeError('Complete faster state did not validate')
    after=(read(0x82381c),read(0x823820))
    print(json.dumps({'mode':mode,'identity':actual,'mask':hex(mask),'before':[hex(x) for x in before],'after':[hex(x) for x in after]}))
 finally: os.close(fd)
finally:
 if lib is not None and ctx.value: check(lib.cuCtxDestroy_v2(ctx))
