"""Headless EGL/OpenGL comparison; read-only unless FRONTIER_STATES selects the research helper."""
import ctypes as C
import hashlib
import json
import statistics
import os
import subprocess
import time
from pathlib import Path

egl = C.CDLL('libEGL.so.1')
P, I, U = C.c_void_p, C.c_int, C.c_uint
def ef(name, result, *args):
    f = getattr(egl, name); f.restype = result; f.argtypes = args; return f
getproc = ef('eglGetProcAddress', P, C.c_char_p)
def extension(name, result, *args):
    address = getproc(name.encode())
    assert address, name
    return C.CFUNCTYPE(result, *args)(address)
def attrs(*values): return (I * len(values))(*values)
query = extension('eglQueryDevicesEXT', U, I, C.POINTER(P), C.POINTER(I))
devices = (P * 16)(); count = I()
assert query(16, devices, C.byref(count)) and count.value
platform = extension('eglGetPlatformDisplayEXT', P, U, P, C.POINTER(I))
display = platform(0x313F, devices[0], None)
major, minor = I(), I()
assert ef('eglInitialize', U, P, C.POINTER(I), C.POINTER(I))(display, C.byref(major), C.byref(minor))
assert ef('eglBindAPI', U, U)(0x30A2)
config = P(); n = I()
requested_samples = int(os.getenv('FRONTIER_SAMPLES', '0'))
assert requested_samples in (0, 2, 4, 8)
config_attrs = [0x3033, 1, 0x3040, 8, 0x3024, 8, 0x3023, 8, 0x3022, 8, 0x3021, 8]
config_attrs += [0x3032, int(requested_samples != 0), 0x3031, requested_samples]
assert ef('eglChooseConfig', U, P, C.POINTER(I), C.POINTER(P), I, C.POINTER(I))(
    display, attrs(*config_attrs, 0x3038),
    C.byref(config), 1, C.byref(n)) and n.value
size = int(os.getenv('FRONTIER_SIZE','1024'))
assert size in (1024,2048,4096)
surface = ef('eglCreatePbufferSurface', P, P, P, C.POINTER(I))(display, config, attrs(0x3057, size, 0x3056, size, 0x3038))
context_attrs = [0x3098, 4, 0x30FB, 5]
context_attrs += [0x30FD, 2]
context = ef('eglCreateContext', P, P, P, P, C.POINTER(I))(display, config, None, attrs(*context_attrs, 0x3038))
assert surface and context
assert ef('eglMakeCurrent', U, P, P, P, P)(display, surface, surface, context)
glGetString = extension('glGetString', C.c_char_p, U)
renderer = glGetString(0x1F01).decode()
assert '5090' in renderer and 'llvmpipe' not in renderer.lower(), renderer
actual_samples = I()
extension('glGetIntegerv', None, U, C.POINTER(I))(0x80A9,C.byref(actual_samples))
assert actual_samples.value == requested_samples, (requested_samples,actual_samples.value)
print(json.dumps({'renderer': renderer, 'vendor': glGetString(0x1F00).decode(), 'version': glGetString(0x1F02).decode(), 'samples':actual_samples.value}), flush=True)
GetError = extension('glGetError', U)
def check():
    error = GetError(); assert error == 0, hex(error)



F=C.c_float
finish=extension('glFinish',None)
viewport=extension('glViewport',None,I,I,I,I);viewport(0,0,size,size)
clear_color=extension('glClearColor',None,F,F,F,F);clear=extension('glClear',None,U)
clear_color(0,0,0,1)
windowpos=extension('glWindowPos2i',None,I,I)
color=extension('glColor4f',None,F,F,F,F)
pixelstore=extension('glPixelStorei',None,U,I)
drawpixels=extension('glDrawPixels',None,I,I,U,U,P)
copypixels=extension('glCopyPixels',None,I,I,I,I,U)
bitmap=extension('glBitmap',None,I,I,F,F,F,F,P)
readpixels=extension('glReadPixels',None,I,I,I,I,U,U,P)
bind=extension('glBindBuffer',None,U,U)
bufferdata=extension('glBufferData',None,U,C.c_ssize_t,P,U)
pbo=U();extension('glGenBuffers',None,I,P)(1,C.byref(pbo))
q=U();extension('glGenQueries',None,I,P)(1,C.byref(q))
begin=extension('glBeginQuery',None,U,U);end=extension('glEndQuery',None,U)
getquery=extension('glGetQueryObjectui64v',None,U,U,P)
W=H=512
rgba=bytes(v for y in range(H) for x in range(W) for v in ((x^y)&255,(3*x+7*y)&255,(255-x)&255,255))
rgba_buffer=C.create_string_buffer(rgba)
bitmap_data=bytes(0xaa if y%2==0 else 0x55 for y in range(H) for _ in range(W//8))
bitmap_buffer=C.create_string_buffer(bitmap_data)
expected_bitmap=bytes(v for y in range(H) for x in range(W) for v in ((255,255,255,255) if (x+y)%2==0 else (0,0,0,255)))

def upload(data):
 bind(0x88ec,pbo.value);bufferdata(0x88ec,C.sizeof(data)-1,data,0x88e4)

def check_pixels(x,y,w,h,expected):
 data=(C.c_ubyte*(w*h*4))();readpixels(x,y,w,h,0x1908,0x1401,data);check()
 actual=bytes(data);errors=sum(a!=b for a,b in zip(actual,expected))
 assert not errors,(errors,actual[:32],expected[:32])
 return hashlib.sha256(actual).hexdigest()

def timed(name,fn,verify):
 fn();finish();check();digest=verify();gpu=[];wall=[]
 for _ in range(3):
  finish();start=time.perf_counter();begin(0x88bf,q.value);fn();end(0x88bf)
  elapsed=C.c_uint64();getquery(q.value,0x8866,C.byref(elapsed));check()
  wall.append((time.perf_counter()-start)*1000);gpu.append(elapsed.value/1e6)
 assert verify()==digest
 print(json.dumps({'case':name,'gpu_ms':statistics.median(gpu),'wall_ms':statistics.median(wall),
  'gpu_samples_ms':gpu,'sha256':digest,'errors':0}),flush=True)
try:
 pixelstore(0x0cf5,4);clear(0x4000);upload(rgba_buffer)
 def pixel_draw():
  for _ in range(64):windowpos(0,0);drawpixels(W,H,0x1908,0x1401,None)
 timed('drawpixels_pbo_512x512_64',pixel_draw,lambda:check_pixels(0,0,W,H,rgba))
 bind(0x88ec,0)
 def pixel_copy():
  for _ in range(64):windowpos(512,512);copypixels(0,0,W,H,0x1800)
 timed('copypixels_512x512_64',pixel_copy,lambda:check_pixels(512,512,W,H,rgba))
 clear(0x4000);pixelstore(0x0cf5,1);upload(bitmap_buffer);color(1,1,1,1)
 def bitmap_draw():
  for _ in range(64):windowpos(0,0);bitmap(W,H,0,0,0,0,None)
 timed('bitmap_pbo_512x512_64',bitmap_draw,lambda:check_pixels(0,0,W,H,expected_bitmap))
 bind(0x88ec,0);clear(0x4000)
 small=C.create_string_buffer(bytes([0xff]*32));color(1,1,1,1)
 dl=extension('glGenLists',U,I)(1)
 extension('glNewList',None,U,U)(dl,0x1300)
 for _ in range(4096):windowpos(0,0);bitmap(16,16,0,0,0,0,small)
 extension('glEndList',None)();check()
 call=extension('glCallList',None,U)
 timed('bitmap_display_list_16x16_4096',lambda:call(dl),lambda:check_pixels(0,0,16,16,bytes([255]*1024)))
finally:
 finish()
 ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
 ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
