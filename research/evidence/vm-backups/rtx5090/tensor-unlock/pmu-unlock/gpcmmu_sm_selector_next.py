"""One known ECC selector through the prearmed transport under SM-init driver."""
import json
import sys
from sm_init_session_next import SmInitPmuAccess
from pmu_vfe_live_next import VfeLive

assert sys.argv[1:] in (['enable'], ['restore'])
p = SmInitPmuAccess()
t = VfeLive(p)
try:
    target = 0x3a2aaa if sys.argv[1] == 'enable' else 0x2a2aaa
    assert p.read_reg(0x823810) in (0x2a2aaa, 0x3a2aaa)
    t.index_write(0x823810, target)
    assert p.read_reg(0x823810) == target
    print(json.dumps({'selector': hex(target), 'readout': hex(p.read_reg(0x823814))}), flush=True)
finally:
    t.restore_descriptor(pending_ok=True)
    t.close()
    p.close()
