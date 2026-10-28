"""Try removing unused variable zero from the group before changing its type."""
import struct
import time
from pathlib import Path
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query,read_fb
from pmu_vfe_probe import SET,SIZE,STATUS,write_fb,rpc

p=PmuAccess()
original=status_original=None
completed=False
try:
    heap_query(p)
    original=read_fb(p,SET,SIZE)
    status_original=read_fb(p,STATUS,0x3000)
    assert original[:12]==bytes.fromhex('02ff19004b000000ffffffff')
    assert original[0x30:0x210]==Path('vfe-boot-original.bin').read_bytes()
    # The precomputed reverse dependency mask names only itself, no equations.
    entry=original[0x30:0x210]
    assert int.from_bytes(entry[0xc:0x2c],'little')==1
    assert not any(entry[0x2c:0x12c])
    helper=Path('vfe-boot-scratch.bin').read_bytes()
    assert len(helper)==0x1e0 and helper[0]==7 and helper[0x164]==2
    removed=bytearray(original);removed[8]&=0xfe
    reduced_status=bytearray(status_original);reduced_status[8]&=0xfe
    write_fb(SET,removed)
    print('remove-variable0',rpc('--vfe-set'),flush=True)
    heap_query(p)
    write_fb(STATUS,reduced_status)
    print('remaining-status',rpc('--vfe-status'),flush=True)
    replacement=bytearray(original);replacement[0x30:0x210]=helper
    write_fb(SET,replacement)
    print('recreate-as-type7',rpc('--vfe-set'),flush=True)
    write_fb(STATUS,status_original)
    print('helper-status',rpc('--vfe-status'),flush=True)
    time.sleep(.02)
    print('scratch',hex(p.read_reg(0x148c)),flush=True)
    assert p.read_reg(0x148c)==0x50905123
    helper_removed=bytearray(replacement);helper_removed[8]&=0xfe
    write_fb(SET,helper_removed)
    print('remove-helper',rpc('--vfe-set'),flush=True)
    write_fb(SET,original)
    print('recreate-original-type13',rpc('--vfe-set'),flush=True)
    print('restored-status',rpc('--vfe-status'),flush=True)
    heap_query(p)
    completed=True
finally:
    if original is not None:write_fb(SET,original)
    if status_original is not None:write_fb(STATUS,status_original)
    print('shared-table-preimages-restored; lifecycle-completed',completed,flush=True)
    print('selectors',hex(p.read_reg(0x82381c)),hex(p.read_reg(0x823820)),flush=True)
    p.close()
