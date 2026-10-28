"""Bounded effective-status override test on one currently disabled FBP.

Only the volatile STATUS readout address is touched. OTP control/data commands
are never accessed. If writable, restore immediately before driver reinit or
any CUDA allocation. The four existing disabled FBPA indices are 12,13,22,23.
"""
import ctypes as C
import json
import mmap
import os
import struct
import subprocess
from access import Session,RegOp,RegParams

assert not subprocess.check_output(['nvidia-smi','--query-compute-apps=pid','--format=csv,noheader'],text=True).strip()
p=Session()
fd=os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',os.O_RDONLY|os.O_SYNC)
bar=mmap.mmap(fd,0x1000000,flags=mmap.MAP_SHARED,prot=mmap.PROT_READ)
def read(a):return struct.unpack_from('<I',bar,a)[0]
def write(value):
    assert value in (0xc03000,0xc00000)
    op=RegOp(regOp=1,regType=0,regOffset=0x820c14,regValueLo=value,regAndNMaskLo=0xffffffff)
    params=RegParams(regOpCount=1,regOps=C.addressof(op))
    status=p.control(0x20800122,params)
    print(json.dumps({'requested_status':hex(value),'rm_status':status,'op_status':op.regStatus,
        'effective_disabled':hex(read(0x820c14)),'fbpa12_status':hex(read(0x93020c))}),flush=True)
try:
    assert read(0x820c14)==0xc03000 and read(0x820814)==0
    write(0xc00000)
finally:
    if read(0x820c14)!=0xc03000:write(0xc03000)
    print(json.dumps({'restored_status':hex(read(0x820c14)),'ctrl':hex(read(0x820814))}),flush=True)
    bar.close();os.close(fd);p.close()
