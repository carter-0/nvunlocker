from pathlib import Path
base=Path('/root/tensor-unlock/nvidia-open-580.95.05/src/nvidia/src/kernel/gpu/gr')
p=base/'kernel_graphics_context.c'
s=p.with_suffix('.ctx-original').read_text()
include='#include "rmapi/client.h"\n'
s=s.replace(include,include+'\nstatic KernelGraphicsContext *gb202ProbeCtx;\n')
needle='''        case NV2080_CTRL_GPU_PROMOTE_CTX_BUFFER_ID_PATCH:
            pKernelGraphicsContextUnicast->bKGrPatchCtxBufferInitialized = NV_TRUE;
            break;'''
s=s.replace(needle,needle.replace('            break;', '''            if ((pGpu->idInfo.PCIDeviceID >> 16) == 0x2b85)
                gb202ProbeCtx = pKernelGraphicsContext;
            break;'''))
start=s.index('kgrctxDestruct_IMPL\n'); brace=s.index('{',start)
s=s[:brace+1]+'''\n    if (gb202ProbeCtx == pKernelGraphicsContext)
        gb202ProbeCtx = NULL;
'''+s[brace+1:]
s+='''
void gb202CtxProbe(OBJGPU *pGpu)
{
    KernelGraphicsContextUnicast *pU;
    MEMORY_DESCRIPTOR *pMain = NULL;
    MEMORY_DESCRIPTOR *desc[2];
    NvU32 which, j;
    if (gb202ProbeCtx == NULL || (pGpu->idInfo.PCIDeviceID >> 16) != 0x2b85)
        return;
    if (kgrctxGetUnicast(pGpu, gb202ProbeCtx, &pU) != NV_OK ||
        kgrctxGetMainContextBuffer(pGpu, gb202ProbeCtx, &pMain) != NV_OK)
        return;
    desc[0]=pMain;
    desc[1]=pU->ctxPatchBuffer.pMemDesc;
    for (which=0; which<2; ++which)
    {
        NvU32 *words;
        if (desc[which] == NULL) continue;
        words=memdescMapInternal(pGpu,desc[which],TRANSFER_FLAGS_MAP_PROTECT_READABLE);
        if (words==NULL) continue;
        NV_PRINTF(LEVEL_ERROR,"CTXLATE %u size=%llu PA=%llx\\n",which,desc[which]->Size,memdescGetPhysAddr(desc[which],AT_GPU,0));
        for(j=0;j<128 && j*4+16<=desc[which]->Size;j+=4)
            NV_PRINTF(LEVEL_ERROR,"CTXLATE %u %03x: %08x %08x %08x %08x\\n",which,j*4,words[j],words[j+1],words[j+2],words[j+3]);
        memdescUnmapInternal(pGpu,desc[which],TRANSFER_FLAGS_MAP_PROTECT_READABLE);
    }
}
'''
p.write_text(s)
p2=base/'kernel_graphics.c';t=p2.read_text();bak=p2.with_suffix('.ctx-original')
if not bak.exists():bak.write_text(t)
t=bak.read_text();start=t.index('subdeviceCtrlCmdKGrGetSmIssueRateModifier_IMPL\n'); pos=t.index('    NV_ASSERT_OR_RETURN(rmapiLockIsOwner()',start)
t=t[:pos]+'''    extern void gb202CtxProbe(OBJGPU *pGpu);
    gb202CtxProbe(pGpu);
\n'''+t[pos:];p2.write_text(t)
print('late context probe installed')
