"""Install a temporary, explicitly triggered FECS patch-list test hook."""
from pathlib import Path
base=Path('/root/tensor-unlock/nvidia-open-580.95.05/src/nvidia/src/kernel/gpu/gr')
p=base/'kernel_graphics_context.c'
s=p.with_suffix('.ctx-original').read_text()
s=s.replace('#include "rmapi/client.h"\n','#include "rmapi/client.h"\n\nstatic KernelGraphicsContext *gb202LastCtx, *gb202RouteCtx;\n')
needle='''        case NV2080_CTRL_GPU_PROMOTE_CTX_BUFFER_ID_PATCH:
            pKernelGraphicsContextUnicast->bKGrPatchCtxBufferInitialized = NV_TRUE;
            break;'''
s=s.replace(needle,needle.replace('            break;', '''            if ((pGpu->idInfo.PCIDeviceID >> 16) == 0x2b85)
                gb202LastCtx = pKernelGraphicsContext;
            break;'''))
start=s.index('kgrctxDestruct_IMPL\n');pos=s.index('{',start)+1
s=s[:pos]+'''
    if (gb202LastCtx == pKernelGraphicsContext) gb202LastCtx = NULL;
    if (gb202RouteCtx == pKernelGraphicsContext) gb202RouteCtx = NULL;
'''+s[pos:]
s+='''
void gb202CtxProbe(OBJGPU *pGpu, NvU32 action)
{
    KernelGraphicsContextUnicast *pU;
    MEMORY_DESCRIPTOR *pMain=NULL, *pPatch;
    volatile NvU32 *m, *p;
    static NvU32 ss0, ss1, scratch, changed;
    NvU32 n=0;
    if ((pGpu->idInfo.PCIDeviceID >> 16) != 0x2b85 || action < 1 || action > 6) return;
    if (action==1)
    {
        gb202RouteCtx=gb202LastCtx;
        ss0=GPU_REG_RD32(pGpu,0x82381c); ss1=GPU_REG_RD32(pGpu,0x823820);
        scratch=GPU_REG_RD32(pGpu,0x148c); changed=0;
    }
    if (gb202RouteCtx==NULL) return;
    if (kgrctxGetUnicast(pGpu,gb202RouteCtx,&pU)!=NV_OK ||
        kgrctxGetMainContextBuffer(pGpu,gb202RouteCtx,&pMain)!=NV_OK) return;
    pPatch=pU->ctxPatchBuffer.pMemDesc;
    if(pMain==NULL || pPatch==NULL) return;
    m=memdescMapInternal(pGpu,pMain,0); p=memdescMapInternal(pGpu,pPatch,0);
    if(m!=NULL && p!=NULL)
    {
        NV_PRINTF(LEVEL_ERROR,"CTXROUTE action=%u count=%u mask=%08x ss0=%08x ss1=%08x marker=%08x\\n",
                  action,m[4],GPU_REG_RD32(pGpu,0x823804),GPU_REG_RD32(pGpu,0x82381c),GPU_REG_RD32(pGpu,0x823820),GPU_REG_RD32(pGpu,0x148c));
        if(action>=2 && action<=5 && m[4]==0 && (m[3]>>16)==0xcafe)
        {
            p[n++]=0x148c; p[n++]=action==5 ? scratch : 0x50900001;
            if(action==2 || action==4 || (action==5 && (changed&1)))
            {
                p[n++]=0x82381c; p[n++]=action==5 ? ss0 : 0x88888888;
                if(action!=5) changed|=1;
            }
            if(action==3 || action==4 || (action==5 && (changed&2)))
            {
                p[n++]=0x823820; p[n++]=action==5 ? ss1 : 8;
                if(action!=5) changed|=2;
            }
            if(action!=5) { p[n++]=0x148c; p[n++]=0x50900002; }
            m[4]=n/2;
            NV_PRINTF(LEVEL_ERROR,"CTXROUTE prepared %u entries\\n",n/2);
        }
    }
    if(p!=NULL) memdescUnmapInternal(pGpu,pPatch,0);
    if(m!=NULL) memdescUnmapInternal(pGpu,pMain,0);
    memdescFlushCpuCaches(pGpu,pPatch); memdescFlushCpuCaches(pGpu,pMain);
}
'''
p.write_text(s)
p2=base/'kernel_graphics.c';t=p2.with_suffix('.ctx-original').read_text()
start=t.index('subdeviceCtrlCmdKGrGetSmIssueRateModifier_IMPL\n');pos=t.index('    NV_ASSERT_OR_RETURN(rmapiLockIsOwner()',start)
t=t[:pos]+'''    extern void gb202CtxProbe(OBJGPU *pGpu, NvU32 action);
    if ((pParams->imla0 & 0xf0) == 0xd0) gb202CtxProbe(pGpu,pParams->imla0 & 0xf);
\n'''+t[pos:];p2.write_text(t)
print('explicitly triggered selector-only context route installed')
