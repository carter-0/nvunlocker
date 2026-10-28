"""Unmodified PyTorch Flash SDPA with a persistent KV access-policy window."""
import ctypes as C,contextlib,hashlib,json,math,statistics,sys,argparse
from pathlib import Path
import torch
from torch.nn.attention import sdpa_kernel,SDPBackend
import torch.nn.functional as F

sys.path.insert(0,'/root/tensor-unlock/next-step/l2')
from retention import Retention

ap=argparse.ArgumentParser();ap.add_argument('--tuned',action='store_true');ap.add_argument('--nearby',action='store_true');args=ap.parse_args()
torch.set_num_threads(8)
torch.manual_seed(27519)
assert '5090' in torch.cuda.get_device_name(0)
library=Path(__file__).with_name('libattention_cache_helper.so')
lib=C.CDLL(str(library))
lib.set_limit.argtypes=[C.c_size_t];lib.get_limit.argtypes=[C.POINTER(C.c_size_t)]
lib.window.argtypes=[C.c_void_p,C.c_void_p,C.c_size_t,C.c_int,C.c_float,C.c_int]
lib.pollute.argtypes=[C.c_void_p,C.c_void_p,C.c_size_t,C.c_void_p]
def check(status):assert status==0,status
original=C.c_size_t();check(lib.get_limit(C.byref(original)))
stream=torch.cuda.Stream();torch.cuda.set_stream(stream);stream_ptr=stream.cuda_stream
junk=torch.full((256<<18,),0x37373737,dtype=torch.int32,device='cuda')
trash=torch.empty(4096*256,dtype=torch.int32,device='cuda')
print(json.dumps({'torch':torch.__version__,'cuda':torch.version.cuda,'gpu':torch.cuda.get_device_name(0),
                  'backend':'FLASH_ATTENTION','original_limit':original.value}),flush=True)

cases=[]
with sdpa_kernel(SDPBackend.FLASH_ATTENTION):
    for mib in ((80,88) if args.tuned or args.nearby else (16,64,80,88)):
        tokens=mib*256
        pool=torch.randn((2,1,8,tokens,128),device='cuda',dtype=torch.bfloat16)
        k,v=pool[0],pool[1]
        q=torch.randn((1,32,1,128),device='cuda',dtype=torch.bfloat16)
        def attend(q=q,k=k,v=v):return F.scaled_dot_product_attention(q,k,v,enable_gqa=True)
        first=attend();torch.cuda.synchronize()
        # Two complete query heads checked against independent CPU float64 softmax attention.
        cpu_q=q[0,[0,19],0].cpu().double()
        cpu_k=k[0,[0,4]].cpu().double();cpu_v=v[0,[0,4]].cpu().double()
        scores=(cpu_k*cpu_q[:,None,:]).sum(-1)/math.sqrt(128)
        ref=(scores.softmax(-1)[:,:,None]*cpu_v).sum(1)
        delta=(first[0,[0,19],0].cpu().double()-ref).abs().max().item()
        assert delta<2e-4,delta
        expected=first.detach().clone()
        cases.append((mib,pool,attend,expected,delta))
    check(lib.set_limit(60<<20))
    try:
        stages=[('no_window',None,False,1.0),('api60_before',None,True,1.0),('extended84',14,True,1.0),('api60_after',None,True,1.0)]
        if args.tuned:
            stages=[('api60_ratio50',None,True,0.5),('api60_fit_before',None,True,'fit'),
                    ('api60_fit_streaming',None,True,'fit'),('api60_ratio90',None,True,0.9),('api60_full',None,True,1.0),
                    ('extended84',14,True,1.0),('api60_fit_after',None,True,'fit')]
        if args.nearby:
            stages=[('api60_ratio50_before',None,True,0.5),('api60_ratio25',None,True,0.25),
                    ('api60_ratio375',None,True,0.375),('api60_ratio625',None,True,0.625),
                    ('extended84',14,True,1.0),('api60_ratio50_after',None,True,0.5)]
        for stage,ways,persist,ratio in stages:
            guard=Retention(ways) if ways else contextlib.nullcontext()
            with guard as quota:
                for mib,pool,attend,expected,delta in cases:
                    actual_ratio=min(1.0,60/mib) if ratio=='fit' else ratio
                    streaming_miss=stage=='api60_fit_streaming'
                    check(lib.window(stream_ptr,pool.data_ptr(),pool.numel()*pool.element_size(),int(persist),actual_ratio,int(streaming_miss)))
                    check(lib.reset_tags())
                    for _ in range(4):attend()
                    torch.cuda.synchronize()
                    timings=[];whole=[];correct=True
                    events=[torch.cuda.Event(enable_timing=True) for _ in range(3)]
                    for rep in range(35):
                        events[0].record(stream)
                        check(lib.pollute(stream_ptr,junk.data_ptr(),junk.numel()*junk.element_size(),trash.data_ptr()))
                        events[1].record(stream);out=attend();events[2].record(stream)
                        events[2].synchronize()
                        if rep>=5:
                            timings.append(events[1].elapsed_time(events[2]))
                            whole.append(events[0].elapsed_time(events[2]))
                        correct &= torch.equal(out,expected)
                    assert correct
                    raw=bytes(out.cpu().view(torch.uint8).flatten().tolist())
                    print(json.dumps({'state':stage,'apw_hit_ratio':actual_ratio,'miss_property':'streaming' if streaming_miss else 'normal','kv_mib':mib,'tokens':mib*256,'q_heads':32,'kv_heads':8,'head_dim':128,
                                      'attention_ms':statistics.median(timings),'including_streaming_ms':statistics.median(whole),
                                      'min_attention_ms':min(timings),'max_attention_ms':max(timings),
                                      'all_outputs_equal':correct,'output_elements':out.numel(),
                                      'cpu_reference_heads':2,'cpu_reference_max_abs_error':delta,'sha256':hashlib.sha256(raw).hexdigest()}),flush=True)
                    if ways:assert quota.active(),'driver replaced quota'
                check(lib.window(stream_ptr,None,0,0,1.0,0));torch.cuda.synchronize()
            if ways:assert quota.restored
    finally:
        torch.cuda.synchronize();check(lib.window(stream_ptr,None,0,0,1.0,0))
        check(lib.set_limit(original.value));check(lib.reset_tags())
