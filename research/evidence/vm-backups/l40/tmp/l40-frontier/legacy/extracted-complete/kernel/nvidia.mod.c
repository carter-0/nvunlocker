#include <linux/module.h>
#define INCLUDE_VERMAGIC
#include <linux/build-salt.h>
#include <linux/elfnote-lto.h>
#include <linux/export-internal.h>
#include <linux/vermagic.h>
#include <linux/compiler.h>

#ifdef CONFIG_UNWINDER_ORC
#include <asm/orc_header.h>
ORC_HEADER;
#endif

BUILD_SALT;
BUILD_LTO_INFO;

MODULE_INFO(vermagic, VERMAGIC_STRING);
MODULE_INFO(name, KBUILD_MODNAME);

__visible struct module __this_module
__section(".gnu.linkonce.this_module") = {
	.name = KBUILD_MODNAME,
	.init = init_module,
#ifdef CONFIG_MODULE_UNLOAD
	.exit = cleanup_module,
#endif
	.arch = MODULE_ARCH_INIT,
};

#ifdef CONFIG_RETPOLINE
MODULE_INFO(retpoline, "Y");
#endif

KSYMTAB_FUNC(nvidia_p2p_init_mapping, "", "");
KSYMTAB_FUNC(nvidia_p2p_destroy_mapping, "", "");
KSYMTAB_FUNC(nvidia_p2p_get_pages, "", "");
KSYMTAB_FUNC(nvidia_p2p_get_pages_persistent, "", "");
KSYMTAB_FUNC(nvidia_p2p_free_page_table, "", "");
KSYMTAB_FUNC(nvidia_p2p_put_pages, "", "");
KSYMTAB_FUNC(nvidia_p2p_put_pages_persistent, "", "");
KSYMTAB_FUNC(nvidia_p2p_dma_map_pages, "", "");
KSYMTAB_FUNC(nvidia_p2p_dma_unmap_pages, "", "");
KSYMTAB_FUNC(nvidia_p2p_free_dma_mapping, "", "");
KSYMTAB_FUNC(nvidia_p2p_register_rsync_driver, "", "");
KSYMTAB_FUNC(nvidia_p2p_unregister_rsync_driver, "", "");
KSYMTAB_FUNC(nvidia_p2p_get_rsync_registers, "", "");
KSYMTAB_FUNC(nvidia_p2p_put_rsync_registers, "", "");
KSYMTAB_FUNC(nvidia_get_rm_ops, "", "");
KSYMTAB_FUNC(nvidia_register_error_cb, "", "");
KSYMTAB_FUNC(nvidia_unregister_error_cb, "", "");
KSYMTAB_FUNC(nvUvmInterfaceRegisterGpu, "", "");
KSYMTAB_FUNC(nvUvmInterfaceUnregisterGpu, "", "");
KSYMTAB_FUNC(nvUvmInterfaceSessionCreate, "", "");
KSYMTAB_FUNC(nvUvmInterfaceSessionDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDeviceCreate, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDeviceDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDupAddressSpace, "", "");
KSYMTAB_FUNC(nvUvmInterfaceAddressSpaceCreate, "", "");
KSYMTAB_FUNC(nvUvmInterfaceAddressSpaceDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfaceMemoryAllocFB, "", "");
KSYMTAB_FUNC(nvUvmInterfaceMemoryAllocSys, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetP2PCaps, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetPmaObject, "", "");
KSYMTAB_FUNC(nvUvmInterfacePmaRegisterEvictionCallbacks, "", "");
KSYMTAB_FUNC(nvUvmInterfacePmaUnregisterEvictionCallbacks, "", "");
KSYMTAB_FUNC(nvUvmInterfacePmaAllocPages, "", "");
KSYMTAB_FUNC(nvUvmInterfacePmaPinPages, "", "");
KSYMTAB_FUNC(nvUvmInterfaceMemoryFree, "", "");
KSYMTAB_FUNC(nvUvmInterfacePmaFreePages, "", "");
KSYMTAB_FUNC(nvUvmInterfaceMemoryCpuMap, "", "");
KSYMTAB_FUNC(nvUvmInterfaceMemoryCpuUnMap, "", "");
KSYMTAB_FUNC(nvUvmInterfaceTsgAllocate, "", "");
KSYMTAB_FUNC(nvUvmInterfaceTsgDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfaceChannelAllocate, "", "");
KSYMTAB_FUNC(nvUvmInterfaceChannelDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfaceQueryCaps, "", "");
KSYMTAB_FUNC(nvUvmInterfaceQueryCopyEnginesCaps, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetGpuInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceServiceDeviceInterruptsRM, "", "");
KSYMTAB_FUNC(nvUvmInterfaceSetPageDirectory, "", "");
KSYMTAB_FUNC(nvUvmInterfaceUnsetPageDirectory, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDupAllocation, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDupMemory, "", "");
KSYMTAB_FUNC(nvUvmInterfaceFreeDupedHandle, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetFbInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetEccInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceOwnPageFaultIntr, "", "");
KSYMTAB_FUNC(nvUvmInterfaceInitFaultInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceInitAccessCntrInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceEnableAccessCntr, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDestroyFaultInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceHasPendingNonReplayableFaults, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetNonReplayableFaults, "", "");
KSYMTAB_FUNC(nvUvmInterfaceFlushReplayableFaultBuffer, "", "");
KSYMTAB_FUNC(nvUvmInterfaceTogglePrefetchFaults, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDestroyAccessCntrInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDisableAccessCntr, "", "");
KSYMTAB_FUNC(nvUvmInterfaceRegisterUvmCallbacks, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDeRegisterUvmOps, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetNvlinkInfo, "", "");
KSYMTAB_FUNC(nvUvmInterfaceP2pObjectCreate, "", "");
KSYMTAB_FUNC(nvUvmInterfaceP2pObjectDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetExternalAllocPtes, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetExternalAllocPhysAddrs, "", "");
KSYMTAB_FUNC(nvUvmInterfaceRetainChannel, "", "");
KSYMTAB_FUNC(nvUvmInterfaceBindChannelResources, "", "");
KSYMTAB_FUNC(nvUvmInterfaceReleaseChannel, "", "");
KSYMTAB_FUNC(nvUvmInterfaceStopChannel, "", "");
KSYMTAB_FUNC(nvUvmInterfaceGetChannelResourcePtes, "", "");
KSYMTAB_FUNC(nvUvmInterfaceReportNonReplayableFault, "", "");
KSYMTAB_FUNC(nvUvmInterfacePagingChannelAllocate, "", "");
KSYMTAB_FUNC(nvUvmInterfacePagingChannelDestroy, "", "");
KSYMTAB_FUNC(nvUvmInterfacePagingChannelsMap, "", "");
KSYMTAB_FUNC(nvUvmInterfacePagingChannelsUnmap, "", "");
KSYMTAB_FUNC(nvUvmInterfacePagingChannelPushStream, "", "");
KSYMTAB_FUNC(nvUvmInterfaceReportFatalError, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslInitContext, "", "");
KSYMTAB_FUNC(nvUvmInterfaceDeinitCslContext, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslRotateKey, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslRotateIv, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslEncrypt, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslDecrypt, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslSign, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslQueryMessagePool, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslIncrementIv, "", "");
KSYMTAB_FUNC(nvUvmInterfaceCslLogEncryption, "", "");

SYMBOL_CRC(nvidia_p2p_init_mapping, 0x45bb0ad7, "");
SYMBOL_CRC(nvidia_p2p_destroy_mapping, 0x180f4b6a, "");
SYMBOL_CRC(nvidia_p2p_get_pages, 0x8561e0cf, "");
SYMBOL_CRC(nvidia_p2p_get_pages_persistent, 0xfec75bb0, "");
SYMBOL_CRC(nvidia_p2p_free_page_table, 0xf91e26e6, "");
SYMBOL_CRC(nvidia_p2p_put_pages, 0xf128f5e3, "");
SYMBOL_CRC(nvidia_p2p_put_pages_persistent, 0x50bb92cd, "");
SYMBOL_CRC(nvidia_p2p_dma_map_pages, 0x8cd3f3bc, "");
SYMBOL_CRC(nvidia_p2p_dma_unmap_pages, 0x99735fce, "");
SYMBOL_CRC(nvidia_p2p_free_dma_mapping, 0xef477fa7, "");
SYMBOL_CRC(nvidia_p2p_register_rsync_driver, 0xec58de4b, "");
SYMBOL_CRC(nvidia_p2p_unregister_rsync_driver, 0x7e7b75c7, "");
SYMBOL_CRC(nvidia_p2p_get_rsync_registers, 0x0bb1cbd4, "");
SYMBOL_CRC(nvidia_p2p_put_rsync_registers, 0xa27b96c1, "");
SYMBOL_CRC(nvidia_get_rm_ops, 0xfb08ecf0, "");
SYMBOL_CRC(nvidia_register_error_cb, 0xccb777ee, "");
SYMBOL_CRC(nvidia_unregister_error_cb, 0x03d46922, "");
SYMBOL_CRC(nvUvmInterfaceRegisterGpu, 0x010049d9, "");
SYMBOL_CRC(nvUvmInterfaceUnregisterGpu, 0xaa9c1109, "");
SYMBOL_CRC(nvUvmInterfaceSessionCreate, 0xbd9bc90d, "");
SYMBOL_CRC(nvUvmInterfaceSessionDestroy, 0xc3385e21, "");
SYMBOL_CRC(nvUvmInterfaceDeviceCreate, 0xd120732d, "");
SYMBOL_CRC(nvUvmInterfaceDeviceDestroy, 0x78ba08fc, "");
SYMBOL_CRC(nvUvmInterfaceDupAddressSpace, 0xb000909e, "");
SYMBOL_CRC(nvUvmInterfaceAddressSpaceCreate, 0xe701a2bb, "");
SYMBOL_CRC(nvUvmInterfaceAddressSpaceDestroy, 0xa62da25a, "");
SYMBOL_CRC(nvUvmInterfaceMemoryAllocFB, 0x7f03ef2d, "");
SYMBOL_CRC(nvUvmInterfaceMemoryAllocSys, 0x698f6a77, "");
SYMBOL_CRC(nvUvmInterfaceGetP2PCaps, 0x0ced9871, "");
SYMBOL_CRC(nvUvmInterfaceGetPmaObject, 0x525172f0, "");
SYMBOL_CRC(nvUvmInterfacePmaRegisterEvictionCallbacks, 0x90df6793, "");
SYMBOL_CRC(nvUvmInterfacePmaUnregisterEvictionCallbacks, 0x30aeb11d, "");
SYMBOL_CRC(nvUvmInterfacePmaAllocPages, 0x04ca663e, "");
SYMBOL_CRC(nvUvmInterfacePmaPinPages, 0xccdb149b, "");
SYMBOL_CRC(nvUvmInterfaceMemoryFree, 0xd5057c22, "");
SYMBOL_CRC(nvUvmInterfacePmaFreePages, 0x0ffab807, "");
SYMBOL_CRC(nvUvmInterfaceMemoryCpuMap, 0x55b4744b, "");
SYMBOL_CRC(nvUvmInterfaceMemoryCpuUnMap, 0x4d7a107f, "");
SYMBOL_CRC(nvUvmInterfaceTsgAllocate, 0x71de450f, "");
SYMBOL_CRC(nvUvmInterfaceTsgDestroy, 0xe45112d9, "");
SYMBOL_CRC(nvUvmInterfaceChannelAllocate, 0xb783c89d, "");
SYMBOL_CRC(nvUvmInterfaceChannelDestroy, 0xcd40176d, "");
SYMBOL_CRC(nvUvmInterfaceQueryCaps, 0x9a138db2, "");
SYMBOL_CRC(nvUvmInterfaceQueryCopyEnginesCaps, 0x5c0f576c, "");
SYMBOL_CRC(nvUvmInterfaceGetGpuInfo, 0x5d1b6957, "");
SYMBOL_CRC(nvUvmInterfaceServiceDeviceInterruptsRM, 0x19f28917, "");
SYMBOL_CRC(nvUvmInterfaceSetPageDirectory, 0x6cb9dbaf, "");
SYMBOL_CRC(nvUvmInterfaceUnsetPageDirectory, 0x4bc0e431, "");
SYMBOL_CRC(nvUvmInterfaceDupAllocation, 0x246cbff7, "");
SYMBOL_CRC(nvUvmInterfaceDupMemory, 0xd18cb4c2, "");
SYMBOL_CRC(nvUvmInterfaceFreeDupedHandle, 0x51f732db, "");
SYMBOL_CRC(nvUvmInterfaceGetFbInfo, 0x1b604fc2, "");
SYMBOL_CRC(nvUvmInterfaceGetEccInfo, 0xa452244c, "");
SYMBOL_CRC(nvUvmInterfaceOwnPageFaultIntr, 0xd1600093, "");
SYMBOL_CRC(nvUvmInterfaceInitFaultInfo, 0x1138c8e8, "");
SYMBOL_CRC(nvUvmInterfaceInitAccessCntrInfo, 0xec03a88a, "");
SYMBOL_CRC(nvUvmInterfaceEnableAccessCntr, 0x425912fc, "");
SYMBOL_CRC(nvUvmInterfaceDestroyFaultInfo, 0x1ebf5deb, "");
SYMBOL_CRC(nvUvmInterfaceHasPendingNonReplayableFaults, 0x5b7e7949, "");
SYMBOL_CRC(nvUvmInterfaceGetNonReplayableFaults, 0xe49893bd, "");
SYMBOL_CRC(nvUvmInterfaceFlushReplayableFaultBuffer, 0xd9b60cd6, "");
SYMBOL_CRC(nvUvmInterfaceTogglePrefetchFaults, 0xbef3c5d7, "");
SYMBOL_CRC(nvUvmInterfaceDestroyAccessCntrInfo, 0x064a6a01, "");
SYMBOL_CRC(nvUvmInterfaceDisableAccessCntr, 0x7b23607e, "");
SYMBOL_CRC(nvUvmInterfaceRegisterUvmCallbacks, 0x9b02e313, "");
SYMBOL_CRC(nvUvmInterfaceDeRegisterUvmOps, 0x84ccfdfb, "");
SYMBOL_CRC(nvUvmInterfaceGetNvlinkInfo, 0x49f1262d, "");
SYMBOL_CRC(nvUvmInterfaceP2pObjectCreate, 0xf7419bbb, "");
SYMBOL_CRC(nvUvmInterfaceP2pObjectDestroy, 0xce96a1a4, "");
SYMBOL_CRC(nvUvmInterfaceGetExternalAllocPtes, 0x5bb6ab81, "");
SYMBOL_CRC(nvUvmInterfaceGetExternalAllocPhysAddrs, 0xb928b3bb, "");
SYMBOL_CRC(nvUvmInterfaceRetainChannel, 0x9ad73756, "");
SYMBOL_CRC(nvUvmInterfaceBindChannelResources, 0xf82d8f8b, "");
SYMBOL_CRC(nvUvmInterfaceReleaseChannel, 0x43e66ecb, "");
SYMBOL_CRC(nvUvmInterfaceStopChannel, 0x27491fbc, "");
SYMBOL_CRC(nvUvmInterfaceGetChannelResourcePtes, 0x0a6d5276, "");
SYMBOL_CRC(nvUvmInterfaceReportNonReplayableFault, 0x69eb8138, "");
SYMBOL_CRC(nvUvmInterfacePagingChannelAllocate, 0x89e0959d, "");
SYMBOL_CRC(nvUvmInterfacePagingChannelDestroy, 0x892a63e7, "");
SYMBOL_CRC(nvUvmInterfacePagingChannelsMap, 0x6fcca1a3, "");
SYMBOL_CRC(nvUvmInterfacePagingChannelsUnmap, 0x36e57696, "");
SYMBOL_CRC(nvUvmInterfacePagingChannelPushStream, 0x942fa6aa, "");
SYMBOL_CRC(nvUvmInterfaceReportFatalError, 0xe02a9acb, "");
SYMBOL_CRC(nvUvmInterfaceCslInitContext, 0xb759d51b, "");
SYMBOL_CRC(nvUvmInterfaceDeinitCslContext, 0x7f450da8, "");
SYMBOL_CRC(nvUvmInterfaceCslRotateKey, 0x85c7cadd, "");
SYMBOL_CRC(nvUvmInterfaceCslRotateIv, 0xd15a3e1c, "");
SYMBOL_CRC(nvUvmInterfaceCslEncrypt, 0x2c22b46f, "");
SYMBOL_CRC(nvUvmInterfaceCslDecrypt, 0x9ee2976a, "");
SYMBOL_CRC(nvUvmInterfaceCslSign, 0xc1f02f56, "");
SYMBOL_CRC(nvUvmInterfaceCslQueryMessagePool, 0x1b556dea, "");
SYMBOL_CRC(nvUvmInterfaceCslIncrementIv, 0x5d784826, "");
SYMBOL_CRC(nvUvmInterfaceCslLogEncryption, 0x7bfbe5eb, "");

static const struct modversion_info ____versions[]
__used __section("__versions") = {
	{ 0x8a35b432, "sme_me_mask" },
	{ 0x81e6b37f, "dmi_get_system_info" },
	{ 0x9305f8e6, "cpufreq_get" },
	{ 0x587f22d7, "devmap_managed_key" },
	{ 0x3a0e241e, "filp_open" },
	{ 0xe914e41e, "strcpy" },
	{ 0xab65ed80, "set_memory_uc" },
	{ 0x70cecdda, "pci_save_state" },
	{ 0xc1514a3b, "free_irq" },
	{ 0xc31db0ce, "is_vmalloc_addr" },
	{ 0xd3c2b982, "pcie_capability_read_word" },
	{ 0xddf6ad7a, "completion_done" },
	{ 0x7088eb1f, "try_module_get" },
	{ 0xe3ec2f2b, "alloc_chrdev_region" },
	{ 0x88db9f48, "__check_object_size" },
	{ 0xbcf3ab2d, "dma_ops" },
	{ 0x9e7d6bd0, "__udelay" },
	{ 0x7b4da6ff, "__init_rwsem" },
	{ 0xc6d09aa9, "release_firmware" },
	{ 0x667b1ac7, "is_acpi_device_node" },
	{ 0x13c49cc2, "_copy_from_user" },
	{ 0x3332227, "pci_enable_device" },
	{ 0xec2b8a42, "acpi_walk_namespace" },
	{ 0x63f835ba, "on_each_cpu_cond_mask" },
	{ 0xb2d96577, "vmalloc_to_page" },
	{ 0x3569adae, "pci_iomap" },
	{ 0x625921b0, "pci_enable_atomic_ops_to_root" },
	{ 0x656e4a6e, "snprintf" },
	{ 0xa6257a2f, "complete" },
	{ 0x8af9febb, "pci_dev_put" },
	{ 0xc8c85086, "sg_free_table" },
	{ 0x8810754a, "_find_first_bit" },
	{ 0x48d88a2c, "__SCT__preempt_schedule" },
	{ 0x21ea5251, "__bitmap_weight" },
	{ 0x608741b5, "__init_swait_queue_head" },
	{ 0x92540fbf, "finish_wait" },
	{ 0x91607d95, "set_memory_wb" },
	{ 0xbaa526e8, "dma_unmap_page_attrs" },
	{ 0x2baa2d4b, "request_firmware" },
	{ 0xc84a958c, "__mmap_lock_do_trace_acquire_returned" },
	{ 0x4c236f6f, "__x86_indirect_thunk_r15" },
	{ 0xe067206b, "__pci_register_driver" },
	{ 0x8294d102, "fget" },
	{ 0x556422b3, "ioremap_cache" },
	{ 0xcf2a6966, "up" },
	{ 0x423f8516, "pcibios_resource_to_bus" },
	{ 0xd207127a, "dma_sync_single_for_device" },
	{ 0x38379cd2, "proc_mkdir_mode" },
	{ 0xedc03953, "iounmap" },
	{ 0x6128b5fc, "__printk_ratelimit" },
	{ 0xe1e08925, "pci_disable_msi" },
	{ 0xee17b913, "fd_install" },
	{ 0xaeabe9d5, "pci_request_regions" },
	{ 0x75871f5e, "acpi_get_next_object" },
	{ 0x69acdf38, "memcpy" },
	{ 0x9856404c, "unmap_mapping_range" },
	{ 0x21fcdd63, "remap_pfn_range" },
	{ 0x94961283, "vunmap" },
	{ 0x37a0cba, "kfree" },
	{ 0xae04012c, "__vmalloc" },
	{ 0xfcec0987, "enable_irq" },
	{ 0x44be8471, "pcpu_hot" },
	{ 0x7369f212, "seq_lseek" },
	{ 0x9c2073a, "__put_devmap_managed_page_refs" },
	{ 0xdfc67183, "proc_create_data" },
	{ 0x8c26d495, "prepare_to_wait_event" },
	{ 0xb3f7646e, "kthread_should_stop" },
	{ 0x82ee90dc, "timer_delete_sync" },
	{ 0x2edef803, "__tracepoint_mmap_lock_acquire_returned" },
	{ 0xe2964344, "__wake_up" },
	{ 0x4302d0eb, "free_pages" },
	{ 0x148653, "vsnprintf" },
	{ 0xf861aacd, "kmem_cache_create" },
	{ 0x2bf8ee6, "dma_unmap_resource" },
	{ 0xa5526619, "rb_insert_color" },
	{ 0x34db050b, "_raw_spin_lock_irqsave" },
	{ 0xc110cf86, "__tracepoint_mmap_lock_released" },
	{ 0xb19a5453, "__per_cpu_offset" },
	{ 0xba8fbd64, "_raw_spin_lock" },
	{ 0x9493fc86, "node_states" },
	{ 0xc3ff38c2, "down_read_trylock" },
	{ 0x69e8d0a5, "pci_unregister_driver" },
	{ 0xcbd4898c, "fortify_panic" },
	{ 0x1035c7c2, "__release_region" },
	{ 0xd6eaaea1, "full_name_hash" },
	{ 0xbdfb6dbb, "__fentry__" },
	{ 0xf87c611c, "wake_up_process" },
	{ 0x7f24de73, "jiffies_to_usecs" },
	{ 0xa4bffd29, "dev_driver_string" },
	{ 0x1da62f8b, "pci_read_config_dword" },
	{ 0x3a6d9727, "pin_user_pages" },
	{ 0x284faa6b, "__x86_indirect_thunk_r11" },
	{ 0x65487097, "__x86_indirect_thunk_rax" },
	{ 0x6fba437, "dma_map_page_attrs" },
	{ 0x6b2dc060, "dump_stack" },
	{ 0x122c3a7e, "_printk" },
	{ 0x8427cc7b, "_raw_spin_lock_irq" },
	{ 0x1000e51, "schedule" },
	{ 0x8ddd8aad, "schedule_timeout" },
	{ 0xf0fdf6cb, "__stack_chk_fail" },
	{ 0x296695f, "refcount_warn_saturate" },
	{ 0x6a5cb5ee, "__get_free_pages" },
	{ 0x973fa82e, "register_acpi_notifier" },
	{ 0x37b8b39e, "screen_info" },
	{ 0xccbc6707, "pci_enable_msix_range" },
	{ 0xa916b694, "strnlen" },
	{ 0xe16f3f55, "set_pages_array_wb" },
	{ 0x618911fc, "numa_node" },
	{ 0x6383b27c, "__x86_indirect_thunk_rdx" },
	{ 0xd1485b29, "__free_pages" },
	{ 0x4c1a9a5, "kmem_cache_alloc" },
	{ 0x1a5be062, "iterate_fd" },
	{ 0x1eeee24f, "i2c_del_adapter" },
	{ 0xc6cbbc89, "capable" },
	{ 0xfca6cab, "module_put" },
	{ 0x87a21cb3, "__ubsan_handle_out_of_bounds" },
	{ 0x7cd8d75e, "page_offset_base" },
	{ 0x599fb41c, "kvmalloc_node" },
	{ 0xd680a377, "drm_gem_object_free" },
	{ 0x5322663e, "acpi_get_handle" },
	{ 0x6b732375, "cdev_add" },
	{ 0xbcb36fe4, "hugetlb_optimize_vmemmap_key" },
	{ 0xd1cab96f, "pci_find_capability" },
	{ 0xfb2bb771, "vm_insert_page" },
	{ 0x4ec19026, "pci_clear_master" },
	{ 0xb6fde909, "close_fd" },
	{ 0xfe487975, "init_wait_entry" },
	{ 0x848b025, "pci_enable_msi" },
	{ 0xfddeb056, "efi" },
	{ 0x7483dc59, "pci_dev_present" },
	{ 0x268b1f50, "fput" },
	{ 0x57bc19d2, "down_write" },
	{ 0xce807a25, "up_write" },
	{ 0x92d5838e, "request_threaded_irq" },
	{ 0x587b0954, "kvasprintf" },
	{ 0x55385e2e, "__x86_indirect_thunk_r14" },
	{ 0xc38c83b8, "mod_timer" },
	{ 0x6626afca, "down" },
	{ 0x1e6d26a8, "strstr" },
	{ 0xf1969a8e, "__usecs_to_jiffies" },
	{ 0x4c03a563, "random_kmalloc_seed" },
	{ 0x5e436bf8, "pci_get_domain_bus_and_slot" },
	{ 0x4dfa8d4b, "mutex_lock" },
	{ 0x68aa2461, "kmem_cache_free" },
	{ 0xac5bfa41, "dma_alloc_attrs" },
	{ 0x715a5ed0, "vprintk" },
	{ 0x670ecece, "__x86_indirect_thunk_rbx" },
	{ 0xd34403ef, "pci_read_config_word" },
	{ 0xfbaaf01e, "console_lock" },
	{ 0x5a921311, "strncmp" },
	{ 0x4b750f53, "_raw_spin_unlock_irq" },
	{ 0x365acda7, "set_normalized_timespec64" },
	{ 0x9166fada, "strncpy" },
	{ 0x4d9b652b, "rb_erase" },
	{ 0xaafdc258, "strcasecmp" },
	{ 0x1a79c8e9, "__x86_indirect_thunk_r13" },
	{ 0xf2bdf790, "iov_iter_kvec" },
	{ 0x2e3bcce2, "wait_for_completion_interruptible" },
	{ 0x531b604e, "__virt_addr_valid" },
	{ 0x4c9d28b0, "phys_base" },
	{ 0xf1e046cc, "panic" },
	{ 0x10129806, "vmap" },
	{ 0x1edb69d6, "ktime_get_raw_ts64" },
	{ 0xde80cd09, "ioremap" },
	{ 0x9ec6ca96, "ktime_get_real_ts64" },
	{ 0x53a1e8d9, "_find_next_bit" },
	{ 0x7023bea8, "unregister_acpi_notifier" },
	{ 0x5a5a2271, "__cpu_online_mask" },
	{ 0x449ad0a7, "memcmp" },
	{ 0x9ed12e20, "kmalloc_large" },
	{ 0x2ef1b23, "kthread_stop" },
	{ 0xbcab6ee6, "sscanf" },
	{ 0xcefb0c9f, "__mutex_init" },
	{ 0x89940875, "mutex_lock_interruptible" },
	{ 0xe9ffc063, "down_trylock" },
	{ 0x2e2b40d2, "strncat" },
	{ 0xd35cce70, "_raw_spin_unlock_irqrestore" },
	{ 0x3ea444ae, "pci_iounmap" },
	{ 0x11089ac7, "_ctype" },
	{ 0x1da665e6, "sg_alloc_table_from_pages_segment" },
	{ 0xd38cd261, "__default_kernel_pte_mask" },
	{ 0x9e683f75, "__cpu_possible_mask" },
	{ 0xb9027897, "dma_sync_single_for_cpu" },
	{ 0x18782418, "vmf_insert_pfn_prot" },
	{ 0xfb578fc5, "memset" },
	{ 0x430f692c, "follow_pfn" },
	{ 0x31549b2a, "__x86_indirect_thunk_r10" },
	{ 0xc156a0bf, "__alloc_pages" },
	{ 0xcc7c9afb, "unpin_user_page" },
	{ 0xf9c0b663, "strlcat" },
	{ 0x2dc8d46c, "pm_vt_switch_required" },
	{ 0x7afd69b6, "pci_set_master" },
	{ 0xa7e99aae, "kernel_read" },
	{ 0x849263d8, "param_ops_charp" },
	{ 0x25974000, "wait_for_completion" },
	{ 0x5b8239ca, "__x86_return_thunk" },
	{ 0x17de3d5, "nr_cpu_ids" },
	{ 0x6b10bee1, "_copy_to_user" },
	{ 0xdae0f21a, "find_vma_intersection" },
	{ 0xd9a5ea54, "__init_waitqueue_head" },
	{ 0xc631580a, "console_unlock" },
	{ 0xece784c2, "rb_first" },
	{ 0x93d6dd8c, "complete_all" },
	{ 0xe3e8a148, "proc_remove" },
	{ 0xe40c37ea, "down_write_trylock" },
	{ 0xe2d5255a, "strcmp" },
	{ 0x668b19a1, "down_read" },
	{ 0x9f4f2aa3, "acpi_gbl_FADT" },
	{ 0xd4a40258, "i2c_add_adapter" },
	{ 0x15ba50a6, "jiffies" },
	{ 0x1f337bd7, "kthread_create_on_node" },
	{ 0xf1a358b2, "dma_set_coherent_mask" },
	{ 0x3a70f3e8, "pv_ops" },
	{ 0x2037993a, "__mmap_lock_do_trace_start_locking" },
	{ 0xc1d9b323, "seq_read" },
	{ 0x97651e6c, "vmemmap_base" },
	{ 0xa648e561, "__ubsan_handle_shift_out_of_bounds" },
	{ 0x9f3bd1c3, "dma_free_attrs" },
	{ 0x999e8297, "vfree" },
	{ 0x6091b333, "unregister_chrdev_region" },
	{ 0x85df9b6c, "strsep" },
	{ 0x3213f038, "mutex_unlock" },
	{ 0xc6f46339, "init_timer_key" },
	{ 0xa843805a, "get_unused_fd_flags" },
	{ 0x54800a23, "pci_release_regions" },
	{ 0xeae3dfd6, "__const_udelay" },
	{ 0x84138ad3, "pci_write_config_byte" },
	{ 0xd92deb6b, "acpi_evaluate_object" },
	{ 0xfbe215e4, "sg_next" },
	{ 0x2d0ec490, "filp_close" },
	{ 0x3f008ed0, "__tracepoint_mmap_lock_start_locking" },
	{ 0x66cca4f9, "__x86_indirect_thunk_rcx" },
	{ 0xdf8c695a, "__ndelay" },
	{ 0x9cbc9023, "__folio_put" },
	{ 0xea1ac48c, "pci_get_class" },
	{ 0xf525b43d, "pm_vt_switch_unregister" },
	{ 0x63cd0125, "remove_proc_entry" },
	{ 0x56470118, "__warn_printk" },
	{ 0xc00e2b80, "seq_printf" },
	{ 0x29332499, "__x86_indirect_thunk_rsi" },
	{ 0x6411c1bc, "__mmap_lock_do_trace_released" },
	{ 0x6bd0e573, "down_interruptible" },
	{ 0xe0112fc4, "__x86_indirect_thunk_r9" },
	{ 0x20000329, "simple_strtoul" },
	{ 0xb98a4b4d, "set_page_dirty_lock" },
	{ 0x348ba560, "dma_map_resource" },
	{ 0xc07351b3, "__SCT__cond_resched" },
	{ 0x8cd868ae, "pci_disable_msix" },
	{ 0x5e209337, "pci_disable_device" },
	{ 0xe16cab4a, "boot_cpu_data" },
	{ 0x76b8104b, "seq_puts" },
	{ 0xd88afc1d, "node_data" },
	{ 0x8e66928c, "single_release" },
	{ 0x6f584963, "dma_set_mask" },
	{ 0xff145a4b, "pci_stop_and_remove_bus_device" },
	{ 0x7088ad7c, "set_pages_array_uc" },
	{ 0x41ed3709, "get_random_bytes" },
	{ 0xe804a04d, "seq_read_iter" },
	{ 0x362f9a8, "__x86_indirect_thunk_r12" },
	{ 0x1d8f10ec, "dma_unmap_sg_attrs" },
	{ 0x170ddf79, "acpi_install_notify_handler" },
	{ 0xd0c3484c, "kmalloc_trace" },
	{ 0x27bbf221, "disable_irq_nosync" },
	{ 0x3fd78f3b, "register_chrdev_region" },
	{ 0x46cf10eb, "cachemode2protval" },
	{ 0x204b50f5, "pci_read_config_byte" },
	{ 0x54b1fac6, "__ubsan_handle_load_invalid_value" },
	{ 0x735e6a81, "acpi_evaluate_integer" },
	{ 0x754d539c, "strlen" },
	{ 0x77358855, "iomem_resource" },
	{ 0x742578a5, "wait_for_random_bytes" },
	{ 0x479b90bb, "param_ops_int" },
	{ 0x9f5da2b1, "vga_set_legacy_decoding" },
	{ 0x7aa1756e, "kvfree" },
	{ 0x46b0be46, "single_open" },
	{ 0x349cba85, "strchr" },
	{ 0xfd93ee35, "ioremap_wc" },
	{ 0xd6ee688f, "vmalloc" },
	{ 0x1c58427f, "acpi_remove_notify_handler" },
	{ 0xcd438266, "pci_write_config_word" },
	{ 0xb5b54b34, "_raw_spin_unlock" },
	{ 0x53b954a2, "up_read" },
	{ 0xf90a1e85, "__x86_indirect_thunk_r8" },
	{ 0xd4ec10e6, "BUG_func" },
	{ 0x858c69be, "cdev_init" },
	{ 0xeb233a45, "__kmalloc" },
	{ 0xe2c17b5d, "__SCT__might_resched" },
	{ 0xdb5d7768, "pci_write_config_dword" },
	{ 0xb74a7162, "pci_bus_type" },
	{ 0x8da0819, "kmalloc_caches" },
	{ 0xc892ac3e, "cdev_del" },
	{ 0x85bd1608, "__request_region" },
	{ 0x39ca3952, "kernel_write" },
	{ 0x9f5e3d86, "address_space_init_once" },
	{ 0x1a0d771, "kmem_cache_destroy" },
	{ 0x72bc5090, "dma_map_sg_attrs" },
	{ 0x188ea314, "jiffies_to_timespec64" },
	{ 0xe2fd41e5, "module_layout" },
};

MODULE_INFO(depends, "");

MODULE_ALIAS("of:N*T*Cnvidia,tegra234-display");
MODULE_ALIAS("of:N*T*Cnvidia,tegra234-displayC*");
MODULE_ALIAS("of:N*T*Cnvidia,tegra264-display");
MODULE_ALIAS("of:N*T*Cnvidia,tegra264-displayC*");
MODULE_ALIAS("pci:v000010DEd*sv*sd*bc03sc00i00*");
MODULE_ALIAS("pci:v000010DEd*sv*sd*bc03sc02i00*");
MODULE_ALIAS("pci:v000010DEd*sv*sd*bc06sc80i00*");

MODULE_INFO(srcversion, "43FAF8DACC4A0232A53DCEB");
