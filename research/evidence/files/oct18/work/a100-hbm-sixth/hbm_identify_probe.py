"""Bounded read-only HBM DEVICE_ID transaction on one active GA100 FBPA.

JEDEC JESD235C defines opcode 0x0e, 82-bit read-only WDR. Stock PMU
0x9447 uses INSTR +0x3cb4, length +0x3cb8, and DATA +0x3cbc for
TEMPERATURE opcode 0x0f / length 8. No repair or mode-register opcodes.
"""
import argparse,ctypes as C,json,time
from pmu_legacy import Pmu
from read_dmem import Op,Params

ap=argparse.ArgumentParser()
ap.add_argument('--fbpa',type=int,default=0)
ap.add_argument('--direct',action='store_true')
args=ap.parse_args()
assert 0<=args.fbpa<24 and args.fbpa not in (2,3,8,9)
p=Pmu();base=0x900000+args.fbpa*0x4000
regs=[0x3c9c,0x3cb4,0x3cb8,0x3cbc,0x3cc0,0x3cc4,0x3cc8]
def snapshot():return {hex(o):hex(p.reg(base+o)) for o in regs}
def execute(items):
    if args.direct:
        out=[]
        for off,value in items:
            assert off in regs
            if value is not None:
                assert off in (0x3c9c,0x3cb4,0x3cb8)
                p.v[(base+off)//4]=value
            out.append(hex(p.reg(base+off)))
        return out
    ops=(Op*len(items))()
    for o,(off,value) in zip(ops,items):
        o.offset=base+off
        if value is not None:o.op=1;o.lo=value;o.masklo=0xffffffff
    status=p.s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    assert status==0 and all(o.status==0 for o in ops),(status,[o.status for o in ops])
    return [hex(o.lo) for o in ops]
saved_instr=p.reg(base+0x3cb4);saved_length=p.reg(base+0x3cb8)
saved_control=p.reg(base+0x3c9c)
token=None;locked=False
try:
    # Exact PMU DMEM tables map logical mutex 0x24 to PMGR group 2,
    # register index 17. NVIDIA's PMGR documentation defines allocation
    # at DF00, release at DF04, and token registers at DF08 + index*4.
    token=p.reg(0xdf00)&0xff
    assert 0<token<255,('no mutex token',token)
    deadline=time.monotonic()+0.1
    while True:
        p.v[0xdf4c//4]=token
        if p.reg(0xdf4c)&255==token:locked=True;break
        assert time.monotonic()<deadline,'HBM mutex busy'
    print('mutex',{'token':token,'owner':p.reg(0xdf4c)},flush=True)
    print('before',json.dumps(snapshot()),flush=True)
    assert saved_instr==0xf and saved_length==8
    deadline=time.monotonic()+0.1
    while p.reg(base+0x3cc8)!=0:
        assert time.monotonic()<deadline,'HBM bridge did not become idle'
    # The stock PMU sequence also explicitly writes this configuration
    # register to 0x11 before choosing the instruction. The live autonomous
    # reader instead leaves 0x17 here. Reproduce the complete sequence.
    print('manual_mode',execute([(0x3c9c,0x11),(0x3c9c,None)]),flush=True)
    assert p.reg(base+0x3c9c)==0x11,'manual mode write did not stick'
    # Start at channel a. These two writes have the same ordering as the
    # firmware's temperature reader; only the read instruction/length differ.
    print('transaction',execute([(0x3cb4,0xe),(0x3cb8,82),
        (0x3cb4,None),(0x3cb8,None),(0x3cc8,None),
        (0x3cbc,None),(0x3cbc,None),(0x3cbc,None),
        (0x3cc0,None),(0x3cc4,None)]),flush=True)
    print('identified',json.dumps(snapshot()),flush=True)
finally:
    try:
        if locked:
            execute([(0x3cb4,saved_instr),(0x3cb8,saved_length)])
            execute([(0x3c9c,saved_control)])
            print('restored',json.dumps(snapshot()),flush=True)
            assert p.reg(base+0x3cb4)==saved_instr and p.reg(base+0x3cb8)==saved_length
    finally:
        if locked:
            assert p.reg(0xdf4c)&255==token
            p.v[0xdf4c//4]=0
        if token is not None and 0<token<255:p.v[0xdf04//4]=token
    print('heap_after',p.native_heap(),flush=True)
    p.close()
