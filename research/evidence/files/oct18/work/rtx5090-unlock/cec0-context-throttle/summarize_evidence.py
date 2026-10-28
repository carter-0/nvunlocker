"""Summarize the fixed-geometry fresh-context arms from preserved JSON."""
import hashlib,json,pathlib,statistics,sys
root=pathlib.Path(sys.argv[1])
paths=['stock-full-1','throttle0-full-1','throttle1-full-1','stock-full-2']
report={'arms':{},'comparison':{},'units':'source/logical FLOPs; cycle metric uses summed per-SM min-start/max-end measured spans'}
for arm in paths:
 d=json.loads((root/arm/'result.json').read_text());control=root/(arm+'-control')
 assert d['completed'] and not d.get('error')
 assert (control/'exit-status.txt').read_text().strip()=='0'
 health=json.loads((control/'health.json').read_text());assert health=={'params_unchanged':True,'new_driver_error_lines':[]}
 assert len((control/'processes-after.txt').read_text().strip().splitlines())==1
 details={}
 for mode in ('h16','h32','b32','t32','ffma'):
  samples=[s for s in d['samples'] if s['mode']==mode and not s['sentinel'] and s['stage']=='measure']
  assert len(samples)==5
  details[mode]={'median_tflops':statistics.median(s['whole_grid_tflops'] for s in samples),
      'median_flops_per_summed_sm_cycle':statistics.median(s['measured_flops_per_summed_sm_cycle'] for s in samples),
      'cycle_metric_samples':[s['measured_flops_per_summed_sm_cycle'] for s in samples],
      'participating_sms':sorted(set(s['participating_sms'] for s in samples))}
 report['arms'][arm]={'method_packet':d['method_packet'],'device':d['device'],'modes':details,'sample_count':len(d['samples']),
       'smi_before':d['smi_before'],'smi_after':d['smi_after'],'health':health}
for arm in paths[1:]:
 report['comparison'][arm]={}
 for mode in ('h16','h32','b32','t32','ffma'):
  base=report['arms'][paths[0]]['modes'][mode];test=report['arms'][arm]['modes'][mode]
  report['comparison'][arm][mode]={'grid_rate_percent':100*(test['median_tflops']/base['median_tflops']-1),
     'cycle_metric_percent':100*(test['median_flops_per_summed_sm_cycle']/base['median_flops_per_summed_sm_cycle']-1)}
print(json.dumps(report,indent=2))
