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
deep_program=program('''#version 430
layout(local_size_x=128) in;layout(binding=0) uniform usampler3D src;
layout(std430,binding=0) buffer Out{uint values[];};uniform uint count;
void main(){uint i=gl_GlobalInvocationID.x;if(i<count)values[i]=texelFetch(src,ivec3(i&3u,(i>>2)&3u,i>>4),0).r;}''')
write_ms=program('''#version 430
layout(local_size_x=128) in;layout(r32ui,binding=0) writeonly uniform uimage2DMS dst;uniform uint count;uniform uint samples;
void main(){uint i=gl_GlobalInvocationID.x;if(i<count){uint pix=i/samples;imageStore(dst,ivec2(pix&15u,pix>>4),int(i%samples),uvec4(i*1664525u+1013904223u,0,0,0));}}''')
read_ms=program('''#version 430
layout(local_size_x=128) in;layout(binding=0) uniform usampler2DMS src;
layout(std430,binding=0) buffer Out{uint values[];};uniform uint count;uniform uint samples;
void main(){uint i=gl_GlobalInvocationID.x;if(i<count){uint pix=i/samples;values[i]=texelFetch(src,ivec2(pix&15u,pix>>4),int(i%samples)).r;}}''')
use=gl('glUseProgram',None,U);loc=gl('glGetUniformLocation',I,U,C.c_char_p);uniform=gl('glUniform1ui',None,I,U)
dispatch=gl('glDispatchCompute',None,U,U,U);barrier=gl('glMemoryBarrier',None,U);finish=gl('glFinish',None)
gen_tex=gl('glGenTextures',None,I,C.POINTER(U));bind_tex=gl('glBindTexture',None,U,U);delete_tex=gl('glDeleteTextures',None,I,C.POINTER(U))
gen_buf=gl('glGenBuffers',None,I,C.POINTER(U));bind_buf=gl('glBindBuffer',None,U,U);delete_buf=gl('glDeleteBuffers',None,I,C.POINTER(U))
buffer_data=gl('glBufferData',None,U,C.c_ssize_t,P,U)
bind_base=gl('glBindBufferBase',None,U,U,U);get_data=gl('glGetBufferSubData',None,U,C.c_ssize_t,C.c_ssize_t,P)
tex_image3d=gl('glTexImage3D',None,U,I,I,I,I,I,I,U,U,P)
tex_param=gl('glTexParameteri',None,U,U,I)
tex_level=gl('glGetTexLevelParameteriv',None,U,I,U,C.POINTER(I))
def expected(n):return array('I',((i*1664525+1013904223)&0xffffffff for i in range(n)))
def run_read(p,n,samples=0):
 b=U();gen_buf(1,C.byref(b));bind_buf(0x90d2,b.value);buffer_data(0x90d2,n*4,None,0x88e9);bind_base(0x90d2,0,b.value)
 use(p);uniform(loc(p,b'count'),n)
 if samples:uniform(loc(p,b'samples'),samples)
 dispatch((n+127)//128,1,1);barrier(0xffffffff);finish();check()
 result=C.create_string_buffer(n*4);get_data(0x90d2,0,n*4,result);check();delete_buf(1,C.byref(b))
 assert result.raw==expected(n).tobytes(),('data mismatch',n,samples)
 return n

for depth in (16384,16385,32767,32768,65536):
 n=16*depth;host=expected(n);data=(U*n).from_buffer(host)
 texture=U();gen_tex(1,C.byref(texture));bind_tex(0x806f,texture.value)
 tex_param(0x806f,0x2801,0x2600);tex_param(0x806f,0x2800,0x2600)
 gl('glTexStorage3D',None,U,I,U,I,I,I)(0x806f,1,0x8236,4,4,depth)
 error=geterror();result={'kind':'deep_texture','api':'immutable_storage','dimensions':[4,4,depth],'allocation_error':error}
 if not error:
  gl('glTexSubImage3D',None,U,I,I,I,I,I,I,I,U,U,P)(0x806f,0,0,0,0,4,4,depth,0x8d94,0x1405,data);check()
  observed=I();tex_level(0x806f,0,0x8071,C.byref(observed));check();assert observed.value==depth
  result['checked_texels']=run_read(deep_program,n)
 delete_tex(1,C.byref(texture));print(json.dumps(result),flush=True)

internal=gl('glGetInternalformativ',None,U,U,U,I,C.POINTER(I))
count=I();internal(0x9100,0x8236,0x9380,1,C.byref(count));check()
assert 0<=count.value<=128
counts=(I*max(1,count.value))();internal(0x9100,0x8236,0x80a9,count.value,counts);check()
print(json.dumps({'kind':'r32ui_sample_counts','values':list(counts)[:count.value]}),flush=True)
image_ms=gl('glTexImage2DMultisample',None,U,I,U,I,I,U)
bind_image=gl('glBindImageTexture',None,U,U,I,U,I,U,U)
raster_program=link([
 shader_object(0x8b31,"#version 450\nvoid main(){gl_Position=vec4(gl_VertexID==1?3.0:-1.0,gl_VertexID==2?3.0:-1.0,0,1);}"),
 shader_object(0x8b30,"#version 450\nlayout(location=0)out uint color;void main(){uint pix=uint(gl_FragCoord.x)+16u*uint(gl_FragCoord.y);uint i=pix*uint(gl_NumSamples)+uint(gl_SampleID);color=i*1664525u+1013904223u;}")])
vao=U();gl('glGenVertexArrays',None,I,C.POINTER(U))(1,C.byref(vao));gl('glBindVertexArray',None,U)(vao.value)
framebuffer=U();gl('glGenFramebuffers',None,I,C.POINTER(U))(1,C.byref(framebuffer))
bind_framebuffer=gl('glBindFramebuffer',None,U,U)
attach=gl('glFramebufferTexture2D',None,U,U,U,U,I)
framebuffer_status=gl('glCheckFramebufferStatus',U,U)
get_sample=gl('glGetMultisamplefv',None,U,U,P)
gl('glViewport',None,I,I,I,I)(0,0,16,16)
gl('glEnable',None,U)(0x809d);gl('glEnable',None,U)(0x8c36);gl('glMinSampleShading',None,C.c_float)(1.0)
for samples in (8,16,32,64):
 texture=U();gen_tex(1,C.byref(texture));bind_tex(0x9100,texture.value)
 image_ms(0x9100,samples,0x8236,16,16,1)
 error=geterror();result={'kind':'multisample_image','requested_samples':samples,'allocation_error':error}
 if not error:
  observed=I();tex_level(0x9100,0,0x9106,C.byref(observed));check();actual=observed.value
  result['allocated_samples']=actual;assert samples<=actual<=64
  n=256*actual;bind_image(0,texture.value,0,0,0,0x88b9,0x8236)
  use(write_ms);uniform(loc(write_ms,b'count'),n);uniform(loc(write_ms,b'samples'),actual)
  dispatch((n+127)//128,1,1);barrier(0xffffffff);finish();check()
  result['checked_samples']=run_read(read_ms,n,actual)
  bind_framebuffer(0x8d40,framebuffer.value);attach(0x8d40,0x8ce0,0x9100,texture.value,0)
  status=framebuffer_status(0x8d40);result['framebuffer_status']=hex(status);check()
  if status==0x8cd5:
   positions=[]
   for sample in range(actual):
    position=(C.c_float*2)();get_sample(0x8e50,sample,position);check();positions.append(tuple(position))
   result['distinct_sample_positions']=len(set(positions))
   use(raster_program);gl('glDrawArrays',None,U,I,I)(4,0,3);barrier(0xffffffff);finish();check()
   result['checked_rasterized_samples']=run_read(read_ms,n,actual)
  bind_framebuffer(0x8d40,0)

 delete_tex(1,C.byref(texture));print(json.dumps(result),flush=True)
finish();check()
assert ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
