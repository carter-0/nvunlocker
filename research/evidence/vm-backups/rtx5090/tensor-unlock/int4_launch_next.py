"""Launch one owned warp, comparing native-format candidate with compiler output."""
import ctypes as C,json,random,sys
from pathlib import Path
P=C.c_void_p;U=C.c_uint;Q=C.c_uint64;I=C.c_int;S=C.c_size_t
cu=C.CDLL('libcuda.so.1')
def api(name,result,*args):
 f=getattr(cu,name);f.restype=result;f.argtypes=args;return f
def ck(status,operation):
 if status:
  name=C.c_char_p();api('cuGetErrorName',I,I,C.POINTER(C.c_char_p))(status,C.byref(name))
  print(json.dumps({'operation':operation,'status':status,'error':name.value.decode() if name.value else None}),flush=True)
  raise RuntimeError(operation)
ctx=P();allocations=[];modules=[]
ck(api('cuInit',I,U)(0),'init')
ck(api('cuCtxCreate_v2',I,C.POINTER(P),U,I)(C.byref(ctx),0,0),'context')
try:
 for size in (512,512,256):
  ptr=Q();ck(api('cuMemAlloc_v2',I,C.POINTER(Q),S)(C.byref(ptr),size),'alloc');allocations.append(ptr)
 out,a,b=allocations
 kernels={}
 for label,file in [('reference','sm120a-int4.cubin'),('candidate','sm120a-native-int4.cubin')]:
  module=P();ck(api('cuModuleLoad',I,C.POINTER(P),C.c_char_p)(C.byref(module),str(Path('/root/tensor-unlock/next-int4-native')/file).encode()),'module_'+label)
  modules.append(module);fn=P();ck(api('cuModuleGetFunction',I,C.POINTER(P),P,C.c_char_p)(C.byref(fn),module,b'one'),'function_'+label);kernels[label]=fn
 params=(P*3)(C.addressof(out),C.addressof(a),C.addressof(b))
 results={};rng=random.Random(5090)
 for trial in range(5):
  ah=(U*128)(*([0x11111111]*128 if trial==0 else [rng.getrandbits(32) for _ in range(128)]))
  bh=(U*64)(*([0x11111111]*64 if trial==0 else [rng.getrandbits(32) for _ in range(64)]))
  ck(api('cuMemcpyHtoD_v2',I,Q,P,S)(a,ah,C.sizeof(ah)),'upload_a');ck(api('cuMemcpyHtoD_v2',I,Q,P,S)(b,bh,C.sizeof(bh)),'upload_b')
  for label,fn in kernels.items():
   ck(api('cuLaunchKernel',I,P,U,U,U,U,U,U,U,P,P,P)(fn,1,1,1,32,1,1,0,None,params,None),'launch_'+label)
   ck(api('cuCtxSynchronize',I)(),'synchronize_'+label)
   host=(I*128)();ck(api('cuMemcpyDtoH_v2',I,P,Q,S)(host,out,C.sizeof(host)),'download_'+label)
   results[label]=list(host)
   print(json.dumps({'trial':trial,'kernel':label,'first_values':list(host)[:8]}),flush=True)
  equal=results['candidate']==results['reference']
  print(json.dumps({'trial':trial,'compared_values':128,'identical':equal}),flush=True)
  assert equal, 'native candidate differs'
finally:
 for ptr in allocations:api('cuMemFree_v2',I,Q)(ptr)
 for module in modules:api('cuModuleUnload',I,P)(module)
 print(json.dumps({'context_destroy_status':api('cuCtxDestroy_v2',I,P)(ctx)}),flush=True)
