"""Read the native VFE controls and submit exactly the returned values unchanged."""
import ctypes as C,json
from pathlib import Path
from pmu_legacy import Pmu,CMD
p=Pmu(queue=1)
try:
    params=(C.c_uint8*0x6c)()
    status=p.s.control(0x2080a0c2,params);assert status==0
    original=bytes(params)
    assert original==b'\x01'+bytes(0x6b),original.hex()
    heads=p.heads();print('native_control',original.hex(),'heads',heads,flush=True)
    status=p.s.control(0x2080e0c3,params)
    after=p.heads()
    print(json.dumps({'set_unchanged_status':hex(status),'heads_before':heads,'heads_after':after}),flush=True)
    data=p.fb(CMD,0x8400)
    Path('native-vfe-echo-queues.bin').write_bytes(data)
    for i in range(16):
        packet=data[i*0x800:(i+1)*0x800]
        if packet[8]==0x13:print('perf_packet',i,packet[:64].hex(),flush=True)
    assert status==0
    print('heap_after',p.native_heap(),flush=True)
finally:p.close()
