"""Owned SM120 QMD shared-memory capacity comparison; no GPU register writes."""
import sys,json,struct
from pathlib import Path
sys.path.insert(0,'/root/tensor-unlock/cec0-context-throttle')
from native_cubin import native_call
from tinygrad.device import Buffer,BufferSpec,Device
from tinygrad.dtype import dtypes
from tinygrad.engine.realize import time_call
from tinygrad.uop.ops import UOp
from tinygrad.runtime import ops_nv

kb,config=map(int,sys.argv[1:])
assert (kb,config) in ((99,26),(99,34),(103,34))
# Native libcuda table: 0,8,16,32,64,100,132,164,196,228 KiB.
# No reuse of the rejected noncanonical 104 KiB/config27 pair.
allocation=(kb+1)*1024
original_init=ops_nv.NVProgramData.__init__
def setup(self,dev,obj):
    original_init(self,dev,obj)
    assert obj.name=='shared_probe'
    self.qmd.write(shared_memory_size_shifted7=allocation>>7,
                   min_sm_config_shared_mem_size=config,
                   target_sm_config_shared_mem_size=config,
                   max_sm_config_shared_mem_size=config)
    print(json.dumps({'user_kib':kb,'qmd_allocation':self.qmd.read('shared_memory_size_shifted7')*128,
          'carveout_kib':(config-1)*4,'qmd_configs':[self.qmd.read(x+'_sm_config_shared_mem_size') for x in ('min','target','max')]}),flush=True)
ops_nv.NVProgramData.__init__=setup
dev=Device['NV'];assert dev.arch=='sm_120' and dev.iface.compute_class==0xcec0
words=kb*256
out=Buffer('NV',words*4,options=BufferSpec(cpu_access=True),preallocate=True)
for salt in (0x17885491,0x178865b3):
    out.host[:]=b'\xcd'*(words*4)
    args=(UOp.from_buffer(out,dtypes.uint32),UOp.variable('words',1,32768,dtypes.int32).bind(words),
          UOp.variable('salt',1,2**31-1,dtypes.int32).bind(salt))
    call=native_call(Path('/root/tensor-unlock/shared_capacity.cubin').read_bytes(),'shared_probe',args,
                     arch=dev.arch,grid=(1,1,1),block=(256,1,1))
    timer=time_call(call);seconds=next(timer)
    got=struct.unpack('<'+'I'*words,bytes(out.as_memoryview()))
    expected=[((((i+words//3+17)%words)*747796405+salt)&0xffffffff)^0xa5c39e17 for i in range(words)]
    errors=sum(a!=b for a,b in zip(got,expected))
    print(json.dumps({'user_kib':kb,'salt':salt,'seconds':seconds,'checked':words,'errors':errors,'prefix':list(got[:4])}),flush=True)
    assert not errors
