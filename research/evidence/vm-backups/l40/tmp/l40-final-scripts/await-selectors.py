#!/usr/bin/env python3
"""Wait for the preconfigured Tensor selectors to settle; never write them."""
import json
import mmap
import os
import struct
import time

fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDONLY | os.O_SYNC)
try:
    with mmap.mmap(fd, 0x824000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ) as bar:
        start = time.monotonic()
        previous = None
        for _ in range(61):
            values = tuple(struct.unpack_from('<I', bar, address)[0]
                           for address in (0x82381c, 0x823820))
            if values != previous:
                print(json.dumps({'wait_seconds': round(time.monotonic() - start, 3),
                                  'selectors': [hex(value) for value in values]}), flush=True)
                previous = values
            if values == (0x88888888, 8):
                break
            time.sleep(0.5)
        else:
            raise SystemExit('Full-rate Tensor selectors did not settle within 30 seconds')
finally:
    os.close(fd)
