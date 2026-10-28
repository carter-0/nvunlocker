"""Compare the two native workstation geometry controls in an owned GL process."""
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


size=1024
F=C.c_float
frame=U();gl('glGenFramebuffers',None,I,C.POINTER(U))(1,C.byref(frame));gl('glBindFramebuffer',None,U,U)(0x8d40,frame.value)
rb=U();gl('glGenRenderbuffers',None,I,C.POINTER(U))(1,C.byref(rb));gl('glBindRenderbuffer',None,U,U)(0x8d41,rb.value)
gl('glFramebufferRenderbuffer',None,U,U,U,U)(0x8d40,0x8ce0,0x8d41,rb.value)
vao=U();gl('glGenVertexArrays',None,I,C.POINTER(U))(1,C.byref(vao));gl('glBindVertexArray',None,U)(vao.value)
gl('glViewport',None,I,I,I,I)(0,0,size,size)
for flag in (0x0b71,0x0b44,0x0c11,0x0bd0):gl('glDisable',None,U)(flag)
gl('glClearColor',None,F,F,F,F)(0,0,0,0)
gl('glBlendFunc',None,U,U)(1,1)
fs=shader_object(0x8b30,'#version 450\nlayout(location=0) out vec4 color; void main(){uvec2 p=uvec2(gl_FragCoord.xy);uint h=(p.x*1664525u+p.y*1013904223u)^(p.y*22695477u);color=vec4(float(h&255u),float((h>>8)&255u),float((h>>16)&255u),256.0)/65536.0;}')
vs=shader_object(0x8b31,'#version 450\nvoid main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.0-1.0,0,1);}')
# link deletes shader names after attaching; attached shaders stay valid while programs own them.
fill=link([vs,fs])
fragment='#version 450\nlayout(location=0) out vec4 color;void main(){color=vec4(gl_FragCoord.xy/1024.0,0.5,1);}'
gvs='#version 450\nvoid main(){ivec2 xy=ivec2(gl_VertexID&255,(gl_VertexID>>8)&255);gl_Position=vec4((vec2(xy)+0.5)/128.0-1.0,0,1);}'
gs='#version 450\nlayout(points) in;layout(triangle_strip,max_vertices=48) out;void main(){for(int j=0;j<16;j++){vec4 p=gl_in[0].gl_Position;float x=float(j&3)/512.0,y=float(j>>2)/512.0;gl_Position=p+vec4(x,y,0,0);EmitVertex();gl_Position=p+vec4(x+0.003,y,0,0);EmitVertex();gl_Position=p+vec4(x,y+0.003,0,0);EmitVertex();EndPrimitive();}}'
geometry=link([shader_object(0x8b31,gvs),shader_object(0x8dd9,gs),shader_object(0x8b30,fragment)])
tvs='#version 450\nvoid main(){ivec2 xy=ivec2(gl_VertexID&63,(gl_VertexID>>6)&63);gl_Position=vec4(vec2(xy)/32.0-1.0,0,1);}'
tcs='#version 450\nlayout(vertices=1) out;void main(){gl_out[gl_InvocationID].gl_Position=gl_in[0].gl_Position;gl_TessLevelOuter[0]=16;gl_TessLevelOuter[1]=16;gl_TessLevelOuter[2]=16;gl_TessLevelOuter[3]=16;gl_TessLevelInner[0]=16;gl_TessLevelInner[1]=16;}'
tes='#version 450\nlayout(quads,equal_spacing,ccw) in;void main(){gl_Position=gl_in[0].gl_Position+vec4(gl_TessCoord.xy/32.0,0,0);}'
tess=link([shader_object(0x8b31,tvs),shader_object(0x8e88,tcs),shader_object(0x8e87,tes),shader_object(0x8b30,fragment)])
gl('glPatchParameteri',None,U,I)(0x8e72,1)
qid=U();gl('glGenQueries',None,I,C.POINTER(U))(1,C.byref(qid))
begin=gl('glBeginQuery',None,U,U);end=gl('glEndQuery',None,U)
gettime=gl('glGetQueryObjectui64v',None,U,U,P);finish=gl('glFinish',None)
clear=gl('glClear',None,U);draw=gl('glDrawArraysInstanced',None,U,I,I,I)
use=gl('glUseProgram',None,U)
workloads=[]
for fmt,label in ((0x8058,'rgba8'),(0x881a,'rgba16f'),(0x8814,'rgba32f')):
 for blend in (False,True):workloads.append((label+('_add' if blend else '_fill'),fmt,blend,fill,4,3,128))
workloads += [('geometry_16_triangles',0x8058,False,geometry,0,262144,1),('tessellation_16',0x8058,False,tess,0x000e,4096,1)]

from owned_gl_debugger import OwnedGLDebugger
# Initialize framebuffer and channel before attaching.
gl('glRenderbufferStorage',None,U,U,I,I)(0x8d41,0x8058,size,size)
use(geometry);clear(0x4000);draw(0,0,1024,1);finish();check()
debug=OwnedGLDebugger(os.environ['OWNED_ALLOC_TRACE'])
setup_addresses=[0x500800+g*0x10000 for g in range(11)]
ppc_addresses=[0x503010+g*0x10000+p*0x200 for g in range(11) for p in range(4)]
initialized=False
try:
 with debug.paused():
  feature=debug.read([(0,0x823814)])[0]
  initial_s=debug.read([(1,a) for a in setup_addresses])
  initial_p=debug.read([(0,a) for a in ppc_addresses])
 assert feature==0x330 and all(v&0x200000 for v in initial_s),initial_s
 assert all(v==0x2ebb8bc7 for v in initial_p),initial_p
 initialized=True
 for name,fmt,blend,p,mode,vertices,instances in workloads[-2:]:
  gl('glRenderbufferStorage',None,U,U,I,I)(0x8d41,fmt,size,size)
  assert gl('glCheckFramebufferStatus',U,U)(0x8d40)==0x8cd5
  gl('glEnable' if blend else 'glDisable',None,U)(0x0be2);use(p)
  reference=None
  for stage,(sbit,pbit) in enumerate(((1,1),(1,0),(0,0),(0,1),(1,1))):
   clear(0x4000);draw(mode,0,vertices,instances);finish();check()
   with debug.paused():
    debug.setup_bit21(sbit,setup_addresses)
    debug.ppc_bit23_global(pbit,ppc_addresses)
   for _ in range(3):clear(0x4000);draw(mode,0,vertices,instances)
   finish();times=[]
   for rep in range(5):
    clear(0x4000);begin(0x88bf,qid.value)
    draw(mode,0,vertices,instances)
    end(0x88bf);elapsed=C.c_ulonglong();gettime(qid.value,0x8866,C.byref(elapsed));check()
    times.append(elapsed.value/1e6)
   data=C.create_string_buffer(size*size*16)
   gl('glReadPixels',None,I,I,I,I,U,U,P)(0,0,size,size,0x1908,0x1406,data);check()
   digest=hashlib.sha256(data.raw).hexdigest()
   if reference is None:reference=digest
   with debug.paused():
    sb=debug.read([(1,setup_addresses[0]),(1,setup_addresses[-1])])
    pb=debug.read([(0,ppc_addresses[0]),(0,ppc_addresses[-1])])
   assert all((v>>21)&1==sbit for v in sb),sb
   assert all((v>>23)&1==pbit for v in pb),pb
   print(json.dumps({'stage':stage,'setup':sbit,'ppc':pbit,'mode':name,'ms':statistics.median(times),
                     'times':times,'sha256':digest,'same_image':digest==reference}),flush=True)
finally:
 finish()
 if initialized:
  with debug.paused():
   debug.setup_bit21(1,setup_addresses)
   debug.ppc_bit23_global(1,ppc_addresses)
  clear(0x4000);finish()
  with debug.paused():
   final_s=debug.read([(1,a) for a in setup_addresses])
   final_p=debug.read([(0,a) for a in ppc_addresses])
  assert all(v&0x200000 for v in final_s) and all(v&0x800000 for v in final_p)
 debug.close()
 ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
 ef('eglDestroyContext',U,P,P)(display,context)
 ef('eglDestroySurface',U,P,P)(display,surface)
 ef('eglTerminate',U,P)(display)
