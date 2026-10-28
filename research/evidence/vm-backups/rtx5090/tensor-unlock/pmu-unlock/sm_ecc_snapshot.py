import ctypes as C,json
from pmu_transport import PmuAccess
from pmu_fb_read import heap_query
REGS={'gr_pri_gpc0_tpc0_sm_lrf_ecc_status': 5260120, 'gr_pri_gpc0_tpc0_sm_lrf_ecc_corrected_err_count': 5260124, 'gr_pri_gpc0_tpc0_sm_lrf_ecc_uncorrected_err_count': 5260128, 'gr_pri_gpc0_tpc0_sm_l1_data_ecc_status': 5260140, 'gr_pri_gpc0_tpc0_sm_l1_data_ecc_corrected_err_count': 5260144, 'gr_pri_gpc0_tpc0_sm_l1_data_ecc_uncorrected_err_count': 5260148, 'gr_pri_gpc0_tpc0_sm_cbu_ecc_status': 5260856, 'gr_pri_gpc0_tpc0_sm_cbu_ecc_corrected_err_count': 5260860, 'gr_pri_gpc0_tpc0_sm_cbu_ecc_uncorrected_err_count': 5260864, 'gr_pri_gpc0_tpc0_sm_l1_tag_ecc_status': 5260836, 'gr_pri_gpc0_tpc0_sm_l1_tag_ecc_corrected_err_count': 5260840, 'gr_pri_gpc0_tpc0_sm_l1_tag_ecc_uncorrected_err_count': 5260844, 'gr_pri_gpc0_tpc0_sm_icache_ecc_status': 5260876, 'gr_pri_gpc0_tpc0_sm_icache_ecc_corrected_err_count': 5260880, 'gr_pri_gpc0_tpc0_sm_icache_ecc_uncorrected_err_count': 5260884, 'gr_pri_gpc0_tpc0_sm_rams_ecc_status': 5260168, 'gr_pri_gpc0_tpc0_sm_rams_ecc_corrected_err_count': 5260172, 'gr_pri_gpc0_tpc0_sm_rams_ecc_uncorrected_err_count': 5260176, 'gr_pri_gpc0_tpc0_sm_lrf_ecc_control': 5260116, 'gr_pri_gpc0_tpc0_sm_l1_data_ecc_control': 5260136, 'gr_pri_gpc0_tpc0_sm_l1_tag_ecc_control': 5260832, 'gr_pri_gpc0_tpc0_sm_cbu_ecc_control': 5260852, 'gr_pri_gpc0_tpc0_sm_icache_ecc_control': 5260872, 'gr_pri_gpc0_tpc0_sm_rams_ecc_control': 5260164}
lib=C.CDLL('/root/tensor-unlock/libsm_read_pulse_next.so');lib.start_pulse.restype=C.c_int;lib.stop_pulse.restype=C.c_int
p=PmuAccess();started=False
try:
 heap_query(p)
 assert lib.start_pulse()==0;started=True
 arch=p.read_reg(0x504330);assert arch==0xa04a0460,hex(arch)
 values={name:hex(p.read_reg(address)) for name,address in REGS.items()}
 fuse=p.read_reg(0x823814);override=p.read_reg(0x82380c)
 status=lib.stop_pulse();started=False;assert status==0,status
 print(json.dumps({'sm_arch':hex(arch),'feature_readout':hex(fuse),'rf_override':hex(override),'registers':values}),flush=True)
finally:
 if started:lib.stop_pulse()
 p.close()
