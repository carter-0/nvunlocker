"""Pre-armed VFE transport for short trials, without RM/NVML calls after arm.

Uses the existing R580 queue layout. Never advances the GSP-owned message tail.
Only a request rejected before any slot write may be retried.
"""
import json
import mmap
import os
import struct
import time
from pmu_fb_read import read_fb, heap_query
from pmu_vfe_probe import SET, SIZE, write_fb

CMD_BASE, MSG_BASE = 0x7f4c1f200, 0x7f4c27200
HEADS = (0x8f6800, 0x8f6820, 0x8f64c8, 0x8f64cc)

class QueueMovedBeforeWrite(RuntimeError):
    pass

class VfeLive:
    def __init__(self, p):
        self.p = p
        heap_query(p)
        h = p.read_reg(HEADS[0])
        previous = read_fb(p, CMD_BASE + ((h - 1) & 15) * 0x800, 16)
        assert previous[:3] == bytes.fromhex('000f03'), previous.hex()
        self.boot = open('/proc/sys/kernel/random/boot_id').read().strip()
        self.saved = read_fb(p, SET, SIZE)
        assert self.saved[0x30] == 7 and self.saved[0x30 + 0x164] == 2
        self.fd = os.open('/sys/bus/pci/devices/0000:00:07.0/resource0', os.O_RDWR | os.O_SYNC)
        self.bar = mmap.mmap(self.fd, 0x1000000, flags=mmap.MAP_SHARED,
                             prot=mmap.PROT_READ | mmap.PROT_WRITE)
        self.v = memoryview(self.bar).cast('I')

    def heads(self):
        return [self.p.read_reg(a) for a in HEADS]

    def request(self, action, pending_ok=False):
        assert action in (0, 1)
        assert open('/proc/sys/kernel/random/boot_id').read().strip() == self.boot
        deadline = time.monotonic() + 2
        while True:
            heads = self.heads()
            assert all(0 <= x < 16 for x in heads), heads
            time.sleep(0.002)
            ch, ct, mh, mt = heads
            pending = (mh - mt) & 15
            if heads == self.heads() and ch == ct and (pending == 0 or pending_ok and pending <= 11):
                break
            if time.monotonic() >= deadline:
                raise QueueMovedBeforeWrite(f'queue unavailable before write: {heads}')
        phys = CMD_BASE + ch * 0x800
        saved_slot = read_fb(self.p, phys, 0x800)
        packet = bytearray(0x800)
        packet[:5] = bytes((0, 0x13, 0, 63, 0x1b))
        packet[0x10:0x12] = bytes((0x19, action))
        old_window = self.v[0x10fd40 // 4]
        written = committed = False
        try:
            if self.heads() != heads:
                raise QueueMovedBeforeWrite('queue moved before slot write')
            self.v[0x10fd40 // 4] = (old_window & ~0x7fffff) | (phys >> 16)
            _ = self.v[0x10fd40 // 4]
            offset = (0x700000 + (phys & 0xffff)) // 4
            words = struct.unpack('<512I', packet)
            written = True
            for i, word in enumerate(words): self.v[offset + i] = word
            assert all(self.v[offset + i] == word for i, word in enumerate(words))
            assert self.heads() == heads, 'queue moved after slot write; no retry'
            self.v[0x10fd40 // 4] = old_window
            new_head = (ch + 1) & 15
            self.v[HEADS[0] // 4] = new_head
            committed = self.v[HEADS[0] // 4] == new_head
            assert committed, 'command head write rejected'
            cursor, reply = mh, None
            deadline = time.monotonic() + 3
            while time.monotonic() < deadline and reply is None:
                end = self.p.read_reg(HEADS[2])
                assert 0 <= end < 16
                while cursor != end:
                    candidate = read_fb(self.p, MSG_BASE + cursor * 0x800, 0x800)
                    cursor = (cursor + 1) & 15
                    if (candidate[0] & 4 and candidate[1:4] == bytes((0x13, 0, 63))
                            and candidate[0x10:0x12] == bytes((0x19, action))):
                        reply = candidate
                        break
                if reply is None: time.sleep(0.001)
            assert reply is not None, 'PMU reply missing; request was submitted, no retry'
            assert reply[5] == 0, reply[:24].hex()
            print(json.dumps({'live_vfe': action, 'status': reply[5],
                              'heads': self.heads()}), flush=True)
            return reply
        finally:
            if written and not committed and self.heads()[:2] == [ch, ct]:
                self.v[0x10fd40 // 4] = (old_window & ~0x7fffff) | (phys >> 16)
                _ = self.v[0x10fd40 // 4]
                offset = (0x700000 + (phys & 0xffff)) // 4
                for i, word in enumerate(struct.unpack('<512I', saved_slot)):
                    self.v[offset + i] = word
            self.v[0x10fd40 // 4] = old_window

    def submit(self, action, pending_ok=False):
        for attempt in range(4):
            try: return self.request(action, pending_ok)
            except QueueMovedBeforeWrite:
                if attempt == 3: raise

    def index_write(self, address, value, pending_ok=False):
        # Narrow scope: harmless scratch or the one already mapped ECC selector.
        assert address in (0x148c, 0x823810)
        if address == 0x823810: assert value in (0x2a2aaa, 0x3a2aaa)
        self._descriptor_write(address, value, pending_ok)

    def _descriptor_write(self, address, value, pending_ok=False):
        data = bytearray(self.saved)
        struct.pack_into('<II', data, 0x30 + 0x170, address, value)
        write_fb(SET, data)
        self.submit(0, pending_ok)
        self.submit(1, pending_ok)

    def gpc0_injection_arm(self):
        raise RuntimeError('Closed route: PMU write to GPCMMU ECC_CONTROL faults')

    def gpc0_injection_clear(self):
        raise RuntimeError('Closed route: PMU write to GPCMMU ECC_CONTROL faults')

    def restore_descriptor(self, pending_ok=False):
        write_fb(SET, self.saved)
        self.submit(0, pending_ok)

    def close(self):
        self.v.release()
        self.bar.close()
        os.close(self.fd)
