#include <cuda_runtime.h>
static unsigned long long *output;
__global__ void pulse(unsigned long long *out) {unsigned long long start=clock64();while(clock64()-start<3000000000ull)asm volatile("" ::: "memory");if(threadIdx.x==0)out[blockIdx.x]=clock64()-start;}
extern "C" int start_pulse(){cudaError_t s=cudaMalloc(&output,170*sizeof(*output));if(s)return int(s);pulse<<<170,32>>>(output);return int(cudaGetLastError());}
extern "C" int stop_pulse(){auto s=cudaDeviceSynchronize();auto f=cudaFree(output);return int(s?s:f);}
