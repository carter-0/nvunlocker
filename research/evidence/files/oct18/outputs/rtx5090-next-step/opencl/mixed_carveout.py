"""Exercise NVIDIA's native OpenCL kernel attribute on an owned kernel only."""
import ctypes as C
import json
import os
import random
import statistics

P,I,U,S,Q=C.c_void_p,C.c_int,C.c_uint,C.c_size_t,C.c_ulonglong
cl=C.CDLL('libOpenCL.so.1')
def cf(name,result,*args):
    f=getattr(cl,name);f.restype=result;f.argtypes=args;return f
def ck(code):
    assert code==0,code
platforms=(P*8)();n=U()
ck(cf('clGetPlatformIDs',I,U,P,P)(8,platforms,C.byref(n)));assert n.value
devices=(P*8)();ck(cf('clGetDeviceIDs',I,P,Q,U,P,P)(platforms[0],4,8,devices,C.byref(n)));assert n.value
device=P(devices[0]);name=C.create_string_buffer(256)
ck(cf('clGetDeviceInfo',I,P,U,S,P,P)(device,0x102b,256,name,None));assert b'5090' in name.value
ext=C.create_string_buffer(8192)
ck(cf('clGetDeviceInfo',I,P,U,S,P,P)(device,0x1030,len(ext),ext,None))
getaddr=cf('clGetExtensionFunctionAddressForPlatform',P,P,C.c_char_p)
setaddr=getaddr(platforms[0],b'clSetKernelAttributeNV')
getattraddr=getaddr(platforms[0],b'clGetKernelAttributeNV')
assert setaddr and getattraddr
setattrnv=C.CFUNCTYPE(I,P,P,U,S,P)(setaddr)
getattrnv=C.CFUNCTYPE(I,P,P,U,S,P,P)(getattraddr)
error=I();ctx=cf('clCreateContext',P,P,U,P,P,P,P)(None,1,C.byref(device),None,None,C.byref(error));ck(error.value)
queue=cf('clCreateCommandQueue',P,P,P,Q,P)(ctx,device,2,C.byref(error));ck(error.value)
source=b'''
__kernel void probe(__global const uint *input, __global uint *output,
                    uint loops, __local uint *scratch, uint scratch_words) {
    uint lane=get_local_id(0);
    for (uint i=lane;i<scratch_words;i+=get_local_size(0)) scratch[i]=i;
    barrier(CLK_LOCAL_MEM_FENCE);
    uint checksum=0;
    for (uint i=lane;i<scratch_words;i+=get_local_size(0)) checksum+=scratch[(i+1)%scratch_words];
    uint idx=(get_global_id(0)+checksum)&16383;
    for (uint j=0;j<loops;j++) {
        asm("ld.global.ca.u32 %0, [%1];" : "=r"(idx) : "l"(input+idx));
    }
    output[get_global_id(0)]=idx;
}
'''
src=C.c_char_p(source)
program=cf('clCreateProgramWithSource',P,P,U,P,P,P)(ctx,1,C.byref(src),None,C.byref(error));ck(error.value)
status=cf('clBuildProgram',I,P,U,P,C.c_char_p,P,P)(program,1,C.byref(device),b'-cl-std=CL1.2',None,None)
log=C.create_string_buffer(32768)
cf('clGetProgramBuildInfo',I,P,P,U,S,P,P)(program,device,0x1183,len(log),log,None)
print(json.dumps({'kind':'setup','advertised':b'cl_nv_kernel_attribute' in ext.value,'build':status,'log':log.value.decode()}),flush=True)
ck(status)
kernel=cf('clCreateKernel',P,P,C.c_char_p,P)(program,b'probe',C.byref(error));ck(error.value)
words=16384;threads=170*256*int(os.getenv('CL_BLOCKS_PER_SM','1'));loops=2048
scratch_bytes=int(os.getenv('CL_SCRATCH_BYTES','1024'))
assert 1024<=scratch_bytes<=49152 and scratch_bytes%1024==0
scratch_words=scratch_bytes//4
order=list(range(words));random.Random(5090).shuffle(order)
table=[0]*words
for i,x in enumerate(order):table[x]=order[(i+1)%words]
expected={x:order[(i+loops)%words] for i,x in enumerate(order)}
host=(U*words)(*table)
input_mem=P(cf('clCreateBuffer',P,P,Q,S,P,P)(ctx,4|32,words*4,host,C.byref(error)));ck(error.value)
output_mem=P(cf('clCreateBuffer',P,P,Q,S,P,P)(ctx,2,threads*4,None,C.byref(error)));ck(error.value)
setarg=cf('clSetKernelArg',I,P,U,S,P)
ck(setarg(kernel,0,C.sizeof(P),C.byref(input_mem)))
ck(setarg(kernel,1,C.sizeof(P),C.byref(output_mem)))
iters=U(loops);ck(setarg(kernel,2,4,C.byref(iters)));ck(setarg(kernel,3,scratch_bytes,None))
scratch_count=U(scratch_words);ck(setarg(kernel,4,4,C.byref(scratch_count)))
global_size=S(threads);local_size=S(256)
enqueue=cf('clEnqueueNDRangeKernel',I,P,P,U,P,P,P,U,P,P)
finish=cf('clFinish',I,P);profile=cf('clGetEventProfilingInfo',I,P,U,S,P,P)
release_event=cf('clReleaseEvent',I,P)
def read_attr():
    v=I(-999);size=S()
    status=getattrnv(kernel,device,0,4,C.byref(v),C.byref(size))
    return {'status':status,'kib':v.value,'size_returned':size.value}
print(json.dumps({'kind':'initial','attribute':read_attr(),'threads':threads,'scratch_bytes':scratch_bytes}),flush=True)
expected_outputs=[expected[(i+sum((j+1)%scratch_words for j in range(i%256,scratch_words,256)))&16383] for i in range(threads)]
for kib in (-1,16,32,64,100,0,-1):
    value=I(kib);status=setattrnv(kernel,device,0,4,C.byref(value))
    before=read_attr();times=[]
    for iteration in range(4):
        event=P();ck(enqueue(queue,kernel,1,None,C.byref(global_size),C.byref(local_size),0,None,C.byref(event)))
        ck(finish(queue));start=Q();end=Q()
        ck(profile(event,0x1282,8,C.byref(start),None));ck(profile(event,0x1283,8,C.byref(end),None))
        if iteration:times.append((end.value-start.value)/1e6)
        ck(release_event(event))
    output=(U*threads)()
    ck(cf('clEnqueueReadBuffer',I,P,P,U,S,S,P,U,P,P)(queue,output_mem,1,0,C.sizeof(output),output,0,None,None))
    errors=sum(value!=expected_outputs[i] for i,value in enumerate(output))
    print(json.dumps({'kind':'trial','requested_kib':kib,'set_status':status,'before':before,'after':read_attr(),'median_ms':statistics.median(times),'samples_ms':times,'checked_words':threads,'errors':errors}),flush=True)
    assert errors==0
for mem in (input_mem,output_mem):ck(cf('clReleaseMemObject',I,P)(mem))
ck(cf('clReleaseKernel',I,P)(kernel));ck(cf('clReleaseProgram',I,P)(program))
ck(cf('clReleaseCommandQueue',I,P)(queue));ck(cf('clReleaseContext',I,P)(ctx))
