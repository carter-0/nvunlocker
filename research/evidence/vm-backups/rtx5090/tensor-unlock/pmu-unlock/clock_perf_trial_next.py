"""Short restored A/B trials of core/memory offsets with checked workloads."""
import argparse
import ctypes as C
import json
from pathlib import Path
import struct
import subprocess
import time
from clock_domains_next import Clocks

nv=C.CDLL('libnvidia-ml.so.1');assert nv.nvmlInit_v2()==0
dev=C.c_void_p();assert nv.nvmlDeviceGetHandleByIndex_v2(0,C.byref(dev))==0
def telemetry():
    out={}
    for key,fn in [('power_mw','nvmlDeviceGetPowerUsage'),('power_limit_mw','nvmlDeviceGetPowerManagementLimit')]:
        v=C.c_uint();r=getattr(nv,fn)(dev,C.byref(v));out[key]=v.value if r==0 else None
    temp=C.c_uint();r=nv.nvmlDeviceGetTemperature(dev,0,C.byref(temp));out['temperature_c']=temp.value if r==0 else None
    return out

ap=argparse.ArgumentParser();ap.add_argument('--larger',action='store_true');args=ap.parse_args()
c=Clocks();saved=c.control()
assert all(d['offset_khz']==0 and not any(d['voltage_offsets']) for d in c.describe())
core,mem=(300,1500) if args.larger else (150,500)
root=Path('/root/tensor-unlock/next-clock-perf'+('-larger' if args.larger else ''));root.mkdir(exist_ok=True)
(root/'control-before.bin').write_bytes(saved)
try:
    for label,offsets in [('baseline',{}),('core'+str(core),{1:core}),('restored',{}),('memory'+str(mem),{16:mem}),('restored2',{}),('combined',{1:core,16:mem}),('restored3',{})]:
        modified=bytearray(saved)
        for mask,mhz in offsets.items():
            index,kind=c.domains[mask];assert kind==0x10
            off=0x3c+index*0x3c;modified[off+8]=0
            struct.pack_into('<i',modified,off+12,mhz*1000)
        c.call(0x2080d01c,modified);assert c.control()==modified
        samples=[]
        with (root/(label+'.jsonl')).open('w') as output:
            for repeat in range(2):
                p=subprocess.Popen(['/root/tensor-unlock/path_probe_next'],stdout=output)
                deadline=time.monotonic()+45
                while p.poll() is None:
                    if time.monotonic()>deadline:
                        p.kill();p.wait();raise RuntimeError('benchmark timeout')
                    t=telemetry();assert t['power_limit_mw']==600000
                    samples.append({'time':time.time(),'khz':c.measure(),**t})
                    time.sleep(.10)
                assert p.returncode==0,p.returncode
        (root/(label+'-clocks.json')).write_text(json.dumps(samples))
        print(label,(root/(label+'.jsonl')).read_text(),flush=True)
finally:
    c.call(0x2080d01c,saved);assert c.control()==saved
    print('Original clock controls restored exactly.',flush=True)
    c.close();nv.nvmlShutdown()
