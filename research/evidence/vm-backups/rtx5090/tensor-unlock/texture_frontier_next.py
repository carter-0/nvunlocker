"""Exercise deep 3D textures and multisample image storage; no hardware controls."""
import ctypes as C
import json
import hashlib
import statistics
import subprocess
import os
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

create_shader=gl('glCreateShader',U,U)
shader_source=gl('glShaderSource',None,U,I,C.POINTER(C.c_char_p),P)
compile_shader=gl('glCompileShader',None,U)
shader_status=gl('glGetShaderiv',None,U,U,C.POINTER(I))
def shader_object(kind, source):
 shader=create_shader(kind);text=C.c_char_p(source.encode());shader_source(shader,1,C.byref(text),None);compile_shader(shader)
 ok=I();shader_status(shader,0x8b81,C.byref(ok))
 if not ok.value:
  log=C.create_string_buffer(8192);gl('glGetShaderInfoLog',None,U,I,P,P)(shader,8192,None,log);raise RuntimeError(log.value)
 return shader
def link(shaders):
 p=gl('glCreateProgram',U)()
 for shader in shaders:gl('glAttachShader',None,U,U)(p,shader)
 gl('glLinkProgram',None,U)(p)
 ok=I()
 gl('glGetProgramiv',None,U,U,C.POINTER(I))(p,0x8b82,C.byref(ok));assert ok.value
 for shader in shaders:gl('glDeleteShader',None,U)(shader)
 return p
def program(source):return link([shader_object(0x91b9,source)])

# Texture filtering exercises a different fixed-function block from raster lines.
N=1024*1024
out=U();gl('glGenBuffers',None,I,C.POINTER(U))(1,C.byref(out));gl('glBindBuffer',None,U,U)(0x90d2,out.value)
gl('glBufferData',None,U,C.c_ssize_t,P,U)(0x90d2,N*16,None,0x88e9)
gl('glBindBufferBase',None,U,U,U)(0x90d2,0,out.value)
query=U();gl('glGenQueries',None,I,C.POINTER(U))(1,C.byref(query))
begin=gl('glBeginQuery',None,U,U);end=gl('glEndQuery',None,U)
gettime=gl('glGetQueryObjectui64v',None,U,U,P)
finish=gl('glFinish',None);dispatch=gl('glDispatchCompute',None,U,U,U)
barrier=gl('glMemoryBarrier',None,U)
results=[]
for dim,size,depth,internal,label in [(2,256,1,0x8058,'rgba8'),(2,256,1,0x881a,'rgba16f'),(2,256,1,0x8814,'rgba32f'),(3,32,32,0x881a,'rgba16f'),(3,32,32,0x8814,'rgba32f')]:
 target=0x0de1 if dim==2 else 0x806f
 tex=U();gl('glGenTextures',None,I,C.POINTER(U))(1,C.byref(tex));gl('glBindTexture',None,U,U)(target,tex.value)
 host=array('f',((i*13%257)/256 for i in range(size*size*depth*4)));data=(C.c_float*len(host)).from_buffer(host)
 if dim==2: gl('glTexImage2D',None,U,I,I,I,I,I,U,U,P)(target,0,internal,size,size,0,0x1908,0x1406,data)
 else: gl('glTexImage3D',None,U,I,I,I,I,I,I,U,U,P)(target,0,internal,size,size,depth,0,0x1908,0x1406,data)
 for pname in (0x2802,0x2803,0x8072):gl('glTexParameteri',None,U,U,I)(target,pname,0x2901)
 p=program('#version 450\nlayout(local_size_x=128) in;layout(binding=0) uniform sampler'+str(dim)+'D src;layout(std430,binding=0) buffer Out{vec4 values[];};void main(){uint id=gl_GlobalInvocationID.x;vec3 base=vec3(id&1023u,(id>>10)&1023u,(id*17u)&1023u)/1024.0;vec4 sum=vec4(0);for(int j=0;j<128;j++){vec3 uv=base+vec3(j*0.00390625,j*0.01171875,j*0.01953125);sum+=textureLod(src,uv.'+('xy' if dim==2 else 'xyz')+',0);}values[id]=sum;}')
 results.append((dim,label,target,tex,p))
check()
states=os.getenv('TEXTURE_STATES','current').split(',')
try:
 for state in states:
  finish()
  if state!='current':
   r=subprocess.run(['python3','/root/tensor-unlock/pmu-unlock/pmu_graphics_control_next.py',state],cwd='/root/tensor-unlock/pmu-unlock',capture_output=True,text=True,env={**os.environ,'PYTHONPATH':'/root/tensor-unlock/pmu-unlock'})
   assert r.returncode==0,(r.stdout,r.stderr)
  for dim,label,target,tex,p in results:
   gl('glBindTexture',None,U,U)(target,tex.value);gl('glUseProgram',None,U)(p)
   for filtering in (0x2600,0x2601):
    for pname in (0x2800,0x2801):gl('glTexParameteri',None,U,U,I)(target,pname,filtering)
    dispatch(N//128,1,1);barrier(0xffffffff);finish();check()
    times=[]
    for trial in range(3):
     begin(0x88bf,query.value)
     for repeat in range(8):dispatch(N//128,1,1);barrier(0x2000)
     end(0x88bf);elapsed=C.c_ulonglong();gettime(query.value,0x8866,C.byref(elapsed));check();times.append(elapsed.value/1e6)
    pixels=C.create_string_buffer(N*16);gl('glGetBufferSubData',None,U,C.c_ssize_t,C.c_ssize_t,P)(0x90d2,0,N*16,pixels);check()
    print(json.dumps({'state':state,'dimensions':dim,'format':label,'filter':'nearest' if filtering==0x2600 else 'linear','ms':statistics.median(times),'times':times,'sha256':hashlib.sha256(pixels.raw).hexdigest()}),flush=True)
finally:
 finish()
 if states!=['current']:
  r=subprocess.run(['python3','/root/tensor-unlock/pmu-unlock/pmu_graphics_control_next.py','field0'],cwd='/root/tensor-unlock/pmu-unlock',capture_output=True,text=True,env={**os.environ,'PYTHONPATH':'/root/tensor-unlock/pmu-unlock'})
  assert r.returncode==0,(r.stdout,r.stderr)
 ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
 ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
