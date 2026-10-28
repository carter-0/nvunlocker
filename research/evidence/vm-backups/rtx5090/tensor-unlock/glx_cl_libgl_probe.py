"""Validate CL-to-GL events using a temporary GLX server; no GPU feature writes."""
import ctypes as C
import json
import os
P,I,U=C.c_void_p,C.c_int,C.c_uint
X=C.CDLL('libX11.so.6');GLX=C.CDLL('libGL.so.1',mode=C.RTLD_GLOBAL)
def function(lib,name,result,*args):
 f=getattr(lib,name);f.restype=result;f.argtypes=args;return f
def xf(name,result,*args):return function(X,name,result,*args)
def gx(name,result,*args):return function(GLX,name,result,*args)
getproc=gx('glXGetProcAddressARB',P,C.c_char_p)
def gl(name,result,*args):
 address=getproc(name.encode());assert address,name
 return C.CFUNCTYPE(result,*args)(address)
def attrs(*x):return (I*len(x))(*x)
display=xf('XOpenDisplay',P,C.c_char_p)(os.getenv('DISPLAY',':99').encode());assert display
screen=xf('XDefaultScreen',I,P)(display)
n=I();configs=gx('glXChooseFBConfig',C.POINTER(P),P,I,C.POINTER(I),C.POINTER(I))(display,screen,attrs(0x8012,1,0x8010,4,0x8011,1,8,8,9,8,10,8,11,8,0),C.byref(n))
assert configs and n.value
config=configs[0]
surface=gx('glXCreatePbuffer',C.c_ulong,P,P,C.POINTER(I))(display,config,attrs(0x8041,64,0x8040,64,0))
context=gx('glXCreateNewContext',P,P,P,I,P,I)(display,config,0x8014,None,1)
xf('XFree',I,P)(configs)
assert surface and context
assert gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)(display,surface,surface,context)
getstring=gl('glGetString',C.c_char_p,U);renderer=getstring(0x1f01).decode();assert '5090' in renderer,renderer
geterror=gl('glGetError',U)
def check():
 error=geterror();assert error==0,hex(error)
print(json.dumps({'current_context_matches':gx('glXGetCurrentContext',P)()==context,'current_display_matches':gx('glXGetCurrentDisplay',P)()==display}),flush=True)
extensions=getstring(0x1f03).decode().split()
print(json.dumps({'kind':'glx_context','renderer':renderer,'cl_event_advertised':'GL_ARB_cl_event' in extensions}),flush=True)
cl=C.CDLL('libOpenCL.so.1')
S=C.c_size_t;Q=C.c_ulonglong

def cf(name,result,*args):
 f=getattr(cl,name);f.restype=result;f.argtypes=args;return f

def ck(status):
 print(json.dumps({'cl_status':status}),flush=True)
 assert status==0,('OpenCL status',status)
platforms=(P*8)();count=U();ck(cf('clGetPlatformIDs',I,U,C.POINTER(P),C.POINTER(U))(8,platforms,C.byref(count)))
assert count.value
platform=platforms[0];devices=(P*8)();count=U();ck(cf('clGetDeviceIDs',I,P,Q,U,C.POINTER(P),C.POINTER(U))(platform,4,8,devices,C.byref(count)))
assert count.value
device=P(devices[0]);name=C.create_string_buffer(256)
ck(cf('clGetDeviceInfo',I,P,U,S,P,C.POINTER(S))(device,0x102b,256,name,None));assert b'5090' in name.value
properties=(C.c_int64*7)(0x2008,context,0x200a,display,0x1084,platform,0)
error=I();ctx=cf('clCreateContext',P,P,U,C.POINTER(P),P,P,C.POINTER(I))(properties,1,C.byref(device),None,None,C.byref(error))
print(json.dumps({'kind':'cl_gl_context','status':error.value,'created':bool(ctx),'device':name.value.decode()}),flush=True)
if ctx and error.value==0:
 queue=cf('clCreateCommandQueue',P,P,P,Q,C.POINTER(I))(ctx,device,0,C.byref(error));ck(error.value)
 buffer=U();gl('glGenBuffers',None,I,C.POINTER(U))(1,C.byref(buffer));gl('glBindBuffer',None,U,U)(0x8892,buffer.value)
 n=4096;zero=(U*n)();gl('glBufferData',None,U,C.c_ssize_t,P,U)(0x8892,n*4,zero,0x88e8);gl('glFinish',None)();check()
 mem=P(cf('clCreateFromGLBuffer',P,P,Q,U,C.POINTER(I))(ctx,1,buffer.value,C.byref(error)));ck(error.value);assert mem
 ck(cf('clEnqueueAcquireGLObjects',I,P,U,C.POINTER(P),U,P,P)(queue,1,C.byref(mem),0,None,None))
 pattern=U(0x5090cafe);payload=(U*n)(*([pattern.value]*n))
 ck(cf('clEnqueueWriteBuffer',I,P,P,U,S,S,P,U,P,P)(queue,mem,0,0,n*4,payload,0,None,None))
 data_cl=(U*n)()
 ck(cf('clEnqueueReadBuffer',I,P,P,U,S,S,P,U,P,P)(queue,mem,1,0,n*4,data_cl,0,None,None))
 assert all(x==pattern.value for x in data_cl)
 print(json.dumps({'kind':'shared_cl_read','checked_words':n}),flush=True)
 release=cf('clEnqueueReleaseGLObjects',I,P,U,C.POINTER(P),U,P,P)(queue,1,C.byref(mem),0,None,None)
 print(json.dumps({'kind':'release_without_event','status':release}),flush=True)
 if release==0:
  ck(cf('clFinish',I,P)(queue))
  data_gl=(U*n)();gl('glGetBufferSubData',None,U,C.c_ssize_t,C.c_ssize_t,P)(0x8892,0,n*4,data_gl);check()
  assert all(x==pattern.value for x in data_gl)
  print(json.dumps({'kind':'shared_gl_read','checked_words':n}),flush=True)
 ck(cf('clFinish',I,P)(queue));ck(cf('clReleaseMemObject',I,P)(mem))
 ck(cf('clReleaseCommandQueue',I,P)(queue));ck(cf('clReleaseContext',I,P)(ctx))
 gl('glDeleteBuffers',None,I,C.POINTER(U))(1,C.byref(buffer))

assert gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)(display,0,0,None)
gx('glXDestroyContext',None,P,P)(display,context);gx('glXDestroyPbuffer',None,P,C.c_ulong)(display,surface)
xf('XCloseDisplay',I,P)(display)
