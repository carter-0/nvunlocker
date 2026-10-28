from pathlib import Path
p=Path('/root/tensor-unlock/nvidia-open-580.95.05/src/nvidia/src/kernel/gpu/gr/kernel_graphics_context.c')
s=p.read_text()
needle='''        case NV2080_CTRL_GPU_PROMOTE_CTX_BUFFER_ID_PATCH:
            pKernelGraphicsContextUnicast->bKGrPatchCtxBufferInitialized = NV_TRUE;
            break;'''
replacement='''        case NV2080_CTRL_GPU_PROMOTE_CTX_BUFFER_ID_PATCH:
            pKernelGraphicsContextUnicast->bKGrPatchCtxBufferInitialized = NV_TRUE;
            /* GB202 context-patch path probe: read the initialized buffers. */
            if ((pGpu->idInfo.PCIDeviceID >> 16) == 0x2b85)
            {
                static NvU32 probeCount;
                MEMORY_DESCRIPTOR *pMain = NULL;
                MEMORY_DESCRIPTOR *pPatch = pKernelGraphicsContextUnicast->ctxPatchBuffer.pMemDesc;
                NvU32 *pWords;
                NvU32 j;
                if (probeCount++ >= 4)
                    break;
                if (kgrctxGetMainContextBuffer(pGpu, pKernelGraphicsContext, &pMain) == NV_OK && pMain != NULL)
                {
                    pWords = memdescMapInternal(pGpu, pMain, 0);
                    if (pWords != NULL)
                    {
                        NV_PRINTF(LEVEL_ERROR, "CTXPROBE MAIN size=%llu PA=%llx\\n", pMain->Size, memdescGetPhysAddr(pMain, AT_GPU, 0));
                        for (j=0; j<64 && j*4+16<=pMain->Size; j+=4)
                            NV_PRINTF(LEVEL_ERROR, "CTXPROBE MAIN %03x: %08x %08x %08x %08x\\n",j*4,pWords[j],pWords[j+1],pWords[j+2],pWords[j+3]);
                        memdescUnmapInternal(pGpu, pMain, 0);
                    }
                }
                pWords = memdescMapInternal(pGpu, pPatch, 0);
                if (pWords != NULL)
                {
                    NV_PRINTF(LEVEL_ERROR, "CTXPROBE PATCH size=%llu PA=%llx\\n", pPatch->Size, memdescGetPhysAddr(pPatch, AT_GPU, 0));
                    for (j=0; j<64 && j*4+16<=pPatch->Size; j+=4)
                        NV_PRINTF(LEVEL_ERROR, "CTXPROBE PATCH %03x: %08x %08x %08x %08x\\n",j*4,pWords[j],pWords[j+1],pWords[j+2],pWords[j+3]);
                    memdescUnmapInternal(pGpu, pPatch, 0);
                }
            }
            break;'''
assert s.count(needle)==1
p.with_suffix('.ctx-original').write_text(s)
p.write_text(s.replace(needle,replacement))
print('installed context buffer read probe')
