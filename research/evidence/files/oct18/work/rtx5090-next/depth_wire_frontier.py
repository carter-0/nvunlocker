"""Read-only GL depth/stencil, triangle-wireframe, and framebuffer-copy probe."""
from egl_probe_base import *
import struct

F = C.c_float
size = 1024
state = os.getenv('PROBE_STATE', 'current')
enable, disable = gl('glEnable', None, U), gl('glDisable', None, U)
for flag in (0x0b71, 0x0b90, 0x0b44, 0x0c11, 0x0bd0, 0x0be2, 0x0b20):
    disable(flag)
gl('glViewport', None, I, I, I, I)(0, 0, size, size)
vao = U(); gl('glGenVertexArrays', None, I, P)(1, C.byref(vao))
gl('glBindVertexArray', None, U)(vao.value)
frames = (U * 2)(); gl('glGenFramebuffers', None, I, P)(2, frames)
rbs = (U * 4)(); gl('glGenRenderbuffers', None, I, P)(4, rbs)
bind = gl('glBindFramebuffer', None, U, U)
for i in range(2):
    bind(0x8d40, frames[i])
    for j, fmt, attachment in ((0, 0x8058, 0x8ce0), (1, 0x88f0, 0x821a)):
        gl('glBindRenderbuffer', None, U, U)(0x8d41, rbs[i*2+j])
        gl('glRenderbufferStorage', None, U, U, I, I)(0x8d41, fmt, size, size)
        gl('glFramebufferRenderbuffer', None, U, U, U, U)(0x8d40, attachment, 0x8d41, rbs[i*2+j])
    assert gl('glCheckFramebufferStatus', U, U)(0x8d40) == 0x8cd5
bind(0x8d40, frames[0])
use = gl('glUseProgram', None, U)
draw = gl('glDrawArraysInstanced', None, U, I, I, I)
clear = gl('glClear', None, U)
finish = gl('glFinish', None)
color_mask = gl('glColorMask', None, U, U, U, U)
depth_mask = gl('glDepthMask', None, U)
poly_mode = gl('glPolygonMode', None, U, U)
gl('glClearColor', None, F, F, F, F)(0, 0, 0, 0)
gl('glClearDepth', None, C.c_double)(1.0)
gl('glClearStencil', None, I)(0)
gl('glDepthFunc', None, U)(0x0201)
gl('glStencilFunc', None, U, I, U)(0x0207, 0, 255)
gl('glStencilMask', None, U)(255)
gl('glStencilOp', None, U, U, U)(0x1e00, 0x1e00, 0x8507)

vs = '''#version 450
uniform int direction;
void main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
float z=float(direction==0?128-gl_InstanceID:gl_InstanceID+1)/129.0;
gl_Position=vec4(p*2.0-1.0,z*2.0-1.0,1.0);}'''
fs = '''#version 450
layout(location=0) out vec4 color;
void main(){color=vec4(gl_FragCoord.xy/1024.0,gl_FragCoord.z,1);}'''
early = link([shader_object(0x8b31, vs), shader_object(0x8b30, fs)])
late = link([shader_object(0x8b31, vs), shader_object(0x8b30, fs.replace('color=vec4', 'gl_FragDepth=gl_FragCoord.z;color=vec4'))])
wire_vs = '''#version 450
void main(){int t=gl_VertexID/3;int c=gl_VertexID%3;
vec2 p=vec2(t&511,t>>9)+vec2(c==1?0.9:0.0,c==2?0.9:0.0);
p+=vec2(float(gl_InstanceID&3)*0.03125,float(gl_InstanceID>>2)*0.03125);
gl_Position=vec4(p/256.0-1.0,0,1);}'''
wire = link([shader_object(0x8b31, wire_vs), shader_object(0x8b30, fs)])
uniform = gl('glUniform1i', None, I, I)
location = gl('glGetUniformLocation', I, U, C.c_char_p)
query = U(); gl('glGenQueries', None, I, P)(1, C.byref(query))
begin = gl('glBeginQuery', None, U, U)
end = gl('glEndQuery', None, U)
get_time = gl('glGetQueryObjectui64v', None, U, U, P)
read = gl('glReadPixels', None, I, I, I, I, U, U, P)
blit = gl('glBlitFramebuffer', None, I, I, I, I, I, I, I, I, U, U)

def capture(name, action, reset, attachment, expected=None):
    for _ in range(5): reset(); action()
    finish(); check(); times = []
    for _ in range(5):
        reset(); begin(0x88bf, query.value); action(); end(0x88bf)
        ns = C.c_ulonglong(); get_time(query.value, 0x8866, C.byref(ns)); check()
        times.append(ns.value / 1e6)
    fmt, dtype, nbytes = attachment
    data = C.create_string_buffer(size*size*nbytes)
    read(0, 0, size, size, fmt, dtype, data); check()
    pixels = data.raw
    if expected is not None: expected(pixels)
    else: assert any(pixels), name
    print(json.dumps({'state':state, 'mode':name, 'ms':statistics.median(times),
                      'times':times, 'sha256':hashlib.sha256(pixels).hexdigest()}), flush=True)

def check_depth(pixels):
    values = array('f'); values.frombytes(pixels)
    assert all(abs(x-1/129)<2e-7 for x in values), (min(values), max(values))

try:
    color_mask(0,0,0,0); enable(0x0b71)
    for p, label in ((early,'early'), (late,'late')):
        use(p)
        for direction, ordering in ((0,'back_to_front'),(1,'front_to_back')):
            uniform(location(p,b'direction'), direction)
            capture('depth_'+label+'_'+ordering, lambda: draw(4,0,3,128),
                    lambda: clear(0x0100), (0x1902,0x1406,4), check_depth)
    disable(0x0b71); enable(0x0b90); use(early)
    def check_stencil(pixels): assert pixels == bytes([128])*len(pixels)
    capture('stencil_increment_128', lambda: draw(4,0,3,128),
            lambda: clear(0x0400), (0x1901,0x1401,1), check_stencil)
    disable(0x0b90); color_mask(1,1,1,1); use(wire)
    poly_mode(0x0408,0x1b01)
    for smooth in (False, True):
        (enable if smooth else disable)(0x0b20)
        capture('triangle_wireframe_'+('smooth' if smooth else 'plain'),
                lambda: draw(4,0,3*262144,16), lambda: clear(0x4000), (0x1908,0x1401,4))
    disable(0x0b20); poly_mode(0x0408,0x1b02)
    # Initialize a nonuniform source image, then copy colour, depth and stencil independently.
    use(early); uniform(location(early,b'direction'),1)
    enable(0x0b71); enable(0x0b90); clear(0x4500); draw(4,0,3,1); finish()
    disable(0x0b71); disable(0x0b90)
    bind(0x8ca8,frames[0]); bind(0x8ca9,frames[1])
    for mask, label, attachment in ((0x4000,'color',(0x1908,0x1401,4)),
                                    (0x0100,'depth',(0x1902,0x1406,4)),
                                    (0x0400,'stencil',(0x1901,0x1401,1))):
        def action(mask=mask):
            for _ in range(128): blit(0,0,size,size,0,0,size,size,mask,0x2600)
        capture('blit_'+label+'_128', action, lambda: None, attachment)
        # Compare destination and source, including all pixels, outside the timed region.
        fmt,dtype,nbytes=attachment
        a=C.create_string_buffer(size*size*nbytes); b=C.create_string_buffer(size*size*nbytes)
        read(0,0,size,size,fmt,dtype,a)
        bind(0x8ca8,frames[1]); read(0,0,size,size,fmt,dtype,b); bind(0x8ca8,frames[0])
        check(); assert a.raw==b.raw, label
finally:
    finish()
    ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
    ef('eglDestroyContext',U,P,P)(display,context)
    ef('eglDestroySurface',U,P,P)(display,surface)
    ef('eglTerminate',U,P)(display)
