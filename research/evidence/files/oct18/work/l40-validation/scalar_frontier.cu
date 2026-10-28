#include "deep_validation_support.cuh"

template<int M> __global__ void arithmetic(double* out,int iters){
 float f[8];double d[8];unsigned v[8];
 #pragma unroll
 for(int j=0;j<8;j++){f[j]=float(j+1);d[j]=j+1;v[j]=j+1;}
 for(int k=0;k<iters;k++){
  #pragma unroll
  for(int j=0;j<8;j++){
   if constexpr(M==0)asm volatile("fma.rn.f32 %0,%1,%2,%0;":"+f"(f[j]):"f"(float(j+1)),"f"(1.0f/1024));
   if constexpr(M==1)asm volatile("fma.rn.f64 %0,%1,%2,%0;":"+d"(d[j]):"d"(double(j+1)),"d"(1.0/1024));
   if constexpr(M==2)asm volatile("mad.lo.u32 %0,%0,%1,%2;":"+r"(v[j]):"r"(1664525u),"r"(1013904223u));
   if constexpr(M==3){unsigned a=v[j]^0x12345678u;asm volatile("mul.hi.u32 %0,%1,%2;":"=r"(v[j]):"r"(a),"r"(0xfedcba98u));}
   if constexpr(M==4)asm volatile("dp4a.s32.s32 %0,%1,%2,%0;":"+r"(v[j]):"r"(0x01010101u*(j+1)),"r"(0x01010101u));
   if constexpr(M==5)asm volatile("fma.rn.f16x2 %0,%1,%2,%0;":"+r"(v[j]):"r"(0x3c003c00u),"r"(0x14001400u));
  }
 }
 size_t base=(size_t(blockIdx.x)*blockDim.x+threadIdx.x)*8;
 #pragma unroll
 for(int j=0;j<8;j++)out[base+j]=M==0?double(f[j]):M==1?d[j]:double(v[j]);
}
template<int M>void arithmetic_case(const char*phase,int sms){
 const int blocks=sms*8,iters=20000;size_t count=size_t(blocks)*128*8;double*out;CU(cudaMalloc(&out,count*8));
 arithmetic<M><<<blocks,128>>>(out,iters);CU(cudaDeviceSynchronize());cudaEvent_t a,b;CU(cudaEventCreate(&a));CU(cudaEventCreate(&b));std::vector<float> times;
 for(int r=0;r<5;r++){CU(cudaEventRecord(a));arithmetic<M><<<blocks,128>>>(out,iters);CU(cudaEventRecord(b));CU(cudaEventSynchronize(b));float ms;CU(cudaEventElapsedTime(&ms,a,b));times.push_back(ms);}
 std::vector<double> got(count);CU(cudaMemcpy(got.data(),out,count*8,cudaMemcpyDeviceToHost));double exp[8];
 for(int j=0;j<8;j++){
  unsigned v=j+1;for(int k=0;k<iters;k++){
   if constexpr(M==2)v=v*1664525u+1013904223u;
   if constexpr(M==3)v=unsigned((std::uint64_t(v^0x12345678u)*0xfedcba98u)>>32);
   if constexpr(M==4)v+=4*(j+1);
  }
  exp[j]=M==0||M==1?double(j+1)*(1+double(iters)/1024):double(v);
 }
 size_t errors=0;for(size_t i=0;i<count;i++)if(M!=5&&got[i]!=exp[i%8])errors++;
 std::sort(times.begin(),times.end());double ops=double(blocks)*128*8*iters*(M==4?8:M==5?4:M==3?1:2);
 const char*names[]={"fp32_fma","fp64_fma","int32_mad","umulhi_xor","dp4a","fp16x2_fma"};
 std::printf("{\"test\":\"arithmetic\",\"phase\":\"%s\",\"mode\":\"%s\",\"teraops\":%.9g,\"ms\":%.6f,\"errors\":%zu,\"checked\":%zu,\"hash\":\"%s\"}\n",phase,names[M],ops/(times[2]*1e9),times[2],errors,M==5?0:count,fnv1a64(got.data(),count*8).c_str());std::fflush(stdout);
 if(errors)std::exit(90);CU(cudaFree(out));CU(cudaEventDestroy(a));CU(cudaEventDestroy(b));
}
void all_arithmetic(const char*p,int sms){arithmetic_case<0>(p,sms);arithmetic_case<1>(p,sms);arithmetic_case<2>(p,sms);arithmetic_case<3>(p,sms);arithmetic_case<4>(p,sms);arithmetic_case<5>(p,sms);}
int main(){
 CU(cudaSetDevice(0));cudaDeviceProp prop;CU(cudaGetDeviceProperties(&prop,0));cublasHandle_t h;BL(cublasCreate(&h));BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));Management mg;Overrides ov;LoadCase warm(0,h);
 all_arithmetic("stock",prop.multiProcessorCount);
 for(int i=0;i<2;i++){ov.apply(true);if(std::system("/tmp/precision_cycles_probe 8 8191 1 >/tmp/l40-validation/frontier-tensor.jsonl")!=0)return 75;}
 all_arithmetic("enabled",prop.multiProcessorCount);mg.check("enabled");ov.enabled=false;BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
