#!/usr/bin/env python3
"""Offline decode of archived MNOC control snapshots; no device access."""
import ast
import hashlib
import json
import tarfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
TOOLS = ROOT / 'work/arch-source-audit/gpu-admin-tools'
SRC = ROOT / 'work/arch-source-audit/open-gpu-580.95.05/src'
EVIDENCE = ROOT / 'work/rtx5090-unlock/vbios-comparison/readback-evidence/vbios-comparison'

def sha(raw):
    return hashlib.sha256(raw).hexdigest()

# Extract the field definitions from NVIDIA's supplied Python metadata without
# importing or executing any GPU tool code.
metadata = ast.parse((TOOLS / 'gpu/regs/gb100/mnoc.py').read_text())
fields = {'RECEIVEMBOX': {}, 'SENDMBOX': {}}
for node in metadata.body:
    if not isinstance(node, ast.Assign) or not isinstance(node.value, ast.Call):
        continue
    if not isinstance(node.value.func, ast.Name) or node.value.func.id != 'FieldMetadata':
        continue
    name = node.targets[0].id
    values = {k.arg:ast.literal_eval(k.value) for k in node.value.keywords if k.arg in ('msb','lsb')}
    for kind in fields:
        prefix = f'NV_MNOC_ZB_PRI_MESSAGE_INFO_0_{kind}_'
        if name.startswith(prefix):
            fields[kind][name[len(prefix):]] = values

before = json.loads((EVIDENCE / 'gpu-reset-1/mailboxes-before.json').read_text())
after = json.loads((EVIDENCE / 'gpu-reset-1/mailboxes-after.json').read_text())
assert before == after
rpc_log = [json.loads(s) for s in (EVIDENCE / 'fsp-port1-rom-first64.jsonl').read_text().splitlines()]
packet = rpc_log[0]['packet']
assert len(packet) * 4 == 20
assert rpc_log[1]['type'] == 'GpuRpcTimeout'

def decode(value, kind):
    out = {}
    for name, field in fields[kind].items():
        width = field['msb'] - field['lsb'] + 1
        out[name] = (value >> field['lsb']) & ((1 << width) - 1)
    # MESSAGE_TRIGGER is write-only in the authoritative C register header.
    if 'MESSAGE_TRIGGER' in out:
        out['MESSAGE_TRIGGER'] = 'write-only; snapshot is not meaningful'
    return out

ports = []
for port in (0,1):
    send_info = 0x8f1e00 + 0x104 + port * 12
    recv_info = 0x8f1e00 + 0x184 + port * 12
    row = dict(port=port,
               fsp_to_host=dict(info_address=hex(send_info), data_address=hex(send_info+4),
                                raw=after[hex(send_info)], fields=decode(int(after[hex(send_info)],16),'SENDMBOX')),
               host_to_fsp=dict(info_address=hex(recv_info), data_address=hex(recv_info+4),
                                raw=after[hex(recv_info)], fields=decode(int(after[hex(recv_info)],16),'RECEIVEMBOX')))
    ports.append(row)

receipt_sources = [
    (TOOLS / 'gpu/mnoc.py', [(30,125)]),
    (TOOLS / 'gpu/fsp_mnoc_rpc.py', [(26,36)]),
    (TOOLS / 'gpu/fsp_mctp.py', [(36,67)]),
    (TOOLS / 'nvidia_gpu_tools.py', [(1192,1208),(2780,2828),(3004,3008)]),
    (SRC / 'common/inc/swref/published/blackwell/gb100/dev_mnoc_pri_zb.h', [(27,78)]),
    (SRC / 'nvidia/src/kernel/gpu/arch/blackwell/kern_gpu_gb100.c', [(1183,1352),(1420,1449)]),
]
receipts = []
hashes = []
for path, ranges in receipt_sources:
    raw = path.read_bytes()
    hashes.append(dict(path=str(path.relative_to(ROOT)), sha256=sha(raw)))
    lines = raw.decode().splitlines()
    receipts.append(f'FILE {path.relative_to(ROOT)}\nSHA256 {sha(raw)}\n')
    for first,last in ranges:
        receipts.append('\n'.join(f'{i:5d} {lines[i-1]}' for i in range(first,last+1))+'\n')
(HERE / 'source-receipts.txt').write_text('\n'.join(receipts))

archive = ROOT / 'work/rtx5090-unlock/gpu-admin-tools.tar.gz'
bindings = []
with tarfile.open(archive) as tar:
    for suffix in ('gpu/mnoc.py','gpu/fsp_mnoc_rpc.py','gpu/fsp_mctp.py','nvidia_gpu_tools.py','gpu/regs/gb100/mnoc.py'):
        archived = tar.extractfile('gpu-admin-tools/'+suffix).read()
        local = (TOOLS / suffix).read_bytes()
        assert archived == local
        bindings.append(dict(path=suffix, sha256=sha(local), matches_archive=True))

result = dict(
    conclusion='No pending FSP-to-host response is shown. Port0 has a host-to-FSP transport error and is not receive-ready; port1 is receive-ready with credit and no transport error.',
    observed_ports=ports,
    before_equals_after_gpu_reset=True,
    port1_request=dict(packet=packet, packet_size_bytes=len(packet)*4,
                       result=rpc_log[1], post=rpc_log[2],
                       request_size_equals_retained_receive_size=True,
                       expected_success_response_bytes=20+64),
    terminology=dict(
        MESSAGE_SIZE='Byte size of that mailbox message, not queue occupancy or a payload offset; RECEIVE size is host-programmed.',
        INTR_STATUS='Latched interrupt status; bit31 is write-one-to-clear, not a busy/ready bit.',
        RECEIVE_READY='FSP receive side can accept a host message.',
        MESSAGE_READY='FSP send side has a message available for host consumption.',
        ERR='Mailbox transport error; not the FSP RPC completion-status word.'),
    receive_protocol=[
        'Poll SENDMBOX bit24 for MESSAGE_READY.',
        'Read SENDMBOX bits19:0 for total message bytes.',
        'Read RDATA_SENDMBOX repeatedly at the same address, once per DWORD until the byte count is consumed.',
        'Check SENDMBOX ERR bit25.',
        'FspRpc validates response length >=20, NVDM type0x15, echoed command type and completion status mdata[4].',
        'GpuMnoc.receive_data contains no explicit ACK write. Native driver interrupt W1C is a distinct operation.',
    ],
    read_only_peek_assessment=dict(
        status='The existing implementation repeatedly reads INFO registers for polling; these are the supported observational surface.',
        packet_head='No non-consuming payload peek is established. RDATA is a stream consumed by repeated same-address reads; typed32 does not remove this state change.',
        unused_rx_property='GpuMnoc.offset_rx_fifo_data exists at base+port*8 but is not used elsewhere in the inspected tool. Its semantics do not establish a safe alternate peek.',
        no_actions_performed=True),
    limits=[
        'Snapshots and the timeout do not establish that the FSP processor is hung or that a power cycle is required.',
        'The GpuRpcTimeout establishes absence of a ready response within the bounded wait, not the reason for that absence.',
        'Port1 RECEIVE_READY=1 is compatible with an idle input mailbox after accepting a request; the retained size20 equals the just-sent request.',
        'Port0 error/not-ready may obstruct that input port, but its root cause and persistence mechanism are not identified here.',
        'The GB100 register header supplies field semantics matching the generic MNOC transport used by gpu-admin-tools on Blackwell+. The 580 kernel HAL binds its C transport to listed datacenter chips, so its C code is corroborating protocol evidence, not proof that GB202 invokes that driver function.',
    ],
    source_hashes=hashes,
    gpu_admin_archive=dict(path=str(archive.relative_to(ROOT)),sha256=sha(archive.read_bytes()),bindings=bindings),
)
(HERE / 'analysis.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(dict(conclusion=result['conclusion'],ports=ports),indent=2))
