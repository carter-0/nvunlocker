// Stock CUTLASS SparseGemm on 2:4 BF16 input, FP32 accumulation/output.
// Uses the same public construction pattern as NVIDIA CUTLASS example 15.
#include <cuda_runtime.h>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include "cutlass/gemm/device/gemm_sparse.h"
#include "cutlass/util/host_tensor.h"
#include "cutlass/util/host_reorder.h"
#include "cutlass/util/host_uncompress.h"
#include "cutlass/util/reference/host/tensor_fill.h"
#define CU(x) do{auto e=(x);if(e!=cudaSuccess){fprintf(stderr,"CUDA %d: %s\n",__LINE__,cudaGetErrorString(e));exit(2);}}while(0)
#define CK(x) do{auto e=(x);if(e!=cutlass::Status::kSuccess){fprintf(stderr,"CUTLASS %d: %s\n",__LINE__,cutlassGetStatusString(e));exit(3);}}while(0)
using BF=cutlass::bfloat16_t;
using Row=cutlass::layout::RowMajor;
using Col=cutlass::layout::ColumnMajor;
using Gemm=cutlass::gemm::device::SparseGemm<
  BF,Row,BF,Col,float,Row,float,cutlass::arch::OpClassTensorOp,cutlass::arch::Sm80,
  cutlass::gemm::GemmShape<128,128,64>,cutlass::gemm::GemmShape<64,64,64>,
  cutlass::gemm::GemmShape<16,8,32>,
  cutlass::epilogue::thread::LinearCombination<float,4,float,float>,
  cutlass::gemm::threadblock::GemmIdentityThreadblockSwizzle<>,3>;
float value(size_t i,unsigned salt){uint32_t x=uint32_t(i)^salt;x^=x>>16;x*=0x7feb352dU;x^=x>>15;x*=0x846ca68bU;x^=x>>16;return float(int(x%17)-8)/16.f;}
int main(int argc,char**argv){
  int n=argc>1?atoi(argv[1]):4096;if(n<128||n>8192||n%128)return 1;
  using E=Gemm::ElementE;using EL=Gemm::LayoutE;
  cutlass::gemm::GemmCoord size(n,n,n);
  cutlass::HostTensor<BF,Row>a({n,n/2}),full({n,n});
  cutlass::HostTensor<BF,Col>b({n,n});
  cutlass::HostTensor<float,Row>c({n,n}),d({n,n});
  int ecols=n/2/Gemm::kElementsPerElementE;
  cutlass::HostTensor<E,Row>e({n,ecols});
  cutlass::HostTensor<E,EL>ordered({n,ecols});
  for(size_t i=0;i<size_t(n)*n/2;i++)a.host_data()[i]=BF(value(i,123));
  for(size_t i=0;i<size_t(n)*n;i++){b.host_data()[i]=BF(value(i,456));c.host_data()[i]=0;d.host_data()[i]=0;}
  cutlass::reference::host::TensorFillRandomSparseMeta(e.host_view(),789,Gemm::kMetaSizeInBits);
  cutlass::reorder_meta(ordered.host_ref(),e.host_ref(),{n,n,ecols});
  cutlass::uncompress(full.host_ref(),a.host_ref(),e.host_ref(),n,n);
  a.sync_device();b.sync_device();c.sync_device();d.sync_device();ordered.sync_device();
  Gemm::Arguments args{size,a.device_ref(),b.device_ref(),c.device_ref(),d.device_ref(),ordered.device_ref(),{1.f,0.f},1};
  cutlass::device_memory::allocation<uint8_t>workspace(Gemm::get_workspace_size(args));
  Gemm op;CK(op.can_implement(args));CK(op.initialize(args,workspace.get()));
  for(int i=0;i<20;i++)CK(op());CU(cudaDeviceSynchronize());
  cudaEvent_t begin,end;CU(cudaEventCreate(&begin));CU(cudaEventCreate(&end));
  std::vector<float> times;
  for(int rep=0;rep<7;rep++){
    CU(cudaEventRecord(begin));for(int i=0;i<100;i++)CK(op());CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));
    float ms;CU(cudaEventElapsedTime(&ms,begin,end));times.push_back(ms/100);
  }
  std::sort(times.begin(),times.end());float ms=times[times.size()/2];
  d.sync_host();uint64_t hash=1469598103934665603ULL;
  for(size_t i=0;i<size_t(n)*n;i++){uint32_t bits;float f=d.host_data()[i];if(!std::isfinite(f))return 4;memcpy(&bits,&f,4);hash=(hash^bits)*1099511628211ULL;}
  double maxerr=0;
  for(int i=0;i<512;i++){
    int r=(i*997+17)%n,col=(i*811+29)%n;double ref=0;
    for(int k=0;k<n;k++)ref+=double(float(full.host_view().at({r,k})))*float(b.host_view().at({k,col}));
    maxerr=std::max(maxerr,std::abs(double(d.host_view().at({r,col}))-ref));
  }
  printf("{\"kind\":\"sparse_bf16_gemm\",\"n\":%d,\"accum\":\"fp32\",\"output\":\"fp32\",\"ms\":%.6f,\"dense_equivalent_tflops\":%.3f,\"reference_elements\":512,\"max_error\":%.9g,\"output_hash\":\"%016llx\"}\n",n,ms,2.*n*n*n/(ms*1e9),maxerr,(unsigned long long)hash);
  CU(cudaEventDestroy(begin));CU(cudaEventDestroy(end));return maxerr==0?0:5;
}
