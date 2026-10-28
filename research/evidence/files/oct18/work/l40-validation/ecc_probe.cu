#include "deep_validation_support.cuh"
__global__ void init_memory(uint4*a,size_t n){for(size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;i<n;i+=size_t(blockDim.x)*gridDim.x){unsigned x=unsigned(i)*1664525u+1013904223u;a[i]=make_uint4(x,x^0x1234abcd,x*1664525u,x*69069u);}}
__global__ void copy_memory(const uint4*a,uint4*b,size_t n){for(size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;i<n;i+=size_t(blockDim.x)*gridDim.x)b[i]=a[i];}
struct MemoryProbe{
 uint4*a,*b;MemoryProbe(){CU(cudaMalloc(&a,size_t(1)<<29));CU(cudaMalloc(&b,size_t(1)<<29));init_memory<<<1136,256>>>(a,size_t(1)<<25);CU(cudaDeviceSynchronize());}
 void run(const char*phase,size_t n){
  for(int i=0;i<5;i++)copy_memory<<<1136,256>>>(a,b,n);CU(cudaDeviceSynchronize());cudaEvent_t begin,end;CU(cudaEventCreate(&begin));CU(cudaEventCreate(&end));std::vector<float> times;
  for(int r=0;r<3;r++){CU(cudaEventRecord(begin));for(int i=0;i<10;i++)copy_memory<<<1136,256>>>(a,b,n);CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));float ms;CU(cudaEventElapsedTime(&ms,begin,end));times.push_back(ms/10);}
  std::sort(times.begin(),times.end());std::printf("{\"test\":\"memory_copy\",\"phase\":\"%s\",\"bytes_each_buffer\":%zu,\"median_ms\":%.6f,\"read_plus_write_gbs\":%.6f}\n",phase,n*16,times[1],double(n)*32/(times[1]*1e6));std::fflush(stdout);CU(cudaEventDestroy(begin));CU(cudaEventDestroy(end));
  uint4 first,last;CU(cudaMemcpy(&first,b,sizeof(first),cudaMemcpyDeviceToHost));CU(cudaMemcpy(&last,b+n-1,sizeof(last),cudaMemcpyDeviceToHost));if(first.x!=1013904223u||last.x!=unsigned(n-1)*1664525u+1013904223u)std::exit(91);
 }
};
int main(){
 CU(cudaSetDevice(0));cublasHandle_t h;BL(cublasCreate(&h));BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));Management mg;Overrides ov;LoadCase gemm(0,h);MemoryProbe mem;
 for(int i=0;i<2;i++){ov.apply(true);if(std::system("/tmp/precision_cycles_probe 8 8191 1 >/tmp/l40-validation/ecc-tensor.jsonl")!=0)return 75;}
 auto reg=[&](unsigned a){return (volatile unsigned*)((char*)ov.map+a);};if(*reg(0x823800)!=0xffffffff)return 92;
 struct Candidate{unsigned address,mask;};const Candidate candidates[]={{0,0},{0x82380c,0x1000},{0x823810,0x100},{0x823810,0x400},{0x823810,0x1000},{0x823810,0x10000},{0x823810,0x40000},{0x823810,0x100000},{0x823810,0x400000},{0x82382c,1},{0,0}};
 for(auto c:candidates){unsigned original=c.address?*reg(c.address):0;if(c.address)*reg(c.address)=original^c.mask;
  std::printf("{\"test\":\"ecc_candidate\",\"address\":%u,\"mask\":%u,\"before\":%u,\"after\":%u,\"features0\":%u,\"features2\":%u}\n",c.address,c.mask,original,c.address?*reg(c.address):0,*reg(0x823814),*reg(0x823828));std::fflush(stdout);
  mem.run("candidate",size_t(1)<<25);mem.run("candidate",size_t(1)<<20);gemm.benchmark(h,"candidate");
  if(c.address)*reg(c.address)=original;if(!mg.check("candidate"))return 93;
 }
 ov.enabled=false;BL(cublasDestroy(h));CU(cudaDeviceReset());return 0;
}
