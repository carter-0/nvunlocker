"""Reset this isolated A100 after a PMU halt, then restore driver services."""
import argparse,subprocess
from pathlib import Path
from a100_rm import GPU_UUID,BDF
assert Path('/sys/bus/pci/devices',BDF,'device').read_text().strip()=='0x20b2'
ap=argparse.ArgumentParser();ap.add_argument('--reload',action='store_true');args=ap.parse_args()
identity=Path('/proc/driver/nvidia/gpus',BDF,'information').read_text()
assert GPU_UUID in identity,identity
removed=[]
subprocess.run(['systemctl','stop','nvidia-persistenced'],check=True,timeout=15)
try:
    for name in ['nvidia_drm','nvidia_modeset','nvidia_uvm']:
        r=subprocess.run(['modprobe','-r',name],capture_output=True,text=True,timeout=20)
        print('remove',name,r.returncode,r.stderr,flush=True)
        if r.returncode==0:removed.append(name)
    if args.reload:
        subprocess.run(['modprobe','-r','nvidia'],check=True,timeout=30)
        print('core_driver_unloaded',flush=True)
        try:
            Path('/sys/bus/pci/devices',BDF,'reset').write_text('1\n')
            print('pci_function_reset',flush=True)
        finally:
            subprocess.run(['modprobe','nvidia'],check=True,timeout=30)
            print('core_driver_loaded',flush=True)
    else:
        r=subprocess.run(['timeout','30s','nvidia-smi','--gpu-reset','-i','0'],text=True,capture_output=True,timeout=35)
        print('reset',r.returncode,r.stdout,r.stderr,flush=True)
        assert r.returncode==0
finally:
    for name in reversed(removed):
        r=subprocess.run(['modprobe',name],capture_output=True,text=True,timeout=20)
        print('restore',name,r.returncode,r.stderr,flush=True)
    subprocess.run(['systemctl','start','nvidia-persistenced'],check=True,timeout=20)
