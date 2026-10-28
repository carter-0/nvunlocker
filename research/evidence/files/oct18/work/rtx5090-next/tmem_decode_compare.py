"""Offline: compare decoding of compiler-produced SM100 code, never load it."""
from pathlib import Path
import struct
import subprocess
root=Path('/root/tensor-unlock')
data=(root/'tmem-sm100a-sample.cubin').read_bytes()
shoff=struct.unpack_from('<Q',data,40)[0]
size,count,string_index=struct.unpack_from('<HHH',data,58)
assert size==64
sections=[struct.unpack_from('<IIQQQQIIQQ',data,shoff+i*64) for i in range(count)]
strings=data[sections[string_index][4]:sections[string_index][4]+sections[string_index][5]]
for section in sections:
    name=strings[section[0]:].split(b'\0',1)[0].decode()
    if not name.startswith('.text.tmem_'):continue
    raw=root/(name[6:]+'.raw')
    raw.write_bytes(data[section[4]:section[4]+section[5]])
    for arch in ('SM100a','SM120a'):
        result=subprocess.run(['/usr/local/cuda/bin/nvdisasm','-b',arch,str(raw)],capture_output=True,text=True)
        dest=root/(name[6:]+'-'+arch+'.sass')
        dest.write_text(result.stdout+result.stderr)
        print(name,arch,'exit',result.returncode)
        for line in (result.stdout+result.stderr).splitlines():
            if any(x in line for x in ('UTCATOMSWS','UVIRTCOUNT','UTM','LDT','STT','INVALID','error','unrecognized')):
                print(line)
