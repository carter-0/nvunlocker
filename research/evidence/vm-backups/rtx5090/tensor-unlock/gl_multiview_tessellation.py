"""Validate both tessellation shader stages during multiview rendering; no hardware controls."""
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

try:
 vs=shader_object(0x8b31,"""#version 450
#extension GL_OVR_multiview2 : require
layout(num_views=2) in;
void main(){gl_Position=vec4(gl_VertexID==1?3.0:-1.0,gl_VertexID==2?3.0:-1.0,0,1);}
""")
 tcs=shader_object(0x8e88,"""#version 450
#extension GL_EXT_multiview_tessellation_geometry_shader : require
layout(num_views=2) in;layout(vertices=3) out;
patch out uint controlTag;
void main(){
 gl_out[gl_InvocationID].gl_Position=gl_in[gl_InvocationID].gl_Position;
 if(gl_InvocationID==0){
  float level=4.0+float(gl_ViewID_OVR);
  gl_TessLevelOuter[0]=level;gl_TessLevelOuter[1]=level;gl_TessLevelOuter[2]=level;gl_TessLevelInner[0]=level;
  controlTag=100u+gl_ViewID_OVR;
 }
}
""")
 tes=shader_object(0x8e87,"""#version 450
#extension GL_EXT_multiview_tessellation_geometry_shader : require
layout(num_views=2) in;layout(triangles,equal_spacing,ccw) in;
patch in uint controlTag;flat out uint tag;
void main(){
 gl_Position=gl_TessCoord.x*gl_in[0].gl_Position+gl_TessCoord.y*gl_in[1].gl_Position+gl_TessCoord.z*gl_in[2].gl_Position;
 tag=controlTag*10u+gl_ViewID_OVR;
}
""")
 fs=shader_object(0x8b30,"""#version 450
flat in uint tag;layout(location=0) out uint color;void main(){color=tag;}
""")
 p=link([vs,tcs,tes,fs])
 texture=U();gl('glGenTextures',None,I,C.POINTER(U))(1,C.byref(texture))
 gl('glBindTexture',None,U,U)(0x8c1a,texture.value)
 gl('glTexStorage3D',None,U,I,U,I,I,I)(0x8c1a,1,0x8236,16,16,2)
 framebuffer=U();gl('glGenFramebuffers',None,I,C.POINTER(U))(1,C.byref(framebuffer))
 gl('glBindFramebuffer',None,U,U)(0x8d40,framebuffer.value)
 gl('glFramebufferTextureMultiviewOVR',None,U,U,U,I,I,I)(0x8d40,0x8ce0,texture.value,0,0,2)
 status=gl('glCheckFramebufferStatus',U,U)(0x8d40);check()
 assert status==0x8cd5,hex(status)
 vao=U();gl('glGenVertexArrays',None,I,C.POINTER(U))(1,C.byref(vao));gl('glBindVertexArray',None,U)(vao.value)
 gl('glViewport',None,I,I,I,I)(0,0,16,16)
 gl('glPatchParameteri',None,U,I)(0x8e72,3)
 gl('glUseProgram',None,U)(p);gl('glDrawArrays',None,U,I,I)(14,0,3)
 gl('glMemoryBarrier',None,U)(0xffffffff);gl('glFinish',None)();check()
 data=(U*512)();gl('glGetTexImage',None,U,I,U,U,P)(0x8c1a,0,0x8d94,0x1405,data);check()
 assert list(data)==[1000]*256+[1011]*256,('view data mismatch',list(data)[:4],list(data)[256:260])
 print(json.dumps({'kind':'multiview_tessellation','supported':True,'views':2,'checked_pixels':512,'values':[1000,1011]}),flush=True)
except RuntimeError as error:
 print(json.dumps({'kind':'multiview_tessellation','supported':False,'compile_error':str(error)}),flush=True)
assert ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
