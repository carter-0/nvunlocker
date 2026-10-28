#include <cuda_runtime.h>
#include <cuda_bf16.h>
#include <cublas_v2.h>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <cstring>
#define CU(x) do{auto s=(x);if(s!=cudaSuccess){fprintf(stderr,"CUDA %s line %d\n",cudaGetErrorString(s),__LINE__);exit(2);}}while(0)
#define BL(x) do{auto s=(x);if(s!=CUBLAS_STATUS_SUCCESS){fprintf(stderr,"BLAS %d line %d\n",(int)s,__LINE__);exit(3);}}while(0)
__global__ void copy_path(const uint4* a,uint4* b,size_t n){
  for(size_t i=blockIdx.x*blockDim.x+threadIdx.x;i<n;i+=gridDim.x*blockDim.x){
    uint4 v;
    asm volatile("ld.global.cg.v4.u32 {%0,%1,%2,%3}, [%4];":"=r"(v.x),"=r"(v.y),"=r"(v.z),"=r"(v.w):"l"(a+i));
    b[i]=v;
  }
}
__global__ void init_bf(__nv_bfloat16* a,size_t n){for(size_t i=blockIdx.x*blockDim.x+threadIdx.x;i<n;i+=gridDim.x*blockDim.x)a[i]=__float2bfloat16(1.f);}
int main(){
  CU(cudaSetDevice(0));cudaEvent_t start,stop;CU(cudaEventCreate(&start));CU(cudaEventCreate(&stop));
  for(size_t mb: {8u,32u,64u,256u}){
    size_t bytes=mb<<20,n=bytes/sizeof(uint4);uint4 *a,*b;
    std::vector<unsigned> h(bytes/4),out(bytes/4);
    for(size_t i=0;i<h.size();i++)h[i]=(unsigned)i*1664525u+1013904223u;
    CU(cudaMalloc(&a,bytes));CU(cudaMalloc(&b,bytes));CU(cudaMemcpy(a,h.data(),bytes,cudaMemcpyHostToDevice));
    for(int i=0;i<20;i++)copy_path<<<680,256>>>(a,b,n);
    CU(cudaEventRecord(start));for(int i=0;i<1500;i++)copy_path<<<680,256>>>(a,b,n);CU(cudaEventRecord(stop));CU(cudaEventSynchronize(stop));
    float ms;CU(cudaEventElapsedTime(&ms,start,stop));CU(cudaMemcpy(out.data(),b,bytes,cudaMemcpyDeviceToHost));
    bool ok=memcmp(h.data(),out.data(),bytes)==0;
    printf("{\"test\":\"copy\",\"mb_each\":%zu,\"gbps_read_write\":%.4f,\"milliseconds\":%.3f,\"correct\":%s}\n",mb,2.0*bytes*1500/ms/1e6,ms,ok?"true":"false");fflush(stdout);if(!ok)return 4;
    CU(cudaFree(a));CU(cudaFree(b));
  }
  cublasHandle_t handle;BL(cublasCreate(&handle));
  for(int n: {2048,4096,8192}){
    size_t elements=(size_t)n*n;__nv_bfloat16 *a,*b;float *c;
    CU(cudaMalloc(&a,elements*2));CU(cudaMalloc(&b,elements*2));CU(cudaMalloc(&c,elements*4));
    init_bf<<<680,256>>>(a,elements);init_bf<<<680,256>>>(b,elements);
    float alpha=1,beta=0;
    auto run=[&](){BL(cublasGemmEx(handle,CUBLAS_OP_N,CUBLAS_OP_N,n,n,n,&alpha,a,CUDA_R_16BF,n,b,CUDA_R_16BF,n,&beta,c,CUDA_R_32F,n,CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT_TENSOR_OP));};
    for(int i=0;i<10;i++)run();CU(cudaEventRecord(start));for(int i=0;i<300;i++)run();CU(cudaEventRecord(stop));CU(cudaEventSynchronize(stop));
    float ms;CU(cudaEventElapsedTime(&ms,start,stop));std::vector<float> out(elements);CU(cudaMemcpy(out.data(),c,elements*4,cudaMemcpyDeviceToHost));bool ok=true;for(float x:out)if(x!=n){ok=false;break;}
    printf("{\"test\":\"bf16_gemm\",\"n\":%d,\"tflops\":%.4f,\"milliseconds\":%.3f,\"correct\":%s}\n",n,2.0*n*n*n*300/ms/1e9,ms,ok?"true":"false");fflush(stdout);if(!ok)return 5;
    CU(cudaFree(a));CU(cudaFree(b));CU(cudaFree(c));
  }
  BL(cublasDestroy(handle));return 0;
}
