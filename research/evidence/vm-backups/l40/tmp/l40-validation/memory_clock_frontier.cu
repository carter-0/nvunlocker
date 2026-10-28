#include "memory_probe_support.cuh"
__global__ void verify_memory(const uint4*data,size_t n,unsigned long long*errors){
 unsigned count=0;
 for(size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;i<n;i+=size_t(blockDim.x)*gridDim.x){
  unsigned x=unsigned(i)*1664525u+1013904223u;uint4 v=data[i];
  count+=v.x!=x||v.y!=(x^0x1234abcdu)||v.z!=x*1664525u||v.w!=x*69069u;
 }
 if(count)atomicAdd(errors,(unsigned long long)count);
}
int main(){
 CU(cudaSetDevice(0));Management mg;MemoryProbe mem;
 auto offset=(int(*)(void*,int))dlsym(mg.so,"nvmlDeviceSetMemClkVfOffset");
 auto current=(int(*)(void*,unsigned,unsigned*))dlsym(mg.so,"nvmlDeviceGetClockInfo");
 unsigned long long*errors;CU(cudaMalloc(&errors,sizeof(*errors)));
 for(int delta:{0,100,250,0}){
  int rc=offset(mg.device,delta);std::printf("{\"test\":\"memory_offset\",\"mhz\":%d,\"status\":%d}\n",delta,rc);std::fflush(stdout);
  if(rc)continue;usleep(500000);std::string phase="memoffset"+std::to_string(delta);
  for(int i=0;i<2;i++)mem.run(phase.c_str(),size_t(1)<<25);
  CU(cudaMemset(errors,0,sizeof(*errors)));verify_memory<<<1136,256>>>(mem.b,size_t(1)<<25,errors);CU(cudaDeviceSynchronize());
  unsigned long long bad=0;CU(cudaMemcpy(&bad,errors,sizeof(bad),cudaMemcpyDeviceToHost));
  unsigned mhz=0;int cr=current(mg.device,2,&mhz);
  std::printf("{\"test\":\"memory_check\",\"phase\":\"%s\",\"clock_status\":%d,\"memory_mhz\":%u,\"bytes\":%zu,\"bad_uint4\":%llu}\n",phase.c_str(),cr,mhz,size_t(1)<<29,bad);std::fflush(stdout);
  if(bad||!mg.check(phase.c_str())){offset(mg.device,0);return 91;}
 }
 offset(mg.device,0);CU(cudaDeviceReset());return 0;
}
