from pathlib import Path
import subprocess
p=Path('/tmp/l40-unlock/open-gpu-kernel-modules-580.126.09')
subprocess.run(['patch','-p1','-i','/tmp/l40-unlock/ad102-plm-only-580.159.03.patch'],cwd=p,check=True)
f=p/'src/nvidia/src/kernel/gpu/gsp/kernel_gsp.c'
s=f.read_text().replace('0x2684U','0x26B5U').replace('0x13B3196EU','0x169D10DEU')
f.write_text(s)
print('Adapted physical identity gate to NVIDIA L40 10de:26b5/10de:169d')
