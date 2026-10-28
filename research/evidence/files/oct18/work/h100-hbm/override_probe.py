"""Check volatile FBIO override access without changing enabled interfaces.

Only request disables for subpartitions already disabled in STATUS, then restore
the zero preimage. Never write OTP commands or the effective topology register.
"""
import ctypes as C
import json
import mmap
import os
import struct
from access import Session,RegOp,RegParams

p=Session()
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
def read(a):return struct.unpack_from('<I',bar,a)[0]
def write(value):
    assert value in (0,0xc03000)
    op=RegOp(regOp=1,regType=0,regOffset=0x820814,regValueLo=value,regAndNMaskLo=0xffffffff)
    params=RegParams(regOpCount=1,regOps=C.addressof(op))
    status=p.control(0x20800122,params)
    print(json.dumps({'requested_ctrl':hex(value),'rm_status':status,'op_status':op.regStatus,
        'ctrl':hex(read(0x820814)),'effective_disabled':hex(read(0x820c14))}),flush=True)
try:
    assert read(0x820814)==0 and read(0x820c14)==0xc03000
    assert read(0x820040)==0
    write(0xc03000)
    assert read(0x820c14)==0xc03000
finally:
    if read(0x820814)!=0:write(0)
    print(json.dumps({'restored_ctrl':hex(read(0x820814)),'disabled':hex(read(0x820c14))}),flush=True)
    bar.close();os.close(fd);p.close()
