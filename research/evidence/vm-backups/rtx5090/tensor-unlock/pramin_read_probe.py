"""Read 64 bytes at PMU's reported FMC address through GSP's PRAMIN path.

Only the volatile BAR0 window selector is written, restored inside the same
regops batch. No framebuffer, microcode, or security-mask write is performed.
"""
import ctypes as C
import mmap, os, sys, struct
sys.path.insert(0, '/root/tensor-unlock')
from ss1_api import Session
from read_gsp_regops import q, RegOp, RegParams

s = Session()
cpu = '--cpu' in sys.argv
fd = os.open('/sys/bus/pci/devices/0000:00:07.0/resource0', (os.O_RDWR if cpu else os.O_RDONLY)|os.O_SYNC)
mm = mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|(mmap.PROT_WRITE if cpu else 0))
v = memoryview(mm).cast('I')

def batch(spec):
    a=(RegOp*len(spec))()
    for o,(addr,value) in zip(a,spec):
        o.regOffset=addr
        if value is not None:
            assert addr==0x10fd40
            o.regOp=1; o.regValueLo=value; o.regAndNMaskLo=0xffffffff
    p=RegParams(regOpCount=len(a),regOps=C.addressof(a))
    r=q.NVOS54_PARAMETERS(hClient=s.root,hObject=s.sub,cmd=0x20800122,
        params=C.addressof(p),paramsSize=C.sizeof(p))
    q.ioctl_struct(s.fd,q.NV_ESC_RM_CONTROL,r)
    return r.status,a

old=v[0x10fd40//4]
try:
    assert old>>16!=0xbadf
    lo=v[0x8f5678//4]; hi=v[0x8f567c//4]
    assert hi < 0x1000 and lo>>16!=0xbadf
    phys=((hi<<32)|lo)<<8
    assert 0<phys<0x800000000
    target=(old & ~0x7fffff)|(phys>>16); offset=0x700000+(phys&0xffff)
    assert offset+64<=0x710000
    spec=[(0x10fd40,target),(0x10fd40,None)]
    spec += [(offset+i*4,None) for i in range(16)]
    spec += [(0x10fd40,old),(0x10fd40,None)]
    print('old-window',hex(old),'FMC-physical',hex(phys),'target-window',hex(target),flush=True)
    if cpu:
        print('old-aperture',*[hex(v[(offset+i*4)//4]) for i in range(4)],flush=True)
        v[0x10fd40//4]=target
        print('cpu-window',hex(v[0x10fd40//4]),flush=True)
        values=[v[(offset+i*4)//4] for i in range(16)]
        print('cpu-data',struct.pack('<16I',*values).hex(),flush=True)
        v[0x10fd40//4]=old
    else:
        status,ops=batch(spec)
        print('rm-status',hex(status),'ops',[(hex(o.regOffset),o.regStatus,hex(o.regValueLo)) for o in ops],flush=True)
        print('data',struct.pack('<16I',*[o.regValueLo for o in ops[2:18]]).hex(),flush=True)
finally:
    actual=v[0x10fd40//4]
    if actual!=old:
        print('restoring-window',hex(actual),hex(old),flush=True)
        if cpu: v[0x10fd40//4]=old
        else: batch([(0x10fd40,old)])
    print('final-window',hex(v[0x10fd40//4]),flush=True)
    v.release();mm.close();os.close(fd);s.close()
