"""Read-only GPC0 ECC snapshot using the GB202 native handler's offsets.

R580 GB202 GR base binder selects 14abe8c (GPCMMU control +0x310).
Handler 14b4488 uses status/counters/address/ESR +0x314..0x324.
Only GPC0 is read; no unverified GPC stride is assumed.
"""
import ctypes as C
import json
from pmu_transport import PmuAccess

lib = C.CDLL('/root/tensor-unlock/libsm_read_pulse_next.so')
lib.start_pulse.restype = C.c_int
lib.stop_pulse.restype = C.c_int
p = PmuAccess()
started = False
try:
    assert p.read_reg(0x823814) == 0x330
    assert lib.start_pulse() == 0
    started = True
    arch = p.read_reg(0x504330)
    assert arch == 0xa04a0460, hex(arch)
    regs = {hex(a): hex(p.read_reg(a)) for a in range(0x500310, 0x500328, 4)}
    result = lib.stop_pulse()
    started = False
    assert result == 0, result
    print(json.dumps({'arch': hex(arch), 'gpc0': regs}), flush=True)
finally:
    if started:
        lib.stop_pulse()
    p.close()
