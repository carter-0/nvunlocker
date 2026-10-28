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
#include <sys/mman.h>
static int armed;
static int (*real_ioctl)(int,unsigned long,...);
static uint32_t host_root,host_memory,sub_root,sub_object;
static uint32_t dev_object,va_root,va_object;
static uint64_t host_base,host_length;
static int sub_fd=-1;
typedef struct {uint8_t uuid[16];uint32_t mapping,caching,format,bits,compression;} GpuAttrs;
typedef struct {uint64_t base,length,offset;GpuAttrs attr[256];uint64_t count;int32_t fd;uint32_t root,memory,status;} External;
typedef struct {uint32_t root,object,cmd,flags;uint64_t params;uint32_t size,status;} Control;
_Static_assert(sizeof(External)==9264,"UVM external mapping ABI");
int owned_host_pte(uint64_t address){
    if(sub_fd<0||va_root!=sub_root||address<host_base||address>=host_base+host_length)return -1;
    typedef struct {uint64_t page,entry;uint32_t comptag,kind,flags;} Block;
    struct {uint64_t address;uint32_t sub;uint8_t skip;Block blocks[5];uint32_t va;} p={0};
    _Static_assert(sizeof(p)==184,"PTE query ABI");
    p.address=address;p.skip=1;p.va=va_object;
    Control c={sub_root,dev_object,0x801801,0,(uintptr_t)&p,sizeof(p),~0u};
    int r=real_ioctl(sub_fd,_IOWR('F',0x2a,Control),&c);
    fprintf(stderr,"owned PTE query syscall=%d status=%x va=%x\n",r,c.status,va_object);
    if(!r&&!c.status)for(unsigned i=0;i<5;i++)if(p.blocks[i].page)
        fprintf(stderr,"owned PTE page=%llu entry=%llu flags=%x cached=%u aperture=%u\n",(unsigned long long)p.blocks[i].page,(unsigned long long)p.blocks[i].entry,p.blocks[i].flags,(p.blocks[i].flags>>11)&3,(p.blocks[i].flags>>3)&15);
    int barfd=open("/sys/bus/pci/devices/0000:00:07.0/resource0",O_RDONLY|O_SYNC);
    if(barfd>=0){
        void *bar=mmap(0,0x1000000,PROT_READ,MAP_SHARED,barfd,0);
        if(bar!=MAP_FAILED){
            for(unsigned a=0x17e290;a<=0x17e2bc;a+=4)fprintf(stderr,"active cache %x=%x\n",a,*(volatile uint32_t*)((char*)bar+a));
            munmap(bar,0x1000000);
        }
        close(barfd);
    }
    return r?r:c.status;
}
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
void owned_host_arm(int state){armed=state;}
int ioctl(int fd,unsigned long request,...){
    va_list ap;va_start(ap,request);void* arg=va_arg(ap,void*);va_end(ap);
    if(!real_ioctl)real_ioctl=dlsym(RTLD_NEXT,"ioctl");
    int changed=0;
    if(armed && _IOC_TYPE(request)=='F' && _IOC_NR(request)==0x27 && _IOC_SIZE(request)==56){
        uint32_t *p=arg;
        /* Only NV01_MEMORY_SYSTEM_OS_DESCRIPTOR in the explicitly armed allocation. */
        if(p[3]==0x71){
            host_root=p[0];host_memory=p[2];
            if(getenv("HOST_ALLOCATION_CACHE_ENABLE")){
                fprintf(stderr,"owned host cache flags %x -> %x\n",p[4],p[4]|(1u<<18));
                p[4]|=1u<<18;changed=1;
            }
        }
    }
    if(armed && request==33){
        External *p=arg;
        if(p->root==host_root && p->memory==host_memory && p->count==1){
            host_base=p->base;host_length=p->length;
            if(getenv("HOST_CACHE_ENABLE")){
                fprintf(stderr,"owned host map cache %u -> 2, bytes=%llu\n",p->attr[0].caching,(unsigned long long)p->length);
                p->attr[0].caching=2;
            }
        }else{fprintf(stderr,"unexpected owned host map; refusing\n");abort();}
    }
    if(armed){
        unsigned n=_IOC_SIZE(request);
        fprintf(stderr,"host trace pre fd=%d request=%lx type=%x nr=%x size=%u",fd,request,(unsigned)_IOC_TYPE(request),(unsigned)_IOC_NR(request),n);
        if(_IOC_TYPE(request)=='F' && n && n<=256){
            for(unsigned i=0;i+4<=n;i+=4){uint32_t v;memcpy(&v,(char*)arg+i,4);fprintf(stderr," %x",v);}
        }
        fputc('\n',stderr);
    }
    int result=real_ioctl(fd,request,arg);
    if(changed)fprintf(stderr,"owned host cache syscall=%d status=%x\n",result,((uint32_t*)arg)[10]);
    if(!result&&_IOC_TYPE(request)=='F'&&_IOC_NR(request)==0x2b){
        uint32_t *p=arg;unsigned size=_IOC_SIZE(request);
        if((size==32||size==48)&&p[3]==0x2080&&p[size==48?10:7]==0){
            sub_root=p[0];sub_object=p[2];sub_fd=fd;dev_object=p[1];
        }
    }
    if(!result&&request==25){
        uint32_t *p=arg;
        if(p[7]==0){va_root=p[5];va_object=p[6];}
    }
    return result;
}
