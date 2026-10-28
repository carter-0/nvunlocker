#include <cuda_runtime.h>
#include <cuda_fp16.h>
#include <cublas_v2.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <limits>
#include <map>
#include <sstream>
#include <string>
#include <vector>

#define CU(x) do { cudaError_t status_=(x); if(status_!=cudaSuccess) { \
  std::fprintf(stderr,"CUDA line %d: %s\n",__LINE__,cudaGetErrorString(status_)); std::exit(2); \
} } while(0)
#define BL(x) do { cublasStatus_t status_=(x); if(status_!=CUBLAS_STATUS_SUCCESS) { \
  std::fprintf(stderr,"cuBLAS line %d: status %d\n",__LINE__,int(status_)); std::exit(3); \
} } while(0)

static constexpr const char *SUITE_ID="crossgen-correctness-v1";

static float value_at(std::size_t i,unsigned salt) {
  std::uint32_t x=std::uint32_t(i)^salt;
  x^=x>>16; x*=0x7feb352dU; x^=x>>15; x*=0x846ca68bU; x^=x>>16;
  return float(int(x%17)-8)/16.0f;
}

static std::string fnv1a64(const void *data,std::size_t bytes) {
  const auto *p=static_cast<const unsigned char *>(data);
  std::uint64_t h=14695981039346656037ULL;
  for(std::size_t i=0;i<bytes;i++) { h^=p[i]; h*=1099511628211ULL; }
  std::ostringstream out;
  out << "fnv1a64:" << std::hex << std::setfill('0') << std::setw(16) << h
      << ":" << std::dec << bytes;
  return out.str();
}

static std::string json_escape(const std::string &s) {
  std::ostringstream out;
  for(unsigned char c:s) {
    switch(c) {
      case '\\': out << "\\\\"; break;
      case '"': out << "\\\""; break;
      case '\n': out << "\\n"; break;
      case '\r': out << "\\r"; break;
      case '\t': out << "\\t"; break;
      default:
        if(c<0x20) out << "\\u" << std::hex << std::setw(4) << std::setfill('0') << int(c) << std::dec;
        else out << char(c);
    }
  }
  return out.str();
}

struct Manifest {
  std::map<std::string,std::string> values;
  std::map<std::string,bool> seen;
  bool compare=false;

  static Manifest load(const std::string &path) {
    Manifest m; m.compare=true;
    std::ifstream in(path);
    if(!in) { std::fprintf(stderr,"Cannot read baseline: %s\n",path.c_str()); std::exit(20); }
    std::string line;
    int line_number=0;
    while(std::getline(in,line)) {
      line_number++;
      if(line.empty()) continue;
      std::size_t tab=line.find('\t');
      if(tab==std::string::npos || tab==0 || tab+1>=line.size()) {
        std::fprintf(stderr,"Malformed baseline line %d\n",line_number); std::exit(21);
      }
      std::string key=line.substr(0,tab), value=line.substr(tab+1);
      if(m.values.count(key)) { std::fprintf(stderr,"Duplicate baseline key: %s\n",key.c_str()); std::exit(22); }
      m.values.emplace(key,value);
      m.seen.emplace(key,false);
    }
    return m;
  }

  void record(const std::string &key,const std::string &value) {
    if(compare) {
      auto it=values.find(key);
      if(it==values.end()) {
        std::fprintf(stderr,"Baseline is missing key %s\n",key.c_str()); std::exit(23);
      }
      if(it->second!=value) {
        std::fprintf(stderr,"Baseline mismatch for %s: expected '%s', observed '%s'\n",
          key.c_str(),it->second.c_str(),value.c_str());
        std::exit(24);
      }
      seen[key]=true;
    } else {
      if(values.count(key)) { std::fprintf(stderr,"Internal duplicate manifest key: %s\n",key.c_str()); std::exit(25); }
      values.emplace(key,value);
    }
  }

  void finish_compare() const {
    if(!compare) return;
    for(const auto &entry:seen) if(!entry.second) {
      std::fprintf(stderr,"Baseline key was not produced by this run: %s\n",entry.first.c_str()); std::exit(26);
    }
  }

  void write_new(const std::string &path) const {
    std::ifstream existing(path);
    if(existing.good()) { std::fprintf(stderr,"Refusing to overwrite baseline: %s\n",path.c_str()); std::exit(27); }
    const std::string temporary=path+".tmp";
    std::ifstream existing_temporary(temporary);
    if(existing_temporary.good()) { std::fprintf(stderr,"Refusing existing temporary baseline: %s\n",temporary.c_str()); std::exit(28); }
    std::ofstream out(temporary,std::ios::out|std::ios::trunc);
    if(!out) { std::fprintf(stderr,"Cannot create temporary baseline: %s\n",temporary.c_str()); std::exit(29); }
    for(const auto &entry:values) out << entry.first << '\t' << entry.second << '\n';
    out.close();
    if(!out) { std::fprintf(stderr,"Failed while writing temporary baseline: %s\n",temporary.c_str()); std::exit(30); }
    if(std::rename(temporary.c_str(),path.c_str())!=0) {
      std::fprintf(stderr,"Failed to publish baseline %s\n",path.c_str()); std::remove(temporary.c_str()); std::exit(31);
    }
  }
};

__global__ void scalar_reference(const __half *a,const __half *b,float *ref,
                                 int m,int n,int k,bool transpose_a,bool transpose_b,float alpha) {
  int row=blockIdx.x*blockDim.x+threadIdx.x;
  int col=blockIdx.y*blockDim.y+threadIdx.y;
  if(row>=m || col>=n) return;
  double sum=0.0;
  for(int i=0;i<k;i++) {
    std::size_t ai=transpose_a ? std::size_t(i)+std::size_t(row)*k : std::size_t(row)+std::size_t(i)*m;
    std::size_t bi=transpose_b ? std::size_t(col)+std::size_t(i)*n : std::size_t(i)+std::size_t(col)*k;
    sum+=double(__half2float(a[ai]))*double(__half2float(b[bi]));
  }
  ref[std::size_t(row)+std::size_t(col)*m]=float(double(alpha)*sum);
}

static void identity(Manifest &manifest,cublasHandle_t handle) {
  cudaDeviceProp p{}; CU(cudaGetDeviceProperties(&p,0));
  int driver=0,runtime=0,cublas_version=0;
  CU(cudaDriverGetVersion(&driver)); CU(cudaRuntimeGetVersion(&runtime));
  BL(cublasGetVersion(handle,&cublas_version));
  const cudaUUID_t uuid=p.uuid;
  char uuid_string[33];
  for(int i=0;i<16;i++) std::snprintf(uuid_string+2*i,3,"%02x",static_cast<unsigned char>(uuid.bytes[i]));
  char pci[64]; CU(cudaDeviceGetPCIBusId(pci,sizeof(pci),0));
  const char *workspace=std::getenv("CUBLAS_WORKSPACE_CONFIG");

  manifest.record("schema",SUITE_ID);
  manifest.record("gpu.uuid",uuid_string);
  manifest.record("gpu.name",p.name);
  manifest.record("gpu.pci_bus_id",pci);
  manifest.record("gpu.compute_capability",std::to_string(p.major)+"."+std::to_string(p.minor));
  manifest.record("gpu.sm_count",std::to_string(p.multiProcessorCount));
  manifest.record("software.cuda_driver_api",std::to_string(driver));
  manifest.record("software.cuda_runtime",std::to_string(runtime));
  manifest.record("software.cublas",std::to_string(cublas_version));
  manifest.record("software.cublas_workspace_config",workspace?workspace:"<unset>");
  manifest.record("hash.format","fnv1a64:hex_digest:byte_count");
  manifest.record("hash.byte_order","native-little-endian-ieee754-float32");

  std::printf("{\"test\":\"identity\",\"suite\":\"%s\",\"gpu\":\"%s\",\"uuid\":\"%s\","
              "\"pci_bus_id\":\"%s\",\"cc\":\"%d.%d\",\"sms\":%d,\"driver_api\":%d,"
              "\"runtime\":%d,\"cublas\":%d,\"cublas_workspace_config\":\"%s\"}\n",
              SUITE_ID,json_escape(p.name).c_str(),uuid_string,pci,p.major,p.minor,p.multiProcessorCount,
              driver,runtime,cublas_version,json_escape(workspace?workspace:"<unset>").c_str());
}

static void varied_reference_tests(cublasHandle_t handle,Manifest &manifest,const char *pass) {
  const int shapes[][3]={{17,31,19},{63,65,127},{128,256,511},{257,259,513},{512,384,1024}};
  std::size_t checked=0;
  int case_id=0;
  for(const auto &shape:shapes) for(int trans=0;trans<4;trans++,case_id++) {
    int m=shape[0],n=shape[1],k=shape[2];
    bool transpose_a=(trans&1)!=0,transpose_b=(trans&2)!=0;
    std::vector<__half> a(std::size_t(m)*k),b(std::size_t(k)*n);
    for(std::size_t i=0;i<a.size();i++) a[i]=__float2half(value_at(i,129+trans));
    for(std::size_t i=0;i<b.size();i++) b[i]=__float2half(value_at(i,531+trans));
    __half *device_a=nullptr,*device_b=nullptr; float *device_c=nullptr,*device_ref=nullptr;
    CU(cudaMalloc(&device_a,a.size()*sizeof(__half)));
    CU(cudaMalloc(&device_b,b.size()*sizeof(__half)));
    CU(cudaMalloc(&device_c,std::size_t(m)*n*sizeof(float)));
    CU(cudaMalloc(&device_ref,std::size_t(m)*n*sizeof(float)));
    CU(cudaMemcpy(device_a,a.data(),a.size()*sizeof(__half),cudaMemcpyHostToDevice));
    CU(cudaMemcpy(device_b,b.data(),b.size()*sizeof(__half),cudaMemcpyHostToDevice));
    float alpha=transpose_a?-0.5f:1.0f,beta=0.0f;
    BL(cublasGemmEx(handle,transpose_a?CUBLAS_OP_T:CUBLAS_OP_N,transpose_b?CUBLAS_OP_T:CUBLAS_OP_N,
      m,n,k,&alpha,device_a,CUDA_R_16F,transpose_a?k:m,device_b,CUDA_R_16F,transpose_b?n:k,
      &beta,device_c,CUDA_R_32F,m,CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT));
    scalar_reference<<<dim3((m+15)/16,(n+15)/16),dim3(16,16)>>>(
      device_a,device_b,device_ref,m,n,k,transpose_a,transpose_b,alpha);
    CU(cudaGetLastError()); CU(cudaDeviceSynchronize());
    std::vector<float> got(std::size_t(m)*n),reference(got.size());
    CU(cudaMemcpy(got.data(),device_c,got.size()*sizeof(float),cudaMemcpyDeviceToHost));
    CU(cudaMemcpy(reference.data(),device_ref,reference.size()*sizeof(float),cudaMemcpyDeviceToHost));
    double max_abs_error=0.0;
    for(std::size_t i=0;i<got.size();i++) {
      if(!std::isfinite(got[i]) || !std::isfinite(reference[i])) {
        std::fprintf(stderr,"Non-finite varied output in case %d at %zu\n",case_id,i); std::exit(32);
      }
      max_abs_error=std::max(max_abs_error,std::abs(double(got[i])-double(reference[i])));
    }
    if(max_abs_error!=0.0) {
      std::fprintf(stderr,"Independent reference mismatch in case %d: %.9g\n",case_id,max_abs_error); std::exit(33);
    }
    std::string hash=fnv1a64(got.data(),got.size()*sizeof(float));
    char key[96]; std::snprintf(key,sizeof(key),"varied.%s.case.%02d",pass,case_id);
    std::ostringstream identity_value;
    identity_value << m << "x" << n << "x" << k << ":trans=" << trans << ":" << hash;
    manifest.record(key,identity_value.str());
    checked+=got.size();
    std::printf("{\"test\":\"full_output_reference\",\"pass\":\"%s\",\"case\":%d,\"m\":%d,\"n\":%d,\"k\":%d,"
                "\"transpose_mask\":%d,\"elements_checked\":%zu,\"max_abs_error\":%.9g,\"hash\":\"%s\"}\n",
                pass,case_id,m,n,k,trans,got.size(),max_abs_error,hash.c_str());
    std::fflush(stdout);
    CU(cudaFree(device_a)); CU(cudaFree(device_b)); CU(cudaFree(device_c)); CU(cudaFree(device_ref));
  }
  manifest.record(std::string("varied.")+pass+".case_count",std::to_string(case_id));
  manifest.record(std::string("varied.")+pass+".elements_checked",std::to_string(checked));
  std::printf("{\"test\":\"full_output_reference_summary\",\"pass\":\"%s\",\"cases\":%d,\"elements_checked\":%zu,"
              "\"independent_reference_errors\":0}\n",pass,case_id,checked);
}

static void sustained_test(cublasHandle_t handle,Manifest &manifest,int seconds,int batch_gemms,int n) {
  const std::size_t count=std::size_t(n)*n;
  std::vector<__half> a(count),b(count);
  for(std::size_t i=0;i<count;i++) { a[i]=__float2half(value_at(i,123)); b[i]=__float2half(value_at(i,456)); }
  __half *device_a=nullptr,*device_b=nullptr; float *device_c=nullptr;
  CU(cudaMalloc(&device_a,count*sizeof(__half)));
  CU(cudaMalloc(&device_b,count*sizeof(__half)));
  CU(cudaMalloc(&device_c,count*sizeof(float)));
  CU(cudaMemcpy(device_a,a.data(),count*sizeof(__half),cudaMemcpyHostToDevice));
  CU(cudaMemcpy(device_b,b.data(),count*sizeof(__half),cudaMemcpyHostToDevice));
  float alpha=1.0f,beta=0.0f;
  auto gemm=[&]() {
    BL(cublasGemmEx(handle,CUBLAS_OP_N,CUBLAS_OP_N,n,n,n,&alpha,
      device_a,CUDA_R_16F,n,device_b,CUDA_R_16F,n,&beta,device_c,CUDA_R_32F,n,
      CUBLAS_COMPUTE_32F,CUBLAS_GEMM_DEFAULT));
  };

  gemm(); CU(cudaDeviceSynchronize());
  std::vector<float> expected(count),got(count);
  CU(cudaMemcpy(expected.data(),device_c,count*sizeof(float),cudaMemcpyDeviceToHost));
  for(std::size_t i=0;i<count;i++) if(!std::isfinite(expected[i])) {
    std::fprintf(stderr,"Non-finite sustained baseline at %zu\n",i); std::exit(40);
  }
  const std::string hash=fnv1a64(expected.data(),expected.size()*sizeof(float));
  manifest.record("sustained.matrix_n",std::to_string(n));
  manifest.record("sustained.expected_output",hash);
  manifest.record("sustained.batch_gemms",std::to_string(batch_gemms));
  manifest.record("sustained.seconds_requested",std::to_string(seconds));

  const auto start=std::chrono::steady_clock::now();
  double elapsed=0.0;
  std::size_t gemms=0,full_output_checks=0;
  do {
    for(int i=0;i<batch_gemms;i++) gemm();
    CU(cudaDeviceSynchronize());
    gemms+=std::size_t(batch_gemms);
    CU(cudaMemcpy(got.data(),device_c,count*sizeof(float),cudaMemcpyDeviceToHost));
    for(std::size_t i=0;i<count;i++) if(!std::isfinite(got[i]) || got[i]!=expected[i]) {
      std::fprintf(stderr,"Sustained output changed after GEMM %zu at element %zu\n",gemms,i); std::exit(41);
    }
    full_output_checks++;
    elapsed=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
  } while(elapsed<double(seconds));

  const double checked_fraction=double(full_output_checks)/double(gemms);
  std::printf("{\"test\":\"sustained_fp16_input_fp32_accumulation\",\"seconds_requested\":%d,"
              "\"seconds_observed\":%.6f,\"matrix_n\":%d,\"gemms_executed\":%zu,"
              "\"full_outputs_checked\":%zu,\"full_output_check_fraction\":%.12f,"
              "\"full_output_check_percent\":%.9f,\"unchecked_intermediate_outputs_per_batch\":%d,"
              "\"errors\":0,\"expected_output_hash\":\"%s\"}\n",
              seconds,elapsed,n,gemms,full_output_checks,checked_fraction,100.0*checked_fraction,
              batch_gemms-1,hash.c_str());
  std::printf("{\"test\":\"sustained_scope\",\"statement\":\"Every GEMM was API-checked and each batch was synchronized; only the final full output of each %d-GEMM batch was copied and compared because preceding outputs were overwritten.\"}\n",batch_gemms);
  std::fflush(stdout);
  CU(cudaFree(device_a)); CU(cudaFree(device_b)); CU(cudaFree(device_c));
}

static void usage(const char *program) {
  std::fprintf(stderr,
    "Usage: %s (--write-baseline FILE | --expect-baseline FILE) [--seconds N] [--batch-gemms N] [--matrix-n N]\n",
    program);
}

int main(int argc,char **argv) {
  std::string write_path,expect_path;
  int seconds=120,batch_gemms=100,matrix_n=4096;
  for(int i=1;i<argc;i++) {
    auto next=[&](const char *flag)->const char * {
      if(i+1>=argc) { std::fprintf(stderr,"Missing value for %s\n",flag); usage(argv[0]); std::exit(1); }
      return argv[++i];
    };
    if(std::strcmp(argv[i],"--write-baseline")==0) write_path=next(argv[i]);
    else if(std::strcmp(argv[i],"--expect-baseline")==0) expect_path=next(argv[i]);
    else if(std::strcmp(argv[i],"--seconds")==0) seconds=std::atoi(next(argv[i]));
    else if(std::strcmp(argv[i],"--batch-gemms")==0) batch_gemms=std::atoi(next(argv[i]));
    else if(std::strcmp(argv[i],"--matrix-n")==0) matrix_n=std::atoi(next(argv[i]));
    else { std::fprintf(stderr,"Unknown argument: %s\n",argv[i]); usage(argv[0]); return 1; }
  }
  if((write_path.empty()==expect_path.empty()) || seconds<1 || seconds>86400 ||
     batch_gemms<1 || batch_gemms>100000 || matrix_n<256 || matrix_n>8192) {
    usage(argv[0]); return 1;
  }
  const std::uint16_t endian_test=1;
  if(*reinterpret_cast<const unsigned char *>(&endian_test)!=1 || sizeof(float)!=4 || !std::numeric_limits<float>::is_iec559) {
    std::fprintf(stderr,"Validator requires little-endian IEEE-754 float32\n"); return 4;
  }

  CU(cudaSetDevice(0));
  Manifest manifest=expect_path.empty()?Manifest{}:Manifest::load(expect_path);
  cublasHandle_t handle=nullptr; BL(cublasCreate(&handle));
  BL(cublasSetMathMode(handle,CUBLAS_MATH_DISALLOW_REDUCED_PRECISION_REDUCTION));
  identity(manifest,handle);
  varied_reference_tests(handle,manifest,"before");
  sustained_test(handle,manifest,seconds,batch_gemms,matrix_n);
  varied_reference_tests(handle,manifest,"after");
  BL(cublasDestroy(handle));
  manifest.finish_compare();
  if(!write_path.empty()) manifest.write_new(write_path);
  std::printf("{\"test\":\"suite_result\",\"status\":\"pass\",\"baseline_mode\":\"%s\",\"baseline\":\"%s\"}\n",
              write_path.empty()?"compared":"captured",json_escape(write_path.empty()?expect_path:write_path).c_str());
  return 0;
}
