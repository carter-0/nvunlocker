import argparse
import json
from pathlib import Path
import struct
import subprocess
import time
from clock_domains_next import Clocks

ap=argparse.ArgumentParser();ap.add_argument('--fast-profile',action='store_true');args=ap.parse_args()
c=Clocks();saved=c.control()
assert all(d['offset_khz']==0 and not any(d['voltage_offsets']) for d in c.describe())
root=Path('/root/tensor-unlock/next-profile-validation'+('-fast' if args.fast_profile else ''));root.mkdir(exist_ok=True)
def run(label,command,limit=120):
    samples=[]
    with (root/(label+'.jsonl')).open('w') as f:
        p=subprocess.Popen(command,stdout=f)
        deadline=time.monotonic()+limit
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
        assert p.returncode==0,(label,p.returncode)
    (root/(label+'-clocks.json')).write_text(json.dumps(samples))
    print(label,'passed',flush=True)
try:
    run('baseline_bf16',['/root/tensor-unlock/bf16_gemm_probe'])
    modified=bytearray(saved)
    offsets=((1,300),(2,150),(16,3000)) if args.fast_profile else ((1,300),(16,1500))
    for mask,mhz in offsets:
        idx,kind=c.domains[mask];assert kind==0x10
        off=0x3c+idx*0x3c;modified[off+8]=0;struct.pack_into('<i',modified,off+12,mhz*1000)
    c.call(0x2080d01c,modified);assert c.control()==modified
    run('profile_vram',['/root/tensor-unlock/memory_check_next','8'])
    run('profile_copy',['/root/tensor-unlock/path_probe_next'])
    run('profile_bf16',['/root/tensor-unlock/bf16_gemm_probe'])
    c.call(0x2080d01c,saved);assert c.control()==saved
    run('restored_bf16',['/root/tensor-unlock/bf16_gemm_probe'])
    run('restored_copy',['/root/tensor-unlock/path_probe_next'])
finally:
    c.call(0x2080d01c,saved);assert c.control()==saved
    print('Original clock controls restored.',flush=True);c.close()
