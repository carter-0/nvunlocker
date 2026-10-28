#!/usr/bin/env python3
"""Audit saved files only: no CUDA, driver, systemd, network, or VM actions."""
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
import csv
import hashlib
import json
import re
import statistics
import tarfile

OUT = Path(__file__).resolve().parent
WORKSPACE = OUT.parents[2]
BUNDLE = WORKSPACE / 'work/ada-volatile/full-validation'
ARCHIVE = BUNDLE.with_suffix('.tar.gz')
BUILD = BUNDLE / 'crossgen-validation/build/sm_89'
VROOT = BUNDLE / 'rtx4090-unlock/volatile-selectors'
STAGE = VROOT / 'evidence/both-validation-v3'
PHASES = {'stock': BUNDLE / 'crossgen-validation/evidence/stock-current',
          'candidate': STAGE / 'full-candidate', 'restored': STAGE / 'full-restored'}
BASELINE = BUNDLE / 'crossgen-validation/evidence/rtx4090-baseline-current.tsv'
EXPECTED_ARCHIVE = 'd68055220b76bb297547c1e98ca6813841bf11770131c2d0a2931c066b2e08b1'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def lines(path):
    return [json.loads(x) for x in path.read_text().splitlines() if x.strip()]


def summary(values):
    values = list(values)
    return {'n': len(values), 'min': min(values), 'median': statistics.median(values), 'max': max(values)}


def parse_utc(value):
    return datetime.strptime(value, '%Y-%m-%dT%H:%M:%SZ').replace(tzinfo=timezone.utc)


def iso(epoch):
    return datetime.fromtimestamp(epoch, timezone.utc).isoformat()


def entries(path):
    result = []
    for line in path.read_text().splitlines():
        match = re.fullmatch(r'([0-9a-f]{64})\s+\*?(.+)', line)
        assert match, (str(path), line)
        result.append(match.groups())
    assert len({x[1] for x in result}) == len(result)
    return result


def resolve_recorded(path, relative_to):
    if path.startswith('/root/'):
        bundled = BUNDLE / path.removeprefix('/root/')
        if bundled.exists(): return bundled
        local = WORKSPACE / 'work' / path.removeprefix('/root/')
        if local.exists(): return local
    elif not path.startswith('/'):
        return relative_to / path
    return None


def verify_manifest(path, relative_to):
    checked, unavailable = [], []
    for expected, recorded in entries(path):
        actual_path = resolve_recorded(recorded, relative_to)
        row = {'recorded_path': recorded, 'expected_sha256': expected}
        if actual_path is None:
            row['reason'] = 'External runtime file is not supplied in the local bundle'
            unavailable.append(row)
        else:
            assert actual_path.is_file(), actual_path
            row.update(local_path=str(actual_path), actual_sha256=sha(actual_path))
            assert row['actual_sha256'] == expected, row
            checked.append(row)
    return {'manifest': str(path), 'verified_entries': checked, 'unavailable_entries': unavailable}


audit = {'scope': 'Read-only offline audit of the completed stock/candidate/restored v3 bundle',
         'archive': {'path': str(ARCHIVE), 'expected_sha256': EXPECTED_ARCHIVE, 'actual_sha256': sha(ARCHIVE)},
         'manifests': [], 'phases': {}, 'input_hashes': {}}
assert audit['archive']['actual_sha256'] == EXPECTED_ARCHIVE
archive_files = []
with tarfile.open(ARCHIVE, 'r:gz') as archive:
    for member in archive.getmembers():
        if not member.isfile(): continue
        rel = Path(member.name)
        assert not rel.is_absolute() and '..' not in rel.parts
        local = BUNDLE / rel
        expected = hashlib.sha256(archive.extractfile(member).read()).hexdigest()
        assert sha(local) == expected, str(local)
        archive_files.append(member.name)
audit['archive']['verified_regular_files'] = len(archive_files)
audit['archive']['additional_local_files'] = sorted(str(p.relative_to(BUNDLE)) for p in BUNDLE.rglob('*')
                                                    if p.is_file() and str(p.relative_to(BUNDLE)) not in archive_files)
audit['manifests'].append(verify_manifest(BUILD/'BINARY_SHA256SUMS', BUILD))
audit['manifests'].append(verify_manifest(BUILD/'SOURCE_SHA256SUMS', BUILD))
audit['manifests'].append(verify_manifest(VROOT/'format_sentinels.sha256', VROOT))
audit['manifests'].append(verify_manifest(STAGE/'stock-baseline.sha256', STAGE))
audit['manifests'].append(verify_manifest(STAGE/'probe-sha256.txt', STAGE))
for filename in ('modules-before.sha256', 'modules-after.sha256'):
    audit['manifests'].append(verify_manifest(STAGE/filename, STAGE))
assert (STAGE/'modules-before.sha256').read_bytes() == (STAGE/'modules-after.sha256').read_bytes()
baseline = dict(line.split('\t', 1) for line in BASELINE.read_text().splitlines())
assert len(baseline) == len(BASELINE.read_text().splitlines())
source = WORKSPACE / 'work/crossgen-validation/correctness_sustained.cu'
assert 'CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION' in source.read_text()
assert 'double sum=0.0' in source.read_text()

native = {}
for phase, path in PHASES.items():
    audit['manifests'].append(verify_manifest(path/'EVIDENCE_SHA256SUMS', path))
    audit['manifests'].append(verify_manifest(path/'BINARY_SHA256SUMS', BUILD))
    metadata = dict(line.split('=',1) for line in (path/'run-metadata.txt').read_text().splitlines() if '=' in line)
    start, end = parse_utc(metadata['utc_start']), parse_utc(metadata['utc_end'])
    assert int(metadata['sustain_seconds']) == 120 and int(metadata['batch_gemms']) == 100
    rows = lines(path/'correctness.jsonl')
    ident, = [r for r in rows if r['test']=='identity']
    stress, = [r for r in rows if r['test']=='sustained_fp16_input_fp32_accumulation']
    result, = [r for r in rows if r['test']=='suite_result']
    assert result['status'] == 'pass'
    reconstructed = {
        'schema': ident['suite'], 'gpu.uuid': ident['uuid'], 'gpu.name': ident['gpu'],
        'gpu.pci_bus_id': ident['pci_bus_id'], 'gpu.compute_capability': ident['cc'],
        'gpu.sm_count': str(ident['sms']), 'software.cuda_driver_api': str(ident['driver_api']),
        'software.cuda_runtime': str(ident['runtime']), 'software.cublas': str(ident['cublas']),
        'software.cublas_workspace_config': ident['cublas_workspace_config'],
        'hash.format': 'fnv1a64:hex_digest:byte_count', 'hash.byte_order': 'native-little-endian-ieee754-float32',
        'sustained.matrix_n': str(stress['matrix_n']), 'sustained.batch_gemms': metadata['batch_gemms'],
        'sustained.seconds_requested': str(stress['seconds_requested']),
        'sustained.expected_output': stress['expected_output_hash'],
    }
    reference = [r for r in rows if r['test']=='full_output_reference']
    assert len(reference)==40
    for pass_name in ('before','after'):
        subset = [r for r in reference if r['pass']==pass_name]
        assert sorted(r['case'] for r in subset)==list(range(20))
        for r in subset:
            assert r['max_abs_error']==0
            assert r['elements_checked']==r['m']*r['n']
            assert int(r['hash'].rsplit(':',1)[1])==4*r['elements_checked']
            assert r['transpose_mask']==r['case']%4
            reconstructed[f"varied.{pass_name}.case.{r['case']:02}"] = f"{r['m']}x{r['n']}x{r['k']}:trans={r['transpose_mask']}:{r['hash']}"
        subsummary, = [r for r in rows if r['test']=='full_output_reference_summary' and r['pass']==pass_name]
        assert subsummary['cases']==20 and subsummary['independent_reference_errors']==0
        assert subsummary['elements_checked']==sum(r['elements_checked'] for r in subset)==1202244
        reconstructed[f'varied.{pass_name}.case_count']='20'
        reconstructed[f'varied.{pass_name}.elements_checked']='1202244'
    assert reconstructed==baseline, {'phase':phase, 'missing':set(baseline)-set(reconstructed)}
    assert (path/'baseline-used.tsv').read_bytes()==BASELINE.read_bytes()
    for suffix, filename in (('.runtime-fingerprint','baseline-runtime-fingerprint-used.txt'),
                             ('.invariant-fingerprint','baseline-invariant-fingerprint-used.txt')):
        assert (path/filename).read_bytes()==Path(str(BASELINE)+suffix).read_bytes()
    assert stress['errors']==0 and stress['seconds_requested']==120
    assert 120<=stress['seconds_observed']<121
    assert stress['full_outputs_checked']*100==stress['gemms_executed']
    assert stress['full_output_check_fraction']==0.01 and stress['full_output_check_percent']==1
    assert stress['unchecked_intermediate_outputs_per_batch']==99
    assert int(stress['expected_output_hash'].rsplit(':',1)[1])==4096**2*4
    stress = {**stress,
        'unchecked_intermediate_gemm_outputs': stress['gemms_executed']-stress['full_outputs_checked'],
        'checked_output_elements': stress['full_outputs_checked']*4096**2,
        'wall_loop_gemms_per_second': stress['gemms_executed']/stress['seconds_observed'],
        'wall_loop_effective_dense_tflops': stress['gemms_executed']*2*4096**3/stress['seconds_observed']/1e12,
        'timing_scope': 'Steady-clock loop including GEMM submission, synchronization, 64MiB output copies, and CPU full-array comparisons; not CUDA-event GEMM time'}
    telemetry = list(csv.DictReader((path/'telemetry.csv').open(), skipinitialspace=True))
    times = [datetime.strptime(r['timestamp'],'%Y/%m/%d %H:%M:%S.%f').replace(tzinfo=timezone.utc) for r in telemetry]
    assert all(start<=time<end.replace(microsecond=999999) for time in times)
    assert all(r['uuid']=='GPU-147ee936-c7a6-9291-e31b-a100c9b275e5' for r in telemetry)
    met = ['temperature.gpu','power.draw [W]','clocks.current.sm [MHz]','utilization.gpu [%]','power.limit [W]']
    telem = {'sample_count':len(telemetry), 'first_utc':times[0].isoformat(), 'last_utc':times[-1].isoformat(),
        'span_seconds':(times[-1]-times[0]).total_seconds(),
        'interval_seconds':summary((b-a).total_seconds() for a,b in zip(times,times[1:])),
        'all_samples':{k:summary(float(r[k]) for r in telemetry) for k in met},
        'pstate_counts':dict(Counter(r['pstate'] for r in telemetry)),
        'scope': 'Includes probe, reference and stress work; no exact stress-loop UTC timestamps are logged'}
    direct = [r for r in lines(path/'precision-cycles.jsonl') if r['test']=='direct_sample'][2:]
    sentinel, = [r for r in lines(path/'precision-cycles.jsonl') if r['test']=='precision_sentinel']
    assert sentinel['f32_max_abs_error']==0 and sentinel['min_f16_separation']==1.00390625
    assert all(r['used_sms']==128 and r['checked_elements']==2097152 for r in direct)
    native[phase] = {m:summary(r['observed_sm_span_flops_per_cycle'] for r in direct if r['mode']==m)
                     for m in ('f16_f16','f16_f32','bf16_f32','tf32_f32')}
    assert (path/'precision_cycles_probe.sass').read_bytes()==(BUILD/'precision_cycles_probe.sass').read_bytes()
    assert (path/'precision_cycles_probe.resources.txt').read_bytes()==(BUILD/'precision_cycles_probe.resources.txt').read_bytes()
    stderr = {p.name:p.stat().st_size for p in path.glob('*.stderr.txt')}
    assert not any(stderr.values()), stderr
    listed = {name.removeprefix('./') for _,name in entries(path/'EVIDENCE_SHA256SUMS')}
    audit['phases'][phase] = {'path':str(path), 'metadata':metadata, 'reference_cases':40,
        'reference_elements_checked':2404488, 'manifest_entries_reconstructed':len(reconstructed),
        'identity':ident, 'sustained':stress, 'telemetry':telem, 'native_probe':native[phase],
        'empty_stderr_files':stderr, 'unlisted_files':sorted(p.name for p in path.iterdir() if p.is_file() and p.name not in listed)}

audit['runtime_fingerprints_all_identical'] = len({(p/'runtime-fingerprint').read_bytes() for p in PHASES.values()})==1
audit['invariant_fingerprints_all_identical'] = len({(p/'invariant-fingerprint').read_bytes() for p in PHASES.values()})==1
assert audit['runtime_fingerprints_all_identical'] and audit['invariant_fingerprints_all_identical']
audit['native_candidate_vs_stock_and_restored'] = {mode:{
    'candidate_over_stock':native['candidate'][mode]['median']/native['stock'][mode]['median'],
    'candidate_over_restored':native['candidate'][mode]['median']/native['restored'][mode]['median'],
    'restored_over_stock':native['restored'][mode]['median']/native['stock'][mode]['median']}
    for mode in native['stock']}
audit['baseline'] = {'path':str(BASELINE), 'sha256':sha(BASELINE), 'entries':len(baseline),
                     'all_entries_reconstructed_from_each_run':True,
                     'hash_semantics':'FNV-1a64 identifies recorded float32 output bytes; full output arrays are not supplied'}
formats = {}
for phase in ('before','candidate','restored'):
    rows=lines(STAGE/f'formats-{phase}.jsonl')
    samples=[r for r in rows if r['test']=='format_sentinel']
    assert len(samples)==8 and len({r['case'] for r in samples})==8
    assert all(r['elements']==512 and r['errors']==0 and r['expected']==r['observed'] for r in samples)
    formats[phase]=samples
assert formats['before']==formats['candidate']==formats['restored']
audit['supplemental_formats']={'phases':formats,'total_element_checks':8*512*3,
    'scope':'FP16/BF16/TF32 small-increment and mantissa cases, plus BF16/TF32 range beyond finite FP16; exact equality, not broad exhaustive numerical coverage'}
snapshots={phase:json.loads((STAGE/f'{phase}.json').read_text()) for phase in ('before','candidate','restored')}
assert snapshots['before']['identity']==snapshots['candidate']['identity']==snapshots['restored']['identity']
assert snapshots['before']['registers']==snapshots['restored']['registers']
audit['restoration']={'all_recorded_registers_equal_before_restored':True,
    'all_four_module_hash_records_equal':True,
    'registers':{phase:{k:v['value'] for k,v in snap['registers'].items()} for phase,snap in snapshots.items()},
    'scope':'Original recorded performance words/readout restored; already-open security/access mask is only a precondition'}

journal=lines(BUNDLE/'validation-v3-journal.jsonl')
offsets=[(int(r['__REALTIME_TIMESTAMP'])-int(r['__MONOTONIC_TIMESTAMP']))/1e6 for r in journal]
offset=statistics.median(offsets)
boot_ids={r['_BOOT_ID'] for r in journal}
assert len(boot_ids)==1
critical=[]
for r in journal:
    if any(key in r['MESSAGE'] for key in ("Validation phase 'compare-",'Deactivated successfully')):
        critical.append({'utc':iso(int(r['__REALTIME_TIMESTAMP'])/1e6),'message':r['MESSAGE'],
                         'invocation':r.get('_SYSTEMD_INVOCATION_ID',r.get('INVOCATION_ID'))})
assert any('compare-unlocked' in r['message'] for r in critical)
assert any('compare-restored' in r['message'] for r in critical)
assert any('Deactivated successfully' in r['message'] for r in critical)
assert len({r['invocation'] for r in critical})==1
dm=(STAGE/'dmesg-final.txt').read_text()
records=[]
for line in dm.splitlines():
    match=re.match(r'\[\s*([0-9.]+)\]\s*(.*)',line)
    if match: records.append({'boot_seconds':float(match[1]),'utc':iso(float(match[1])+offset),'message':match[2]})
v3start=snapshots['before']['time_unix']
v3end=max(int(r['__REALTIME_TIMESTAMP'])/1e6 for r in journal if 'Deactivated successfully' in r['MESSAGE'])
window=[r for r in records if v3start<=r['boot_seconds']+offset<=v3end]
xids=[r for r in records if re.search(r'\bXid\b',r['message'])]
audit['completion_and_health']={'journal_critical_events':critical,'journal_boot_id':next(iter(boot_ids)),
    'journal_monotonic_to_utc_offset_seconds':offset,
    'v3_window_utc':[iso(v3start),iso(v3end)],
    'dmesg_first_event_utc':records[0]['utc'],'dmesg_last_event_utc':records[-1]['utc'],
    'dmesg_xid_count_entire_capture':len(xids),'dmesg_v3_window_event_count':len(window),
    'dmesg_v3_window_events':window,
    'historical_initialization_failures_before_v3':len([r for r in records if 'failed' in r['message'].lower() and r['boot_seconds']+offset<v3start]),
    'caveat':'No Xid is logged in the captured buffer. Earlier boot/initialization failures are historical; dmesg is not a proof of absence of every possible hardware error.',
    'systemd_final_file_caveat':'The later systemd-final.txt reports LoadState=not-found after transient unit collection; the timestamped journal establishes successful deactivation.'}
audit['wall_loop_comparisons']={
    'candidate_over_stock':audit['phases']['candidate']['sustained']['wall_loop_gemms_per_second']/audit['phases']['stock']['sustained']['wall_loop_gemms_per_second'],
    'candidate_over_restored':audit['phases']['candidate']['sustained']['wall_loop_gemms_per_second']/audit['phases']['restored']['sustained']['wall_loop_gemms_per_second'],
    'caution':'These are whole stress-loop throughput ratios, not isolated cuBLAS CUDA-event performance ratios; use the native precision probe to adjudicate tensor throughput uplift.'}
for path in [SOURCE for SOURCE in (source,WORKSPACE/'work/crossgen-validation/precision_cycles_probe.cu')]+[p for p in BUNDLE.rglob('*') if p.is_file()]:
    audit['input_hashes'][str(path)]=sha(path)
audit['manifest_verified_entry_count']=sum(len(m['verified_entries']) for m in audit['manifests'])
audit['external_manifest_entry_count']=sum(len(m['unavailable_entries']) for m in audit['manifests'])
(OUT/'full_validation_audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print(json.dumps({'archive_files':audit['archive']['verified_regular_files'],
    'verified_manifest_entries':audit['manifest_verified_entry_count'],
    'external_manifest_entries':audit['external_manifest_entry_count'],
    'native_ratios':audit['native_candidate_vs_stock_and_restored'],
    'stress':{k:v['sustained'] for k,v in audit['phases'].items()},
    'journal_events':critical},indent=2))
