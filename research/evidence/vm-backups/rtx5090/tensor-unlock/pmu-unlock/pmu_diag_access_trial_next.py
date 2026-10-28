"""Temporarily open the native DRAM diagnostic PLM; query support and restore."""
import ctypes as C
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc
from read_gsp_regops import q

p=PmuAccess();saved=None;diag=None;original=None
address=0x9a0144
def write(value):
    assert value in (0xffffff8f,0xffffffff)
    descriptor=bytearray(saved)
    struct.pack_into('<II',descriptor,0x30+0x170,address,value)
    write_fb(SET,descriptor)
    assert rpc('--vfe-set')==0
    assert rpc('--vfe-status')==0
def query(stage):
    buf=(C.c_ubyte*3)(1,0,0)
    req=q.NVOS54_PARAMETERS(hClient=p.s.root,hObject=diag,cmd=0x208f0510,params=C.addressof(buf),paramsSize=3)
    q.ioctl_struct(p.s.fd,q.NV_ESC_RM_CONTROL,req)
    print(json.dumps({'stage':stage,'plm':hex(p.read_reg(address)),'query_status':hex(req.status),'correctable_supported':buf[1],'uncorrectable_supported':buf[2]}),flush=True)
try:
    heap_query(p);saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    assert (p.read_reg(0x823808),p.read_reg(0x82380c),p.read_reg(0x82381c),p.read_reg(0x823820))==(0x900088,0x888888,0x88888088,8)
    original=p.read_reg(address);assert original==0xffffff8f,hex(original)
    assert p.read_reg(0x9a0148)==0x80842bcf
    diag=q.rm_alloc(p.s.fd,p.s.root,p.s.sub,0x208f,None)
    query('before')
    write(0xffffffff)
    query('candidate')
    write(original)
    query('restored')
    assert p.read_reg(address)==original
finally:
    if saved is not None:
        if original is not None:write(original)
        write_fb(SET,saved);assert rpc('--vfe-set')==0
    if diag:q.rm_free(p.s.fd,p.s.root,p.s.sub,diag)
    heap_query(p);p.close()
