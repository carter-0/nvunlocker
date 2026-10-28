"""Small interactive 5090 loop; no raw-output archive or review pipeline."""
import argparse, json, statistics, struct, sys
from array import array
from pathlib import Path

p=argparse.ArgumentParser()
p.add_argument('--mode',choices=['h32','b32','t32','h16','ffma'],default='h32')
p.add_argument('--sequence',default='baseline')
p.add_argument('--cubin',type=Path)
p.add_argument('--factor',type=float,default=1.0)
p.add_argument('--op-factor',type=float,default=1.0)
p.add_argument('--outputs-per-chain',type=int,choices=[4,8],default=4)
a=p.parse_args()
root=Path('/root/tensor-unlock/cec0-context-throttle')
sys.path.insert(0,str(root))
from native_cubin import native_call
from tinygrad.device import Buffer, BufferSpec, Device
from tinygrad.dtype import dtypes
from tinygrad.engine.realize import time_call
from tinygrad.uop.ops import UOp
from tinygrad.runtime import ops_nv

dev=Device['NV']
assert dev.arch=='sm_120' and dev.iface.compute_class==0xcec0
blocks,iters=680,8191
payload_bytes=blocks*128*4*a.outputs_per_chain*4
buf=Buffer('NV',payload_bytes+blocks*24+64,options=BufferSpec(cpu_access=True),preallocate=True)
args=(UOp.from_buffer(buf,dtypes.uint32),UOp.variable('iters',1,2**31-1,dtypes.int32).bind(iters),UOp.variable('blocks',1,2720,dtypes.int32).bind(blocks))
call=native_call((a.cubin or root/'build'/f'{a.mode}.cubin').read_bytes(),'bench',args,arch=dev.arch,grid=(blocks,1,1),block=(128,1,1))
timer=time_call(call,timeout=10000)
flops=blocks*iters*(4096 if a.mode=='ffma' else 32768 if a.mode=='t32' else 65536)*a.factor*a.op_factor
buf.host[:]=b'\xa5'*buf.nbytes
for phase in a.sequence.split(','):
    if phase.startswith('activate'):
        value=int(phase[-1]);assert value in (0,1)
        dev._submit_cmds('COMPUTE:0',*ops_nv.nvm(1,0x12a8,value))
    elif phase.startswith('throttle'):
        value=int(phase[-1]);assert value in (0,1)
        dev._submit_cmds('COMPUTE:0',*ops_nv.nvm(1,0x7fc,value))
    elif phase!='baseline':raise ValueError(phase)
    next(timer)
    seconds=[];rates=[]
    for _ in range(3):
        seconds.append(next(timer))
        raw=buf.as_memoryview()
        sample=struct.unpack_from('<'+str(4*a.outputs_per_chain)+'f',raw)
        denom=4096 if a.mode=='ffma' else 512 if a.mode=='t32' else 256
        expected=tuple(iters*2**(i//a.outputs_per_chain)/denom*a.factor for i in range(4*a.outputs_per_chain))
        assert sample==expected,(sample,expected)
        assert array("f", bytes(raw[:payload_bytes])) == array("f", expected)*(blocks*128), "full output mismatch"
        spans={}
        for start,end,sm,marker in struct.iter_unpack('<QQII',raw[payload_bytes:payload_bytes+blocks*24]):
            assert marker==0x51a7e00d and end>start
            lo,hi=spans.get(sm,(start,end));spans[sm]=(min(lo,start),max(hi,end))
        rates.append(flops/sum(hi-lo for lo,hi in spans.values()))
    print(json.dumps({'phase':phase,'mode':a.mode,'tflops':flops/statistics.median(seconds)/1e12,'flops_per_sm_cycle':statistics.median(rates),'all_outputs_ok':True,'checked_elements_per_run':payload_bytes//4}),flush=True)
