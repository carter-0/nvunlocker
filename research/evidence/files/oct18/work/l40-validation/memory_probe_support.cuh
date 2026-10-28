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
