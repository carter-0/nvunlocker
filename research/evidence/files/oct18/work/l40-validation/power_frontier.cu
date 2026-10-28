#include "deep_validation_support.cuh"
int main(int argc,char**argv){
 CU(cudaSetDevice(0));cublasHandle_t h;BL(cublasCreate(&h));
 BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));
 Management mg;Overrides ov;LoadCase g0(0,h),g1(1,h),g2(2,h);
 auto setpower=(int(*)(void*,unsigned))dlsym(mg.so,"nvmlDeviceSetPowerManagementLimit");
 auto enforced=(int(*)(void*,unsigned*))dlsym(mg.so,"nvmlDeviceGetEnforcedPowerLimit");
 auto current=(int(*)(void*,unsigned,unsigned*))dlsym(mg.so,"nvmlDeviceGetClockInfo");
 ((int(*)(void*))dlsym(mg.so,"nvmlDeviceResetGpuLockedClocks"))(mg.device);
 bool live=argc>1&&std::strcmp(argv[1],"live")==0;
 if(live&&((int(*)(void*,unsigned,unsigned))dlsym(mg.so,"nvmlDeviceSetGpuLockedClocks"))(mg.device,1200,1200))return 94;
 if(std::system("/tmp/precision_cycles_probe 8 8191 1 >/tmp/l40-validation/power-stock-native.jsonl"))return 95;
 if(std::system("cd /tmp/l40-unlock && ./extra_jit >/tmp/l40-validation/power-stock-extra.jsonl"))return 96;
 if(argc<2||live)for(int i=0;i<2;i++){
  ov.apply(true);
  if(std::system("/tmp/precision_cycles_probe 8 8191 1 >/tmp/l40-validation/power-unlocked-native.jsonl"))return 97;
 }
 if(!mg.check("unlocked"))return 98;
 ((int(*)(void*))dlsym(mg.so,"nvmlDeviceResetGpuLockedClocks"))(mg.device);
 for(unsigned watts:{300u,350u,300u}){
  int status=setpower(mg.device,watts*1000);unsigned actual=0;
  usleep(500000);
  int getstatus=enforced(mg.device,&actual);
  std::printf("{\"test\":\"power_request\",\"watts\":%u,\"set_status\":%d,\"enforced_status\":%d,\"enforced_mw\":%u}\n",watts,status,getstatus,actual);std::fflush(stdout);
  if(status)continue;
  std::string phase="power"+std::to_string(watts);
  for(auto* g:{&g0,&g1,&g2}){
   for(int i=0;i<300;i++)g->gemm(h);CU(cudaDeviceSynchronize());
   g->benchmark(h,phase.c_str());
   std::vector<float> got(g->expected.size());
   CU(cudaMemcpy(got.data(),g->c,got.size()*sizeof(float),cudaMemcpyDeviceToHost));
   size_t different=0;for(size_t i=0;i<got.size();i++)different+=asbits(got[i])!=asbits(g->expected[i]);
   std::printf("{\"test\":\"power_output_compare\",\"phase\":\"%s\",\"mode\":%d,\"checked\":%zu,\"different\":%zu}\n",phase.c_str(),g->mode,got.size(),different);
   if(different)return 100;
   if(!mg.check(phase.c_str()))return 99;
  }
  unsigned mhz=0;int cr=current(mg.device,1,&mhz);
  std::printf("{\"test\":\"actual_clock\",\"phase\":\"%s\",\"status\":%d,\"sm_mhz\":%u}\n",phase.c_str(),cr,mhz);
  if(!mg.check(phase.c_str()))return 99;
 }
 setpower(mg.device,300000);
 ov.enabled=false;BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
