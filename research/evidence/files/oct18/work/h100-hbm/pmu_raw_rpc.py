import ctypes as C
import mmap
import os
import struct
import sys
import time
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import read_fb, heap_query

# Validated on this boot by a native heap query and queue-pointer deltas.
CMD_BASE = 0x13daaae200
MSG_BASE = 0x13daab6200
CMD_HEAD, CMD_TAIL, MSG_HEAD, MSG_TAIL = 0x10a800, 0x10a820, 0x10a4c8, 0x10a4cc

class RawBarAccess:
    """Direct BAR reads only; avoid GSP control ioctls during an FSP experiment."""
    def __init__(self):
        self.fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0',
                          os.O_RDONLY | os.O_SYNC)
        self.bar = mmap.mmap(self.fd, 0x1000000, flags=mmap.MAP_SHARED,
                             prot=mmap.PROT_READ)
    def read_reg(self, addr):
        return struct.unpack_from('<I', self.bar, addr)[0]
    def close(self):
        self.bar.close(); os.close(self.fd)


def main():
    no_heap = '--no-heap' in sys.argv
    p = RawBarAccess() if no_heap else PmuAccess()
    if not no_heap: heap_query(p)
    # Verify our physical mapping against the just-completed native request.
    head = p.read_reg(CMD_HEAD)
    if not no_heap:
        prev = read_fb(p, CMD_BASE + ((head - 1) & 15) * 0x800, 16)
        assert prev[:3] == bytes.fromhex('000f03'), prev.hex()
    deadline = time.monotonic() + 3
    while True:
        heads = [p.read_reg(x) for x in (CMD_HEAD, CMD_TAIL, MSG_HEAD, MSG_TAIL)]
        time.sleep(0.005)
        if heads == [p.read_reg(x) for x in (CMD_HEAD, CMD_TAIL, MSG_HEAD, MSG_TAIL)] and heads[0] == heads[1] and heads[2] == heads[3]:
            break
        assert time.monotonic() < deadline, 'PMU queue did not become idle'
    ch, ct, mh, mt = heads
    assert ch == ct and mh == mt and all(0 <= x < 16 for x in heads)
    phys = CMD_BASE + ch * 0x800
    saved = read_fb(p, phys, 0x800)
    packet = bytearray(0x800)
    unit, function, flags = 0x0f, 3, 0
    if '--seq-exit' in sys.argv:
        unit, function, flags = 2, 1, 1
        struct.pack_into('<II', packet, 0x18, 0x00020016, 0)
        struct.pack_into('<II', packet, 0x718, 8, 0)
    if '--seq-ss-exit' in sys.argv:
        unit, function, flags = 2, 0, 1
        struct.pack_into('<II', packet, 0x18, 8, 0)
    if '--info8' in sys.argv:
        unit, function, flags = 0x0f, 8, 0
    if '--dump-entry0' in sys.argv:
        unit, function, flags = 0x0f, 4, 0
    if '--perf-info' in sys.argv:
        unit, function, flags = 0x13, 3, 0
    if '--info21' in sys.argv:
        unit, function, flags = 0x21, 0, 0
    if '--acr-invalid' in sys.argv:
        # Bounded unsupported-function probe for the legacy ACR unit.
        # The command body remains all zero; no bootstrap target is supplied.
        unit, function, flags = 0x0a, 0xff, 0
    if '--vfe-status' in sys.argv:
        # 580.95.05 group constructor 1694006..169406a: PERF/class19,
        # function0; generic 1735140 puts GET_STATUS=1 at byte0x11.
        unit, function, flags = 0x13, 0, 0
        packet[0x10:0x12] = bytes([0x19, 1])
    if '--vfe-set' in sys.argv:
        unit, function, flags = 0x13, 0, 0
        packet[0x10:0x12] = bytes([0x19, 0])
    packet[:5] = bytes([flags, unit, function, 63, 0x1b])
    fd = os.open('/sys/bus/pci/devices/0000:01:00.0/resource0', os.O_RDWR | os.O_SYNC)
    mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
    v = memoryview(mm).cast('I')
    old_window = v[0x10fd40//4]
    committed = False
    try:
        assert heads == [p.read_reg(x) for x in (CMD_HEAD, CMD_TAIL, MSG_HEAD, MSG_TAIL)]
        v[0x10fd40//4] = (old_window & ~0x7fffff) | (phys >> 16)
        _ = v[0x10fd40//4]
        off = (0x700000 + (phys & 0xffff)) // 4
        words = struct.unpack('<512I', packet)
        for i, word in enumerate(words):
            v[off+i] = word
        assert all(v[off+i] == word for i, word in enumerate(words)), 'FB write did not stick'
        assert heads == [p.read_reg(x) for x in (CMD_HEAD, CMD_TAIL, MSG_HEAD, MSG_TAIL)], 'queue moved before submit'
        v[0x10fd40//4] = old_window
        new_head = (ch+1) & 15
        print('submit', (unit, function), 'slot', ch, 'phys', hex(phys), 'message slot', mh, flush=True)
        v[CMD_HEAD//4] = new_head
        got = v[CMD_HEAD//4]
        committed = got == new_head
        print('head-readback', got, 'tail', v[CMD_TAIL//4], flush=True)
        if not committed:
            raise RuntimeError('command head write did not stick')
        deadline = time.monotonic() + 2
        while time.monotonic() < deadline and p.read_reg(CMD_TAIL) != new_head:
            time.sleep(0.002)
        # Consuming the command slot precedes processing. A group SET can take
        # longer than a heap query, and unsolicited events may occupy mh first.
        reply = None
        cursor = mh
        deadline = time.monotonic() + 3
        while time.monotonic() < deadline and reply is None:
            end = p.read_reg(MSG_HEAD)
            while cursor != end:
                candidate = read_fb(p, MSG_BASE + cursor*0x800, 0x800)
                cursor = (cursor+1) & 15
                if candidate[0] & 4 and candidate[1:4] == bytes([unit, function, 63]):
                    reply = candidate
                    break
            if reply is None:
                time.sleep(0.01)
        print('after-heads', [p.read_reg(x) for x in (CMD_HEAD, CMD_TAIL, MSG_HEAD, MSG_TAIL)], flush=True)
        assert reply is not None, 'no matching PMU response within 3 seconds'
        print('reply-header', reply[:32].hex(), flush=True)
        if unit == 0x0f and function == 3:
            print('heap-response', struct.unpack_from('<I', reply, 0x214)[0], struct.unpack_from('<I', reply, 0x414)[0], flush=True)
        length = struct.unpack_from('<H', reply, 6)[0]
        print('PMU-status', hex(reply[5]), 'length', length, 'body', reply[0x10:min(length,0x80)].hex(), flush=True)
        if '--output' in sys.argv:
            Path(sys.argv[sys.argv.index('--output')+1]).write_bytes(reply[:length])
        if function == 4 and unit == 0x0f:
            print('dump-name', repr(reply[0x1c:0x11c].split(b'\0')[0]), flush=True)
        assert reply[1:4] == bytes([unit, function, 63]), 'no matching PMU response'
    finally:
        if not committed and p.read_reg(CMD_HEAD) == ch and p.read_reg(CMD_TAIL) == ct:
            v[0x10fd40//4] = (old_window & ~0x7fffff) | (phys >> 16)
            _ = v[0x10fd40//4]
            off = (0x700000 + (phys & 0xffff)) // 4
            for i, word in enumerate(struct.unpack('<512I', saved)):
                v[off+i] = word
        v[0x10fd40//4] = old_window
        v.release(); mm.close(); os.close(fd)
        if not no_heap: heap_query(p)
        p.close()


if __name__ == '__main__':
    main()
