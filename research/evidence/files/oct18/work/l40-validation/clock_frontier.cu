#include "deep_validation_support.cuh"
int main(){
 CU(cudaSetDevice(0));cublasHandle_t h;BL(cublasCreate(&h));
 BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));
 Management mg;
 auto offset=(int(*)(void*,int))dlsym(mg.so,"nvmlDeviceSetGpcClkVfOffset");
 auto current=(int(*)(void*,unsigned,unsigned*))dlsym(mg.so,"nvmlDeviceGetClockInfo");
 if(offset(mg.device,0))return 90;
 LoadCase g0(0,h),g1(1,h),g2(2,h);
 for(int delta:{0,30,150,0}){
  int status=offset(mg.device,delta);
  std::printf("{\"test\":\"clock_offset\",\"mhz\":%d,\"status\":%d}\n",delta,status);std::fflush(stdout);
  if(status)continue;usleep(500000);
  std::string phase="offset"+std::to_string(delta);
  for(auto*g:{&g0,&g1,&g2}){
   for(int i=0;i<300;i++)g->gemm(h);CU(cudaDeviceSynchronize());
   g->benchmark(h,phase.c_str());
   unsigned mhz=0;int cr=current(mg.device,1,&mhz);
   std::printf("{\"test\":\"actual_clock\",\"phase\":\"%s\",\"mode\":%d,\"status\":%d,\"sm_mhz\":%u}\n",phase.c_str(),g->mode,cr,mhz);
   std::vector<float>got(g->expected.size());CU(cudaMemcpy(got.data(),g->c,got.size()*4,cudaMemcpyDeviceToHost));
   size_t bad=0;for(size_t i=0;i<got.size();i++)bad+=asbits(got[i])!=asbits(g->expected[i]);
   std::printf("{\"test\":\"output_compare\",\"phase\":\"%s\",\"mode\":%d,\"checked\":%zu,\"different\":%zu}\n",phase.c_str(),g->mode,got.size(),bad);std::fflush(stdout);
   if(bad||!mg.check(phase.c_str())){offset(mg.device,0);return 91;}
  }
 }
 offset(mg.device,0);BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
