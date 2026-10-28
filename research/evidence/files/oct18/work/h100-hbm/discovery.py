"""Read the published PTOP discovery table; find PMU by Hopper fault ID 5."""
import ctypes as C
import json,mmap,os,struct
nv=C.CDLL('libnvidia-ml.so.1');assert nv.nvmlInit_v2()==0
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
try:
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ) as b:
        def read(a):return struct.unpack_from('<I',b,a)[0]
        cfg=read(0x224fc);count=(cfg>>20)&0xfff
        print(json.dumps({'config':hex(cfg),'version':cfg&15,'rows':count}))
        assert cfg&15==2 and 0<count<512
        record=[]
        for i in range(count):
            v=read(0x22800+4*i);record.append(v)
            if not v>>31:
                if any(record):
                    p=sum(x<<(32*k) for k,x in enumerate(record))
                    print(json.dumps({'words':[hex(x) for x in record],'fault_id':p&0x7ff,
                        'type':(p>>24)&0x7f,'instance':(p>>16)&0xff,'base':hex(((p>>40)&0x3ffff)<<8)}))
                record=[]
finally:os.close(fd);nv.nvmlShutdown()
