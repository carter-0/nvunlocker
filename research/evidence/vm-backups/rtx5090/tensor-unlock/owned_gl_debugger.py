"""Ordinary RM debugger attached to this process's traced, live EGL channel."""
import ctypes as C
import json
import os
import sys
import time
from pathlib import Path
from contextlib import contextmanager

sys.path.insert(0, '/root/tensor-unlock/pmu-unlock')
from read_gsp_regops import RegOp, q

class Alloc(C.Structure):
    _fields_ = [('obsolete', C.c_uint32), ('client', C.c_uint32), ('object', C.c_uint32)]

class Schedule(C.Structure):
    _fields_ = [('enable', C.c_uint8), ('skip_submit', C.c_uint8), ('skip_enable', C.c_uint8)]

class Regs(C.Structure):
    _fields_ = [('nontransactional', C.c_uint8), ('count', C.c_uint32), ('ops', RegOp*100)]

assert C.sizeof(Alloc) == 12 and C.sizeof(Schedule) == 3 and C.sizeof(Regs) == 3208

class OwnedGLDebugger:
    def __init__(self, trace):
        self.fd = self.debugger = None
        deadline = time.monotonic()+5
        while time.monotonic() < deadline:
            rows = []
            for line in Path(trace).read_text().splitlines():
                try: row = json.loads(line)
                except json.JSONDecodeError: continue
                if row.get('alloc_pid') == os.getpid() and row.get('status') == 0 and row.get('ioctl_return') == 0:
                    rows.append(row)
            targets = [r for r in rows if r['class'] == 0xce97]
            if targets: break
            time.sleep(.02)
        assert len(targets) == 1, targets
        target = targets[0]
        self.root = target['root']
        objects = {r['object']:r for r in rows if r['root'] == self.root}
        channel = objects[target['parent']]
        assert channel['class'] == 0xca6f, channel
        group = objects[channel['parent']]
        assert group['class'] == 0xa06c, group
        device = objects[group['parent']]
        assert device['class'] == 0x80 and device['parent'] == self.root, device
        self.device, self.group, self.channel = device['object'], group['object'], channel['object']
        subdevices=[r for r in objects.values() if r['class']==0x2080 and r['parent']==self.device]
        assert len(subdevices)==1,subdevices
        self.subdevice=subdevices[0]['object']
        assert os.readlink(f'/proc/self/fd/{target["fd"]}') == '/dev/nvidiactl'
        self.fd = os.dup(target['fd'])
        try:
            self.debugger = q.rm_alloc(self.fd, self.root, self.device, 0x83de,
                                       Alloc(0, self.root, target['object']))
        except BaseException:
            os.close(self.fd); self.fd = None
            raise
        print(json.dumps({'owned_gl_debugger': hex(self.debugger), 'client': hex(self.root),
                          'channel': hex(self.channel), 'group': hex(self.group)}), flush=True)

    @contextmanager
    def paused(self):
        q.rm_control(self.fd, self.root, self.group, 0xa06c0101, Schedule(0,0,0))
        try: yield
        finally: q.rm_control(self.fd, self.root, self.group, 0xa06c0101, Schedule(1,0,0))

    def read(self, addresses):
        p = Regs(nontransactional=1, count=len(addresses))
        assert 0 < len(addresses) <= 100
        for op, (kind, offset) in zip(p.ops, addresses):
            op.regType = kind; op.regOffset = offset; op.regValueLo = 0xa5a5a5a5
        q.rm_control(self.fd, self.root, self.debugger, 0x83de031d, p)
        result = [{'address':hex(op.regOffset), 'status':op.regStatus, 'value':hex(op.regValueLo)}
                  for op in list(p.ops)[:len(addresses)]]
        print(json.dumps({'owned_gl_read':result}), flush=True)
        for op in list(p.ops)[:len(addresses)]:
            assert op.regStatus == 0 and op.regValueLo >> 16 != 0xbadf, result
        return [op.regValueLo for op in list(p.ops)[:len(addresses)]]

    def close(self):
        if self.debugger is not None:
            result = q.rm_free(self.fd, self.root, self.device, self.debugger)
            self.debugger = None
            print(json.dumps({'free_owned_debugger':result}), flush=True)
            assert result == '0x00000000', result
        if self.fd is not None:
            os.close(self.fd); self.fd = None

    def setup_bit21(self, enabled, addresses=(0x500800,)):
        """Change only bit21 in the selected, validated GPC context words."""
        assert enabled in (0, 1)
        assert all(a in [0x500800+i*0x10000 for i in range(11)] for a in addresses)
        p = Regs(nontransactional=0, count=len(addresses))
        for op, address in zip(p.ops, addresses):
            op.regOp = 1; op.regType = 1; op.regOffset = address
            op.regAndNMaskLo = 1 << 21; op.regValueLo = enabled << 21
        q.rm_control(self.fd, self.root, self.debugger, 0x83de031d, p)
        statuses = [op.regStatus for op in list(p.ops)[:len(addresses)]]
        print(json.dumps({'setup_bit21_write':enabled, 'statuses':statuses}), flush=True)
        assert all(s == 0 for s in statuses), statuses

    def gpc_masks(self):
        result={}
        class Logical(C.Structure):
            _fields_=[('route',q.NV2080_CTRL_GR_ROUTE_INFO),('mask',C.c_uint32),('padding',C.c_uint32)]
        for label,cmd in [('logical',0x2080122a),('physical',0x20801232)]:
            p=Logical() if label=='logical' else (C.c_uint32*2)(0,0)
            try:
                q.rm_control(self.fd,self.root,self.subdevice,cmd,p)
                result[label]=hex(p.mask if label=='logical' else p[1])
            except RuntimeError as e:result[label]=str(e)
        print(json.dumps({'gpc_masks':result}),flush=True)
        return result

    def ppc_masks(self):
        class PPC(C.Structure):
            _fields_=[('route',q.NV2080_CTRL_GR_ROUTE_INFO),('gpc',C.c_uint32),('mask',C.c_uint32)]
        assert C.sizeof(PPC)==24
        result={}
        for gpc in range(12):
            p=PPC(gpc=gpc)
            q.rm_control(self.fd,self.root,self.subdevice,0x20801233,p)
            result[gpc]=p.mask
        print(json.dumps({'ppc_masks':result}),flush=True)
        return result

    def ppc_bit23_global(self, enabled, addresses=(0x503010,)):
        """Experiment-only GLOBAL PPC bit; ordinary GR_CTX writes reject it.

        Caller must have exclusive experimental GPU use and restore the bit.
        This register is absent from the captured compute context image.
        """
        assert enabled in (0,1)
        valid={0x503010+g*0x10000+p*0x200 for g in range(11) for p in range(4)}
        assert 0<len(addresses)<=44 and all(a in valid for a in addresses)
        params=Regs(nontransactional=0,count=len(addresses))
        for op,address in zip(params.ops,addresses):
            op.regOp=1;op.regType=0;op.regOffset=address
            op.regAndNMaskLo=1<<23;op.regValueLo=enabled<<23
        q.rm_control(self.fd,self.root,self.debugger,0x83de031d,params)
        statuses=[op.regStatus for op in list(params.ops)[:len(addresses)]]
        print(json.dumps({'ppc_bit23_write':enabled,'statuses':statuses}),flush=True)
        assert all(s==0 for s in statuses),statuses
