"""Read the driver-advertised FRTS host-RAM copy during GPU initialization."""
import hashlib,json,mmap,os,struct,time
from pathlib import Path
assert Path('/sys/bus/pci/devices/0000:01:00.0/device').read_text().strip()=='0x2331'
assert not os.listdir('/sys/kernel/iommu_groups'), 'DMA-to-CPU physical mapping not established'
syms={line.split()[2]:int(line.split()[0],16) for line in open('/proc/kallsyms') if line.split()[2]=='page_offset_base'}
k=os.open('/proc/kcore',os.O_RDONLY);h=os.pread(k,64,0)
po=struct.unpack_from('<Q',h,32)[0];ps,pn=struct.unpack_from('<HH',h,54)
segments=[struct.unpack('<IIQQQQQQ',os.pread(k,ps,po+i*ps)) for i in range(pn)]
def readva(a,n):
    for typ,flags,off,va,pa,fs,ms,align in segments:
        if typ==1 and va<=a and a+n<=va+fs:
            b=os.pread(k,n,off+a-va);assert len(b)==n;return b
    raise ValueError(('unmapped',hex(a),n))
base=struct.unpack('<Q',readva(syms['page_offset_base'],8))[0]
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
m=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
def reg(a):return struct.unpack_from('<I',m,a)[0]
out=Path('frts-capture');out.mkdir(exist_ok=True)
seen=False;last=None;count=0;start=time.monotonic()
print('watch-ready',flush=True);Path('frts-watch-ready').touch()
try:
    while time.monotonic()-start<15:
        cfg=reg(0x14fc);addr=reg(0x14f4)|(reg(0x14f8)<<32)
        if cfg&0xffff and cfg&0x10000 and addr:
            seen=True;size=(cfg&0xffff)<<12
            assert 0<size<=0x200000 and addr<0x4000000000,(hex(addr),size)
            data=readva(base+addr,size)
            if cfg!=reg(0x14fc) or addr!=(reg(0x14f4)|(reg(0x14f8)<<32)):continue
            digest=hashlib.sha256(data).hexdigest()
            if digest!=last and any(data):
                count+=1;last=digest
                (out/'latest.bin').write_bytes(data)
                print(json.dumps({'seconds':time.monotonic()-start,'dma':hex(addr),'size':size,'header':data[:32].hex(),'sha256':digest,'snapshots':count}),flush=True)
        elif seen:
            print('FRTS pointer cleared',flush=True);break
        time.sleep(.002)
    print(json.dumps({'saw_pointer':seen,'nonzero_snapshots':count}),flush=True)
finally:m.close();os.close(fd);os.close(k)
