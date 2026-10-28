"""Read-only VFE controls identified in this host's exact GSP dispatch table."""
import ctypes as C,json,mmap,os,struct
from pathlib import Path
from a100_rm import Session,BDF
from read_fb import read_fb
s=Session();fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
read=lambda a:struct.unpack_from('<I',bar,a)[0]
def heads():return [read(a) for a in (0x10a800,0x10a820,0x10a804,0x10a824,0x10a4c8,0x10a4cc)]
try:
    for cmd,size in [(0x2080a0c0,0x88c),(0x2080a0c2,0x6c)]:
        before=heads();params=(C.c_uint8*size)()
        status=s.control(cmd,params)
        data=bytes(params);Path(f'native-{cmd:x}.bin').write_bytes(data)
        after=heads()
        print(json.dumps({'command':hex(cmd),'status':hex(status),'heads_before':before,
            'heads_after':after,'first128':data[:128].hex()}),flush=True)
    heap=(C.c_uint32*3)(0x29,0,0);before=heads()
    status=s.control(0x20803101,heap)
    print(json.dumps({'heap':[status,*heap],'heads_before':before,'heads_after':heads()}),flush=True)
    # Capture the latest hardware queue elements after the native reads.
    data=read_fb(s,bar,0x13f5383000+0x8200,0x8400)
    Path('queues-after-native-vfe.bin').write_bytes(data)
finally:bar.close();os.close(fd);s.close()
