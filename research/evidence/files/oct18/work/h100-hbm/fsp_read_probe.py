"""Small, bounded implementation of NVIDIA's public FSP EMEM read RPCs."""
import argparse,hashlib,json,mmap,os,struct,time
from pathlib import Path
ap=argparse.ArgumentParser();ap.add_argument('--query',choices=['knobs','rom','caps','cap-range','type-1b-header','all-knobs','all-knobs-both','knob-range','one-cap','inforom','hulk-empty','reset-zero','ecc-same','ecc-toggle']);ap.add_argument('--channel',type=int,choices=[0,1,2,3],default=2);ap.add_argument('--rom-seid',type=int,choices=[0,1],default=1);ap.add_argument('--rom-offset',type=lambda s:int(s,0),default=0);ap.add_argument('--rom-size',type=int,choices=[16,32,64],default=16);ap.add_argument('--knob-start',type=int,default=48);ap.add_argument('--knob-end',type=int,default=128);ap.add_argument('--cap-type',type=lambda s:int(s,0),default=0x13);ap.add_argument('--cap-start',type=lambda s:int(s,0),default=0);ap.add_argument('--cap-end',type=lambda s:int(s,0),default=256);ap.add_argument('--inforom-object',choices=['OEM','OBD','HLK','BRD','MEM','RPR','RRL','DEM','SEN','NEN','IMG','PPO','ULF','OCT','ROM','NVL','ECC'],default='OEM');a=ap.parse_args()
assert 1 <= a.knob_start < a.knob_end <= 65536
assert 0 <= a.cap_start < a.cap_end <= 256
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
    assert 2<=len(packet)<=256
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
        if a.query not in ('knob-range','all-knobs-both','cap-range','inforom'):print(json.dumps({'type':hex(typ),'request':list(map(hex,data)),'reply':list(map(hex,reply))}),flush=True)
        assert len(reply)>=5 and reply[3]==typ,reply
        return reply[4],reply[5:]
    finally:w(ec,old)
try:
    print(json.dumps({'queues':{i:[hex(r(0x8f2c00+i*8)),hex(r(0x8f2c04+i*8)),hex(r(0x8f2c80+i*8)),hex(r(0x8f2c84+i*8))] for i in range(4)},'emem_ctrl':hex(r(ec))}),flush=True)
    if a.query in ('knobs','all-knobs','all-knobs-both','knob-range'):
        knobs=(range(a.knob_start,a.knob_end) if a.query=='knob-range' else
               range(1,48) if a.query in ('all-knobs','all-knobs-both') else
               [1,3,5,6,7,8,9,10,33,35,36,44,45,46,47])
        for knob in knobs:
            status,data=rpc(0x13,[0xc|(2<<8)|(knob<<16)])
            if a.query=='all-knobs-both' and status==0:
                persistent_status,persistent_data=rpc(0x13,[0xc|(1<<8)|(knob<<16)])
                print(json.dumps({'knob':knob,'active_status':hex(status),
                                  'active':data[0]&0xffff if data else None,
                                  'persistent_status':hex(persistent_status),
                                  'persistent':persistent_data[0]&0xffff if persistent_data else None}),flush=True)
            elif a.query!='knob-range' or status!=0x1e3:
                print(json.dumps({'knob':knob,'status':hex(status),'value':(data[0]&0xffff) if data else None}),flush=True)
        if a.query=='knob-range':print(json.dumps({'scanned':[a.knob_start,a.knob_end],'complete':True}),flush=True)
    elif a.query=='rom':
        assert 0<=a.rom_offset<=0x1fffff and a.rom_offset%4==0
        rpc(0x1a,[a.rom_offset,a.rom_size],a.rom_seid)
    elif a.query=='caps':
        for typ in [4,0x11,0x12,0x13,0x14,0x16,0x17,0x18,0x1a,0x1c,0x1d,0x1f,0x20,0x21,0x22,0xff]:rpc(0x16,[typ])
    elif a.query=='cap-range':
        for typ in range(a.cap_start,a.cap_end):
            status,data=rpc(0x16,[typ])
            if status!=0x153:
                print(json.dumps({'nvdm_type':hex(typ),'status':hex(status),
                                  'data':list(map(hex,data))}),flush=True)
        print(json.dumps({'scanned':[a.cap_start,a.cap_end],'complete':True}),flush=True)
    elif a.query=='one-cap':rpc(0x16,[a.cap_type])
    elif a.query=='type-1b-header':rpc(0x1b,[])
    elif a.query=='hulk-empty':rpc(0x11,[0])
    elif a.query=='reset-zero':rpc(0x04,[0])
    elif a.query=='ecc-same':
        assert ch==2
        assert r(0x100ce0)==0x13e970
        print(json.dumps({'ecc_request':'active-only keep enabled','status':rpc(0x13,[0x00010101])[0]}),flush=True)
    elif a.query=='ecc-toggle':
        assert ch==2
        assert r(0x100ce0)==0x13e970
        try:
            print(json.dumps({'ecc_request':'active-only disable','status':rpc(0x13,[0x00000101])[0]}),flush=True)
            time.sleep(.25)
            print(json.dumps({'post_disable':{'lmr':hex(r(0x100ce0)),'fbpa_plm':hex(r(0x9a0148)),
                                               'fsp_boot':hex(r(0x200bc))}}),flush=True)
        finally:
            print(json.dumps({'ecc_request':'active-only re-enable','status':rpc(0x13,[0x00010101])[0]}),flush=True)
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
