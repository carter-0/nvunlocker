"""Read-only ordinary debugger inspection of our own live EGL context."""
import ctypes as C
import hashlib
import json
import statistics
import os
import subprocess
import time
import sys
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



# Force creation and initialization of the actual graphics channel.
F=C.c_float
try:
 extension('glClearColor',None,F,F,F,F)(0.25,0.5,0.75,1.0)
 extension('glClear',None,U)(0x4000)
 extension('glFinish',None)();check()
 print(json.dumps({'owned_egl_ready':os.getpid()}),flush=True)
 if os.getenv('OWNED_RAW_READ')=='1':
  sys.path.insert(0,'/root/tensor-unlock/pmu-unlock')
  from pmu_transport import PmuAccess
  raw=PmuAccess()
  try:print(json.dumps({'peer_gpc0_setup':hex(raw.read_reg(0x500800))}),flush=True)
  finally:raw.close()
 if os.getenv('OWNED_ALLOC_TRACE'):
  from owned_gl_debugger import OwnedGLDebugger
  debug=OwnedGLDebugger(os.environ['OWNED_ALLOC_TRACE'])
  try:
   with debug.paused():initial=debug.read([(0,0x823814),(1,0x500800)])
   if os.getenv('OWNED_GPC_LAYOUT')=='1':
    # Two independent signatures test the legacy 0x8000 GPC stride at
    # physical GPC2. GPC1 is disabled on this card and is not accessed.
    with debug.paused():
     debug.read([(0,0x820c1c),(1,0x504330),(1,0x510800),(1,0x514330)])
   if os.getenv('OWNED_GPC_LAYOUT')=='2':
    debug.gpc_masks()
    with debug.paused():
     debug.read([(1,0x500800+i*0x10000) for i in range(11)])
   if os.getenv('OWNED_GPC_LAYOUT')=='3':
    debug.gpc_masks()
    with debug.paused():debug.read([(1,0x5b0800),(1,0x5b4330)])
   if os.getenv('OWNED_PPC_STATE')=='1':
    # Read-only check of the published GPC0/PPC0 aperture: PES +0x10,
    # PES HWW ESR, and CBM alpha/beta buffer sizes. No PPC writes.
    with debug.paused():debug.read([(1,a) for a in (0x503010,0x503038,0x5030c0)])
   if os.getenv('OWNED_PPC_STATE')=='2':
    masks=debug.ppc_masks()
    assert masks[0]==15,masks
    addresses=[0x503010+i*0x200 for i in range(4)]
    with debug.paused():debug.read([(1,a) for a in addresses])
   if os.getenv('OWNED_PPC_CYCLE')=='1':
    with debug.paused():before=debug.read([(1,0x503010)])[0]
    assert before==0x2ebb8bc7,hex(before)
    try:
     with debug.paused():debug.ppc_bit23_global(0)
     extension('glClear',None,U)(0x4000);extension('glFinish',None)();check()
     with debug.paused():after=debug.read([(1,0x503010)])[0]
     assert after==before&~0x800000,hex(after)
    finally:
     with debug.paused():debug.ppc_bit23_global(1)
     extension('glClear',None,U)(0x4000);extension('glFinish',None)();check()
     with debug.paused():restored=debug.read([(1,0x503010)])[0]
     assert restored==before,hex(restored)
   if os.getenv('OWNED_SETUP_CYCLE')=='1':
    assert initial[0]==0x330 and initial[1]&0x200000
    pixel=(C.c_uint8*4)()
    readpixel=extension('glReadPixels',None,I,I,I,I,U,U,P)
    readpixel(0,0,1,1,0x1908,0x1401,pixel);check()
    reference=list(pixel)
    try:
     with debug.paused():
      debug.setup_bit21(0)
      debug.read([(1,0x500800)])
     extension('glClear',None,U)(0x4000)
     extension('glFinish',None)();check()
     readpixel(0,0,1,1,0x1908,0x1401,pixel);check()
     assert list(pixel)==reference,(reference,list(pixel))
     with debug.paused():debug.read([(0,0x823814),(1,0x500800)])
     print(json.dumps({'after_change_pixel':list(pixel)}),flush=True)
     if os.getenv('OWNED_CONTEXT_PEER')=='1':
      env={k:v for k,v in os.environ.items() if not k.startswith('OWNED_')}
      env['OWNED_RAW_READ']='1'
      result=subprocess.run([sys.executable,__file__],env=env,capture_output=True,text=True,timeout=15)
      assert result.returncode==0,(result.stdout,result.stderr)
      peers=[json.loads(x) for x in result.stdout.splitlines() if x.startswith('{')]
      row=next(x for x in peers if 'peer_gpc0_setup' in x)
      print(json.dumps({'independent_peer':row}),flush=True)
      assert int(row['peer_gpc0_setup'],16)&0x200000,row
      extension('glClear',None,U)(0x4000);extension('glFinish',None)();check()
      with debug.paused():returned=debug.read([(1,0x500800)])[0]
      assert not returned&0x200000,hex(returned)
      print(json.dumps({'context_isolation_passed':True}),flush=True)
    finally:
     with debug.paused():debug.setup_bit21(1)
     extension('glClear',None,U)(0x4000);extension('glFinish',None)();check()
     with debug.paused():debug.read([(1,0x500800)])
  finally:debug.close()
 else:time.sleep(1)
finally:
 ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
 ef('eglDestroyContext',U,P,P)(display,context);ef('eglDestroySurface',U,P,P)(display,surface);ef('eglTerminate',U,P)(display)
