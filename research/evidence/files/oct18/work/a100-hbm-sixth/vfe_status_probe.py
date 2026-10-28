"""Refresh the existing VFE status table without modifying its descriptors."""
from pmu_legacy import Pmu,SS
p=Pmu()
try:
    print('heap_before',p.native_heap(),flush=True)
    before=p.fb(SS+0x1d9540,0x60)
    p.vfe(1)
    after=p.fb(SS+0x1d9540,0x60)
    print('status_before',before.hex(),flush=True)
    print('status_after',after.hex(),flush=True)
    print('heap_after',p.native_heap(),flush=True)
finally:p.close()
