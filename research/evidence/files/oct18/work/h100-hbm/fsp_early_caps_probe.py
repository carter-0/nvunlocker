"""Test when FSP channel 2 accepts a read-only CAPS query after PCI FLR.

Run only with the NVIDIA modules unloaded; the wrapper always performs a
second FLR before loading the stock driver.
"""
import json
import mmap
import os
import struct
import time

PATH = '/sys/bus/pci/devices/0000:01:00.0/resource0'
fd = os.open(PATH, os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
               prot=mmap.PROT_READ | mmap.PROT_WRITE)

def rd(addr):
    return struct.unpack_from('<I', bar, addr)[0]

def wr(addr, value):
    struct.pack_into('<I', bar, addr, value)
    return rd(addr)

EMEMC, EMEMD = 0x8f2ad0, 0x8f2ad4
QH, QT, MH, MT = 0x8f2c10, 0x8f2c14, 0x8f2c90, 0x8f2c94
BOOT, FBPA_PLM = 0x200bc, 0x9a0148
BASE = 2 * 1024
PACKET = (0xc0000000, 0x1610de7e, 0x13)  # CAPS_QUERY of PRC.
start = time.monotonic()

try:
    assert not os.path.exists('/sys/module/nvidia')
    while time.monotonic() - start < 2.2:
        if rd(BOOT) in (9, 11) and rd(FBPA_PLM) == 0x80842bcf:
            break
        time.sleep(0.0005)
    else:
        raise TimeoutError('FSP did not enter the expected pre-lock state')

    print(json.dumps({'stage': 'before', 'ms': (time.monotonic()-start)*1000,
                      'boot': hex(rd(BOOT)), 'plm': hex(rd(FBPA_PLM)),
                      'ememc': hex(rd(EMEMC)),
                      'queues': [hex(rd(x)) for x in (QH, QT, MH, MT)]}), flush=True)
    old_ememc = rd(EMEMC)
    assert old_ememc == 0, hex(old_ememc)
    assert rd(QH) == 0 and rd(MH) == 0 and rd(MT) == 0
    wr(EMEMC, BASE | (1 << 24) | (1 << 25))
    for word in PACKET:
        struct.pack_into('<I', bar, EMEMD, word)
    staged_ememc = rd(EMEMC)
    wr(EMEMC, BASE | (1 << 24) | (1 << 25))
    staged = tuple(rd(EMEMD) for _ in PACKET)
    assert staged == PACKET, (staged, PACKET)
    wr(QT, BASE + (len(PACKET)-1)*4)
    wr(QH, BASE)
    print(json.dumps({'stage': 'submitted', 'ms': (time.monotonic()-start)*1000,
                      'staged_ememc': hex(staged_ememc),
                      'queues': [hex(rd(x)) for x in (QH, QT, MH, MT)]}), flush=True)
    previous = None
    got_response = False
    until = start + 2.35
    while time.monotonic() < until:
        current = (rd(BOOT), rd(FBPA_PLM), rd(QH), rd(QT), rd(MH), rd(MT))
        visible = (current[0], current[1], current[2], current[4], current[5])
        if visible != previous:
            print(json.dumps({'stage': 'watch', 'ms': (time.monotonic()-start)*1000,
                              'regs': [hex(x) for x in current]}), flush=True)
            previous = visible
        if current[4] != current[5] and current[4] != 0xffffffff and current[5] != 0xffffffff:
            wr(EMEMC, BASE | (1 << 24) | (1 << 25))
            response = [rd(EMEMD) for _ in range(6)]
            print(json.dumps({'stage': 'response', 'ms': (time.monotonic()-start)*1000,
                              'plm': hex(rd(FBPA_PLM)),
                              'words': [hex(x) for x in response]}), flush=True)
            got_response = True
            break
        time.sleep(0.001)
    if not got_response:
        print(json.dumps({'stage': 'no_response',
                          'ms': (time.monotonic()-start)*1000,
                          'regs': [hex(rd(x)) for x in (BOOT, FBPA_PLM, QH, QT, MH, MT)]}), flush=True)
finally:
    bar.close()
    os.close(fd)
