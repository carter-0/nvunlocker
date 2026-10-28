#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <time.h>

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec+t.tv_nsec/1e9; }
static void load(const char *path, uint32_t *data) { FILE *f=fopen(path,"rb"); if(!f || fread(data,1,480,f)!=480) exit(2); fclose(f); }

int main(void) {
    uint32_t expected[120], replacement[120], got[120];
    load("vfe-boot-original.bin",expected); load("vfe-boot-scratch.bin",replacement);
    if(expected[0]!=13 || replacement[0]!=7 || replacement[0x16c/4]!=0x148c ||
       replacement[0x170/4]!=0x148c || replacement[0x174/4]!=0x50905123) return 3;
    int fd=open("/sys/bus/pci/devices/0000:00:07.0/resource0",O_RDWR|O_SYNC);
    volatile uint32_t *bar=mmap(NULL,0x1000000,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);
    if(fd<0 || bar==MAP_FAILED) return 4;
    const uint64_t phys=0x7f4dc13e0ULL;
    const size_t off=(0x700000+(phys&0xffff))/4, win=0x10fd40/4;
    int cleared=0, matched=0; unsigned long polls=0;
    double start=now(); setbuf(stdout,NULL); puts("monitor ready; waiting for zeroed buffer then complete stock entry");
    while(now()-start<30) {
        uint32_t old=bar[win];
        if((old>>16)==0xbadf) break;
        bar[win]=(old&~0x7fffffU)|(uint32_t)(phys>>16); (void)bar[win];
        uint32_t first=bar[off], next=bar[off+120], last=bar[off+0x15c/4];
        if(first==0 && last==0) cleared=1;
        if(cleared && first==13 && next==13 && last==0x0d0a) {
            for(int i=0;i<120;i++) got[i]=bar[off+i];
            if(memcmp(got,expected,480)==0) {
                for(int i=119;i>=1;i--) bar[off+i]=replacement[i];
                bar[off]=replacement[0];
                for(int i=0;i<120;i++) got[i]=bar[off+i];
                matched=memcmp(got,replacement,480)==0;
                bar[win]=old;
                printf("patched=%d after %.6fs polls=%lu scratch=%08x\n",matched,now()-start,polls,bar[0x148c/4]);
                break;
            }
        }
        bar[win]=old; polls++;
        struct timespec pause={0,20000}; nanosleep(&pause,NULL);
    }
    printf("finished cleared=%d matched=%d elapsed=%.3f scratch=%08x\n",cleared,matched,now()-start,bar[0x148c/4]);
    munmap((void *)bar,0x1000000);close(fd);return matched?0:5;
}
