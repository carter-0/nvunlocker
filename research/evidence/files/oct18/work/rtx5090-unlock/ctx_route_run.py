import subprocess,ctypes as C,sys
target='ss0'
if '--target' in sys.argv:
    i=sys.argv.index('--target');target=sys.argv[i+1];del sys.argv[i:i+2]
assert target in ('ss0','ss1','both')
exec(open('/root/tensor-unlock/cec0-context-throttle/fast_loop.py').read())
sys.path.insert(0,'/root/tensor-unlock')
import query_rates_v2_throttle as q
from ss1_api import Session,RegOp,RegParams
session=Session()
def snap(label):
    out={}
    for addr in (0x823804,0x82381c,0x823820,0x148c):
        op=RegOp(regOp=0,regOffset=addr)
        p=RegParams(regOpCount=1,regOps=C.addressof(op))
        r=q.NVOS54_PARAMETERS(hClient=session.root,hObject=session.sub,cmd=0x20800122,
                             params=C.addressof(p),paramsSize=C.sizeof(p))
        q.ioctl_struct(session.fd,q.NV_ESC_RM_CONTROL,r)
        assert not(r.status or op.regStatus)
        out[hex(addr)]=hex(op.regValueLo)
    print(label,out,flush=True)
def trigger(action):
    arg=q.NV2080_CTRL_GR_GET_SM_ISSUE_RATE_MODIFIER_PARAMS(imla0=0xd0|action)
    dev.iface.rm_control(dev.subdevice,0x20801230,arg)
def other():subprocess.run([sys.executable,'fast_loop.py','--cubin','variants/wmma.cubin','--op-factor','2'],check=True,timeout=25)
def measure(label):
    next(timer);tt=[];rr=[]
    for _ in range(3):
        tt.append(next(timer));raw=buf.as_memoryview();spans={}
        for start,end,sm,marker in struct.iter_unpack('<QQII',raw[payload_bytes:payload_bytes+blocks*24]):
            assert marker==0x51a7e00d and end>start
            lo,hi=spans.get(sm,(start,end));spans[sm]=(min(lo,start),max(hi,end))
        rr.append(flops/sum(hi-lo for lo,hi in spans.values()))
    print(json.dumps({'phase':label,'tflops':flops/statistics.median(tt)/1e12,'flops_per_sm_cycle':statistics.median(rr)}),flush=True)
snap('before');trigger(1);other();trigger({'ss0':2,'ss1':3,'both':4}[target])
measure('selector-'+target);snap('after-test')
other();trigger(5);measure('restored');snap('after-restore')
session.close()
