import argparse
import json
from pathlib import Path
import struct
import subprocess
import time
from clock_domains_next import Clocks

ap=argparse.ArgumentParser();ap.add_argument('--memory-only',action='store_true');args=ap.parse_args()
c=Clocks();saved=c.control()
assert all(d['offset_khz']==0 and not any(d['voltage_offsets']) for d in c.describe())
root=Path('/root/tensor-unlock/next-clock-frontier');root.mkdir(exist_ok=True)
def run(label,command):
    with (root/(label+'.jsonl')).open('w') as f:
        p=subprocess.Popen(command,stdout=f,stderr=subprocess.STDOUT)
        deadline=time.monotonic()+120
        samples=[]
        try:
            while p.poll() is None:
                if time.monotonic()>deadline:
                    raise RuntimeError('timeout '+label)
                samples.append({'time':time.time(),'khz':c.measure()});time.sleep(.2)
        except BaseException:
            p.kill()
            try:p.wait(timeout=3)
            except subprocess.TimeoutExpired:pass
            raise
        (root/(label+'-clocks.json')).write_text(json.dumps(samples))
        print(label,'exit',p.returncode,flush=True)
        return p.returncode
try:
    cases=[('memory2000',16,2000),('memory2500',16,2500),('memory3000',16,3000)]
    if not args.memory_only: cases=[('core300',1,300),('core450',1,450)]+cases
    for label,mask,mhz in cases:
        modified=bytearray(saved);idx,kind=c.domains[mask];assert kind==0x10
        off=0x3c+idx*0x3c;modified[off+8]=0;struct.pack_into('<i',modified,off+12,mhz*1000)
        c.call(0x2080d01c,modified);assert c.control()==modified
        if run(label,['/root/tensor-unlock/bf16_gemm_probe'] if mask==1 else ['/root/tensor-unlock/path_probe_next']):break
        if mask==16 and run(label+'_vram',['/root/tensor-unlock/memory_check_next','3']):break
        c.call(0x2080d01c,saved);assert c.control()==saved
    c.call(0x2080d01c,saved);assert c.control()==saved
    run('restored',['/root/tensor-unlock/path_probe_next'])
finally:
    c.call(0x2080d01c,saved);assert c.control()==saved
    print('Original clock controls restored.',flush=True);c.close()
