"""Validate CL-to-GL events using a temporary GLX server; no GPU feature writes."""
import ctypes as C
import json
import os
P,I,U=C.c_void_p,C.c_int,C.c_uint
X=C.CDLL('libX11.so.6');GLX=C.CDLL('libGLX.so.0')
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
visual=xf('XDefaultVisual',P,P,I)(display,screen)
visual_id=xf('XVisualIDFromVisual',C.c_ulong,P)(visual)
n=I();configs=gx('glXChooseFBConfig',C.POINTER(P),P,I,C.POINTER(I),C.POINTER(I))(display,screen,attrs(0x8012,1,0x8010,1,0x8011,1,8,8,9,8,10,8,0),C.byref(n))
assert configs and n.value
config=configs[0]
root=xf('XRootWindow',C.c_ulong,P,I)(display,screen)
class XVisualInfo(C.Structure):
 _fields_=[('visual',P),('visualid',C.c_ulong),('screen',I),('depth',I),('class_',I),('red_mask',C.c_ulong),('green_mask',C.c_ulong),('blue_mask',C.c_ulong),('colormap_size',I),('bits_per_rgb',I)]
class XWindowAttributes(C.Structure):
 _fields_=[('background_pixmap',C.c_ulong),('background_pixel',C.c_ulong),('border_pixmap',C.c_ulong),('border_pixel',C.c_ulong),('bit_gravity',I),('win_gravity',I),('backing_store',I),('backing_planes',C.c_ulong),('backing_pixel',C.c_ulong),('save_under',I),('event_mask',C.c_long),('do_not_propagate_mask',C.c_long),('override_redirect',I),('colormap',C.c_ulong),('cursor',C.c_ulong)]
vi=gx('glXGetVisualFromFBConfig',C.POINTER(XVisualInfo),P,P)(display,config);assert vi
wa=XWindowAttributes();wa.colormap=xf('XCreateColormap',C.c_ulong,P,C.c_ulong,P,I)(display,root,vi.contents.visual,0)
window=xf('XCreateWindow',C.c_ulong,P,C.c_ulong,I,I,U,U,U,I,U,P,C.c_ulong,P)(display,root,0,0,64,64,0,vi.contents.depth,1,vi.contents.visual,0x2008,C.byref(wa))
xf('XFree',I,P)(vi)
xf('XMapWindow',I,P,C.c_ulong)(display,window);xf('XSync',I,P,I)(display,0)
surface=gx('glXCreateWindow',C.c_ulong,P,P,C.c_ulong,C.POINTER(I))(display,config,window,None)
context=gx('glXCreateNewContext',P,P,P,I,P,I)(display,config,0x8014,None,1)
xf('XFree',I,P)(configs)
assert surface and context
assert gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)(display,surface,surface,context)
getstring=gl('glGetString',C.c_char_p,U);renderer=getstring(0x1f01).decode();assert '5090' in renderer,renderer
geterror=gl('glGetError',U)
def check():
 error=geterror();assert error==0,hex(error)
debug_type=C.CFUNCTYPE(None,U,U,U,U,I,C.c_char_p,P)
@debug_type
def debug_callback(source,type_,id_,severity,length,message,user):
 print(json.dumps({'kind':'gl_debug','id':id_,'message':message.decode(errors='replace')}),flush=True)
gl('glDebugMessageCallback',None,debug_type,P)(debug_callback,None)
gl('glEnable',None,U)(0x92e0);gl('glEnable',None,U)(0x8242)
extensions=getstring(0x1f03).decode().split()
print(json.dumps({'kind':'glx_context','renderer':renderer,'cl_event_advertised':'GL_ARB_cl_event' in extensions}),flush=True)
cl=C.CDLL('libOpenCL.so.1',mode=C.RTLD_GLOBAL)
S=C.c_size_t;Q=C.c_ulonglong

def cf(name,result,*args):
 f=getattr(cl,name);f.restype=result;f.argtypes=args;return f

def ck(status):
 print(json.dumps({'cl_status':status,'gl_error_after_cl_call':geterror()}),flush=True)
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
 class DlInfo(C.Structure):_fields_=[('file',C.c_char_p),('base',P),('symbol',C.c_char_p),('symbol_address',P)]
 libdl=C.CDLL('libdl.so.2');dladdr=libdl.dladdr;dladdr.argtypes=[P,C.POINTER(DlInfo)];dladdr.restype=I
 pointer=getproc(b'glCreateSyncFromCLeventARB');info=DlInfo();assert pointer and dladdr(pointer,C.byref(info))
 print(json.dumps({'function':'glCreateSyncFromCLeventARB','file':info.file.decode(),'offset':hex(pointer-info.base),'symbol':info.symbol.decode() if info.symbol else None}),flush=True)
 vendor=C.CDLL('libGLX_nvidia.so.0');vendor_getproc=vendor.glXGetProcAddress;vendor_getproc.restype=P;vendor_getproc.argtypes=[C.c_char_p]
 vp=vendor_getproc(b'glCreateSyncFromCLeventARB');vi=DlInfo();assert vp and dladdr(vp,C.byref(vi))
 print(json.dumps({'vendor_direct_file':vi.file.decode(),'offset':hex(vp-vi.base),'code':C.string_at(vp,32).hex()}),flush=True)
 stub=C.string_at(vp,15);assert stub[:5]==bytes.fromhex('64488b0425') and stub[9:11]==bytes.fromhex('ffa0')
 fs=P();libc=C.CDLL('libc.so.6');assert libc.syscall(C.c_long(158),C.c_long(0x1003),C.byref(fs))==0
 tls_offset=int.from_bytes(stub[5:9],'little',signed=True);slot_offset=int.from_bytes(stub[11:15],'little',signed=True)
 table=P.from_address(fs.value+tls_offset).value;actual=P.from_address(table+slot_offset).value
 actual_info=DlInfo();assert actual and dladdr(actual,C.byref(actual_info))
 print(json.dumps({'implementation_file':actual_info.file.decode(),'offset':hex(actual-actual_info.base),'code':C.string_at(actual,32).hex()}),flush=True)
 
 print(json.dumps({'cl_callbacks':{hex(off):hex(P.from_address(actual_info.base+off).value or 0) for off in (0x235e098,0x235e0b8)},'cl_ctx':hex(ctx)}),flush=True)
 release=cf('clEnqueueReleaseGLObjects',I,P,U,C.POINTER(P),U,P,P)(queue,1,C.byref(mem),0,None,None)
 print(json.dumps({'kind':'release_without_event','status':release,'gl_error':geterror()}),flush=True)
 if release==0:
  ck(cf('clFinish',I,P)(queue))
  data_gl=(U*n)();gl('glGetBufferSubData',None,U,C.c_ssize_t,C.c_ssize_t,P)(0x8892,0,n*4,data_gl);check()
  assert all(x==pattern.value for x in data_gl)
  print(json.dumps({'kind':'shared_gl_read','checked_words':n}),flush=True)
 ck(cf('clFinish',I,P)(queue));ck(cf('clReleaseMemObject',I,P)(mem))
 ck(cf('clReleaseCommandQueue',I,P)(queue));ck(cf('clReleaseContext',I,P)(ctx))
 gl('glDeleteBuffers',None,I,C.POINTER(U))(1,C.byref(buffer))

assert gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)(display,0,0,None)
gx('glXDestroyContext',None,P,P)(display,context);gx('glXDestroyWindow',None,P,C.c_ulong)(display,surface);xf('XDestroyWindow',I,P,C.c_ulong)(display,window);xf('XFreeColormap',I,P,C.c_ulong)(display,wa.colormap)
xf('XCloseDisplay',I,P)(display)
