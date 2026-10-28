from pmu_legacy import Pmu
p=Pmu();unloaded=False
try:
    print('heap_before',p.native_heap(),flush=True)
    p.vfe_load(0);unloaded=True
    p.vfe_load(1);unloaded=False
    print('heap_after',p.native_heap(),flush=True)
finally:
    if unloaded and p.heads()[0]==p.heads()[1]:p.vfe_load(1)
    p.close()
