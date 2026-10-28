#include <cuda_runtime.h>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
extern "C" __global__ void shared_probe(uint32_t* out,int words,int salt){
    unsigned t=threadIdx.x;
    for(unsigned i=t;i<(unsigned)words;i+=256){
        unsigned address=1024+i*4,v=(i*747796405u+(unsigned)salt)^0xa5c39e17u;
        asm volatile("st.shared.u32 [%0],%1;"::"r"(address),"r"(v):"memory");
    }
    __syncthreads();
    for(unsigned i=t;i<(unsigned)words;i+=256){
        unsigned j=(i+words/3+17)%words,address=1024+j*4,v;
        asm volatile("ld.shared.u32 %0,[%1];":"=r"(v):"r"(address):"memory");
        out[i]=v;
    }
}
#ifndef CUBIN_ONLY
#define CU(x) do {auto e=(x);if(e!=cudaSuccess){fprintf(stderr,"%s: %s\n",#x,cudaGetErrorString(e));return 2;}}while(0)
int main(int argc,char**argv){
    unsigned kb=argc>1?atoi(argv[1]):99,words=kb*256;
    if(kb!=99&&kb!=103)return 2;
    CU(cudaSetDevice(0));cudaDeviceProp p;CU(cudaGetDeviceProperties(&p,0));
    auto e=cudaFuncSetAttribute(shared_probe,cudaFuncAttributeMaxDynamicSharedMemorySize,kb*1024);
    printf("{\"user_kib\":%u,\"max_optin\":%zu,\"max_per_sm\":%zu,\"set_limit_result\":%d}\n",kb,p.sharedMemPerBlockOptin,p.sharedMemPerMultiprocessor,int(e));fflush(stdout);
    if(e!=cudaSuccess)return 0;
    uint32_t *out;CU(cudaMalloc(&out,words*4));std::vector<uint32_t> got(words);
    unsigned salt=0x17885491;
    shared_probe<<<1,256,kb*1024>>>(out,words,salt);CU(cudaDeviceSynchronize());
    CU(cudaMemcpy(got.data(),out,words*4,cudaMemcpyDeviceToHost));unsigned errors=0;
    for(unsigned i=0;i<words;i++){unsigned j=(i+words/3+17)%words;errors+=got[i]!=((j*747796405u+salt)^0xa5c39e17u);}
    printf("{\"checked\":%u,\"errors\":%u}\n",words,errors);CU(cudaFree(out));return errors?3:0;
}
#endif
