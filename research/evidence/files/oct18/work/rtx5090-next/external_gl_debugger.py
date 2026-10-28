"""Bounded external debugger controller for the EGL parent that launched us."""
import ctypes as C
import json
import os
import sys
from contextlib import redirect_stdout
from owned_gl_debugger import OwnedGLDebugger, Alloc, q

class ExternalDebugger(OwnedGLDebugger):
    def __init__(self, target):
        assert target['pid']==os.getppid(),target
        assert os.path.exists(f'/proc/{target["pid"]}'),target
        self.fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
        self.devfd=None
        self.root=self.device=self.debugger=None
        self.original=None
        try:
            self.root=q.rm_alloc(self.fd,0,0,q.NV01_ROOT_CLIENT,None)
            self.devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
            q.ioctl_struct(self.devfd,q.NV_ESC_REGISTER_FD,C.c_int(self.fd))
            p=q.NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=self.root,
                vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
            self.device=q.rm_alloc(self.fd,self.root,self.root,q.NV01_DEVICE_0,p)
            # The application must explicitly grant DEBUG on its own 3D object.
            # Root privileges alone intentionally do not grant this right.
            print(json.dumps({'reply':'share_request','client':self.root}),file=sys.__stdout__,flush=True)
            assert json.loads(sys.stdin.readline())=={'action':'shared'}
            self.debugger=q.rm_alloc(self.fd,self.root,self.device,0x83de,
                                    Alloc(0,target['root'],target['object']))
            feature,value=self.read([(0,0x823814),(1,0x500800)])
            assert feature==0x330 and value&~1==0x7026863a,(feature,value)
            self.original=(value>>21)&1
        except BaseException:
            self.close()
            raise
    def detach(self):
        if self.debugger is not None:
            if self.original is not None:self.setup_bit21(self.original)
            result=q.rm_free(self.fd,self.root,self.device,self.debugger)
            self.debugger=None
            assert result=='0x00000000',result
    def close(self):
        self.detach()
        if self.device is not None:
            result=q.rm_free(self.fd,self.root,self.root,self.device)
            self.device=None
            assert result=='0x00000000',result
        if self.root is not None:
            result=q.rm_free(self.fd,self.root,0,self.root)
            self.root=None
            assert result=='0x00000000',result
        if self.devfd is not None:os.close(self.devfd);self.devfd=None
        if self.fd is not None:os.close(self.fd);self.fd=None

target=json.loads(sys.argv[1])
with redirect_stdout(sys.stderr):debug=ExternalDebugger(target)
print(json.dumps({'reply':'ready','original_bit':debug.original}),flush=True)
try:
    for line in sys.stdin:
        request=json.loads(line)
        action=request['action']
        assert action in ('read','off','on','detach','close'),request
        if action=='close':break
        if action=='detach':
            with redirect_stdout(sys.stderr):debug.detach()
            print(json.dumps({'reply':'detached'}),flush=True)
            continue
        with redirect_stdout(sys.stderr):
            if action!='read':debug.setup_bit21(int(action=='on'))
            value=debug.read([(1,0x500800)])[0]
        print(json.dumps({'reply':action,'setup':hex(value)}),flush=True)
finally:
    with redirect_stdout(sys.stderr):debug.close()
    print(json.dumps({'reply':'closed'}),flush=True)
