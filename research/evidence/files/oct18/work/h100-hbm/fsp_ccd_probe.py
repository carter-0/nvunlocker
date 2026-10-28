"""Small, bounded implementation of NVIDIA's FSP PRC DevTools control with immediate restoration."""
import argparse,hashlib,json,mmap,os,struct,time
from pathlib import Path
ap=argparse.ArgumentParser();ap.add_argument('--query',choices=['knobs','rom','caps','all-knobs','knob-range','one-cap','inforom','hulk-empty','ccd-toggle','ccd-cap-diff','ccd-set-1','ccd-set-0','ccd-read']);ap.add_argument('--channel',type=int,choices=[0,1,2,3],default=2);ap.add_argument('--rom-seid',type=int,choices=[0,1],default=1);ap.add_argument('--knob-start',type=int,default=48);ap.add_argument('--knob-end',type=int,default=128);ap.add_argument('--cap-type',type=lambda s:int(s,0),default=0x13);ap.add_argument('--inforom-object',choices=['OEM','OBD','HLK','BRD','MEM','RPR','RRL','DEM','SEN','NEN','IMG','PPO','ULF','OCT','ROM','NVL','ECC'],default='OEM');a=ap.parse_args()
assert 1 <= a.knob_start < a.knob_end <= 65536
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE)
def r(x):return struct.unpack_from('<I',m,x)[0]
def w(x,v):struct.pack_into('<I',m,x,v);return r(x)
ch=a.channel
assert ch!=0 or not os.path.exists('/sys/module/nvidia'),'channel 0 requires unloaded driver'
base=ch*1024;ec=0x8f2ac0+ch*8;ed=ec+4
qh=0x8f2c00+ch*8;qt=qh+4;mh=0x8f2c80+ch*8;mt=mh+4

def state():return [r(qh),r(qt),r(mh),r(mt)]
def rpc(typ,data,seid=0):
    until=time.monotonic()+3
    while state()[0]!=state()[1]:
        if time.monotonic()>until:raise TimeoutError(('command queue busy',state()))
        time.sleep(.01)
    before=state();assert before[2]==before[3],('response queue not empty',before)
    packet=[0xc0000000|(seid<<16),0x7e|(0x10de<<8)|(typ<<24)]+data
    assert 2<len(packet)<=256
    assert r(0x200bc)==0xff, 'FSP boot not complete'
    old=r(ec);assert old>>16!=0xbadf,hex(old)
    try:
        w(ec,base|(1<<24)|(1<<25))
        for v in packet:struct.pack_into('<I',m,ed,v)
        w(qt,base+(len(packet)-1)*4);w(qh,base)
        until=time.monotonic()+3
        while r(mh)==r(mt):
            if time.monotonic()>until:raise TimeoutError(state())
            time.sleep(.01)
        head,tail=r(mh),r(mt);n=(tail-head+4)//4
        assert 2<=n<=256,(head,tail)
        w(ec,base|(1<<24)|(1<<25))
        reply=[r(ed) for _ in range(n)]
        w(mt,head)
        if a.query not in ('knob-range','inforom'):print(json.dumps({'type':hex(typ),'request':list(map(hex,data)),'reply':list(map(hex,reply))}),flush=True)
        assert len(reply)>=5 and reply[3]==typ,reply
        return reply[4],reply[5:]
    finally:w(ec,old)
try:
    print(json.dumps({'queues':{i:[hex(r(0x8f2c00+i*8)),hex(r(0x8f2c04+i*8)),hex(r(0x8f2c80+i*8)),hex(r(0x8f2c84+i*8))] for i in range(4)},'emem_ctrl':hex(r(ec))}),flush=True)
    if a.query in ('knobs','all-knobs','knob-range'):
        knobs=(range(a.knob_start,a.knob_end) if a.query=='knob-range' else
               range(1,48) if a.query=='all-knobs' else
               [1,3,5,6,7,8,9,10,33,35,36,44,45,46,47])
        for knob in knobs:
            status,data=rpc(0x13,[0xc|(2<<8)|(knob<<16)])
            if a.query!='knob-range' or status!=0x1e3:
                print(json.dumps({'knob':knob,'status':hex(status),'value':(data[0]&0xffff) if data else None}),flush=True)
        if a.query=='knob-range':print(json.dumps({'scanned':[a.knob_start,a.knob_end],'complete':True}),flush=True)
    elif a.query=='rom':rpc(0x1a,[0,16],a.rom_seid)
    elif a.query=='caps':
        for typ in [4,0x11,0x12,0x13,0x14,0x16,0x17,0x18,0x1a,0x1c,0x1d,0x1f,0x20,0x21,0x22,0xff]:rpc(0x16,[typ])
    elif a.query=='one-cap':rpc(0x16,[a.cap_type])
    elif a.query=='hulk-empty':rpc(0x11,[0])
    elif a.query=='ccd-read':
        assert a.channel==2
        s,d=rpc(0x13,[0x0006020c])
        assert s==0 and d,(s,d)
        print(json.dumps({'ccd_value':d[0]&0xffff,
                          'fuse_plm':hex(r(0x8200f8)),
                          'fuse_gate':hex(r(0x820040)),
                          'fbio_status':hex(r(0x820c14))}),flush=True)
    elif a.query in ('ccd-set-1','ccd-set-0'):
        assert a.channel==2
        value=int(a.query[-1])
        s,d=rpc(0x13,[0x0006020c])
        assert s==0 and d,(s,d)
        before=d[0]&0xffff
        s,d=rpc(0x13,[0x0006020d,value])
        assert s==0,(s,d)
        s,d=rpc(0x13,[0x0006020c])
        assert s==0 and d and (d[0]&0xffff)==value,(s,d)
        print(json.dumps({'ccd_before':before,'ccd_after':value,
                          'fuse_plm':hex(r(0x8200f8)),
                          'fuse_gate':hex(r(0x820040)),
                          'fbio_status':hex(r(0x820c14))}),flush=True)
    elif a.query=='ccd-toggle':
        assert a.channel==2
        watch=(0x820040,0x820084,0x8200f8,0x82013c,0x820c14,0x8f03f0)
        baseline={hex(x):hex(r(x)) for x in watch}
        status,data=rpc(0x13,[0x0006020c])
        assert status==0 and data and (data[0]&0xffff)==0,(status,data)
        assert baseline['0x820040']=='0x0' and baseline['0x820c14']=='0xc03000',baseline
        print(json.dumps({'baseline':baseline}),flush=True)
        try:
            status,data=rpc(0x13,[0x0006020d,1])
            print(json.dumps({'enable_status':hex(status),'data':list(map(hex,data))}),flush=True)
            if status==0:
                s,d=rpc(0x13,[0x0006020c])
                print(json.dumps({'enabled_read_status':hex(s),'enabled_value':hex(d[0]&0xffff) if d else None,
                                  'registers':{hex(x):hex(r(x)) for x in watch}}),flush=True)
        finally:
            s,d=rpc(0x13,[0x0006020d,0])
            assert s==0,(s,d)
            s,d=rpc(0x13,[0x0006020c])
            after={hex(x):hex(r(x)) for x in watch}
            print(json.dumps({'restored_read_status':hex(s),'restored_value':hex(d[0]&0xffff) if d else None,
                              'registers':after,'registers_match':after==baseline}),flush=True)
            assert s==0 and d and (d[0]&0xffff)==0 and after==baseline
    elif a.query=='ccd-cap-diff':
        assert a.channel==2
        s,d=rpc(0x13,[0x0006020c])
        assert s==0 and d and (d[0]&0xffff)==0,(s,d)
        def caps():
            return {hex(t):[hex(s),*[hex(v) for v in d]]
                    for t in (0x1b,0xff)
                    for s,d in [rpc(0x16,[t])]}
        baseline=caps()
        try:
            s,d=rpc(0x13,[0x0006020d,1])
            assert s==0,(s,d)
            print(json.dumps({'ccd':1,'caps':caps(),'baseline':baseline}),flush=True)
        finally:
            s,d=rpc(0x13,[0x0006020d,0])
            assert s==0,(s,d)
            s,d=rpc(0x13,[0x0006020c])
            assert s==0 and d and (d[0]&0xffff)==0,(s,d)
            print(json.dumps({'ccd':0,'caps_restored':caps()}),flush=True)
    elif a.query=='inforom':
        size=224 if a.inforom_object=='OBD' else 512 if a.inforom_object=='OEM' else 32
        def read_object_chunk(offset,length):
            payload=struct.pack('<BB3sHH',3,0xff,a.inforom_object.encode(),length,offset).ljust(12,b'\0')
            status,data=rpc(0x17,list(struct.unpack('<3I',payload)),seid=1)
            return status,struct.pack('<'+'I'*len(data),*data)
        status,raw=read_object_chunk(0,size)
        if a.inforom_object in ('BRD','RPR','RRL','DEM','ECC') and status==0:
            total=struct.unpack_from('<H',raw,5)[0]
            assert raw[:3]==a.inforom_object.encode() and 32<=total<=32768 and total%4==0,(raw[:8],total)
            whole=bytearray()
            for offset in range(0,total,512):
                n=min(512,total-offset)
                result,part=read_object_chunk(offset,n)
                assert result==0 and len(part)==n,(offset,result,len(part))
                whole.extend(part)
            fdout=os.open(a.inforom_object.lower()+'-inforom.bin',os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600)
            with os.fdopen(fdout,'wb') as out:out.write(whole)
            print(json.dumps({'object':a.inforom_object,'status':hex(status),'size':total,
                              'sha256':hashlib.sha256(whole).hexdigest()}),flush=True)
        elif a.inforom_object=='HLK' and status==0:
            total=struct.unpack_from('<H',raw,5)[0]
            assert raw[:3]==b'HLK' and 8<=total<=8192 and total%4==0,(raw[:8],total)
            whole=bytearray()
            for offset in range(0,total,512):
                n=min(512,total-offset)
                result,part=read_object_chunk(offset,n)
                assert result==0 and len(part)==n,(offset,result,len(part))
                whole.extend(part)
            fdout=os.open('hlk-inforom.bin',os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600)
            with os.fdopen(fdout,'wb') as out:out.write(whole)
            print(json.dumps({'object':'HLK','status':hex(status),'size':total,
                              'nonzero_bytes':sum(x!=0 for x in whole),
                              'sha256':hashlib.sha256(whole).hexdigest()}),flush=True)
        elif a.inforom_object=='OBD' and status==0:
            field=lambda lo,hi:raw[lo:hi].split(b'\0')[0].decode('latin-1')
            print(json.dumps({'status':hex(status),'object':'OBD','header':raw[:8].hex(),
                              'memory_manufacturer':raw[52],
                              'memory_part_id':field(53,73),
                              'memory_date_code':field(73,79),
                              'product_part_number':field(79,99),
                              'board_699_part_number':field(103,123),
                              'board_965_part_number':field(140,160)}),flush=True)
        else:
            data=struct.unpack('<'+'I'*(len(raw)//4),raw)
            print(json.dumps({'status':hex(status),'object':a.inforom_object,'dwords':len(data),
                              'nonzero':{hex(i*4):hex(v) for i,v in enumerate(data) if v}}),flush=True)
finally:m.close();os.close(fd)
