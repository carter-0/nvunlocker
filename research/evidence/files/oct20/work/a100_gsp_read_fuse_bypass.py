"""Compare read-only host and GSP views of GA100 fuse-bypass candidates."""
import ctypes as C
import json
import mmap
import os
import struct

from a100_rm import BDF, Session
from read_dmem import Op, Params

addresses = [
    0x820020, 0x820024, 0x820028, 0x82002C, 0x820030, 0x820034,
    0x820040, 0x820060, 0x820080, 0x820084,
    0x820364, 0x820D38,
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
