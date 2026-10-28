#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>

typedef int CUresult;
typedef int CUdevice;
typedef CUresult (*p_cuInit)(unsigned int);
typedef CUresult (*p_cuDeviceGet)(CUdevice *, int);
typedef CUresult (*p_cuDeviceGetAttribute)(int *, int, CUdevice);
typedef CUresult (*p_cuDeviceGetName)(char *, int, CUdevice);

enum {
    CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT = 16,
    CU_DEVICE_ATTRIBUTE_COMPUTE_CAPABILITY_MAJOR = 75,
    CU_DEVICE_ATTRIBUTE_COMPUTE_CAPABILITY_MINOR = 76,
};

int main(void) {
    void *h = dlopen("libcuda.so.1", RTLD_NOW);
    if (!h) { fprintf(stderr, "%s\n", dlerror()); return 2; }
    p_cuInit cuInit = (p_cuInit)dlsym(h, "cuInit");
    p_cuDeviceGet cuDeviceGet = (p_cuDeviceGet)dlsym(h, "cuDeviceGet");
    p_cuDeviceGetAttribute get = (p_cuDeviceGetAttribute)dlsym(h, "cuDeviceGetAttribute");
    p_cuDeviceGetName getName = (p_cuDeviceGetName)dlsym(h, "cuDeviceGetName");
    CUdevice dev;
    int sm = -1, major = -1, minor = -1;
    char name[256] = {0};
    CUresult rc;
    if ((rc = cuInit(0)) != 0) { printf("cuInit_rc=%d\n", rc); return 3; }
    if ((rc = cuDeviceGet(&dev, 0)) != 0) { printf("cuDeviceGet_rc=%d\n", rc); return 4; }
    getName(name, sizeof(name), dev);
    get(&sm, CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT, dev);
    get(&major, CU_DEVICE_ATTRIBUTE_COMPUTE_CAPABILITY_MAJOR, dev);
    get(&minor, CU_DEVICE_ATTRIBUTE_COMPUTE_CAPABILITY_MINOR, dev);
    printf("name=%s\nsm_count=%d\ncompute_capability=%d.%d\n", name, sm, major, minor);
    dlclose(h);
    return 0;
}
