#!/usr/bin/env python3
from pathlib import Path
import subprocess
import os

root=Path('/sys/kernel/tracing')
module=Path('/tmp/l40-frontier/legacy/extracted-complete/kernel/nvidia.ko')
symbols={}
for line in subprocess.check_output(['nm',str(module)],text=True).splitlines():
 parts=line.split()
 if len(parts)==3:
  symbols[parts[2]]=int(parts[0],16)
base=int(Path('/sys/module/nvidia/sections/.text').read_text(),16)
entry=base+symbols['_nv057428rm']
specs=[('l40clk_entry',f'p:l40clk_entry {entry:#x}'),
 ('l40clk_tail',f'p:l40clk_tail {entry+0x71:#x} fn=%ax group=%si params=%dx')]
instance=root/'instances/l40clock'
instance.mkdir(exist_ok=True)
registered=[]
def append_event(spec):
 fd=os.open(root/'kprobe_events',os.O_WRONLY|os.O_APPEND)
 try:os.write(fd,(spec+'\n').encode())
 finally:os.close(fd)
try:
 for name,spec in specs:
  append_event(spec)
  registered.append(name)
  (instance/f'events/kprobes/{name}/enable').write_text('1')
 (instance/'trace').write_text('')
 (instance/'tracing_on').write_text('1')
 subprocess.run(['python3','/tmp/l40-frontier/try_offset.py'],check=True)
 (instance/'tracing_on').write_text('0')
 output=(instance/'trace').read_text()
 Path('/tmp/l40-frontier/clock-kprobe.log').write_text(output)
 print(output)
finally:
 (instance/'tracing_on').write_text('0')
 for name in registered:
  (instance/f'events/kprobes/{name}/enable').write_text('0')
  append_event('-:'+name)
