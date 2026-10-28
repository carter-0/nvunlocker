#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/ioctl.h>
struct control {uint32_t client,object,cmd,flags;void*params;uint32_t size,status;};
int ioctl(int fd,unsigned long request,...){
 va_list args;va_start(args,request);void*p=va_arg(args,void*);va_end(args);
 static int(*real_ioctl)(int,unsigned long,...);
 if(!real_ioctl)real_ioctl=dlsym(RTLD_NEXT,"ioctl");
 struct control*c=p;int watch=(request&255)==0x2a && ((request>>16)&0x3fff)==sizeof(*c) && c && (c->cmd==0x2080d031 || c->cmd==0x20809029);
 if(watch){fprintf(stderr,"CLOCK_IOCTL before cmd=%08x size=%u data=",c->cmd,c->size);for(unsigned i=0;i<c->size;i++)fprintf(stderr,"%02x",((unsigned char*)c->params)[i]);fprintf(stderr,"\n");}
 int result=real_ioctl(fd,request,p);
 if(watch){fprintf(stderr,"CLOCK_IOCTL after cmd=%08x result=%d status=%08x data=",c->cmd,result,c->status);for(unsigned i=0;i<c->size;i++)fprintf(stderr,"%02x",((unsigned char*)c->params)[i]);fprintf(stderr,"\n");}
 return result;
}
