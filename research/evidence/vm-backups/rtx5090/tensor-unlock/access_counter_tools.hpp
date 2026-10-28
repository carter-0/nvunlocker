#pragma once
#include "uvm_ioctl.h"
#include <sys/mman.h>
#include <sys/ioctl.h>
#include <fcntl.h>
#include <dirent.h>
#include <unistd.h>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <set>
#include <vector>
#include <algorithm>

struct CounterTools {
    static constexpr unsigned ENTRIES=4096;
    int fd=-1;
    UvmEventEntry_V2 *queue=nullptr;
    UvmToolsEventControlData *ctrl=nullptr;
    std::set<uint64_t> migrated;
    uint64_t total_own_events=0;
    bool start() {
        queue=(UvmEventEntry_V2*)mmap(nullptr,sizeof(*queue)*ENTRIES,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);
        ctrl=(UvmToolsEventControlData*)mmap(nullptr,4096,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);
        if(queue==MAP_FAILED||ctrl==MAP_FAILED)return false;
        DIR *dir=opendir("/proc/self/fd"); if(!dir)return false;
        std::vector<int> candidates;
        for(dirent *e;(e=readdir(dir));){
            char path[128],target[256];
            snprintf(path,sizeof(path),"/proc/self/fd/%s",e->d_name);
            auto n=readlink(path,target,sizeof(target)-1);
            if(n<=0)continue;target[n]=0;
            if(!strcmp(target,"/dev/nvidia-uvm"))candidates.push_back(atoi(e->d_name));
        }
        closedir(dir);
        for(int uvmfd:candidates){
            fd=open("/dev/nvidia-uvm-tools",O_RDWR|O_CLOEXEC);if(fd<0)return false;
            UVM_TOOLS_INIT_EVENT_TRACKER_V2_PARAMS init{};
            init.queueBuffer=(uint64_t)queue;init.queueBufferSize=ENTRIES;
            init.controlBuffer=(uint64_t)ctrl;init.uvmFd=uvmfd;init.allProcessors=1;
            if(ioctl(fd,UVM_TOOLS_INIT_EVENT_TRACKER_V2,&init)==0&&init.rmStatus==0)break;
            close(fd);fd=-1;
        }
        if(fd<0)return false;
        UVM_TOOLS_EVENT_QUEUE_ENABLE_EVENTS_PARAMS enable{};
        enable.eventTypeFlags=UVM_EVENT_ENABLE_TEST_ACCESS_COUNTER;
        if(ioctl(fd,UVM_TOOLS_EVENT_QUEUE_ENABLE_EVENTS,&enable)||enable.rmStatus){
            fprintf(stderr,"tools enable status=%x\n",enable.rmStatus);return false;
        }
        printf("{\"tools_enabled\":true,\"entry_size\":%zu}\n",sizeof(*queue));fflush(stdout);
        return true;
    }
    std::vector<uint64_t> drain(uint64_t base,size_t bytes,int round) {
        std::set<uint64_t> regions;
        unsigned events=0,in_range=0;
        uint64_t min_addr=~0ull,max_addr=0;
        unsigned get=__atomic_load_n(&ctrl->get_behind,__ATOMIC_ACQUIRE);
        unsigned put=__atomic_load_n(&ctrl->put_behind,__ATOMIC_ACQUIRE);
        while(get!=put){
            const auto entry=queue[get];
            if(entry.testEventData.eventType==UvmEventTypeTestAccessCounter){
                ++events;auto &e=entry.testEventData.accessCounter;
                if(e.address>=base&&e.address<base+bytes){
                    ++in_range;min_addr=std::min(min_addr,uint64_t(e.address));max_addr=std::max(max_addr,uint64_t(e.address));
                    // Current configuration is read back as 2MiB granularity.
                    uint64_t a=e.address & ~uint64_t((1u<<21)-1);
                    if(a>=base&&a+(1u<<21)<=base+bytes)regions.insert(a);
                }
            }
            get=(get+1)&(ENTRIES-1);
        }
        __atomic_store_n(&ctrl->get_ahead,get,__ATOMIC_RELEASE);
        __atomic_store_n(&ctrl->get_behind,get,__ATOMIC_RELEASE);
        total_own_events+=in_range;
        printf("{\"round\":%d,\"counter_events\":%u,\"own_allocation_events\":%u,\"regions_2MiB\":%zu,\"min_offset\":%llu,\"max_offset\":%llu,\"dropped\":%llu}\n",round,events,in_range,regions.size(),in_range?(unsigned long long)(min_addr-base):0,in_range?(unsigned long long)(max_addr-base):0,(unsigned long long)ctrl->dropped[63]);fflush(stdout);
        std::vector<uint64_t> fresh;
        for(auto a:regions)if(migrated.insert(a).second)fresh.push_back(a);
        return fresh;
    }
    void stop(){
        if(fd>=0){close(fd);fd=-1;}
        if(queue&&queue!=MAP_FAILED){munmap(queue,sizeof(*queue)*ENTRIES);queue=nullptr;}
        if(ctrl&&ctrl!=MAP_FAILED){munmap(ctrl,4096);ctrl=nullptr;}
    }
    ~CounterTools(){stop();}
};
