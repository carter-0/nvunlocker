"""One bounded runtime sensor-selector probe; no code or whitelist edits.

Select FBPA 2 for the existing HBM stack-1 temperature reader, which
normally uses sentinel 255. Restore the exact selector and DMEM cursor.
Only the JEDEC temperature read already implemented in stock PMU is used.

Observed on this card: virtual DMEM selector write was ignored (0xff01
remained 0xff01), so no diagnostic request was submitted. Subsequent normal
sensor queries and native PMU heap query succeeded. Do not repeat without
a new documented access mechanism.
"""
import ctypes as C,json,struct
from pmu_legacy import Pmu,SS
from read_dmem import Op,Params
from hbm_sensor_inventory import dmem,STACK_MAP

p=Pmu();selector=None;saved=None;attempted=False

def write_selector(value):
    assert selector is not None and saved is not None
    assert value in (saved,(saved&~0xff00)|(2<<8))
    old=p.reg(0x10a1c0)
    ops=(Op*5)()
    for i,cursor in [(0,0x11000000|selector),(2,0x12000000|selector),(4,old)]:
        ops[i].op=1;ops[i].offset=0x10a1c0;ops[i].lo=cursor;ops[i].masklo=0xffffffff
    ops[1].op=1;ops[1].offset=0x10a1c4;ops[1].lo=value;ops[1].masklo=0xffffffff
    ops[3].offset=0x10a1c4
    code=p.s.control(0x20800122,Params(count=5,ops=C.addressof(ops)))
    assert code==0 and all(o.status==0 for o in ops),(code,[o.status for o in ops])
    assert p.reg(0x10a1c0)==old
    return ops[3].lo

try:
    assert p.reg(0x820c14)&0x30c==0x30c
    assert list(dmem(p,0xfc68,24,True))==sum(STACK_MAP,[])
    group=struct.unpack('<I',dmem(p,0x258c,4))[0]
    header=dmem(p,group,12,True)
    assert header[:3]==bytes([1,0x22,0x14]) and struct.unpack_from('<H',header,4)[0]==9
    table=struct.unpack_from('<I',header,8)[0]
    record=struct.unpack('<I',dmem(p,table+3*4,4,True))[0]
    entry=dmem(p,record,8,True)
    assert entry[:3]==bytes([3,0,0x10]) and entry[4:6]==bytes([1,255]),entry.hex()
    selector=record+4;saved=struct.unpack_from('<I',entry,4)[0]
    wanted=(saved&~0xff00)|(2<<8)
    attempted=True
    got=write_selector(wanted)
    print(json.dumps({'selector':hex(selector),'before':hex(saved),
        'requested':hex(wanted),'readback':hex(got),'cpuctl':hex(p.reg(0x10a100))}),flush=True)
    if got!=wanted:
        print('Selector write was not accepted; no sensor request submitted.',flush=True)
    else:
        assert p.reg(0x10a100)&0x10==0,'PMU halted during native sensor polling'
        packet=bytearray(0x800)
        struct.pack_into('<H',packet,4,104)
        packet[8:12]=bytes([0x14,12,1,63])
        struct.pack_into('<I',packet,16,20)
        packet[20:24]=bytes([0,0x14,0,0]);packet[36:38]=bytes([0x23,1])
        result=p.send(packet)
        print('thermal_rpc_status',result[25],flush=True)
        status=p.fb(SS+0x3dd30+0x30+8*0x40,0x40)
        print('stack1_sensor_status',status.hex(),flush=True)
finally:
    try:
        if attempted:
            restored=write_selector(saved)
            print('selector_restored',hex(restored),'cpuctl',hex(p.reg(0x10a100)),flush=True)
            assert restored==saved
    finally:p.close()
