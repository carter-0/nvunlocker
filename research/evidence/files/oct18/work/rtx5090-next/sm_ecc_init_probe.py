"""Read ECC hardware, cached firmware, and public API state; never set it."""
import ctypes as C
import json
import struct
import argparse
import mmap
import os
from types import SimpleNamespace
from pmu_fb_read import heap_query
from read_gsp_regops import q

ap = argparse.ArgumentParser()
ap.add_argument('--sm-init', action='store_true')
args = ap.parse_args()

class ReadSession:
    """Read-only probe client permitting exactly the named initialization trial."""
    def __init__(self):
        q.verify_identity(SimpleNamespace(bdf='0000:00:07.0',
            uuid='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea',
            driver='580.95.05', memory_mib=32607))
        params = open('/proc/driver/nvidia/params').read().splitlines()
        expected = 'RegistryDwords: "RMEnableSMECC=1"' if args.sm_init else 'RegistryDwords: ""'
        assert expected in params and 'RegistryDwordsPerDevice: ""' in params
        print(json.dumps({'expected_driver_parameter': expected}), flush=True)
        self.fd = os.open('/dev/nvidiactl', os.O_RDWR | os.O_CLOEXEC)
        self.root = q.rm_alloc(self.fd, 0, 0, q.NV01_ROOT_CLIENT, None)
        self.devfd = os.open('/dev/nvidia0', os.O_RDWR | os.O_CLOEXEC)
        q.ioctl_struct(self.devfd, q.NV_ESC_REGISTER_FD, C.c_int(self.fd))
        allocation = q.NV0080_ALLOC_PARAMETERS(deviceId=0, hClientShare=self.root,
            vaMode=q.NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES)
        self.dev = q.rm_alloc(self.fd, self.root, self.root, q.NV01_DEVICE_0, allocation)
        self.sub = q.rm_alloc(self.fd, self.root, self.dev, q.NV20_SUBDEVICE_0,
                             q.NV2080_ALLOC_PARAMETERS(subDeviceId=0))
        self.barfd = os.open('/sys/bus/pci/devices/0000:00:07.0/resource0', os.O_RDONLY | os.O_SYNC)
        self.bar = mmap.mmap(self.barfd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ)
        self.s = self
    def read_reg(self, address):
        return struct.unpack_from('<I', self.bar, address)[0]
    def close(self):
        self.bar.close()
        os.close(self.barfd)
        q.rm_free(self.fd, self.root, self.dev, self.sub)
        q.rm_free(self.fd, self.root, self.root, self.dev)
        q.rm_free(self.fd, self.root, 0, self.root)
        os.close(self.devfd)
        os.close(self.fd)

p = ReadSession()
lib=C.CDLL('/root/tensor-unlock/libsm_read_pulse_next.so')
lib.start_pulse.restype=C.c_int
lib.stop_pulse.restype=C.c_int
started=False
def query(cmd, size, payload=None):
    buf = (C.c_ubyte * size)()
    if payload:
        C.memmove(buf, payload, len(payload))
    request = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=p.s.sub,
        cmd=cmd, params=C.addressof(buf), paramsSize=size)
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, request)
    return request.status, bytes(buf)

try:
    heap_query(p)
    assert p.read_reg(0x82380c)==0x888888
    assert lib.start_pulse()==0
    started=True
    assert p.read_reg(0x504330)==0xa04a0460
    print(json.dumps({'loaded_sm_registers':{hex(a):hex(p.read_reg(a)) for a in (0x504354,0x504358,0x50435c,0x504360,0x504384,0x504388,0x50438c,0x504390)}}),flush=True)
    print(json.dumps({'registers': {hex(a): hex(p.read_reg(a)) for a in
          (0x823808, 0x82380c, 0x823810, 0x823814, 0x82381c, 0x823820,
           0x409658, 0x409660, 0x9a0470, 0x9a0474, 0x9a050c)}}), flush=True)
    status, data = query(0x20800133, 8)
    print(json.dumps({'ecc_stored_configuration_status': status,
                      'current_default': struct.unpack('<II', data)}), flush=True)
    status, data = query(0x2080012f, 0x5b8)
    units = []
    for i in range(36):
        entry = data[i*40:(i+1)*40]
        if any(entry):
            units.append({'unit': i, 'enabled': entry[0], 'scrub_complete': entry[1],
                          'supported': entry[2],
                          'counts': struct.unpack_from('<QQQQ', entry, 8)})
    print(json.dumps({'ecc_units_status': status, 'units': units,
                      'fatal_poison': data[1440], 'uncorrectable_gr': data[1441]}), flush=True)
    payload = struct.pack('<IIIII', 2, 0x2d, 0, 0x35, 0)
    status, data = query(0x20801303, 0x404, payload)
    print(json.dumps({'fb_info_status': status,
                      'fbpa_ecc_enabled': struct.unpack_from('<I', data, 8)[0],
                      'ecc_status_size': struct.unpack_from('<I', data, 16)[0]}), flush=True)
finally:
    if started:
        status=lib.stop_pulse()
        print(json.dumps({'pulse_status':status}),flush=True)
        assert status==0
    p.close()

cu = C.CDLL('libcuda.so.1')
init = cu.cuInit(0)
attr = C.c_int()
status = cu.cuDeviceGetAttribute(C.byref(attr), 32, 0) if init == 0 else init
print(json.dumps({'cuda_ecc_attribute_status': status, 'cuda_ecc_enabled': attr.value}), flush=True)
