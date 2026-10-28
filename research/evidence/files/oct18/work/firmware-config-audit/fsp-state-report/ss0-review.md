# SS0 ordinary-API trial: independent source review

No remaining blocking issue was identified in the final reviewed snapshot. This agent only read source and constructed expected wire bytes; it did not execute the trial or contact the VM. `ss0-review-snapshot.json` records the final source hashes.

## Fixed scope and request semantics

The sole address is `0x82381c`. Writes are restricted to test value `0x88888888` or original value `0x73776045`. The ordinary `0x20800122` control carries one 32-byte GLOBAL WRITE32 descriptor, with zero high value/mask and low AND-NOT mask `0xffffffff`. The previously checked official header formula therefore requests the exact supplied low DWORD. Expected test and original descriptors are:

```
0100000000000000000000001c388200000000008888888800000000ffffffff
0100000000000000000000001c388200000000004560777300000000ffffffff
```

The existing exact device/driver/default-parameter checks remain. The main client must read the original value before writing, verify the guard is active, and have at least 30 seconds remaining on the guard's monotonic deadline. It creates write intent before the test request. Successful API requests receive a functional probe even if readback remains original; denied requests skip that probe.

## Recovery and issues resolved during review

The independent guard holds a separate RM client and confirms the original value before readiness. Following write intent it explicitly requests the original value even if readback already appears original. A failed initial restore read now still permits one attempt to write the known original and verify it; an observed unexpected third value remains a refusal condition.

Readiness and result JSON are now published by temporary-file replacement, eliminating the partial-JSON race. The main timeout remains 45 seconds, with a three-second hard-kill allowance, before the guard's 60-second deadline. A proposed 75-second main timeout was withdrawn because it allowed test requests to overlap the guard's deadline restoration. The service is bounded to 95 seconds with a five-second stop timeout, and those live properties are checked before the trial.

The wrapper now skips its immediate recovery only if both the guard and main have verified the original state. Thus an earlier successful guard report cannot suppress recovery after missing or failed main verification. Main keeps its RM client open during guard restoration and the post-restore probe; throughput must return within the specified baseline tolerance. Deadline-triggered results are marked inconclusive.

The 45-second main budget is deliberately shorter than the sum of worst-case probe and wait limits. A slow run may be terminated before full measurement evidence is saved and must remain a failed or incomplete trial; the independent and wrapper recovery paths still apply. This review does not establish hardware acceptance or guarantee recovery when the ordinary API itself cannot complete.
