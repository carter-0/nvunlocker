"""Single volatile feature-bank writability probe; exact preimage restored."""
import json,struct
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb,heap_query
from pmu_vfe_probe import SET,SIZE,write_fb,rpc
p=PmuAccess();saved=None;original=None;address=0x823830

def state():
 return {hex(a):hex(p.read_reg(a)) for a in range(0x823808,0x823858,4)}
def write(value):
 image=bytearray(saved)
 struct.pack_into('<II',image,0x30+0x170,address,value)
 write_fb(SET,image)
 assert rpc('--vfe-set')==0
 assert rpc('--vfe-status')==0
try:
 heap_query(p)
 saved=read_fb(p,SET,SIZE)
 assert saved[0x30]==7 and saved[0x30+0x164]==2
 original=p.read_reg(address);assert original==3,hex(original)
 baseline=state();assert baseline['0x823808']=='0x900088'
 print(json.dumps({'before':baseline}),flush=True)
 write(original|8)
 print(json.dumps({'request':hex(original|8),'after':state()}),flush=True)
finally:
 if saved is not None:
  if original is not None:
   write(original)
   assert p.read_reg(address)==original
  write_fb(SET,saved);assert rpc('--vfe-set')==0
 heap_query(p)
 print(json.dumps({'restored':state()}),flush=True)
 p.close()
