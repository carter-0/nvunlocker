"""Validate buffer copies across independent GLX contexts; no GPU feature writes."""
import ctypes as C
import json
import os
from array import array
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
extensions=getstring(0x1f03).decode().split()
print(json.dumps({'kind':'glx_context','renderer':renderer,'cl_event_advertised':'GL_ARB_cl_event' in extensions}),flush=True)

glx_ext=gx('glXQueryExtensionsString',C.c_char_p,P,I)(display,screen).decode().split()
advertised='GLX_NV_copy_buffer' in glx_ext
print(json.dumps({'kind':'copy_buffer_extension','advertised':advertised}),flush=True)
if advertised:
 make=gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)
 second=gx('glXCreateNewContext',P,P,P,I,P,I)(display,config,0x8014,None,1);assert second
 gen=gl('glGenBuffers',None,I,C.POINTER(U));bind=gl('glBindBuffer',None,U,U)
 upload=gl('glBufferData',None,U,C.c_ssize_t,P,U);finish=gl('glFinish',None)
 read=gl('glGetBufferSubData',None,U,C.c_ssize_t,C.c_ssize_t,P)
 n=524288;host=array('I',((i*1664525+1013904223)&0xffffffff for i in range(n)));data=(U*n).from_buffer(host)
 source=U();gen(1,C.byref(source));bind(0x8f36,source.value);upload(0x8f36,n*4,data,0x88ea);finish();check()
 assert make(display,surface,surface,second)
 shared=gl('glIsBuffer',C.c_ubyte,U)(source.value);assert not shared,'Contexts unexpectedly share buffer names'
 dest=U();gen(1,C.byref(dest));bind(0x8f37,dest.value)
 zero=(U*n)()
 for named,read_offset,write_offset,words in ((False,97,211,n-4096),(True,1111,777,n-8192)):
  upload(0x8f37,n*4,zero,0x88ea);finish();check()
  if named:
   gl('glXNamedCopyBufferSubDataNV',None,P,P,P,U,U,C.c_ssize_t,C.c_ssize_t,C.c_ssize_t)(display,context,second,source.value,dest.value,read_offset*4,write_offset*4,words*4)
  else:
   gl('glXCopyBufferSubDataNV',None,P,P,P,U,U,C.c_ssize_t,C.c_ssize_t,C.c_ssize_t)(display,context,second,0x8f36,0x8f37,read_offset*4,write_offset*4,words*4)
  finish();xf('XSync',I,P,I)(display,0);check()
  output=C.create_string_buffer(n*4);read(0x8f37,0,n*4,output);check()
  expected=array('I',[0])*n;expected[write_offset:write_offset+words]=host[read_offset:read_offset+words]
  assert output.raw==expected.tobytes(),'Cross-context copy or untouched guard region mismatch'
  print(json.dumps({'kind':'cross_context_copy','named':named,'shared_object_namespace':False,'copied_bytes':words*4,'checked_words':n,'errors':0}),flush=True)
 gl('glDeleteBuffers',None,I,C.POINTER(U))(1,C.byref(dest))
 assert make(display,surface,surface,context)
 gl('glDeleteBuffers',None,I,C.POINTER(U))(1,C.byref(source))
 gx('glXDestroyContext',None,P,P)(display,second)
assert gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)(display,0,0,None)
gx('glXDestroyContext',None,P,P)(display,context);gx('glXDestroyPbuffer',None,P,C.c_ulong)(display,surface)
xf('XCloseDisplay',I,P)(display)
