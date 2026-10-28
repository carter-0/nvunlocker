#include <linux/module.h>
#include <linux/perf_event.h>
#include <linux/hw_breakpoint.h>
#include <linux/ptrace.h>

static unsigned long address;
module_param(address, ulong, 0400);
static struct perf_event * __percpu *events;

static void observe(struct perf_event *event, struct perf_sample_data *data,
                    struct pt_regs *regs)
{
 pr_info("L40_CLOCK_TRACE ip=%px ax=%px di=%px si=%px dx=%px\n",
  (void *)regs->ip,(void *)regs->ax,(void *)regs->di,
  (void *)regs->si,(void *)regs->dx);
}

static int __init start(void)
{
 struct perf_event_attr attr;
 hw_breakpoint_init(&attr);
 attr.bp_addr=address;
 attr.bp_len=HW_BREAKPOINT_LEN_1;
 attr.bp_type=HW_BREAKPOINT_X;
 attr.exclude_user=1;
 events=register_wide_hw_breakpoint(&attr,observe,NULL);
 if(IS_ERR(events))return PTR_ERR(events);
 pr_info("L40_CLOCK_TRACE enabled at %px\n",(void *)address);
 return 0;
}

static void __exit stop(void)
{
 unregister_wide_hw_breakpoint(events);
}
module_init(start);
module_exit(stop);
MODULE_LICENSE("GPL");
