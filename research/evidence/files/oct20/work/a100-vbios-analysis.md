# Second A100 VBIOS and devinit notes (2026-10-20)

Read-only evidence from `work/a100-vbios-prom.bin` and the first A100's `vbios-prom.bin`.

## Layout

- Full BAR0 PROM capture is 1 MiB, starts `NVGI` (IFR v3).
- IFR `TOTAL_DATA_SIZE` = `0x6b4`; at that offset the flash-status offset is `0x1000`. The `RFRD` directory at `0x2000` points to the PCI option ROM at `0x5e00`.
- The first option ROM has a BIT table at `0x5eb0`; BIT token `p` (version 2) points to a Falcon ucode table at ROM-relative `0x6354` (absolute `0xc154`).
- Falcon table app `0x85`, target `0x07` points to production FWSEC descriptor ROM-relative `0x1a804`, V2, 60-byte descriptor; IMEM begins at absolute `0x20640` and spans `0xba00` bytes. App `0x45` is the corresponding debug image. Both have identical first 0x400 IMEM bytes but differ in the secure body.
- Falcon table app `0x01`, target `0x01` points to a V1 descriptor at ROM-relative `0x6954`, followed by a 0x7780-byte PMU devinit IMEM image starting at absolute `0xc784`. It disassembles as Falcon v5 using `envydis -m falcon -V fuc5`.
- Falcon table app `0x08`, target `0x01` points to a second V1 descriptor at PROM absolute `0x34738`; its plaintext IMEM begins at `0x34768` and spans `0xd5a0` bytes, followed by `0x2af0` bytes initial DMEM. Its code has the same six-site IEEE 1500 bridge routine and directly programs per-FBP ring-station register `0x128170 + 0x800*fbp` according to effective FBP status. Extracted/disassembled artifacts: `work/a100-app08-imem.bin`, `work/a100-app08-dmem.bin`, `work/a100-app08-dis.txt`. The app's exact load stage and external command interface have not been established.
- The RFRD manifest at PROM `0x200c` declares a MAC-covered length `0x42200` starting at `0x2200`, so the signed interval ends at `0x44400` on this A100 80GB ROM. App08's site-to-FBP table is at its initial DMEM offset `0x15d7`, PROM absolute `0x432df`, inside that interval. Its only DMEM bytes beyond the signed end are offsets `0x26f8..0x2aef` (1016 bytes), all zero. Patching the table in ROM would therefore need a valid MAC; there is no populated unsigned app08 DMEM configuration tail to edit for routing.

## Memory tables

- BIT `M` token is version 2 and 41 bytes at ROM-relative `0x1b1` (absolute `0x5fb1`). Its memory partition information pointer at token offset `0x0d` is ROM-relative `0x5df6` (absolute `0xbbf6`).
- The table at `0xbbf6` begins `10 04 02 06`, consistent with v1.0, 4-byte header, 2-byte records, six records. The six records all contain `00 07`; this is **not decoded** as a controller enable mask. It is equal across the two SXM4 A100 captures.
- The M-token data at offsets `0x05` and `0x09` contains 32-bit pointers `0x41540` and `0x415bf`, into ROM absolute offsets `0x47340` and `0x473bf`. Current envytools truncates these to 16-bit pointers and therefore reports an invalid memory training table. No edit to the ROM was attempted.
- The first and second A100 PROM captures differ by only three bytes within initial IFR data (`0..0x6b4`) and 45 bytes within the first ROM image (`0x5e00..0x60000`). These are identifiers/checksum-like changes; no per-FBP enable difference was found in the compared VBIOS regions. This does not establish that every firmware behavior is identical.
- Exact byte comparison now confirms both SXM4 cards have the same PMU devinit IMEM (`0xc784..0x13f03`), the same six-site table at `0x144bc`, and an identical complete app08 descriptor/image (`0x34738..0x447f7`). The devinit initial DMEM differs at only two repeated 32-bit values: offsets `0x58` and `0x60` are `400000` on the second card versus `500000` on the first (`0x13f5c` and `0x13f64` in PROM). The devinit helper at IMEM `0x0a5b` copies these three early DMEM parameters to caller-provided outputs; their exact role is not fully decoded, but the round numbers suggest timing/clock settings rather than a per-FBP disable mask. Do not assume every devinit input is identical merely because the code and site map are.

## VBIOS condition table

- BIT `I` token points to a condition table at ROM-relative `0x3b2` (absolute `0x61b2`). The next table starts at `0xb1a`, giving exactly 158 fixed 12-byte conditions of the form `(BAR0 address, mask, expected)`.
- Conditions 100–123 each test one bit of `STATUS_OPT_FBIO` (`0x820c14`) against zero. Conditions 127–138 each test one bit of `STATUS_OPT_FBP` (`0x820d38`) against zero. Thus conditions 133 (FBP6) and 138 (FBP11) are false on this card. At least structurally, the VBIOS includes separate per-controller enable predicates.
- Condition 147 tests `FUSE_EN_SW_OVERRIDE` (`0x820040`) bit0 against zero. The table also contains per-FBPA register conditions and memory training status tests. The legacy `nvbios` parser says zero main scripts because its BIT `I` script list is empty and it does not decode the modern use of these conditions; proving the consumer of conditions 133/138 remains outstanding.
- These predicates are **not** evidence that modifying the table alone would override hard fuses or route traffic to disabled controllers. They provide exact control-flow targets for static tracing. No VBIOS modification or flash was performed.
- Read-only live correlation (`work/a100-condition-live.json`) confirms VBIOS conditions 48–71, which test each FBPA's PLL register at offset `0x3c90` bit5, pass on exactly 20 enabled FBPAs and fail on disabled 12/13/22/23. The disabled windows return `0xbadf2016` or `0xbadf201b`; the active ones return `0x8000192d`. This strengthens the table decode but does not establish when its conditions are evaluated. Conditions 100–123 on `STATUS_OPT_FBIO` also pass on exactly 20 enabled partitions. A separate bit31 test on offset `0x3c10` returns true even for the BADF sentinel, so it is not by itself a reliable health indicator.

## Boot timing

- Linux `nova-core` documentation says FWSEC runs in HS mode and starts PMU devinit in LS mode before the OS driver loads; devinit programs VRAM timings and also runs during suspend/resume. The tested SEC2 Booter ROP runs after GFW_BOOT and after framebuffer size is known, so it cannot by itself alter first-pass devinit decisions.
- The key open question is whether a late change to *effective* fuse/topology state can be made and paired with a controlled devinit/training rerun. No current experiment changed the effective FBP/FBPA masks on this A100.
