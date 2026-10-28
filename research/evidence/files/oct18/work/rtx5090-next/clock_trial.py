import json
from pathlib import Path
import struct
import subprocess
import time
from clock_domains_next import Clocks

c=Clocks(); saved=c.control(); index,kind=c.domains[2]
assert kind==0x10
off=0x3c+index*0x3c
assert struct.unpack_from('<i',saved,off+12)[0]==0
assert struct.unpack_from('<4i',saved,off+16)==(0,0,0,0)
root=Path('/root/tensor-unlock/next-clock-trial');root.mkdir(exist_ok=True)
(root/'control-before.bin').write_bytes(saved)
try:
    # Verify an unchanged full-group submission before changing any field.
    c.call(0x2080d01c,saved)
    assert c.control()==saved
    for label,mhz in [('baseline',0),('xbar150',150),('restored',0),('xbar150_repeat',150),('restored_repeat',0)]:
        modified=bytearray(saved)
        modified[off+8]=0
        struct.pack_into('<i',modified,off+12,mhz*1000)
        c.call(0x2080d01c,modified)
        assert c.control()==modified
        samples=[]
        with (root/(label+'.jsonl')).open('w') as output:
            for repeat in range(2):
                p=subprocess.Popen(['/root/tensor-unlock/path_probe_next'],stdout=output)
                deadline=time.monotonic()+45
                while p.poll() is None:
                    if time.monotonic()>deadline:
                        p.kill();p.wait();raise RuntimeError('benchmark timeout')
                    samples.append({'time':time.time(),'khz':c.measure()})
                    time.sleep(.10)
                assert p.returncode==0,p.returncode
        (root/(label+'-clocks.json')).write_text(json.dumps(samples))
        print(label,(root/(label+'.jsonl')).read_text(),flush=True)
finally:
    c.call(0x2080d01c,saved)
    assert c.control()==saved
    print('Original clock controls restored exactly.',flush=True)
    c.close()
