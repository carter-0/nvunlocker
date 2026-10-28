"""Test the working Ada all-enabled mask encoding through both register routes."""
import ctypes as C, mmap, os, struct, sys
sys.path.insert(0, '/root/tensor-unlock')
from ss1_api import Session, q, RegOp, RegParams
s=Session()

def op(address,value=None):
    a=RegOp(regOp=0 if value is None else 1,regType=0,regOffset=address)
    if value is not None:a.regValueLo=value;a.regAndNMaskLo=0xffffffff
    p=RegParams(regOpCount=1,regOps=C.addressof(a))
    r=q.NVOS54_PARAMETERS(hClient=s.root,hObject=s.sub,cmd=0x20800122,
                         params=C.addressof(p),paramsSize=C.sizeof(p))
    q.ioctl_struct(s.fd,q.NV_ESC_RM_CONTROL,r)
    if r.status or a.regStatus:raise RuntimeError((r.status,a.regStatus))
    return a.regValueLo

mask=0x823804
fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDWR|os.O_SYNC)
try:
    with mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ|mmap.PROT_WRITE) as m:
        old=op(mask)
        print('original-mask',hex(old),flush=True)
        try:
            for route in ('gsp','host'):
                if route=='gsp':op(mask,0xffffffff)
                else:struct.pack_into('<I',m,mask,0xffffffff)
                got=op(mask)
                print(route,'mask',hex(got),'host-read',hex(struct.unpack_from('<I',m,mask)[0]),flush=True)
                s.operation(write=8,label=route+'-selector')
                print(route,'selector',hex(s.read(route+'-selector-read')),flush=True)
                s.restore()
                if got!=old:
                    op(mask,old)
                    if op(mask)!=old:struct.pack_into('<I',m,mask,old)
                    print('restored-mask',hex(op(mask)),flush=True)
        finally:
            s.restore()
            if op(mask)!=old:
                op(mask,old)
                if op(mask)!=old:struct.pack_into('<I',m,mask,old)
            print('final',hex(op(mask)),hex(s.read('final')),flush=True)
finally:
    os.close(fd)
    s.close()
