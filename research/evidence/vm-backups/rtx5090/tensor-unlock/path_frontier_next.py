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

assert 'GL_NV_path_rendering' in glGetString(0x1f03).decode().split()
F=C.c_float
frame=U();extension('glGenFramebuffers',None,I,C.POINTER(U))(1,C.byref(frame));extension('glBindFramebuffer',None,U,U)(0x8d40,frame.value)
rbs=(U*2)();extension('glGenRenderbuffers',None,I,C.POINTER(U))(2,rbs)
for rb,fmt,attachment in ((rbs[0],0x8058,0x8ce0),(rbs[1],0x88f0,0x821a)):
 extension('glBindRenderbuffer',None,U,U)(0x8d41,rb)
 extension('glRenderbufferStorage',None,U,U,I,I)(0x8d41,fmt,size,size)
 extension('glFramebufferRenderbuffer',None,U,U,U,U)(0x8d40,attachment,0x8d41,rb)
assert extension('glCheckFramebufferStatus',U,U)(0x8d40)==0x8cd5
extension('glViewport',None,I,I,I,I)(0,0,size,size)
for mode in (0x1700,0x1701):extension('glMatrixLoadIdentityEXT',None,U)(mode)
extension('glMatrixOrthoEXT',None,U,*([C.c_double]*6))(0x1701,0,size,0,size,-1,1)
extension('glColor4f',None,F,F,F,F)(0.25,0.75,1,1)
extension('glClearColor',None,F,F,F,F)(0,0,0,0)
extension('glClearStencil',None,I)(0)
extension('glEnable',None,U)(0x0b90)
extension('glStencilFunc',None,U,I,U)(0x0205,0,255)
extension('glStencilOp',None,U,U,U)(0x1e00,0x1e00,0)
extension('glStencilMask',None,U)(255)
path=extension('glGenPathsNV',U,I)(1)
svg=b'M0.5 2 C0.1 0.2 2.5 0.0 3.2 1.2 C3.9 2.4 2.2 3.6 0.5 2 Z'
extension('glPathStringNV',None,U,U,I,P)(path,0x9070,len(svg),svg)
extension('glPathParameterfNV',None,U,U,F)(path,0x9075,0.4)
count=16384
paths=(U*count)(*([path]*count));transforms=(F*(count*2))()
for i in range(count):transforms[2*i]=(i&255)*4;transforms[2*i+1]=(i>>8)*4
fill=extension('glStencilFillPathInstancedNV',None,I,U,P,U,U,U,U,P)
stroke=extension('glStencilStrokePathInstancedNV',None,I,U,P,U,I,U,U,P)
cover_fill=extension('glCoverFillPathInstancedNV',None,I,U,P,U,U,U,P)
cover_stroke=extension('glCoverStrokePathInstancedNV',None,I,U,P,U,U,U,P)
dash=extension('glPathDashArrayNV',None,U,I,P)
pattern=(F*2)(0.3,0.3)
queryid=U();extension('glGenQueries',None,I,C.POINTER(U))(1,C.byref(queryid))
clear=extension('glClear',None,U);finish=extension('glFinish',None)
begin=extension('glBeginQuery',None,U,U);end=extension('glEndQuery',None,U)
time_query=extension('glGetQueryObjectui64v',None,U,U,P)
check()
def draw(mode):
 if mode=='fill':
  fill(count,0x1405,paths,0,0x9088,255,0x9090,transforms)
  cover_fill(count,0x1405,paths,0,0x909c,0x9090,transforms)
 else:
  stroke(count,0x1405,paths,0,1,255,0x9090,transforms)
  cover_stroke(count,0x1405,paths,0,0x909c,0x9090,transforms)
states=os.getenv('PATH_STATES','current').split(',')
control=Path('/root/tensor-unlock/pmu-unlock/pmu_graphics_control_next.py')
def apply(state):
 r=subprocess.run(['python3',str(control),state],cwd=control.parent,capture_output=True,text=True)
 assert r.returncode==0,(r.stdout,r.stderr)
try:
 for state in states:
  finish()
  if state!='current':apply(state)
  for mode in ('fill','stroke','dashed_stroke'):
   dash(path,2 if mode=='dashed_stroke' else 0,pattern if mode=='dashed_stroke' else None)
   clear(0x4500);draw(mode);finish();check();times=[]
   for sample in range(3):
    clear(0x4500);begin(0x88bf,queryid.value)
    for _ in range(16):draw(mode)
    end(0x88bf);elapsed=C.c_ulonglong();time_query(queryid.value,0x8866,C.byref(elapsed));check();times.append(elapsed.value/1e6)
   data=C.create_string_buffer(size*size*4)
   extension('glReadPixels',None,I,I,I,I,U,U,P)(0,0,size,size,0x1908,0x1401,data);check();pixels=data.raw;assert any(pixels)
   print(json.dumps({'state':state,'mode':mode,'path_instances':count*16,'ms':statistics.median(times),'times':times,'sha256':hashlib.sha256(pixels).hexdigest(),'nonzero_pixels':sum(v!=0 for v in pixels[3::4])}),flush=True)
finally:
 finish()
 if states!=['current']:apply('field0')
 ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
 ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
