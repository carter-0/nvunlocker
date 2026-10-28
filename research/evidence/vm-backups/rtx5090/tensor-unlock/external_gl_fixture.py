"""Have an independent normal RM client control only this parent's GL context."""
from egl_probe_base import *
import sys,time
from pathlib import Path
sys.path.insert(0,'/root/tensor-unlock/pmu-unlock')
from pmu_transport import PmuAccess
from owned_gl_debugger import q
class Share(C.Structure):
    _fields_=[('root',U),('object',U),('target',U),('mask',U),
              ('type',C.c_ushort),('action',C.c_ubyte),('padding',C.c_ubyte),('status',U)]
assert C.sizeof(Share)==24
clear=gl('glClear',None,U);finish=gl('glFinish',None)
gl('glClearColor',None,C.c_float,C.c_float,C.c_float,C.c_float)(.25,.5,.75,1)
clear(0x4000);finish();check()
targets=[]
for _ in range(250):
    targets=[]
    for line in Path(os.environ['OWNED_ALLOC_TRACE']).read_text().splitlines():
        try:r=json.loads(line)
        except json.JSONDecodeError:continue
        if r.get('alloc_pid')==os.getpid() and r.get('class')==0xce97 and r.get('status')==0:
            targets.append({'pid':os.getpid(),'root':r['root'],'object':r['object'],'fd':r['fd']})
    if targets:break
    time.sleep(.02)
assert len(targets)==1,targets
helper=None;raw=None;share_client=None
def share(action):
    t=targets[0]
    assert os.readlink(f'/proc/self/fd/{t["fd"]}')=='/dev/nvidiactl'
    p=Share(t['root'],t['object'],share_client,1<<2,3,action,0,0)
    q.ioctl_struct(t['fd'],0x35,p)
    assert p.status==0,hex(p.status)
    print(json.dumps({'debug_share_action':action,'status':p.status}),flush=True)
try:
    raw=PmuAccess()
    helper=subprocess.Popen([sys.executable,'/root/tensor-unlock/external_gl_debugger.py',json.dumps(targets[0])],
                            stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
    requested=json.loads(helper.stdout.readline());assert requested['reply']=='share_request',requested
    share_client=requested['client'];share(4)
    helper.stdin.write('{"action":"shared"}\n');helper.stdin.flush()
    ready=json.loads(helper.stdout.readline());assert ready['reply']=='ready',ready
    print(json.dumps({'external_debugger_ready':ready}),flush=True)
    def command(action):
        helper.stdin.write(json.dumps({'action':action})+'\n');helper.stdin.flush()
        reply=json.loads(helper.stdout.readline());assert reply['reply']==action,reply
        return reply
    original=raw.read_reg(0x500800)
    assert original&0x200000,hex(original)
    reference=(C.c_ubyte*4)()
    gl('glReadPixels',None,I,I,I,I,U,U,P)(0,0,1,1,0x1908,0x1401,reference);check()
    for action,bit in [('off',0),('on',1),('off',0)]:
        response=command(action)
        clear(0x4000);finish();check()
        value=raw.read_reg(0x500800)
        assert (value>>21)&1==bit,(response,hex(value))
        data=(C.c_ubyte*4)();gl('glReadPixels',None,I,I,I,I,U,U,P)(0,0,1,1,0x1908,0x1401,data);check()
        assert list(data)==list(reference),(list(reference),list(data))
        print(json.dumps({'external_action':action,'after_parent_draw':hex(value),'pixel':list(data)}),flush=True)
finally:
    if helper is not None:
        if helper.poll() is None:
            helper.stdin.write('{"action":"detach"}\n');helper.stdin.flush()
            detached=json.loads(helper.stdout.readline());assert detached['reply']=='detached',detached
            if share_client is not None:share(1);share_client=None
            helper.stdin.write('{"action":"close"}\n');helper.stdin.flush()
            for line in helper.stdout:print(line.strip(),flush=True)
        code=helper.wait(timeout=10)
        assert code==0,code
        clear(0x4000);finish();check()
        value=raw.read_reg(0x500800)
        print(json.dumps({'after_external_detach':hex(value)}),flush=True)
        assert value&0x200000,hex(value)
    if raw is not None:raw.close()
    ef('eglMakeCurrent',U,P,P,P,P)(display,None,None,None)
    ef('eglDestroyContext',U,P,P)(display,context)
    ef('eglDestroySurface',U,P,P)(display,surface)
    ef('eglTerminate',U,P)(display)
