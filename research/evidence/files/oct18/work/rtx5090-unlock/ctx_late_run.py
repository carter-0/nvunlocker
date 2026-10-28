exec(open('/root/tensor-unlock/cec0-context-throttle/fast_loop.py').read())
sys.path.insert(0, '/root/tensor-unlock')
import query_rates_v2_throttle as q
rates=q.NV2080_CTRL_GR_GET_SM_ISSUE_RATE_MODIFIER_PARAMS()
dev.iface.rm_control(dev.subdevice,0x20801230,rates)
print('late-probe-triggered',flush=True)
