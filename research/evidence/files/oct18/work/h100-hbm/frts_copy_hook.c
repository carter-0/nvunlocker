#include <linux/module.h>
#include <linux/kprobes.h>
#include <linux/ptrace.h>
#include <linux/string.h>

/* Exact 580.126.09 x86-64 KernelFsp layout verified against its object code. */
static unsigned long hits;
module_param(hits, ulong, 0444);
static int before_prepare(struct kprobe *kp, struct pt_regs *regs)
{
    unsigned char *fsp = (void *)regs->si;
    /* Only request the stock firmware's extra FRTS copy into host RAM. */
    if (READ_ONCE(fsp[0x243]) == 1 && READ_ONCE(fsp[0x244]) == 0 &&
        READ_ONCE(fsp[0x245]) == 0) {
        WRITE_ONCE(fsp[0x243], 0);
        hits++;
        pr_info("h100_frts_copy: enabled host FRTS copy\n");
    }
    return 0;
}
static struct kprobe probe = {
    .symbol_name = "kfspPrepareBootCommands_GH100",
    .pre_handler = before_prepare,
};
static int __init start(void) { return register_kprobe(&probe); }
static void __exit stop(void) { unregister_kprobe(&probe); }
module_init(start);
module_exit(stop);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Temporary H100 firmware runtime-table host-copy instrumentation");
