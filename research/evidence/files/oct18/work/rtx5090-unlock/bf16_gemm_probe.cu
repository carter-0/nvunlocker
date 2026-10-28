#include <cuda_runtime.h>
#include <cuda_bf16.h>
#include <cublas_v2.h>
#include <cublasLt.h>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <cstdio>
#include <cstdlib>
#include <vector>
#define CU(x) do { auto e=(x); if(e!=cudaSuccess){fprintf(stderr,"CUDA %d: %s\n",__LINE__,cudaGetErrorString(e));exit(2);} } while(0)
#define BL(x) do { auto e=(x); if(e!=CUBLAS_STATUS_SUCCESS){fprintf(stderr,"BLAS %d: %d\n",__LINE__,int(e));exit(3);} } while(0)
__host__ __device__ float value(size_t i,unsigned salt){uint32_t x=uint32_t(i)^salt;x^=x>>16;x*=0x7feb352dU;x^=x>>15;x*=0x846ca68bU;x^=x>>16;return float(int(x%17)-8)/16.f;}
__global__ void init(__nv_bfloat16*a,__nv_bfloat16*b,size_t n){size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;if(i<n){a[i]=__float2bfloat16(value(i,123));b[i]=__float2bfloat16(value(i,456));}}
__global__ void precision(float*out,bool range){unsigned d[4];for(int i=0;i<4;i++)d[i]=range?0:0x44800000;
 unsigned a=range?0x67806780:0x3c803c80,b=range?0x17801780:0x3c803c80;
 for(int j=0;j<257;j++)asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.bf16.bf16.f32 {%0,%1,%2,%3},{%4,%5,%6,%7},{%8,%9},{%0,%1,%2,%3};": "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]):"r"(a),"r"(a),"r"(a),"r"(a),"r"(b),"r"(b));
 for(int i=0;i<4;i++)out[threadIdx.x*4+i]=__uint_as_float(d[i]);}

template<class Run> float timing(Run run,int repeats,int batch){cudaEvent_t a,b;CU(cudaEventCreate(&a));CU(cudaEventCreate(&b));std::vector<float> ts;
 for(int j=0;j<repeats;j++){CU(cudaEventRecord(a));for(int i=0;i<batch;i++)BL(run());CU(cudaEventRecord(b));CU(cudaEventSynchronize(b));float ms;CU(cudaEventElapsedTime(&ms,a,b));ts.push_back(ms/batch);}
 CU(cudaEventDestroy(a));CU(cudaEventDestroy(b));std::sort(ts.begin(),ts.end());return ts[ts.size()/2];}

void check(void*c,int n,bool f32,const char*method,float ms,int algo,int candidates){
 const int samples=n==256?n*n:128;double maxerr=0;uint64_t hash=1469598103934665603ULL;
 std::vector<float> small_f(f32&&n==256?samples:0);std::vector<__nv_bfloat16> small_b(!f32&&n==256?samples:0);
 if(n==256)CU(cudaMemcpy(f32?(void*)small_f.data():(void*)small_b.data(),c,size_t(samples)*(f32?4:2),cudaMemcpyDeviceToHost));
 // Full small matrix; independent FP64 references for sampled large outputs.
 for(int s=0;s<samples;s++){int r=n==256?s%n:(s*997+17)%n,col=n==256?s/n:(s*811+29)%n;double ref=0;
   for(int k=0;k<n;k++)ref+=double(value(size_t(r)+size_t(k)*n,123))*value(size_t(k)+size_t(col)*n,456);
   float got;uint32_t bits=0;
   if(f32){if(n==256)got=small_f[s];else CU(cudaMemcpy(&got,static_cast<float*>(c)+r+size_t(col)*n,4,cudaMemcpyDeviceToHost));memcpy(&bits,&got,4);}
   else{__nv_bfloat16 v;if(n==256)v=small_b[s];else CU(cudaMemcpy(&v,static_cast<__nv_bfloat16*>(c)+r+size_t(col)*n,2,cudaMemcpyDeviceToHost));got=__bfloat162float(v);ref=__bfloat162float(__float2bfloat16(float(ref)));memcpy(&bits,&v,2);}
   if(!std::isfinite(got)){fprintf(stderr,"nonfinite\n");exit(4);}maxerr=std::max(maxerr,std::abs(double(got)-ref));hash^=bits;hash*=1099511628211ULL;
 }
 printf("{\"test\":\"bf16_gemm\",\"method\":\"%s\",\"n\":%d,\"accum\":\"fp32\",\"output\":\"%s\",\"ms\":%.6f,\"tflops\":%.5f,\"algo\":%d,\"candidates\":%d,\"reference_elements\":%d,\"max_error\":%.9g,\"sample_hash\":\"%016llx\"}\n",method,n,f32?"fp32":"bf16",ms,2.*n*n*n/(ms*1e9),algo,candidates,samples,maxerr,(unsigned long long)hash);fflush(stdout);
 if(maxerr!=0)exit(5);
}

void bench(cublasHandle_t h,cublasLtHandle_t lt,int n,bool f32){size_t count=size_t(n)*n;__nv_bfloat16*a,*b;void*c,*workspace;const size_t workspace_bytes=128UL<<20;
 CU(cudaMalloc(&a,count*2));CU(cudaMalloc(&b,count*2));CU(cudaMalloc(&c,count*(f32?4:2)));CU(cudaMalloc(&workspace,workspace_bytes));
 init<<<(count+255)/256,256>>>(a,b,count);CU(cudaGetLastError());CU(cudaDeviceSynchronize());
 float alpha=1,beta=0;cudaDataType_t output=f32?CUDA_R_32F:CUDA_R_16BF;
 auto standard=[&]{return cublasGemmEx(h,CUBLAS_OP_N,CUBLAS_OP_N,n,n,n,&alpha,a,CUDA_R_16BF,n,b,CUDA_R_16BF,n,&beta,c,output,n,CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT_TENSOR_OP);};
 for(int i=0;i<5;i++)BL(standard());CU(cudaDeviceSynchronize());int batch=n>=8192?3:10;
 float ms=timing(standard,7,batch);check(c,n,f32,"cublas_default",ms,-1,1);
 cublasLtMatmulDesc_t op;cublasLtMatrixLayout_t la,lb,lc;cublasLtMatmulPreference_t pref;
 BL(cublasLtMatmulDescCreate(&op,CUBLAS_COMPUTE_32F,CUDA_R_32F));
 BL(cublasLtMatrixLayoutCreate(&la,CUDA_R_16BF,n,n,n));BL(cublasLtMatrixLayoutCreate(&lb,CUDA_R_16BF,n,n,n));BL(cublasLtMatrixLayoutCreate(&lc,output,n,n,n));
 BL(cublasLtMatmulPreferenceCreate(&pref));BL(cublasLtMatmulPreferenceSetAttribute(pref,CUBLASLT_MATMUL_PREF_MAX_WORKSPACE_BYTES,&workspace_bytes,sizeof(workspace_bytes)));
 cublasLtMatmulHeuristicResult_t algos[32];int returned=0;
 BL(cublasLtMatmulAlgoGetHeuristic(lt,op,la,lb,lc,lc,pref,32,algos,&returned));
 int best=-1,valid=0;float best_ms=INFINITY;
 for(int j=0;j<returned;j++){if(algos[j].state!=CUBLAS_STATUS_SUCCESS)continue;
   uint32_t reduction=0;size_t bytes=0;
   BL(cublasLtMatmulAlgoConfigGetAttribute(&algos[j].algo,CUBLASLT_ALGO_CONFIG_REDUCTION_SCHEME,&reduction,sizeof(reduction),&bytes));
   if(!f32 && reduction!=CUBLASLT_REDUCTION_SCHEME_NONE && reduction!=CUBLASLT_REDUCTION_SCHEME_COMPUTE_TYPE)continue;
   auto run=[&]{return cublasLtMatmul(lt,op,&alpha,a,la,b,lb,&beta,c,lc,c,lc,&algos[j].algo,workspace,workspace_bytes,0);};
   if(run()!=CUBLAS_STATUS_SUCCESS)continue;CU(cudaDeviceSynchronize());valid++;float t=timing(run,3,batch);
   if(t<best_ms){best=j;best_ms=t;}
 }
 if(best>=0){auto run=[&]{return cublasLtMatmul(lt,op,&alpha,a,la,b,lb,&beta,c,lc,c,lc,&algos[best].algo,workspace,workspace_bytes,0);};
  for(int i=0;i<5;i++)BL(run());CU(cudaDeviceSynchronize());float t=timing(run,7,batch);int id=-1;size_t written=0;
  BL(cublasLtMatmulAlgoConfigGetAttribute(&algos[best].algo,CUBLASLT_ALGO_CONFIG_ID,&id,sizeof(id),&written));check(c,n,f32,"cublasLt_tuned",t,id,valid);
 }
 BL(cublasLtMatmulPreferenceDestroy(pref));BL(cublasLtMatrixLayoutDestroy(la));BL(cublasLtMatrixLayoutDestroy(lb));BL(cublasLtMatrixLayoutDestroy(lc));BL(cublasLtMatmulDescDestroy(op));
 CU(cudaFree(a));CU(cudaFree(b));CU(cudaFree(c));CU(cudaFree(workspace));
}
int main(){setbuf(stdout,nullptr);cudaDeviceProp p;CU(cudaGetDeviceProperties(&p,0));if(p.major!=12||p.minor!=0)return 1;
 cublasHandle_t h;cublasLtHandle_t lt;BL(cublasCreate(&h));BL(cublasLtCreate(&lt));BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));
 int version;BL(cublasGetVersion(h,&version));printf("{\"test\":\"device\",\"gpu\":\"%s\",\"sms\":%d,\"cublas\":%d}\n",p.name,p.multiProcessorCount,version);
 float*d;CU(cudaMalloc(&d,512*sizeof(float)));std::vector<float> got(512);
 for(bool range:{false,true}){precision<<<1,128>>>(d,range);CU(cudaGetLastError());CU(cudaMemcpy(got.data(),d,512*4,cudaMemcpyDeviceToHost));float expected=range?4112.f:1025.00390625f;for(float x:got)if(x!=expected)return 6;printf("{\"test\":\"bf16_sentinel\",\"range_test\":%s,\"observed\":%.9f,\"elements\":512,\"pass\":true}\n",range?"true":"false",got[0]);}CU(cudaFree(d));
 for(int n:{256,2048,4096,8192,16384})for(bool f32:{true,false})bench(h,lt,n,f32);
 BL(cublasLtDestroy(lt));BL(cublasDestroy(h));
}
