from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
from pmu_vfe_live_next import VfeLive
p = PmuAccess()
t = VfeLive(p)
before = p.read_reg(0x148c)
try:
    t.index_write(0x148c, before ^ 1)
    assert p.read_reg(0x148c) == before ^ 1
finally:
    t.index_write(0x148c, before, pending_ok=True)
    t.restore_descriptor(pending_ok=True)
    assert p.read_reg(0x148c) == before
    t.close()
    heap_query(p)
    p.close()
print('prearmed transport scratch round trip passed', flush=True)
