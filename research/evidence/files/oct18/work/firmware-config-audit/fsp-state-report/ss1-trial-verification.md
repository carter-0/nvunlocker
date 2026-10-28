# Independent verification of the saved SS1 trial

The saved evidence supports a negative result: the ordinary API reported success for the single requested write of `8`, but the immediate SS1 readback remained `0x5007`. The evidence does not identify where the requested change was discarded.

All six request/response descriptors were independently unpacked as `<BBBB7I`, rather than relying on their text labels. Exactly one is WRITE32 (`1`), GLOBAL (`0`), address `0x823820`, low value `8`, low AND-NOT mask `0xffffffff`, and zero high value/mask. The remaining five are READ32 and all return `0x5007`. Every RM and per-operation status is zero. A returned write-descriptor value of `8` is not treated as a hardware readback.

The main procedure records stock immediately before the write, immediately afterward, and in its restoration check. The independent guard records stock before readiness and after main completion. Neither report contains a restoration write because both restoration checks already saw stock. Both reports show matching GPU identities, verified stock, and no recorded exception. The service finished with `Result=success`, `ActiveState=inactive`, and `SubState=dead`.

`params-before.txt` and `params-after.txt` match byte for byte. The reviewed path changes point both the probe invocation and its SHA-256 check at `/root/tensor-unlock/ss1_probe_canonical`; the expected hash remains `e5b86a669ee52cd011042c6aaf4af15e3a5ce172efa70d62a05699d18dab2ca0`.

Inputs are the six files requested under `work/rtx5090-unlock/ss1-direct-trial-1`. Their hashes and full decoded event inventory are in `ss1-trial-verification.json`. This verification only read local saved files; it performed no VM or device actions.
