#define VK_USE_PLATFORM_XLIB_KHR
#include <vulkan/vulkan.h>
#include <X11/Xlib.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#ifndef VK_NV_present_barrier
struct VkPhysicalDevicePresentBarrierFeaturesNV { VkStructureType sType; void* pNext; VkBool32 presentBarrier; };
struct VkSurfaceCapabilitiesPresentBarrierNV { VkStructureType sType; void* pNext; VkBool32 presentBarrierSupported; };
constexpr VkStructureType VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_BARRIER_FEATURES_NV = VkStructureType(1000292000);
constexpr VkStructureType VK_STRUCTURE_TYPE_SURFACE_CAPABILITIES_PRESENT_BARRIER_NV = VkStructureType(1000292001);
#endif
#define CK(expr) do { VkResult r=(expr); if(r!=VK_SUCCESS){fprintf(stderr,"%s: %d\n",#expr,r);return 1;} }while(0)
int main() {
 const char* extensions[]={"VK_KHR_surface","VK_KHR_xlib_surface","VK_KHR_get_surface_capabilities2"};
 VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};app.pApplicationName="5090 present-barrier probe";app.apiVersion=VK_API_VERSION_1_1;
 VkInstanceCreateInfo info{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};info.pApplicationInfo=&app;info.enabledExtensionCount=3;info.ppEnabledExtensionNames=extensions;
 VkInstance instance;CK(vkCreateInstance(&info,nullptr,&instance));
 uint32_t count=0;CK(vkEnumeratePhysicalDevices(instance,&count,nullptr));std::vector<VkPhysicalDevice> gpus(count);CK(vkEnumeratePhysicalDevices(instance,&count,gpus.data()));
 VkPhysicalDevice gpu=VK_NULL_HANDLE;
 for(auto g:gpus){VkPhysicalDeviceProperties p;vkGetPhysicalDeviceProperties(g,&p);if(p.vendorID==0x10de&&p.deviceID==0x2b85)gpu=g;}
 if(!gpu)return 2;
 CK(vkEnumerateDeviceExtensionProperties(gpu,nullptr,&count,nullptr));std::vector<VkExtensionProperties> exts(count);CK(vkEnumerateDeviceExtensionProperties(gpu,nullptr,&count,exts.data()));
 bool advertised=false;for(auto e:exts)if(!strcmp(e.extensionName,"VK_NV_present_barrier"))advertised=true;
 printf("{\"kind\":\"present_barrier_extension\",\"advertised\":%s}\n",advertised?"true":"false");
 if(!advertised){vkDestroyInstance(instance,nullptr);return 0;}
 VkPhysicalDevicePresentBarrierFeaturesNV feature{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_BARRIER_FEATURES_NV};
 VkPhysicalDeviceFeatures2 features{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};features.pNext=&feature;vkGetPhysicalDeviceFeatures2(gpu,&features);
 printf("{\"kind\":\"present_barrier_feature\",\"supported\":%u}\n",feature.presentBarrier);
 Display* display=XOpenDisplay(nullptr);if(!display)return 3;
 Window window=XCreateSimpleWindow(display,DefaultRootWindow(display),0,0,80,80,0,0,0);XMapWindow(display,window);XSync(display,False);
 VkXlibSurfaceCreateInfoKHR surfaceInfo{VK_STRUCTURE_TYPE_XLIB_SURFACE_CREATE_INFO_KHR};surfaceInfo.dpy=display;surfaceInfo.window=window;
 VkSurfaceKHR surface;CK(vkCreateXlibSurfaceKHR(instance,&surfaceInfo,nullptr,&surface));
 VkPhysicalDeviceSurfaceInfo2KHR query{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SURFACE_INFO_2_KHR};query.surface=surface;
 VkSurfaceCapabilitiesPresentBarrierNV barrier{VK_STRUCTURE_TYPE_SURFACE_CAPABILITIES_PRESENT_BARRIER_NV};
 VkSurfaceCapabilities2KHR caps{VK_STRUCTURE_TYPE_SURFACE_CAPABILITIES_2_KHR};caps.pNext=&barrier;
 auto getCaps=(PFN_vkGetPhysicalDeviceSurfaceCapabilities2KHR)vkGetInstanceProcAddr(instance,"vkGetPhysicalDeviceSurfaceCapabilities2KHR");if(!getCaps)return 4;
 CK(getCaps(gpu,&query,&caps));
 printf("{\"kind\":\"present_barrier_surface\",\"supported\":%u,\"width\":%u,\"height\":%u}\n",barrier.presentBarrierSupported,caps.surfaceCapabilities.currentExtent.width,caps.surfaceCapabilities.currentExtent.height);
 vkGetPhysicalDeviceQueueFamilyProperties(gpu,&count,nullptr);std::vector<VkQueueFamilyProperties> queues(count);vkGetPhysicalDeviceQueueFamilyProperties(gpu,&count,queues.data());
 uint32_t family=~0u;for(uint32_t i=0;i<count;i++){VkBool32 present=0;CK(vkGetPhysicalDeviceSurfaceSupportKHR(gpu,i,surface,&present));if(present&&(queues[i].queueFlags&VK_QUEUE_GRAPHICS_BIT)){family=i;break;}}
 if(family==~0u)return 5;
 if(feature.presentBarrier){
  float priority=1;VkDeviceQueueCreateInfo queue{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};queue.queueFamilyIndex=family;queue.queueCount=1;queue.pQueuePriorities=&priority;
  const char* deviceExts[]={"VK_KHR_swapchain","VK_NV_present_barrier"};
  VkDeviceCreateInfo create{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};create.pNext=&feature;create.queueCreateInfoCount=1;create.pQueueCreateInfos=&queue;create.enabledExtensionCount=2;create.ppEnabledExtensionNames=deviceExts;
  VkDevice device;VkResult result=vkCreateDevice(gpu,&create,nullptr,&device);
  printf("{\"kind\":\"present_barrier_device_create\",\"result\":%d}\n",result);
  if(result==VK_SUCCESS)vkDestroyDevice(device,nullptr);
 }
 vkDestroySurfaceKHR(instance,surface,nullptr);XDestroyWindow(display,window);XCloseDisplay(display);vkDestroyInstance(instance,nullptr);
 return 0;
}
