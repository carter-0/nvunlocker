#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <cublas_v2.h>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>

#define CU(x) do { auto s=(x); if(s!=cudaSuccess){fprintf(stderr,"CUDA %s:%d: %s\n",__FILE__,__LINE__,cudaGetErrorString(s));exit(2);} }while(0)
#define BL(x) do { auto s=(x); if(s!=CUBLAS_STATUS_SUCCESS){fprintf(stderr,"CUBLAS %s:%d: %d\n",__FILE__,__LINE__,int(s));exit(3);} }while(0)

static float val(size_t i, unsigned salt) {
    uint32_t x=uint32_t(i)^salt; x^=x>>16; x*=0x7feb352dU;
    x^=x>>15; x*=0x846ca68bU; x^=x>>16;
    return float(int(x%17)-8)/16.0f;
}

template<bool F32> __global__ void direct_mma(float *out, int iters) {
    const unsigned b=0x24002400U; // two FP16 values 2^-6, bounded accumulation
    unsigned d[4][4] = {};
    for(int k=0;k<iters;k++) {
        #pragma unroll
        for(int j=0;j<4;j++) {
            const unsigned a=0x24002400U+unsigned(j)*0x04000400U;
            if constexpr(F32) {
                asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.f16.f16.f32 "
                  "{%0,%1,%2,%3}, {%4,%5,%6,%7}, {%8,%9}, {%0,%1,%2,%3};"
                  : "+r"(d[j][0]),"+r"(d[j][1]),"+r"(d[j][2]),"+r"(d[j][3])
                  : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
            } else {
                asm volatile("mma.sync.aligned.m16n8k16.row.col.f16.f16.f16.f16 "
                  "{%0,%1}, {%2,%3,%4,%5}, {%6,%7}, {%0,%1};"
                  : "+r"(d[j][0]),"+r"(d[j][1])
                  : "r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
            }
            // Keep both accumulator types finite and identical: restart every 256 MMAs.
            if((k&255)==255) {
                #pragma unroll
                for(int m=0;m<4;m++) d[j][m]=0;
            }
        }
    }
    const size_t tid=size_t(blockIdx.x)*blockDim.x+threadIdx.x;
    float sum=0;
    #pragma unroll
    for(int j=0;j<4;j++) sum+=F32 ? __uint_as_float(d[j][0]) : __half2float(__ushort_as_half(d[j][0]&65535));
    out[tid]=sum;
}

template<bool F32> void bench_direct(int sms) {
    const int blocks=sms*8, threads=128, iters=4095;
    float *out; CU(cudaMalloc(&out, size_t(blocks)*threads*sizeof(float)));
    cudaEvent_t start,stop; CU(cudaEventCreate(&start)); CU(cudaEventCreate(&stop));
    for(int i=0;i<3;i++){direct_mma<F32><<<blocks,threads>>>(out,iters);CU(cudaGetLastError());}
    CU(cudaDeviceSynchronize());
    std::vector<float> times;
    for(int i=0;i<11;i++){
        CU(cudaEventRecord(start)); direct_mma<F32><<<blocks,threads>>>(out,iters);
        CU(cudaGetLastError()); CU(cudaEventRecord(stop)); CU(cudaEventSynchronize(stop));
        float ms;CU(cudaEventElapsedTime(&ms,start,stop));times.push_back(ms);
    }
    std::sort(times.begin(),times.end());
    std::vector<float> got(size_t(blocks)*threads);CU(cudaMemcpy(got.data(),out,got.size()*sizeof(float),cudaMemcpyDeviceToHost));
    double maxerr=0; const double expected=255.0*15.0/256.0;
    for(float v:got) {if(!std::isfinite(v))exit(4);maxerr=std::max(maxerr,std::abs(double(v)-expected));}
    double ops=double(blocks)*(threads/32)*iters*4*4096;
    printf("{\"test\":\"direct_mma\",\"accum\":\"%s\",\"median_ms\":%.6f,\"tflops\":%.4f,\"max_abs_error\":%.9g}\n",F32?"fp32":"fp16",times[5],ops/(times[5]*1e9),maxerr);
    if(maxerr>1e-6)exit(5);
    CU(cudaEventDestroy(start));CU(cudaEventDestroy(stop));CU(cudaFree(out));
}

void bench_gemm(cublasHandle_t h, int n, bool f32) {
    const size_t count=size_t(n)*n;
    std::vector<__half> a(count),b(count);
    for(size_t i=0;i<count;i++){a[i]=__float2half(val(i,123));b[i]=__float2half(val(i,456));}
    __half *da,*db;void *dc;
    CU(cudaMalloc(&da,count*sizeof(__half)));CU(cudaMalloc(&db,count*sizeof(__half)));
    CU(cudaMalloc(&dc,count*(f32?sizeof(float):sizeof(__half))));
    CU(cudaMemcpy(da,a.data(),count*sizeof(__half),cudaMemcpyHostToDevice));
    CU(cudaMemcpy(db,b.data(),count*sizeof(__half),cudaMemcpyHostToDevice));
    float alpha=1,beta=0;__half ah=__float2half(1),bh=__float2half(0);
    BL(cublasSetMathMode(h,f32?CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION:CUBLAS_DEFAULT_MATH));
    auto run=[&](){BL(cublasGemmEx(h,CUBLAS_OP_N,CUBLAS_OP_N,n,n,n,
       f32?(const void*)&alpha:(const void*)&ah,da,CUDA_R_16F,n,db,CUDA_R_16F,n,
       f32?(const void*)&beta:(const void*)&bh,dc,f32?CUDA_R_32F:CUDA_R_16F,n,
       f32?CUBLAS_COMPUTE_32F:CUBLAS_COMPUTE_16F,CUBLAS_GEMM_DEFAULT_TENSOR_OP));};
    for(int i=0;i<5;i++)run(); CU(cudaDeviceSynchronize());
    cudaEvent_t start,stop; CU(cudaEventCreate(&start));CU(cudaEventCreate(&stop));
    std::vector<float>times;
    for(int i=0;i<15;i++){CU(cudaEventRecord(start));run();CU(cudaEventRecord(stop));CU(cudaEventSynchronize(stop));float ms;CU(cudaEventElapsedTime(&ms,start,stop));times.push_back(ms);}
    std::sort(times.begin(),times.end());
    std::vector<float> cf(f32?count:0);std::vector<__half> ch(f32?0:count);
    CU(cudaMemcpy(f32?(void*)cf.data():(void*)ch.data(),dc,count*(f32?sizeof(float):sizeof(__half)),cudaMemcpyDeviceToHost));
    double maxerr=0;uint64_t hash=1469598103934665603ULL;
    const auto *bytes=(const unsigned char*)(f32?(void*)cf.data():(void*)ch.data());
    for(size_t i=0;i<count*(f32?sizeof(float):sizeof(__half));i++){hash^=bytes[i];hash*=1099511628211ULL;}
    for(int s=0;s<128;s++){
      int row=(s*997+17)%n,col=(s*811+29)%n;double ref=0;
      for(int k=0;k<n;k++)ref+=double(val(size_t(row)+size_t(k)*n,123))*val(size_t(k)+size_t(col)*n,456);
      float got=f32?cf[size_t(row)+size_t(col)*n]:__half2float(ch[size_t(row)+size_t(col)*n]);
      if(!std::isfinite(got))exit(6);maxerr=std::max(maxerr,std::abs(double(got)-ref));
    }
    printf("{\"test\":\"cublas_gemm\",\"n\":%d,\"accum\":\"%s\",\"median_ms\":%.6f,\"tflops\":%.4f,\"max_abs_error_128_samples\":%.9g,\"hash\":\"%016llx\"}\n",n,f32?"fp32":"fp16",times[7],2.0*n*n*n/(times[7]*1e9),maxerr,(unsigned long long)hash);
    if(f32 && maxerr>0.001)exit(7);
    CU(cudaFree(da));CU(cudaFree(db));CU(cudaFree(dc));CU(cudaEventDestroy(start));CU(cudaEventDestroy(stop));
}

int main(){
    CU(cudaSetDevice(0));cudaDeviceProp p;CU(cudaGetDeviceProperties(&p,0));
    int driver,runtime;CU(cudaDriverGetVersion(&driver));CU(cudaRuntimeGetVersion(&runtime));
    printf("{\"gpu\":\"%s\",\"sm\":%d,\"cc\":\"%d.%d\",\"driver\":%d,\"runtime\":%d}\n",p.name,p.multiProcessorCount,p.major,p.minor,driver,runtime);
    if(p.major!=12||p.minor!=0){fprintf(stderr,"Expected GB202 sm_120\n");return 8;}
    bench_direct<false>(p.multiProcessorCount);bench_direct<true>(p.multiProcessorCount);
    cublasHandle_t h;BL(cublasCreate(&h));int ver;BL(cublasGetVersion(h,&ver));printf("{\"cublas\":%d}\n",ver);
    for(int n:{2048,4096,8192}){bench_gemm(h,n,false);bench_gemm(h,n,true);}
    BL(cublasDestroy(h));return 0;
}
