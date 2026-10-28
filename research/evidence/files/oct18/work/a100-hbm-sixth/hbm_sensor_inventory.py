"""Read existing HBM sensors and their stock PMU partition mapping.

No sensor descriptors, fuse masks, or PMU data are modified. DMEM reads
use the documented virtual-address cursor bit, with the cursor restored.
"""
import ctypes as C,json,struct
from pmu_legacy import Pmu,SS
from read_dmem import Op,Params

STACK_MAP=[[0,1,4,5],[2,3,8,9],[6,7,10,11],
           [14,15,18,19],[12,13,22,23],[16,17,20,21]]

def dmem(p,address,size,virtual=False):
    assert address%4==size%4==0 and 0<size<=256 and 0<=address<address+size<=0x10000
    old=p.reg(0x10a1c0)
    cursor=0x02000000 | (0x10000000 if virtual else 0) | address
    ops=(Op*(size//4+3))()
    ops[0].op=1;ops[0].offset=0x10a1c0;ops[0].lo=cursor;ops[0].masklo=0xffffffff
    ops[1].offset=0x10a1c0
    for op in ops[2:-1]:op.offset=0x10a1c4
    ops[-1].op=1;ops[-1].offset=0x10a1c0;ops[-1].lo=old;ops[-1].masklo=0xffffffff
    code=p.s.control(0x20800122,Params(count=len(ops),ops=C.addressof(ops)))
    assert code==0 and all(o.status==0 for o in ops)
    assert ops[1].lo==cursor and p.reg(0x10a1c0)==old
    return struct.pack('<'+'I'*(size//4),*[o.lo for o in ops[2:-1]])

if __name__=='__main__':
    p=Pmu()
    try:
        # This table is referenced by exact stock firmware PC 0x9a74.
        mapping=dmem(p,0xfc68,24,True)
        print('virtual_stack_map',mapping.hex(),flush=True)
        assert list(mapping)==sum(STACK_MAP,[])
        group=struct.unpack('<I',dmem(p,0x258c,4))[0]
        header=dmem(p,group,12,True)
        count=struct.unpack_from('<H',header,4)[0]
        table=struct.unpack_from('<I',header,8)[0]
        assert count==9 and header[:3]==bytes([1,0x22,0x14])
        pointers=struct.unpack('<9I',dmem(p,table,36,True))
        selected=[]
        for slot in range(2,8):
            ptr=pointers[slot]
            entry=dmem(p,ptr,8,True)
            assert entry[0]==slot and entry[2]==0x10 and entry[4]==slot-2,entry.hex()
            selected.append(entry[5])
        print('selected_fbpas',selected,flush=True)
        assert p.fb(SS+0x394b0,4)==bytes([2,1,0x23,0])
        before=p.fb(SS+0x3dd30,0x30+14*0x40)
        assert before[:4]==bytes([2,1,0x23,0])
        packet=bytearray(0x800)
        struct.pack_into('<H',packet,4,40+0x40)
        packet[8:12]=bytes([0x14,12,1,63])
        struct.pack_into('<I',packet,16,20)
        packet[20:24]=bytes([0,0x14,0,0])
        packet[36:38]=bytes([0x23,1])
        result=p.send(packet)
        assert result[25]==0,hex(result[25])
        after=p.fb(SS+0x3dd30,0x30+14*0x40)
        mask=p.reg(0x820c14)
        for i,fbpas in enumerate(STACK_MAP):
            entry=after[0x30+(7+i)*0x40:0x30+(8+i)*0x40]
            raw=struct.unpack_from('<i',entry,12)[0]
            print(json.dumps({'stack':i,'fbpas':fbpas,
                'active_fbpas':[n for n in fbpas if not (mask>>n)&1],
                'selected_fbpa':selected[i],
                'temperature_c':raw/256 if selected[i]!=255 else None,
                'raw_temperature':raw,'timestamp':entry[4:12].hex()}),flush=True)
        print('heap_after',p.native_heap(),flush=True)
    finally:p.close()
