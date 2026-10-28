#!/usr/bin/env python3
"""Read and validate effective NVIDIA SM issue-rate modifiers."""

from __future__ import annotations

import argparse
import ctypes
import fcntl
import json
import os
import platform
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path


NV_IOCTL_MAGIC = ord("F")
NV_IOCTL_BASE = 200
NV_ESC_REGISTER_FD = NV_IOCTL_BASE + 1
NV_ESC_RM_FREE = 0x29
NV_ESC_RM_CONTROL = 0x2A
NV_ESC_RM_ALLOC = 0x2B
NV01_ROOT_CLIENT = 0x00000041
NV01_DEVICE_0 = 0x00000080
NV20_SUBDEVICE_0 = 0x00002080
NV2080_CTRL_CMD_GR_GET_SM_ISSUE_RATE_MODIFIER = 0x20801230
NV_DEVICE_ALLOCATION_VAMODE_OPTIONAL_MULTIPLE_VASPACES = 0
RATE_LABELS = {
    0: "full",
    1: "1/2",
    2: "1/4",
    3: "1/8",
    4: "1/16",
    5: "1/32",
    6: "1/64",
}


class NVOS21_PARAMETERS(ctypes.Structure):
    _fields_ = [
        ("hRoot", ctypes.c_uint32),
        ("hObjectParent", ctypes.c_uint32),
        ("hObjectNew", ctypes.c_uint32),
        ("hClass", ctypes.c_uint32),
        ("pAllocParms", ctypes.c_void_p),
        ("paramsSize", ctypes.c_uint32),
        ("status", ctypes.c_uint32),
    ]


class NVOS54_PARAMETERS(ctypes.Structure):
    _fields_ = [
        ("hClient", ctypes.c_uint32),
        ("hObject", ctypes.c_uint32),
        ("cmd", ctypes.c_uint32),
        ("flags", ctypes.c_uint32),
        ("params", ctypes.c_void_p),
        ("paramsSize", ctypes.c_uint32),
        ("status", ctypes.c_uint32),
    ]


class NVOS00_PARAMETERS(ctypes.Structure):
    _fields_ = [
        ("hRoot", ctypes.c_uint32),
        ("hObjectParent", ctypes.c_uint32),
        ("hObjectOld", ctypes.c_uint32),
        ("status", ctypes.c_uint32),
    ]


class NV0080_ALLOC_PARAMETERS(ctypes.Structure):
    _fields_ = [
        ("deviceId", ctypes.c_uint32),
        ("hClientShare", ctypes.c_uint32),
        ("hTargetClient", ctypes.c_uint32),
        ("hTargetDevice", ctypes.c_uint32),
        ("flags", ctypes.c_uint32),
        ("vaSpaceSize", ctypes.c_uint64),
        ("vaStartInternal", ctypes.c_uint64),
        ("vaLimitInternal", ctypes.c_uint64),
        ("vaMode", ctypes.c_uint32),
    ]


class NV2080_ALLOC_PARAMETERS(ctypes.Structure):
    _fields_ = [("subDeviceId", ctypes.c_uint32)]


class NV2080_CTRL_GR_ROUTE_INFO(ctypes.Structure):
    _fields_ = [("flags", ctypes.c_uint32), ("route", ctypes.c_uint64)]


class NV2080_CTRL_GR_GET_SM_ISSUE_RATE_MODIFIER_PARAMS(ctypes.Structure):
    _fields_ = [
        ("grRouteInfo", NV2080_CTRL_GR_ROUTE_INFO),
        ("imla0", ctypes.c_uint8),
        ("fmla16", ctypes.c_uint8),
        ("dp", ctypes.c_uint8),
        ("fmla32", ctypes.c_uint8),
        ("ffma", ctypes.c_uint8),
        ("imla1", ctypes.c_uint8),
        ("imla2", ctypes.c_uint8),
        ("imla3", ctypes.c_uint8),
        ("imla4", ctypes.c_uint8),
    ]


def ioctl_iowr(number: int, size: int) -> int:
    if not 0 < size < (1 << 14):
        raise ValueError(f"invalid ioctl size: {size}")
    return (3 << 30) | (size << 16) | (NV_IOCTL_MAGIC << 8) | number


def ioctl_struct(fd: int, number: int, value: ctypes.Structure) -> None:
    size = ctypes.sizeof(value)
    buffer = bytearray(ctypes.string_at(ctypes.addressof(value), size))
    fcntl.ioctl(fd, ioctl_iowr(number, size), buffer, True)
    ctypes.memmove(ctypes.addressof(value), bytes(buffer), size)


def rm_alloc(
    fd: int,
    root: int,
    parent: int,
    class_id: int,
    params: ctypes.Structure | None,
) -> int:
    request = NVOS21_PARAMETERS(
        hRoot=root,
        hObjectParent=parent,
        hObjectNew=0,
        hClass=class_id,
        pAllocParms=ctypes.addressof(params) if params is not None else None,
        paramsSize=ctypes.sizeof(params) if params is not None else 0,
        status=0,
    )
    ioctl_struct(fd, NV_ESC_RM_ALLOC, request)
    if request.status or not request.hObjectNew:
        raise RuntimeError(
            f"RM_ALLOC class=0x{class_id:08x} failed: 0x{request.status:08x}"
        )
    return request.hObjectNew


def rm_control(
    fd: int,
    root: int,
    obj: int,
    command: int,
    params: ctypes.Structure,
) -> None:
    request = NVOS54_PARAMETERS(
        hClient=root,
        hObject=obj,
        cmd=command,
        flags=0,
        params=ctypes.addressof(params),
        paramsSize=ctypes.sizeof(params),
        status=0,
    )
    ioctl_struct(fd, NV_ESC_RM_CONTROL, request)
    if request.status:
        raise RuntimeError(
            f"RM_CONTROL cmd=0x{command:08x} failed: 0x{request.status:08x}"
        )


def rm_free(fd: int, root: int, parent: int, obj: int) -> str:
    request = NVOS00_PARAMETERS(
        hRoot=root,
        hObjectParent=parent,
        hObjectOld=obj,
        status=0,
    )
    ioctl_struct(fd, NV_ESC_RM_FREE, request)
    return f"0x{request.status:08x}"


def command_output(command: list[str]) -> str:
    return subprocess.run(
        command,
        check=True,
        capture_output=True,
        text=True,
        timeout=15,
    ).stdout.strip()


BDF = "0000:01:00.0"
GPU_UUID = "GPU-b2be6ae3-e608-e1af-8db3-67c432c7b4da"

class Session:
    def __init__(self):
        self.fd=self.devfd=None
        self.root=self.dev=self.sub=0
        path=Path('/sys/bus/pci/devices')/BDF
        assert (path/'vendor').read_text().strip()=='0x10de'
        assert (path/'device').read_text().strip()=='0x20b2'
        rows=command_output(['nvidia-smi','--query-gpu=uuid,driver_version','--format=csv,noheader,nounits']).splitlines()
        assert rows==[GPU_UUID+', 580.126.09'],rows
        self.fd=os.open('/dev/nvidiactl',os.O_RDWR|os.O_CLOEXEC)
        self.root=rm_alloc(self.fd,0,0,NV01_ROOT_CLIENT,None)
        self.devfd=os.open('/dev/nvidia0',os.O_RDWR|os.O_CLOEXEC)
        ioctl_struct(self.devfd,NV_ESC_REGISTER_FD,ctypes.c_int(self.fd))
        self.dev=rm_alloc(self.fd,self.root,self.root,NV01_DEVICE_0,
            NV0080_ALLOC_PARAMETERS(deviceId=0,hClientShare=self.root))
        self.sub=rm_alloc(self.fd,self.root,self.dev,NV20_SUBDEVICE_0,NV2080_ALLOC_PARAMETERS())
    def control(self,command,params):
        assert command in (0x20801301,0x20801346,0x20803101,0x20803118,0x20803126,0x20800122,0x2080a0c0,0x2080a0c2,0x2080e0c3,0x20800513,0x20808513),hex(command)
        request=NVOS54_PARAMETERS(hClient=self.root,hObject=self.sub,cmd=command,
            params=ctypes.addressof(params),paramsSize=ctypes.sizeof(params))
        ioctl_struct(self.fd,NV_ESC_RM_CONTROL,request)
        return request.status
    def close(self):
        if self.sub:rm_free(self.fd,self.root,self.dev,self.sub)
        if self.dev:rm_free(self.fd,self.root,self.root,self.dev)
        if self.root:rm_free(self.fd,self.root,0,self.root)
        if self.devfd is not None:os.close(self.devfd)
        if self.fd is not None:os.close(self.fd)
