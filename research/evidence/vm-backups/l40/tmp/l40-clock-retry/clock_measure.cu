#include <cuda_runtime.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <dlfcn.h>
#include <unistd.h>
#define CU(x) do{cudaError_t e=(x);if(e){fprintf(stderr,"CUDA %s\n",cudaGetErrorString(e));return 2;}}while(0)
__device__ unsigned long long ticks(){unsigned long long x;asm volatile("mov.u64 %0, %%clock64;":"=l"(x));return x;}
__device__ unsigned long long ns(){unsigned long long x;asm volatile("mov.u64 %0, %%globaltimer;":"=l"(x));return x;}
__global__ void measure(unsigned long long *out){
 unsigned long long t0=ns(),c0=ticks(),t;
 do{t=ns();}while(t-t0<50000000ull);
 unsigned long long c1=ticks();
 if(threadIdx.x==0){out[0]=c1-c0;out[1]=t-t0;}
}
int main(int argc,char**argv){
 bool observe=argc>1 && std::strcmp(argv[1],"observe")==0;
 int clock=argc>1?atoi(argv[1]):0,delta=argc>2?atoi(argv[2]):0;
 void *lib=dlopen("libnvidia-ml.so.1",RTLD_NOW),*h=nullptr;
 auto init=(int(*)())dlsym(lib,"nvmlInit_v2");auto handle=(int(*)(unsigned,void**))dlsym(lib,"nvmlDeviceGetHandleByIndex_v2");
 auto set=(int(*)(void*,unsigned,unsigned))dlsym(lib,"nvmlDeviceSetGpuLockedClocks");
 auto reset=(int(*)(void*))dlsym(lib,"nvmlDeviceResetGpuLockedClocks");
 auto off=(int(*)(void*,int))dlsym(lib,"nvmlDeviceSetGpcClkVfOffset");
 auto info=(int(*)(void*,unsigned,unsigned*))dlsym(lib,"nvmlDeviceGetClockInfo");
 auto getoff=(int(*)(void*,int*))dlsym(lib,"nvmlDeviceGetGpcClkVfOffset");
 if(init()||handle(0,&h))return 1;
 CU(cudaSetDevice(0));unsigned long long *d,host[2];CU(cudaMalloc(&d,sizeof(host)));
 int os=observe?-1:off(h,delta),cs=observe?-1:(clock?set(h,clock,clock):reset(h));
 usleep(500000);int actualoff=0;int gos=getoff(h,&actualoff);
 printf("{\"request_mhz\":%d,\"offset_mhz\":%d,\"set_clock_status\":%d,\"set_offset_status\":%d,\"get_offset_status\":%d,\"offset_readback\":%d}\n",clock,delta,cs,os,gos,actualoff);fflush(stdout);
 for(int i=0;i<6;i++){
  measure<<<1,32>>>(d);CU(cudaGetLastError());CU(cudaMemcpy(host,d,sizeof(host),cudaMemcpyDeviceToHost));
  unsigned sm=0;int r=info(h,1,&sm);
  printf("{\"sample\":%d,\"measured_sm_mhz\":%.3f,\"nvml_mhz\":%u,\"nvml_status\":%d}\n",i,1000.*host[0]/host[1],sm,r);fflush(stdout);
 }
 if(!observe){off(h,0);reset(h);}CU(cudaFree(d));((int(*)())dlsym(lib,"nvmlShutdown"))();
}
