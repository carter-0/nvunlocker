"""Test the software-override enable readback and restore it immediately.

This addresses the enable mirror at 0x820040, not the OTP programming engine.
No control masks, memory geometry, reset, or allocation are changed while set.
"""
import ctypes as C
import json
import mmap
import os
import struct
import subprocess
from access import Session,RegOp,RegParams

assert not subprocess.check_output(['nvidia-smi','--query-compute-apps=pid','--format=csv,noheader'],text=True).strip()
p=Session();fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
def read(a):return struct.unpack_from('<I',bar,a)[0]
def write(value):
    assert value in (0,1)
    op=RegOp(regOp=1,regType=0,regOffset=0x820040,regValueLo=value,regAndNMaskLo=0xffffffff)
    params=RegParams(regOpCount=1,regOps=C.addressof(op))
    status=p.control(0x20800122,params)
    print(json.dumps({'requested_gate':value,'rm_status':status,'op_status':op.regStatus,
        'gate':read(0x820040),'ctrl':hex(read(0x820814)),'effective_disabled':hex(read(0x820c14))}),flush=True)
try:
    assert read(0x820040)==0 and read(0x820814)==0 and read(0x820c14)==0xc03000
    write(1)
finally:
    if read(0x820040)!=0:write(0)
    print(json.dumps({'restored_gate':read(0x820040),'ctrl':hex(read(0x820814)),'effective_disabled':hex(read(0x820c14))}),flush=True)
    bar.close();os.close(fd);p.close()
