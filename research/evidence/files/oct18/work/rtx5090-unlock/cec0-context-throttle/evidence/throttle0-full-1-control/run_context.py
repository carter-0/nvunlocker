"""One fresh normal NVK context; exact native payload checks for every launch."""
from __future__ import annotations
import argparse, hashlib, json, math, os, statistics, struct, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
MODES = ('h16','h32','b32','t32','ffma')
PIN = 'ae0d6439cd82fbfd7b6e67a915d134f6b0869b73'
UUID = 'GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea'
MARKER = 0x51a7e00d

def sha(b): return hashlib.sha256(b).hexdigest()
def dump(path, obj):
    temp = path.with_suffix(path.suffix+'.tmp'); temp.write_text(json.dumps(obj,indent=2)+'\n'); temp.replace(path)
def smi():
    names='uuid,pci.bus_id,name,driver_version,clocks.current.sm,clocks.current.memory,temperature.gpu,power.draw,pstate'
    r=subprocess.run(['nvidia-smi','--query-gpu='+names,'--format=csv,noheader,nounits'],capture_output=True,text=True,timeout=5,check=True)
    line=r.stdout.strip()
    if not line.startswith(UUID+','): raise RuntimeError('GPU identity mismatch: '+line)
    return {'fields':names.split(','),'csv':line,'monotonic_ns':time.monotonic_ns()}

def validate(raw: bytes, mode: str, blocks: int, iters: int, sentinel: bool=False):
    if len(raw)!=(2048 if sentinel else blocks*8216)+64: raise ValueError('Raw output length mismatch')
    count=512 if sentinel else blocks*2048
    payload=raw[:count*4]
    if raw[-64:] != b'\xa5'*64: raise ValueError('Tail canary altered')
    for i,(v,) in enumerate(struct.iter_unpack('<f',payload)):
        if sentinel: expected=1024.0 if mode=='h16' else 1025.00390625
        else:
            chain=(i//4)%4; thread=(i//16)%128
            divisor=512 if mode=='t32' else 4096 if mode=='ffma' else 256
            expected=iters*(2**chain)*(1+(thread&1) if mode=='ffma' else 1)/divisor
        if not math.isfinite(v) or v != expected: raise ValueError(f'{mode} value[{i}]={v}, expected {expected}')
    result={'values_verified':count,'numerical_sha256':sha(payload),'tail_verified':True}
    if sentinel: return result
    grouped={}; timings=[]
    for cta,(start,end,sm,marker) in enumerate(struct.iter_unpack('<QQII',raw[count*4:-64])):
        if marker!=MARKER or start==0 or end<=start: raise ValueError(f'Invalid CTA timing {cta}: {start},{end},{sm},{marker:#x}')
        grouped.setdefault(sm,[]).append((start,end)); timings.append([start,end,sm,marker])
    if len(grouped)>170: raise ValueError('More active SM IDs than physical device')
    spans={str(sm):max(e for s,e in arr)-min(s for s,e in arr) for sm,arr in grouped.items()}
    flops_iter=32768 if mode=='t32' else 4096 if mode=='ffma' else 65536
    result.update(cta_timings=timings,sm_spans_cycles=spans,sm_blocks={str(sm):len(arr) for sm,arr in grouped.items()},
                  participating_sms=len(grouped),flops_per_iteration_per_cta=flops_iter,
                  measured_flops_per_summed_sm_cycle=blocks*iters*flops_iter/sum(spans.values()))
    return result

def main():
    p=argparse.ArgumentParser();p.add_argument('--out',type=Path,required=True)
    p.add_argument('--throttle',type=int,choices=(0,1));p.add_argument('--blocks',type=int,default=680)
    p.add_argument('--iters',type=int,default=8191);p.add_argument('--samples',type=int,default=5)
    p.add_argument('--warmup',type=int,default=2);p.add_argument('--smoke',action='store_true');a=p.parse_args()
    if a.out.exists(): raise RuntimeError('Output directory must be new')
    if not 1<=a.blocks<=2720 or not 1<=a.samples<=9 or not 0<=a.warmup<=3: raise ValueError('Bound exceeded')
    if not 255<=a.iters<=65535 or a.iters%256!=255: raise ValueError('Iterations must equal255mod256 within bounded range')
    if os.environ.get('DEV')!='NVK+NV:CC': raise RuntimeError('DEV must force normal NVK+NV:CC')
    if (HERE/'TINYGRAD_COMMIT').read_text().strip()!=PIN: raise RuntimeError('Wrong tinygrad pin')
    # Require a successful offline cubin audit and unchanged source/cubin manifest before opening the GPU.
    audit=json.loads((HERE/'build'/'audit.json').read_text())
    if audit.get('passed') is not True: raise RuntimeError('CUBIN audit did not pass')
    for name,digest in audit['hashes'].items():
        if sha((HERE/name).read_bytes())!=digest: raise RuntimeError('Source/CUBIN changed after audit: '+name)
    a.out.mkdir(parents=True);meta={'args':vars(a)|{'out':str(a.out)},'start_ns':time.monotonic_ns(),'smi_before':smi(),'samples':[]}
    dump(a.out/'result.json',meta)
    sys.path.insert(0,str(HERE))
    from native_cubin import native_call,set_throttle_sm
    from tinygrad.device import Buffer,BufferSpec,Device
    from tinygrad.dtype import dtypes
    from tinygrad.engine.realize import time_call
    from tinygrad.uop.ops import UOp
    from tinygrad.runtime import ops_nv
    dev=Device['NV']
    if dev.arch!='sm_120' or not isinstance(dev.iface,ops_nv.NVKIface) or isinstance(dev.iface,ops_nv.MOCKIface) or dev.iface.compute_class!=0xcec0:
        raise RuntimeError('Wrong arch, interface or compute class')
    meta['device']={'arch':dev.arch,'iface':type(dev.iface).__name__,'compute_class':hex(dev.iface.compute_class)}
    resources=[]
    try:
        # Build timer generators up front; first next() performs program load and a verified warm launch.
        specs=[(m,True) for m in ('h16','h32','b32')]+[(m,False) for m in (('h32','ffma') if a.smoke else MODES)]
        for mode,sentinel in specs:
            blocks=1 if sentinel or a.smoke else a.blocks
            size=(2048 if sentinel else blocks*8216)+64
            buf=Buffer('NV',size,options=BufferSpec(cpu_access=True),preallocate=True)
            args=(UOp.from_buffer(buf,dtypes.uint32),)
            if not sentinel: args+=(UOp.variable('iterations',1,2**31-1,dtypes.int32).bind(a.iters),UOp.variable('blocks',1,2720,dtypes.int32).bind(blocks))
            stem='sentinel-'+mode if sentinel else mode
            call=native_call((HERE/'build'/f'{stem}.cubin').read_bytes(),'sentinel' if sentinel else 'bench',args,arch=dev.arch,grid=(blocks,1,1),block=(128,1,1))
            timer=time_call(call,timeout=10000)
            resources.append((mode,sentinel,blocks,buf,timer))
        def sample(item,stage,index):
            mode,sentinel,blocks,buf,timer=item
            buf.host[:]=b'\xa5'*buf.nbytes
            start=time.monotonic_ns(); seconds=next(timer); end=time.monotonic_ns()
            if not math.isfinite(seconds) or seconds<=0: raise ValueError('Invalid GPU timestamp duration')
            raw=bytes(buf.as_memoryview())
            name=f'{stage}-{mode}{"-sentinel" if sentinel else ""}-{index}'
            (a.out/(name+'.bin')).write_bytes(raw)
            verified=validate(raw,mode,blocks,a.iters,sentinel)
            rec={'name':name,'stage':stage,'mode':mode,'sentinel':sentinel,'index':index,'gpu_seconds':seconds,'host_start_ns':start,'host_end_ns':end,'raw_sha256':sha(raw),**verified}
            if not sentinel:
                rec['whole_grid_tflops']=blocks*a.iters*rec['flops_per_iteration_per_cta']/seconds/1e12
            meta['samples'].append(rec); dump(a.out/'result.json',meta)
        for item in resources: sample(item,'load',0)
        dev.synchronize()
        meta['pre_method_smi']=smi();meta['method_packet']=None
        if a.throttle is not None:
            packet=ops_nv.nvm(1,0x07fc,a.throttle)
            if list(packet)!=[0x200121ff,a.throttle]: raise RuntimeError('Unexpected method encoding')
            meta['method_packet']=[hex(v) for v in packet]
            meta['method_start_ns']=time.monotonic_ns();set_throttle_sm(dev,a.throttle);meta['method_end_ns']=time.monotonic_ns()
        dump(a.out/'result.json',meta)
        for w in range(a.warmup):
            for item in resources: sample(item,'warmup',w)
        for n in range(a.samples):
            meta.setdefault('telemetry',[]).append(smi())
            for item in resources: sample(item,'measure',n)
        dev.synchronize();meta['smi_after']=smi();meta['completed']=True
        meta['summary']={}
        for mode in MODES:
            records=[r for r in meta['samples'] if r['stage']=='measure' and r['mode']==mode and not r['sentinel']]
            if records:meta['summary'][mode]={'samples':len(records),'median_grid_tflops':statistics.median(r['whole_grid_tflops'] for r in records),
                'median_flops_per_summed_sm_cycle':statistics.median(r['measured_flops_per_summed_sm_cycle'] for r in records),'median_gpu_seconds':statistics.median(r['gpu_seconds'] for r in records)}
        dump(a.out/'result.json',meta);print(json.dumps({'out':str(a.out),'summary':meta['summary'],'completed':True}))
    except BaseException as e:
        meta['error']=repr(e);dump(a.out/'result.json',meta);raise
    finally:
        dev.synchronize()

if __name__=='__main__':main()
