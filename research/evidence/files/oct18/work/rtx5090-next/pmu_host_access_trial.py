"""Open PL0 write bit using PMU; test CPU selectors and real throughput."""
import ctypes as C
import argparse
import json
import mmap
import os
import struct
import subprocess
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc
from read_gsp_regops import q,RegOp,RegParams

ap=argparse.ArgumentParser();ap.add_argument('--lower-source',action='store_true');ap.add_argument('--all-sources',action='store_true');ap.add_argument('--gsp',action='store_true');args=ap.parse_args()
p=PmuAccess();saved=None
mask=0x823804
def pmu_write(addr,value):
    modified=bytearray(saved)
    struct.pack_into('<II',modified,0x30+0x170,addr,value)
    write_fb(SET,modified)
    assert rpc('--vfe-set')==0
    assert rpc('--vfe-status')==0
def cpu_write(addr,value):
    if args.gsp:
        op=RegOp(regOp=1,regType=0,regOffset=addr,regValueLo=value,regAndNMaskLo=0xffffffff)
        params=RegParams(regOpCount=1,regOps=C.addressof(op))
        req=q.NVOS54_PARAMETERS(hClient=p.s.root,hObject=p.s.sub,cmd=0x20800122,
            params=C.addressof(params),paramsSize=C.sizeof(params))
        q.ioctl_struct(p.s.fd,q.NV_ESC_RM_CONTROL,req)
        actual=p.read_reg(addr)
        print(json.dumps({'write':'gsp_regops','address':hex(addr),'requested':hex(value),'observed':hex(actual),'rm_status':hex(req.status),'op_status':hex(op.regStatus)}),flush=True)
        return actual
    fd=os.open('/sys/bus/pci/devices/0000:00:07.0/resource0',os.O_RDWR|os.O_SYNC)
    mm=mmap.mmap(fd,0x1000000,prot=mmap.PROT_READ|mmap.PROT_WRITE)
    C.c_uint32.from_buffer(mm,addr).value=value
    actual=C.c_uint32.from_buffer(mm,addr).value
    mm.close();os.close(fd)
    print(json.dumps({'write':'cpu','address':hex(addr),'requested':hex(value),'observed':hex(actual)}),flush=True)
    return actual
try:
    heap_query(p);saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    assert p.read_reg(mask)==0x80842bcf
    # SOURCE_WRITE_CONTROL=0 lowers a non-allowlisted source to PL0 instead
    # of rejecting it; WRITE_PROTECTION_LEVEL0=1 then permits that write.
    wanted=0x808423df if args.lower_source else 0x80842bdf
    if args.all_sources: wanted=0xfffffbdf
    pmu_write(mask,wanted)
    print(json.dumps({'mask_requested':hex(wanted),'mask_observed':hex(p.read_reg(mask))}),flush=True)
    for label,value in [('cpu_stock',0x73776045),('cpu_unlocked',0x88888088)]:
        after=cpu_write(0x82381c,value)
        if after!=value:
            print('CPU write remains denied despite PL0 bit.',flush=True)
            break
        with open('/tmp/'+label+'-native.jsonl','w') as f:
            subprocess.run(['/root/tensor-unlock/precision_cycles_probe','4','8191','1'],stdout=f,check=True,timeout=40)
        print('benchmark-completed',label,flush=True)
finally:
    if saved is not None:
        try:
            pmu_write(0x82381c,0x88888088)
            pmu_write(mask,0x80842bcf)
        finally:
            write_fb(SET,saved)
            try: assert rpc('--vfe-set')==0
            finally: p.close()
