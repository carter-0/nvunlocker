"""A100's observed legacy FB queue transport.

Working: native/raw heap query and class-0x19 GET_STATUS. An unchanged SET
also returned status zero with the corrected high-end transport allocation.
Earlier SET/LOAD tests reused transport offset zero and halted in the
receive allocator, not the VFE handler. The original modified descriptor
separately hit the exact per-fuse register whitelist (PC 0x24114).
Use the normally idle high-priority queue to avoid low-priority native
producers racing the slot write. recover_gpu.py recovers after a PMU halt.
"""
import ctypes as C,json,mmap,os,struct,time
from pathlib import Path
from a100_rm import Session,BDF
from read_dmem import Op,Params

SS=0x13f5383000
CMD=SS+0x8200
MSG=SS+0x10200
HEADS=(0x10a804,0x10a824,0x10a4c8,0x10a4cc)

class Pmu:
    def __init__(self,queue=0):
        assert queue in (0,1)
        self.cmd=SS+0x200+queue*0x8000
        self.head_regs=(0x10a800+queue*4,0x10a820+queue*4,0x10a4c8,0x10a4cc)
        self.s=Session()
        self.fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDWR|os.O_SYNC)
        self.bar=mmap.mmap(self.fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
        self.v=memoryview(self.bar).cast('I')
        self.boot=Path('/proc/sys/kernel/random/boot_id').read_text()
        assert self.fb(SS+0x1a23b0,12)==bytes.fromhex('02ff19000e000000ff3f0000'), 'PMU surface moved; rediscover it before use'
    def reg(self,a):return self.v[a//4]
    def heads(self):return [self.reg(a) for a in self.head_regs]
    def native_heap(self):
        p=(C.c_uint32*3)(0x29,0,0)
        code=self.s.control(0x20803101,p)
        assert code==0
        return list(p)
    def transport_bitmap(self):
        # Exact stock receive routine 0x2829 manages a 2-KiB heap in
        # 32-byte units, tracked by two DMEM words at 0xf20.
        old=self.reg(0x10a1c0)
        ops=(Op*4)();ops[0].op=1;ops[0].offset=0x10a1c0
        ops[0].lo=0x02000f20;ops[0].masklo=0xffffffff
        for op in ops[1:3]:op.offset=0x10a1c4
        ops[-1].op=1;ops[-1].offset=0x10a1c0
        ops[-1].lo=old;ops[-1].masklo=0xffffffff
        status=self.s.control(0x20800122,Params(count=4,ops=C.addressof(ops)))
        assert status==0 and all(op.status==0 for op in ops)
        assert self.reg(0x10a1c0)==old
        return ops[1].lo | (ops[2].lo<<32)
    def fb(self,phys,size,data=None):
        assert phys%4==size%4==0 and SS<=phys<phys+size<=SS+0x280000
        if data is not None:
            assert len(data)==size and (self.cmd<=phys and phys+size<=self.cmd+0x8000 or
                phys==SS+0x1a23e0 and size==0x1e0)
        old=self.reg(0x1700);out=bytearray()
        try:
            while len(out)<size:
                off=len(out);ptr=phys+off;n=min(0x10000-(ptr&0xffff),size-off)
                self.v[0x1700//4]=ptr>>16
                assert self.reg(0x1700)==ptr>>16
                start=(0x700000+(ptr&0xffff))//4
                if data is not None:
                    for i,w in enumerate(struct.unpack('<'+'I'*(n//4),data[off:off+n])):self.v[start+i]=w
                vals=[self.v[start+i] for i in range(n//4)]
                out.extend(struct.pack('<'+'I'*len(vals),*vals))
                self.v[0x1700//4]=old
            if data is not None:assert bytes(out)==data
            return bytes(out)
        finally:self.v[0x1700//4]=old
    def send(self,packet):
        heap=(packet[8]==0x0f and packet[0x14:0x17]==bytes([0,0x0f,3]))
        vfe=(packet[8]==0x13 and packet[0x14:0x17]==bytes([0,0x13,0])
             and packet[0x24]==0x19 and packet[0x25] in (0,1))
        load=(packet[8]==0x13 and packet[0x14:0x17]==bytes([0,0x13,2])
              and packet[0x24] in (0,1))
        thermal=(packet[8]==0x14 and packet[0x14:0x17]==bytes([0,0x14,0])
                 and packet[0x24:0x26]==bytes([0x23,1]))
        assert len(packet)==0x800 and (heap or vfe or load or thermal)
        assert Path('/proc/sys/kernel/random/boot_id').read_text()==self.boot
        deadline=time.monotonic()+2
        while True:
            heads=self.heads();assert all(0<=x<16 for x in heads)
            time.sleep(.002)
            if heads[:2]==self.heads()[:2] and heads[0]==heads[1]:break
            assert time.monotonic()<deadline,heads
        ch,ct,mh,mt=heads
        seq=63
        packet=bytearray(packet);packet[0]=ch;packet[11]=seq
        size=struct.unpack_from('<H',packet,4)[0]
        blocks=(size+31)//32
        assert 0<blocks<=64
        bitmap=self.transport_bitmap()
        # Prefer the high end so short native messages, which usually use
        # offset zero, have room. This is a single isolated test, not a
        # replacement for GSP's native shared allocation protocol.
        free=[b for b in range(65-blocks) if not bitmap&(((1<<blocks)-1)<<b)]
        assert free,'PMU transport heap has no available interval'
        offset=free[-1]*32
        struct.pack_into('<H',packet,6,offset)
        struct.pack_into('<I',packet,16,offset+20)
        saved=self.fb(self.cmd+ch*0x800,0x800)
        old_messages=self.fb(MSG,0x400)
        written=committed=False
        try:
            assert self.heads()[:2]==heads[:2],'command queue moved before write'
            assert self.transport_bitmap()==bitmap,'transport allocations changed'
            written=True;self.fb(self.cmd+ch*0x800,0x800,bytes(packet))
            assert self.heads()[:2]==heads[:2],'command queue moved before commit'
            self.v[self.head_regs[0]//4]=(ch+1)&15
            committed=True
            print(json.dumps({'submitted':True,'queue_index':ch,'sequence':seq,'heads':heads,
                              'transport_offset':offset,'transport_size':size}),flush=True)
            deadline=time.monotonic()+3;ack=None
            while time.monotonic()<deadline:
                messages=self.fb(MSG,0x400)
                for i in range(16):
                    msg=messages[i*64:(i+1)*64]
                    if (msg[:3]==bytes([0x0f,0x18,0]) and msg[4:7]==bytes([0,0x0f,4])
                            and struct.unpack_from('<I',msg,20)[0]==seq
                            and msg[:24]!=old_messages[i*64:i*64+24]):
                        ack=msg;break
                if ack is not None:break
                time.sleep(.001)
            output=self.fb(self.cmd+ch*0x800,0x800)
            print(json.dumps({'ack':None if ack is None else ack[:24].hex(),'heads':self.heads(),
                'output64':output[:64].hex(),'pmu_errors':hex(self.reg(0x10a7b0))}),flush=True)
            if ack is None:
                print('transport_bitmap_after_failure',hex(self.transport_bitmap()),flush=True)
            assert ack is not None,'no matching acknowledgement; no retry'
            # Native traffic may advance the tail past our slot before the
            # host sees the acknowledgement. Equality to ch+1 is not required.
            assert output[0]==ch and output[11]==seq,'result slot was reused'
            assert struct.unpack_from('<I',output,16)[0]==offset+20
            return output
        finally:
            if written and not committed and self.heads()[:2]==[ch,ct]:self.fb(self.cmd+ch*0x800,0x800,saved)
    def close(self):
        self.v.release();self.bar.close();os.close(self.fd);self.s.close()

    def vfe(self,action):
        assert action in (0,1)
        packet=bytearray(0x800)
        # The native legacy command has an 8-byte FBQ header, 12-byte
        # command wrapper, and 16-byte RPC header. The exact GSP sender
        # at 0x57ce9c0 passes the object's stride as scratch size:
        # SET 480 bytes, GET_STATUS 48 bytes (VFE ctor 0x56f9070).
        struct.pack_into('<H',packet,4,40+(0x1e0 if action==0 else 0x30))
        packet[8:12]=bytes([0x13,12,1,63])
        struct.pack_into('<I',packet,16,20)
        packet[20:24]=bytes([0,0x13,0,0])
        packet[36:38]=bytes([0x19,action])
        result=self.send(packet)
        # Exact stock Falcon dispatcher stores status at RPC byte +5,
        # not +3 (see PC 0x60f3). RPC begins at command byte 20.
        print(json.dumps({'vfe_action':action,'rpc_status':result[25],
            'rpc_header':result[20:40].hex()}),flush=True)
        assert result[25]==0
        return result

    def vfe_load(self,enabled):
        assert enabled in (0,1)
        packet=bytearray(0x800)
        struct.pack_into('<H',packet,4,40)
        packet[8:12]=bytes([0x13,12,1,63])
        struct.pack_into('<I',packet,16,20)
        packet[20:24]=bytes([0,0x13,2,0])
        packet[36]=enabled
        result=self.send(packet)
        print(json.dumps({'vfe_load':enabled,'rpc_status':result[25]}),flush=True)
        assert result[25]==0
        return result

if __name__=='__main__':
    p=Pmu()
    try:
        print('heap_before',p.native_heap(),flush=True)
        h=p.reg(0x10a804);packet=p.fb(CMD+((h-1)&15)*0x800,0x800)
        assert packet[8]==0x0f and packet[0x14:0x17]==bytes([0,0x0f,3]),packet[:40].hex()
        result=p.send(packet)
        Path('raw-heap-result.bin').write_bytes(result)
        print('heap_after',p.native_heap(),flush=True)
    finally:p.close()
