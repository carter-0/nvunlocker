"""Isolate setup bit21 and PPC bit23 inside our owned graphics context; preserve SKU selectors."""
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
if os.getenv('FRONTIER_COMPAT') == '1': context_attrs += [0x30FD, 2]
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
CreateShader = extension('glCreateShader', U, U)
ShaderSource = extension('glShaderSource', None, U, I, C.POINTER(C.c_char_p), C.POINTER(I))
CompileShader = extension('glCompileShader', None, U)
GetShaderiv = extension('glGetShaderiv', None, U, U, C.POINTER(I))
GetShaderInfoLog = extension('glGetShaderInfoLog', None, U, I, C.POINTER(I), P)
def shader(kind, text):
    obj = CreateShader(kind); source = C.c_char_p(text.encode())
    ShaderSource(obj, 1, C.byref(source), None); CompileShader(obj)
    ok = I(); GetShaderiv(obj, 0x8B81, C.byref(ok))
    if not ok.value:
        buf = C.create_string_buffer(8192); GetShaderInfoLog(obj, 8192, None, buf); raise RuntimeError(buf.value)
    return obj
vs = shader(0x8B31, '''#version 450
uniform int mode;
out vec4 col;
void main(){
 if(mode==3){
  gl_Position=vec4(gl_VertexID==1 ? 3.0:-1.0,gl_VertexID==2 ? 3.0:-1.0,0,1);
  col=vec4(1); for(int i=0;i<8;i++)gl_ClipDistance[i]=1; return;
 }
 int nv = mode==2 ? 3 : mode==1 ? 2 : 1;
 int prim=gl_VertexID/nv, vert=gl_VertexID%nv;
 int cell=(prim*149+17)&65535;
 vec2 p=vec2(cell&255,cell>>8)*4.0;
 if(mode==1) p += vert==0 ? vec2(0.25,0.25):vec2(7.25,3.25);
 if(mode==2) p += vert==0 ? vec2(0.25,0.25):vert==1 ? vec2(3.25,0.25):vec2(0.25,3.25);
 gl_Position=vec4(p/512.0-1.0,0,1);
 gl_ClipDistance[0]=p.x-128.25; gl_ClipDistance[1]=895.75-p.x;
 gl_ClipDistance[2]=p.y-128.25; gl_ClipDistance[3]=895.75-p.y;
 gl_ClipDistance[4]=p.x+p.y-512.25; gl_ClipDistance[5]=1535.75-p.x-p.y;
 gl_ClipDistance[6]=p.x-p.y+511.75; gl_ClipDistance[7]=511.75-p.x+p.y;
 col=vec4(float((prim>>3)&1),float((prim>>4)&1),0.75,0.7);
 gl_PointSize=2.0;
}''')
fs = shader(0x8B30, '''#version 450
in vec4 col;out vec4 color;uniform int noise;
void main(){if(noise!=0){uint v=uint(gl_FragCoord.x)+4096u*uint(gl_FragCoord.y);v=v*1664525u+1013904223u;v^=v>>13;v*=2246822519u;color=vec4(v&255u,(v>>8)&255u,(v>>16)&255u,255u)/255.0;}else color=col;}''')
program = extension('glCreateProgram', U)()
attach = extension('glAttachShader', None, U, U); attach(program, vs); attach(program, fs)
extension('glLinkProgram', None, U)(program)
ok = I(); extension('glGetProgramiv', None, U, U, C.POINTER(I))(program, 0x8B82, C.byref(ok)); assert ok.value
extension('glUseProgram', None, U)(program)
location = extension('glGetUniformLocation', I, U, C.c_char_p)(program, b'mode')
noise_location = extension('glGetUniformLocation', I, U, C.c_char_p)(program, b'noise')
vao = U(); extension('glGenVertexArrays', None, I, C.POINTER(U))(1, C.byref(vao)); extension('glBindVertexArray', None, U)(vao.value)
Viewport = extension('glViewport', None, I, I, I, I); Viewport(0, 0, size, size)
ClearColor = extension('glClearColor', None, C.c_float, C.c_float, C.c_float, C.c_float); ClearColor(0, 0, 0, 0)
Clear = extension('glClear', None, U)
Enable = extension('glEnable', None, U); Disable = extension('glDisable', None, U)
Enable(0x8642)
Enable(0x809D)
extension('glBlendFunc', None, U, U)(0x302, 0x303)
Width = extension('glLineWidth', None, C.c_float)
LogicOp = extension('glLogicOp', None, U)
LineStipple = extension('glLineStipple', None, I, C.c_ushort)
PolygonStipple = extension('glPolygonStipple', None, P)
stipple_pattern = (C.c_ubyte*128)(*([0x55,0x55,0x55,0x55,0xaa,0xaa,0xaa,0xaa]*16))
Draw = extension('glDrawArrays', None, U, I, I)
Finish = extension('glFinish', None)
Uniform = extension('glUniform1i', None, I, I)
queries = (U * 2)(); extension('glGenQueries', None, I, C.POINTER(U))(2, queries)
Begin = extension('glBeginQuery', None, U, U); End = extension('glEndQuery', None, U)
GetTime = extension('glGetQueryObjectui64v', None, U, U, C.POINTER(C.c_ulonglong))
Read = extension('glReadPixels', None, I, I, I, I, U, U, P)
check()
cases = [
    ('lines',1,1,False,1), ('smooth_lines',1,1,True,1),
    ('wide_lines',1,1,False,4), ('smooth_wide_lines',1,1,True,4),
    ('triangles',2,4,False,1), ('points',0,0,False,1),
    ('smooth_triangles',2,4,True,1), ('smooth_points',0,0,True,1),
    ('xor_lines',1,1,False,1), ('xor_triangles',2,4,False,1),
    ('clip1_triangles',2,4,False,1), ('clip8_triangles',2,4,False,1),
    ('clip8_lines',1,1,False,1), ('stipple_lines',1,1,False,1),
    ('stipple_smooth_lines',1,1,True,1), ('stipple_triangles',2,4,False,1)]
selected = os.getenv('FRONTIER_CASES', 'lines,smooth_lines,wide_lines,smooth_wide_lines,triangles,points').split(',')
def bench(state, name, mode, topology, smooth, width):
    vertices = 1048576 if mode != 2 else 1048575
    Uniform(location, mode); Width(width)
    logic = name.startswith('xor_')
    (Enable if logic else Disable)(0x0BF2)
    if logic: LogicOp(0x1506)
    ClearColor(0.125,0.25,0.375,0.5) if logic else ClearColor(0,0,0,0)
    clip_count = 8 if name.startswith('clip8_') else 1 if name.startswith('clip1_') else 0
    for index in range(8): (Enable if index < clip_count else Disable)(0x3000+index)
    if any('stipple' in x for x in selected):
        for cap in (0x0B24,0x0B42): Disable(cap)
        if name.startswith('stipple_'):
            if mode == 1: LineStipple(2,0x3c3c); Enable(0x0B24)
            else: PolygonStipple(stipple_pattern); Enable(0x0B42)
    for cap in (0x0B20, 0x0B41): Disable(cap)
    # POINT_SMOOTH needs a compatibility context; leave it untouched in the ordinary suite.
    if 'smooth_points' in selected: Disable(0x0B10)
    if smooth: Enable(0x0B20 if mode==1 else 0x0B41 if mode==2 else 0x0B10)
    (Enable if smooth else Disable)(0x0BE2)
    Clear(0x4000); Draw(topology,0,vertices); Finish(); check()
    with debug.paused():
        debug.setup_bit21(int(state[-3]), setup_addresses)
        debug.ppc_bit23_global(int(state[-1]), ppc_addresses)
    samples=[]
    for sample in range(5):
        Clear(0x4000); Begin(0x88BF,queries[0])
        for _ in range(4): Draw(topology,0,vertices)
        End(0x88BF); duration=C.c_ulonglong(); GetTime(queries[0],0x8866,C.byref(duration)); check()
        samples.append(duration.value/1e6)
    pixels=C.create_string_buffer(size*size*4)
    Read(0,0,size,size,0x1908,0x1401,pixels);check()
    assert any(pixels.raw), name
    with debug.paused():
        values=debug.read([(1,a) for a in setup_addresses])
        ppc_values=debug.read([(1,a) for a in ppc_addresses])
    assert all((v>>21)&1==int(state[-3]) for v in values), values
    assert all((v>>23)&1==int(state[-1]) for v in ppc_values), ppc_values
    digest=hashlib.sha256(pixels.raw).hexdigest()
    key=(name,state[-4:])
    same_bit_repeat=key not in reference_hashes or reference_hashes[key]==digest
    reference_hashes[key]=digest
    cross_bit_equal=(name,'s1p1') not in reference_hashes or reference_hashes[(name,'s1p1')]==digest
    dump = os.getenv('FRONTIER_DUMP_DIR')
    if dump and 'smooth' in name:
        folder=Path(dump); folder.mkdir(parents=True,exist_ok=True)
        (folder/(state+'-'+name+'.rgba')).write_bytes(pixels.raw)
    print(json.dumps({'state':state,'mode':name,'samples':actual_samples.value,'ms_median':statistics.median(samples),'ms_samples':samples,
                      'vertices':vertices*4,'sha256':digest,'same_bit_repeat':same_bit_repeat,
                      'cross_bit_equal':cross_bit_equal}),flush=True)
def readback(state):
    for cap in (0x0BE2,0x0BF2,0x0B20,0x0B41): Disable(cap)
    for index in range(8): Disable(0x3000+index)
    Uniform(location,3);Uniform(noise_location,1)
    Clear(0x4000);Draw(4,0,3);Finish();check()
    count=size*size*4
    pixels=C.create_string_buffer(count)
    for _ in range(2):Read(0,0,size,size,0x1908,0x1401,pixels)
    durations=[]
    for _ in range(7):
        begin=time.perf_counter();Read(0,0,size,size,0x1908,0x1401,pixels);Finish();durations.append(time.perf_counter()-begin)
    check(); digest=hashlib.sha256(pixels.raw).hexdigest()
    print(json.dumps({'state':state,'mode':'client_readback','bytes':count,'ms_median':statistics.median(durations)*1000,'GB_s':count/statistics.median(durations)/1e9,'sha256':digest}),flush=True)
    buffer=U();extension('glGenBuffers',None,I,C.POINTER(U))(1,C.byref(buffer))
    bind=extension('glBindBuffer',None,U,U);bind(0x88EB,buffer.value)
    extension('glBufferData',None,U,C.c_ssize_t,P,U)(0x88EB,count,None,0x88E1)
    for _ in range(2):Read(0,0,size,size,0x1908,0x1401,None);Finish()
    durations=[]
    for _ in range(7):
        begin=time.perf_counter();Read(0,0,size,size,0x1908,0x1401,None);Finish();durations.append(time.perf_counter()-begin)
    pointer=extension('glMapBufferRange',P,U,C.c_ssize_t,C.c_ssize_t,U)(0x88EB,0,count,1)
    assert pointer
    mapped_digest=hashlib.sha256(C.string_at(pointer,count)).hexdigest()
    assert extension('glUnmapBuffer',U,U)(0x88EB)
    assert mapped_digest==digest,(mapped_digest,digest)
    bind(0x88EB,0);extension('glDeleteBuffers',None,I,C.POINTER(U))(1,C.byref(buffer));check()
    print(json.dumps({'state':state,'mode':'pbo_readback','bytes':count,'ms_median':statistics.median(durations)*1000,'GB_s':count/statistics.median(durations)/1e9,'sha256':mapped_digest}),flush=True)
    Uniform(noise_location,0)

from owned_gl_debugger import OwnedGLDebugger
Clear(0x4000); Finish(); check()
debug=OwnedGLDebugger(os.environ['OWNED_ALLOC_TRACE'])
setup_addresses=[0x500800+i*0x10000 for i in range(11)]
ppc_addresses=[0x503010+g*0x10000+p*0x200 for g in range(11) for p in range(4)]
reference_hashes={}
initialized=False
try:
    assert debug.gpc_masks()['physical']=='0xffd'
    assert list(debug.ppc_masks().values())==[15,0]+[15]*10
    with debug.paused():
        feature,disabled=debug.read([(0,0x823814),(0,0x820c1c)])
        initial=debug.read([(1,a) for a in setup_addresses])
        initial_ppc=debug.read([(1,a) for a in ppc_addresses])
    expected_feature=int(os.getenv('OWNED_EXPECT_FEATURE','0x330'),0)
    assert expected_feature in (0x230,0x330,0x233,0x333) and feature==expected_feature and disabled==2,(feature,disabled)
    original_bit=(initial[0]>>21)&1
    assert all(v&~1==(0x7006863a | (original_bit<<21)) for v in initial),initial
    assert all(v==0x2ebb8bc7 for v in initial_ppc),initial_ppc
    initialized=True
    for case in cases:
        if case[0] not in selected: continue
        for stage,(sbit,pbit) in enumerate(((1,1),(1,0),(0,0),(0,1),(1,1))):
            bench(f'pass{stage}-s{sbit}p{pbit}',*case)
finally:
    if initialized:
        Finish()
        with debug.paused():
            debug.setup_bit21(original_bit,setup_addresses)
            debug.ppc_bit23_global(1,ppc_addresses)
        Clear(0x4000);Finish()
        with debug.paused():
            restored=debug.read([(1,a) for a in setup_addresses])
            restored_ppc=debug.read([(1,a) for a in ppc_addresses])
        assert all((v>>21)&1==original_bit for v in restored),restored
        assert all(v&0x800000 for v in restored_ppc),restored_ppc
    debug.close()
    ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
    ef('eglDestroyContext',U,P,P)(display,context)
    ef('eglDestroySurface',U,P,P)(display,surface)
    ef('eglTerminate',U,P)(display)
