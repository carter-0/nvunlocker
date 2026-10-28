"""Read-only GSP framebuffer floorsweep inventory on the pinned second A100."""

import ctypes as C
import json
import struct

from a100_rm import Session


class Query(C.Structure):
    _fields_ = [
        ("query_type", C.c_uint16),
        ("reserved", C.c_uint8 * 2),
        ("status", C.c_uint32),
        ("data", C.c_uint8 * 24),
    ]


class Params(C.Structure):
    _fields_ = [
        ("num_queries", C.c_uint16),
        ("reserved", C.c_uint8 * 6),
        ("queries", Query * 120),
    ]


assert C.sizeof(Query) == 32
assert C.sizeof(Params) == 3848


def get_one(session, query_type, index):
    params = Params(num_queries=1)
    params.queries[0].query_type = query_type
    struct.pack_into("<I", params.queries[0].data, 0, index)
    rm_status = session.control(0x20801346, params)
    query = params.queries[0]
    return {
        "type": query_type,
        "index": index,
        "rm_status": f"0x{rm_status:08x}",
        "query_status": f"0x{query.status:08x}",
        "data": bytes(query.data).hex(),
    }


session = Session()
try:
    results = {
        "fbp_mask": get_one(session, 1, 0xFFFFFFFF),
        "fbpa_masks": [get_one(session, 4, index) for index in range(12)],
        "logical_maps": [get_one(session, 12, index) for index in range(12)],
    }
    print(json.dumps(results, indent=2), flush=True)
finally:
    session.close()
