"""Read only the stock GSP's VBIOS memory boot training flags."""

import ctypes as C
import json

from a100_rm import NVOS54_PARAMETERS, NV_ESC_RM_CONTROL, Session, ioctl_struct

COMMAND = 0x20801359
NAMES = (
    "collect_schmoo_data",
    "write_hybrid_vref",
    "write_hybrid_non_vref",
    "read_hybrid_vref",
    "read_hybrid_non_vref",
    "skip_boot_training",
)

session = Session()
try:
    params = (C.c_uint8 * 6)()
    request = NVOS54_PARAMETERS(
        hClient=session.root,
        hObject=session.sub,
        cmd=COMMAND,
        flags=0,
        params=C.addressof(params),
        paramsSize=C.sizeof(params),
    )
    ioctl_struct(session.fd, NV_ESC_RM_CONTROL, request)
    print(json.dumps({
        "command": f"0x{COMMAND:08x}",
        "status": f"0x{request.status:08x}",
        "flags": dict(zip(NAMES, map(int, params))),
    }, indent=2), flush=True)
finally:
    session.close()
