"""Read 64 bytes of PMU DMEM through its published debug cursor, then restore.

Only the DMEM read cursor is written. No PMU RAM, queue heads/tails, firmware,
feature controls, fuse controls, or memory geometry are modified.
"""
import ctypes as C
import json,mmap,os,struct
from a100_rm import Session,BDF,NV2080_CTRL_GR_ROUTE_INFO
class Op(C.Structure):
    _fields_=[('op',C.c_uint8),('kind',C.c_uint8),('status',C.c_uint8),('quad',C.c_uint8),
              ('group',C.c_uint32),('subgroup',C.c_uint32),('offset',C.c_uint32),
              ('hi',C.c_uint32),('lo',C.c_uint32),('maskhi',C.c_uint32),('masklo',C.c_uint32)]
class Params(C.Structure):
    _fields_=[('client',C.c_uint32),('channel',C.c_uint32),('non_transactional',C.c_uint32),
              ('reserved',C.c_uint32*2),('count',C.c_uint32),('ops',C.c_uint64),
              ('route',NV2080_CTRL_GR_ROUTE_INFO)]
assert C.sizeof(Op)==32 and C.sizeof(Params)==48
s=Session()
fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
old=read(0x10a1c0)
def heap():
    b=(C.c_uint32*3)(0x29,0,0);status=s.control(0x20803101,b)
    return {'status':status,'size':b[1],'free':b[2]}
def batch(specs):
    ops=(Op*len(specs))()
    for o,(address,value) in zip(ops,specs):
        assert address in (0x10a1c0,0x10a1c4)
        o.offset=address
        if value is not None:
            assert address==0x10a1c0 and value in (old,0x02000000)
            o.op=1;o.lo=value;o.masklo=0xffffffff
    p=Params(count=len(ops),ops=C.addressof(ops))
    status=s.control(0x20800122,p)
    return status,ops
try:
    before=heap();assert before['status']==0
    assert old>>16!=0xbadf
    hwcfg=read(0x10a108)
    status,ops=batch([(0x10a1c0,0x02000000),(0x10a1c0,None)]+
                     [(0x10a1c4,None)]*16+[(0x10a1c0,old)])
    print(json.dumps({'heap_before':before,'hwcfg':hex(hwcfg),'cursor_before':hex(old),
        'control_status':status,'op_status':[o.status for o in ops],
        'cursor_selected':hex(ops[1].lo),'dmem0':[hex(o.lo) for o in ops[2:-1]],
        'cursor_after':hex(read(0x10a1c0))}),flush=True)
finally:
    current=read(0x10a1c0)
    if current!=old:
        assert current>>16==0x200,(hex(current),hex(old))
        status,ops=batch([(0x10a1c0,old)])
        assert status==0 and ops[0].status==0
    assert read(0x10a1c0)==old
    print(json.dumps({'cursor_restored':True,'heap_after':heap(),'pmu_errors':hex(read(0x10a7b0))}),flush=True)
    bar.close();os.close(fd);s.close()
