#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <chrono>
#define CU(x) do{auto e=(x);if(e!=cudaSuccess){fprintf(stderr,"CUDA %d: %s\n",__LINE__,cudaGetErrorString(e));exit(2);}}while(0)
__host__ __device__ uint32_t pattern(uint64_t i,uint32_t salt){uint32_t x=uint32_t(i)^uint32_t(i>>32)^salt;x^=x>>16;x*=0x7feb352dU;x^=x>>15;x*=0x846ca68bU;x^=x>>16;return x;}
__global__ void fill(uint32_t* p,size_t n,uint32_t salt){for(size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;i<n;i+=size_t(gridDim.x)*blockDim.x)p[i]=pattern(i,salt);}
__global__ void check(const uint32_t* p,size_t n,uint32_t salt,unsigned long long* errors){unsigned local=0;for(size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;i<n;i+=size_t(gridDim.x)*blockDim.x){uint32_t v;asm volatile("ld.global.cg.u32 %0,[%1];":"=r"(v):"l"(p+i));local+=v!=pattern(i,salt);}if(local)atomicAdd(errors,(unsigned long long)local);}
int main(int argc,char**argv){
    int rounds=argc>1?atoi(argv[1]):8;if(rounds<1||rounds>100)return 1;
    CU(cudaSetDevice(0));size_t free,total;CU(cudaMemGetInfo(&free,&total));size_t bytes=(free-(1ULL<<30))&~((1ULL<<20)-1);size_t n=bytes/4;
    uint32_t* p;unsigned long long* errors;CU(cudaMalloc(&p,bytes));CU(cudaMalloc(&errors,8));
    auto start=std::chrono::steady_clock::now();
    for(int r=0;r<rounds;r++){
      uint32_t salt=0x9e3779b9U*(r+1);CU(cudaMemset(errors,0,8));fill<<<1360,256>>>(p,n,salt);CU(cudaGetLastError());
      for(int c=0;c<4;c++)check<<<1360,256>>>(p,n,salt,errors);CU(cudaGetLastError());CU(cudaDeviceSynchronize());
      unsigned long long count;CU(cudaMemcpy(&count,errors,8,cudaMemcpyDeviceToHost));
      // Independently calculate scattered CPU references, in addition to the full GPU check.
      for(int s=0;s<128;s++){size_t i=(uint64_t(s)*2654435761ULL+uint64_t(r)*104729ULL)%n;uint32_t got;CU(cudaMemcpy(&got,p+i,4,cudaMemcpyDeviceToHost));if(got!=pattern(i,salt))count++;}
      printf("{\"test\":\"vram_pattern\",\"round\":%d,\"allocation_bytes\":%zu,\"full_read_passes\":4,\"cpu_samples\":128,\"errors\":%llu}\n",r,bytes,count);fflush(stdout);if(count)return 3;
    }
    double elapsed=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
    printf("{\"test\":\"vram_summary\",\"allocation_bytes\":%zu,\"read_bytes_checked\":%llu,\"seconds\":%.3f,\"errors\":0}\n",bytes,(unsigned long long)bytes*rounds*4,elapsed);
    CU(cudaFree(errors));CU(cudaFree(p));return 0;
}
