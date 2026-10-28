#!/usr/bin/env bash
# Probe GA100 fuse controls after PCI reset, before driver bind.
# Modes: read-gate (default), copy, ring, bus-ring. No fuse-programming command or data write.
set -Eeuo pipefail

mode=${1:-read-gate}
case "$mode" in read-gate|copy|ring|bus-ring) ;; *) exit 2 ;; esac
bdf=0000:01:00.0
dev=/sys/bus/pci/devices/$bdf
watchdog=a100-flr-$mode-watchdog
reset_method_before=$(cat "$dev/reset_method")

test "$(cat "$dev/vendor")" = 0x10de
test "$(cat "$dev/device")" = 0x20b2
test "$(nvidia-smi --query-gpu=uuid --format=csv,noheader)" = GPU-b2be6ae3-e608-e1af-8db3-67c432c7b4da

systemctl stop nvidia-persistenced
cleanup() {
    if test "$mode" = bus-ring && test -e "$dev/reset_method"; then
        echo "$reset_method_before" > "$dev/reset_method" || true
    fi
    if test ! -L "$dev/driver"; then
        echo "$bdf" > /sys/bus/pci/drivers/nvidia/bind || true
    fi
    systemctl start nvidia-persistenced || true
    systemctl stop "$watchdog.timer" 2>/dev/null || true
}
trap cleanup EXIT

if fuser /dev/nvidia0 /dev/nvidiactl 2>/dev/null; then
    echo 'GPU clients remain; no reset performed'
    exit 2
fi

systemd-run --unit="$watchdog" --on-active=180s /bin/sh -c \
    'if test -e /sys/bus/pci/devices/0000:01:00.0/reset_method; then echo "flr bus" > /sys/bus/pci/devices/0000:01:00.0/reset_method; fi; if test ! -L /sys/bus/pci/devices/0000:01:00.0/driver; then echo 0000:01:00.0 > /sys/bus/pci/drivers/nvidia/bind; fi; systemctl start nvidia-persistenced'

echo "$bdf" > "$dev/driver/unbind"
if test "$mode" = bus-ring; then
    test "$reset_method_before" = 'flr bus'
    echo bus > "$dev/reset_method"
    echo "selected_reset_method=$(cat "$dev/reset_method")"
fi
echo 1 > "$dev/reset"
if test "$mode" = bus-ring; then
    echo "$reset_method_before" > "$dev/reset_method"
fi

python3 - "$mode" <<'PY'
import mmap
import os
import struct
import sys
import time

path = '/sys/bus/pci/devices/0000:01:00.0/resource0'
fd = os.open(path, os.O_RDWR | os.O_SYNC)
bar = mmap.mmap(fd, 0x1000000, flags=mmap.MAP_SHARED,
                prot=mmap.PROT_READ | mmap.PROT_WRITE)

def read(addr):
    return struct.unpack_from('<I', bar, addr)[0]

def write(addr, value):
    struct.pack_into('<I', bar, addr, value)

ctrl, addr, data, debug = 0x820000, 0x820004, 0x820008, 0x820060
mode = sys.argv[1]

try:
    for _ in range(1000):
        if read(0) == 0x170000a1 and (read(ctrl) >> 16) & 31 == 4:
            break
        time.sleep(0.01)
    else:
        raise RuntimeError('Fuse controller not idle after PCI reset')

    before = (read(0), read(ctrl), read(addr), read(debug))
    print('pre_driver_state', *map(hex, before), flush=True)
    if mode in ('ring', 'bus-ring'):
        for name, reg in (
            ('ptop_max_fbp', 0x22438),
            ('ptop_max_fbpa', 0x2243c),
            ('ring_enum_fbp', 0x120074),
            ('ring_enum_ltc', 0x12006c),
            ('fuse_status_fbp', 0x820d38),
            ('fbpa_active_fbps', 0x9a0164),
        ):
            print('pre_driver', name, hex(read(reg)), flush=True)
    elif mode == 'copy':
        gate, cp, raw, status = 0x820040, 0x820234, 0x820364, 0x820d38
        saved = tuple(read(reg) for reg in (gate, cp, raw, status))
        print('pre_driver_copy_state', *map(hex, saved), flush=True)
        assert saved == (0, 0x10, 0x12, 0x12)
        try:
            write(gate, 1)
            print('pre_driver_override_gate', hex(read(gate)), flush=True)
            if read(gate) == 1:
                # Add only FBP1, which is already disabled in the raw fuse.
                write(cp, 0x12)
                print('pre_driver_copy_test', hex(read(cp)), hex(read(raw)),
                      hex(read(status)), flush=True)
        finally:
            write(cp, saved[1])
            write(gate, saved[0])
            restored = tuple(read(reg) for reg in (gate, cp, raw, status))
            print('pre_driver_copy_restored', *map(hex, restored), flush=True)
            assert restored == saved
    else:
        assert before[3] & 2 == 0
        try:
            write(ctrl, 0)
            write(debug, before[3] | 2)
            gate = read(debug)
            print('pre_driver_rwl_readback', hex(gate), flush=True)

            if gate & 2:
                rows = []
                for row in range(8):
                    write(addr, row)
                    assert read(addr) == row
                    write(ctrl, 1)  # Read command only.
                    for _ in range(1000):
                        if (read(ctrl) >> 16) & 31 == 4:
                            break
                        time.sleep(0.001)
                    else:
                        raise RuntimeError('Redundancy row read timed out')
                    rows.append(read(data))
                print('redundancy_rows', *map(hex, rows), flush=True)
        finally:
            write(ctrl, 0)
            write(addr, before[2])
            write(debug, before[3])
            print('fuse_control_restored', hex(read(ctrl)), hex(read(addr)),
                  hex(read(debug)), flush=True)
finally:
    bar.close()
    os.close(fd)
PY

echo 'probe_complete'
