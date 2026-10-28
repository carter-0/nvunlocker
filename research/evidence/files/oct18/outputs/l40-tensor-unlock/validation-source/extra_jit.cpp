#include <cuda.h>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <cstring>
#include <fstream>
#include <sstream>
#define CU(x) do{auto e=(x);if(e){const char*s;cuGetErrorName(e,&s);fprintf(stderr,"CUDA %s:%d %s\n",__FILE__,__LINE__,s);exit(2);}}while(0)
int main(){
 CU(cuInit(0));CUdevice dev;CU(cuDeviceGet(&dev,0));int sms;CU(cuDeviceGetAttribute(&sms,CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT,dev));
 CUcontext ctx;CU(cuCtxCreate(&ctx,0,dev));
 std::ifstream in("extra_types.ptx");std::stringstream ss;ss<<in.rdbuf();std::string ptx=ss.str();
 auto pos=ptx.find(".version 8.2");if(pos!=std::string::npos)ptx.replace(pos,12,".version 8.4");
 char log[16384]={};CUjit_option opts[]={CU_JIT_ERROR_LOG_BUFFER,CU_JIT_ERROR_LOG_BUFFER_SIZE_BYTES};void* vals[]={log,(void*)sizeof(log)};
 CUmodule mod;auto result=cuModuleLoadDataEx(&mod,ptx.c_str(),2,opts,vals);if(result){fprintf(stderr,"PTX JIT: %s\n",log);CU(result);}
 const int blocks=sms*8,iters=8191;size_t count=size_t(blocks)*128*16;CUdeviceptr out;CU(cuMemAlloc(&out,count*4));
 const char*names[]={"fp8_e4m3_f32","int8_s32","int4_s32","fp32_scalar"};
 for(int mode=0;mode<4;mode++){
  char fn[80];snprintf(fn,sizeof(fn),"_Z6kernelILi%dEEvPji",mode);CUfunction f;CU(cuModuleGetFunction(&f,mod,fn));
  int n=iters;void* args[]={&out,&n};auto launch=[&](){CU(cuLaunchKernel(f,blocks,1,1,128,1,1,0,0,args,0));};
  launch();CU(cuCtxSynchronize());CUevent a,b;CU(cuEventCreate(&a,0));CU(cuEventCreate(&b,0));std::vector<float> times;
  for(int r=0;r<7;r++){CU(cuEventRecord(a,0));launch();CU(cuEventRecord(b,0));CU(cuEventSynchronize(b));float ms;CU(cuEventElapsedTime(&ms,a,b));times.push_back(ms);}
  std::vector<unsigned> got(count);CU(cuMemcpyDtoH(got.data(),out,count*4));
  for(size_t i=0;i<count;i++){
   int j=(i/4)%4;unsigned expect;
   if(mode==0){float v=float(iters)*(1<<j)/128.0f;memcpy(&expect,&v,4);}
   else if(mode==3){float v=i%4==0?float(iters)*(j+1)/1024.0f:0;memcpy(&expect,&v,4);}
   else expect=iters*(mode==1?32:64)*(j+1);
   if(got[i]!=expect){fprintf(stderr,"mode%d mismatch%zu got%08x expected%08x\n",mode,i,got[i],expect);return 3;}
  }
  std::sort(times.begin(),times.end());double ops=mode==3?double(blocks)*128*iters*4*2:double(blocks)*4*iters*4*(mode==2?16384:8192);
  printf("{\"type\":\"%s\",\"dense_teraops\":%.6f,\"median_ms\":%.6f,\"checked_elements\":%zu,\"errors\":0}\n",names[mode],ops/(times[3]*1e9),times[3],count);fflush(stdout);
  CU(cuEventDestroy(a));CU(cuEventDestroy(b));
 }
 CU(cuMemFree(out));CU(cuModuleUnload(mod));CU(cuCtxDestroy(ctx));
}
