"""Probe the lowest two-bit feature override and restore the complete preimage."""
import json
import struct
import time
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc

p=PmuAccess();saved=None;original=None
addr=0x823808
def snapshot(label):
    print(json.dumps({'label':label,'registers':{hex(a):hex(p.read_reg(a)) for a in
        (addr,0x823814,0x823818,0x823828,0x82381c,0x823820)}}),flush=True)
def write_value(value):
    modified=bytearray(saved)
    struct.pack_into('<II',modified,0x30+0x170,addr,value)
    write_fb(SET,modified)
    assert rpc('--vfe-set')==0
    assert rpc('--vfe-status')==0
    time.sleep(.05)
try:
    heap_query(p)
    saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    original=p.read_reg(addr)
    assert original==0x100080,hex(original)
    snapshot('original')
    for value in ((original & ~3)|2,(original & ~3)|3):
        write_value(value)
        snapshot('request '+hex(value))
        write_value(original)
        assert p.read_reg(addr)==original
        snapshot('restored')
finally:
    if saved is not None:
        if original is not None:
            write_value(original)
            assert p.read_reg(addr)==original
        write_fb(SET,saved)
        assert rpc('--vfe-set')==0
    heap_query(p)
    p.close()
