// Supplemental precision checks. No GPU configuration writes.
#include <cuda_runtime.h>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

#define CU(x) do { auto e=(x); if(e!=cudaSuccess) { \
  std::fprintf(stderr,"CUDA: %s\n",cudaGetErrorString(e)); std::exit(2); } } while(0)

template<int Mode> __global__ void probe(float *out, unsigned a, unsigned b,
                                       unsigned seed, int repeats) {
  unsigned d[4]={seed,seed,seed,seed};
  if constexpr(Mode==2) {
    const float af=__uint_as_float(a),bf=__uint_as_float(b);
    asm("cvt.rna.tf32.f32 %0, %1;" : "=r"(a) : "f"(af));
    asm("cvt.rna.tf32.f32 %0, %1;" : "=r"(b) : "f"(bf));
  }
  for(int n=0;n<repeats;n++) {
    if constexpr(Mode==0) {
      asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.f16.f16.f32 "
        "{%0,%1,%2,%3}, {%4,%4,%4,%4}, {%5,%5}, {%0,%1,%2,%3};"
        : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(b));
    } else if constexpr(Mode==1) {
      asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.bf16.bf16.f32 "
        "{%0,%1,%2,%3}, {%4,%4,%4,%4}, {%5,%5}, {%0,%1,%2,%3};"
        : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(b));
    } else {
      asm volatile("mma.sync.aligned.m16n8k8.row.col.f32.tf32.tf32.f32 "
        "{%0,%1,%2,%3}, {%4,%4,%4,%4}, {%5,%5}, {%0,%1,%2,%3};"
        : "+r"(d[0]),"+r"(d[1]),"+r"(d[2]),"+r"(d[3]) : "r"(a),"r"(b));
    }
  }
  #pragma unroll
  for(int i=0;i<4;i++) out[threadIdx.x*4+i]=__uint_as_float(d[i]);
}

static unsigned bits(float f) { unsigned u; std::memcpy(&u,&f,4); return u; }
template<int M> static void check(const char *name,unsigned a,unsigned b,
                                 float seed,int repeats,double av,double bv) {
  float *device; CU(cudaMalloc(&device,128*4*sizeof(float)));
  probe<M><<<1,128>>>(device,a,b,bits(seed),repeats); CU(cudaGetLastError());
  float output[128*4]; CU(cudaMemcpy(output,device,sizeof(output),cudaMemcpyDeviceToHost));
  const double exact=double(seed)+repeats*(M==2?8:16)*av*bv;
  if(double(float(exact))!=exact) { std::fprintf(stderr,"Bad test expectation\n"); std::exit(3); }
  for(float value:output) if(!std::isfinite(value)||double(value)!=exact) {
    std::fprintf(stderr,"%s got %.12g expected %.12g\n",name,double(value),exact); std::exit(4);
  }
  std::printf("{\"test\":\"format_sentinel\",\"case\":\"%s\",\"elements\":512,\"expected\":%.12g,\"observed\":%.12g,\"errors\":0}\n",
              name,exact,double(output[0]));
  CU(cudaFree(device));
}

int main() {
  cudaDeviceProp p; CU(cudaGetDeviceProperties(&p,0));
  if(p.major<8) return 1;
  std::printf("{\"test\":\"device\",\"name\":\"%s\",\"cc\":\"%d.%d\"}\n",p.name,p.major,p.minor);
  // Small increments reject FP16 accumulation; precision cases reject FP8
  // input substitution. Range cases also reject conversion through FP16.
  check<0>("fp16_small_increments",0x24002400,0x24002400,1024,257,1.0/64,1.0/64);
  check<0>("fp16_mantissa",0x3c013c01,0x24002400,128,257,1.0+1.0/1024,1.0/64);
  check<1>("bf16_small_increments",0x3c803c80,0x3c803c80,1024,257,1.0/64,1.0/64);
  check<1>("bf16_mantissa",0x3f813f81,0x3c803c80,1024,257,1.0+1.0/128,1.0/64);
  check<1>("bf16_range",0x47804780,0x37803780,0,7,65536,1.0/65536);
  check<2>("tf32_small_increments",0x3c800000,0x3c800000,1024,257,1.0/64,1.0/64);
  check<2>("tf32_mantissa",0x3f802000,0x3c800000,128,257,1.0+1.0/1024,1.0/64);
  check<2>("tf32_range",0x47800000,0x37800000,0,7,65536,1.0/65536);
}
