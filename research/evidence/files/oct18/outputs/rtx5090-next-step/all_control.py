"""Compose the three tested volatile overrides on the pinned GB202 VM."""
import argparse
import contextlib
import ctypes as C
import json
import struct
import sys

from pmu_transport import PmuAccess
from pmu_fb_read import heap_query, read_fb
from pmu_vfe_probe import SET, SIZE, write_fb, rpc
from read_gsp_regops import q

FEATURE, SS0, SS1 = 0x823808, 0x82381c, 0x823820
STOCK = {FEATURE: 0x100080, SS0: 0x73776045, SS1: 0x5007}
ENABLED = {FEATURE: 0x900088, SS0: 0x88888088, SS1: 8}
ap = argparse.ArgumentParser()
ap.add_argument('mode', choices=('status', 'enable', 'restore'))
ap.add_argument('--apply', action='store_true')
args = ap.parse_args()
assert not args.apply or args.mode != 'status'
p = PmuAccess()

def inspect():
    with contextlib.redirect_stdout(sys.stderr):
        heap_query(p)
    registers = {address: p.read_reg(address) for address in STOCK}
    assert registers[FEATURE] in (0x100080, 0x100088, 0x900080, 0x900088), registers
    for address in (SS0, SS1):
        assert registers[address] in (STOCK[address], ENABLED[address]), registers
    kind = int.from_bytes(read_fb(p, SET + 0x30, 4), 'little')
    assert kind in (7, 13), kind
    workstation, graphics = bool(registers[FEATURE] & 0x800000), bool(registers[FEATURE] & 8)
    readout = p.read_reg(0x823814)
    assert readout == ((0x333 if workstation else 0x233) & (~3 if graphics else 0xffffffff))
    caps = (C.c_ubyte * 48)()
    request = q.NVOS54_PARAMETERS(hClient=p.s.root, hObject=p.s.sub, cmd=0x20801227,
                                 params=C.addressof(caps), paramsSize=C.sizeof(caps))
    q.ioctl_struct(p.s.fd, q.NV_ESC_RM_CONTROL, request)
    assert request.status == 0, hex(request.status)
    cached = bool(caps[1] & 4)
    return registers, kind, workstation, graphics, readout, cached

try:
    registers, kind, workstation, graphics, readout, cached = inspect()
    target = ENABLED if args.mode == 'enable' else STOCK
    if args.apply:
        assert kind == 7, 'Bootstrap the temporary helper first.'
        original = registers.copy()
        saved = read_fb(p, SET, SIZE)
        assert saved[:12] == bytes.fromhex('02ff19004b000000ffffffff')
        assert saved[0x30] == 7 and saved[0x30 + 0x164] == 2

        def write(address, value):
            descriptor = bytearray(saved)
            struct.pack_into('<II', descriptor, 0x30 + 0x170, address, value)
            write_fb(SET, descriptor)
            assert rpc('--vfe-set') == 0
            assert rpc('--vfe-status') == 0
            actual = p.read_reg(address)
            assert actual == value, (hex(address), hex(value), hex(actual))

        try:
            order = (SS1, SS0, FEATURE) if args.mode == 'enable' else (FEATURE, SS0, SS1)
            for address in order:
                if original[address] != target[address]:
                    write(address, target[address])
            assert {a: p.read_reg(a) for a in target} == target
        except Exception:
            # Restore the preimage while the same temporary helper is available.
            for address in reversed(order):
                if p.read_reg(address) != original[address]:
                    write(address, original[address])
            raise
        finally:
            write_fb(SET, saved)
            assert rpc('--vfe-set') == 0
        print(json.dumps({'applied': args.mode, 'registers': {hex(k): hex(v) for k, v in target.items()}}))
    elif args.mode == 'status':
        tensor = 'enabled' if all(registers[a] == ENABLED[a] for a in (SS0, SS1)) else (
            'stock' if all(registers[a] == STOCK[a] for a in (SS0, SS1)) else 'mixed')
        print(json.dumps({'tensor': tensor, 'workstation_override': workstation,
                          'smooth_line_unlock': graphics, 'driver_workstation_capability': cached,
                          'temporary_helper_active': kind == 7, 'feature_readout': hex(readout),
                          'registers': {hex(k): hex(v) for k, v in registers.items()}}))
    else:
        correct = registers == target
        print('done' if correct and cached == (args.mode == 'enable') and kind == 13 else
              'cleanup' if correct else 'apply' if kind == 7 else 'bootstrap')
finally:
    p.close()
