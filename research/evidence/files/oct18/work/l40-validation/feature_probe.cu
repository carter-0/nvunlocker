#include "scalar_frontier_support.cuh"
int main(){
 CU(cudaSetDevice(0));cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));cublasHandle_t h;BL(cublasCreate(&h));BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));Management mg;Overrides ov;LoadCase warm(0,h);
 if(!mg.check("start"))return 1;auto reg=[&](unsigned a){return (volatile unsigned*)((char*)ov.map+a);};unsigned baseline=*reg(0x823808);
 const unsigned fields[]={0,3,8,0x30,0xc0,0x300,0x800,0x100000,0x3000000};
 for(unsigned field:fields){
  unsigned want=baseline^field;*reg(0x823808)=want;
  std::printf("{\"test\":\"feature_candidate\",\"xor_mask\":%u,\"requested\":%u,\"observed\":%u,\"features0\":%u,\"features1\":%u}\n",field,want,*reg(0x823808),*reg(0x823814),*reg(0x823818));std::fflush(stdout);
  arithmetic_case<0>("candidate",prop.multiProcessorCount);arithmetic_case<1>("candidate",prop.multiProcessorCount);arithmetic_case<4>("candidate",prop.multiProcessorCount);
  warm.benchmark(h,"candidate");if(!mg.check("candidate"))break;
 }
 *reg(0x823808)=baseline;ov.enabled=false;BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
