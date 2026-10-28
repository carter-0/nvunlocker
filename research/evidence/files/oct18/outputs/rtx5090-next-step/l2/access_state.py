"""Inspect the experimentally validated LTC host-access permission."""
import argparse,json
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb

ap=argparse.ArgumentParser();ap.add_argument('mode',choices=('status','enable','restore'));mode=ap.parse_args().mode
p=PmuAccess()
try:
    assert (p.read_reg(0x823808),p.read_reg(0x82381c),p.read_reg(0x823820))==(0x900088,0x88888088,8)
    masks=[p.read_reg(0x140390+i*0x2000) for i in range(16)]
    assert len(set(masks))==1 and masks[0] in (0xffffffcf,0xffffffdf)
    variable=read_fb(p,0x7f4dc13e0,4)[0];assert variable in (7,13)
    enabled=masks[0]==0xffffffdf
    if mode=='status':
        print(json.dumps({'host_l2_control':enabled,'temporary_helper_active':variable==7,
                          'plm':hex(masks[0]),'set_mgmt0':hex(p.read_reg(0x17e2ac)),
                          'evict_last_ways':(p.read_reg(0x17e2ac)>>16)&31}))
    elif enabled==(mode=='enable'):
        print('done' if variable==13 else 'cleanup')
    else:print('bootstrap' if variable==13 else 'apply')
finally:p.close()
