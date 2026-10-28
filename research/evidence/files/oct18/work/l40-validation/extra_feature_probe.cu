#include "scalar_frontier_support.cuh"
int main(){
 CU(cudaSetDevice(0));cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));cublasHandle_t h;BL(cublasCreate(&h));Management mg;Overrides ov;LoadCase warm(0,h);if(!mg.check("start"))return 1;
 auto reg=[&](unsigned a){return (volatile unsigned*)((char*)ov.map+a);};
 for(unsigned addr:{0u,0x823830u,0x823834u,0x823838u,0x82383cu,0x823840u}){
  unsigned before=addr?*reg(addr):0;if(addr)*reg(addr)=8;
  std::printf("{\"test\":\"extra_feature\",\"address\":%u,\"before\":%u,\"after\":%u,\"features0\":%u,\"features1\":%u,\"features2\":%u}\n",addr,before,addr?*reg(addr):0,*reg(0x823814),*reg(0x823818),*reg(0x823828));std::fflush(stdout);
  if(!addr||*reg(addr)!=before){
   arithmetic_case<0>("candidate",prop.multiProcessorCount);arithmetic_case<1>("candidate",prop.multiProcessorCount);arithmetic_case<4>("candidate",prop.multiProcessorCount);
   if(std::system("/tmp/precision_cycles_probe 8 8191 1 > /tmp/l40-validation/extra-feature-tensor.jsonl")!=0)return 75;
   warm.benchmark(h,"candidate");
  }
  if(addr)*reg(addr)=before;if(!mg.check("candidate"))return 2;
 }
 ov.enabled=false;BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
