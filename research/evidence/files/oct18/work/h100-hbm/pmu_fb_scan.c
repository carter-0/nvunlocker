#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <unistd.h>

int main(void) {
    int fd = open("/sys/bus/pci/devices/0000:01:00.0/resource0", O_RDWR | O_SYNC);
    if (fd < 0) return 1;
    volatile uint32_t *bar = mmap(NULL, 0x1000000, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (bar == MAP_FAILED) return 2;
    uint32_t old = bar[0x10fd40/4];
    unsigned hits = 0;
    unsigned nonzero = 0, denied = 0;
    for (uint64_t base = 0x13d0000000ull; base < 0x1400000000ull; base += 0x10000) {
        bar[0x10fd40/4] = (old & ~0x7fffffu) | (uint32_t)(base >> 16);
        (void)bar[0x10fd40/4];
        for (unsigned off = 0x200; off < 0x10000; off += 0x800) {
            uint32_t header = bar[(0x700000+off)/4];
            nonzero += header != 0;
            denied += header == 0xbad0ac00u;
            if ((header & 0x00ffff00u) == 0x00030f00u) {
                printf("heap-candidate %llx", (unsigned long long)(base+off));
                for (unsigned j=0; j<0x20 && off+j<0x10000; j+=4) printf(" %08x",bar[(0x700000+off+j)/4]);
                puts(""); hits++;
            }
        }
        bar[0x10fd40/4] = old;
        if ((base & 0xffffff) == 0xff0000) {printf("scanned-through %llx hits=%u nonzero=%u denied=%u\n",(unsigned long long)(base+0x10000),hits,nonzero,denied);fflush(stdout);nonzero=denied=0;}
    }
    bar[0x10fd40/4] = old;
    munmap((void*)bar, 0x1000000); close(fd);
    return 0;
}
