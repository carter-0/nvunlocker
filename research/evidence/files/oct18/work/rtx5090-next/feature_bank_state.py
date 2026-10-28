"""Read the volatile feature bank through CPU BAR0; no register writes."""
import json, ctypes as C, struct
from read_gsp_regops import q
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
p=PmuAccess()
try:
 heap_query(p)
 registers={hex(a):hex(p.read_reg(a)) for a in range(0x823808,0x8238c0,4)}
 buf=(C.c_ubyte*(4+255*8))()
 req=q.NVOS54_PARAMETERS(hClient=p.s.root,hObject=p.s.sub,cmd=0x2080123c,params=C.addressof(buf),paramsSize=C.sizeof(buf))
 q.ioctl_struct(p.s.fd,q.NV_ESC_RM_CONTROL,req)
 data=bytes(buf);count=struct.unpack_from('<I',data)[0]
 rates={'status':hex(req.status),'count':count,'values':dict(struct.unpack_from('<II',data,4+8*i) for i in range(min(count,255))) if req.status==0 else None}
 print(json.dumps({'registers':registers,'sm_issue_rates':rates}))
finally:p.close()
