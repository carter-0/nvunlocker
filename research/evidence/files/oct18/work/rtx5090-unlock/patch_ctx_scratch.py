from pathlib import Path
p=Path('/root/tensor-unlock/nvidia-open-580.95.05/src/nvidia/src/kernel/gpu/gr/kernel_graphics_context.c')
s=p.read_text();s=s[:s.index('\nvoid gb202CtxProbe(OBJGPU *pGpu)')]
s=s.replace('static KernelGraphicsContext *gb202ProbeCtx;', 'static KernelGraphicsContext *gb202ProbeCtx;\nstatic KernelGraphicsContext *gb202TargetCtx;\nstatic NvU32 gb202ProbeStep;')
s=s.replace('''    if (gb202ProbeCtx == pKernelGraphicsContext)
        gb202ProbeCtx = NULL;''','''    if (gb202ProbeCtx == pKernelGraphicsContext)
        gb202ProbeCtx = NULL;
    if (gb202TargetCtx == pKernelGraphicsContext)
        gb202TargetCtx = NULL;''')
s+='''
void gb202CtxProbe(OBJGPU *pGpu)
{
    KernelGraphicsContextUnicast *pU;
    MEMORY_DESCRIPTOR *pMain = NULL, *pPatch;
    volatile NvU32 *mainWords, *patchWords;
    if ((pGpu->idInfo.PCIDeviceID >> 16) != 0x2b85) return;
    if (gb202ProbeStep == 0) gb202TargetCtx = gb202ProbeCtx;
    if (gb202TargetCtx == NULL) return;
    if (kgrctxGetUnicast(pGpu, gb202TargetCtx, &pU) != NV_OK ||
        kgrctxGetMainContextBuffer(pGpu, gb202TargetCtx, &pMain) != NV_OK) return;
    pPatch = pU->ctxPatchBuffer.pMemDesc;
    if (pMain == NULL || pPatch == NULL) return;
    mainWords = memdescMapInternal(pGpu,pMain,0);
    patchWords = memdescMapInternal(pGpu,pPatch,0);
    if (mainWords != NULL && patchWords != NULL)
    {
        NV_PRINTF(LEVEL_ERROR,"CTXSCRATCH step=%u count=%u magic=%08x patchVA=%08x:%08x scratch=%08x\\n",
                  gb202ProbeStep,mainWords[4],mainWords[3],mainWords[6],mainWords[5],GPU_REG_RD32(pGpu,0x148c));
        if (gb202ProbeStep == 1 && mainWords[4] == 0 && (mainWords[3] >> 16) == 0xcafe)
        {
            patchWords[0] = 0x148c;
            patchWords[1] = 0x50901234;
            mainWords[4] = 1;
            NV_PRINTF(LEVEL_ERROR,"CTXSCRATCH installed single patch entry\\n");
        }
        ++gb202ProbeStep;
    }
    if (patchWords != NULL) memdescUnmapInternal(pGpu,pPatch,0);
    if (mainWords != NULL) memdescUnmapInternal(pGpu,pMain,0);
    memdescFlushCpuCaches(pGpu,pPatch);
    memdescFlushCpuCaches(pGpu,pMain);
}
'''
p.write_text(s)
print('scratch-only context-patch test installed')
