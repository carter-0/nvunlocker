"""Application-scoped experimental L2 retention on the pinned RTX 5090 VM.

Run access.sh enable before starting CUDA. In the application, first request
the normal 60 MiB CUDA persisting-cache limit and configure its access-policy
window. Enter Retention(14) around the workload; leave before destroying CUDA.
No PMU helper or patched driver is needed during the workload.
"""
import ctypes as C
import mmap
import os
from pathlib import Path

UUID='GPU-66ef9c9e-c50e-844b-3c0b-70e9764329ea'
BDF='0000:00:07.0'
REG=0x17e2ac
BASELINE=0x040a0305

class Retention:
    def __init__(self,ways=14):
        if ways not in (12,14,15):raise ValueError('Supported experimental way counts: 12, 14, 15; 16 stalled the GPU')
        self.ways=ways;self.target=(BASELINE&~0x1f0000)|(ways<<16)
        self.fd=None;self.mm=None;self.restored=None
    def read(self,address):return C.c_uint32.from_buffer(self.mm,address).value
    def values(self):return [self.read(0x1402ac+i*0x2000) for i in range(16)]
    def write(self,value):
        if value not in (BASELINE,self.target):raise ValueError(hex(value))
        C.c_uint32.from_buffer(self.mm,REG).value=value
        if self.read(REG)!=value or self.values()!=[value]*16:
            raise RuntimeError('L2 quota write did not reach every controller')
    def active(self):return self.mm is not None and self.values()==[self.target]*16
    def __enter__(self):
        if os.geteuid()!=0:raise PermissionError('Host MMIO access requires root')
        if UUID not in Path('/proc/driver/nvidia/gpus/'+BDF+'/information').read_text():
            raise RuntimeError('This experimental control is pinned to the tested GPU')
        self.fd=os.open('/sys/bus/pci/devices/'+BDF+'/resource0',os.O_RDWR|os.O_SYNC)
        try:
            self.mm=mmap.mmap(self.fd,0x180000,prot=mmap.PROT_READ|mmap.PROT_WRITE)
            if [self.read(0x140390+i*0x2000) for i in range(16)]!=[0xffffffdf]*16:
                raise RuntimeError('Run access.sh enable before starting the application')
            if self.values()!=[BASELINE]*16:
                raise RuntimeError('Expected the tested 60 MiB CUDA quota; configure it before entering Retention')
            try:self.write(self.target)
            except BaseException:
                self.write(BASELINE)
                raise
            return self
        except BaseException:
            self.close();raise
    def __exit__(self,*exc):
        try:
            # A later CUDA quota request may replace the register. Do not overwrite
            # a new driver-owned configuration with this context's stale preimage.
            if self.active():self.write(BASELINE);self.restored=True
            else:self.restored=self.values()==[BASELINE]*16
        finally:self.close()
        return False
    def close(self):
        if self.mm is not None:self.mm.close();self.mm=None
        if self.fd is not None:os.close(self.fd);self.fd=None
