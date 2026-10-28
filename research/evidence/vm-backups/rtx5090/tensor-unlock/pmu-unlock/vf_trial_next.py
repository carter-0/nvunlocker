"""Try a bounded GPC curve, then restore its complete preimage."""
import argparse
import ctypes as C
import json
import struct
import subprocess
import time
from pathlib import Path
from vf_curve_next import Curve

ap=argparse.ArgumentParser()
ap.add_argument('--offset',type=int,choices=[300,375,450,525,600],required=True)
ap.add_argument('--fast-memory',action='store_true')
args=ap.parse_args()
v=Curve(); c=v.c
domain_original=c.control()
original=v.control(); status=v.status(); rows=v.rows(status,original)
assert all(d['offset_khz']==0 and not any(d['voltage_offsets']) for d in c.describe())
assert all(r['offset_khz']==0 for r in rows)
assert v.indices==list(range(648))
assert all(r['type']==17 and r['valid']=='0x1111' for r in rows[:127])
root=Path('/root/tensor-unlock/next-vf-trial-'+str(args.offset)+('-fast' if args.fast_memory else ''));root.mkdir(exist_ok=True)
nv=C.CDLL('libnvidia-ml.so.1');assert nv.nvmlInit_v2()==0
dev=C.c_void_p();assert nv.nvmlDeviceGetHandleByIndex_v2(0,C.byref(dev))==0
def run(label):
    samples=[]
    with (root/(label+'.jsonl')).open('w') as f:
        p=subprocess.Popen(['/root/tensor-unlock/bf16_gemm_probe'],stdout=f)
        deadline=time.monotonic()+90
        try:
            while p.poll() is None:
                assert time.monotonic()<deadline,'benchmark timeout'
                watts=C.c_uint();temp=C.c_uint();reasons=C.c_ulonglong()
                assert nv.nvmlDeviceGetPowerUsage(dev,C.byref(watts))==0
                assert nv.nvmlDeviceGetTemperature(dev,0,C.byref(temp))==0
                assert nv.nvmlDeviceGetCurrentClocksThrottleReasons(dev,C.byref(reasons))==0
                samples.append(dict(time=time.time(),khz=c.measure(),watts=watts.value/1000,
                                    temperature=temp.value,clock_reasons=hex(reasons.value)))
                time.sleep(.1)
        except BaseException:
            p.kill()
            try:p.wait(timeout=3)
            except subprocess.TimeoutExpired:pass
            raise
        assert p.returncode==0,(label,p.returncode)
    (root/(label+'-clocks.json')).write_text(json.dumps(samples))
    print(label,'passed',flush=True)
try:
    c.call(0x2080d024,original)
    assert v.control()==original,'no-op changed control'
    run('baseline')
    rows=v.rows(control=original)
    (root/'baseline-curve.json').write_text(json.dumps(rows,indent=2))
    modified=bytearray(original)
    for r in rows[:127]:
        f=r['frequency_mhz']
        # Leave idle points intact, ramp to the requested shift at 1.5 GHz,
        # and avoid raising the top end beyond the previously exercised clocks.
        delta=round(args.offset*max(0,min(1,(f-500)/1000)))
        delta=max(0,min(delta,3150-f))
        struct.pack_into('<i',modified,0x108+r['index']*16+8,delta*1000)
    c.call(0x2080d024,modified)
    actual=v.control();assert actual==modified,'curve request not retained'
    newrows=v.rows(control=actual)
    (root/'curve.json').write_text(json.dumps(newrows,indent=2))
    # Frequency-indexed memory/PCIe points can change their computed voltage
    # as other domains move. Source voltage is fixed for the GPC F(V) bank.
    assert all(newrows[i]['source_voltage_uv']==rows[i]['source_voltage_uv'] for i in range(127))
    assert all(newrows[i]['total_voltage_offset_uv']==0 for i in range(127))
    # STATUS folds requests onto the 7.5 MHz clock grid. CONTROL retains
    # exact kHz, so allow one grid step in the physical curve, not in readback.
    assert all(abs(newrows[i]['total_offset_khz']-rows[i]['total_offset_khz']-
                   newrows[i]['offset_khz'])<=8000 for i in range(127)), 'curve not adopted'
    assert newrows[65]['frequency_mhz']>rows[65]['frequency_mhz']+args.offset-8
    assert all(newrows[i]['frequency_mhz']<=newrows[i+1]['frequency_mhz'] for i in range(126))
    print('curve accepted and adopted',args.offset,flush=True)
    if args.fast_memory:
        domain=bytearray(domain_original)
        for mask,mhz in ((2,150),(16,3000)):
            idx,kind=c.domains[mask];assert kind==0x10
            off=0x3c+idx*0x3c;domain[off+8]=0
            struct.pack_into('<i',domain,off+12,mhz*1000)
        c.call(0x2080d01c,domain);assert c.control()==domain
        for label,command in [('vram',['/root/tensor-unlock/memory_check_next','8']),
                              ('copy',['/root/tensor-unlock/path_probe_next']),
                              ('native',['/root/tensor-unlock/precision_cycles_probe','4','8191','1'])]:
            with (root/(label+'.jsonl')).open('w') as f:
                subprocess.run(command,stdout=f,check=True,timeout=30)
            print(label,'passed',flush=True)
    run('curve')
    if args.fast_memory:
        c.call(0x2080d01c,domain_original);assert c.control()==domain_original
    c.call(0x2080d024,original);assert v.control()==original
    run('restored')
finally:
    c.call(0x2080d01c,domain_original)
    c.call(0x2080d024,original)
    assert v.control()==original
    print('Original curve restored.',flush=True)
    nv.nvmlShutdown();v.close()
