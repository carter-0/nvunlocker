"""Compare the published CEC0 instruction-prefetch bit on our own compute queue."""
import sys,json,struct,statistics,hashlib
from pathlib import Path
sys.path.insert(0,'/root/tensor-unlock/cec0-context-throttle')
from native_cubin import native_call
from tinygrad.device import Buffer,BufferSpec,Device
from tinygrad.dtype import dtypes
from tinygrad.engine.realize import time_call
from tinygrad.uop.ops import UOp
from tinygrad.runtime import ops_nv
state=sys.argv[1];assert state in ('default','0','1')
dev=Device['NV'];assert dev.arch=='sm_120' and dev.iface.compute_class==0xcec0
if state!='default':dev._submit_cmds('COMPUTE:0',*ops_nv.nvm(1,0x0d94,int(state)))
print(json.dumps({'prefetch':state,'method':'0x0d94','submitted':state!='default'}),flush=True)
blocks=680;nt=blocks*128;count=nt*8
out=Buffer('NV',(count+blocks*6)*4,options=BufferSpec(cpu_access=True),preallocate=True)
for unroll in (32,256,2048):
    loops=65536//unroll
    args=(UOp.from_buffer(out,dtypes.uint32),UOp.variable('loops',1,8192,dtypes.int32).bind(loops),
          UOp.variable('blocks',1,4096,dtypes.int32).bind(blocks))
    cubin=Path(f'/root/tensor-unlock/icache_prefetch_{unroll}.cubin').read_bytes()
    call=native_call(cubin,'icache_probe',args,arch=dev.arch,grid=(blocks,1,1),block=(128,1,1))
    a,c,aa,cc,n=1664525,1013904223,1,0,loops*unroll
    while n:
        if n&1:aa,cc=(aa*a)&0xffffffff,(cc*a+c)&0xffffffff
        a,c=(a*a)&0xffffffff,(c*(a+1))&0xffffffff;n>>=1
    expected=[(aa*(i//8+i%8)+cc)&0xffffffff for i in range(count)]
    timer=time_call(call);next(timer)
    for rep in range(3):
        elapsed=next(timer)
        raw=bytes(out.as_memoryview());values=struct.unpack_from('<'+'I'*count,raw)
        errors=sum(x!=y for x,y in zip(values,expected));spans={}
        for b in range(blocks):
            start,end,sm,pad=struct.unpack_from('<QQII',raw,count*4+b*24)
            assert end>start
            if sm in spans:spans[sm]=(min(start,spans[sm][0]),max(end,spans[sm][1]))
            else:spans[sm]=(start,end)
        cycles=sum(e-s for s,e in spans.values())
        print(json.dumps({'prefetch':state,'unroll':unroll,'rep':rep,'ms':elapsed*1000,
            'sm_count':len(spans),'instructions_per_sm_cycle':nt*8*loops*unroll/cycles,
            'checked':count,'errors':errors,'hash':hashlib.sha256(raw[:count*4]).hexdigest()}),flush=True)
        assert not errors
