"""One read-only capability/PRC request over the driver's FSP EMEM channel."""
import mmap, os, sys, time, json, struct
from pathlib import Path

assert open('/sys/bus/pci/devices/0000:00:07.0/device').read().strip() == '0x2b85'
mode = sys.argv[1] if len(sys.argv) > 1 else 'caps'
port = int(sys.argv[2]) if len(sys.argv) > 2 else 0
assert port in (0, 1, 2)
emem_base = port * 1024
assert mode in ('caps', 'vgpu', 'survey', 'caps-survey', 'rom-head', 'rom-head-seid0', 'rom-head-v1', 'rom-window', 'log-head', 'drain')
packet = (0xc0000000, 0x1610de7e, 0x20) if mode == 'caps' else (0xc0000000, 0x1310de7e, 0x0029020c)
fd = os.open('/sys/bus/pci/devices/0000:00:07.0/resource0', os.O_RDWR | os.O_SYNC)
mm = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED, prot=mmap.PROT_READ | mmap.PROT_WRITE)
v = memoryview(mm).cast('I')
read = lambda a: v[(a + port*8)//4]
def write(a, value):
    assert a in (0x8f2ac0, 0x8f2ac4, 0x8f2c00, 0x8f2c04, 0x8f2c80, 0x8f2c84)
    v[(a + port*8)//4] = value
def queues():
    return tuple(read(a) for a in (0x8f2c00, 0x8f2c04, 0x8f2c80, 0x8f2c84))
old_control = read(0x8f2ac0)
def request(packet, verbose=True):
    iana = packet[1] & 0xff == 0x7f
    min_reply_tail = 12 if iana else 16
    deadline = time.monotonic() + 1
    while queues()[0] != queues()[1] and time.monotonic() < deadline:
        time.sleep(0.001)
    before = queues()
    if verbose: print('port', port, 'before', tuple(hex(x) for x in before), 'packet', tuple(hex(x) for x in packet), flush=True)
    assert before[0] == before[1] and before[2] == before[3], 'queue is not idle'
    write(0x8f2ac0, 0x01000000 | emem_base)
    for word in packet: write(0x8f2ac4, word)
    assert read(0x8f2ac0) & 0xffff == emem_base + len(packet)*4, 'EMEM write cursor did not advance'
    write(0x8f2c04, emem_base + (len(packet)-1)*4)
    write(0x8f2c00, emem_base)
    deadline = time.monotonic() + 3
    while time.monotonic() < deadline:
        q = queues()
        if q[2] == emem_base and emem_base + min_reply_tail <= q[3] < emem_base + 1024: break
        time.sleep(0.001)
    else: raise TimeoutError(('no FSP response', queues()))
    assert q[2] == emem_base and q[3] % 4 == 0 and emem_base <= q[3] < emem_base + 1024, q
    write(0x8f2ac0, 0x02000000 | emem_base)
    response = [read(0x8f2ac4) for _ in range((q[3]-q[2])//4+1)]
    write(0x8f2c84, emem_base)
    write(0x8f2c80, emem_base)
    if verbose: print('response', [hex(x) for x in response], flush=True)
    deadline = time.monotonic() + 1
    while queues()[0] != queues()[1] and time.monotonic() < deadline:
        time.sleep(0.001)
    if not iana:
        assert len(response) >= 5 and response[1] == 0x1510de7e and response[3] == packet[1] >> 24, response
    return response

try:
    if mode == 'drain':
        q = queues()
        assert q[2] == emem_base and q[3] % 4 == 0 and emem_base + 16 <= q[3] < emem_base + 1024, q
        write(0x8f2ac0, 0x02000000 | emem_base)
        response = [read(0x8f2ac4) for _ in range((q[3]-q[2])//4+1)]
        print('pending-response', [hex(x) for x in response], flush=True)
        write(0x8f2c84, emem_base)
        write(0x8f2c80, emem_base)
        time.sleep(0.05)
    elif mode == 'log-head':
        # NVIDIA gpu-admin-tools' DownloadLog request, session 0xff.
        request((0xc0000000, 0x0016477f, 0x06018100, 0x0000ff01))
    elif mode == 'survey':
        for knob in range(256):
            response = request((0xc0000000, 0x1310de7e, 0x20c | (knob << 16)), False)
            print(json.dumps({'knob': knob, 'status': response[4], 'value': response[5] & 0xffff if len(response) > 5 else None}), flush=True)
    elif mode == 'caps-survey':
        for nvdm_type in range(0x24):
            response = request((0xc0000000, 0x1610de7e, nvdm_type), False)
            print(json.dumps({'nvdm_type': nvdm_type, 'status': response[4], 'payload': response[5:]}), flush=True)
    elif mode == 'rom-head':
        request((0xc0010000, 0x1a10de7e, 0, 64, 0))
    elif mode == 'rom-head-seid0':
        request((0xc0000000, 0x1a10de7e, 0, 64, 0))
    elif mode == 'rom-head-v1':
        request((0xc0000000, 0x1a10de7e, 0, 64))
    elif mode == 'rom-window':
        start = int(sys.argv[3], 0); size = int(sys.argv[4], 0)
        assert port == 2 and start % 4 == 0 and size % 4 == 0 and 0 < size <= 0x200000 and 0 <= start < 0x2000000
        raw = bytearray()
        for at in range(start, start+size, 512):
            count = min(512, start+size-at)
            response = request((0xc0000000, 0x1a10de7e, at, count), False)
            assert response[4] == 0 and (len(response)-5)*4 == count, response[:5]
            raw.extend(struct.pack('<'+'I'*(len(response)-5), *response[5:]))
        path = Path(f'/root/tensor-unlock/rom-window-{start:08x}-{size:08x}.bin')
        path.write_bytes(raw)
        print('saved', str(path), len(raw), 'head', raw[:64].hex(), flush=True)
    else:
        request(packet)
except Exception as exc:
    print(type(exc).__name__, str(exc), flush=True)
finally:
    print('after', tuple(hex(x) for x in queues()), flush=True)
    if queues()[0] == queues()[1]: write(0x8f2ac0, old_control)
    v.release(); mm.close(); os.close(fd)
