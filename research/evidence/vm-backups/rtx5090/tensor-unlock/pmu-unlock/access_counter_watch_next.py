"""Read the documented GB202 PF access-counter state during our workload."""
import json
import subprocess
from pmu_transport import PmuAccess

p = PmuAccess()
child = None
try:
    child = subprocess.Popen(['/root/tensor-unlock/access_migration_probe_next'],
        stdout=subprocess.PIPE, text=True, bufsize=1)
    for line in child.stdout:
        print(line.strip(), flush=True)
        values = {hex(a): hex(p.read_reg(a)) for a in
            (0xb83100, 0xb83110, 0xb83114, 0xb83118, 0xb8311c)}
        print(json.dumps({'counter_registers': values,
            'buffer_lo_enable_bit': p.read_reg(0xb83108) & 1}), flush=True)
    assert child.wait(timeout=5) == 0
finally:
    if child is not None and child.poll() is None:
        child.terminate()
        child.wait(timeout=5)
    p.close()
