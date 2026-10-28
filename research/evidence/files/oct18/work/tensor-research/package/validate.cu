#define main original_probe_main
#include "tensor_probe.cu"
#undef main
#include <chrono>

// Independent scalar FP64 reference, with no Tensor Core instructions.
__global__ void reference(const __half *a,const __half *b,float *ref,int m,int n,int k,bool ta,bool tb,float alpha) {
    int r=blockIdx.x*blockDim.x+threadIdx.x, c=blockIdx.y*blockDim.y+threadIdx.y;
    if(r>=m||c>=n)return;
    double sum=0;
    for(int i=0;i<k;i++)sum+=double(__half2float(a[ta?i+r*k:r+i*m]))*double(__half2float(b[tb?c+i*n:i+c*k]));
    ref[r+c*m]=float(alpha*sum);
}

void varied(cublasHandle_t h) {
    const int shapes[][3]={{17,31,19},{63,65,127},{128,256,511},{257,259,513},{512,384,1024}};
    size_t checked=0;
    for(auto &s:shapes)for(int trans=0;trans<4;trans++) {
        int m=s[0],n=s[1],k=s[2];bool ta=trans&1,tb=trans&2;
        std::vector<__half>a(m*k),b(k*n);
        for(size_t i=0;i<a.size();i++)a[i]=__float2half(val(i,129+trans));
        for(size_t i=0;i<b.size();i++)b[i]=__float2half(val(i,531+trans));
        __half *da,*db;float *dc,*dr;
        CU(cudaMalloc(&da,a.size()*2));CU(cudaMalloc(&db,b.size()*2));
        CU(cudaMalloc(&dc,size_t(m)*n*4));CU(cudaMalloc(&dr,size_t(m)*n*4));
        CU(cudaMemcpy(da,a.data(),a.size()*2,cudaMemcpyHostToDevice));CU(cudaMemcpy(db,b.data(),b.size()*2,cudaMemcpyHostToDevice));
        float alpha=trans&1?-0.5f:1.0f,beta=0;
        BL(cublasGemmEx(h,ta?CUBLAS_OP_T:CUBLAS_OP_N,tb?CUBLAS_OP_T:CUBLAS_OP_N,m,n,k,&alpha,da,CUDA_R_16F,ta?k:m,db,CUDA_R_16F,tb?n:k,&beta,dc,CUDA_R_32F,m,CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT_TENSOR_OP));
        reference<<<dim3((m+15)/16,(n+15)/16),dim3(16,16)>>>(da,db,dr,m,n,k,ta,tb,alpha);
        CU(cudaGetLastError());CU(cudaDeviceSynchronize());
        std::vector<float> got(size_t(m)*n),ref(got.size());
        CU(cudaMemcpy(got.data(),dc,got.size()*4,cudaMemcpyDeviceToHost));CU(cudaMemcpy(ref.data(),dr,ref.size()*4,cudaMemcpyDeviceToHost));
        double err=0;
        for(size_t i=0;i<got.size();i++){if(!std::isfinite(got[i]))exit(11);err=std::max(err,std::abs(double(got[i])-ref[i]));}
        printf("{\"test\":\"full_matrix_reference\",\"m\":%d,\"n\":%d,\"k\":%d,\"trans\":%d,\"elements\":%zu,\"max_abs_error\":%.9g}\n",m,n,k,trans,got.size(),err);fflush(stdout);
        if(err!=0)exit(12);checked+=got.size();
        CU(cudaFree(da));CU(cudaFree(db));CU(cudaFree(dc));CU(cudaFree(dr));
    }
    printf("{\"test\":\"full_matrix_summary\",\"cases\":20,\"elements_checked\":%zu,\"errors\":0}\n",checked);
}

void sustained(cublasHandle_t h,int seconds) {
    const int n=4096;size_t count=size_t(n)*n;
    std::vector<__half>a(count),b(count);
    for(size_t i=0;i<count;i++){a[i]=__float2half(val(i,123));b[i]=__float2half(val(i,456));}
    __half *da,*db;float *dc;
    CU(cudaMalloc(&da,count*2));CU(cudaMalloc(&db,count*2));CU(cudaMalloc(&dc,count*4));
    CU(cudaMemcpy(da,a.data(),count*2,cudaMemcpyHostToDevice));CU(cudaMemcpy(db,b.data(),count*2,cudaMemcpyHostToDevice));
    float alpha=1,beta=0;
    auto run=[&](){BL(cublasGemmEx(h,CUBLAS_OP_N,CUBLAS_OP_N,n,n,n,&alpha,da,CUDA_R_16F,n,db,CUDA_R_16F,n,&beta,dc,CUDA_R_32F,n,CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT_TENSOR_OP));};
    run();CU(cudaDeviceSynchronize());
    std::vector<float> expected(count),got(count);CU(cudaMemcpy(expected.data(),dc,count*4,cudaMemcpyDeviceToHost));
    uint64_t hash=1469598103934665603ULL;
    for(size_t i=0;i<count*4;i++){hash^=((unsigned char*)expected.data())[i];hash*=1099511628211ULL;}
    if(hash!=0x49def64b57a40161ULL){fprintf(stderr,"Baseline output hash mismatch\n");exit(13);}
    auto start=std::chrono::steady_clock::now();double elapsed=0;size_t iterations=0,checks=0;
    do {
        for(int i=0;i<1000;i++)run();CU(cudaDeviceSynchronize());iterations+=1000;
        CU(cudaMemcpy(got.data(),dc,count*4,cudaMemcpyDeviceToHost));
        for(size_t i=0;i<count;i++)if(!std::isfinite(got[i])||got[i]!=expected[i]){fprintf(stderr,"Sustained output changed at %zu\n",i);exit(14);}
        checks++;
        elapsed=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
    } while(elapsed<seconds);
    printf("{\"test\":\"sustained_fp32_accumulation\",\"seconds\":%.3f,\"gemms\":%zu,\"full_output_checks\":%zu,\"errors\":0,\"hash\":\"%016llx\"}\n",elapsed,iterations,checks,(unsigned long long)hash);fflush(stdout);
    CU(cudaFree(da));CU(cudaFree(db));CU(cudaFree(dc));
}
int main(){CU(cudaSetDevice(0));cublasHandle_t h;BL(cublasCreate(&h));BL(cublasSetMathMode(h,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));varied(h);sustained(h,120);varied(h);BL(cublasDestroy(h));return 0;}
