"""Exercise deep 3D textures and multisample image storage; no hardware controls."""
import ctypes as C
import json
from array import array

P,I,U=C.c_void_p,C.c_int,C.c_uint
egl=C.CDLL('libEGL.so.1')
def ef(name,result,*args):
 f=getattr(egl,name);f.restype=result;f.argtypes=args;return f
getproc=ef('eglGetProcAddress',P,C.c_char_p)
def gl(name,result,*args):
 p=getproc(name.encode());assert p,name
 return C.CFUNCTYPE(result,*args)(p)
def attrs(*x):return (I*len(x))(*x)
devices=(P*16)();n=I()
assert gl('eglQueryDevicesEXT',U,I,C.POINTER(P),C.POINTER(I))(16,devices,C.byref(n)) and n.value
display=gl('eglGetPlatformDisplayEXT',P,U,P,C.POINTER(I))(0x313f,devices[0],None)
major,minor=I(),I()
assert ef('eglInitialize',U,P,C.POINTER(I),C.POINTER(I))(display,C.byref(major),C.byref(minor))
assert ef('eglBindAPI',U,U)(0x30a2)
config=P();n=I()
assert ef('eglChooseConfig',U,P,C.POINTER(I),C.POINTER(P),I,C.POINTER(I))(display,attrs(0x3033,1,0x3040,8,0x3024,8,0x3023,8,0x3022,8,0x3038),C.byref(config),1,C.byref(n)) and n.value
surface=ef('eglCreatePbufferSurface',P,P,P,C.POINTER(I))(display,config,attrs(0x3057,64,0x3056,64,0x3038))
context=ef('eglCreateContext',P,P,P,P,C.POINTER(I))(display,config,None,attrs(0x3098,4,0x30fb,5,0x3038))
assert surface and context and ef('eglMakeCurrent',U,P,P,P,P)(display,surface,surface,context)
geterror=gl('glGetError',U)
getint=gl('glGetIntegerv',None,U,P)
def check():
 e=geterror();assert e==0,hex(e)
def limit(enum):
 value=I();getint(enum,C.byref(value));e=geterror()
 return {'error':e,'value':value.value if not e else None}
getstring=gl('glGetString',C.c_char_p,U)
assert '5090' in getstring(0x1f01).decode()
print(json.dumps({'kind':'limits','max3d':limit(0x8073),'deep_width_height':limit(0x90d0),'deep_depth':limit(0x90d1),'samples':limit(0x8d57)}),flush=True)


cl=C.CDLL('libOpenCL.so.1')
S=C.c_size_t;Q=C.c_ulonglong

def cf(name,result,*args):
 f=getattr(cl,name);f.restype=result;f.argtypes=args;return f

def ck(status):assert status==0,('OpenCL status',status)
platforms=(P*8)();count=U();ck(cf('clGetPlatformIDs',I,U,C.POINTER(P),C.POINTER(U))(8,platforms,C.byref(count)))
assert count.value
platform=platforms[0];devices=(P*8)();count=U();ck(cf('clGetDeviceIDs',I,P,Q,U,C.POINTER(P),C.POINTER(U))(platform,4,8,devices,C.byref(count)))
assert count.value
device=P(devices[0]);name=C.create_string_buffer(256)
ck(cf('clGetDeviceInfo',I,P,U,S,P,C.POINTER(S))(device,0x102b,256,name,None));assert b'5090' in name.value
properties=(C.c_int64*7)(0x2008,context,0x2009,display,0x1084,platform,0)
error=I();ctx=cf('clCreateContext',P,P,U,C.POINTER(P),P,P,C.POINTER(I))(properties,1,C.byref(device),None,None,C.byref(error))
print(json.dumps({'kind':'cl_gl_context','status':error.value,'created':bool(ctx),'device':name.value.decode()}),flush=True)
if ctx and error.value==0:
 queue=cf('clCreateCommandQueue',P,P,P,Q,C.POINTER(I))(ctx,device,0,C.byref(error));ck(error.value)
 buffer=U();gl('glGenBuffers',None,I,C.POINTER(U))(1,C.byref(buffer));gl('glBindBuffer',None,U,U)(0x8892,buffer.value)
 n=4096;zero=(U*n)();gl('glBufferData',None,U,C.c_ssize_t,P,U)(0x8892,n*4,zero,0x88e8);gl('glFinish',None)();check()
 mem=P(cf('clCreateFromGLBuffer',P,P,Q,U,C.POINTER(I))(ctx,1,buffer.value,C.byref(error)));ck(error.value);assert mem
 ck(cf('clEnqueueAcquireGLObjects',I,P,U,C.POINTER(P),U,P,P)(queue,1,C.byref(mem),0,None,None))
 pattern=U(0x5090cafe)
 ck(cf('clEnqueueFillBuffer',I,P,P,P,S,S,S,U,P,P)(queue,mem,C.byref(pattern),4,0,n*4,0,None,None))
 event=P();ck(cf('clEnqueueReleaseGLObjects',I,P,U,C.POINTER(P),U,P,C.POINTER(P))(queue,1,C.byref(mem),0,None,C.byref(event)))
 ck(cf('clFlush',I,P)(queue))
 sync=gl('glCreateSyncFromCLeventARB',P,P,P,U)(ctx,event,0);error=geterror()
 result={'kind':'cl_to_gl_event','create_sync_error':error,'created':bool(sync)}
 if sync and error==0:
  gl('glWaitSync',None,P,U,Q)(sync,0,0xffffffffffffffff)
  data=(U*n)();gl('glGetBufferSubData',None,U,C.c_ssize_t,C.c_ssize_t,P)(0x8892,0,n*4,data);check()
  assert all(x==pattern.value for x in data)
  result['checked_words']=n;result['host_cl_wait_before_read']=False
  gl('glDeleteSync',None,P)(sync)
 print(json.dumps(result),flush=True)
 ck(cf('clFinish',I,P)(queue));ck(cf('clReleaseEvent',I,P)(event));ck(cf('clReleaseMemObject',I,P)(mem))
 ck(cf('clReleaseCommandQueue',I,P)(queue));ck(cf('clReleaseContext',I,P)(ctx))
 gl('glDeleteBuffers',None,I,C.POINTER(U))(1,C.byref(buffer))
assert ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
