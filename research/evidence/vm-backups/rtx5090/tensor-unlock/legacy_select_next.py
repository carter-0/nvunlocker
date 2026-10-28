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
extension('glViewport',None,I,I,I,I)(0,0,size,size)
for mode in (0x1700,0x1701):extension('glMatrixLoadIdentityEXT',None,U)(mode)
vertices=262143
payload=(F*(vertices*3))()
for i in range(vertices):
 tri,corner=divmod(i,3)
 x,y=(tri&255)/160.0-0.8,((tri>>8)&255)/160.0-0.8
 payload[i*3]=x+(0.003 if corner==1 else 0)
 payload[i*3+1]=y+(0.003 if corner==2 else 0)
 payload[i*3+2]=((tri&31)-16)/32.0
buffer=U();extension('glGenBuffers',None,I,P)(1,C.byref(buffer))
extension('glBindBuffer',None,U,U)(0x8892,buffer.value)
extension('glBufferData',None,U,C.c_ssize_t,P,U)(0x8892,C.sizeof(payload),payload,0x88e4)
extension('glEnableClientState',None,U)(0x8074)
extension('glVertexPointer',None,I,U,I,P)(3,0x1406,0,None)
draw=extension('glDrawArrays',None,U,I,I)
render_mode=extension('glRenderMode',I,U)
initnames=extension('glInitNames',None);pushname=extension('glPushName',None,U);loadname=extension('glLoadName',None,U)
selectbuf=(U*4096)();feedbackbuf=(F*(16384*4))()
select_buffer=extension('glSelectBuffer',None,I,P);feedback_buffer=extension('glFeedbackBuffer',None,I,U,P)
finish=extension('glFinish',None)
displaylist=extension('glGenLists',U,I)(1)
extension('glNewList',None,U,U)(displaylist,0x1300);draw(4,0,vertices);extension('glEndList',None)();check()
call_list=extension('glCallList',None,U)
def execute(mode):
 if mode=='feedback_points':
  feedback_buffer(len(feedbackbuf),0x0601,feedbackbuf);render_mode(0x1c01)
  draw(0,0,16384);count=render_mode(0x1c00)
  assert count==len(feedbackbuf),(mode,count)
  assert all(feedbackbuf[i*4]==0x0701 for i in range(16384))
  data=bytes(feedbackbuf)
 else:
  select_buffer(len(selectbuf),selectbuf);render_mode(0x1c02);initnames();pushname(0)
  for group in range(16):
   loadname(group+1)
   if mode=='select_display_list':call_list(displaylist)
   else:draw(0 if mode=='select_points' else 4,0,vertices)
  count=render_mode(0x1c00)
  assert count==16,(mode,count)
  assert all(selectbuf[i*4]==1 and selectbuf[i*4+3]==i+1 and selectbuf[i*4+1]<selectbuf[i*4+2] for i in range(16))
  data=bytes(selectbuf)[:16*4*4]
 check();return hashlib.sha256(data).hexdigest()
states=os.getenv('SELECT_STATES','current').split(',')
control=Path('/root/tensor-unlock/pmu-unlock/pmu_graphics_control_next.py')
def apply(state):
 r=subprocess.run(['python3',str(control),state],cwd=control.parent,capture_output=True,text=True)
 assert r.returncode==0,(r.stdout,r.stderr)
try:
 for state in states:
  finish()
  if state!='current':apply(state)
  for mode in ('select_points','select_triangles','select_display_list','feedback_points'):
   digest=execute(mode);times=[]
   for _ in range(5):
    finish();start=time.perf_counter();actual=execute(mode);times.append((time.perf_counter()-start)*1000)
    assert actual==digest
   print(json.dumps({'state':state,'mode':mode,'wall_ms':statistics.median(times),'samples_ms':times,'sha256':digest}),flush=True)
finally:
 finish()
 if states!=['current']:apply('field0')
 ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
 ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
