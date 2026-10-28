/* Capture this process's own channel allocations; use NVIDIA's context API. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <pthread.h>
#include <sys/ioctl.h>

typedef struct {uint32_t root,parent,object,cls;uint64_t params,rights;uint32_t size,flags,status;} Alloc64;
typedef struct {uint32_t root,parent,object,cls;uint64_t params;uint32_t size,status;} Alloc21;
typedef struct {uint32_t root,object,cmd,flags;uint64_t params;uint32_t size,status;} Control;
_Static_assert(sizeof(Alloc64)==48,"alloc64");
_Static_assert(sizeof(Alloc21)==32,"alloc21");
_Static_assert(sizeof(Control)==32,"control");
typedef struct {int fd;uint32_t root,object;} Channel;
static Channel channels[32];static unsigned count;
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;
static int (*real_ioctl)(int,unsigned long,...);
static void resolve(void){if(!real_ioctl)real_ioctl=dlsym(RTLD_NEXT,"ioctl");}

int ioctl(int fd,unsigned long request,...){
    va_list ap;va_start(ap,request);void* arg=va_arg(ap,void*);va_end(ap);
    resolve();int r=real_ioctl(fd,request,arg);
    if(r==0&&_IOC_TYPE(request)=='F'&&_IOC_NR(request)==0x2b){
        uint32_t root=0,object=0,cls=0,status=~0u;
        if(_IOC_SIZE(request)==sizeof(Alloc64)){Alloc64* a=arg;root=a->root;object=a->object;cls=a->cls;status=a->status;}
        else if(_IOC_SIZE(request)==sizeof(Alloc21)){Alloc21* a=arg;root=a->root;object=a->object;cls=a->cls;status=a->status;}
        if(cls==0xa06c&&status==0){
            pthread_mutex_lock(&lock);
            if(count<32)channels[count++]=(Channel){fd,root,object};
            pthread_mutex_unlock(&lock);
            fprintf(stderr,"owned TSG root=%x object=%x fd=%d\n",root,object,fd);
        }
    }
    return r;
}
int owned_vidmem_promotion(unsigned size){
    if(size>2)return -1;
    resolve();Channel snapshot[32];unsigned n;
    pthread_mutex_lock(&lock);n=count;memcpy(snapshot,channels,n*sizeof(Channel));pthread_mutex_unlock(&lock);
    unsigned applied=0;
    for(unsigned i=0;i<n;i++){
        uint32_t query[2]={0,0};Channel c=snapshot[i];
        Control q={c.root,c.object,0x900103,0,(uint64_t)(uintptr_t)query,8,~0u};
        int r=real_ioctl(c.fd,_IOWR('F',0x2a,Control),&q);
        fprintf(stderr,"owned TSG query object=%x syscall=%d status=%x\n",c.object,r,q.status);
        if(r||q.status)continue;
        uint32_t values[2]={size,size};
        Control ctl={c.root,c.object,0x900107,0,(uint64_t)(uintptr_t)values,8,~0u};
        r=real_ioctl(c.fd,_IOWR('F',0x2a,Control),&ctl);
        fprintf(stderr,"owned promotion object=%x size=%u syscall=%d status=%x\n",c.object,size,r,ctl.status);
        /* CUDA also creates channel groups without an initialized GR context. */
        if(!r&&(ctl.status==0x40||ctl.status==0x56))continue;
        if(r||ctl.status)return -2;
        applied++;
    }
    return applied?0:-3;
}
