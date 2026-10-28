#define main legacy_validator_main
#include "correctness_sustained.cu"
#undef main
#include <cuda_bf16.h>
#include <cuda.h>
#include <sys/mman.h>
#include <fcntl.h>
#include <unistd.h>
#include <dlfcn.h>

static std::uint32_t rng(std::uint32_t &x){x^=x<<13;x^=x>>17;x^=x<<5;return x;}
static float asfloat(std::uint32_t b){float f;std::memcpy(&f,&b,4);return f;}
static std::uint32_t asbits(float f){std::uint32_t b;std::memcpy(&b,&f,4);return b;}
struct SampleCase{
 int mode,m,n,k,trans;std::vector<unsigned char> a,b;std::vector<float> af,bf,baseline;std::vector<long double> reference,absum;
 cudaDataType_t type;void* da=nullptr;void* db=nullptr;float* dc=nullptr;float stock_ms=0;
 SampleCase(int kind,int mm,int nn,int kk,int tr):mode(kind),m(mm),n(nn),k(kk),trans(tr){
  type=mode==0?CUDA_R_16F:mode==1?CUDA_R_16BF:CUDA_R_32F;
  int width=mode==2?4:2;a.resize(size_t(m)*k*width);b.resize(size_t(k)*n*width);af.resize(size_t(m)*k);bf.resize(size_t(k)*n);
  std::uint32_t state=0x8241937u+mode*1193+trans*127+mm;
  auto fill=[&](std::vector<unsigned char>&buf,std::vector<float>&vals){
   for(size_t i=0;i<vals.size();i++){
    std::uint32_t x=rng(state);float f;
    if(mode==0){std::uint16_t q=((x>>31)<<15)|((7+(x%17))<<10)|((x>>8)&1023);__half h;std::memcpy(&h,&q,2);f=__half2float(h);std::memcpy(buf.data()+i*2,&q,2);}
    else if(mode==1){std::uint16_t q=((x>>31)<<15)|((97+(x%61))<<7)|((x>>8)&127);f=asfloat(std::uint32_t(q)<<16);std::memcpy(buf.data()+i*2,&q,2);}
    else{std::uint32_t q=(x&0x80000000u)|((107+(x%41))<<23)|(((x>>8)&1023)<<13);f=asfloat(q);std::memcpy(buf.data()+i*4,&q,4);}
    if((i%37)==0){f=0;std::memset(buf.data()+i*width,0,width);}vals[i]=f;
   }
  };fill(a,af);fill(b,bf);reference.resize(size_t(m)*n);absum.resize(reference.size());
  for(int col=0;col<n;col++)for(int row=0;row<m;row++){
   long double sum=0,ab=0;for(int q=0;q<k;q++){
    size_t ai=(trans&1)?size_t(q)+size_t(row)*k:size_t(row)+size_t(q)*m;
    size_t bi=(trans&2)?size_t(col)+size_t(q)*n:size_t(q)+size_t(col)*k;
    long double v=(long double)af[ai]*(long double)bf[bi];sum+=v;ab+=std::abs(v);
   }reference[size_t(row)+size_t(col)*m]=sum;absum[size_t(row)+size_t(col)*m]=ab;
  }
  CU(cudaMalloc(&da,a.size()));CU(cudaMalloc(&db,b.size()));CU(cudaMalloc(&dc,reference.size()*4));CU(cudaMemcpy(da,a.data(),a.size(),cudaMemcpyHostToDevice));CU(cudaMemcpy(db,b.data(),b.size(),cudaMemcpyHostToDevice));
 }
 void run(cublasHandle_t handle,const char*phase,bool stock){
  float alpha=1,beta=0;BL(cublasGemmEx(handle,(trans&1)?CUBLAS_OP_T:CUBLAS_OP_N,(trans&2)?CUBLAS_OP_T:CUBLAS_OP_N,m,n,k,&alpha,da,type,(trans&1)?k:m,db,type,(trans&2)?n:k,&beta,dc,CUDA_R_32F,m,mode==2?CUBLAS_COMPUTE_32F_FAST_TF32:CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT_TENSOR_OP));
  std::vector<float> got(reference.size());CU(cudaMemcpy(got.data(),dc,got.size()*4,cudaMemcpyDeviceToHost));
  double maxerr=0,maxratio=0;size_t diff=0;const long double u=std::ldexp(1.0L,-24),gamma=k*u/(1-k*u);
  for(size_t i=0;i<got.size();i++){
   if(!std::isfinite(got[i])){std::fprintf(stderr,"Nonfinite precision case\n");std::exit(51);}
   long double e=std::abs((long double)got[i]-reference[i]);long double bound=4*gamma*absum[i]+1e-35L;
   maxerr=std::max(maxerr,double(e));maxratio=std::max(maxratio,double(e/bound));
   if(e>bound){std::fprintf(stderr,"CPU reference bound failed mode%d %dx%dx%d at%zu error%Lg bound%Lg\n",mode,m,n,k,i,e,bound);std::exit(52);}
   if(!stock && asbits(got[i])!=asbits(baseline[i]))diff++;
  }
  if(stock)baseline=got;
  std::printf("{\"test\":\"cpu_full_reference\",\"phase\":\"%s\",\"mode\":%d,\"shape\":\"%dx%dx%d\",\"trans\":%d,\"checked\":%zu,\"max_abs_error\":%.12g,\"max_error_over_bound\":%.9g,\"different_from_stock\":%zu,\"hash\":\"%s\"}\n",phase,mode,m,n,k,trans,got.size(),maxerr,maxratio,diff,fnv1a64(got.data(),got.size()*4).c_str());std::fflush(stdout);
  if(diff){std::fprintf(stderr,"Stock/unlocked bitwise difference\n");std::exit(53);}
 }
};
struct Management{
 void* so;void* device=nullptr;using Ret=int;using Init=Ret(*)();using Get=Ret(*)(unsigned,void**);using U=Ret(*)(void*,unsigned*);using V=Ret(*)(void*,unsigned,unsigned*);
 U power;V clock,temp;Management(){so=dlopen("libnvidia-ml.so.1",RTLD_NOW);if(!so)std::exit(60);if(((Init)dlsym(so,"nvmlInit_v2"))()!=0)std::exit(61);if(((Get)dlsym(so,"nvmlDeviceGetHandleByIndex_v2"))(0,&device)!=0)std::exit(62);power=(U)dlsym(so,"nvmlDeviceGetPowerUsage");clock=(V)dlsym(so,"nvmlDeviceGetMaxClockInfo");temp=(V)dlsym(so,"nvmlDeviceGetTemperature");}
 bool check(const char*phase){unsigned c=0,p=0,t=0;int cr=clock(device,1,&c),pr=power(device,&p),tr=temp(device,0,&t);std::printf("{\"test\":\"management\",\"phase\":\"%s\",\"clock_status\":%d,\"max_sm_mhz\":%u,\"power_status\":%d,\"power_w\":%.3f,\"temperature_status\":%d,\"temperature_c\":%u}\n",phase,cr,c,pr,p/1000.0,tr,t);std::fflush(stdout);return cr==0&&pr==0&&tr==0&&t<85;}
};
struct Overrides{
 int fd;void*map;volatile std::uint32_t *ss0,*ss1;bool enabled=false;
 Overrides(){std::ifstream file("/sys/bus/pci/devices/0000:01:00.0/device");std::string id;file>>id;if(id!="0x26b5")std::exit(63);fd=open("/sys/bus/pci/devices/0000:01:00.0/resource0",O_RDWR|O_SYNC);if(fd<0)std::exit(64);map=mmap(nullptr,0x824000,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);if(map==MAP_FAILED)std::exit(65);auto mask=(volatile std::uint32_t*)((char*)map+0x823804);if(*mask!=0xffffffff)std::exit(66);ss0=(volatile std::uint32_t*)((char*)map+0x82381c);ss1=(volatile std::uint32_t*)((char*)map+0x823820);}
 void apply(bool on){*ss1=on?8:7;*ss0=on?0x88888888:0x40803088;enabled=on;std::printf("{\"test\":\"selectors\",\"enabled\":%s,\"ss0\":%u,\"ss1\":%u}\n",on?"true":"false",*ss0,*ss1);std::fflush(stdout);}
 ~Overrides(){if(enabled)apply(false);munmap(map,0x824000);close(fd);}
};
__global__ void compare_every_output(const float* result,const float* expected,size_t n,unsigned long long* errors){
 unsigned local=0;for(size_t i=size_t(blockIdx.x)*blockDim.x+threadIdx.x;i<n;i+=size_t(blockDim.x)*gridDim.x)local+=__float_as_uint(result[i])!=__float_as_uint(expected[i]);if(local)atomicAdd(errors,(unsigned long long)local);
}
struct LoadCase{
 int mode,n=4096;void *a=nullptr,*b=nullptr;float*c=nullptr;float* device_expected=nullptr;unsigned long long* errors=nullptr;std::vector<float> expected;cudaDataType_t type;
 LoadCase(int m,cublasHandle_t h):mode(m){type=m==0?CUDA_R_16F:m==1?CUDA_R_16BF:CUDA_R_32F;size_t count=size_t(n)*n;std::vector<unsigned char> ha(count*(m==2?4:2)),hb(ha.size());
  for(size_t i=0;i<count;i++)for(int which=0;which<2;which++){float f=value_at(i,which?531:129);auto&buf=which?hb:ha;if(m==0){__half q=__float2half(f);std::memcpy(buf.data()+2*i,&q,2);}else if(m==1){__nv_bfloat16 q=__float2bfloat16(f);std::memcpy(buf.data()+2*i,&q,2);}else std::memcpy(buf.data()+4*i,&f,4);}
  CU(cudaMalloc(&a,ha.size()));CU(cudaMalloc(&b,hb.size()));CU(cudaMalloc(&c,count*4));CU(cudaMemcpy(a,ha.data(),ha.size(),cudaMemcpyHostToDevice));CU(cudaMemcpy(b,hb.data(),hb.size(),cudaMemcpyHostToDevice));gemm(h);expected.resize(count);CU(cudaMemcpy(expected.data(),c,count*4,cudaMemcpyDeviceToHost));
  CU(cudaMalloc(&device_expected,count*4));CU(cudaMemcpy(device_expected,expected.data(),count*4,cudaMemcpyHostToDevice));CU(cudaMalloc(&errors,sizeof(unsigned long long)));
  for(int s=0;s<128;s++){int row=(s*997+17)%n,col=(s*811+29)%n;double ref=0;for(int q=0;q<n;q++)ref+=double(value_at(size_t(row)+size_t(q)*n,129))*value_at(size_t(q)+size_t(col)*n,531);if(double(expected[size_t(row)+size_t(col)*n])!=ref)std::exit(67);}
 }
 void gemm(cublasHandle_t h){float alpha=1,beta=0;BL(cublasGemmEx(h,CUBLAS_OP_N,CUBLAS_OP_N,n,n,n,&alpha,a,type,n,b,type,n,&beta,c,CUDA_R_32F,n,mode==2?CUBLAS_COMPUTE_32F_FAST_TF32:CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT_TENSOR_OP));}
 void benchmark(cublasHandle_t h,const char* phase){
  for(int i=0;i<30;i++)gemm(h);CU(cudaDeviceSynchronize());cudaEvent_t begin,end;CU(cudaEventCreate(&begin));CU(cudaEventCreate(&end));std::vector<float> times;
  for(int r=0;r<5;r++){CU(cudaEventRecord(begin));for(int j=0;j<100;j++)gemm(h);CU(cudaEventRecord(end));CU(cudaEventSynchronize(end));float ms;CU(cudaEventElapsedTime(&ms,begin,end));times.push_back(ms/100);}
  std::sort(times.begin(),times.end());std::printf("{\"test\":\"held_context_gemm_rate\",\"phase\":\"%s\",\"mode\":%d,\"n\":%d,\"median_ms\":%.6f,\"dense_tflops\":%.6f}\n",phase,mode,n,times[2],2.0*n*n*n/(times[2]*1e9));std::fflush(stdout);CU(cudaEventDestroy(begin));CU(cudaEventDestroy(end));
 }
 void batch(cublasHandle_t h,int count,size_t&checked){
  CU(cudaMemset(errors,0,sizeof(unsigned long long)));for(int i=0;i<count;i++){gemm(h);compare_every_output<<<4096,256>>>(c,device_expected,expected.size(),errors);CU(cudaGetLastError());}CU(cudaDeviceSynchronize());unsigned long long bad=0;CU(cudaMemcpy(&bad,errors,sizeof(bad),cudaMemcpyDeviceToHost));if(bad){std::fprintf(stderr,"Sustained matrix mismatch mode%d errors%llu\n",mode,bad);std::exit(68);}checked+=expected.size()*count;
 }

};
int main(int argc,char**argv){
 int seconds=argc>1?atoi(argv[1]):300;CU(cudaSetDevice(0));cublasHandle_t handle;BL(cublasCreate(&handle));BL(cublasSetMathMode(handle,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));Management management;Overrides overrides;
 if(!management.check("stock_start"))return 70;
 std::vector<SampleCase*> cases;const int shapes[][3]={{17,31,19},{64,65,127},{127,129,255},{256,192,257}};
 for(int mode=0;mode<3;mode++)for(auto&s:shapes)for(int t=0;t<4;t++){auto*x=new SampleCase(mode,s[0],s[1],s[2],t);x->run(handle,"stock",true);cases.push_back(x);}
 std::vector<LoadCase*> loads;for(int mode=0;mode<3;mode++)loads.push_back(new LoadCase(mode,handle));for(auto*x:loads)x->benchmark(handle,"stock");
 if(std::system("/tmp/format_sentinels > /tmp/l40-validation/formats-stock.jsonl")!=0)return 71;
 if(std::system("/tmp/precision_cycles_probe 8 8191 1 > /tmp/l40-validation/rates-stock.jsonl")!=0)return 72;
 if(std::system("cd /tmp/l40-unlock && ./extra_jit > /tmp/l40-validation/extra-stock.jsonl")!=0)return 73;
 if(!management.check("stock_primed"))return 74;
 for(int attempt=0;attempt<2;attempt++){
  overrides.apply(true);
  if(std::system("/tmp/precision_cycles_probe 8 8191 1 > /tmp/l40-validation/rates-enabled.jsonl")!=0)return 75;
  if(std::system("cd /tmp/l40-unlock && ./extra_jit > /tmp/l40-validation/extra-enabled.jsonl")!=0)return 76;
 }
 if(std::system("/tmp/format_sentinels > /tmp/l40-validation/formats-enabled.jsonl")!=0)return 77;
 for(auto*x:cases)x->run(handle,"enabled",false);
 if(!management.check("enabled_before_stress")){std::printf("{\"result\":\"management_failure_before_stress\"}\n");return 78;}
 for(auto*x:loads)x->benchmark(handle,"enabled");
 const auto start=std::chrono::steady_clock::now();size_t gemms=0,checks=0,checked=0;int mode=0;
 do{loads[mode]->batch(handle,1000,checked);gemms+=1000;checks+=1000;mode=(mode+1)%3;
  double elapsed=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
  if(checks%5000==0){std::printf("{\"test\":\"stability_progress\",\"elapsed_seconds\":%.3f,\"gemms\":%zu,\"full_outputs_checked\":%zu,\"elements_checked\":%zu}\n",elapsed,gemms,checks,checked);if(!management.check("enabled_stress"))return 79;}
 }while(std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count()<seconds);
 for(auto*x:cases)x->run(handle,"enabled_after_stress",false);
 for(auto*x:loads)x->benchmark(handle,"enabled_after_stress");
 if(std::system("/tmp/precision_cycles_probe 8 8191 1 > /tmp/l40-validation/rates-after-stress.jsonl")!=0)return 80;
 if(!management.check("enabled_after_stress"))return 81;
 std::printf("{\"result\":\"compute_stability_pass\",\"seconds\":%d,\"gemms\":%zu,\"full_outputs_checked\":%zu,\"elements_checked\":%zu,\"checked_fraction\":1}\n",seconds,gemms,checks,checked);std::fflush(stdout);
 overrides.enabled=false;
 BL(cublasDestroy(handle));CU(cudaDeviceReset());usleep(500000);
 if(!management.check("after_cuda_teardown_keep_enabled"))return 82;
 overrides.apply(false);usleep(500000);
 if(!management.check("after_idle_stock_restore"))return 83;
 return 0;
}
