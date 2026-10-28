"""Read-only FBIO diagnostic capabilities and physical channel masks."""

import ctypes as C
import json

from a100_rm import (
    NVOS54_PARAMETERS, NV_ESC_RM_CONTROL, Session, ioctl_struct, rm_alloc,
    rm_free,
)

NV20_SUBDEVICE_DIAG = 0x208F
GET_TRAINING_CAPS = 0x208F0A05
GET_FBPA_PAC_MASKS = 0x208F0518


class Caps(C.Structure):
    _fields_ = [("supported", C.c_uint32)]


class PacMasks(C.Structure):
    _fields_ = [("fbpas", C.c_uint8 * 64)]


session = Session()
diag = 0
try:
    diag = rm_alloc(session.fd, session.root, session.sub,
                    NV20_SUBDEVICE_DIAG, None)
    result = {}
    for name, command, params in (
        ("fbio_training_caps", GET_TRAINING_CAPS, Caps()),
        ("fbpa_pac_masks", GET_FBPA_PAC_MASKS, PacMasks()),
    ):
        request = NVOS54_PARAMETERS(
            hClient=session.root, hObject=diag, cmd=command,
            params=C.addressof(params), paramsSize=C.sizeof(params),
        )
        ioctl_struct(session.fd, NV_ESC_RM_CONTROL, request)
        entry = {"status": f"0x{request.status:08x}"}
        if request.status == 0:
            entry["value"] = (params.supported if name == "fbio_training_caps"
                              else list(params.fbpas[:24]))
        result[name] = entry
    print(json.dumps(result, indent=2))
finally:
    if diag:
        rm_free(session.fd, session.root, session.sub, diag)
    session.close()
