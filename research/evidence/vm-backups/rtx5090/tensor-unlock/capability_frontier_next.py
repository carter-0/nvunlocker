"""Read CUDA attributes and EGL/OpenGL capabilities on the authorized GPU."""
import ctypes as C
import json
import re
from pathlib import Path

cuda=C.CDLL('libcuda.so.1')
cuda.cuInit.argtypes=[C.c_uint];cuda.cuInit.restype=C.c_int
assert cuda.cuInit(0)==0
cuda.cuDeviceGetAttribute.argtypes=[C.POINTER(C.c_int),C.c_int,C.c_int]
cuda.cuDeviceGetAttribute.restype=C.c_int
header=Path('/usr/local/cuda/include/cuda.h').read_text()
attributes={int(value):name for name,value in re.findall(r'\b(CU_DEVICE_ATTRIBUTE_\w+)\s*=\s*(\d+)',header) if name!='CU_DEVICE_ATTRIBUTE_MAX'}
result={}
for number,name in sorted(attributes.items()):
    value=C.c_int()
    status=cuda.cuDeviceGetAttribute(C.byref(value),number,0)
    result[name]={'status':status,'value':value.value if status==0 else None}
print(json.dumps({'kind':'cuda','attributes':result}),flush=True)

egl=C.CDLL('libEGL.so.1')
P,I,U=C.c_void_p,C.c_int,C.c_uint
def ef(name,result,*args):
    f=getattr(egl,name);f.restype=result;f.argtypes=args;return f
getproc=ef('eglGetProcAddress',P,C.c_char_p)
def ext(name,result,*args):
    address=getproc(name.encode());assert address,name
    return C.CFUNCTYPE(result,*args)(address)
def attrs(*items):return (I*len(items))(*items)
devices=(P*16)();n=I()
assert ext('eglQueryDevicesEXT',U,I,C.POINTER(P),C.POINTER(I))(16,devices,C.byref(n)) and n.value
display=ext('eglGetPlatformDisplayEXT',P,U,P,C.POINTER(I))(0x313f,devices[0],None)
major,minor=I(),I()
assert ef('eglInitialize',U,P,C.POINTER(I),C.POINTER(I))(display,C.byref(major),C.byref(minor))
configs=(P*1024)();count=I()
assert ef('eglGetConfigs',U,P,C.POINTER(P),I,C.POINTER(I))(display,configs,1024,C.byref(count))
getconfig=ef('eglGetConfigAttrib',U,P,P,I,C.POINTER(I))
sample_counts=set()
for config in configs[:count.value]:
    samples,renderable,surface=I(),I(),I()
    assert getconfig(display,config,0x3031,C.byref(samples))
    assert getconfig(display,config,0x3040,C.byref(renderable))
    assert getconfig(display,config,0x3033,C.byref(surface))
    if renderable.value&8 and surface.value&1:sample_counts.add(samples.value)
assert ef('eglBindAPI',U,U)(0x30a2)
config=P();n=I()
assert ef('eglChooseConfig',U,P,C.POINTER(I),C.POINTER(P),I,C.POINTER(I))(display,attrs(0x3033,1,0x3040,8,0x3024,8,0x3023,8,0x3022,8,0x3038),C.byref(config),1,C.byref(n)) and n.value
surface=ef('eglCreatePbufferSurface',P,P,P,C.POINTER(I))(display,config,attrs(0x3057,64,0x3056,64,0x3038))
context=ef('eglCreateContext',P,P,P,P,C.POINTER(I))(display,config,None,attrs(0x3098,4,0x30fb,5,0x3038))
assert surface and context
assert ef('eglMakeCurrent',U,P,P,P,P)(display,surface,surface,context)
getstring=ext('glGetString',C.c_char_p,U)
renderer=getstring(0x1f01).decode();assert '5090' in renderer
getint=ext('glGetIntegerv',None,U,P)
geterror=ext('glGetError',U)
getstrindex=ext('glGetStringi',C.c_char_p,U,U)
count=I();getint(0x821d,C.byref(count))
extensions=sorted(getstrindex(0x1f03,index).decode() for index in range(count.value))
limits={}
for name,enum in {
 'MAX_SAMPLES':0x8d57,'MAX_COLOR_TEXTURE_SAMPLES':0x910e,'MAX_DEPTH_TEXTURE_SAMPLES':0x910f,
 'MAX_INTEGER_SAMPLES':0x9110,'MAX_FRAMEBUFFER_SAMPLES':0x9318,'MAX_VIEWPORTS':0x825b,
 'MAX_CLIP_DISTANCES':0x0d32,'MAX_CULL_DISTANCES':0x82f9,'MAX_COMBINED_CLIP_AND_CULL_DISTANCES':0x82fa,
 'MAX_TEXTURE_SIZE':0x0d33,'MAX_RENDERBUFFER_SIZE':0x84e8,'MAX_ARRAY_TEXTURE_LAYERS':0x88ff,
 'MAX_COLOR_ATTACHMENTS':0x8cdf,'MAX_DRAW_BUFFERS':0x8824,'MAX_IMAGE_UNITS':0x8f38,
 'MAX_COMPUTE_SHARED_MEMORY_SIZE':0x8262,'MAX_SHADER_STORAGE_BUFFER_BINDINGS':0x90dd,
 'MAX_UNIFORM_BUFFER_BINDINGS':0x8a2f,'MAX_VERTEX_ATTRIBS':0x8869,
 'GPU_MULTICAST_SUPPORTED_NV':0x92b1,
}.items():
 value=I();getint(enum,C.byref(value));error=geterror()
 limits[name]={'error':error,'value':value.value if error==0 else None}
print(json.dumps({'kind':'opengl','renderer':renderer,'extensions':extensions,'limits':limits,'egl_pbuffer_sample_counts':sorted(sample_counts)}),flush=True)
assert ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
