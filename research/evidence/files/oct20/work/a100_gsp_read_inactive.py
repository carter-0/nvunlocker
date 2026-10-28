"""Compare read-only host BAR0 and GSP RM register reads for site 4 FBPAs."""
import ctypes as C
import json
import mmap
import os
import struct

from a100_rm import BDF, Session
from read_dmem import Op, Params

addresses = [
    0x820D38,  # effective FBP disable mask
    0x900204,  # active FBPA0 CFG1 baseline
    0x930204, 0x934204,  # disabled FBP6: FBPA12/13
    0x958204, 0x95C204,  # disabled FBP11: FBPA22/23
    0x128170, 0x12B170,  # active FBP0 and disabled FBP6 ring station
    0x12D170, 0x12D970,  # active FBP10 and disabled FBP11 ring station
]

session = Session()
try:
    fd = os.open(f"/sys/bus/pci/devices/{BDF}/resource0", os.O_RDONLY | os.O_SYNC)
    try:
        with mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                       prot=mmap.PROT_READ) as bar:
            host = [struct.unpack_from("<I", bar, address)[0]
                    for address in addresses]
    finally:
        os.close(fd)

    operations = (Op * len(addresses))()
    for operation, address in zip(operations, addresses):
        operation.offset = address
        operation.op = 0  # read only
    status = session.control(0x20800122, Params(
        count=len(operations), ops=C.addressof(operations)))
    print(json.dumps({
        "rm_status": f"0x{status:08x}",
        "registers": [
            {"address": f"0x{address:08x}",
             "host_bar0": f"0x{host_value:08x}",
             "gsp_status": f"0x{operation.status:02x}",
             "gsp_value": f"0x{operation.lo:08x}"}
            for address, host_value, operation
            in zip(addresses, host, operations)
        ],
    }, indent=2))
finally:
    session.close()
