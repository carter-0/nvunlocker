// RTX 4090 entry point for the independently reviewed RTX 3090 benchmark.
// The included implementation supplies the kernels and validation logic; only
// the device-generation guard changes from sm_86 to sm_89.
#define main tensor_probe_sm86_original_main
#include "tensor_probe.cu"
#undef main

int main() {
    CU(cudaSetDevice(0));
    cudaDeviceProp p;
    CU(cudaGetDeviceProperties(&p, 0));
    int driver, runtime;
    CU(cudaDriverGetVersion(&driver));
    CU(cudaRuntimeGetVersion(&runtime));
    printf("{\"gpu\":\"%s\",\"sm\":%d,\"cc\":\"%d.%d\",\"driver\":%d,\"runtime\":%d}\n",
           p.name, p.multiProcessorCount, p.major, p.minor, driver, runtime);
    if (p.major != 8 || p.minor != 9) {
        fprintf(stderr, "Expected AD102 sm_89\n");
        return 8;
    }
    bench_direct<false>(p.multiProcessorCount);
    bench_direct<true>(p.multiProcessorCount);
    cublasHandle_t h;
    BL(cublasCreate(&h));
    int version;
    BL(cublasGetVersion(h, &version));
    printf("{\"cublas\":%d}\n", version);
    for (int n : {2048, 4096, 8192}) {
        bench_gemm(h, n, false);
        bench_gemm(h, n, true);
    }
    BL(cublasDestroy(h));
    return 0;
}
