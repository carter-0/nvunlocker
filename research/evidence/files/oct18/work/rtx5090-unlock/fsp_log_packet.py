import os, sys
from pathlib import Path

root = Path('/root/tensor-unlock')
sys.path[:0] = [str(root), str(root / 'gpu-admin-tools')]
import gb202_prc_readonly as base
from gpu.error import GpuError, GpuPollTimeout
from gpu.fsp_mnoc_rpc import FspMnocRpc
from gpu.fsp_mctp import MctpHeader, MctpVdmIanaReqHeader, VendorDefinedIanaCommand

port = int(sys.argv[1]) if len(sys.argv) > 1 else 1
rx = 0x8f1f84 + port * 12
base.ALLOWED_MMIO_WRITES = frozenset((rx, rx + 4))
bar = base.SysfsBar(Path('/sys/bus/pci/devices/0000:00:07.0'), 0)
device = base.ProbeDevice('0000:00:07.0', bar, GpuError, GpuPollTimeout)
transport = FspMnocRpc(device, port)

def state():
    return {hex(a): hex(bar.read32(a)) for a in (0x8f1f04, 0x8f1f84, 0x8f1f10, 0x8f1f90)}

try:
    header = MctpVdmIanaReqHeader()
    header.instanceId = 1
    header.set_commandCode(VendorDefinedIanaCommand.DownloadLog)
    header.set_messageVersion(1)
    packet = bytearray(16)
    packet[:4] = MctpHeader().to_bytes()
    packet[4:13] = header.to_bytes()
    packet[13] = 0xff
    words = [int.from_bytes(packet[i:i+4], 'little') for i in range(0, 16, 4)]
    print('before', state(), 'packet', [hex(x) for x in words], flush=True)
    transport.send_data(words, receive_ready_timeout=2)
    print('sent', state(), flush=True)
    reply = transport.receive_data(timeout=2)
    print('reply', [hex(x) for x in reply], flush=True)
except Exception as exc:
    print(type(exc).__name__, str(exc), flush=True)
finally:
    print('after', state(), flush=True)
    bar.close()
