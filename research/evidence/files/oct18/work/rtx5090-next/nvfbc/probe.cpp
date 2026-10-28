#include "NvFBC.h"
#include <X11/Xlib.h>
#include <dlfcn.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
struct Fbc {
 NVFBC_API_FUNCTION_LIST api{};
 NVFBC_SESSION_HANDLE handle=0;
 bool session=false;
 ~Fbc(){
  if(session){NVFBC_DESTROY_CAPTURE_SESSION_PARAMS p{};p.dwVersion=NVFBC_DESTROY_CAPTURE_SESSION_PARAMS_VER;api.nvFBCDestroyCaptureSession(handle,&p);}
  if(handle){NVFBC_DESTROY_HANDLE_PARAMS p{};p.dwVersion=NVFBC_DESTROY_HANDLE_PARAMS_VER;api.nvFBCDestroyHandle(handle,&p);}
 }
 bool step(const char* name,NVFBCSTATUS result){
  printf("{\"stage\":\"%s\",\"status\":%d}\n",name,result);fflush(stdout);
  if(result!=NVFBC_SUCCESS&&api.nvFBCGetLastErrorStr)fprintf(stderr,"%s: %s\n",name,api.nvFBCGetLastErrorStr(handle));
  return result==NVFBC_SUCCESS;
 }
};
struct DisplayOwner {
 Display* display=nullptr;GC gc=nullptr;
 ~DisplayOwner(){if(gc)XFreeGC(display,gc);if(display)XCloseDisplay(display);}
};
int main(){
 const char* displayName=getenv("DISPLAY");
 if(!displayName||strcmp(displayName,":99")){fprintf(stderr,"Use only the owned temporary :99 test server\n");return 2;}
 void* lib=dlopen("libnvidia-fbc.so.1",RTLD_NOW);if(!lib){fprintf(stderr,"%s\n",dlerror());return 2;}
 auto create=(PNVFBCCREATEINSTANCE)dlsym(lib,"NvFBCCreateInstance");if(!create)return 2;
 Fbc f;f.api.dwVersion=NVFBC_VERSION;
 if(!f.step("create_instance",create(&f.api)))return 1;
 NVFBC_CREATE_HANDLE_PARAMS hp{};hp.dwVersion=NVFBC_CREATE_HANDLE_PARAMS_VER;hp.eBackend=NVFBC_BACKEND_X11;
 if(!f.step("create_handle",f.api.nvFBCCreateHandle(&f.handle,&hp)))return 0;
 NVFBC_GET_STATUS_PARAMS status{};status.dwVersion=NVFBC_GET_STATUS_PARAMS_VER;
 if(!f.step("get_status",f.api.nvFBCGetStatus(f.handle,&status)))return 0;
 printf("{\"capture_possible\":%d,\"can_create\":%d,\"width\":%u,\"height\":%u,\"api_version\":%u}\n",status.bIsCapturePossible,status.bCanCreateNow,status.screenSize.w,status.screenSize.h,status.dwNvFBCVersion);
 if(!status.bIsCapturePossible||!status.bCanCreateNow)return 0;
 DisplayOwner x;x.display=XOpenDisplay(":99");if(!x.display)return 2;
 Window root=DefaultRootWindow(x.display);x.gc=XCreateGC(x.display,root,0,nullptr);
 const unsigned width=status.screenSize.w,height=status.screenSize.h;
 if(width!=128||height!=128)return 2;
 NVFBC_CREATE_CAPTURE_SESSION_PARAMS cp{};cp.dwVersion=NVFBC_CREATE_CAPTURE_SESSION_PARAMS_VER;cp.eCaptureType=NVFBC_CAPTURE_TO_SYS;cp.eTrackingType=NVFBC_TRACKING_SCREEN;
 if(!f.step("create_capture_session",f.api.nvFBCCreateCaptureSession(f.handle,&cp)))return 0;f.session=true;
 void* pixels=nullptr;NVFBC_TOSYS_SETUP_PARAMS setup{};setup.dwVersion=NVFBC_TOSYS_SETUP_PARAMS_VER;setup.eBufferFormat=NVFBC_BUFFER_FORMAT_BGRA;setup.ppBuffer=&pixels;
 if(!f.step("setup_to_system",f.api.nvFBCToSysSetUp(f.handle,&setup)))return 0;
 unsigned totalErrors=0;
 for(unsigned frame=0;frame<4;frame++){
  for(unsigned y=0;y<height;y++){
   unsigned r=(y*3+frame*17)&255,g=(y*5+frame*31)&255,b=(y*7+frame*47)&255;
   XSetForeground(x.display,x.gc,(r<<16)|(g<<8)|b);XFillRectangle(x.display,root,x.gc,0,y,width,1);
  }
  XSync(x.display,False);
  NVFBC_FRAME_GRAB_INFO got{};NVFBC_TOSYS_GRAB_FRAME_PARAMS gp{};gp.dwVersion=NVFBC_TOSYS_GRAB_FRAME_PARAMS_VER;gp.dwFlags=NVFBC_TOSYS_GRAB_FLAGS_NOWAIT|NVFBC_TOSYS_GRAB_FLAGS_FORCE_REFRESH;gp.dwTimeoutMs=100;gp.pFrameGrabInfo=&got;
  if(!f.step("grab_frame",f.api.nvFBCToSysGrabFrame(f.handle,&gp)))return 0;
  if(!pixels||got.dwWidth!=width||got.dwHeight!=height||got.dwByteSize<width*height*4)return 2;
  unsigned errors=0;auto p=(const uint8_t*)pixels;
  for(unsigned y=0;y<height;y++)for(unsigned column=0;column<width;column++){
   unsigned i=(y*width+column)*4;
   if(p[i]!=((y*7+frame*47)&255)||p[i+1]!=((y*5+frame*31)&255)||p[i+2]!=((y*3+frame*17)&255))errors++;
  }
  totalErrors+=errors;
  printf("{\"kind\":\"captured_frame\",\"frame\":%u,\"checked_pixels\":%u,\"errors\":%u}\n",frame,width*height,errors);fflush(stdout);
 }
 return totalErrors?3:0;
}
