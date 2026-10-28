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
assert gx('glXMakeContextCurrent',I,P,C.c_ulong,C.c_ulong,P)(display,0,0,None)
gx('glXDestroyContext',None,P,P)(display,context);gx('glXDestroyPbuffer',None,P,C.c_ulong)(display,surface)
xf('XCloseDisplay',I,P)(display)
