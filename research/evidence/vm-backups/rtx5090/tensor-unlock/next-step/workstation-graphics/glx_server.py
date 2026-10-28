"""Manage only this experiment's temporary headless Xorg server on :99."""
import json
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

root=Path('/root/tensor-unlock/next-glx')
root.mkdir(exist_ok=True)
state=root/'server.json'
config=root/'xorg.conf'
socket=Path('/tmp/.X11-unix/X99')
def process(pid):
    try:
        stat=Path(f'/proc/{pid}/stat').read_text().split()
        return stat[21],stat[2],Path(f'/proc/{pid}/cmdline').read_bytes().split(b'\0')
    except FileNotFoundError:return None
mode=sys.argv[1]
if mode=='start':
    assert not state.exists(),'Experiment already has a server record'
    assert not socket.exists(),':99 is already occupied'
    config.write_text('''Section "ServerFlags"
 Option "AutoAddDevices" "False"
 Option "AutoAddGPU" "False"
 Option "DontVTSwitch" "True"
EndSection
Section "Device"
 Identifier "gpu"
 Driver "nvidia"
 BusID "PCI:0:7:0"
 Option "AllowEmptyInitialConfiguration" "True"
 Option "UseDisplayDevice" "None"
EndSection
Section "Screen"
 Identifier "screen"
 Device "gpu"
 DefaultDepth 24
 SubSection "Display"
  Depth 24
  Virtual 128 128
 EndSubSection
EndSection
''')
    argv=['/usr/lib/xorg/Xorg',':99','-config',str(config),'-modulepath',
          '/usr/lib/x86_64-linux-gnu/nvidia/xorg,/usr/lib/xorg/modules',
          '-logfile',str(root/'Xorg.log'),'-noreset','-nolisten','tcp','-novtswitch','-sharevts','-ac']
    with (root/'launcher.log').open('w') as log:
        p=subprocess.Popen(argv,stdin=subprocess.DEVNULL,stdout=log,stderr=subprocess.STDOUT,start_new_session=True)
    info=process(p.pid);assert info
    state.write_text(json.dumps({'pid':p.pid,'starttime':info[0]}))
    for _ in range(100):
        if p.poll() is not None:
            state.unlink();raise RuntimeError(('Xorg exited',p.returncode,(root/'launcher.log').read_text()[-3000:]))
        if socket.exists():print(json.dumps({'pid':p.pid,'display':':99','ready':True}));break
        time.sleep(.1)
    else:raise RuntimeError('Xorg readiness timeout; server record retained')
elif mode in ('stop','status'):
    if not state.exists():print(json.dumps({'running':False}));sys.exit(0)
    saved=json.loads(state.read_text());pid=saved['pid'];info=process(pid)
    if info is None or info[1]=='Z':state.unlink();print(json.dumps({'running':False}));sys.exit(0)
    assert info[0]==saved['starttime'] and str(config).encode() in info[2], 'Server identity mismatch'
    if mode=='status':print(json.dumps({'pid':pid,'running':True}));sys.exit(0)
    os.kill(pid,signal.SIGTERM)
    for _ in range(100):
        info=process(pid)
        if info is None or info[1]=='Z':state.unlink();print(json.dumps({'pid':pid,'stopped':True}));break
        time.sleep(.1)
    else:raise RuntimeError('Xorg did not stop; server record retained')
else:raise ValueError(mode)
