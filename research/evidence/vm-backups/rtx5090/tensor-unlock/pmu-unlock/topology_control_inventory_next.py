"""Read-only comparison of status registers and documented control candidates.

CTRL addresses are corroborated on GA10B, not independently established on GB202.
No inference that a nonzero control is writable or can undo a fuse is warranted.
"""
import json
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
p=PmuAccess()
try:
    heap_query(p)
    result={'gpc_control_candidate':hex(p.read_reg(0x82081c)),
            'gpc_status':hex(p.read_reg(0x820c1c)),
            'fbp_control_candidate':hex(p.read_reg(0x820938)),
            'fbp_status':hex(p.read_reg(0x820d38))}
    result['tpc_control_candidates']=[hex(p.read_reg(0x820838+4*i)) for i in range(12)]
    result['tpc_status']=[hex(p.read_reg(0x820c38+4*i)) for i in range(12)]
    result['ltc_fbp_control_candidates']=[hex(p.read_reg(0x820970+4*i)) for i in range(8)]
    print(json.dumps(result),flush=True)
finally:p.close()
