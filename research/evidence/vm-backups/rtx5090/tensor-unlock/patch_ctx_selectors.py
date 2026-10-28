from pathlib import Path
p=Path('/root/tensor-unlock/nvidia-open-580.95.05/src/nvidia/src/kernel/gpu/gr/kernel_graphics_context.c')
s=p.read_text();s=s[:s.index('\nvoid gb202CtxProbe(OBJGPU *pGpu)')]
s+='''
void gb202CtxProbe(OBJGPU *pGpu)
{
    KernelGraphicsContextUnicast *pU;
    MEMORY_DESCRIPTOR *pMain = NULL, *pPatch;
    volatile NvU32 *mainWords, *patchWords;
    static NvU32 originalMask, originalSs0, originalSs1, originalScratch;
    if ((pGpu->idInfo.PCIDeviceID >> 16) != 0x2b85) return;
    if (gb202ProbeStep == 0)
    {
        gb202TargetCtx = gb202ProbeCtx;
        originalMask=GPU_REG_RD32(pGpu,0x823804);
        originalSs0=GPU_REG_RD32(pGpu,0x82381c);
        originalSs1=GPU_REG_RD32(pGpu,0x823820);
        originalScratch=GPU_REG_RD32(pGpu,0x148c);
    }
    if (gb202TargetCtx == NULL) return;
    if (kgrctxGetUnicast(pGpu, gb202TargetCtx, &pU) != NV_OK ||
        kgrctxGetMainContextBuffer(pGpu, gb202TargetCtx, &pMain) != NV_OK) return;
    pPatch=pU->ctxPatchBuffer.pMemDesc;
    if (pMain==NULL || pPatch==NULL) return;
    mainWords=memdescMapInternal(pGpu,pMain,0);
    patchWords=memdescMapInternal(pGpu,pPatch,0);
    if (mainWords!=NULL && patchWords!=NULL)
    {
        NV_PRINTF(LEVEL_ERROR,"CTXSELECT step=%u count=%u mask=%08x ss0=%08x ss1=%08x scratch=%08x\\n",
                  gb202ProbeStep,mainWords[4],GPU_REG_RD32(pGpu,0x823804),GPU_REG_RD32(pGpu,0x82381c),GPU_REG_RD32(pGpu,0x823820),GPU_REG_RD32(pGpu,0x148c));
        if ((gb202ProbeStep==1 || gb202ProbeStep==2) && mainWords[4]==0 && (mainWords[3]>>16)==0xcafe)
        {
            if (gb202ProbeStep==1)
            {
                patchWords[0]=0x148c;   patchWords[1]=0x50905678;
                patchWords[2]=0x823804; patchWords[3]=0xffffffff;
                patchWords[4]=0x82381c; patchWords[5]=0x88888888;
                patchWords[6]=0x823820; patchWords[7]=8;
            }
            else
            {
                patchWords[0]=0x148c;   patchWords[1]=originalScratch;
                patchWords[2]=0x82381c; patchWords[3]=originalSs0;
                patchWords[4]=0x823820; patchWords[5]=originalSs1;
                patchWords[6]=0x823804; patchWords[7]=originalMask;
            }
            mainWords[4]=4;
            NV_PRINTF(LEVEL_ERROR,"CTXSELECT installed %s patch list\\n",gb202ProbeStep==1 ? "test" : "restore");
        }
        ++gb202ProbeStep;
    }
    if (patchWords!=NULL) memdescUnmapInternal(pGpu,pPatch,0);
    if (mainWords!=NULL) memdescUnmapInternal(pGpu,pMain,0);
    memdescFlushCpuCaches(pGpu,pPatch);
    memdescFlushCpuCaches(pGpu,pMain);
}
'''
p.write_text(s)
print('tensor selector context-patch experiment installed')
