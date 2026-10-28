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


from pathlib import Path
lib=C.CDLL(str(Path(__file__).resolve().parent/'libcuda_gl_deep_next.so'))
lib.native_array_probe.argtypes=[U];lib.native_array_probe.restype=I
lib.validate_gl_texture.argtypes=[U,U];lib.validate_gl_texture.restype=I
for depth in (16384,16385,32768):
 assert lib.native_array_probe(depth)==0
 texture=U();gl('glGenTextures',None,I,C.POINTER(U))(1,C.byref(texture));gl('glBindTexture',None,U,U)(0x806f,texture.value)
 gl('glTexStorage3D',None,U,I,U,I,I,I)(0x806f,1,0x8236,4,4,depth)
 error=geterror();print(json.dumps({'kind':'gl_deep_allocation','depth':depth,'error':error}),flush=True)
 if not error:
  n=16*depth;host=array('I',((i*1664525+1013904223)&0xffffffff for i in range(n)));data=(U*n).from_buffer(host)
  gl('glTexSubImage3D',None,U,I,I,I,I,I,I,I,U,U,P)(0x806f,0,0,0,0,4,4,depth,0x8d94,0x1405,data)
  gl('glFinish',None)();check()
  status=lib.validate_gl_texture(texture.value,depth)
  print(json.dumps({'kind':'cuda_interop_result','depth':depth,'status':status}),flush=True)
  assert status==0
 gl('glDeleteTextures',None,I,C.POINTER(U))(1,C.byref(texture));check()
assert ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
