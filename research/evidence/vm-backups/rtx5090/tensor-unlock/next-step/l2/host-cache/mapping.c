#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdint.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/ioctl.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
/* Tested ABI: NVIDIA 580.95.05, Linux x86-64, one controlled CUDA process. */
static int armed;
static int (*real_ioctl)(int,unsigned long,...);
static uint32_t host_root,host_memory,sub_root,sub_object;
static int sub_fd=-1;
typedef struct {uint8_t uuid[16];uint32_t mapping,caching,format,bits,compression;} GpuAttrs;
typedef struct {uint64_t base,length,offset;GpuAttrs attr[256];uint64_t count;int32_t fd;uint32_t root,memory,status;} External;
typedef struct {uint32_t root,object,cmd,flags;uint64_t params;uint32_t size,status;} Control;
_Static_assert(sizeof(External)==9264,"UVM external mapping ABI");
static int owned_host_cache_op(uint32_t flags){
    if(sub_fd<0)return -1;
    struct {uint64_t addresses[500];uint32_t count,alignment;uint64_t block;uint32_t flags;} p={0};
    p.flags=flags; /* R580 ctrl2080fb.h: aperture[1:0], WB bit2, invalidate bit3, full bit4, FB flush bit5. Newer branches change this ABI. */
    Control c={sub_root,sub_object,0x2080130e,0,(uintptr_t)&p,sizeof(p),~0u};
    int r=real_ioctl(sub_fd,_IOWR('F',0x2a,Control),&c);
    fprintf(stderr,"owned host cache flags=%x syscall=%d status=%x\n",flags,r,c.status);
    return r?r:(int)c.status;
}
int owned_host_invalidate(void){ return owned_host_cache_op(0x19); }
int owned_host_writeback(void){ return owned_host_cache_op(0x3d); }
void owned_host_arm(int state){
    if(state){
        char version[512]={0};FILE *f=fopen("/proc/driver/nvidia/version","r");
        if(f){fread(version,1,sizeof(version)-1,f);fclose(f);}
        if(!strstr(version,"580.95.05")){
            fprintf(stderr,"host-cache prototype requires tested NVIDIA 580.95.05 ABI\n");abort();
        }
    }
    armed=state;
}
int ioctl(int fd,unsigned long request,...){
    va_list ap;va_start(ap,request);void* arg=va_arg(ap,void*);va_end(ap);
    if(!real_ioctl)real_ioctl=dlsym(RTLD_NEXT,"ioctl");
    
    if(armed && _IOC_TYPE(request)=='F' && _IOC_NR(request)==0x27 && _IOC_SIZE(request)==56){
        uint32_t *p=arg;
        /* Only NV01_MEMORY_SYSTEM_OS_DESCRIPTOR in the explicitly armed allocation. */
        if(p[3]==0x71){
            host_root=p[0];host_memory=p[2];

        }
    }
    if(armed && request==33){
        External *p=arg;
        if(p->root==host_root && p->memory==host_memory && p->count==1){
            if(getenv("HOST_CACHE_ENABLE")){
                fprintf(stderr,"owned host map cache %u -> 2, bytes=%llu\n",p->attr[0].caching,(unsigned long long)p->length);
                p->attr[0].caching=2;
            }
        }else{fprintf(stderr,"unexpected owned host map; refusing\n");abort();}
    }
    int result=real_ioctl(fd,request,arg);
    if(!result&&_IOC_TYPE(request)=='F'&&_IOC_NR(request)==0x2b){
        uint32_t *p=arg;unsigned size=_IOC_SIZE(request);
        if((size==32||size==48)&&p[3]==0x2080&&p[size==48?10:7]==0){
            sub_root=p[0];sub_object=p[2];sub_fd=fd;
        }
    }
    return result;
}
