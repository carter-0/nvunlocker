"""Try opening only host write access to the already-unlocked selector block."""
import json
import struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc

p=PmuAccess();saved=None;original=None
addr=0x823804
def write_value(value):
    modified=bytearray(saved)
    struct.pack_into('<II',modified,0x30+0x170,addr,value)
    write_fb(SET,modified)
    assert rpc('--vfe-set')==0
    assert rpc('--vfe-status')==0
try:
    heap_query(p);saved=read_fb(p,SET,SIZE)
    assert saved[0x30]==7 and saved[0x30+0x164]==2
    original=p.read_reg(addr);assert original==0x80842bcf
    write_value(original|0x10)
    print(json.dumps({'original':hex(original),'requested':hex(original|0x10),'readback':hex(p.read_reg(addr))}),flush=True)
finally:
    if saved is not None:
        try:
            if original is not None:
                write_value(original)
                assert p.read_reg(addr)==original
        finally:
            write_fb(SET,saved)
            try: assert rpc('--vfe-set')==0
            finally: p.close()
