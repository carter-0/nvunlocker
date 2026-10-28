/* One bounded DEVICE_ID selector check on active FBPA0, using host MMIO.
 * No PMU messages, firmware edits, reset/repair instructions or fuse writes.
 * Offsets are experimental bridge observations, not published GH100 ABI.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <unistd.h>

enum { MAP_BYTES=0x1000000, INSTR=0x903cb4/4, MODE=0x903cb8/4,
       DATA=0x903cbc/4, SHADOW_WIR=0x903cc0/4, SHADOW_WDR=0x903cc4/4 };

int main(void) {
    int fd=open("/sys/bus/pci/devices/0000:01:00.0/resource0",O_RDWR|O_SYNC);
    if(fd<0){perror("open");return 1;}
    volatile uint32_t *r=mmap(NULL,MAP_BYTES,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);
    if(r==MAP_FAILED){perror("mmap");close(fd);return 1;}
    uint32_t old_i=r[INSTR],old_m=r[MODE];
    if(old_i!=15 || old_m!=8){fprintf(stderr,"Unexpected initial selector %x/%x\n",old_i,old_m);munmap((void*)r,MAP_BYTES);close(fd);return 2;}
    r[INSTR]=0xf0e;
    __sync_synchronize();
    uint32_t immediate_i=r[INSTR], immediate_m=0, data=0, swir=0, swdr=0;
    if(immediate_i==0xf0e){
        r[MODE]=82;
        __sync_synchronize();
        immediate_m=r[MODE];
        data=r[DATA]; swir=r[SHADOW_WIR]; swdr=r[SHADOW_WDR];
    }
    r[INSTR]=old_i;
    r[MODE]=old_m;
    __sync_synchronize();
    uint32_t final_i=r[INSTR],final_m=r[MODE];
    printf("{\"instruction_readback\":\"0x%x\",\"mode_readback\":\"0x%x\",\"data\":\"0x%x\",\"shadow_wir\":\"0x%x\",\"shadow_wdr\":\"0x%x\",\"restored_instruction\":%u,\"restored_mode\":%u}\n",immediate_i,immediate_m,data,swir,swdr,final_i,final_m);
    munmap((void*)r,MAP_BYTES);close(fd);
    return final_i==old_i && final_m==old_m ? 0 : 3;
}
