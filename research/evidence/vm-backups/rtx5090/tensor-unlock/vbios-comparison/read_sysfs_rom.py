#!/usr/bin/env python3
import hashlib,json,pathlib,time
rom=pathlib.Path('/sys/bus/pci/devices/0000:00:07.0/rom')
out=pathlib.Path('/root/tensor-unlock/vbios-comparison/stock5090-sysfs.rom')
report={'method':'Linux PCI sysfs expansion ROM read; temporarily enable decoding only; no firmware programming','rom':str(rom),'out':str(out),'utc':time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())}
try:
    rom.write_bytes(b'1')
    b=rom.read_bytes()
    out.write_bytes(b)
    report.update(size=len(b),sha256=hashlib.sha256(b).hexdigest(),prefix=b[:32].hex())
except Exception as e:
    report['error']=repr(e)
finally:
    try:rom.write_bytes(b'0');report['decode_disabled']=True
    except Exception as e:report['disable_error']=repr(e)
print(json.dumps(report,indent=2))
