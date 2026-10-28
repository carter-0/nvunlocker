import ctypes as C,json,re
from pathlib import Path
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
header='\n'.join(Path(p).read_text() for p in ('/usr/include/GL/glcorearb.h','/usr/include/GL/glext.h') if Path(p).exists())
enums={name:int(value,16) for name,value in re.findall(r'^#define\s+(GL_MAX_\w+)\s+(0x[0-9a-fA-F]+)\b',header,re.M)}
get64=ext('glGetInteger64v',None,U,P)
for name,enum in sorted(enums.items()):
 buf=(C.c_int64*64)();get64(enum,buf);error=geterror()
 limits[name]={'error':error,'values':list(buf)[:2] if name=='GL_MAX_VIEWPORT_DIMS' else list(buf)[:1]} if error==0 else {'error':error}
print(json.dumps({'kind':'gl_limits','renderer':renderer,'query_count':len(limits),'limits':limits}),flush=True)
assert ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)

cl=C.CDLL('libOpenCL.so.1')
def cf(name,result,*args):
 f=getattr(cl,name);f.restype=result;f.argtypes=args;return f
platforms=(P*8)();n=U();assert cf('clGetPlatformIDs',I,U,P,P)(8,platforms,C.byref(n))==0 and n.value
devices=(P*8)();assert cf('clGetDeviceIDs',I,P,C.c_ulonglong,U,P,P)(platforms[0],4,8,devices,C.byref(n))==0 and n.value
dev=devices[0];query=cf('clGetDeviceInfo',I,P,U,C.c_size_t,P,P)
header=Path('/usr/include/CL/cl.h').read_text()
enums={name:int(value,16) for name,value in re.findall(r'^#define\s+(CL_DEVICE_\w+)\s+(0x[0-9a-fA-F]+)\b',header,re.M) if 0x1000<=int(value,16)<0x1100 and name not in ('CL_DEVICE_PLATFORM','CL_DEVICE_PARENT_DEVICE')}
info={}
for name,enum in sorted(enums.items()):
 size=C.c_size_t();status=query(dev,enum,0,None,C.byref(size))
 if status!=0:info[name]={'status':status};continue
 assert size.value<=65536,(name,size.value)
 buf=C.create_string_buffer(size.value);status=query(dev,enum,size.value,buf,None)
 raw=buf.raw
 if name in ('CL_DEVICE_NAME','CL_DEVICE_VENDOR','CL_DEVICE_VERSION','CL_DEVICE_EXTENSIONS','CL_DEVICE_PROFILE','CL_DEVICE_OPENCL_C_VERSION','CL_DEVICE_BUILT_IN_KERNELS','CL_DEVICE_IL_VERSION'):
  value=raw.rstrip(b'\0').decode(errors='replace')
 elif size.value in (1,2,4,8):value=int.from_bytes(raw,'little')
 else:value=raw.hex()
 info[name]={'status':status,'bytes':size.value,'value':value}
print(json.dumps({'kind':'cl_limits','query_count':len(info),'limits':info}),flush=True)
