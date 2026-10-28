"""Bounded research client for exactly RMEnableSMECC=1 on the authorized GPU."""
import ctypes as C
import json
import mmap
import os
import struct
from types import SimpleNamespace
from read_gsp_regops import q

class SmInitPmuAccess:
    """Read-only probe client permitting exactly the named initialization trial."""
    def __init__(self):
        q.verify_identity(SimpleNamespace(bdf='0000:00:07.0',
            uuid='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea',
            driver='580.95.05', memory_mib=32607))
        params = open('/proc/driver/nvidia/params').read().splitlines()
        expected = 'RegistryDwords: "RMEnableSMECC=1"'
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

