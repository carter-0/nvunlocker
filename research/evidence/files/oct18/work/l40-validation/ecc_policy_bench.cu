#include "memory_probe_support.cuh"
int main(int argc,char**argv){
 CU(cudaSetDevice(0));cublasHandle_t h;BL(cublasCreate(&h));BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));Management mg;Overrides ov;LoadCase g0(0,h),g1(1,h),g2(2,h);MemoryProbe mem;
 auto lock=(int(*)(void*,unsigned,unsigned))dlsym(mg.so,"nvmlDeviceSetGpuLockedClocks");
 int lock_status=lock(mg.device,1200,1200);std::printf("{\"test\":\"clock_lock_in_live_context\",\"status\":%d}\n",lock_status);if(lock_status)return 99;
 if(!mg.check("before_any_override"))return 94;
 if(std::system("/tmp/precision_cycles_probe 8 8191 1 >/tmp/l40-validation/ecc-policy-stock-tensor.jsonl")!=0)return 95;
 if(std::system("cd /tmp/l40-unlock && ./extra_jit >/tmp/l40-validation/ecc-policy-stock-extra.jsonl")!=0)return 96;
 if(!mg.check("stock_primed"))return 97;
 if(argc<2)for(int i=0;i<2;i++){ov.apply(true);if(std::system("/tmp/precision_cycles_probe 8 8191 1 >/tmp/l40-validation/ecc-policy-tensor.jsonl")!=0)return 75;}
 if(!mg.check("after_tensor_override"))return 98;
 auto reg=[&](unsigned a){return (volatile unsigned*)((char*)ov.map+a);};
 std::printf("{\"test\":\"policy_words\",\"ecc0\":%u,\"ecc1\":%u,\"ecc2\":%u,\"features0\":%u,\"features2\":%u}\n",*reg(0x82380c),*reg(0x823810),*reg(0x82382c),*reg(0x823814),*reg(0x823828));
 for(int i=0;i<2;i++){mem.run("fixed_policy",size_t(1)<<25);mem.run("fixed_policy",size_t(1)<<20);g0.benchmark(h,"fixed_policy");g1.benchmark(h,"fixed_policy");g2.benchmark(h,"fixed_policy");if(!mg.check("fixed_policy"))return 1;unsigned actual=0;auto current=(int(*)(void*,unsigned,unsigned*))dlsym(mg.so,"nvmlDeviceGetClockInfo");int status=current(mg.device,1,&actual);std::printf("{\"test\":\"actual_clock\",\"status\":%d,\"sm_mhz\":%u}\n",status,actual);}
 ((int(*)(void*))dlsym(mg.so,"nvmlDeviceResetGpuLockedClocks"))(mg.device);ov.enabled=false;BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
