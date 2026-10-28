from __future__ import annotations

import ctypes

import fcntl

NV_IOCTL_MAGIC = ord("F")

NV_IOCTL_BASE = 200

NV_ESC_REGISTER_FD = NV_IOCTL_BASE + 1

NV_ESC_RM_FREE = 0x29

NV_ESC_RM_CONTROL = 0x2A

NV_ESC_RM_ALLOC = 0x2B

NV01_ROOT_CLIENT = 0x00000041

NV01_DEVICE_0 = 0x00000080

NV20_SUBDEVICE_0 = 0x00002080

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
