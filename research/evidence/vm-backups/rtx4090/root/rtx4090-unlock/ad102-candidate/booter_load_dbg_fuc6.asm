00000100: 49 00 10              mov $r9 0x1000
00000103: ce 99 00              iords $r9 I[$r9]
00000106: 8f 50 16 00           mov $r15 0x1650
0000010a: bd e4                 clear b32 $r14
0000010c: a0 f9                 st b32 D[$r15] $r9
0000010e: b5 fe 01              st b32 D[$r15+0x4] $r14
00000111: 49 00 11              mov $r9 0x1100
00000114: ce 99 00              iords $r9 I[$r9]
00000117: 8f 58 16 00           mov $r15 0x1658
0000011b: a0 f9                 st b32 D[$r15] $r9
0000011d: b5 fe 01              st b32 D[$r15+0x4] $r14
00000120: 89 00 00 01           mov $r9 0x10000
00000124: fe 94 00              mov $sp $r9
00000127: f5 3c 00 e0           ??? 0xe000 [unknown: 00 3c 00 00] [unknown instruction]
0000012b: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
0000012f: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
00000133: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
00000137: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
0000013b: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
0000013f: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
00000143: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
00000147: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
0000014b: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
0000014f: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
00000153: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
00000157: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
0000015b: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
0000015f: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
00000163: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
00000167: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
0000016b: bd 04                 clear b32 $r0
0000016d: bd 14                 clear b32 $r1
0000016f: bd 24                 clear b32 $r2
00000171: bd 34                 clear b32 $r3
00000173: bd 44                 clear b32 $r4
00000175: bd 54                 clear b32 $r5
00000177: bd 64                 clear b32 $r6
00000179: bd 74                 clear b32 $r7
0000017b: bd 84                 clear b32 $r8
0000017d: bd 94                 clear b32 $r9
0000017f: bd a4                 clear b32 $r10
00000181: bd b4                 clear b32 $r11
00000183: bd c4                 clear b32 $r12
00000185: bd d4                 clear b32 $r13
00000187: bd e4                 clear b32 $r14
00000189: bd f4                 clear b32 $r15
0000018b: 8f 00 91 00           mov $r15 0x9100
0000018f: ce fe 00              iords $r14 I[$r15]
00000192: ce f9 00              iords $r9 I[$r15]
00000195: b6 95 1f              shr b32 $r9 0x1f
00000198: b3 94 01 08           bra b32 $r9 0x1 ne 0x1a0
0000019c: 3e 9c 01 00         B lbra 0x19c
000001a0: d9 00 00 00 40      B mov $r9 0x40000000
000001a5: ff e9 95              or $r9 $r14 $r9
000001a8: f7 f9 00              iowrs I[$r15] $r9
000001ab: 89 00 91 00           mov $r9 0x9100
000001af: ce 99 00              iords $r9 I[$r9]
000001b2: b6 95 1f              shr b32 $r9 0x1f
000001b5: b3 94 01 08           bra b32 $r9 0x1 ne 0x1bd
000001b9: 3e b9 01 00         B lbra 0x1b9
000001bd: bd f4               B clear b32 $r15
000001bf: 49 00 58              mov $r9 0x5800
000001c2: f7 9f 00              iowrs I[$r9] $r15
000001c5: b8 99 00 39 00        add b32 $r9 $r9 0x3900
000001ca: ce 99 00              iords $r9 I[$r9]
000001cd: b6 95 1f              shr b32 $r9 0x1f
000001d0: b3 99 01 11 00        bra b32 $r9 0x1 e 0x1e1
000001d5: 89 28 5f 00           mov $r9 0x5f28
000001d9: 8e ff ff 00           mov $r14 0xffff
000001dd: 3e ea 01 00           lbra 0x1ea
000001e1: 3e e1 01 00         B lbra 0x1e1
000001e5: a0 9f               B st b32 D[$r9] $r15
000001e7: 90 99 04              add b32 $r9 $r9 0x4
000001ea: a6 9e               B cmp b32 $r9 $r14
000001ec: f4 0d f9              bra be 0x1e5
000001ef: 4e 00 40              mov $r14 0x4000
000001f2: ce ef 00              iords $r15 I[$r14]
000001f5: 89 00 91 00           mov $r9 0x9100
000001f9: ce 99 00              iords $r9 I[$r9]
000001fc: b6 95 1f              shr b32 $r9 0x1f
000001ff: b3 94 01 08           bra b32 $r9 0x1 ne 0x207
00000203: 3e 03 02 00         B lbra 0x203
00000207: 09 bf               B mov $r9 -0x41
00000209: ff f9 94              and $r9 $r15 $r9
0000020c: f7 e9 00              iowrs I[$r14] $r9
0000020f: 8f 00 91 00           mov $r15 0x9100
00000213: ce f9 00              iords $r9 I[$r15]
00000216: b6 95 1f              shr b32 $r9 0x1f
00000219: b3 94 01 08           bra b32 $r9 0x1 ne 0x221
0000021d: 3e 1d 02 00         B lbra 0x21d
00000221: 4d 00 40            B mov $r13 0x4000
00000224: ce de 00              iords $r14 I[$r13]
00000227: ce f9 00              iords $r9 I[$r15]
0000022a: b6 95 1f              shr b32 $r9 0x1f
0000022d: b3 94 01 19           bra b32 $r9 0x1 ne 0x246
00000231: 3e 31 02 00         B lbra 0x231
00000235: ce de 00            B iords $r14 I[$r13]
00000238: ce f9 00              iords $r9 I[$r15]
0000023b: b6 95 1f              shr b32 $r9 0x1f
0000023e: b3 94 01 08           bra b32 $r9 0x1 ne 0x246
00000242: 3e 42 02 00         B lbra 0x242
00000246: c4 e9 40            B and $r9 $r14 0x40
00000249: f4 1b ec              bra ne 0x235
0000024c: bd f4                 clear b32 $r15
0000024e: 49 00 26              mov $r9 0x2600
00000251: f7 9f 00              iowrs I[$r9] $r15
00000254: b8 99 00 6b 00        add b32 $r9 $r9 0x6b00
00000259: ce 99 00              iords $r9 I[$r9]
0000025c: b6 95 1f              shr b32 $r9 0x1f
0000025f: b3 94 01 08           bra b32 $r9 0x1 ne 0x267
00000263: 3e 63 02 00         B lbra 0x263
00000267: bd f4               B clear b32 $r15
00000269: 49 00 27              mov $r9 0x2700
0000026c: f7 9f 00              iowrs I[$r9] $r15
0000026f: b8 99 00 6a 00        add b32 $r9 $r9 0x6a00
00000274: ce 99 00              iords $r9 I[$r9]
00000277: b6 95 1f              shr b32 $r9 0x1f
0000027a: b3 94 01 08           bra b32 $r9 0x1 ne 0x282
0000027e: 3e 7e 02 00         B lbra 0x27e
00000282: bd f4               B clear b32 $r15
00000284: 49 00 2c              mov $r9 0x2c00
00000287: f7 9f 00              iowrs I[$r9] $r15
0000028a: b8 99 00 65 00        add b32 $r9 $r9 0x6500
0000028f: ce 99 00              iords $r9 I[$r9]
00000292: b6 95 1f              shr b32 $r9 0x1f
00000295: b3 94 01 08           bra b32 $r9 0x1 ne 0x29d
00000299: 3e 99 02 00         B lbra 0x299
0000029d: bd f4               B clear b32 $r15
0000029f: 49 00 2d              mov $r9 0x2d00
000002a2: f7 9f 00              iowrs I[$r9] $r15
000002a5: b8 99 00 64 00        add b32 $r9 $r9 0x6400
000002aa: ce 99 00              iords $r9 I[$r9]
000002ad: b6 95 1f              shr b32 $r9 0x1f
000002b0: b3 94 01 08           bra b32 $r9 0x1 ne 0x2b8
000002b4: 3e b4 02 00         B lbra 0x2b4
000002b8: bd f4               B clear b32 $r15
000002ba: 49 00 2e              mov $r9 0x2e00
000002bd: f7 9f 00              iowrs I[$r9] $r15
000002c0: b8 99 00 63 00        add b32 $r9 $r9 0x6300
000002c5: ce 99 00              iords $r9 I[$r9]
000002c8: b6 95 1f              shr b32 $r9 0x1f
000002cb: b3 94 01 08           bra b32 $r9 0x1 ne 0x2d3
000002cf: 3e cf 02 00         B lbra 0x2cf
000002d3: 09 10               B mov $r9 0x10
000002d5: f9 9a                 bclr $flags $r9
000002d7: 09 11                 mov $r9 0x11
000002d9: f9 9a                 bclr $flags $r9
000002db: 09 12                 mov $r9 0x12
000002dd: f9 9a                 bclr $flags $r9
000002df: 09 18                 mov $r9 0x18
000002e1: f9 9a                 bclr $flags $r9
000002e3: 89 49 05 00           mov $r9 0x549
000002e7: fe 93 00              mov $tv $r9
000002ea: fe a9 01              mov $r9 $s10
000002ed: 8f ff ff f7           mov $r15 -0x80001
000002f1: fd 9f 04              and $r9 $r15
000002f4: fe 9a 00              mov $s10 $r9
000002f7: 4e 00 4e              mov $r14 0x4e00
000002fa: ce ef 00              iords $r15 I[$r14]
000002fd: 89 00 91 00           mov $r9 0x9100
00000301: ce 99 00              iords $r9 I[$r9]
00000304: b6 95 1f              shr b32 $r9 0x1f
00000307: b3 94 01 08           bra b32 $r9 0x1 ne 0x30f
0000030b: 3e 0b 03 00         B lbra 0x30b
0000030f: d9 00 00 00 ff      B mov $r9 0xff000000
00000314: ff f9 94              and $r9 $r15 $r9
00000317: df 00 30 00 80        mov $r15 0x80003000
0000031c: fd 9f 05              or $r9 $r15
0000031f: f7 e9 00              iowrs I[$r14] $r9
00000322: 8e 00 91 00           mov $r14 0x9100
00000326: ce e9 00              iords $r9 I[$r14]
00000329: b6 95 1f              shr b32 $r9 0x1f
0000032c: b3 94 01 08           bra b32 $r9 0x1 ne 0x334
00000330: 3e 30 03 00         B lbra 0x330
00000334: 8d 00 01 01         B mov $r13 0x10100
00000338: ce df 00              iords $r15 I[$r13]
0000033b: ce e9 00              iords $r9 I[$r14]
0000033e: b6 95 1f              shr b32 $r9 0x1f
00000341: b3 94 01 08           bra b32 $r9 0x1 ne 0x349
00000345: 3e 45 03 00         B lbra 0x345
00000349: e5 f9 01 01         B or $r9 $r15 0x101
0000034d: f7 d9 00              iowrs I[$r13] $r9
00000350: 89 00 91 00           mov $r9 0x9100
00000354: ce 99 00              iords $r9 I[$r9]
00000357: b6 95 1f              shr b32 $r9 0x1f
0000035a: b3 94 01 14           bra b32 $r9 0x1 ne 0x36e
0000035e: 3e 5e 03 00         B lbra 0x35e
00000362: 90 ff 01            B add b32 $r15 $r15 0x1
00000365: b3 fe 00 04 13        bra b32 $r15 0x400 ne 0x378
0000036a: 3e 6a 03 00         B lbra 0x36a
0000036e: bd f4               B clear b32 $r15
00000370: 8c 00 01 01           mov $r12 0x10100
00000374: 8d 00 91 00           mov $r13 0x9100
00000378: ce ce 00            B iords $r14 I[$r12]
0000037b: ce d9 00              iords $r9 I[$r13]
0000037e: b6 95 1f              shr b32 $r9 0x1f
00000381: b3 94 01 08           bra b32 $r9 0x1 ne 0x389
00000385: 3e 85 03 00         B lbra 0x385
00000389: e4 e9 00 01         B and $r9 $r14 0x100
0000038d: f4 1b d5              bra ne 0x362
00000390: 8f 00 40 01           mov $r15 0x14000
00000394: ce f9 00              iords $r9 I[$r15]
00000397: 89 00 91 00           mov $r9 0x9100
0000039b: ce 99 00              iords $r9 I[$r9]
0000039e: b6 95 1f              shr b32 $r9 0x1f
000003a1: b3 94 01 08           bra b32 $r9 0x1 ne 0x3a9
000003a5: 3e a5 03 00         B lbra 0x3a5
000003a9: 49 ff 7f            B mov $r9 0x7fff
000003ac: f7 f9 00              iowrs I[$r15] $r9
000003af: 8e 00 91 00           mov $r14 0x9100
000003b3: ce e9 00              iords $r9 I[$r14]
000003b6: b6 95 1f              shr b32 $r9 0x1f
000003b9: b3 94 01 08           bra b32 $r9 0x1 ne 0x3c1
000003bd: 3e bd 03 00         B lbra 0x3bd
000003c1: 8d 00 41 01         B mov $r13 0x14100
000003c5: ce df 00              iords $r15 I[$r13]
000003c8: ce e9 00              iords $r9 I[$r14]
000003cb: b6 95 1f              shr b32 $r9 0x1f
000003ce: b3 94 01 08           bra b32 $r9 0x1 ne 0x3d6
000003d2: 3e d2 03 00         B lbra 0x3d2
000003d6: e4 f9 ff ff         B and $r9 $r15 0xffff
000003da: df 00 00 ff 03        mov $r15 0x3ff0000
000003df: fd 9f 05              or $r9 $r15
000003e2: f7 d9 00              iowrs I[$r13] $r9
000003e5: 8e 00 91 00           mov $r14 0x9100
000003e9: ce e9 00              iords $r9 I[$r14]
000003ec: b6 95 1f              shr b32 $r9 0x1f
000003ef: b3 94 01 08           bra b32 $r9 0x1 ne 0x3f7
000003f3: 3e f3 03 00         B lbra 0x3f3
000003f7: 8d 00 4b 01         B mov $r13 0x14b00
000003fb: ce df 00              iords $r15 I[$r13]
000003fe: ce e9 00              iords $r9 I[$r14]
00000401: b6 95 1f              shr b32 $r9 0x1f
00000404: b3 94 01 08           bra b32 $r9 0x1 ne 0x40c
00000408: 3e 08 04 00         B lbra 0x408
0000040c: e5 f9 00 ff         B or $r9 $r15 0xff00
00000410: f7 d9 00              iowrs I[$r13] $r9
00000413: 8e 00 91 00           mov $r14 0x9100
00000417: ce e9 00              iords $r9 I[$r14]
0000041a: b6 95 1f              shr b32 $r9 0x1f
0000041d: b3 94 01 08           bra b32 $r9 0x1 ne 0x425
00000421: 3e 21 04 00         B lbra 0x421
00000425: 8d 00 01 01         B mov $r13 0x10100
00000429: ce df 00              iords $r15 I[$r13]
0000042c: ce e9 00              iords $r9 I[$r14]
0000042f: b6 95 1f              shr b32 $r9 0x1f
00000432: b3 94 01 08           bra b32 $r9 0x1 ne 0x43a
00000436: 3e 36 04 00         B lbra 0x436
0000043a: e5 f9 00 10         B or $r9 $r15 0x1000
0000043e: f7 d9 00              iowrs I[$r13] $r9
00000441: 89 00 91 00           mov $r9 0x9100
00000445: ce 99 00              iords $r9 I[$r9]
00000448: b6 95 1f              shr b32 $r9 0x1f
0000044b: b3 94 01 08           bra b32 $r9 0x1 ne 0x453
0000044f: 3e 4f 04 00         B lbra 0x44f
00000453: f4 3c 1f            B ??? 0x1f [unknown: 00 3c 00] [unknown instruction]
00000456: 8f 30 5f 00           mov $r15 0x5f30
0000045a: b2 f9                 mov b32 $r9 $r15
0000045c: f0 93 05              sethi $r9 0x50000
0000045f: fa 99 06              xdst $r9 $r9
00000462: f5 3c 04 90           ??? 0x9004 [unknown: 00 3c 00 00] [unknown instruction]
00000466: f5 3c 03 90           ??? 0x9003 [unknown: 00 3c 00 00] [unknown instruction]
0000046a: f8 03                 xdwait
0000046c: f5 3c 54 ac           ??? 0xac54 [unknown: 00 3c 00 00] [unknown instruction]
00000470: f5 3c 04 c4           ??? 0xc404 [unknown: 00 3c 00 00] [unknown instruction]
00000474: f5 3c 33 d0           ??? 0xd033 [unknown: 00 3c 00 00] [unknown instruction]
00000478: f0 f3 03              sethi $r15 0x30000
0000047b: fa ff 05              xdld $r15 $r15
0000047e: f8 03                 xdwait
00000480: f4 3c 00              ??? 0x0 [unknown: 00 3c 00] [unknown instruction]
00000483: 89 30 5f 00           mov $r9 0x5f30
00000487: 8f 40 5f 00           mov $r15 0x5f40
0000048b: bf 9c               B ld b32 $r12 D[$r9]
0000048d: 90 99 04              add b32 $r9 $r9 0x4
00000490: b3 c4 00 09           bra b32 $r12 0x0 ne 0x499
00000494: a6 9f                 cmp b32 $r9 $r15
00000496: f4 1b f5              bra ne 0x48b
00000499: f5 3c 33 ac         B ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
0000049d: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
000004a1: 8f 30 5f 00           mov $r15 0x5f30
000004a5: bd 94                 clear b32 $r9
000004a7: 8e 00 01 01           mov $r14 0x10100
000004ab: b5 f9 03              st b32 D[$r15+0xc] $r9
000004ae: a0 f9                 st b32 D[$r15] $r9
000004b0: b5 f9 01              st b32 D[$r15+0x4] $r9
000004b3: b5 f9 02              st b32 D[$r15+0x8] $r9
000004b6: ce ef 00              iords $r15 I[$r14]
000004b9: 89 00 91 00           mov $r9 0x9100
000004bd: ce 99 00              iords $r9 I[$r9]
000004c0: b6 95 1f              shr b32 $r9 0x1f
000004c3: b3 94 01 08           bra b32 $r9 0x1 ne 0x4cb
000004c7: 3e c7 04 00         B lbra 0x4c7
000004cb: 49 ff ef            B mov $r9 -0x1001
000004ce: ff f9 94              and $r9 $r15 $r9
000004d1: f7 e9 00              iowrs I[$r14] $r9
000004d4: 8d 00 91 00           mov $r13 0x9100
000004d8: ce d9 00              iords $r9 I[$r13]
000004db: b6 95 1f              shr b32 $r9 0x1f
000004de: b3 94 01 08           bra b32 $r9 0x1 ne 0x4e6
000004e2: 3e e2 04 00         B lbra 0x4e2
000004e6: 89 50 5f 00         B mov $r9 0x5f50
000004ea: 8e 00 f1 00           mov $r14 0xf100
000004ee: a0 9c                 st b32 D[$r9] $r12
000004f0: ce ef 00              iords $r15 I[$r14]
000004f3: ce d9 00              iords $r9 I[$r13]
000004f6: b6 95 1f              shr b32 $r9 0x1f
000004f9: b3 94 01 08           bra b32 $r9 0x1 ne 0x501
000004fd: 3e fd 04 00         B lbra 0x4fd
00000501: 09 8f               B mov $r9 -0x71
00000503: ff f9 94              and $r9 $r15 $r9
00000506: f7 e9 00              iowrs I[$r14] $r9
00000509: 89 00 91 00           mov $r9 0x9100
0000050d: ce 99 00              iords $r9 I[$r9]
00000510: b6 95 1f              shr b32 $r9 0x1f
00000513: b3 94 01 08           bra b32 $r9 0x1 ne 0x51b
00000517: 3e 17 05 00         B lbra 0x517
0000051b: df 37 a7 f2 01      B mov $r15 0x1f2a737
00000520: 89 00 c3 01           mov $r9 0x1c300
00000524: f7 9f 00              iowrs I[$r9] $r15
00000527: 89 00 91 00           mov $r9 0x9100
0000052b: ce 99 00              iords $r9 I[$r9]
0000052e: b6 95 1f              shr b32 $r9 0x1f
00000531: b3 94 01 08           bra b32 $r9 0x1 ne 0x539
00000535: 3e 35 05 00         B lbra 0x535
00000539: 0f 01               B mov $r15 0x1
0000053b: 89 00 00 00           mov $r9 0x0
0000053f: 20 9f                 st b8 D[$r9] $r15
00000541: 7e 1f 78 00           lcall 0x781f
00000545: f8 02                 exit
00000547: f8 00                 ret
00000549: 8f 50 5f 00           mov $r15 0x5f50
0000054d: bf ff                 ld b32 $r15 D[$r15]
0000054f: f4 30 fc              add $sp -0x4
00000552: fe 49 01              mov $r9 $sp
00000555: a0 9f                 st b32 D[$r9] $r15
00000557: 3e 57 05 00         B lbra 0x557

0000055b: 8f 50 5f 00        C  mov $r15 0x5f50
0000055f: bf ff                 ld b32 $r15 D[$r15]
00000561: f4 30 fc              add $sp -0x4
00000564: fe 49 01              mov $r9 $sp
00000567: a0 9f                 st b32 D[$r9] $r15
00000569: b3 a9 00 fc 04        bra b32 $r10 0x0 e 0xa65
0000056e: b3 b9 00 f7 04        bra b32 $r11 0x0 e 0xa65
00000573: b3 cd 00 f2 04        bra b32 $r12 0x0 ne 0xa65
00000578: b3 dd 00 ed 04        bra b32 $r13 0x0 ne 0xa65
0000057d: d9 8d 28 04 64        mov $r9 0x6404288d
00000582: a0 a9                 st b32 D[$r10] $r9
00000584: d9 20 cb ef c3        mov $r9 0xc3efcb20
00000589: b5 a9 01              st b32 D[$r10+0x4] $r9
0000058c: d9 2c e0 aa d0        mov $r9 0xd0aae02c
00000591: b5 a9 02              st b32 D[$r10+0x8] $r9
00000594: d9 70 c5 ad 06        mov $r9 0x6adc570
00000599: b5 a9 03              st b32 D[$r10+0xc] $r9
0000059c: d9 e6 4c 3c b2        mov $r9 0xb23c4ce6
000005a1: b5 a9 04              st b32 D[$r10+0x10] $r9
000005a4: d9 ab 46 ed 46        mov $r9 0x46ed46ab
000005a9: b5 a9 05              st b32 D[$r10+0x14] $r9
000005ac: d9 8c a4 92 43        mov $r9 0x4392a48c
000005b1: b5 a9 06              st b32 D[$r10+0x18] $r9
000005b4: d9 0d a0 3a 9b        mov $r9 0x9b3aa00d
000005b9: b5 a9 07              st b32 D[$r10+0x1c] $r9
000005bc: d9 00 2d 10 b1        mov $r9 0xb1102d00
000005c1: b5 a9 08              st b32 D[$r10+0x20] $r9
000005c4: d9 94 59 d9 f4        mov $r9 0xf4d95994
000005c9: b5 a9 09              st b32 D[$r10+0x24] $r9
000005cc: d9 12 f0 5f 5a        mov $r9 0x5a5ff012
000005d1: b5 a9 0a              st b32 D[$r10+0x28] $r9
000005d4: d9 e7 61 5a 2d        mov $r9 0x2d5a61e7
000005d9: b5 a9 0b              st b32 D[$r10+0x2c] $r9
000005dc: d9 51 82 ab fe        mov $r9 0xfeab8251
000005e1: b5 a9 0c              st b32 D[$r10+0x30] $r9
000005e4: d9 a3 a5 dd 51        mov $r9 0x51dda5a3
000005e9: b5 a9 0d              st b32 D[$r10+0x34] $r9
000005ec: d9 28 d9 75 c4        mov $r9 0xc475d928
000005f1: b5 a9 0e              st b32 D[$r10+0x38] $r9
000005f4: d9 83 69 03 f1        mov $r9 0xf1036983
000005f9: b5 a9 0f              st b32 D[$r10+0x3c] $r9
000005fc: d9 7b 7b 20 d9        mov $r9 0xd9207b7b
00000601: b5 a9 10              st b32 D[$r10+0x40] $r9
00000604: d9 3b d2 ae c3        mov $r9 0xc3aed23b
00000609: b5 a9 11              st b32 D[$r10+0x44] $r9
0000060c: d9 7d 43 33 63        mov $r9 0x6333437d
00000611: b5 a9 12              st b32 D[$r10+0x48] $r9
00000614: d9 f6 c5 c6 27        mov $r9 0x27c6c5f6
00000619: b5 a9 13              st b32 D[$r10+0x4c] $r9
0000061c: d9 ad f5 40 b1        mov $r9 0xb140f5ad
00000621: b5 a9 14              st b32 D[$r10+0x50] $r9
00000624: d9 48 1a 74 02        mov $r9 0x2741a48
00000629: b5 a9 15              st b32 D[$r10+0x54] $r9
0000062c: d9 45 dc 27 53        mov $r9 0x5327dc45
00000631: b5 a9 16              st b32 D[$r10+0x58] $r9
00000634: d9 d2 27 b9 61        mov $r9 0x61b927d2
00000639: b5 a9 17              st b32 D[$r10+0x5c] $r9
0000063c: d9 7f f6 50 b0        mov $r9 0xb050f67f
00000641: b5 a9 18              st b32 D[$r10+0x60] $r9
00000644: d9 1b 77 67 4e        mov $r9 0x4e67771b
00000649: b5 a9 19              st b32 D[$r10+0x64] $r9
0000064c: d9 42 28 4c 40        mov $r9 0x404c2842
00000651: b5 a9 1a              st b32 D[$r10+0x68] $r9
00000654: d9 9d 16 40 6e        mov $r9 0x6e40169d
00000659: b5 a9 1b              st b32 D[$r10+0x6c] $r9
0000065c: d9 c5 e5 57 db        mov $r9 0xdb57e5c5
00000661: b5 a9 1c              st b32 D[$r10+0x70] $r9
00000664: d9 a1 15 fb 4a        mov $r9 0x4afb15a1
00000669: b5 a9 1d              st b32 D[$r10+0x74] $r9
0000066c: d9 0c ba c2 3d        mov $r9 0x3dc2ba0c
00000671: b5 a9 1e              st b32 D[$r10+0x78] $r9
00000674: d9 96 76 0d 6e        mov $r9 0x6e0d7696
00000679: b5 a9 1f              st b32 D[$r10+0x7c] $r9
0000067c: d9 31 8c e9 39        mov $r9 0x39e98c31
00000681: b5 a9 20              st b32 D[$r10+0x80] $r9
00000684: d9 c9 0f e7 d0        mov $r9 0xd0e70fc9
00000689: b5 a9 21              st b32 D[$r10+0x84] $r9
0000068c: d9 06 64 7c 3d        mov $r9 0x3d7c6406
00000691: b5 a9 22              st b32 D[$r10+0x88] $r9
00000694: d9 98 dd 15 93        mov $r9 0x9315dd98
00000699: b5 a9 23              st b32 D[$r10+0x8c] $r9
0000069c: d9 22 94 7a 6d        mov $r9 0x6d7a9422
000006a1: b5 a9 24              st b32 D[$r10+0x90] $r9
000006a4: d9 9b 25 b1 f3        mov $r9 0xf3b1259b
000006a9: b5 a9 25              st b32 D[$r10+0x94] $r9
000006ac: d9 99 16 91 56        mov $r9 0x56911699
000006b1: b5 a9 26              st b32 D[$r10+0x98] $r9
000006b4: d9 4a 4a b3 f3        mov $r9 0xf3b34a4a
000006b9: b5 a9 27              st b32 D[$r10+0x9c] $r9
000006bc: d9 36 5b 14 e3        mov $r9 0xe3145b36
000006c1: b5 a9 28              st b32 D[$r10+0xa0] $r9
000006c4: d9 42 0b 2f 1c        mov $r9 0x1c2f0b42
000006c9: b5 a9 29              st b32 D[$r10+0xa4] $r9
000006cc: d9 f8 bb 4c c7        mov $r9 0xc74cbbf8
000006d1: b5 a9 2a              st b32 D[$r10+0xa8] $r9
000006d4: d9 89 c6 50 b7        mov $r9 0xb750c689
000006d9: b5 a9 2b              st b32 D[$r10+0xac] $r9
000006dc: d9 ed 12 a2 6c        mov $r9 0x6ca212ed
000006e1: b5 a9 2c              st b32 D[$r10+0xb0] $r9
000006e4: d9 ce a1 10 31        mov $r9 0x3110a1ce
000006e9: b5 a9 2d              st b32 D[$r10+0xb4] $r9
000006ec: d9 bf bc a9 75        mov $r9 0x75a9bcbf
000006f1: b5 a9 2e              st b32 D[$r10+0xb8] $r9
000006f4: d9 65 7f ee 19        mov $r9 0x19ee7f65
000006f9: b5 a9 2f              st b32 D[$r10+0xbc] $r9
000006fc: d9 fe b3 0c 42        mov $r9 0x420cb3fe
00000701: b5 a9 30              st b32 D[$r10+0xc0] $r9
00000704: d9 a1 cd 71 07        mov $r9 0x771cda1
00000709: b5 a9 31              st b32 D[$r10+0xc4] $r9
0000070c: d9 1f db 7f 26        mov $r9 0x267fdb1f
00000711: b5 a9 32              st b32 D[$r10+0xc8] $r9
00000714: d9 8e fa 3f 69        mov $r9 0x693ffa8e
00000719: b5 a9 33              st b32 D[$r10+0xcc] $r9
0000071c: d9 af 8b af 6b        mov $r9 0x6baf8baf
00000721: b5 a9 34              st b32 D[$r10+0xd0] $r9
00000724: d9 14 a9 00 43        mov $r9 0x4300a914
00000729: b5 a9 35              st b32 D[$r10+0xd4] $r9
0000072c: d9 f6 8d 47 97        mov $r9 0x97478df6
00000731: b5 a9 36              st b32 D[$r10+0xd8] $r9
00000734: d9 5b 65 f8 78        mov $r9 0x78f8655b
00000739: b5 a9 37              st b32 D[$r10+0xdc] $r9
0000073c: d9 45 c4 eb 95        mov $r9 0x95ebc445
00000741: b5 a9 38              st b32 D[$r10+0xe0] $r9
00000744: d9 04 e6 1f 62        mov $r9 0x621fe604
00000749: b5 a9 39              st b32 D[$r10+0xe4] $r9
0000074c: d9 78 c4 99 60        mov $r9 0x6099c478
00000751: b5 a9 3a              st b32 D[$r10+0xe8] $r9
00000754: d9 15 c5 7f c1        mov $r9 0xc17fc515
00000759: b5 a9 3b              st b32 D[$r10+0xec] $r9
0000075c: d9 02 57 87 33        mov $r9 0x33875702
00000761: b5 a9 3c              st b32 D[$r10+0xf0] $r9
00000764: d9 35 e1 b4 66        mov $r9 0x66b4e135
00000769: b5 a9 3d              st b32 D[$r10+0xf4] $r9
0000076c: d9 cf 4d 23 c2        mov $r9 0xc2234dcf
00000771: b5 a9 3e              st b32 D[$r10+0xf8] $r9
00000774: d9 07 f0 16 54        mov $r9 0x5416f007
00000779: b5 a9 3f              st b32 D[$r10+0xfc] $r9
0000077c: d9 20 ec e1 06        mov $r9 0x6e1ec20
00000781: b5 a9 40              st b32 D[$r10+0x100] $r9
00000784: d9 e5 41 7f c2        mov $r9 0xc27f41e5
00000789: b5 a9 41              st b32 D[$r10+0x104] $r9
0000078c: d9 26 a2 ea 15        mov $r9 0x15eaa226
00000791: b5 a9 42              st b32 D[$r10+0x108] $r9
00000794: d9 c8 66 da 94        mov $r9 0x94da66c8
00000799: b5 a9 43              st b32 D[$r10+0x10c] $r9
0000079c: d9 7c 71 ed b3        mov $r9 0xb3ed717c
000007a1: b5 a9 44              st b32 D[$r10+0x110] $r9
000007a4: d9 96 2c f8 05        mov $r9 0x5f82c96
000007a9: b5 a9 45              st b32 D[$r10+0x114] $r9
000007ac: d9 83 99 64 1f        mov $r9 0x1f649983
000007b1: b5 a9 46              st b32 D[$r10+0x118] $r9
000007b4: d9 04 1a 16 1b        mov $r9 0x1b161a04
000007b9: b5 a9 47              st b32 D[$r10+0x11c] $r9
000007bc: d9 1f a1 53 46        mov $r9 0x4653a11f
000007c1: b5 a9 48              st b32 D[$r10+0x120] $r9
000007c4: d9 a9 4f c4 08        mov $r9 0x8c44fa9
000007c9: b5 a9 49              st b32 D[$r10+0x124] $r9
000007cc: d9 2f 79 5c ff        mov $r9 0xff5c792f
000007d1: b5 a9 4a              st b32 D[$r10+0x128] $r9
000007d4: d9 e3 22 0a 63        mov $r9 0x630a22e3
000007d9: b5 a9 4b              st b32 D[$r10+0x12c] $r9
000007dc: d9 1d 1e bc be        mov $r9 0xbebc1e1d
000007e1: b5 a9 4c              st b32 D[$r10+0x130] $r9
000007e4: d9 96 c5 9f 99        mov $r9 0x999fc596
000007e9: b5 a9 4d              st b32 D[$r10+0x134] $r9
000007ec: d9 29 b0 16 ef        mov $r9 0xef16b029
000007f1: b5 a9 4e              st b32 D[$r10+0x138] $r9
000007f4: d9 fc f0 bf 9d        mov $r9 0x9dbff0fc
000007f9: b5 a9 4f              st b32 D[$r10+0x13c] $r9
000007fc: d9 31 b5 7e 1b        mov $r9 0x1b7eb531
00000801: b5 a9 50              st b32 D[$r10+0x140] $r9
00000804: d9 18 f9 41 d4        mov $r9 0xd441f918
00000809: b5 a9 51              st b32 D[$r10+0x144] $r9
0000080c: d9 39 04 e4 ea        mov $r9 0xeae40439
00000811: b5 a9 52              st b32 D[$r10+0x148] $r9
00000814: d9 e9 f9 b5 88        mov $r9 0x88b5f9e9
00000819: b5 a9 53              st b32 D[$r10+0x14c] $r9
0000081c: d9 8a 30 4d 6f        mov $r9 0x6f4d308a
00000821: b5 a9 54              st b32 D[$r10+0x150] $r9
00000824: d9 29 95 44 35        mov $r9 0x35449529
00000829: b5 a9 55              st b32 D[$r10+0x154] $r9
0000082c: d9 e3 7c 33 c8        mov $r9 0xc8337ce3
00000831: b5 a9 56              st b32 D[$r10+0x158] $r9
00000834: d9 45 ae 8e 50        mov $r9 0x508eae45
00000839: b5 a9 57              st b32 D[$r10+0x15c] $r9
0000083c: d9 39 f5 59 e0        mov $r9 0xe059f539
00000841: b5 a9 58              st b32 D[$r10+0x160] $r9
00000844: d9 ca 3d df 3d        mov $r9 0x3ddf3dca
00000849: b5 a9 59              st b32 D[$r10+0x164] $r9
0000084c: d9 a7 19 8f 59        mov $r9 0x598f19a7
00000851: b5 a9 5a              st b32 D[$r10+0x168] $r9
00000854: d9 e4 ab 12 2f        mov $r9 0x2f12abe4
00000859: b5 a9 5b              st b32 D[$r10+0x16c] $r9
0000085c: d9 4f 16 f4 6a        mov $r9 0x6af4164f
00000861: b5 a9 5c              st b32 D[$r10+0x170] $r9
00000864: d9 17 f4 a7 25        mov $r9 0x25a7f417
00000869: b5 a9 5d              st b32 D[$r10+0x174] $r9
0000086c: d9 70 55 4a ac        mov $r9 0xac4a5570
00000871: b5 ad 60              st b32 D[$r10+0x180] $r13
00000874: b5 a9 5e              st b32 D[$r10+0x178] $r9
00000877: b5 ad 61              st b32 D[$r10+0x184] $r13
0000087a: b5 ad 62              st b32 D[$r10+0x188] $r13
0000087d: b5 ad 63              st b32 D[$r10+0x18c] $r13
00000880: b5 ad 64              st b32 D[$r10+0x190] $r13
00000883: d9 c0 a2 f1 c6        mov $r9 0xc6f1a2c0
00000888: b5 a9 5f              st b32 D[$r10+0x17c] $r9
0000088b: b5 ad 65              st b32 D[$r10+0x194] $r13
0000088e: b5 ad 7f              st b32 D[$r10+0x1fc] $r13
00000891: b5 ad 66              st b32 D[$r10+0x198] $r13
00000894: b5 ad 67              st b32 D[$r10+0x19c] $r13
00000897: b5 ad 68              st b32 D[$r10+0x1a0] $r13
0000089a: b5 ad 69              st b32 D[$r10+0x1a4] $r13
0000089d: b5 ad 6a              st b32 D[$r10+0x1a8] $r13
000008a0: b5 ad 6b              st b32 D[$r10+0x1ac] $r13
000008a3: b5 ad 6c              st b32 D[$r10+0x1b0] $r13
000008a6: b5 ad 6d              st b32 D[$r10+0x1b4] $r13
000008a9: b5 ad 6e              st b32 D[$r10+0x1b8] $r13
000008ac: b5 ad 6f              st b32 D[$r10+0x1bc] $r13
000008af: b5 ad 70              st b32 D[$r10+0x1c0] $r13
000008b2: b5 ad 71              st b32 D[$r10+0x1c4] $r13
000008b5: b5 ad 72              st b32 D[$r10+0x1c8] $r13
000008b8: b5 ad 73              st b32 D[$r10+0x1cc] $r13
000008bb: b5 ad 74              st b32 D[$r10+0x1d0] $r13
000008be: b5 ad 75              st b32 D[$r10+0x1d4] $r13
000008c1: b5 ad 76              st b32 D[$r10+0x1d8] $r13
000008c4: b5 ad 77              st b32 D[$r10+0x1dc] $r13
000008c7: b5 ad 78              st b32 D[$r10+0x1e0] $r13
000008ca: b5 ad 79              st b32 D[$r10+0x1e4] $r13
000008cd: b5 ad 7a              st b32 D[$r10+0x1e8] $r13
000008d0: b5 ad 7b              st b32 D[$r10+0x1ec] $r13
000008d3: b5 ad 7c              st b32 D[$r10+0x1f0] $r13
000008d6: b5 ad 7d              st b32 D[$r10+0x1f4] $r13
000008d9: b5 ad 7e              st b32 D[$r10+0x1f8] $r13
000008dc: b5 bd 01              st b32 D[$r11+0x4] $r13
000008df: b5 bd 02              st b32 D[$r11+0x8] $r13
000008e2: b5 bd 03              st b32 D[$r11+0xc] $r13
000008e5: b5 bd 04              st b32 D[$r11+0x10] $r13
000008e8: b5 bd 05              st b32 D[$r11+0x14] $r13
000008eb: b5 bd 06              st b32 D[$r11+0x18] $r13
000008ee: 89 01 00 01           mov $r9 0x10001
000008f2: a0 b9                 st b32 D[$r11] $r9
000008f4: b5 bd 07              st b32 D[$r11+0x1c] $r13
000008f7: b5 bd 08              st b32 D[$r11+0x20] $r13
000008fa: b5 bd 09              st b32 D[$r11+0x24] $r13
000008fd: b5 bd 0a              st b32 D[$r11+0x28] $r13
00000900: b5 bd 0b              st b32 D[$r11+0x2c] $r13
00000903: b5 bd 0c              st b32 D[$r11+0x30] $r13
00000906: b5 bd 0d              st b32 D[$r11+0x34] $r13
00000909: b5 bd 0e              st b32 D[$r11+0x38] $r13
0000090c: b5 bd 0f              st b32 D[$r11+0x3c] $r13
0000090f: b5 bd 10              st b32 D[$r11+0x40] $r13
00000912: b5 bd 11              st b32 D[$r11+0x44] $r13
00000915: b5 bd 12              st b32 D[$r11+0x48] $r13
00000918: b5 bd 13              st b32 D[$r11+0x4c] $r13
0000091b: b5 bd 14              st b32 D[$r11+0x50] $r13
0000091e: b5 bd 15              st b32 D[$r11+0x54] $r13
00000921: b5 bd 16              st b32 D[$r11+0x58] $r13
00000924: b5 bd 17              st b32 D[$r11+0x5c] $r13
00000927: b5 bd 18              st b32 D[$r11+0x60] $r13
0000092a: b5 bd 19              st b32 D[$r11+0x64] $r13
0000092d: b5 bd 1a              st b32 D[$r11+0x68] $r13
00000930: b5 bd 1b              st b32 D[$r11+0x6c] $r13
00000933: b5 bd 1c              st b32 D[$r11+0x70] $r13
00000936: b5 bd 1d              st b32 D[$r11+0x74] $r13
00000939: b5 bd 1e              st b32 D[$r11+0x78] $r13
0000093c: b5 bd 1f              st b32 D[$r11+0x7c] $r13
0000093f: b5 bd 20              st b32 D[$r11+0x80] $r13
00000942: b5 bd 21              st b32 D[$r11+0x84] $r13
00000945: b5 bd 22              st b32 D[$r11+0x88] $r13
00000948: b5 bd 23              st b32 D[$r11+0x8c] $r13
0000094b: b5 bd 24              st b32 D[$r11+0x90] $r13
0000094e: b5 bd 25              st b32 D[$r11+0x94] $r13
00000951: b5 bd 26              st b32 D[$r11+0x98] $r13
00000954: b5 bd 27              st b32 D[$r11+0x9c] $r13
00000957: b5 bd 28              st b32 D[$r11+0xa0] $r13
0000095a: b5 bd 29              st b32 D[$r11+0xa4] $r13
0000095d: b5 bd 2a              st b32 D[$r11+0xa8] $r13
00000960: b5 bd 2b              st b32 D[$r11+0xac] $r13
00000963: b5 bd 2c              st b32 D[$r11+0xb0] $r13
00000966: b5 bd 2d              st b32 D[$r11+0xb4] $r13
00000969: b5 bd 2e              st b32 D[$r11+0xb8] $r13
0000096c: b5 bd 2f              st b32 D[$r11+0xbc] $r13
0000096f: b5 bd 30              st b32 D[$r11+0xc0] $r13
00000972: b5 bd 31              st b32 D[$r11+0xc4] $r13
00000975: b5 bd 32              st b32 D[$r11+0xc8] $r13
00000978: b5 bd 33              st b32 D[$r11+0xcc] $r13
0000097b: b5 bd 34              st b32 D[$r11+0xd0] $r13
0000097e: b5 bd 35              st b32 D[$r11+0xd4] $r13
00000981: b5 bd 36              st b32 D[$r11+0xd8] $r13
00000984: b5 bd 37              st b32 D[$r11+0xdc] $r13
00000987: b5 bd 38              st b32 D[$r11+0xe0] $r13
0000098a: b5 bd 39              st b32 D[$r11+0xe4] $r13
0000098d: b5 bd 3a              st b32 D[$r11+0xe8] $r13
00000990: b5 bd 3b              st b32 D[$r11+0xec] $r13
00000993: b5 bd 3c              st b32 D[$r11+0xf0] $r13
00000996: b5 bd 3d              st b32 D[$r11+0xf4] $r13
00000999: b5 bd 3e              st b32 D[$r11+0xf8] $r13
0000099c: b5 bd 3f              st b32 D[$r11+0xfc] $r13
0000099f: b5 bd 40              st b32 D[$r11+0x100] $r13
000009a2: b5 bd 41              st b32 D[$r11+0x104] $r13
000009a5: b5 bd 42              st b32 D[$r11+0x108] $r13
000009a8: b5 bd 43              st b32 D[$r11+0x10c] $r13
000009ab: b5 bd 44              st b32 D[$r11+0x110] $r13
000009ae: b5 bd 45              st b32 D[$r11+0x114] $r13
000009b1: b5 bd 46              st b32 D[$r11+0x118] $r13
000009b4: b5 bd 47              st b32 D[$r11+0x11c] $r13
000009b7: b5 bd 48              st b32 D[$r11+0x120] $r13
000009ba: b5 bd 49              st b32 D[$r11+0x124] $r13
000009bd: b5 bd 4a              st b32 D[$r11+0x128] $r13
000009c0: b5 bd 4b              st b32 D[$r11+0x12c] $r13
000009c3: b5 bd 4c              st b32 D[$r11+0x130] $r13
000009c6: b5 bd 4d              st b32 D[$r11+0x134] $r13
000009c9: b5 bd 4e              st b32 D[$r11+0x138] $r13
000009cc: b5 bd 4f              st b32 D[$r11+0x13c] $r13
000009cf: b5 bd 50              st b32 D[$r11+0x140] $r13
000009d2: b5 bd 51              st b32 D[$r11+0x144] $r13
000009d5: b5 bd 52              st b32 D[$r11+0x148] $r13
000009d8: b5 bd 53              st b32 D[$r11+0x14c] $r13
000009db: b5 bd 54              st b32 D[$r11+0x150] $r13
000009de: b5 bd 55              st b32 D[$r11+0x154] $r13
000009e1: b5 bd 56              st b32 D[$r11+0x158] $r13
000009e4: b5 bd 57              st b32 D[$r11+0x15c] $r13
000009e7: b5 bd 58              st b32 D[$r11+0x160] $r13
000009ea: b5 bd 59              st b32 D[$r11+0x164] $r13
000009ed: b5 bd 5a              st b32 D[$r11+0x168] $r13
000009f0: b5 bd 5b              st b32 D[$r11+0x16c] $r13
000009f3: b5 bd 5c              st b32 D[$r11+0x170] $r13
000009f6: b5 bd 5d              st b32 D[$r11+0x174] $r13
000009f9: b5 bd 5e              st b32 D[$r11+0x178] $r13
000009fc: b5 bd 5f              st b32 D[$r11+0x17c] $r13
000009ff: b5 bd 60              st b32 D[$r11+0x180] $r13
00000a02: b5 bd 61              st b32 D[$r11+0x184] $r13
00000a05: b5 bd 62              st b32 D[$r11+0x188] $r13
00000a08: b5 bd 63              st b32 D[$r11+0x18c] $r13
00000a0b: b5 bd 64              st b32 D[$r11+0x190] $r13
00000a0e: b5 bd 65              st b32 D[$r11+0x194] $r13
00000a11: b5 bd 66              st b32 D[$r11+0x198] $r13
00000a14: b5 bd 67              st b32 D[$r11+0x19c] $r13
00000a17: b5 bd 68              st b32 D[$r11+0x1a0] $r13
00000a1a: b5 bd 69              st b32 D[$r11+0x1a4] $r13
00000a1d: b5 bd 6a              st b32 D[$r11+0x1a8] $r13
00000a20: b5 bd 6b              st b32 D[$r11+0x1ac] $r13
00000a23: b5 bd 6c              st b32 D[$r11+0x1b0] $r13
00000a26: b5 bd 6d              st b32 D[$r11+0x1b4] $r13
00000a29: bd a4                 clear b32 $r10
00000a2b: b5 bd 7f              st b32 D[$r11+0x1fc] $r13
00000a2e: b5 bd 6e              st b32 D[$r11+0x1b8] $r13
00000a31: b5 bd 6f              st b32 D[$r11+0x1bc] $r13
00000a34: b5 bd 70              st b32 D[$r11+0x1c0] $r13
00000a37: b5 bd 71              st b32 D[$r11+0x1c4] $r13
00000a3a: b5 bd 72              st b32 D[$r11+0x1c8] $r13
00000a3d: b5 bd 73              st b32 D[$r11+0x1cc] $r13
00000a40: b5 bd 74              st b32 D[$r11+0x1d0] $r13
00000a43: b5 bd 75              st b32 D[$r11+0x1d4] $r13
00000a46: b5 bd 76              st b32 D[$r11+0x1d8] $r13
00000a49: b5 bd 77              st b32 D[$r11+0x1dc] $r13
00000a4c: b5 bd 78              st b32 D[$r11+0x1e0] $r13
00000a4f: b5 bd 79              st b32 D[$r11+0x1e4] $r13
00000a52: b5 bd 7a              st b32 D[$r11+0x1e8] $r13
00000a55: b5 bd 7b              st b32 D[$r11+0x1ec] $r13
00000a58: b5 bd 7c              st b32 D[$r11+0x1f0] $r13
00000a5b: b5 bd 7d              st b32 D[$r11+0x1f4] $r13
00000a5e: b5 bd 7e              st b32 D[$r11+0x1f8] $r13
00000a61: 3e 67 0a 00           lbra 0xa67
00000a65: 0a 1c               B mov $r10 0x1c
00000a67: fe 49 01            B mov $r9 $sp
00000a6a: bf 9f                 ld b32 $r15 D[$r9]
00000a6c: 89 50 5f 00           mov $r9 0x5f50
00000a70: bf 99                 ld b32 $r9 D[$r9]
00000a72: a6 f9                 cmp b32 $r15 $r9
00000a74: f4 0b 07              bra e 0xa7b
00000a77: 7e 4b 76 00           lcall 0x764b
00000a7b: f4 30 04            B add $sp 0x4
00000a7e: f8 00                 ret

00000a80: 8f 50 5f 00        C  mov $r15 0x5f50
00000a84: bf ff                 ld b32 $r15 D[$r15]
00000a86: f4 30 fc              add $sp -0x4
00000a89: fe 49 01              mov $r9 $sp
00000a8c: a0 9f                 st b32 D[$r9] $r15
00000a8e: b3 a9 00 fc 04        bra b32 $r10 0x0 e 0xf8a
00000a93: b3 b9 00 f7 04        bra b32 $r11 0x0 e 0xf8a
00000a98: b3 cd 00 f2 04        bra b32 $r12 0x0 ne 0xf8a
00000a9d: b3 dd 00 ed 04        bra b32 $r13 0x0 ne 0xf8a
00000aa2: d9 65 03 05 c9        mov $r9 0xc9050365
00000aa7: a0 a9                 st b32 D[$r10] $r9
00000aa9: d9 b3 d8 b6 28        mov $r9 0x28b6d8b3
00000aae: b5 a9 01              st b32 D[$r10+0x4] $r9
00000ab1: d9 46 dd 51 5a        mov $r9 0x5a51dd46
00000ab6: b5 a9 02              st b32 D[$r10+0x8] $r9
00000ab9: d9 0f 6a 95 6f        mov $r9 0x6f956a0f
00000abe: b5 a9 03              st b32 D[$r10+0xc] $r9
00000ac1: d9 ec bb 57 b5        mov $r9 0xb557bbec
00000ac6: b5 a9 04              st b32 D[$r10+0x10] $r9
00000ac9: d9 ba 7a 9c dd        mov $r9 0xdd9c7aba
00000ace: b5 a9 05              st b32 D[$r10+0x14] $r9
00000ad1: d9 6b b0 6a 6a        mov $r9 0x6a6ab06b
00000ad6: b5 a9 06              st b32 D[$r10+0x18] $r9
00000ad9: d9 66 9c 38 52        mov $r9 0x52389c66
00000ade: b5 a9 07              st b32 D[$r10+0x1c] $r9
00000ae1: d9 8a 9b 0a 32        mov $r9 0x320a9b8a
00000ae6: b5 a9 08              st b32 D[$r10+0x20] $r9
00000ae9: d9 e7 98 0c 03        mov $r9 0x30c98e7
00000aee: b5 a9 09              st b32 D[$r10+0x24] $r9
00000af1: d9 69 e9 03 d5        mov $r9 0xd503e969
00000af6: b5 a9 0a              st b32 D[$r10+0x28] $r9
00000af9: d9 6d cf 96 91        mov $r9 0x9196cf6d
00000afe: b5 a9 0b              st b32 D[$r10+0x2c] $r9
00000b01: d9 59 6d 64 c8        mov $r9 0xc8646d59
00000b06: b5 a9 0c              st b32 D[$r10+0x30] $r9
00000b09: d9 3b bc a0 69        mov $r9 0x69a0bc3b
00000b0e: b5 a9 0d              st b32 D[$r10+0x34] $r9
00000b11: d9 8f ee 74 ec        mov $r9 0xec74ee8f
00000b16: b5 a9 0e              st b32 D[$r10+0x38] $r9
00000b19: d9 0f 44 12 62        mov $r9 0x6212440f
00000b1e: b5 a9 0f              st b32 D[$r10+0x3c] $r9
00000b21: d9 8f b1 97 43        mov $r9 0x4397b18f
00000b26: b5 a9 10              st b32 D[$r10+0x40] $r9
00000b29: d9 4b 33 06 f2        mov $r9 0xf206334b
00000b2e: b5 a9 11              st b32 D[$r10+0x44] $r9
00000b31: d9 33 f8 5c 38        mov $r9 0x385cf833
00000b36: b5 a9 12              st b32 D[$r10+0x48] $r9
00000b39: d9 6c a0 4f 97        mov $r9 0x974fa06c
00000b3e: b5 a9 13              st b32 D[$r10+0x4c] $r9
00000b41: d9 54 0f 32 89        mov $r9 0x89320f54
00000b46: b5 a9 14              st b32 D[$r10+0x50] $r9
00000b49: d9 1a d3 df 94        mov $r9 0x94dfd31a
00000b4e: b5 a9 15              st b32 D[$r10+0x54] $r9
00000b51: d9 e9 c1 17 13        mov $r9 0x1317c1e9
00000b56: b5 a9 16              st b32 D[$r10+0x58] $r9
00000b59: d9 f0 a4 06 f9        mov $r9 0xf906a4f0
00000b5e: b5 a9 17              st b32 D[$r10+0x5c] $r9
00000b61: d9 03 f6 10 de        mov $r9 0xde10f603
00000b66: b5 a9 18              st b32 D[$r10+0x60] $r9
00000b69: d9 cf e1 70 d8        mov $r9 0xd870e1cf
00000b6e: b5 a9 19              st b32 D[$r10+0x64] $r9
00000b71: d9 56 d1 5e 01        mov $r9 0x15ed156
00000b76: b5 a9 1a              st b32 D[$r10+0x68] $r9
00000b79: d9 1a aa 6d 6d        mov $r9 0x6d6daa1a
00000b7e: b5 a9 1b              st b32 D[$r10+0x6c] $r9
00000b81: d9 f4 bb 60 6f        mov $r9 0x6f60bbf4
00000b86: b5 a9 1c              st b32 D[$r10+0x70] $r9
00000b89: d9 b2 26 e4 6b        mov $r9 0x6be426b2
00000b8e: b5 a9 1d              st b32 D[$r10+0x74] $r9
00000b91: d9 7b 0f fe 0a        mov $r9 0xafe0f7b
00000b96: b5 a9 1e              st b32 D[$r10+0x78] $r9
00000b99: d9 f0 81 a9 34        mov $r9 0x34a981f0
00000b9e: b5 a9 1f              st b32 D[$r10+0x7c] $r9
00000ba1: d9 58 91 21 30        mov $r9 0x30219158
00000ba6: b5 a9 20              st b32 D[$r10+0x80] $r9
00000ba9: d9 e1 ed 94 b3        mov $r9 0xb394ede1
00000bae: b5 a9 21              st b32 D[$r10+0x84] $r9
00000bb1: d9 c1 46 00 9e        mov $r9 0x9e0046c1
00000bb6: b5 a9 22              st b32 D[$r10+0x88] $r9
00000bb9: d9 e0 a3 76 5a        mov $r9 0x5a76a3e0
00000bbe: b5 a9 23              st b32 D[$r10+0x8c] $r9
00000bc1: d9 ab 88 e6 54        mov $r9 0x54e688ab
00000bc6: b5 a9 24              st b32 D[$r10+0x90] $r9
00000bc9: d9 b6 ec a1 71        mov $r9 0x71a1ecb6
00000bce: b5 a9 25              st b32 D[$r10+0x94] $r9
00000bd1: d9 a1 d5 6a 45        mov $r9 0x456ad5a1
00000bd6: b5 a9 26              st b32 D[$r10+0x98] $r9
00000bd9: d9 d5 77 cc d9        mov $r9 0xd9cc77d5
00000bde: b5 a9 27              st b32 D[$r10+0x9c] $r9
00000be1: d9 22 9c d6 e4        mov $r9 0xe4d69c22
00000be6: b5 a9 28              st b32 D[$r10+0xa0] $r9
00000be9: d9 f3 75 02 f9        mov $r9 0xf90275f3
00000bee: b5 a9 29              st b32 D[$r10+0xa4] $r9
00000bf1: d9 96 7a 49 24        mov $r9 0x24497a96
00000bf6: b5 a9 2a              st b32 D[$r10+0xa8] $r9
00000bf9: d9 2e 72 df 7d        mov $r9 0x7ddf722e
00000bfe: b5 a9 2b              st b32 D[$r10+0xac] $r9
00000c01: d9 3e 3d bd 30        mov $r9 0x30bd3d3e
00000c06: b5 a9 2c              st b32 D[$r10+0xb0] $r9
00000c09: d9 af 87 e2 73        mov $r9 0x73e287af
00000c0e: b5 a9 2d              st b32 D[$r10+0xb4] $r9
00000c11: d9 bc ec f4 83        mov $r9 0x83f4ecbc
00000c16: b5 a9 2e              st b32 D[$r10+0xb8] $r9
00000c19: d9 6e 6e c7 17        mov $r9 0x17c76e6e
00000c1e: b5 a9 2f              st b32 D[$r10+0xbc] $r9
00000c21: d9 c8 8b 3e df        mov $r9 0xdf3e8bc8
00000c26: b5 a9 30              st b32 D[$r10+0xc0] $r9
00000c29: d9 39 e6 ee dc        mov $r9 0xdceee639
00000c2e: b5 a9 31              st b32 D[$r10+0xc4] $r9
00000c31: d9 78 42 4b 01        mov $r9 0x14b4278
00000c36: b5 a9 32              st b32 D[$r10+0xc8] $r9
00000c39: d9 81 11 3f fd        mov $r9 0xfd3f1181
00000c3e: b5 a9 33              st b32 D[$r10+0xcc] $r9
00000c41: d9 5c 47 a1 16        mov $r9 0x16a1475c
00000c46: b5 a9 34              st b32 D[$r10+0xd0] $r9
00000c49: d9 fa 74 91 89        mov $r9 0x899174fa
00000c4e: b5 a9 35              st b32 D[$r10+0xd4] $r9
00000c51: d9 af 99 99 7d        mov $r9 0x7d9999af
00000c56: b5 a9 36              st b32 D[$r10+0xd8] $r9
00000c59: d9 50 6d 25 9c        mov $r9 0x9c256d50
00000c5e: b5 a9 37              st b32 D[$r10+0xdc] $r9
00000c61: d9 ab 13 28 d8        mov $r9 0xd82813ab
00000c66: b5 a9 38              st b32 D[$r10+0xe0] $r9
00000c69: d9 b5 e1 39 29        mov $r9 0x2939e1b5
00000c6e: b5 a9 39              st b32 D[$r10+0xe4] $r9
00000c71: d9 bb 85 c7 2b        mov $r9 0x2bc785bb
00000c76: b5 a9 3a              st b32 D[$r10+0xe8] $r9
00000c79: d9 e0 2f 21 80        mov $r9 0x80212fe0
00000c7e: b5 a9 3b              st b32 D[$r10+0xec] $r9
00000c81: d9 b6 2d bd 17        mov $r9 0x17bd2db6
00000c86: b5 a9 3c              st b32 D[$r10+0xf0] $r9
00000c89: d9 ef 97 ed 37        mov $r9 0x37ed97ef
00000c8e: b5 a9 3d              st b32 D[$r10+0xf4] $r9
00000c91: d9 55 db bd 63        mov $r9 0x63bddb55
00000c96: b5 a9 3e              st b32 D[$r10+0xf8] $r9
00000c99: d9 7f d8 46 ab        mov $r9 0xab46d87f
00000c9e: b5 a9 3f              st b32 D[$r10+0xfc] $r9
00000ca1: d9 36 d2 95 8a        mov $r9 0x8a95d236
00000ca6: b5 a9 40              st b32 D[$r10+0x100] $r9
00000ca9: d9 01 2a 40 44        mov $r9 0x44402a01
00000cae: b5 a9 41              st b32 D[$r10+0x104] $r9
00000cb1: d9 76 32 09 fc        mov $r9 0xfc093276
00000cb6: b5 a9 42              st b32 D[$r10+0x108] $r9
00000cb9: d9 77 6b 07 92        mov $r9 0x92076b77
00000cbe: b5 a9 43              st b32 D[$r10+0x10c] $r9
00000cc1: d9 5a 1a 9a b5        mov $r9 0xb59a1a5a
00000cc6: b5 a9 44              st b32 D[$r10+0x110] $r9
00000cc9: d9 b6 50 62 da        mov $r9 0xda6250b6
00000cce: b5 a9 45              st b32 D[$r10+0x114] $r9
00000cd1: d9 31 44 fe fb        mov $r9 0xfbfe4431
00000cd6: b5 a9 46              st b32 D[$r10+0x118] $r9
00000cd9: d9 e1 3e 3a ce        mov $r9 0xce3a3ee1
00000cde: b5 a9 47              st b32 D[$r10+0x11c] $r9
00000ce1: d9 a7 01 0f d2        mov $r9 0xd20f01a7
00000ce6: b5 a9 48              st b32 D[$r10+0x120] $r9
00000ce9: d9 1e 99 c0 bb        mov $r9 0xbbc0991e
00000cee: b5 a9 49              st b32 D[$r10+0x124] $r9
00000cf1: d9 22 6a cb d9        mov $r9 0xd9cb6a22
00000cf6: b5 a9 4a              st b32 D[$r10+0x128] $r9
00000cf9: d9 97 66 5d 75        mov $r9 0x755d6697
00000cfe: b5 a9 4b              st b32 D[$r10+0x12c] $r9
00000d01: d9 8d 45 24 57        mov $r9 0x5724458d
00000d06: b5 a9 4c              st b32 D[$r10+0x130] $r9
00000d09: d9 4e 54 87 96        mov $r9 0x9687544e
00000d0e: b5 a9 4d              st b32 D[$r10+0x134] $r9
00000d11: d9 90 82 20 26        mov $r9 0x26208290
00000d16: b5 a9 4e              st b32 D[$r10+0x138] $r9
00000d19: d9 88 06 66 6d        mov $r9 0x6d660688
00000d1e: b5 a9 4f              st b32 D[$r10+0x13c] $r9
00000d21: d9 05 24 df 5f        mov $r9 0x5fdf2405
00000d26: b5 a9 50              st b32 D[$r10+0x140] $r9
00000d29: d9 37 fc 50 07        mov $r9 0x750fc37
00000d2e: b5 a9 51              st b32 D[$r10+0x144] $r9
00000d31: d9 94 21 26 d7        mov $r9 0xd7262194
00000d36: b5 a9 52              st b32 D[$r10+0x148] $r9
00000d39: d9 cf 44 39 44        mov $r9 0x443944cf
00000d3e: b5 a9 53              st b32 D[$r10+0x14c] $r9
00000d41: d9 0d 00 02 a0        mov $r9 0xa002000d
00000d46: b5 a9 54              st b32 D[$r10+0x150] $r9
00000d49: d9 bd f1 97 39        mov $r9 0x3997f1bd
00000d4e: b5 a9 55              st b32 D[$r10+0x154] $r9
00000d51: d9 24 de 4d 91        mov $r9 0x914dde24
00000d56: b5 a9 56              st b32 D[$r10+0x158] $r9
00000d59: d9 be 45 48 60        mov $r9 0x604845be
00000d5e: b5 a9 57              st b32 D[$r10+0x15c] $r9
00000d61: d9 7a 48 cf 0b        mov $r9 0xbcf487a
00000d66: b5 a9 58              st b32 D[$r10+0x160] $r9
00000d69: d9 b1 a8 96 d1        mov $r9 0xd196a8b1
00000d6e: b5 a9 59              st b32 D[$r10+0x164] $r9
00000d71: d9 e4 7e 9a 3e        mov $r9 0x3e9a7ee4
00000d76: b5 a9 5a              st b32 D[$r10+0x168] $r9
00000d79: d9 b0 94 76 63        mov $r9 0x637694b0
00000d7e: b5 a9 5b              st b32 D[$r10+0x16c] $r9
00000d81: d9 bd 38 f1 74        mov $r9 0x74f138bd
00000d86: b5 a9 5c              st b32 D[$r10+0x170] $r9
00000d89: d9 43 a5 d1 ef        mov $r9 0xefd1a543
00000d8e: b5 a9 5d              st b32 D[$r10+0x174] $r9
00000d91: d9 84 54 fe 12        mov $r9 0x12fe5484
00000d96: b5 ad 60              st b32 D[$r10+0x180] $r13
00000d99: b5 a9 5e              st b32 D[$r10+0x178] $r9
00000d9c: b5 ad 61              st b32 D[$r10+0x184] $r13
00000d9f: b5 ad 62              st b32 D[$r10+0x188] $r13
00000da2: b5 ad 63              st b32 D[$r10+0x18c] $r13
00000da5: b5 ad 64              st b32 D[$r10+0x190] $r13
00000da8: d9 97 9e be dc        mov $r9 0xdcbe9e97
00000dad: b5 a9 5f              st b32 D[$r10+0x17c] $r9
00000db0: b5 ad 65              st b32 D[$r10+0x194] $r13
00000db3: b5 ad 7f              st b32 D[$r10+0x1fc] $r13
00000db6: b5 ad 66              st b32 D[$r10+0x198] $r13
00000db9: b5 ad 67              st b32 D[$r10+0x19c] $r13
00000dbc: b5 ad 68              st b32 D[$r10+0x1a0] $r13
00000dbf: b5 ad 69              st b32 D[$r10+0x1a4] $r13
00000dc2: b5 ad 6a              st b32 D[$r10+0x1a8] $r13
00000dc5: b5 ad 6b              st b32 D[$r10+0x1ac] $r13
00000dc8: b5 ad 6c              st b32 D[$r10+0x1b0] $r13
00000dcb: b5 ad 6d              st b32 D[$r10+0x1b4] $r13
00000dce: b5 ad 6e              st b32 D[$r10+0x1b8] $r13
00000dd1: b5 ad 6f              st b32 D[$r10+0x1bc] $r13
00000dd4: b5 ad 70              st b32 D[$r10+0x1c0] $r13
00000dd7: b5 ad 71              st b32 D[$r10+0x1c4] $r13
00000dda: b5 ad 72              st b32 D[$r10+0x1c8] $r13
00000ddd: b5 ad 73              st b32 D[$r10+0x1cc] $r13
00000de0: b5 ad 74              st b32 D[$r10+0x1d0] $r13
00000de3: b5 ad 75              st b32 D[$r10+0x1d4] $r13
00000de6: b5 ad 76              st b32 D[$r10+0x1d8] $r13
00000de9: b5 ad 77              st b32 D[$r10+0x1dc] $r13
00000dec: b5 ad 78              st b32 D[$r10+0x1e0] $r13
00000def: b5 ad 79              st b32 D[$r10+0x1e4] $r13
00000df2: b5 ad 7a              st b32 D[$r10+0x1e8] $r13
00000df5: b5 ad 7b              st b32 D[$r10+0x1ec] $r13
00000df8: b5 ad 7c              st b32 D[$r10+0x1f0] $r13
00000dfb: b5 ad 7d              st b32 D[$r10+0x1f4] $r13
00000dfe: b5 ad 7e              st b32 D[$r10+0x1f8] $r13
00000e01: b5 bd 01              st b32 D[$r11+0x4] $r13
00000e04: b5 bd 02              st b32 D[$r11+0x8] $r13
00000e07: b5 bd 03              st b32 D[$r11+0xc] $r13
00000e0a: b5 bd 04              st b32 D[$r11+0x10] $r13
00000e0d: b5 bd 05              st b32 D[$r11+0x14] $r13
00000e10: b5 bd 06              st b32 D[$r11+0x18] $r13
00000e13: 89 01 00 01           mov $r9 0x10001
00000e17: a0 b9                 st b32 D[$r11] $r9
00000e19: b5 bd 07              st b32 D[$r11+0x1c] $r13
00000e1c: b5 bd 08              st b32 D[$r11+0x20] $r13
00000e1f: b5 bd 09              st b32 D[$r11+0x24] $r13
00000e22: b5 bd 0a              st b32 D[$r11+0x28] $r13
00000e25: b5 bd 0b              st b32 D[$r11+0x2c] $r13
00000e28: b5 bd 0c              st b32 D[$r11+0x30] $r13
00000e2b: b5 bd 0d              st b32 D[$r11+0x34] $r13
00000e2e: b5 bd 0e              st b32 D[$r11+0x38] $r13
00000e31: b5 bd 0f              st b32 D[$r11+0x3c] $r13
00000e34: b5 bd 10              st b32 D[$r11+0x40] $r13
00000e37: b5 bd 11              st b32 D[$r11+0x44] $r13
00000e3a: b5 bd 12              st b32 D[$r11+0x48] $r13
00000e3d: b5 bd 13              st b32 D[$r11+0x4c] $r13
00000e40: b5 bd 14              st b32 D[$r11+0x50] $r13
00000e43: b5 bd 15              st b32 D[$r11+0x54] $r13
00000e46: b5 bd 16              st b32 D[$r11+0x58] $r13
00000e49: b5 bd 17              st b32 D[$r11+0x5c] $r13
00000e4c: b5 bd 18              st b32 D[$r11+0x60] $r13
00000e4f: b5 bd 19              st b32 D[$r11+0x64] $r13
00000e52: b5 bd 1a              st b32 D[$r11+0x68] $r13
00000e55: b5 bd 1b              st b32 D[$r11+0x6c] $r13
00000e58: b5 bd 1c              st b32 D[$r11+0x70] $r13
00000e5b: b5 bd 1d              st b32 D[$r11+0x74] $r13
00000e5e: b5 bd 1e              st b32 D[$r11+0x78] $r13
00000e61: b5 bd 1f              st b32 D[$r11+0x7c] $r13
00000e64: b5 bd 20              st b32 D[$r11+0x80] $r13
00000e67: b5 bd 21              st b32 D[$r11+0x84] $r13
00000e6a: b5 bd 22              st b32 D[$r11+0x88] $r13
00000e6d: b5 bd 23              st b32 D[$r11+0x8c] $r13
00000e70: b5 bd 24              st b32 D[$r11+0x90] $r13
00000e73: b5 bd 25              st b32 D[$r11+0x94] $r13
00000e76: b5 bd 26              st b32 D[$r11+0x98] $r13
00000e79: b5 bd 27              st b32 D[$r11+0x9c] $r13
00000e7c: b5 bd 28              st b32 D[$r11+0xa0] $r13
00000e7f: b5 bd 29              st b32 D[$r11+0xa4] $r13
00000e82: b5 bd 2a              st b32 D[$r11+0xa8] $r13
00000e85: b5 bd 2b              st b32 D[$r11+0xac] $r13
00000e88: b5 bd 2c              st b32 D[$r11+0xb0] $r13
00000e8b: b5 bd 2d              st b32 D[$r11+0xb4] $r13
00000e8e: b5 bd 2e              st b32 D[$r11+0xb8] $r13
00000e91: b5 bd 2f              st b32 D[$r11+0xbc] $r13
00000e94: b5 bd 30              st b32 D[$r11+0xc0] $r13
00000e97: b5 bd 31              st b32 D[$r11+0xc4] $r13
00000e9a: b5 bd 32              st b32 D[$r11+0xc8] $r13
00000e9d: b5 bd 33              st b32 D[$r11+0xcc] $r13
00000ea0: b5 bd 34              st b32 D[$r11+0xd0] $r13
00000ea3: b5 bd 35              st b32 D[$r11+0xd4] $r13
00000ea6: b5 bd 36              st b32 D[$r11+0xd8] $r13
00000ea9: b5 bd 37              st b32 D[$r11+0xdc] $r13
00000eac: b5 bd 38              st b32 D[$r11+0xe0] $r13
00000eaf: b5 bd 39              st b32 D[$r11+0xe4] $r13
00000eb2: b5 bd 3a              st b32 D[$r11+0xe8] $r13
00000eb5: b5 bd 3b              st b32 D[$r11+0xec] $r13
00000eb8: b5 bd 3c              st b32 D[$r11+0xf0] $r13
00000ebb: b5 bd 3d              st b32 D[$r11+0xf4] $r13
00000ebe: b5 bd 3e              st b32 D[$r11+0xf8] $r13
00000ec1: b5 bd 3f              st b32 D[$r11+0xfc] $r13
00000ec4: b5 bd 40              st b32 D[$r11+0x100] $r13
00000ec7: b5 bd 41              st b32 D[$r11+0x104] $r13
00000eca: b5 bd 42              st b32 D[$r11+0x108] $r13
00000ecd: b5 bd 43              st b32 D[$r11+0x10c] $r13
00000ed0: b5 bd 44              st b32 D[$r11+0x110] $r13
00000ed3: b5 bd 45              st b32 D[$r11+0x114] $r13
00000ed6: b5 bd 46              st b32 D[$r11+0x118] $r13
00000ed9: b5 bd 47              st b32 D[$r11+0x11c] $r13
00000edc: b5 bd 48              st b32 D[$r11+0x120] $r13
00000edf: b5 bd 49              st b32 D[$r11+0x124] $r13
00000ee2: b5 bd 4a              st b32 D[$r11+0x128] $r13
00000ee5: b5 bd 4b              st b32 D[$r11+0x12c] $r13
00000ee8: b5 bd 4c              st b32 D[$r11+0x130] $r13
00000eeb: b5 bd 4d              st b32 D[$r11+0x134] $r13
00000eee: b5 bd 4e              st b32 D[$r11+0x138] $r13
00000ef1: b5 bd 4f              st b32 D[$r11+0x13c] $r13
00000ef4: b5 bd 50              st b32 D[$r11+0x140] $r13
00000ef7: b5 bd 51              st b32 D[$r11+0x144] $r13
00000efa: b5 bd 52              st b32 D[$r11+0x148] $r13
00000efd: b5 bd 53              st b32 D[$r11+0x14c] $r13
00000f00: b5 bd 54              st b32 D[$r11+0x150] $r13
00000f03: b5 bd 55              st b32 D[$r11+0x154] $r13
00000f06: b5 bd 56              st b32 D[$r11+0x158] $r13
00000f09: b5 bd 57              st b32 D[$r11+0x15c] $r13
00000f0c: b5 bd 58              st b32 D[$r11+0x160] $r13
00000f0f: b5 bd 59              st b32 D[$r11+0x164] $r13
00000f12: b5 bd 5a              st b32 D[$r11+0x168] $r13
00000f15: b5 bd 5b              st b32 D[$r11+0x16c] $r13
00000f18: b5 bd 5c              st b32 D[$r11+0x170] $r13
00000f1b: b5 bd 5d              st b32 D[$r11+0x174] $r13
00000f1e: b5 bd 5e              st b32 D[$r11+0x178] $r13
00000f21: b5 bd 5f              st b32 D[$r11+0x17c] $r13
00000f24: b5 bd 60              st b32 D[$r11+0x180] $r13
00000f27: b5 bd 61              st b32 D[$r11+0x184] $r13
00000f2a: b5 bd 62              st b32 D[$r11+0x188] $r13
00000f2d: b5 bd 63              st b32 D[$r11+0x18c] $r13
00000f30: b5 bd 64              st b32 D[$r11+0x190] $r13
00000f33: b5 bd 65              st b32 D[$r11+0x194] $r13
00000f36: b5 bd 66              st b32 D[$r11+0x198] $r13
00000f39: b5 bd 67              st b32 D[$r11+0x19c] $r13
00000f3c: b5 bd 68              st b32 D[$r11+0x1a0] $r13
00000f3f: b5 bd 69              st b32 D[$r11+0x1a4] $r13
00000f42: b5 bd 6a              st b32 D[$r11+0x1a8] $r13
00000f45: b5 bd 6b              st b32 D[$r11+0x1ac] $r13
00000f48: b5 bd 6c              st b32 D[$r11+0x1b0] $r13
00000f4b: b5 bd 6d              st b32 D[$r11+0x1b4] $r13
00000f4e: bd a4                 clear b32 $r10
00000f50: b5 bd 7f              st b32 D[$r11+0x1fc] $r13
00000f53: b5 bd 6e              st b32 D[$r11+0x1b8] $r13
00000f56: b5 bd 6f              st b32 D[$r11+0x1bc] $r13
00000f59: b5 bd 70              st b32 D[$r11+0x1c0] $r13
00000f5c: b5 bd 71              st b32 D[$r11+0x1c4] $r13
00000f5f: b5 bd 72              st b32 D[$r11+0x1c8] $r13
00000f62: b5 bd 73              st b32 D[$r11+0x1cc] $r13
00000f65: b5 bd 74              st b32 D[$r11+0x1d0] $r13
00000f68: b5 bd 75              st b32 D[$r11+0x1d4] $r13
00000f6b: b5 bd 76              st b32 D[$r11+0x1d8] $r13
00000f6e: b5 bd 77              st b32 D[$r11+0x1dc] $r13
00000f71: b5 bd 78              st b32 D[$r11+0x1e0] $r13
00000f74: b5 bd 79              st b32 D[$r11+0x1e4] $r13
00000f77: b5 bd 7a              st b32 D[$r11+0x1e8] $r13
00000f7a: b5 bd 7b              st b32 D[$r11+0x1ec] $r13
00000f7d: b5 bd 7c              st b32 D[$r11+0x1f0] $r13
00000f80: b5 bd 7d              st b32 D[$r11+0x1f4] $r13
00000f83: b5 bd 7e              st b32 D[$r11+0x1f8] $r13
00000f86: 3e 8c 0f 00           lbra 0xf8c
00000f8a: 0a 1c               B mov $r10 0x1c
00000f8c: fe 49 01            B mov $r9 $sp
00000f8f: bf 9f                 ld b32 $r15 D[$r9]
00000f91: 89 50 5f 00           mov $r9 0x5f50
00000f95: bf 99                 ld b32 $r9 D[$r9]
00000f97: a6 f9                 cmp b32 $r15 $r9
00000f99: f4 0b 07              bra e 0xfa0
00000f9c: 7e 4b 76 00           lcall 0x764b
00000fa0: f4 30 04            B add $sp 0x4
00000fa3: f8 00                 ret

00000fa5: b2 ad              C  mov b32 $r13 $r10
00000fa7: 4a f9 00              mov $r10 0xf9
00000faa: b3 d0 00 4d           bra b32 $r13 0x0 e 0xff7
00000fae: 8f a8 5d 00           mov $r15 0x5da8
00000fb2: bd e4                 clear b32 $r14
00000fb4: 8a e0 5e 00           mov $r10 0x5ee0
00000fb8: 98 f9 03            B ld b32 $r9 D[$r15+0xc]
00000fbb: ff b9 94              and $r9 $r11 $r9
00000fbe: f4 0b 1f              bra e 0xfdd
00000fc1: 98 f9 01              ld b32 $r9 D[$r15+0x4]
00000fc4: 98 99 03              ld b32 $r9 D[$r9+0xc]
00000fc7: b3 94 02 16           bra b32 $r9 0x2 ne 0xfdd
00000fcb: b3 e4 00 06           bra b32 $r14 0x0 ne 0xfd1
00000fcf: b2 fe                 mov b32 $r14 $r15
00000fd1: b3 c0 01 18         B bra b32 $r12 0x1 e 0xfe9
00000fd5: 98 f9 02              ld b32 $r9 D[$r15+0x8]
00000fd8: a6 9c                 cmp b32 $r9 $r12
00000fda: f4 0b 0f              bra e 0xfe9
00000fdd: 90 ff 68            B add b32 $r15 $r15 0x68
00000fe0: a6 fa                 cmp b32 $r15 $r10
00000fe2: f4 1b d6              bra ne 0xfb8
00000fe5: 3e eb 0f 00           lbra 0xfeb
00000fe9: b2 fe               B mov b32 $r14 $r15
00000feb: a0 de               B st b32 D[$r13] $r14
00000fed: 4a f0 00              mov $r10 0xf0
00000ff0: b3 e4 00 07           bra b32 $r14 0x0 ne 0xff7
00000ff4: 4a f3 00              mov $r10 0xf3
00000ff7: f8 00               B ret

00000ff9: 18 a9 18           C  ld b8 $r9 D[$r10+0x18]
00000ffc: 33 90 00 29           bra b8 $r9 0x0 e 0x1025
00001000: 98 af 07              ld b32 $r15 D[$r10+0x1c]
00001003: a6 fb                 cmp b32 $r15 $r11
00001005: f4 0c 20              bra a 0x1025
00001008: 98 a9 08              ld b32 $r9 D[$r10+0x20]
0000100b: a6 b9                 cmp b32 $r11 $r9
0000100d: f4 0c 18              bra a 0x1025
00001010: 98 ae 04              ld b32 $r14 D[$r10+0x10]
00001013: bc bf f2              sub b32 $r15 $r11 $r15
00001016: b9 f9 00              not b32 $r9 $r15
00001019: a6 e9                 cmp b32 $r14 $r9
0000101b: f4 0c 0a              bra a 0x1025
0000101e: bc fe f0              add b32 $r15 $r15 $r14
00001021: 3e 27 10 00           lbra 0x1027
00001025: b2 bf               B mov b32 $r15 $r11
00001027: 98 a9 01            B ld b32 $r9 D[$r10+0x4]
0000102a: b2 cb                 mov b32 $r11 $r12
0000102c: 98 9a 02              ld b32 $r10 D[$r9+0x8]
0000102f: bc af a0              add b32 $r10 $r10 $r15
00001032: 7e 0e 11 00           lcall 0x110e
00001036: f8 00                 ret

00001038: 18 a9 18           C  ld b8 $r9 D[$r10+0x18]
0000103b: 33 90 00 25           bra b8 $r9 0x0 e 0x1060
0000103f: 98 af 07              ld b32 $r15 D[$r10+0x1c]
00001042: a6 fb                 cmp b32 $r15 $r11
00001044: f4 0c 1c              bra a 0x1060
00001047: 98 a9 08              ld b32 $r9 D[$r10+0x20]
0000104a: a6 b9                 cmp b32 $r11 $r9
0000104c: f4 0c 14              bra a 0x1060
0000104f: 98 ae 04              ld b32 $r14 D[$r10+0x10]
00001052: bc bf f2              sub b32 $r15 $r11 $r15
00001055: b9 f9 00              not b32 $r9 $r15
00001058: a6 e9                 cmp b32 $r14 $r9
0000105a: f4 0c 06              bra a 0x1060
0000105d: bc fe b0              add b32 $r11 $r15 $r14
00001060: 98 a9 01            B ld b32 $r9 D[$r10+0x4]
00001063: 98 9a 02              ld b32 $r10 D[$r9+0x8]
00001066: bc ab a0              add b32 $r10 $r10 $r11
00001069: 7e 41 11 00           lcall 0x1141
0000106d: f8 00                 ret

0000106f: f4 30 fc           C  add $sp -0x4
00001072: 89 40 5f 00           mov $r9 0x5f40
00001076: f9 22                 mpush $r2
00001078: bf 99                 ld b32 $r9 D[$r9]
0000107a: 4a ff 00              mov $r10 0xff
0000107d: b3 94 00 78           bra b32 $r9 0x0 ne 0x10f5
00001081: 0c 01                 mov $r12 0x1
00001083: fe 4d 01              mov $r13 $sp
00001086: 8e e0 5e 00           mov $r14 0x5ee0
0000108a: 90 dd 0c              add b32 $r13 $r13 0xc
0000108d: b2 c2                 mov b32 $r2 $r12
0000108f: 01 02                 mov $r1 0x2
00001091: bd 04                 clear b32 $r0
00001093: 8a 00 d8 00           mov $r10 0xd800
00001097: 8b ec 5e 00           mov $r11 0x5eec
0000109b: bf ef               B ld b32 $r15 D[$r14]
0000109d: a0 d2                 st b32 D[$r13] $r2
0000109f: 98 f9 03              ld b32 $r9 D[$r15+0xc]
000010a2: b3 94 00 0b           bra b32 $r9 0x0 ne 0x10ad
000010a6: b5 fc 02              st b32 D[$r15+0x8] $r12
000010a9: 3e e9 10 00           lbra 0x10e9
000010ad: 98 f9 01            B ld b32 $r9 D[$r15+0x4]
000010b0: b3 90 01 18           bra b32 $r9 0x1 e 0x10c8
000010b4: b0 96 01              cmp b32 $r9 0x1
000010b7: f4 08 0b              bra b 0x10c2
000010ba: b3 94 02 1a           bra b32 $r9 0x2 ne 0x10d4
000010be: 3e ce 10 00           lbra 0x10ce
000010c2: a0 dc               B st b32 D[$r13] $r12
000010c4: 3e db 10 00           lbra 0x10db
000010c8: a0 d0               B st b32 D[$r13] $r0
000010ca: 3e db 10 00           lbra 0x10db
000010ce: a0 da               B st b32 D[$r13] $r10
000010d0: 3e db 10 00           lbra 0x10db
000010d4: 4a f3 00            B mov $r10 0xf3
000010d7: 3e f5 10 00           lbra 0x10f5
000010db: bf d9               B ld b32 $r9 D[$r13]
000010dd: b5 f9 02              st b32 D[$r15+0x8] $r9
000010e0: bf d9                 ld b32 $r9 D[$r13]
000010e2: b3 90 01 07           bra b32 $r9 0x1 e 0x10e9
000010e6: b5 f1 03              st b32 D[$r15+0xc] $r1
000010e9: 90 ee 04            B add b32 $r14 $r14 0x4
000010ec: a6 eb                 cmp b32 $r14 $r11
000010ee: f4 1b ad              bra ne 0x109b
000010f1: 3e f8 10 00           lbra 0x10f8
000010f5: fb 25 04            B mpopaddret $r2 0x4
000010f8: 7e 29 12 00         B lcall 0x1229
000010fc: df ed fe c3 ea        mov $r15 0xeac3feed
00001101: 89 40 5f 00           mov $r9 0x5f40
00001105: 4a f0 00              mov $r10 0xf0
00001108: a0 9f                 st b32 D[$r9] $r15
0000110a: 3e f5 10 00           lbra 0x10f5

0000110e: 8e 00 d0 00        C  mov $r14 0xd000
00001112: 8f 00 00 04           mov $r15 0x40000
00001116: ce e9 00            B iords $r9 I[$r14]
00001119: fd 9f 04              and $r9 $r15
0000111c: f4 0b fa              bra e 0x1116
0000111f: 89 00 d2 00           mov $r9 0xd200
00001123: f7 9b 00              iowrs I[$r9] $r11
00001126: b8 99 00 01 02        sub b32 $r9 $r9 0x100
0000112b: f7 9a 00              iowrs I[$r9] $r10
0000112e: 8e 00 d0 00           mov $r14 0xd000
00001132: 8f 00 00 08           mov $r15 0x80000
00001136: ce e9 00            B iords $r9 I[$r14]
00001139: fd 9f 04              and $r9 $r15
0000113c: f4 0b fa              bra e 0x1136
0000113f: f8 00                 ret

00001141: 8e 00 d0 00        C  mov $r14 0xd000
00001145: 8f 00 00 04           mov $r15 0x40000
00001149: ce e9 00            B iords $r9 I[$r14]
0000114c: fd 9f 04              and $r9 $r15
0000114f: f4 0b fa              bra e 0x1149
00001152: 89 00 00 01           mov $r9 0x10000
00001156: 8f 00 d1 00           mov $r15 0xd100
0000115a: ff a9 95              or $r9 $r10 $r9
0000115d: f7 f9 00              iowrs I[$r15] $r9
00001160: 8e 00 d0 00           mov $r14 0xd000
00001164: 8f 00 00 10           mov $r15 0x100000
00001168: ce e9 00            B iords $r9 I[$r14]
0000116b: fd 9f 04              and $r9 $r15
0000116e: f4 0b fa              bra e 0x1168
00001171: 8f 00 d4 00           mov $r15 0xd400
00001175: ce f9 00            B iords $r9 I[$r15]
00001178: 33 90 00 fd           bra b8 $r9 0x0 e 0x1175
0000117c: 8f 00 00 10           mov $r15 0x100000
00001180: 89 00 d4 00           mov $r9 0xd400
00001184: f7 9f 00              iowrs I[$r9] $r15
00001187: 8a 00 d5 00           mov $r10 0xd500
0000118b: ce aa 00              iords $r10 I[$r10]
0000118e: 8f 00 00 08           mov $r15 0x80000
00001192: f7 9f 00              iowrs I[$r9] $r15
00001195: f8 00                 ret

00001197: 18 ac 03           C  ld b8 $r12 D[$r10+0x3]
0000119a: 3f ae                 ld b8 $r14 D[$r10]
0000119c: 18 ad 01              ld b8 $r13 D[$r10+0x1]
0000119f: 18 aa 02              ld b8 $r10 D[$r10+0x2]
000011a2: 33 b0 00 10           bra b8 $r11 0x0 e 0x11b2
000011a6: 32 d9                 mov b8 $r9 $r13
000011a8: 32 ef                 mov b8 $r15 $r14
000011aa: 32 ad                 mov b8 $r13 $r10
000011ac: 32 ca                 mov b8 $r10 $r12
000011ae: 3e b8 11 00           lbra 0x11b8
000011b2: 32 a9               B mov b8 $r9 $r10
000011b4: 32 cf                 mov b8 $r15 $r12
000011b6: 32 ea                 mov b8 $r10 $r14
000011b8: c4 ae ff            B and $r14 $r10 0xff
000011bb: b6 f4 18              shl b32 $r15 0x18
000011be: c4 da ff              and $r10 $r13 0xff
000011c1: f0 94 ff              and $r9 0xff
000011c4: b6 a4 08              shl b32 $r10 0x8
000011c7: b6 94 10              shl b32 $r9 0x10
000011ca: fd f9 05              or $r15 $r9
000011cd: fd fe 05              or $r15 $r14
000011d0: ff fa a5              or $r10 $r15 $r10
000011d3: f8 00                 ret

000011d5: 95 a9 18           C  shr b32 $r9 $r10 0x18
000011d8: 95 af 10              shr b32 $r15 $r10 0x10
000011db: 95 ae 08              shr b32 $r14 $r10 0x8
000011de: 33 c0 00 15           bra b8 $r12 0x0 e 0x11f3
000011e2: 20 b9                 st b8 D[$r11] $r9
000011e4: 32 f9                 mov b8 $r9 $r15
000011e6: 35 b9 01              st b8 D[$r11+0x1] $r9
000011e9: 32 e9                 mov b8 $r9 $r14
000011eb: 35 ba 03              st b8 D[$r11+0x3] $r10
000011ee: 35 b9 02              st b8 D[$r11+0x2] $r9
000011f1: f8 00                 ret
000011f3: 35 b9 03            B st b8 D[$r11+0x3] $r9
000011f6: 32 f9                 mov b8 $r9 $r15
000011f8: 35 b9 02              st b8 D[$r11+0x2] $r9
000011fb: 32 e9                 mov b8 $r9 $r14
000011fd: 20 ba                 st b8 D[$r11] $r10
000011ff: 35 b9 01              st b8 D[$r11+0x1] $r9
00001202: f8 00                 ret

00001204: d9 01 04 01 04     C  mov $r9 0x4010401
00001209: a6 a9                 cmp b32 $r10 $r9
0000120b: f4 0b 1a              bra e 0x1225
0000120e: d9 11 04 11 04        mov $r9 0x4110411
00001213: a6 a9                 cmp b32 $r10 $r9
00001215: f4 0b 10              bra e 0x1225
00001218: 89 01 00 01           mov $r9 0x10001
0000121c: a6 a9                 cmp b32 $r10 $r9
0000121e: f4 0b 07              bra e 0x1225
00001221: 3d a4                 clear b8 $r10
00001223: f8 00                 ret
00001225: 0a 01               B mov $r10 0x1
00001227: f8 00                 ret

00001229: 8f 00 12 7a        C  mov $r15 0x7a1200
0000122d: 89 60 5d 00           mov $r9 0x5d60
00001231: a0 9f                 st b32 D[$r9] $r15
00001233: f8 00                 ret

00001235: 49 f9 00           C  mov $r9 0xf9
00001238: b3 b9 00 86 00        bra b32 $r11 0x0 e 0x12be
0000123d: bd 94                 clear b32 $r9
0000123f: a0 b9                 st b32 D[$r11] $r9
00001241: b3 a0 10 75           bra b32 $r10 0x10 e 0x12b6
00001245: b0 a6 10              cmp b32 $r10 0x10
00001248: f4 0c 2b              bra a 0x1273
0000124b: b0 a6 0c              cmp b32 $r10 0xc
0000124e: f4 0c 13              bra a 0x1261
00001251: 09 20                 mov $r9 0x20
00001253: b0 a6 0b              cmp b32 $r10 0xb
00001256: f4 18 63              bra ae 0x12b9
00001259: b3 a4 0a 3e           bra b32 $r10 0xa ne 0x1297
0000125d: 3e a4 12 00           lbra 0x12a4
00001261: 09 40               B mov $r9 0x40
00001263: b3 a0 0e 56           bra b32 $r10 0xe e 0x12b9
00001267: 09 60                 mov $r9 0x60
00001269: b0 a6 0e              cmp b32 $r10 0xe
0000126c: f4 0c 4d              bra a 0x12b9
0000126f: 3e b0 12 00           lbra 0x12b0
00001273: b0 a6 16            B cmp b32 $r10 0x16
00001276: f4 0c 11              bra a 0x1287
00001279: b0 a6 15              cmp b32 $r10 0x15
0000127c: f4 18 28              bra ae 0x12a4
0000127f: b3 a4 14 18           bra b32 $r10 0x14 ne 0x1297
00001283: 3e 9e 12 00           lbra 0x129e
00001287: b3 a0 18 1d         B bra b32 $r10 0x18 e 0x12a4
0000128b: 09 0e                 mov $r9 0xe
0000128d: b0 a6 18              cmp b32 $r10 0x18
00001290: f4 08 29              bra b 0x12b9
00001293: b3 a0 19 17           bra b32 $r10 0x19 e 0x12aa
00001297: 49 f7 00            B mov $r9 0xf7
0000129a: 3e be 12 00           lbra 0x12be
0000129e: 09 08               B mov $r9 0x8
000012a0: 3e b9 12 00           lbra 0x12b9
000012a4: 09 10               B mov $r9 0x10
000012a6: 3e b9 12 00           lbra 0x12b9
000012aa: 09 11               B mov $r9 0x11
000012ac: 3e b9 12 00           lbra 0x12b9
000012b0: 09 30               B mov $r9 0x30
000012b2: 3e b9 12 00           lbra 0x12b9
000012b6: 49 80 00            B mov $r9 0x80
000012b9: a0 b9               B st b32 D[$r11] $r9
000012bb: 49 f0 00              mov $r9 0xf0
000012be: b2 9a               B mov b32 $r10 $r9
000012c0: f8 00                 ret

000012c2: f4 30 fc           C  add $sp -0x4
000012c5: f9 32                 mpush $r3
000012c7: bd f4                 clear b32 $r15
000012c9: fe 49 01              mov $r9 $sp
000012cc: 90 99 10              add b32 $r9 $r9 0x10
000012cf: a0 9f                 st b32 D[$r9] $r15
000012d1: b2 a0                 mov b32 $r0 $r10
000012d3: b2 b1                 mov b32 $r1 $r11
000012d5: b2 c2                 mov b32 $r2 $r12
000012d7: b3 b0 00 06           bra b32 $r11 0x0 e 0x12dd
000012db: a0 bf                 st b32 D[$r11] $r15
000012dd: b3 20 00 08         B bra b32 $r2 0x0 e 0x12e5
000012e1: bd 94                 clear b32 $r9
000012e3: a0 29                 st b32 D[$r2] $r9
000012e5: fe 43 01            B mov $r3 $sp
000012e8: b2 0a                 mov b32 $r10 $r0
000012ea: 90 33 10              add b32 $r3 $r3 0x10
000012ed: b2 3b                 mov b32 $r11 $r3
000012ef: 7e 35 12 00           lcall 0x1235
000012f3: b3 ae f0 00 2d        bra b32 $r10 0xf0 ne 0x1320
000012f8: 0f 0a                 mov $r15 0xa
000012fa: b3 00 15 12           bra b32 $r0 0x15 e 0x130c
000012fe: 0f 0c                 mov $r15 0xc
00001300: b3 00 16 0c           bra b32 $r0 0x16 e 0x130c
00001304: 0f 18                 mov $r15 0x18
00001306: b3 00 0b 06           bra b32 $r0 0xb e 0x130c
0000130a: bf 3f                 ld b32 $r15 D[$r3]
0000130c: b3 10 00 0e         B bra b32 $r1 0x0 e 0x131a
00001310: fe 49 01              mov $r9 $sp
00001313: 90 99 10              add b32 $r9 $r9 0x10
00001316: bf 99                 ld b32 $r9 D[$r9]
00001318: a0 19                 st b32 D[$r1] $r9
0000131a: b3 20 00 06         B bra b32 $r2 0x0 e 0x1320
0000131e: a0 2f                 st b32 D[$r2] $r15
00001320: fb 35 04            B mpopaddret $r3 0x4

00001323: f4 30 fc           C  add $sp -0x4
00001326: f9 32                 mpush $r3
00001328: b2 b0                 mov b32 $r0 $r11
0000132a: b2 c2                 mov b32 $r2 $r12
0000132c: b2 d1                 mov b32 $r1 $r13
0000132e: b2 e3                 mov b32 $r3 $r14
00001330: b3 c9 00 a5 00        bra b32 $r12 0x0 e 0x13d5
00001335: b3 d9 00 a0 00        bra b32 $r13 0x0 e 0x13d5
0000133a: bd 94                 clear b32 $r9
0000133c: a0 c9                 st b32 D[$r12] $r9
0000133e: a0 d9                 st b32 D[$r13] $r9
00001340: fe 4b 01              mov $r11 $sp
00001343: bd c4                 clear b32 $r12
00001345: 90 bb 10              add b32 $r11 $r11 0x10
00001348: a0 b9                 st b32 D[$r11] $r9
0000134a: 7e c2 12 00           lcall 0x12c2
0000134e: b3 af f0 00 8a 00     bra b32 $r10 0xf0 ne 0x13d8
00001354: b3 0a 80 4c 69        bra b32 $r0 0x4c80 e 0x13bd
00001359: b1 06 80 4c           cmp b32 $r0 0x4c80
0000135d: f4 0c 2b              bra a 0x1388
00001360: b3 0a 00 48 50        bra b32 $r0 0x4800 e 0x13b0
00001365: b1 06 00 48           cmp b32 $r0 0x4800
00001369: f4 0c 11              bra a 0x137a
0000136c: b3 0a 00 42 44        bra b32 $r0 0x4200 e 0x13b0
00001371: b3 0e 00 44 64        bra b32 $r0 0x4400 ne 0x13d5
00001376: 3e b7 13 00           lbra 0x13b7
0000137a: b3 0a 00 4a 36      B bra b32 $r0 0x4a00 e 0x13b0
0000137f: b3 0e 00 4c 56        bra b32 $r0 0x4c00 ne 0x13d5
00001384: 3e bd 13 00           lbra 0x13bd
00001388: b3 0a 00 50 28      B bra b32 $r0 0x5000 e 0x13b0
0000138d: b1 06 00 50           cmp b32 $r0 0x5000
00001391: f4 0c 11              bra a 0x13a2
00001394: b3 0a 00 4d 23        bra b32 $r0 0x4d00 e 0x13b7
00001399: b3 0e 00 4e 3c        bra b32 $r0 0x4e00 ne 0x13d5
0000139e: 3e b0 13 00           lbra 0x13b0
000013a2: b3 0a 00 52 1b      B bra b32 $r0 0x5200 e 0x13bd
000013a7: b3 0e 80 52 2e        bra b32 $r0 0x5280 ne 0x13d5
000013ac: 3e bd 13 00           lbra 0x13bd
000013b0: 49 80 00            B mov $r9 0x80
000013b3: 3e bf 13 00           lbra 0x13bf
000013b7: 09 40               B mov $r9 0x40
000013b9: 3e bf 13 00           lbra 0x13bf
000013bd: 09 20               B mov $r9 0x20
000013bf: a0 19               B st b32 D[$r1] $r9
000013c1: a0 20                 st b32 D[$r2] $r0
000013c3: b3 30 00 15           bra b32 $r3 0x0 e 0x13d8
000013c7: fe 49 01              mov $r9 $sp
000013ca: 90 99 10              add b32 $r9 $r9 0x10
000013cd: bf 99                 ld b32 $r9 D[$r9]
000013cf: a0 39                 st b32 D[$r3] $r9
000013d1: 3e d8 13 00           lbra 0x13d8
000013d5: 4a f9 00            B mov $r10 0xf9
000013d8: fb 35 04            B mpopaddret $r3 0x4

000013db: b3 a0 00 0f        C  bra b32 $r10 0x0 e 0x13ea
000013df: b3 b0 00 0b           bra b32 $r11 0x0 e 0x13ea
000013e3: 4a f0 00              mov $r10 0xf0
000013e6: b3 c4 00 07           bra b32 $r12 0x0 ne 0x13ed
000013ea: 4a f9 00            B mov $r10 0xf9
000013ed: f8 00               B ret

000013ef: b3 a0 00 0c        C  bra b32 $r10 0x0 e 0x13fb
000013f3: 3d b4                 clear b8 $r11
000013f5: 0c 08                 mov $r12 0x8
000013f7: 7e bc 1c 00           lcall 0x1cbc
000013fb: f8 00               B ret

000013fd: 4b 14 01           C  mov $r11 0x114
00001400: 0c 01                 mov $r12 0x1
00001402: 7e f9 0f 00           lcall 0xff9
00001406: f8 00                 ret

00001408: bd 94              C  clear b32 $r9
0000140a: f4 30 fc              add $sp -0x4
0000140d: f9 52                 mpush $r5
0000140f: b2 a4                 mov b32 $r4 $r10
00001411: b2 c3                 mov b32 $r3 $r12
00001413: b2 ba                 mov b32 $r10 $r11
00001415: 32 d5                 mov b8 $r5 $r13
00001417: b2 e0                 mov b32 $r0 $r14
00001419: fe 41 01              mov $r1 $sp
0000141c: 90 11 18              add b32 $r1 $r1 0x18
0000141f: a0 19                 st b32 D[$r1] $r9
00001421: b2 1b                 mov b32 $r11 $r1
00001423: 7e 35 12 00           lcall 0x1235
00001427: b2 a2                 mov b32 $r2 $r10
00001429: b3 ae f0 00 5f        bra b32 $r10 0xf0 ne 0x1488
0000142e: bf 19                 ld b32 $r9 D[$r1]
00001430: 94 3f 08              shl b32 $r15 $r3 0x8
00001433: b2 0e                 mov b32 $r14 $r0
00001435: f1 f4 ff ff           and $r15 0xffff
00001439: f0 94 ff              and $r9 0xff
0000143c: b6 94 10              shl b32 $r9 0x10
0000143f: ff f9 b5              or $r11 $r15 $r9
00001442: d9 e1 3f a5 b2        mov $r9 0xb2a53fe1
00001447: a6 09                 cmp b32 $r0 $r9
00001449: f4 0b 17              bra e 0x1460
0000144c: d9 d1 c0 3f e1        mov $r9 0xe13fc0d1
00001451: a6 09                 cmp b32 $r0 $r9
00001453: f4 1b 32              bra ne 0x1485
00001456: ff e0 06              xor $r0 $r14 $r0
00001459: f0 b5 01              or $r11 0x1
0000145c: 3e 63 14 00           lbra 0x1463
00001460: ff e0 06            B xor $r0 $r14 $r0
00001463: d9 00 00 00 80      B mov $r9 0x80000000
00001468: ff b9 c5              or $r12 $r11 $r9
0000146b: 33 50 00 0d           bra b8 $r5 0x0 e 0x1478
0000146f: b2 4a                 mov b32 $r10 $r4
00001471: 4b 08 01              mov $r11 0x108
00001474: 3e 7d 14 00           lbra 0x147d
00001478: b2 4a               B mov b32 $r10 $r4
0000147a: 4b 04 40              mov $r11 0x4004
0000147d: 7e f9 0f 00         B lcall 0xff9
00001481: b3 00 00 07           bra b32 $r0 0x0 e 0x1488
00001485: 42 ff 00            B mov $r2 0xff
00001488: b2 2a               B mov b32 $r10 $r2
0000148a: fb 55 04              mpopaddret $r5 0x4

0000148d: f9 32              C  mpush $r3
0000148f: b2 a2                 mov b32 $r2 $r10
00001491: 40 f9 00              mov $r0 0xf9
00001494: b3 a9 00 60 01        bra b32 $r10 0x0 e 0x15f4
00001499: bd 04                 clear b32 $r0
0000149b: 81 60 5d 00           mov $r1 0x5d60
0000149f: bf 19               B ld b32 $r9 D[$r1]
000014a1: b2 2a                 mov b32 $r10 $r2
000014a3: 4b 14 01              mov $r11 0x114
000014a6: a6 09                 cmp b32 $r0 $r9
000014a8: f4 0d 0a              bra be 0x14b2
000014ab: 40 f5 00              mov $r0 0xf5
000014ae: 3e f4 15 00           lbra 0x15f4
000014b2: 7e 38 10 00         B lcall 0x1038
000014b6: f0 a4 01              and $r10 0x1
000014b9: 33 ad 00 3f 01        bra b8 $r10 0x0 ne 0x15f8
000014be: 90 00 01              add b32 $r0 $r0 0x1
000014c1: 3e 9f 14 00           lbra 0x149f
000014c5: 3d 94               B clear b8 $r9
000014c7: 4b 48 01              mov $r11 0x148
000014ca: 20 f9                 st b8 D[$r15] $r9
000014cc: b2 2a                 mov b32 $r10 $r2
000014ce: 7e 38 10 00           lcall 0x1038
000014d2: b2 a0                 mov b32 $r0 $r10
000014d4: 7e 04 12 00           lcall 0x1204
000014d8: 33 a9 00 19 01        bra b8 $r10 0x0 e 0x15f1
000014dd: 89 44 5f 00           mov $r9 0x5f44
000014e1: 4b 4c 01              mov $r11 0x14c
000014e4: a0 90                 st b32 D[$r9] $r0
000014e6: b2 2a                 mov b32 $r10 $r2
000014e8: 7e 38 10 00           lcall 0x1038
000014ec: b2 2a                 mov b32 $r10 $r2
000014ee: bd b4                 clear b32 $r11
000014f0: 7e 38 10 00           lcall 0x1038
000014f4: 0c ff                 mov $r12 -0x1
000014f6: a6 ac                 cmp b32 $r10 $r12
000014f8: f4 0b 13              bra e 0x150b
000014fb: bd b4                 clear b32 $r11
000014fd: b2 2a                 mov b32 $r10 $r2
000014ff: 7e f9 0f 00           lcall 0xff9
00001503: b2 2a                 mov b32 $r10 $r2
00001505: bd b4                 clear b32 $r11
00001507: 7e 38 10 00           lcall 0x1038
0000150b: b2 2a               B mov b32 $r10 $r2
0000150d: 4b 00 01              mov $r11 0x100
00001510: 0c 02                 mov $r12 0x2
00001512: bd 04                 clear b32 $r0
00001514: 7e f9 0f 00           lcall 0xff9
00001518: 81 60 5d 00           mov $r1 0x5d60
0000151c: b2 2a               B mov b32 $r10 $r2
0000151e: 4b 00 01              mov $r11 0x100
00001521: 90 00 01              add b32 $r0 $r0 0x1
00001524: 7e 38 10 00           lcall 0x1038
00001528: f0 a4 02              and $r10 0x2
0000152b: f4 1b 10              bra ne 0x153b
0000152e: 40 f0 00              mov $r0 0xf0
00001531: bd 14                 clear b32 $r1
00001533: 83 60 5d 00           mov $r3 0x5d60
00001537: 3e 47 15 00           lbra 0x1547
0000153b: bf 19               B ld b32 $r9 D[$r1]
0000153d: a6 09                 cmp b32 $r0 $r9
0000153f: f5 0c b2 00           bra a 0x15f1
00001543: 3e 1c 15 00           lbra 0x151c
00001547: b2 2a               B mov b32 $r10 $r2
00001549: 4b 0c 01              mov $r11 0x10c
0000154c: 90 11 01              add b32 $r1 $r1 0x1
0000154f: 7e 38 10 00           lcall 0x1038
00001553: c4 a9 01              and $r9 $r10 0x1
00001556: f5 1b 84 00           bra ne 0x15da
0000155a: dc 00 00 00 01        mov $r12 0x1000000
0000155f: ff ac 94              and $r9 $r10 $r12
00001562: f4 1b 09              bra ne 0x156b
00001565: bd c4                 clear b32 $r12
00001567: 3e 6e 15 00           lbra 0x156e
0000156b: 40 fc 00            B mov $r0 0xfc
0000156e: df 00 00 00 02      B mov $r15 0x2000000
00001573: ff af 94              and $r9 $r10 $r15
00001576: f4 0b 09              bra e 0x157f
00001579: fd cf 05              or $r12 $r15
0000157c: 40 fc 00              mov $r0 0xfc
0000157f: 01 02               B mov $r1 0x2
00001581: b0 16 02              cmp b32 $r1 0x2
00001584: f4 0c 6d              bra a 0x15f1
00001587: df 00 00 00 04        mov $r15 0x4000000
0000158c: ff af 94              and $r9 $r10 $r15
0000158f: f4 0b 09              bra e 0x1598
00001592: fd cf 05              or $r12 $r15
00001595: 40 fc 00              mov $r0 0xfc
00001598: df 00 00 00 08      B mov $r15 0x8000000
0000159d: ff af 94              and $r9 $r10 $r15
000015a0: f4 0b 09              bra e 0x15a9
000015a3: fd cf 05              or $r12 $r15
000015a6: 40 fc 00              mov $r0 0xfc
000015a9: b3 c0 00 0d         B bra b32 $r12 0x0 e 0x15b6
000015ad: b2 2a                 mov b32 $r10 $r2
000015af: 4b 0c 01              mov $r11 0x10c
000015b2: 7e f9 0f 00           lcall 0xff9
000015b6: 4f ff 00            B mov $r15 0xff
000015b9: b3 0e f0 00 2c        bra b32 $r0 0xf0 ne 0x15e5
000015be: 90 19 02              add b32 $r9 $r1 0x2
000015c1: b2 0f                 mov b32 $r15 $r0
000015c3: b3 fa f0 00 0f        bra b32 $r15 0xf0 e 0x15d2
000015c8: b2 f9                 mov b32 $r9 $r15
000015ca: b2 0f                 mov b32 $r15 $r0
000015cc: b2 90                 mov b32 $r0 $r9
000015ce: 3e e5 15 00           lbra 0x15e5
000015d2: b3 94 04 1f         B bra b32 $r9 0x4 ne 0x15f1
000015d6: 3e ea 15 00           lbra 0x15ea
000015da: bf 39               B ld b32 $r9 D[$r3]
000015dc: a6 19                 cmp b32 $r1 $r9
000015de: f4 0c 13              bra a 0x15f1
000015e1: 3e 47 15 00           lbra 0x1547
000015e5: b3 0e f0 00 07      B bra b32 $r0 0xf0 ne 0x15ec
000015ea: b2 f0               B mov b32 $r0 $r15
000015ec: b3 0a f0 00 08      B bra b32 $r0 0xf0 e 0x15f4
000015f1: 40 ff 00            B mov $r0 0xff
000015f4: b2 0a               B mov b32 $r10 $r0
000015f6: fb 31                 mpopret $r3
000015f8: 8f 64 5d 00         B mov $r15 0x5d64
000015fc: 3f f9                 ld b8 $r9 D[$r15]
000015fe: 33 9d 00 c7 fe        bra b8 $r9 0x0 ne 0x14c5
00001603: 3e 0b 15 00           lbra 0x150b

00001607: b3 a0 00 15        C  bra b32 $r10 0x0 e 0x161c
0000160b: 98 aa 02              ld b32 $r10 D[$r10+0x8]
0000160e: db 00 00 00 80        mov $r11 0x80000000
00001613: b8 aa 34 01 00        add b32 $r10 $r10 0x134
00001618: 7e 0e 11 00           lcall 0x110e
0000161c: f8 00               B ret

0000161e: f9 22              C  mpush $r2
00001620: b2 a1                 mov b32 $r1 $r10
00001622: bd 04                 clear b32 $r0
00001624: 82 60 5d 00           mov $r2 0x5d60
00001628: b2 1a               B mov b32 $r10 $r1
0000162a: 4b 0c 01              mov $r11 0x10c
0000162d: 7e 38 10 00           lcall 0x1038
00001631: bf 29                 ld b32 $r9 D[$r2]
00001633: f0 a4 01              and $r10 0x1
00001636: a6 09                 cmp b32 $r0 $r9
00001638: f4 0d 0a              bra be 0x1642
0000163b: 42 f5 00              mov $r2 0xf5
0000163e: 3e 83 16 00           lbra 0x1683
00001642: b3 a0 00 5b         B bra b32 $r10 0x0 e 0x169d
00001646: 90 00 01              add b32 $r0 $r0 0x1
00001649: 3e 28 16 00           lbra 0x1628
0000164d: b3 00 0b 16         B bra b32 $r0 0xb e 0x1663
00001651: b2 1a               B mov b32 $r10 $r1
00001653: 4b 10 40              mov $r11 0x4010
00001656: 90 00 01              add b32 $r0 $r0 0x1
00001659: 7e 38 10 00           lcall 0x1038
0000165d: f0 a4 01              and $r10 0x1
00001660: f4 0b ed              bra e 0x164d
00001663: b2 1a               B mov b32 $r10 $r1
00001665: 4b 08 40              mov $r11 0x4008
00001668: 7e 38 10 00           lcall 0x1038
0000166c: c4 a9 01              and $r9 $r10 0x1
0000166f: f4 0b 0a              bra e 0x1679
00001672: 42 f7 00              mov $r2 0xf7
00001675: 3e 83 16 00           lbra 0x1683
00001679: 95 a9 08            B shr b32 $r9 $r10 0x8
0000167c: 33 90 00 07           bra b8 $r9 0x0 e 0x1683
00001680: 42 ff 00              mov $r2 0xff
00001683: b3 10 00 16         B bra b32 $r1 0x0 e 0x1699
00001687: 98 1a 01              ld b32 $r10 D[$r1+0x4]
0000168a: 7e 07 16 00           lcall 0x1607
0000168e: b2 1a                 mov b32 $r10 $r1
00001690: 4b 10 40              mov $r11 0x4010
00001693: 0c 01                 mov $r12 0x1
00001695: 7e f9 0f 00           lcall 0xff9
00001699: b2 2a               B mov b32 $r10 $r2
0000169b: fb 21                 mpopret $r2
0000169d: 42 f0 00            B mov $r2 0xf0
000016a0: bd 04                 clear b32 $r0
000016a2: 3e 51 16 00           lbra 0x1651

000016a6: f9 12              C  mpush $r1
000016a8: b2 a0                 mov b32 $r0 $r10
000016aa: b2 b1                 mov b32 $r1 $r11
000016ac: b3 a0 00 22           bra b32 $r10 0x0 e 0x16ce
000016b0: 98 aa 01              ld b32 $r10 D[$r10+0x4]
000016b3: 7e 07 16 00           lcall 0x1607
000016b7: b3 1a ff 00 17        bra b32 $r1 0xff e 0x16ce
000016bc: b2 0a                 mov b32 $r10 $r0
000016be: 4b 40 01              mov $r11 0x140
000016c1: bd c4                 clear b32 $r12
000016c3: 7e f9 0f 00           lcall 0xff9
000016c7: 4a f0 00              mov $r10 0xf0
000016ca: 3e d1 16 00           lbra 0x16d1
000016ce: 4a f9 00            B mov $r10 0xf9
000016d1: fb 11               B mpopret $r1

000016d3: f9 32              C  mpush $r3
000016d5: b2 b2                 mov b32 $r2 $r11
000016d7: b2 c1                 mov b32 $r1 $r12
000016d9: 32 d3                 mov b8 $r3 $r13
000016db: b2 a0                 mov b32 $r0 $r10
000016dd: b2 cb                 mov b32 $r11 $r12
000016df: 7e a6 16 00           lcall 0x16a6
000016e3: b3 ae f0 00 14        bra b32 $r10 0xf0 ne 0x16f7
000016e8: b4 e0 05              ld b32 $r14 D[$sp+0x14]
000016eb: b2 0a                 mov b32 $r10 $r0
000016ed: b2 2b                 mov b32 $r11 $r2
000016ef: b2 1c                 mov b32 $r12 $r1
000016f1: 32 3d                 mov b8 $r13 $r3
000016f3: 7e 08 14 00           lcall 0x1408
000016f7: fb 31               B mpopret $r3

000016f9: bc cb c0           C  add b32 $r12 $r12 $r11
000016fc: a6 cb                 cmp b32 $r12 $r11
000016fe: f4 18 10              bra ae 0x170e
00001701: 8a fa 5e 00           mov $r10 0x5efa
00001705: 7e ba 1c 00           lcall 0x1cba
00001709: 4a f7 00              mov $r10 0xf7
0000170c: f8 00                 ret
0000170e: a0 ac               B st b32 D[$r10] $r12
00001710: 4a f0 00              mov $r10 0xf0
00001713: f8 00                 ret

00001715: f4 30 f4           C  add $sp -0xc
00001718: f9 62                 mpush $r6
0000171a: b2 d5                 mov b32 $r5 $r13
0000171c: b2 e3                 mov b32 $r3 $r14
0000171e: b2 b0                 mov b32 $r0 $r11
00001720: b2 c1                 mov b32 $r1 $r12
00001722: b2 a6                 mov b32 $r6 $r10
00001724: b2 db                 mov b32 $r11 $r13
00001726: b2 ec                 mov b32 $r12 $r14
00001728: 7e db 13 00           lcall 0x13db
0000172c: b2 a2                 mov b32 $r2 $r10
0000172e: b3 af f0 00 ce 00     bra b32 $r10 0xf0 ne 0x17fc
00001734: bd 94                 clear b32 $r9
00001736: b2 0a                 mov b32 $r10 $r0
00001738: b2 1b                 mov b32 $r11 $r1
0000173a: fe 40 01              mov $r0 $sp
0000173d: fe 41 01              mov $r1 $sp
00001740: 90 00 20              add b32 $r0 $r0 0x20
00001743: 90 11 24              add b32 $r1 $r1 0x24
00001746: a0 09                 st b32 D[$r0] $r9
00001748: a0 19                 st b32 D[$r1] $r9
0000174a: b2 1c                 mov b32 $r12 $r1
0000174c: b2 0d                 mov b32 $r13 $r0
0000174e: bd e4                 clear b32 $r14
00001750: 7e 23 13 00           lcall 0x1323
00001754: b2 a2                 mov b32 $r2 $r10
00001756: b3 af f0 00 a6 00     bra b32 $r10 0xf0 ne 0x17fc
0000175c: bf 09                 ld b32 $r9 D[$r0]
0000175e: a6 93                 cmp b32 $r9 $r3
00001760: f5 08 99 00           bra b 0x17f9
00001764: bf 11                 ld b32 $r1 D[$r1]
00001766: 34 90 2c              ld b8 $r9 D[$sp+0x2c]
00001769: fe 4a 01              mov $r10 $sp
0000176c: 90 aa 1c              add b32 $r10 $r10 0x1c
0000176f: a0 a1                 st b32 D[$r10] $r1
00001771: 94 31 02              shl b32 $r1 $r3 0x2
00001774: 33 94 00 0c           bra b8 $r9 0x0 ne 0x1780
00001778: b2 a4                 mov b32 $r4 $r10
0000177a: bd 04                 clear b32 $r0
0000177c: 3e ed 17 00           lbra 0x17ed
00001780: bc 51 00            B add b32 $r0 $r5 $r1
00001783: b2 a4                 mov b32 $r4 $r10
00001785: 3e b0 17 00           lbra 0x17b0
00001789: bf 4b               B ld b32 $r11 D[$r4]
0000178b: 92 00 04              sub b32 $r0 $r0 0x4
0000178e: 92 11 04              sub b32 $r1 $r1 0x4
00001791: 7e 38 10 00           lcall 0x1038
00001795: bf 4b                 ld b32 $r11 D[$r4]
00001797: b2 a3                 mov b32 $r3 $r10
00001799: 0c 04                 mov $r12 0x4
0000179b: b2 4a                 mov b32 $r10 $r4
0000179d: 7e f9 16 00           lcall 0x16f9
000017a1: b3 ae f0 00 38        bra b32 $r10 0xf0 ne 0x17d9
000017a6: b2 3a                 mov b32 $r10 $r3
000017a8: b2 0b                 mov b32 $r11 $r0
000017aa: 0c 01                 mov $r12 0x1
000017ac: 7e d5 11 00           lcall 0x11d5
000017b0: b2 6a               B mov b32 $r10 $r6
000017b2: b0 16 03              cmp b32 $r1 0x3
000017b5: f4 0c d4              bra a 0x1789
000017b8: b0 16 03              cmp b32 $r1 0x3
000017bb: f4 0c 3e              bra a 0x17f9
000017be: 3e fc 17 00           lbra 0x17fc
000017c2: bf 4b               B ld b32 $r11 D[$r4]
000017c4: 7e 38 10 00           lcall 0x1038
000017c8: bf 4b                 ld b32 $r11 D[$r4]
000017ca: b2 a3                 mov b32 $r3 $r10
000017cc: 0c 04                 mov $r12 0x4
000017ce: b2 4a                 mov b32 $r10 $r4
000017d0: 7e f9 16 00           lcall 0x16f9
000017d4: b3 aa f0 00 0b        bra b32 $r10 0xf0 e 0x17df
000017d9: b2 a2               B mov b32 $r2 $r10
000017db: 3e fc 17 00           lbra 0x17fc
000017df: bc 50 b0            B add b32 $r11 $r5 $r0
000017e2: b2 3a                 mov b32 $r10 $r3
000017e4: 90 00 04              add b32 $r0 $r0 0x4
000017e7: 3d c4                 clear b8 $r12
000017e9: 7e d5 11 00           lcall 0x11d5
000017ed: b2 6a               B mov b32 $r10 $r6
000017ef: a6 01                 cmp b32 $r0 $r1
000017f1: f4 08 d1              bra b 0x17c2
000017f4: a6 01                 cmp b32 $r0 $r1
000017f6: f4 0b 06              bra e 0x17fc
000017f9: 42 ff 00            B mov $r2 0xff
000017fc: b2 2a               B mov b32 $r10 $r2
000017fe: fb 65 0c              mpopaddret $r6 0xc

00001801: f4 30 f0           C  add $sp -0x10
00001804: f9 72                 mpush $r7
00001806: b2 d5                 mov b32 $r5 $r13
00001808: b2 e3                 mov b32 $r3 $r14
0000180a: b2 b0                 mov b32 $r0 $r11
0000180c: b2 c1                 mov b32 $r1 $r12
0000180e: b2 a6                 mov b32 $r6 $r10
00001810: b2 db                 mov b32 $r11 $r13
00001812: b2 ec                 mov b32 $r12 $r14
00001814: 7e db 13 00           lcall 0x13db
00001818: b2 a2                 mov b32 $r2 $r10
0000181a: b3 af f0 00 1d 01     bra b32 $r10 0xf0 ne 0x1937
00001820: bd 94                 clear b32 $r9
00001822: b2 0a                 mov b32 $r10 $r0
00001824: b2 1b                 mov b32 $r11 $r1
00001826: fe 40 01              mov $r0 $sp
00001829: fe 41 01              mov $r1 $sp
0000182c: 90 00 28              add b32 $r0 $r0 0x28
0000182f: 90 11 24              add b32 $r1 $r1 0x24
00001832: a0 09                 st b32 D[$r0] $r9
00001834: a0 19                 st b32 D[$r1] $r9
00001836: fe 44 01              mov $r4 $sp
00001839: b2 1d                 mov b32 $r13 $r1
0000183b: 90 44 2c              add b32 $r4 $r4 0x2c
0000183e: b2 0e                 mov b32 $r14 $r0
00001840: a0 49                 st b32 D[$r4] $r9
00001842: b2 4c                 mov b32 $r12 $r4
00001844: 7e 23 13 00           lcall 0x1323
00001848: b2 a2                 mov b32 $r2 $r10
0000184a: b3 af f0 00 ed 00     bra b32 $r10 0xf0 ne 0x1937
00001850: bf 19                 ld b32 $r9 D[$r1]
00001852: bf 07                 ld b32 $r7 D[$r0]
00001854: a6 93                 cmp b32 $r9 $r3
00001856: f5 08 de 00           bra b 0x1934
0000185a: bf 44                 ld b32 $r4 D[$r4]
0000185c: 34 90 34              ld b8 $r9 D[$sp+0x34]
0000185f: fe 4a 01              mov $r10 $sp
00001862: 90 aa 20              add b32 $r10 $r10 0x20
00001865: a0 a4                 st b32 D[$r10] $r4
00001867: 94 31 02              shl b32 $r1 $r3 0x2
0000186a: 33 94 00 0c           bra b8 $r9 0x0 ne 0x1876
0000186e: b2 a4                 mov b32 $r4 $r10
00001870: bd 04                 clear b32 $r0
00001872: 3e db 18 00           lbra 0x18db
00001876: 92 19 04            B sub b32 $r9 $r1 0x4
00001879: b2 a4                 mov b32 $r4 $r10
0000187b: bc 59 00              add b32 $r0 $r5 $r9
0000187e: 3e a6 18 00           lbra 0x18a6
00001882: 7e 97 11 00         B lcall 0x1197
00001886: bf 4b                 ld b32 $r11 D[$r4]
00001888: b2 ac                 mov b32 $r12 $r10
0000188a: b2 6a                 mov b32 $r10 $r6
0000188c: 92 00 04              sub b32 $r0 $r0 0x4
0000188f: 7e f9 0f 00           lcall 0xff9
00001893: bf 4b                 ld b32 $r11 D[$r4]
00001895: 92 11 04              sub b32 $r1 $r1 0x4
00001898: b2 4a                 mov b32 $r10 $r4
0000189a: 0c 04                 mov $r12 0x4
0000189c: 7e f9 16 00           lcall 0x16f9
000018a0: b3 af f0 00 9f 00     bra b32 $r10 0xf0 ne 0x193f
000018a6: b2 0a               B mov b32 $r10 $r0
000018a8: 0b 01                 mov $r11 0x1
000018aa: b0 16 03              cmp b32 $r1 0x3
000018ad: f4 0c d5              bra a 0x1882
000018b0: b0 16 03              cmp b32 $r1 0x3
000018b3: f5 0c 89 00           bra a 0x193c
000018b7: 3e ea 18 00           lbra 0x18ea
000018bb: 7e 97 11 00         B lcall 0x1197
000018bf: bf 4b                 ld b32 $r11 D[$r4]
000018c1: b2 ac                 mov b32 $r12 $r10
000018c3: b2 6a                 mov b32 $r10 $r6
000018c5: 90 00 04              add b32 $r0 $r0 0x4
000018c8: 7e f9 0f 00           lcall 0xff9
000018cc: bf 4b                 ld b32 $r11 D[$r4]
000018ce: b2 4a                 mov b32 $r10 $r4
000018d0: 0c 04                 mov $r12 0x4
000018d2: 7e f9 16 00           lcall 0x16f9
000018d6: b3 ae f0 00 69        bra b32 $r10 0xf0 ne 0x193f
000018db: bc 50 a0            B add b32 $r10 $r5 $r0
000018de: 3d b4                 clear b8 $r11
000018e0: a6 01                 cmp b32 $r0 $r1
000018e2: f4 08 d9              bra b 0x18bb
000018e5: a6 01                 cmp b32 $r0 $r1
000018e7: f4 1b 55              bra ne 0x193c
000018ea: b4 00 0e            B ld b32 $r0 D[$sp+0x38]
000018ed: a6 07                 cmp b32 $r0 $r7
000018ef: f4 18 05              bra ae 0x18f4
000018f2: b2 70                 mov b32 $r0 $r7
000018f4: a6 30               B cmp b32 $r3 $r0
000018f6: f4 18 41              bra ae 0x1937
000018f9: fe 49 01              mov $r9 $sp
000018fc: 90 99 2c              add b32 $r9 $r9 0x2c
000018ff: bf 94                 ld b32 $r4 D[$r9]
00001901: fe 41 01              mov $r1 $sp
00001904: bd 54                 clear b32 $r5
00001906: 90 11 20              add b32 $r1 $r1 0x20
00001909: 94 3c 02            B shl b32 $r12 $r3 0x2
0000190c: a0 15                 st b32 D[$r1] $r5
0000190e: b2 4b                 mov b32 $r11 $r4
00001910: b2 1a                 mov b32 $r10 $r1
00001912: 90 33 01              add b32 $r3 $r3 0x1
00001915: 7e f9 16 00           lcall 0x16f9
00001919: b2 a2                 mov b32 $r2 $r10
0000191b: b3 ae f0 00 1c        bra b32 $r10 0xf0 ne 0x1937
00001920: bf 1b                 ld b32 $r11 D[$r1]
00001922: b2 6a                 mov b32 $r10 $r6
00001924: bd c4                 clear b32 $r12
00001926: 7e f9 0f 00           lcall 0xff9
0000192a: a6 30                 cmp b32 $r3 $r0
0000192c: f4 08 dd              bra b 0x1909
0000192f: a6 30                 cmp b32 $r3 $r0
00001931: f4 0b 06              bra e 0x1937
00001934: 42 ff 00            B mov $r2 0xff
00001937: b2 2a               B mov b32 $r10 $r2
00001939: fb 75 10              mpopaddret $r7 0x10
0000193c: 4a ff 00            B mov $r10 0xff
0000193f: b2 a2               B mov b32 $r2 $r10
00001941: 3e 37 19 00           lbra 0x1937

00001945: 98 af 08           C  ld b32 $r15 D[$r10+0x20]
00001948: b3 f0 00 4d           bra b32 $r15 0x0 e 0x1995
0000194c: d9 ff ff ff 1f        mov $r9 0x1fffffff
00001951: a6 f9                 cmp b32 $r15 $r9
00001953: f4 0d 42              bra be 0x1995
00001956: 8a 10 5f 00           mov $r10 0x5f10
0000195a: 7e ba 1c 00           lcall 0x1cba
0000195e: 4a f7 00              mov $r10 0xf7
00001961: f8 00                 ret
00001963: 09 0a               B mov $r9 0xa
00001965: 3e 71 19 00           lbra 0x1971
00001969: 09 0b               B mov $r9 0xb
0000196b: 3e 71 19 00           lbra 0x1971
0000196f: 09 0c               B mov $r9 0xc
00001971: b5 a9 0d            B st b32 D[$r10+0x34] $r9
00001974: 4a f0 00              mov $r10 0xf0
00001977: f8 00                 ret
00001979: 09 0d               B mov $r9 0xd
0000197b: 3e 71 19 00           lbra 0x1971
0000197f: 09 0e               B mov $r9 0xe
00001981: 3e 71 19 00           lbra 0x1971
00001985: 09 0f               B mov $r9 0xf
00001987: 3e 71 19 00           lbra 0x1971
0000198b: 09 10               B mov $r9 0x10
0000198d: b5 a9 0d              st b32 D[$r10+0x34] $r9
00001990: 4a f0 00              mov $r10 0xf0
00001993: f8 00                 ret
00001995: 94 f9 03            B shl b32 $r9 $r15 0x3
00001998: b3 9a 00 06 e1        bra b32 $r9 0x600 e 0x1979
0000199d: b1 96 00 06           cmp b32 $r9 0x600
000019a1: f4 0c 16              bra a 0x19b7
000019a4: b3 9a 00 03 c5        bra b32 $r9 0x300 e 0x1969
000019a9: b3 9a 00 04 c6        bra b32 $r9 0x400 e 0x196f
000019ae: b3 9e 00 02 18        bra b32 $r9 0x200 ne 0x19c6
000019b3: 3e 63 19 00           lbra 0x1963
000019b7: b3 9a 00 0c ce      B bra b32 $r9 0xc00 e 0x1985
000019bc: b3 9a 00 10 cf        bra b32 $r9 0x1000 e 0x198b
000019c1: b3 9a 00 08 be        bra b32 $r9 0x800 e 0x197f
000019c6: 4a f9 00            B mov $r10 0xf9
000019c9: f8 00                 ret

000019cb: f9 22              C  mpush $r2
000019cd: b2 a0                 mov b32 $r0 $r10
000019cf: f4 30 f8              add $sp -0x8
000019d2: 4a f9 00              mov $r10 0xf9
000019d5: b3 00 00 68           bra b32 $r0 0x0 e 0x1a3d
000019d9: 98 09 08              ld b32 $r9 D[$r0+0x20]
000019dc: 98 0f 06              ld b32 $r15 D[$r0+0x18]
000019df: 98 02 02              ld b32 $r2 D[$r0+0x8]
000019e2: 95 91 02              shr b32 $r1 $r9 0x2
000019e5: b3 f4 05 14           bra b32 $r15 0x5 ne 0x19f9
000019e9: e4 29 00 08           and $r9 $r2 0x800
000019ed: f4 0b 0c              bra e 0x19f9
000019f0: 98 0d 0c              ld b32 $r13 D[$r0+0x30]
000019f3: b2 1e                 mov b32 $r14 $r1
000019f5: 3e 02 1a 00           lbra 0x1a02
000019f9: 98 09 09            B ld b32 $r9 D[$r0+0x24]
000019fc: 98 0d 0a              ld b32 $r13 D[$r0+0x28]
000019ff: 95 9e 02              shr b32 $r14 $r9 0x2
00001a02: 4a f2 00            B mov $r10 0xf2
00001a05: 33 b4 00 38           bra b8 $r11 0x0 ne 0x1a3d
00001a09: bf 0a                 ld b32 $r10 D[$r0]
00001a0b: 98 0b 0d              ld b32 $r11 D[$r0+0x34]
00001a0e: c7 29 09              extr $r9 $r2 0x9:0x9
00001a11: b0 11 01              st b32 D[$sp+0x4] $r1
00001a14: 30 91 00              st b8 D[$sp] $r9
00001a17: 4c 00 42              mov $r12 0x4200
00001a1a: 7e 01 18 00           lcall 0x1801
00001a1e: b3 ae f0 00 1f        bra b32 $r10 0xf0 ne 0x1a3d
00001a23: 98 0d 0b              ld b32 $r13 D[$r0+0x2c]
00001a26: bf 0a                 ld b32 $r10 D[$r0]
00001a28: 98 0b 0d              ld b32 $r11 D[$r0+0x34]
00001a2b: c7 29 08              extr $r9 $r2 0x8:0x8
00001a2e: b0 11 01              st b32 D[$sp+0x4] $r1
00001a31: 30 91 00              st b8 D[$sp] $r9
00001a34: b2 1e                 mov b32 $r14 $r1
00001a36: 4c 00 50              mov $r12 0x5000
00001a39: 7e 01 18 00           lcall 0x1801
00001a3d: f4 30 08            B add $sp 0x8
00001a40: fb 21                 mpopret $r2

00001a42: b2 a9              C  mov b32 $r9 $r10
00001a44: 4a f9 00              mov $r10 0xf9
00001a47: b3 90 00 0e           bra b32 $r9 0x0 e 0x1a55
00001a4b: 90 9a 34              add b32 $r10 $r9 0x34
00001a4e: 7e ef 13 00           lcall 0x13ef
00001a52: 4a f0 00              mov $r10 0xf0
00001a55: f8 00               B ret

00001a57: f9 22              C  mpush $r2
00001a59: b2 a2                 mov b32 $r2 $r10
00001a5b: f4 30 f8              add $sp -0x8
00001a5e: b2 b1                 mov b32 $r1 $r11
00001a60: b3 b9 00 be 00        bra b32 $r11 0x0 e 0x1b1e
00001a65: b3 a9 00 b9 00        bra b32 $r10 0x0 e 0x1b1e
00001a6a: bd 94                 clear b32 $r9
00001a6c: b5 b9 0d              st b32 D[$r11+0x34] $r9
00001a6f: 09 19                 mov $r9 0x19
00001a71: b2 ba                 mov b32 $r10 $r11
00001a73: b5 b9 0e              st b32 D[$r11+0x38] $r9
00001a76: 7e 45 19 00           lcall 0x1945
00001a7a: b2 a0                 mov b32 $r0 $r10
00001a7c: b3 af f0 00 a5 00     bra b32 $r10 0xf0 ne 0x1b21
00001a82: 98 1b 02              ld b32 $r11 D[$r1+0x8]
00001a85: c4 b9 01              and $r9 $r11 0x1
00001a88: f4 1b 14              bra ne 0x1a9c
00001a8b: c7 bb 03              extr $r11 $r11 0x3:0x3
00001a8e: b2 1a                 mov b32 $r10 $r1
00001a90: 7e cb 19 00           lcall 0x19cb
00001a94: b2 a0                 mov b32 $r0 $r10
00001a96: b3 af f0 00 8b 00     bra b32 $r10 0xf0 ne 0x1b21
00001a9c: 98 2e 02            B ld b32 $r14 D[$r2+0x8]
00001a9f: 98 19 08              ld b32 $r9 D[$r1+0x20]
00001aa2: a6 e9                 cmp b32 $r14 $r9
00001aa4: f4 1b 7a              bra ne 0x1b1e
00001aa7: 98 29 03              ld b32 $r9 D[$r2+0xc]
00001aaa: a6 9e                 cmp b32 $r9 $r14
00001aac: f4 08 72              bra b 0x1b1e
00001aaf: 3e 2e 1b 00           lbra 0x1b2e
00001ab3: 98 19 08            B ld b32 $r9 D[$r1+0x20]
00001ab6: 98 1d 02              ld b32 $r13 D[$r1+0x8]
00001ab9: f0 94 03              and $r9 0x3
00001abc: f4 1b 62              bra ne 0x1b1e
00001abf: bf 1a                 ld b32 $r10 D[$r1]
00001ac1: 98 1b 0d              ld b32 $r11 D[$r1+0x34]
00001ac4: 98 1e 07              ld b32 $r14 D[$r1+0x1c]
00001ac7: e4 d9 00 08           and $r9 $r13 0x800
00001acb: f4 1b 0c              bra ne 0x1ad7
00001ace: d9 e1 3f a5 b2        mov $r9 0xb2a53fe1
00001ad3: 3e dc 1a 00           lbra 0x1adc
00001ad7: d9 d1 c0 3f e1      B mov $r9 0xe13fc0d1
00001adc: b0 91 00            B st b32 D[$sp] $r9
00001adf: c7 dd 03              extr $r13 $r13 0x3:0x3
00001ae2: 0c 08                 mov $r12 0x8
00001ae4: 7e d3 16 00           lcall 0x16d3
00001ae8: b2 a0                 mov b32 $r0 $r10
00001aea: b3 af f0 00 37 00     bra b32 $r10 0xf0 ne 0x1b21
00001af0: bf 1a                 ld b32 $r10 D[$r1]
00001af2: 7e 1e 16 00           lcall 0x161e
00001af6: b2 a0                 mov b32 $r0 $r10
00001af8: b3 af f0 00 29 00     bra b32 $r10 0xf0 ne 0x1b21
00001afe: 98 2e 03              ld b32 $r14 D[$r2+0xc]
00001b01: 98 2d 01              ld b32 $r13 D[$r2+0x4]
00001b04: bf 1a                 ld b32 $r10 D[$r1]
00001b06: 98 1b 0d              ld b32 $r11 D[$r1+0x34]
00001b09: 3d 94                 clear b8 $r9
00001b0b: b6 e5 02              shr b32 $r14 0x2
00001b0e: 30 91 00              st b8 D[$sp] $r9
00001b11: 4c 00 4e              mov $r12 0x4e00
00001b14: 7e 15 17 00           lcall 0x1715
00001b18: b2 a0                 mov b32 $r0 $r10
00001b1a: 3e 21 1b 00           lbra 0x1b21
00001b1e: 40 f9 00            B mov $r0 0xf9
00001b21: b2 1a               B mov b32 $r10 $r1
00001b23: 7e 42 1a 00           lcall 0x1a42
00001b27: b2 0a                 mov b32 $r10 $r0
00001b29: f4 30 08              add $sp 0x8
00001b2c: fb 21                 mpopret $r2
00001b2e: bf 1a               B ld b32 $r10 D[$r1]
00001b30: 98 1b 0d              ld b32 $r11 D[$r1+0x34]
00001b33: bf 2d                 ld b32 $r13 D[$r2]
00001b35: 3d 94                 clear b8 $r9
00001b37: b6 e5 02              shr b32 $r14 0x2
00001b3a: 30 91 00              st b8 D[$sp] $r9
00001b3d: b0 e1 01              st b32 D[$sp+0x4] $r14
00001b40: 4c 00 48              mov $r12 0x4800
00001b43: 7e 01 18 00           lcall 0x1801
00001b47: b2 a0                 mov b32 $r0 $r10
00001b49: b3 ae f0 00 d8        bra b32 $r10 0xf0 ne 0x1b21
00001b4e: 3e b3 1a 00           lbra 0x1ab3

00001b52: f9 32              C  mpush $r3
00001b54: b2 a1                 mov b32 $r1 $r10
00001b56: b2 b2                 mov b32 $r2 $r11
00001b58: 00 fe                 mov $r0 -0x2
00001b5a: 83 ff ff 00           mov $r3 0xffff
00001b5e: b2 1a               B mov b32 $r10 $r1
00001b60: 4b f0 10              mov $r11 0x10f0
00001b63: 7e 38 10 00           lcall 0x1038
00001b67: a6 a3                 cmp b32 $r10 $r3
00001b69: f4 0c 09              bra a 0x1b72
00001b6c: b2 a9                 mov b32 $r9 $r10
00001b6e: 3e 76 1b 00           lbra 0x1b76
00001b72: e4 a9 ff ff         B and $r9 $r10 0xffff
00001b76: b0 a6 00            B cmp b32 $r10 0x0
00001b79: f4 1f 09              bra ge 0x1b82
00001b7c: 0a 01                 mov $r10 0x1
00001b7e: 3e 8f 1b 00           lbra 0x1b8f
00001b82: b3 00 00 0b         B bra b32 $r0 0x0 e 0x1b8d
00001b86: 92 00 01              sub b32 $r0 $r0 0x1
00001b89: 3e 5e 1b 00           lbra 0x1b5e
00001b8d: 3d a4               B clear b8 $r10
00001b8f: 60 29               B st b16 D[$r2] $r9
00001b91: fb 31                 mpopret $r3

00001b93: f4 30 fc           C  add $sp -0x4
00001b96: f9 52                 mpush $r5
00001b98: b2 c2                 mov b32 $r2 $r12
00001b9a: b2 a4                 mov b32 $r4 $r10
00001b9c: 95 c5 01              shr b32 $r5 $r12 0x1
00001b9f: b3 b0 00 6e           bra b32 $r11 0x0 e 0x1c0d
00001ba3: b3 c0 00 6a           bra b32 $r12 0x0 e 0x1c0d
00001ba7: 8f 48 5f 00           mov $r15 0x5f48
00001bab: bf f9                 ld b32 $r9 D[$r15]
00001bad: b3 94 00 0a           bra b32 $r9 0x0 ne 0x1bb7
00001bb1: 89 5a 5a 5a           mov $r9 0x5a5a5a
00001bb5: a0 f9                 st b32 D[$r15] $r9
00001bb7: fe 4f 01            B mov $r15 $sp
00001bba: 7d 94                 clear b16 $r9
00001bbc: 90 ff 1a              add b32 $r15 $r15 0x1a
00001bbf: b2 b1                 mov b32 $r1 $r11
00001bc1: b2 f3                 mov b32 $r3 $r15
00001bc3: 60 f9                 st b16 D[$r15] $r9
00001bc5: bd 04                 clear b32 $r0
00001bc7: 3e e7 1b 00           lbra 0x1be7
00001bcb: 90 00 01            B add b32 $r0 $r0 0x1
00001bce: b2 4a                 mov b32 $r10 $r4
00001bd0: b2 3b                 mov b32 $r11 $r3
00001bd2: 7e 52 1b 00           lcall 0x1b52
00001bd6: 33 a0 00 3e           bra b8 $r10 0x0 e 0x1c14
00001bda: 7f 39                 ld b16 $r9 D[$r3]
00001bdc: 35 19 01              st b8 D[$r1+0x1] $r9
00001bdf: c7 99 e8              extr $r9 $r9 0x8:0xf
00001be2: 20 19                 st b8 D[$r1] $r9
00001be4: 90 11 02              add b32 $r1 $r1 0x2
00001be7: a6 05               B cmp b32 $r0 $r5
00001be9: f4 08 e2              bra b 0x1bcb
00001bec: 3e 1a 1c 00           lbra 0x1c1a
00001bf0: fe 40 01            B mov $r0 $sp
00001bf3: b2 4a                 mov b32 $r10 $r4
00001bf5: 90 00 1a              add b32 $r0 $r0 0x1a
00001bf8: b2 0b                 mov b32 $r11 $r0
00001bfa: 7e 52 1b 00           lcall 0x1b52
00001bfe: 33 a0 00 16           bra b8 $r10 0x0 e 0x1c14
00001c02: 3f 00                 ld b8 $r0 D[$r0]
00001c04: 4a f0 00              mov $r10 0xf0
00001c07: 20 10                 st b8 D[$r1] $r0
00001c09: 3e 17 1c 00           lbra 0x1c17
00001c0d: 4a f9 00            B mov $r10 0xf9
00001c10: 3e 17 1c 00           lbra 0x1c17
00001c14: 4a f7 00            B mov $r10 0xf7
00001c17: fb 55 04            B mpopaddret $r5 0x4
00001c1a: c4 29 01            B and $r9 $r2 0x1
00001c1d: 4a f0 00              mov $r10 0xf0
00001c20: f4 0b f7              bra e 0x1c17
00001c23: 3e f0 1b 00           lbra 0x1bf0

00001c27: b3 b0 00 1f        C  bra b32 $r11 0x0 e 0x1c46
00001c2b: b3 a0 00 1b           bra b32 $r10 0x0 e 0x1c46
00001c2f: bf bf                 ld b32 $r15 D[$r11]
00001c31: 98 f9 02              ld b32 $r9 D[$r15+0x8]
00001c34: b3 94 31 12           bra b32 $r9 0x31 ne 0x1c46
00001c38: 98 ac 03              ld b32 $r12 D[$r10+0xc]
00001c3b: 98 ab 01              ld b32 $r11 D[$r10+0x4]
00001c3e: b2 fa                 mov b32 $r10 $r15
00001c40: 7e 93 1b 00           lcall 0x1b93
00001c44: f8 00                 ret
00001c46: 4a f9 00            B mov $r10 0xf9
00001c49: f8 00                 ret

00001c4b: f9 32              C  mpush $r3
00001c4d: 49 f9 00              mov $r9 0xf9
00001c50: b2 a1                 mov b32 $r1 $r10
00001c52: b3 a9 00 42 00        bra b32 $r10 0x0 e 0x1c94
00001c57: 90 aa 8c              add b32 $r10 $r10 0x8c
00001c5a: 0b 04                 mov $r11 0x4
00001c5c: 00 01                 mov $r0 0x1
00001c5e: 7e 0e 11 00           lcall 0x110e
00001c62: 90 12 84              add b32 $r2 $r1 0x84
00001c65: 83 81 1a 06           mov $r3 0x61a81
00001c69: 3e 80 1c 00           lbra 0x1c80
00001c6d: a6 03               B cmp b32 $r0 $r3
00001c6f: f4 1b 11              bra ne 0x1c80
00001c72: 90 1a 88              add b32 $r10 $r1 0x88
00001c75: 7e 41 11 00           lcall 0x1141
00001c79: 49 ff 00              mov $r9 0xff
00001c7c: 3e 94 1c 00           lbra 0x1c94
00001c80: b2 2a               B mov b32 $r10 $r2
00001c82: 90 00 01              add b32 $r0 $r0 0x1
00001c85: 7e 41 11 00           lcall 0x1141
00001c89: c7 aa 01              extr $r10 $r10 0x1:0x1
00001c8c: b3 a4 01 e1           bra b32 $r10 0x1 ne 0x1c6d
00001c90: 3e 98 1c 00           lbra 0x1c98
00001c94: b2 9a               B mov b32 $r10 $r9
00001c96: fb 31                 mpopret $r3
00001c98: 90 1a 88            B add b32 $r10 $r1 0x88
00001c9b: 7e 41 11 00           lcall 0x1141
00001c9f: 49 ff 00              mov $r9 0xff
00001ca2: f1 a4 00 04           and $r10 0x400
00001ca6: f4 1b ee              bra ne 0x1c94
00001ca9: 89 4c 5f 00           mov $r9 0x5f4c
00001cad: 8f 5a 5a 5a           mov $r15 0x5a5a5a
00001cb1: a0 9f                 st b32 D[$r9] $r15
00001cb3: 49 f0 00              mov $r9 0xf0
00001cb6: 3e 94 1c 00           lbra 0x1c94

00001cba: f8 00              C  ret

00001cbc: b3 a0 00 19        C  bra b32 $r10 0x0 e 0x1cd5
00001cc0: b3 c0 00 15           bra b32 $r12 0x0 e 0x1cd5
00001cc4: bd 94                 clear b32 $r9
00001cc6: 3e d0 1c 00           lbra 0x1cd0
00001cca: 3c ab 99            B st b8 D[$r10+$r9] $r11
00001ccd: 90 99 01              add b32 $r9 $r9 0x1
00001cd0: a6 9c               B cmp b32 $r9 $r12
00001cd2: f4 08 f8              bra b 0x1cca
00001cd5: f8 00               B ret

00001cd7: f4 30 fc           C  add $sp -0x4
00001cda: f9 62                 mpush $r6
00001cdc: b4 00 0a              ld b32 $r0 D[$sp+0x28]
00001cdf: 32 b1                 mov b8 $r1 $r11
00001ce1: b2 c4                 mov b32 $r4 $r12
00001ce3: 8f 50 5f 00           mov $r15 0x5f50
00001ce7: 98 0b 02              ld b32 $r11 D[$r0+0x8]
00001cea: bf ff                 ld b32 $r15 D[$r15]
00001cec: 98 0c 03              ld b32 $r12 D[$r0+0xc]
00001cef: fe 49 01              mov $r9 $sp
00001cf2: 90 99 1c              add b32 $r9 $r9 0x1c
00001cf5: b2 a2                 mov b32 $r2 $r10
00001cf7: a0 9f                 st b32 D[$r9] $r15
00001cf9: b2 d5                 mov b32 $r5 $r13
00001cfb: b2 e3                 mov b32 $r3 $r14
00001cfd: b4 60 09              ld b32 $r6 D[$sp+0x24]
00001d00: 8a 30 03 00           mov $r10 0x330
00001d04: 7e 1e 7a 00           lcall 0x7a1e
00001d08: bf 0f                 ld b32 $r15 D[$r0]
00001d0a: 98 09 01              ld b32 $r9 D[$r0+0x4]
00001d0d: 33 10 00 0e           bra b8 $r1 0x0 e 0x1d1b
00001d11: fe f6 00              mov $xcbase $r15
00001d14: fe 9e 00              mov $xcbase1 $r9
00001d17: 3e 21 1d 00           lbra 0x1d21
00001d1b: fe f7 00            B mov $xdbase $r15
00001d1e: fe 9f 00              mov $xdbase1 $r9
00001d21: fe be 01            B mov $r14 $xtargets
00001d24: 33 10 00 16           bra b8 $r1 0x0 e 0x1d3a
00001d28: 98 0f 02              ld b32 $r15 D[$r0+0x8]
00001d2b: 09 f8                 mov $r9 -0x8
00001d2d: ff e9 94              and $r9 $r14 $r9
00001d30: fd 9f 05              or $r9 $r15
00001d33: fe 9b 00              mov $xtargets $r9
00001d36: 3e 5a 1d 00           lbra 0x1d5a
00001d3a: 98 0f 02            B ld b32 $r15 D[$r0+0x8]
00001d3d: b3 34 01 0e           bra b32 $r3 0x1 ne 0x1d4b
00001d41: b6 f4 08              shl b32 $r15 0x8
00001d44: 49 ff f8              mov $r9 -0x701
00001d47: 3e 51 1d 00           lbra 0x1d51
00001d4b: b6 f4 0c            B shl b32 $r15 0xc
00001d4e: 49 ff 8f              mov $r9 -0x7001
00001d51: ff e9 94            B and $r9 $r14 $r9
00001d54: fd 9f 05              or $r9 $r15
00001d57: fe 9b 00              mov $xtargets $r9
00001d5a: bd a4               B clear b32 $r10
00001d5c: 4d 00 01              mov $r13 0x100
00001d5f: 0f 06                 mov $r15 0x6
00001d61: 0b 01                 mov $r11 0x1
00001d63: ff 24 c5              or $r12 $r2 $r4
00001d66: 3e d6 1d 00           lbra 0x1dd6
00001d6a: bc 5a 92            B sub b32 $r9 $r5 $r10
00001d6d: a6 9d                 cmp b32 $r9 $r13
00001d6f: f4 08 5a              bra b 0x1dc9
00001d72: 92 d9 01              sub b32 $r9 $r13 0x1
00001d75: fd 9c 04              and $r9 $r12
00001d78: f4 1b 51              bra ne 0x1dc9
00001d7b: b3 30 00 0e           bra b32 $r3 0x0 e 0x1d89
00001d7f: b3 34 02 21           bra b32 $r3 0x2 ne 0x1da0
00001d83: b2 2e                 mov b32 $r14 $r2
00001d85: 3e 8c 1d 00           lbra 0x1d8c
00001d89: bc 2a e0            B add b32 $r14 $r2 $r10
00001d8c: 33 14 00 5f         B bra b8 $r1 0x0 ne 0x1deb
00001d90: 94 f9 10              shl b32 $r9 $r15 0x10
00001d93: bc a4 f0              add b32 $r15 $r10 $r4
00001d96: ff e9 95              or $r9 $r14 $r9
00001d99: fa f9 06              xdst $r15 $r9
00001d9c: 3e bd 1d 00           lbra 0x1dbd
00001da0: 94 fe 10            B shl b32 $r14 $r15 0x10
00001da3: bc 2a 90              add b32 $r9 $r2 $r10
00001da6: bc a4 f0              add b32 $r15 $r10 $r4
00001da9: 33 10 00 0e           bra b8 $r1 0x0 e 0x1db7
00001dad: ff e9 95              or $r9 $r14 $r9
00001db0: fa f9 04              xcld $r15 $r9
00001db3: 3e bd 1d 00           lbra 0x1dbd
00001db7: ff e9 95            B or $r9 $r14 $r9
00001dba: fa f9 05              xdld $r15 $r9
00001dbd: bc ad a0            B add b32 $r10 $r10 $r13
00001dc0: 0f 06                 mov $r15 0x6
00001dc2: 4d 00 01              mov $r13 0x100
00001dc5: 3e d6 1d 00           lbra 0x1dd6
00001dc9: b3 f0 00 12         B bra b32 $r15 0x0 e 0x1ddb
00001dcd: 92 ff 01              sub b32 $r15 $r15 0x1
00001dd0: 90 f9 02              add b32 $r9 $r15 0x2
00001dd3: bc b9 d4              shl b32 $r13 $r11 $r9
00001dd6: a6 a5               B cmp b32 $r10 $r5
00001dd8: f4 1b 92              bra ne 0x1d6a
00001ddb: b3 64 01 10         B bra b32 $r6 0x1 ne 0x1deb
00001ddf: 33 10 00 0a           bra b8 $r1 0x0 e 0x1de9
00001de3: f8 07                 xcwait
00001de5: 3e eb 1d 00           lbra 0x1deb
00001de9: f8 03               B xdwait
00001deb: fe 49 01            B mov $r9 $sp
00001dee: 90 99 1c              add b32 $r9 $r9 0x1c
00001df1: bf 9f                 ld b32 $r15 D[$r9]
00001df3: 89 50 5f 00           mov $r9 0x5f50
00001df7: bf 99                 ld b32 $r9 D[$r9]
00001df9: a6 f9                 cmp b32 $r15 $r9
00001dfb: f4 0b 07              bra e 0x1e02
00001dfe: 7e 4b 76 00           lcall 0x764b
00001e02: fb 65 04            B mpopaddret $r6 0x4

00001e05: f4 30 f8           C  add $sp -0x8
00001e08: 8f 50 5f 00           mov $r15 0x5f50
00001e0c: f9 82                 mpush $r8
00001e0e: bf ff                 ld b32 $r15 D[$r15]
00001e10: f4 30 f8              add $sp -0x8
00001e13: b4 10 0f              ld b32 $r1 D[$sp+0x3c]
00001e16: fe 49 01              mov $r9 $sp
00001e19: 90 99 30              add b32 $r9 $r9 0x30
00001e1c: a0 9f                 st b32 D[$r9] $r15
00001e1e: b0 e1 0b              st b32 D[$sp+0x2c] $r14
00001e21: b2 a8                 mov b32 $r8 $r10
00001e23: b2 b6                 mov b32 $r6 $r11
00001e25: b2 c7                 mov b32 $r7 $r12
00001e27: b2 d4                 mov b32 $r4 $r13
00001e29: b4 50 0e              ld b32 $r5 D[$sp+0x38]
00001e2c: b4 30 10              ld b32 $r3 D[$sp+0x40]
00001e2f: b4 20 11              ld b32 $r2 D[$sp+0x44]
00001e32: b3 14 00 66           bra b32 $r1 0x0 ne 0x1e98
00001e36: b0 31 01              st b32 D[$sp+0x4] $r3
00001e39: 95 b9 08              shr b32 $r9 $r11 0x8
00001e3c: b5 39 01              st b32 D[$r3+0x4] $r9
00001e3f: 01 01                 mov $r1 0x1
00001e41: b0 11 00              st b32 D[$sp] $r1
00001e44: 94 bf 18              shl b32 $r15 $r11 0x18
00001e47: c4 ac ff              and $r12 $r10 0xff
00001e4a: 95 a9 08              shr b32 $r9 $r10 0x8
00001e4d: fd 9f 05              or $r9 $r15
00001e50: a0 39                 st b32 D[$r3] $r9
00001e52: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00001e55: b2 1e                 mov b32 $r14 $r1
00001e57: 3d b4                 clear b8 $r11
00001e59: b2 5d                 mov b32 $r13 $r5
00001e5b: 7e d7 1c 00           lcall 0x1cd7
00001e5f: 4e a0 00              mov $r14 0xa0
00001e62: b2 a0                 mov b32 $r0 $r10
00001e64: a6 a5                 cmp b32 $r10 $r5
00001e66: f5 1b 9b 00           bra ne 0x1f01
00001e6a: b0 11 00              st b32 D[$sp] $r1
00001e6d: b0 21 01              st b32 D[$sp+0x4] $r2
00001e70: 95 49 08              shr b32 $r9 $r4 0x8
00001e73: b5 29 01              st b32 D[$r2+0x4] $r9
00001e76: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00001e79: 94 4f 18              shl b32 $r15 $r4 0x18
00001e7c: 95 79 08              shr b32 $r9 $r7 0x8
00001e7f: fd 9f 05              or $r9 $r15
00001e82: bd e4                 clear b32 $r14
00001e84: c4 7c ff              and $r12 $r7 0xff
00001e87: a0 29                 st b32 D[$r2] $r9
00001e89: 3d b4                 clear b8 $r11
00001e8b: b2 0d                 mov b32 $r13 $r0
00001e8d: 7e d7 1c 00           lcall 0x1cd7
00001e91: 4e a1 00              mov $r14 0xa1
00001e94: 3e fa 1e 00           lbra 0x1efa
00001e98: 0e 01               B mov $r14 0x1
00001e9a: a6 1e                 cmp b32 $r1 $r14
00001e9c: f4 1b 65              bra ne 0x1f01
00001e9f: b0 21 01              st b32 D[$sp+0x4] $r2
00001ea2: 95 d9 08              shr b32 $r9 $r13 0x8
00001ea5: b5 29 01              st b32 D[$r2+0x4] $r9
00001ea8: b0 11 00              st b32 D[$sp] $r1
00001eab: 94 df 18              shl b32 $r15 $r13 0x18
00001eae: 95 79 08              shr b32 $r9 $r7 0x8
00001eb1: fd 9f 05              or $r9 $r15
00001eb4: a0 29                 st b32 D[$r2] $r9
00001eb6: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00001eb9: b2 1e                 mov b32 $r14 $r1
00001ebb: f0 c4 ff              and $r12 0xff
00001ebe: 3d b4                 clear b8 $r11
00001ec0: b2 5d                 mov b32 $r13 $r5
00001ec2: 7e d7 1c 00           lcall 0x1cd7
00001ec6: 4e a2 00              mov $r14 0xa2
00001ec9: b2 a0                 mov b32 $r0 $r10
00001ecb: a6 a5                 cmp b32 $r10 $r5
00001ecd: f4 1b 34              bra ne 0x1f01
00001ed0: b0 11 00              st b32 D[$sp] $r1
00001ed3: b0 31 01              st b32 D[$sp+0x4] $r3
00001ed6: 95 69 08              shr b32 $r9 $r6 0x8
00001ed9: b5 39 01              st b32 D[$r3+0x4] $r9
00001edc: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00001edf: 94 6f 18              shl b32 $r15 $r6 0x18
00001ee2: 95 89 08              shr b32 $r9 $r8 0x8
00001ee5: fd 9f 05              or $r9 $r15
00001ee8: bd e4                 clear b32 $r14
00001eea: c4 8c ff              and $r12 $r8 0xff
00001eed: a0 39                 st b32 D[$r3] $r9
00001eef: 3d b4                 clear b8 $r11
00001ef1: b2 0d                 mov b32 $r13 $r0
00001ef3: 7e d7 1c 00           lcall 0x1cd7
00001ef7: 4e a3 00              mov $r14 0xa3
00001efa: a6 a0               B cmp b32 $r10 $r0
00001efc: f4 1b 05              bra ne 0x1f01
00001eff: bd e4                 clear b32 $r14
00001f01: fe 49 01            B mov $r9 $sp
00001f04: 90 99 30              add b32 $r9 $r9 0x30
00001f07: bf 9f                 ld b32 $r15 D[$r9]
00001f09: 89 50 5f 00           mov $r9 0x5f50
00001f0d: bf 99                 ld b32 $r9 D[$r9]
00001f0f: b2 ea                 mov b32 $r10 $r14
00001f11: a6 f9                 cmp b32 $r15 $r9
00001f13: f4 0b 07              bra e 0x1f1a
00001f16: 7e 4b 76 00           lcall 0x764b
00001f1a: f4 30 08            B add $sp 0x8
00001f1d: fb 85 08              mpopaddret $r8 0x8

00001f20: f4 30 fc           C  add $sp -0x4
00001f23: 89 50 5f 00           mov $r9 0x5f50
00001f27: f9 62                 mpush $r6
00001f29: bf 99                 ld b32 $r9 D[$r9]
00001f2b: fe 4f 01              mov $r15 $sp
00001f2e: 90 ff 1c              add b32 $r15 $r15 0x1c
00001f31: b2 a0                 mov b32 $r0 $r10
00001f33: b2 b1                 mov b32 $r1 $r11
00001f35: b2 d2                 mov b32 $r2 $r13
00001f37: b2 e5                 mov b32 $r5 $r14
00001f39: 4b 0c 01              mov $r11 0x10c
00001f3c: a0 f9                 st b32 D[$r15] $r9
00001f3e: b2 c4                 mov b32 $r4 $r12
00001f40: b4 30 09              ld b32 $r3 D[$sp+0x24]
00001f43: bd c4                 clear b32 $r12
00001f45: b4 60 0a              ld b32 $r6 D[$sp+0x28]
00001f48: 7e 11 26 00           lcall 0x2611
00001f4c: 0b 24                 mov $r11 0x24
00001f4e: b2 0a                 mov b32 $r10 $r0
00001f50: 7e e0 26 00           lcall 0x26e0
00001f54: 0b 24                 mov $r11 0x24
00001f56: c5 ac 90              or $r12 $r10 0x90
00001f59: b2 0a                 mov b32 $r10 $r0
00001f5b: 7e c7 25 00           lcall 0x25c7
00001f5f: b3 10 00 22           bra b32 $r1 0x0 e 0x1f81
00001f63: bd 94                 clear b32 $r9
00001f65: b2 4b                 mov b32 $r11 $r4
00001f67: 0c 01                 mov $r12 0x1
00001f69: b2 0a                 mov b32 $r10 $r0
00001f6b: b5 14 02              st b32 D[$r1+0x8] $r4
00001f6e: b5 19 03              st b32 D[$r1+0xc] $r9
00001f71: 7e 6a 7a 00           lcall 0x7a6a
00001f75: 98 1c 03              ld b32 $r12 D[$r1+0xc]
00001f78: 98 1b 02              ld b32 $r11 D[$r1+0x8]
00001f7b: b2 0a                 mov b32 $r10 $r0
00001f7d: 7e 1e 7a 00           lcall 0x7a1e
00001f81: b3 20 00 22         B bra b32 $r2 0x0 e 0x1fa3
00001f85: 09 02                 mov $r9 0x2
00001f87: b2 5b                 mov b32 $r11 $r5
00001f89: 0c 01                 mov $r12 0x1
00001f8b: b2 0a                 mov b32 $r10 $r0
00001f8d: b5 25 02              st b32 D[$r2+0x8] $r5
00001f90: b5 29 03              st b32 D[$r2+0xc] $r9
00001f93: 7e 6a 7a 00           lcall 0x7a6a
00001f97: 98 2c 03              ld b32 $r12 D[$r2+0xc]
00001f9a: 98 2b 02              ld b32 $r11 D[$r2+0x8]
00001f9d: b2 0a                 mov b32 $r10 $r0
00001f9f: 7e 1e 7a 00           lcall 0x7a1e
00001fa3: b3 30 00 22         B bra b32 $r3 0x0 e 0x1fc5
00001fa7: bd 94                 clear b32 $r9
00001fa9: b2 6b                 mov b32 $r11 $r6
00001fab: 3d c4                 clear b8 $r12
00001fad: b2 0a                 mov b32 $r10 $r0
00001faf: b5 36 02              st b32 D[$r3+0x8] $r6
00001fb2: b5 39 03              st b32 D[$r3+0xc] $r9
00001fb5: 7e 6a 7a 00           lcall 0x7a6a
00001fb9: 98 3c 03              ld b32 $r12 D[$r3+0xc]
00001fbc: 98 3b 02              ld b32 $r11 D[$r3+0x8]
00001fbf: b2 0a                 mov b32 $r10 $r0
00001fc1: 7e 1e 7a 00           lcall 0x7a1e
00001fc5: fe 49 01            B mov $r9 $sp
00001fc8: 90 99 1c              add b32 $r9 $r9 0x1c
00001fcb: bf 9f                 ld b32 $r15 D[$r9]
00001fcd: 89 50 5f 00           mov $r9 0x5f50
00001fd1: bf 99                 ld b32 $r9 D[$r9]
00001fd3: a6 f9                 cmp b32 $r15 $r9
00001fd5: f4 0b 07              bra e 0x1fdc
00001fd8: 7e 4b 76 00           lcall 0x764b
00001fdc: fb 65 04            B mpopaddret $r6 0x4

00001fdf: 89 50 5f 00        C  mov $r9 0x5f50
00001fe3: bf 99                 ld b32 $r9 D[$r9]
00001fe5: f4 30 fc              add $sp -0x4
00001fe8: f4 30 f8              add $sp -0x8
00001feb: fe 4f 01              mov $r15 $sp
00001fee: 90 ff 08              add b32 $r15 $r15 0x8
00001ff1: a0 f9                 st b32 D[$r15] $r9
00001ff3: 8f 30 03 00           mov $r15 0x330
00001ff7: 18 f9 04              ld b8 $r9 D[$r15+0x4]
00001ffa: 0a 01                 mov $r10 0x1
00001ffc: 33 90 00 24           bra b8 $r9 0x0 e 0x2020
00002000: 89 20 03 00           mov $r9 0x320
00002004: b0 91 00              st b32 D[$sp] $r9
00002007: 09 02                 mov $r9 0x2
00002009: b2 fa                 mov b32 $r10 $r15
0000200b: b0 91 01              st b32 D[$sp+0x4] $r9
0000200e: 8b 00 03 00           mov $r11 0x300
00002012: bd c4                 clear b32 $r12
00002014: 8d 10 03 00           mov $r13 0x310
00002018: 0e 01                 mov $r14 0x1
0000201a: 7e 20 1f 00           lcall 0x1f20
0000201e: bd a4                 clear b32 $r10
00002020: fe 49 01            B mov $r9 $sp
00002023: 90 99 08              add b32 $r9 $r9 0x8
00002026: bf 9f                 ld b32 $r15 D[$r9]
00002028: 89 50 5f 00           mov $r9 0x5f50
0000202c: bf 99                 ld b32 $r9 D[$r9]
0000202e: a6 f9                 cmp b32 $r15 $r9
00002030: f4 0b 07              bra e 0x2037
00002033: 7e 4b 76 00           lcall 0x764b
00002037: f4 30 08            B add $sp 0x8
0000203a: f4 30 04              add $sp 0x4
0000203d: f8 00                 ret

0000203f: f4 30 fc           C  add $sp -0x4
00002042: 89 50 5f 00           mov $r9 0x5f50
00002046: f9 32                 mpush $r3
00002048: bf 99                 ld b32 $r9 D[$r9]
0000204a: fe 4f 01              mov $r15 $sp
0000204d: 90 ff 10              add b32 $r15 $r15 0x10
00002050: 32 b2                 mov b8 $r2 $r11
00002052: a0 f9                 st b32 D[$r15] $r9
00002054: b2 c0                 mov b32 $r0 $r12
00002056: b2 d3                 mov b32 $r3 $r13
00002058: 0e 1c                 mov $r14 0x1c
0000205a: b3 a4 00 3d           bra b32 $r10 0x0 ne 0x2097
0000205e: 81 00 00 1c           mov $r1 0x1c0000
00002062: 8a 00 d0 00         B mov $r10 0xd000
00002066: 7e 0c 7b 00           lcall 0x7b0c
0000206a: fd a1 04              and $r10 $r1
0000206d: a6 a1                 cmp b32 $r10 $r1
0000206f: f4 1b f3              bra ne 0x2062
00002072: 33 20 00 0f           bra b8 $r2 0x0 e 0x2081
00002076: 89 00 00 01           mov $r9 0x10000
0000207a: fd 09 05              or $r0 $r9
0000207d: 3e 8b 20 00           lbra 0x208b
00002081: b2 3b               B mov b32 $r11 $r3
00002083: 8a 00 d2 00           mov $r10 0xd200
00002087: 7e cc 7a 00           lcall 0x7acc
0000208b: b2 0b               B mov b32 $r11 $r0
0000208d: 8a 00 d1 00           mov $r10 0xd100
00002091: 7e cc 7a 00           lcall 0x7acc
00002095: bd e4                 clear b32 $r14
00002097: fe 49 01            B mov $r9 $sp
0000209a: 90 99 10              add b32 $r9 $r9 0x10
0000209d: bf 9f                 ld b32 $r15 D[$r9]
0000209f: 89 50 5f 00           mov $r9 0x5f50
000020a3: bf 99                 ld b32 $r9 D[$r9]
000020a5: b2 ea                 mov b32 $r10 $r14
000020a7: a6 f9                 cmp b32 $r15 $r9
000020a9: f4 0b 07              bra e 0x20b0
000020ac: 7e 4b 76 00           lcall 0x764b
000020b0: fb 35 04            B mpopaddret $r3 0x4

000020b3: f4 30 fc           C  add $sp -0x4
000020b6: f9 12                 mpush $r1
000020b8: 81 50 5f 00           mov $r1 0x5f50
000020bc: bf 19                 ld b32 $r9 D[$r1]
000020be: b2 cd                 mov b32 $r13 $r12
000020c0: fe 40 01              mov $r0 $sp
000020c3: b2 bc                 mov b32 $r12 $r11
000020c5: 90 00 08              add b32 $r0 $r0 0x8
000020c8: 3d b4                 clear b8 $r11
000020ca: a0 09                 st b32 D[$r0] $r9
000020cc: 7e 3f 20 00           lcall 0x203f
000020d0: bf 0f                 ld b32 $r15 D[$r0]
000020d2: bf 19                 ld b32 $r9 D[$r1]
000020d4: a6 f9                 cmp b32 $r15 $r9
000020d6: f4 0b 07              bra e 0x20dd
000020d9: 7e 4b 76 00           lcall 0x764b
000020dd: fb 15 04            B mpopaddret $r1 0x4

000020e0: f4 30 fc           C  add $sp -0x4
000020e3: 8f 50 5f 00           mov $r15 0x5f50
000020e7: f9 02                 mpush $r0
000020e9: bf ff                 ld b32 $r15 D[$r15]
000020eb: fe 49 01              mov $r9 $sp
000020ee: 90 99 04              add b32 $r9 $r9 0x4
000020f1: b2 c0                 mov b32 $r0 $r12
000020f3: a0 9f                 st b32 D[$r9] $r15
000020f5: b3 c0 00 5e           bra b32 $r12 0x0 e 0x2153
000020f9: b3 a4 00 5a           bra b32 $r10 0x0 ne 0x2153
000020fd: 8a 00 d4 00         B mov $r10 0xd400
00002101: 7e 0c 7b 00           lcall 0x7b0c
00002105: 33 a0 00 f8           bra b8 $r10 0x0 e 0x20fd
00002109: 8a 00 d4 00           mov $r10 0xd400
0000210d: 8b 00 00 10           mov $r11 0x100000
00002111: 7e cc 7a 00           lcall 0x7acc
00002115: 8a 00 d0 00           mov $r10 0xd000
00002119: 7e 0c 7b 00           lcall 0x7b0c
0000211d: d9 00 00 c0 00        mov $r9 0xc00000
00002122: 0e 11                 mov $r14 0x11
00002124: fd a9 04              and $r10 $r9
00002127: f4 1b 2e              bra ne 0x2155
0000212a: 8a 00 d5 00           mov $r10 0xd500
0000212e: 7e 0c 7b 00           lcall 0x7b0c
00002132: 89 00 00 ff           mov $r9 -0x10000
00002136: a0 0a                 st b32 D[$r0] $r10
00002138: fd a9 04              and $r10 $r9
0000213b: d9 00 00 df ba        mov $r9 0xbadf0000
00002140: a6 a9                 cmp b32 $r10 $r9
00002142: f4 1b 0b              bra ne 0x214d
00002145: 0a 38                 mov $r10 0x38
00002147: 7e b5 31 00           lcall 0x31b5
0000214b: f8 02                 exit
0000214d: bd e4               B clear b32 $r14
0000214f: 3e 55 21 00           lbra 0x2155
00002153: 0e 1c               B mov $r14 0x1c
00002155: fe 49 01            B mov $r9 $sp
00002158: 90 99 04              add b32 $r9 $r9 0x4
0000215b: bf 9f                 ld b32 $r15 D[$r9]
0000215d: 89 50 5f 00           mov $r9 0x5f50
00002161: bf 99                 ld b32 $r9 D[$r9]
00002163: b2 ea                 mov b32 $r10 $r14
00002165: a6 f9                 cmp b32 $r15 $r9
00002167: f4 0b 07              bra e 0x216e
0000216a: 7e 4b 76 00           lcall 0x764b
0000216e: fb 05 04            B mpopaddret $r0 0x4

00002171: f4 30 fc           C  add $sp -0x4
00002174: 8f 50 5f 00           mov $r15 0x5f50
00002178: f9 32                 mpush $r3
0000217a: bf ff                 ld b32 $r15 D[$r15]
0000217c: fe 49 01              mov $r9 $sp
0000217f: 90 99 10              add b32 $r9 $r9 0x10
00002182: b2 b1                 mov b32 $r1 $r11
00002184: b2 c3                 mov b32 $r3 $r12
00002186: b2 a2                 mov b32 $r2 $r10
00002188: a0 9f                 st b32 D[$r9] $r15
0000218a: 0b 01                 mov $r11 0x1
0000218c: b2 1c                 mov b32 $r12 $r1
0000218e: bd d4                 clear b32 $r13
00002190: 7e 3f 20 00           lcall 0x203f
00002194: b2 a0                 mov b32 $r0 $r10
00002196: b3 a4 00 0e           bra b32 $r10 0x0 ne 0x21a4
0000219a: b2 2a                 mov b32 $r10 $r2
0000219c: b2 1b                 mov b32 $r11 $r1
0000219e: b2 3c                 mov b32 $r12 $r3
000021a0: 7e e0 20 00           lcall 0x20e0
000021a4: fe 49 01            B mov $r9 $sp
000021a7: 90 99 10              add b32 $r9 $r9 0x10
000021aa: bf 9f                 ld b32 $r15 D[$r9]
000021ac: 89 50 5f 00           mov $r9 0x5f50
000021b0: bf 99                 ld b32 $r9 D[$r9]
000021b2: b2 0a                 mov b32 $r10 $r0
000021b4: a6 f9                 cmp b32 $r15 $r9
000021b6: f4 0b 07              bra e 0x21bd
000021b9: 7e 4b 76 00           lcall 0x764b
000021bd: fb 35 04            B mpopaddret $r3 0x4

000021c0: f4 30 f8           C  add $sp -0x8
000021c3: 8f 50 5f 00           mov $r15 0x5f50
000021c7: f9 52                 mpush $r5
000021c9: bf ff                 ld b32 $r15 D[$r15]
000021cb: fe 49 01              mov $r9 $sp
000021ce: 90 99 1c              add b32 $r9 $r9 0x1c
000021d1: 32 b5                 mov b8 $r5 $r11
000021d3: a0 9f                 st b32 D[$r9] $r15
000021d5: 00 1c                 mov $r0 0x1c
000021d7: 15 a9 04              shr b8 $r9 $r10 0x4
000021da: 30 96 02              cmp b8 $r9 0x2
000021dd: f4 0c 62              bra a 0x223f
000021e0: c4 91 ff              and $r1 $r9 0xff
000021e3: c4 af 0f              and $r15 $r10 0xf
000021e6: 94 19 02              shl b32 $r9 $r1 0x2
000021e9: b8 ff 83 23 00        add b32 $r15 $r15 0x2383
000021ee: 94 14 04              shl b32 $r4 $r1 0x4
000021f1: bc 94 90              add b32 $r9 $r9 $r4
000021f4: bc f9 f0              add b32 $r15 $r15 $r9
000021f7: fe 42 01              mov $r2 $sp
000021fa: 94 f3 02              shl b32 $r3 $r15 0x2
000021fd: 90 22 18              add b32 $r2 $r2 0x18
00002200: bd a4                 clear b32 $r10
00002202: b2 3b                 mov b32 $r11 $r3
00002204: b2 2c                 mov b32 $r12 $r2
00002206: 7e 71 21 00           lcall 0x2171
0000220a: b2 a0                 mov b32 $r0 $r10
0000220c: b3 a4 00 33           bra b32 $r10 0x0 ne 0x223f
00002210: bf 29                 ld b32 $r9 D[$r2]
00002212: 00 35                 mov $r0 0x35
00002214: c4 92 ff              and $r2 $r9 0xff
00002217: 26 59                 cmp b8 $r5 $r9
00002219: f4 1b 26              bra ne 0x223f
0000221c: b2 3b                 mov b32 $r11 $r3
0000221e: bd c4                 clear b32 $r12
00002220: 7e b3 20 00           lcall 0x20b3
00002224: 94 1b 06              shl b32 $r11 $r1 0x6
00002227: b2 a0                 mov b32 $r0 $r10
00002229: bc 4b b0              add b32 $r11 $r4 $r11
0000222c: b2 2c                 mov b32 $r12 $r2
0000222e: b8 bb 08 8e 00        add b32 $r11 $r11 0x8e08
00002233: bd a4                 clear b32 $r10
00002235: 7e b3 20 00           lcall 0x20b3
00002239: b3 04 00 06           bra b32 $r0 0x0 ne 0x223f
0000223d: b2 a0                 mov b32 $r0 $r10
0000223f: fe 49 01            B mov $r9 $sp
00002242: 90 99 1c              add b32 $r9 $r9 0x1c
00002245: bf 9f                 ld b32 $r15 D[$r9]
00002247: 89 50 5f 00           mov $r9 0x5f50
0000224b: bf 99                 ld b32 $r9 D[$r9]
0000224d: b2 0a                 mov b32 $r10 $r0
0000224f: a6 f9                 cmp b32 $r15 $r9
00002251: f4 0b 07              bra e 0x2258
00002254: 7e 4b 76 00           lcall 0x764b
00002258: fb 55 08            B mpopaddret $r5 0x8

0000225b: f4 30 f4           C  add $sp -0xc
0000225e: 8f 50 5f 00           mov $r15 0x5f50
00002262: f9 52                 mpush $r5
00002264: bf ff                 ld b32 $r15 D[$r15]
00002266: fe 49 01              mov $r9 $sp
00002269: 90 99 20              add b32 $r9 $r9 0x20
0000226c: b2 b3                 mov b32 $r3 $r11
0000226e: a0 9f                 st b32 D[$r9] $r15
00002270: b3 b9 00 af 00        bra b32 $r11 0x0 e 0x231f
00002275: c4 a4 0f              and $r4 $r10 0xf
00002278: 15 a9 04              shr b8 $r9 $r10 0x4
0000227b: 30 96 02              cmp b8 $r9 0x2
0000227e: f5 0c a1 00           bra a 0x231f
00002282: c4 90 ff              and $r0 $r9 0xff
00002285: 94 09 06              shl b32 $r9 $r0 0x6
00002288: fe 41 01              mov $r1 $sp
0000228b: 94 02 04              shl b32 $r2 $r0 0x4
0000228e: 90 11 1c              add b32 $r1 $r1 0x1c
00002291: bc 29 50              add b32 $r5 $r2 $r9
00002294: bd a4                 clear b32 $r10
00002296: b8 5b 04 8e 00        add b32 $r11 $r5 0x8e04
0000229b: b2 1c                 mov b32 $r12 $r1
0000229d: 7e 71 21 00           lcall 0x2171
000022a1: b3 ad 00 86 00        bra b32 $r10 0x0 ne 0x2327
000022a6: bf 19                 ld b32 $r9 D[$r1]
000022a8: f0 94 ff              and $r9 0xff
000022ab: b3 9a ff 00 7a        bra b32 $r9 0xff e 0x2325
000022b0: b3 90 00 75           bra b32 $r9 0x0 e 0x2325
000022b4: a0 19                 st b32 D[$r1] $r9
000022b6: c4 4f ff              and $r15 $r4 0xff
000022b9: 94 09 02              shl b32 $r9 $r0 0x2
000022bc: b8 ff 83 23 00        add b32 $r15 $r15 0x2383
000022c1: bc 92 90              add b32 $r9 $r9 $r2
000022c4: b2 12                 mov b32 $r2 $r1
000022c6: bc f9 f0              add b32 $r15 $r15 $r9
000022c9: fe 41 01              mov $r1 $sp
000022cc: 94 f0 02              shl b32 $r0 $r15 0x2
000022cf: 90 11 18              add b32 $r1 $r1 0x18
000022d2: bf 2c               B ld b32 $r12 D[$r2]
000022d4: bd a4                 clear b32 $r10
000022d6: b2 0b                 mov b32 $r11 $r0
000022d8: 7e b3 20 00           lcall 0x20b3
000022dc: b3 a4 00 1f           bra b32 $r10 0x0 ne 0x22fb
000022e0: b2 0b                 mov b32 $r11 $r0
000022e2: b2 1c                 mov b32 $r12 $r1
000022e4: 7e 71 21 00           lcall 0x2171
000022e8: b3 a4 00 13           bra b32 $r10 0x0 ne 0x22fb
000022ec: bf 2f                 ld b32 $r15 D[$r2]
000022ee: bf 19                 ld b32 $r9 D[$r1]
000022f0: 26 f9                 cmp b8 $r15 $r9
000022f2: f4 1b e0              bra ne 0x22d2
000022f5: 20 3f                 st b8 D[$r3] $r15
000022f7: 3e 27 23 00           lbra 0x2327
000022fb: fe 49 01            B mov $r9 $sp
000022fe: 90 99 1c              add b32 $r9 $r9 0x1c
00002301: bf 9c                 ld b32 $r12 D[$r9]
00002303: 3d 94                 clear b8 $r9
00002305: 20 39                 st b8 D[$r3] $r9
00002307: b3 c0 00 1e           bra b32 $r12 0x0 e 0x2325
0000230b: b3 ca ff 00 1a        bra b32 $r12 0xff e 0x2325
00002310: b8 5b 08 8e 00        add b32 $r11 $r5 0x8e08
00002315: bd a4                 clear b32 $r10
00002317: 7e b3 20 00           lcall 0x20b3
0000231b: 3e 25 23 00           lbra 0x2325
0000231f: 0a 1c               B mov $r10 0x1c
00002321: 3e 27 23 00           lbra 0x2327
00002325: 0a 1a               B mov $r10 0x1a
00002327: fe 49 01            B mov $r9 $sp
0000232a: 90 99 20              add b32 $r9 $r9 0x20
0000232d: bf 9f                 ld b32 $r15 D[$r9]
0000232f: 89 50 5f 00           mov $r9 0x5f50
00002333: bf 99                 ld b32 $r9 D[$r9]
00002335: a6 f9                 cmp b32 $r15 $r9
00002337: f4 0b 07              bra e 0x233e
0000233a: 7e 4b 76 00           lcall 0x764b
0000233e: fb 55 0c            B mpopaddret $r5 0xc

00002341: 8f 50 5f 00        C  mov $r15 0x5f50
00002345: bf ff                 ld b32 $r15 D[$r15]
00002347: f4 30 fc              add $sp -0x4
0000234a: fe 49 01              mov $r9 $sp
0000234d: a0 9f                 st b32 D[$r9] $r15
0000234f: b2 a9                 mov b32 $r9 $r10
00002351: 3e 5d 23 00           lbra 0x235d
00002355: 20 9b               B st b8 D[$r9] $r11
00002357: 92 cc 01              sub b32 $r12 $r12 0x1
0000235a: 90 99 01              add b32 $r9 $r9 0x1
0000235d: b3 c4 00 f8         B bra b32 $r12 0x0 ne 0x2355
00002361: fe 49 01              mov $r9 $sp
00002364: bf 9f                 ld b32 $r15 D[$r9]
00002366: 89 50 5f 00           mov $r9 0x5f50
0000236a: bf 99                 ld b32 $r9 D[$r9]
0000236c: a6 f9                 cmp b32 $r15 $r9
0000236e: f4 0b 07              bra e 0x2375
00002371: 7e 4b 76 00           lcall 0x764b
00002375: f4 30 04            B add $sp 0x4
00002378: f8 00                 ret

0000237a: 8f 50 5f 00        C  mov $r15 0x5f50
0000237e: bf ff                 ld b32 $r15 D[$r15]
00002380: f4 30 fc              add $sp -0x4
00002383: fe 49 01              mov $r9 $sp
00002386: a0 9f                 st b32 D[$r9] $r15
00002388: bd 94                 clear b32 $r9
0000238a: 3e 9a 23 00           lbra 0x239a
0000238e: 3c b9 f8            B ld b8 $r15 D[$r11+$r9]
00002391: 92 cc 01              sub b32 $r12 $r12 0x1
00002394: 3c af 99              st b8 D[$r10+$r9] $r15
00002397: 90 99 01              add b32 $r9 $r9 0x1
0000239a: b3 c4 00 f4         B bra b32 $r12 0x0 ne 0x238e
0000239e: fe 49 01              mov $r9 $sp
000023a1: bf 9f                 ld b32 $r15 D[$r9]
000023a3: 89 50 5f 00           mov $r9 0x5f50
000023a7: bf 99                 ld b32 $r9 D[$r9]
000023a9: a6 f9                 cmp b32 $r15 $r9
000023ab: f4 0b 07              bra e 0x23b2
000023ae: 7e 4b 76 00           lcall 0x764b
000023b2: f4 30 04            B add $sp 0x4
000023b5: f8 00                 ret

000023b7: f4 30 fc           C  add $sp -0x4
000023ba: f9 22                 mpush $r2
000023bc: 81 50 5f 00           mov $r1 0x5f50
000023c0: bf 19                 ld b32 $r9 D[$r1]
000023c2: b2 a2                 mov b32 $r2 $r10
000023c4: fe 40 01              mov $r0 $sp
000023c7: 4a 00 0b              mov $r10 0xb00
000023ca: 90 00 0c              add b32 $r0 $r0 0xc
000023cd: a0 09                 st b32 D[$r0] $r9
000023cf: 7e 0c 7b 00           lcall 0x7b0c
000023d3: bf 2f                 ld b32 $r15 D[$r2]
000023d5: bf 0e                 ld b32 $r14 D[$r0]
000023d7: bf 19                 ld b32 $r9 D[$r1]
000023d9: bb af 02              sub b32 $r10 $r15
000023dc: a6 e9                 cmp b32 $r14 $r9
000023de: f4 0b 07              bra e 0x23e5
000023e1: 7e 4b 76 00           lcall 0x764b
000023e5: fb 25 04            B mpopaddret $r2 0x4

000023e8: f4 30 f4           C  add $sp -0xc
000023eb: f9 32                 mpush $r3
000023ed: 81 50 5f 00           mov $r1 0x5f50
000023f1: bf 19                 ld b32 $r9 D[$r1]
000023f3: b2 a2                 mov b32 $r2 $r10
000023f5: fe 4a 01              mov $r10 $sp
000023f8: 90 aa 10              add b32 $r10 $r10 0x10
000023fb: a0 ab                 st b32 D[$r10] $r11
000023fd: b5 ac 01              st b32 D[$r10+0x4] $r12
00002400: b2 d3                 mov b32 $r3 $r13
00002402: fe 40 01              mov $r0 $sp
00002405: 90 00 18              add b32 $r0 $r0 0x18
00002408: a0 09                 st b32 D[$r0] $r9
0000240a: 7e b7 23 00           lcall 0x23b7
0000240e: bc 2a 92              sub b32 $r9 $r2 $r10
00002411: bf 0f                 ld b32 $r15 D[$r0]
00002413: a0 39                 st b32 D[$r3] $r9
00002415: bf 19                 ld b32 $r9 D[$r1]
00002417: a6 a2                 cmp b32 $r10 $r2
00002419: f0 ac 08              xbit $r10 $flags c
0000241c: f0 a6 01              xor $r10 0x1
0000241f: b6 a4 02              shl b32 $r10 0x2
00002422: a6 f9                 cmp b32 $r15 $r9
00002424: f4 0b 07              bra e 0x242b
00002427: 7e 4b 76 00           lcall 0x764b
0000242b: fb 35 0c            B mpopaddret $r3 0xc

0000242e: f4 30 fc           C  add $sp -0x4
00002431: 8f 50 5f 00           mov $r15 0x5f50
00002435: f9 22                 mpush $r2
00002437: bf ff                 ld b32 $r15 D[$r15]
00002439: fe 49 01              mov $r9 $sp
0000243c: b2 a2                 mov b32 $r2 $r10
0000243e: 90 99 0c              add b32 $r9 $r9 0xc
00002441: a0 9f                 st b32 D[$r9] $r15
00002443: 4a 00 0c            B mov $r10 0xc00
00002446: 7e 0c 7b 00           lcall 0x7b0c
0000244a: b2 a0                 mov b32 $r0 $r10
0000244c: 4a 00 0b              mov $r10 0xb00
0000244f: 7e 0c 7b 00           lcall 0x7b0c
00002453: b2 a1                 mov b32 $r1 $r10
00002455: 4a 00 0c              mov $r10 0xc00
00002458: 7e 0c 7b 00           lcall 0x7b0c
0000245c: a6 0a                 cmp b32 $r0 $r10
0000245e: f4 1b e5              bra ne 0x2443
00002461: fe 49 01              mov $r9 $sp
00002464: 90 99 0c              add b32 $r9 $r9 0xc
00002467: b5 20 01              st b32 D[$r2+0x4] $r0
0000246a: a0 21                 st b32 D[$r2] $r1
0000246c: bf 9f                 ld b32 $r15 D[$r9]
0000246e: 89 50 5f 00           mov $r9 0x5f50
00002472: bf 99                 ld b32 $r9 D[$r9]
00002474: a6 f9                 cmp b32 $r15 $r9
00002476: f4 0b 07              bra e 0x247d
00002479: 7e 4b 76 00           lcall 0x764b
0000247d: fb 25 04            B mpopaddret $r2 0x4

00002480: 8d 50 5f 00        C  mov $r13 0x5f50
00002484: bf d9                 ld b32 $r9 D[$r13]
00002486: f4 30 fc              add $sp -0x4
00002489: fe 4e 01              mov $r14 $sp
0000248c: 8f 30 03 00           mov $r15 0x330
00002490: a0 e9                 st b32 D[$r14] $r9
00002492: bd 94                 clear b32 $r9
00002494: 35 f9 4c              st b8 D[$r15+0x4c] $r9
00002497: bf ec                 ld b32 $r12 D[$r14]
00002499: bf de                 ld b32 $r14 D[$r13]
0000249b: a0 f9                 st b32 D[$r15] $r9
0000249d: b5 f9 02              st b32 D[$r15+0x8] $r9
000024a0: 35 f9 1c              st b8 D[$r15+0x1c] $r9
000024a3: 35 f9 34              st b8 D[$r15+0x34] $r9
000024a6: 09 08                 mov $r9 0x8
000024a8: b5 f9 11              st b32 D[$r15+0x44] $r9
000024ab: b5 f9 05              st b32 D[$r15+0x14] $r9
000024ae: b5 f9 0b              st b32 D[$r15+0x2c] $r9
000024b1: 09 01                 mov $r9 0x1
000024b3: 35 f9 04              st b8 D[$r15+0x4] $r9
000024b6: 89 00 80 01           mov $r9 0x18000
000024ba: b5 f9 03              st b32 D[$r15+0xc] $r9
000024bd: 89 40 90 1f           mov $r9 0x1f9040
000024c1: b5 f9 04              st b32 D[$r15+0x10] $r9
000024c4: 09 01                 mov $r9 0x1
000024c6: b5 f9 06              st b32 D[$r15+0x18] $r9
000024c9: 89 00 00 11           mov $r9 0x110000
000024cd: b5 f9 08              st b32 D[$r15+0x20] $r9
000024d0: b8 99 00 06 00        add b32 $r9 $r9 0x600
000024d5: b5 f9 09              st b32 D[$r15+0x24] $r9
000024d8: 89 80 90 1f           mov $r9 0x1f9080
000024dc: b5 f9 0a              st b32 D[$r15+0x28] $r9
000024df: 09 02                 mov $r9 0x2
000024e1: b5 f9 0c              st b32 D[$r15+0x30] $r9
000024e4: 89 00 a0 10           mov $r9 0x10a000
000024e8: b5 f9 0e              st b32 D[$r15+0x38] $r9
000024eb: b8 99 00 0e 00        add b32 $r9 $r9 0xe00
000024f0: b5 f9 0f              st b32 D[$r15+0x3c] $r9
000024f3: 89 00 90 1f           mov $r9 0x1f9000
000024f7: b5 f9 10              st b32 D[$r15+0x40] $r9
000024fa: 09 03                 mov $r9 0x3
000024fc: b5 f9 12              st b32 D[$r15+0x48] $r9
000024ff: d9 00 80 84 00        mov $r9 0x848000
00002504: b5 f9 14              st b32 D[$r15+0x50] $r9
00002507: b8 99 00 06 00        add b32 $r9 $r9 0x600
0000250c: b5 f9 15              st b32 D[$r15+0x54] $r9
0000250f: 89 c0 91 1f           mov $r9 0x1f91c0
00002513: b5 f9 16              st b32 D[$r15+0x58] $r9
00002516: 09 04                 mov $r9 0x4
00002518: b5 f9 17              st b32 D[$r15+0x5c] $r9
0000251b: a6 ce                 cmp b32 $r12 $r14
0000251d: f4 0b 07              bra e 0x2524
00002520: 7e 4b 76 00           lcall 0x764b
00002524: f4 30 04            B add $sp 0x4
00002527: f8 00                 ret

00002529: 8f 50 5f 00        C  mov $r15 0x5f50
0000252d: bf ff                 ld b32 $r15 D[$r15]
0000252f: f4 30 fc              add $sp -0x4
00002532: fe 49 01              mov $r9 $sp
00002535: a0 9f                 st b32 D[$r9] $r15
00002537: 8a 00 c0 01         B mov $r10 0x1c000
0000253b: 7e 0c 7b 00           lcall 0x7b0c
0000253f: c7 aa 4c              extr $r10 $r10 0xc:0xe
00002542: b3 a0 00 14           bra b32 $r10 0x0 e 0x2556
00002546: b3 a0 01 f1           bra b32 $r10 0x1 e 0x2537
0000254a: 0a 15                 mov $r10 0x15
0000254c: 7e b5 31 00           lcall 0x31b5
00002550: f8 02                 exit
00002552: 3e 37 25 00           lbra 0x2537
00002556: fe 49 01            B mov $r9 $sp
00002559: bf 9f                 ld b32 $r15 D[$r9]
0000255b: 89 50 5f 00           mov $r9 0x5f50
0000255f: bf 99                 ld b32 $r9 D[$r9]
00002561: a6 f9                 cmp b32 $r15 $r9
00002563: f4 0b 07              bra e 0x256a
00002566: 7e 4b 76 00           lcall 0x764b
0000256a: f4 30 04            B add $sp 0x4
0000256d: f8 00                 ret

0000256f: f4 30 fc           C  add $sp -0x4
00002572: f9 32                 mpush $r3
00002574: 83 50 5f 00           mov $r3 0x5f50
00002578: bf 39                 ld b32 $r9 D[$r3]
0000257a: b2 a0                 mov b32 $r0 $r10
0000257c: b2 b1                 mov b32 $r1 $r11
0000257e: fe 42 01              mov $r2 $sp
00002581: 90 22 10              add b32 $r2 $r2 0x10
00002584: a0 29                 st b32 D[$r2] $r9
00002586: 7e 29 25 00           lcall 0x2529
0000258a: b2 0b                 mov b32 $r11 $r0
0000258c: 8a 00 c1 01           mov $r10 0x1c100
00002590: 7e cc 7a 00           lcall 0x7acc
00002594: b2 1b                 mov b32 $r11 $r1
00002596: 8a 00 c2 01           mov $r10 0x1c200
0000259a: 7e cc 7a 00           lcall 0x7acc
0000259e: db f2 00 00 80        mov $r11 0x800000f2
000025a3: 8a 00 c0 01           mov $r10 0x1c000
000025a7: 7e cc 7a 00           lcall 0x7acc
000025ab: 8a 00 c0 01           mov $r10 0x1c000
000025af: 7e 0c 7b 00           lcall 0x7b0c
000025b3: 7e 29 25 00           lcall 0x2529
000025b7: bf 2f                 ld b32 $r15 D[$r2]
000025b9: bf 39                 ld b32 $r9 D[$r3]
000025bb: a6 f9                 cmp b32 $r15 $r9
000025bd: f4 0b 07              bra e 0x25c4
000025c0: 7e 4b 76 00           lcall 0x764b
000025c4: fb 35 04            B mpopaddret $r3 0x4

000025c7: 8f 50 5f 00        C  mov $r15 0x5f50
000025cb: bf ff                 ld b32 $r15 D[$r15]
000025cd: f4 30 fc              add $sp -0x4
000025d0: fe 49 01              mov $r9 $sp
000025d3: a0 9f                 st b32 D[$r9] $r15
000025d5: 18 a9 04              ld b8 $r9 D[$r10+0x4]
000025d8: 98 af 03              ld b32 $r15 D[$r10+0xc]
000025db: 33 90 00 14           bra b8 $r9 0x0 e 0x25ef
000025df: 94 ba 06              shl b32 $r10 $r11 0x6
000025e2: b2 cb                 mov b32 $r11 $r12
000025e4: bc af a0              add b32 $r10 $r10 $r15
000025e7: 7e cc 7a 00           lcall 0x7acc
000025eb: 3e f8 25 00           lbra 0x25f8
000025ef: bc bf a0            B add b32 $r10 $r11 $r15
000025f2: b2 cb                 mov b32 $r11 $r12
000025f4: 7e 6f 25 00           lcall 0x256f
000025f8: fe 49 01            B mov $r9 $sp
000025fb: bf 9f                 ld b32 $r15 D[$r9]
000025fd: 89 50 5f 00           mov $r9 0x5f50
00002601: bf 99                 ld b32 $r9 D[$r9]
00002603: a6 f9                 cmp b32 $r15 $r9
00002605: f4 0b 07              bra e 0x260c
00002608: 7e 4b 76 00           lcall 0x764b
0000260c: f4 30 04            B add $sp 0x4
0000260f: f8 00                 ret

00002611: 8f 50 5f 00        C  mov $r15 0x5f50
00002615: bf ff                 ld b32 $r15 D[$r15]
00002617: f4 30 fc              add $sp -0x4
0000261a: fe 49 01              mov $r9 $sp
0000261d: a0 9f                 st b32 D[$r9] $r15
0000261f: 18 a9 04              ld b8 $r9 D[$r10+0x4]
00002622: 98 af 02              ld b32 $r15 D[$r10+0x8]
00002625: 33 90 00 14           bra b8 $r9 0x0 e 0x2639
00002629: 94 ba 06              shl b32 $r10 $r11 0x6
0000262c: b2 cb                 mov b32 $r11 $r12
0000262e: bc af a0              add b32 $r10 $r10 $r15
00002631: 7e cc 7a 00           lcall 0x7acc
00002635: 3e 42 26 00           lbra 0x2642
00002639: bc bf a0            B add b32 $r10 $r11 $r15
0000263c: b2 cb                 mov b32 $r11 $r12
0000263e: 7e 6f 25 00           lcall 0x256f
00002642: fe 49 01            B mov $r9 $sp
00002645: bf 9f                 ld b32 $r15 D[$r9]
00002647: 89 50 5f 00           mov $r9 0x5f50
0000264b: bf 99                 ld b32 $r9 D[$r9]
0000264d: a6 f9                 cmp b32 $r15 $r9
0000264f: f4 0b 07              bra e 0x2656
00002652: 7e 4b 76 00           lcall 0x764b
00002656: f4 30 04            B add $sp 0x4
00002659: f8 00                 ret

0000265b: f4 30 fc           C  add $sp -0x4
0000265e: 8f 50 5f 00           mov $r15 0x5f50
00002662: f9 12                 mpush $r1
00002664: bf ff                 ld b32 $r15 D[$r15]
00002666: fe 49 01              mov $r9 $sp
00002669: 90 99 08              add b32 $r9 $r9 0x8
0000266c: b2 a1                 mov b32 $r1 $r10
0000266e: a0 9f                 st b32 D[$r9] $r15
00002670: 7e 29 25 00           lcall 0x2529
00002674: 8a 00 c1 01           mov $r10 0x1c100
00002678: b2 1b                 mov b32 $r11 $r1
0000267a: 7e cc 7a 00           lcall 0x7acc
0000267e: db f1 00 00 80        mov $r11 0x800000f1
00002683: 8a 00 c0 01           mov $r10 0x1c000
00002687: 7e cc 7a 00           lcall 0x7acc
0000268b: 8a 00 c0 01           mov $r10 0x1c000
0000268f: 7e 0c 7b 00           lcall 0x7b0c
00002693: 7e 29 25 00           lcall 0x2529
00002697: 8a 00 c2 01           mov $r10 0x1c200
0000269b: 7e 0c 7b 00           lcall 0x7b0c
0000269f: 89 00 00 ff           mov $r9 -0x10000
000026a3: b2 a0                 mov b32 $r0 $r10
000026a5: ff a9 94              and $r9 $r10 $r9
000026a8: df 00 00 df ba        mov $r15 0xbadf0000
000026ad: a6 9f                 cmp b32 $r9 $r15
000026af: f4 1b 15              bra ne 0x26c4
000026b2: b2 1a                 mov b32 $r10 $r1
000026b4: 7e 11 35 00           lcall 0x3511
000026b8: 33 a4 00 0c           bra b8 $r10 0x0 ne 0x26c4
000026bc: 0a 15                 mov $r10 0x15
000026be: 7e b5 31 00           lcall 0x31b5
000026c2: f8 02                 exit
000026c4: fe 49 01            B mov $r9 $sp
000026c7: 90 99 08              add b32 $r9 $r9 0x8
000026ca: bf 9f                 ld b32 $r15 D[$r9]
000026cc: 89 50 5f 00           mov $r9 0x5f50
000026d0: bf 99                 ld b32 $r9 D[$r9]
000026d2: b2 0a                 mov b32 $r10 $r0
000026d4: a6 f9                 cmp b32 $r15 $r9
000026d6: f4 0b 07              bra e 0x26dd
000026d9: 7e 4b 76 00           lcall 0x764b
000026dd: fb 15 04            B mpopaddret $r1 0x4

000026e0: 8f 50 5f 00        C  mov $r15 0x5f50
000026e4: bf ff                 ld b32 $r15 D[$r15]
000026e6: f4 30 fc              add $sp -0x4
000026e9: fe 49 01              mov $r9 $sp
000026ec: a0 9f                 st b32 D[$r9] $r15
000026ee: 18 a9 04              ld b8 $r9 D[$r10+0x4]
000026f1: 98 af 03              ld b32 $r15 D[$r10+0xc]
000026f4: 33 90 00 12           bra b8 $r9 0x0 e 0x2706
000026f8: 94 ba 06              shl b32 $r10 $r11 0x6
000026fb: bc af a0              add b32 $r10 $r10 $r15
000026fe: 7e 0c 7b 00           lcall 0x7b0c
00002702: 3e 0d 27 00           lbra 0x270d
00002706: bc bf a0            B add b32 $r10 $r11 $r15
00002709: 7e 5b 26 00           lcall 0x265b
0000270d: fe 49 01            B mov $r9 $sp
00002710: bf 9f                 ld b32 $r15 D[$r9]
00002712: 89 50 5f 00           mov $r9 0x5f50
00002716: bf 99                 ld b32 $r9 D[$r9]
00002718: a6 f9                 cmp b32 $r15 $r9
0000271a: f4 0b 07              bra e 0x2721
0000271d: 7e 4b 76 00           lcall 0x764b
00002721: f4 30 04            B add $sp 0x4
00002724: f8 00                 ret

00002726: f4 30 fc           C  add $sp -0x4
00002729: 89 50 5f 00           mov $r9 0x5f50
0000272d: f9 22                 mpush $r2
0000272f: bf 99                 ld b32 $r9 D[$r9]
00002731: fe 4f 01              mov $r15 $sp
00002734: 90 ff 0c              add b32 $r15 $r15 0xc
00002737: b2 a2                 mov b32 $r2 $r10
00002739: a0 f9                 st b32 D[$r15] $r9
0000273b: 18 a9 04              ld b8 $r9 D[$r10+0x4]
0000273e: b2 b0                 mov b32 $r0 $r11
00002740: 98 af 02              ld b32 $r15 D[$r10+0x8]
00002743: 33 90 00 12           bra b8 $r9 0x0 e 0x2755
00002747: 94 ba 06              shl b32 $r10 $r11 0x6
0000274a: bc af a0              add b32 $r10 $r10 $r15
0000274d: 7e 0c 7b 00           lcall 0x7b0c
00002751: 3e 95 27 00           lbra 0x2795
00002755: bc bf a0            B add b32 $r10 $r11 $r15
00002758: 7e 5b 26 00           lcall 0x265b
0000275c: b2 a1                 mov b32 $r1 $r10
0000275e: b3 04 2c 35           bra b32 $r0 0x2c ne 0x2793
00002762: 89 00 00 ff           mov $r9 -0x10000
00002766: df 00 00 df ba        mov $r15 0xbadf0000
0000276b: ff a9 94              and $r9 $r10 $r9
0000276e: a6 9f                 cmp b32 $r9 $r15
00002770: f4 1b 23              bra ne 0x2793
00002773: bd 04                 clear b32 $r0
00002775: 98 2a 02            B ld b32 $r10 D[$r2+0x8]
00002778: 90 aa 2c              add b32 $r10 $r10 0x2c
0000277b: 7e 5b 26 00           lcall 0x265b
0000277f: a6 a1                 cmp b32 $r10 $r1
00002781: f4 1b 14              bra ne 0x2795
00002784: 90 00 01              add b32 $r0 $r0 0x1
00002787: b3 04 03 ee           bra b32 $r0 0x3 ne 0x2775
0000278b: 0a 15                 mov $r10 0x15
0000278d: 7e b5 31 00           lcall 0x31b5
00002791: f8 02                 exit
00002793: b2 1a               B mov b32 $r10 $r1
00002795: fe 49 01            B mov $r9 $sp
00002798: 90 99 0c              add b32 $r9 $r9 0xc
0000279b: bf 9f                 ld b32 $r15 D[$r9]
0000279d: 89 50 5f 00           mov $r9 0x5f50
000027a1: bf 99                 ld b32 $r9 D[$r9]
000027a3: a6 f9                 cmp b32 $r15 $r9
000027a5: f4 0b 07              bra e 0x27ac
000027a8: 7e 4b 76 00           lcall 0x764b
000027ac: fb 25 04            B mpopaddret $r2 0x4

000027af: f4 30 fc           C  add $sp -0x4
000027b2: 8f 50 5f 00           mov $r15 0x5f50
000027b6: f9 42                 mpush $r4
000027b8: bf ff                 ld b32 $r15 D[$r15]
000027ba: fe 49 01              mov $r9 $sp
000027bd: 90 99 14              add b32 $r9 $r9 0x14
000027c0: 32 a3                 mov b8 $r3 $r10
000027c2: a0 9f                 st b32 D[$r9] $r15
000027c4: 32 b4                 mov b8 $r4 $r11
000027c6: 33 a4 00 0c           bra b8 $r10 0x0 ne 0x27d2
000027ca: bd 24                 clear b32 $r2
000027cc: bd 14                 clear b32 $r1
000027ce: 3e e6 27 00           lbra 0x27e6
000027d2: 8a 40 00 11         B mov $r10 0x110040
000027d6: 7e 5b 26 00           lcall 0x265b
000027da: b2 a2                 mov b32 $r2 $r10
000027dc: 8a 44 00 11           mov $r10 0x110044
000027e0: 7e 5b 26 00           lcall 0x265b
000027e4: b2 a1                 mov b32 $r1 $r10
000027e6: 7e ec 73 00         B lcall 0x73ec
000027ea: 8a c0 03 11           mov $r10 0x1103c0
000027ee: 7e 5b 26 00           lcall 0x265b
000027f2: bd 04                 clear b32 $r0
000027f4: c5 ab 01              or $r11 $r10 0x1
000027f7: 8a c0 03 11           mov $r10 0x1103c0
000027fb: 7e 6f 25 00           lcall 0x256f
000027ff: 90 00 01            B add b32 $r0 $r0 0x1
00002802: 8a c0 03 11           mov $r10 0x1103c0
00002806: 7e 5b 26 00           lcall 0x265b
0000280a: b3 04 0a f5           bra b32 $r0 0xa ne 0x27ff
0000280e: 8a c0 03 11           mov $r10 0x1103c0
00002812: 7e 5b 26 00           lcall 0x265b
00002816: 09 fe                 mov $r9 -0x2
00002818: bd 04                 clear b32 $r0
0000281a: ff a9 b4              and $r11 $r10 $r9
0000281d: 8a c0 03 11           mov $r10 0x1103c0
00002821: 7e 6f 25 00           lcall 0x256f
00002825: 90 00 01            B add b32 $r0 $r0 0x1
00002828: 8a c0 03 11           mov $r10 0x1103c0
0000282c: 7e 5b 26 00           lcall 0x265b
00002830: b3 04 0a f5           bra b32 $r0 0xa ne 0x2825
00002834: 32 4a                 mov b8 $r10 $r4
00002836: 7e 0e 6f 00           lcall 0x6f0e
0000283a: b2 a0                 mov b32 $r0 $r10
0000283c: b3 a4 00 26           bra b32 $r10 0x0 ne 0x2862
00002840: 7e a2 6e 00           lcall 0x6ea2
00002844: b2 a0                 mov b32 $r0 $r10
00002846: b3 a4 00 1c           bra b32 $r10 0x0 ne 0x2862
0000284a: 33 30 00 18           bra b8 $r3 0x0 e 0x2862
0000284e: b2 2b                 mov b32 $r11 $r2
00002850: 8a 40 00 11           mov $r10 0x110040
00002854: 7e 6f 25 00           lcall 0x256f
00002858: b2 1b                 mov b32 $r11 $r1
0000285a: 8a 44 00 11           mov $r10 0x110044
0000285e: 7e 6f 25 00           lcall 0x256f
00002862: fe 49 01            B mov $r9 $sp
00002865: 90 99 14              add b32 $r9 $r9 0x14
00002868: bf 9f                 ld b32 $r15 D[$r9]
0000286a: 89 50 5f 00           mov $r9 0x5f50
0000286e: bf 99                 ld b32 $r9 D[$r9]
00002870: b2 0a                 mov b32 $r10 $r0
00002872: a6 f9                 cmp b32 $r15 $r9
00002874: f4 0b 07              bra e 0x287b
00002877: 7e 4b 76 00           lcall 0x764b
0000287b: fb 45 04            B mpopaddret $r4 0x4

0000287e: 89 50 5f 00        C  mov $r9 0x5f50
00002882: bf 99                 ld b32 $r9 D[$r9]
00002884: f4 30 fc              add $sp -0x4
00002887: fe 4f 01              mov $r15 $sp
0000288a: 8a 28 81 11           mov $r10 0x118128
0000288e: a0 f9                 st b32 D[$r15] $r9
00002890: 7e 5b 26 00           lcall 0x265b
00002894: f0 a4 01              and $r10 0x1
00002897: f4 0b 19              bra e 0x28b0
0000289a: 8a 34 82 11           mov $r10 0x118234
0000289e: 7e 5b 26 00           lcall 0x265b
000028a2: f0 a4 ff              and $r10 0xff
000028a5: b3 ae ff 00 0b        bra b32 $r10 0xff ne 0x28b0
000028aa: bd a4                 clear b32 $r10
000028ac: 3e b2 28 00           lbra 0x28b2
000028b0: 0a 74               B mov $r10 0x74
000028b2: fe 49 01            B mov $r9 $sp
000028b5: bf 9f                 ld b32 $r15 D[$r9]
000028b7: 89 50 5f 00           mov $r9 0x5f50
000028bb: bf 99                 ld b32 $r9 D[$r9]
000028bd: a6 f9                 cmp b32 $r15 $r9
000028bf: f4 0b 07              bra e 0x28c6
000028c2: 7e 4b 76 00           lcall 0x764b
000028c6: f4 30 04            B add $sp 0x4
000028c9: f8 00                 ret

000028cb: f4 30 f8           C  add $sp -0x8
000028ce: 8f 50 5f 00           mov $r15 0x5f50
000028d2: f9 12                 mpush $r1
000028d4: bf ff                 ld b32 $r15 D[$r15]
000028d6: fe 49 01              mov $r9 $sp
000028d9: 90 99 0c              add b32 $r9 $r9 0xc
000028dc: b2 a1                 mov b32 $r1 $r10
000028de: a0 9f                 st b32 D[$r9] $r15
000028e0: bd 94                 clear b32 $r9
000028e2: fe 40 01              mov $r0 $sp
000028e5: 90 00 08              add b32 $r0 $r0 0x8
000028e8: a0 09                 st b32 D[$r0] $r9
000028ea: b2 0a                 mov b32 $r10 $r0
000028ec: 7e 3c 6a 00           lcall 0x6a3c
000028f0: 0e 4e                 mov $r14 0x4e
000028f2: b3 a4 00 0f           bra b32 $r10 0x0 ne 0x2901
000028f6: bf 09                 ld b32 $r9 D[$r0]
000028f8: 0e 23                 mov $r14 0x23
000028fa: a6 19                 cmp b32 $r1 $r9
000028fc: f4 08 05              bra b 0x2901
000028ff: bd e4                 clear b32 $r14
00002901: fe 49 01            B mov $r9 $sp
00002904: 90 99 0c              add b32 $r9 $r9 0xc
00002907: bf 9f                 ld b32 $r15 D[$r9]
00002909: 89 50 5f 00           mov $r9 0x5f50
0000290d: bf 99                 ld b32 $r9 D[$r9]
0000290f: b2 ea                 mov b32 $r10 $r14
00002911: a6 f9                 cmp b32 $r15 $r9
00002913: f4 0b 07              bra e 0x291a
00002916: 7e 4b 76 00           lcall 0x764b
0000291a: fb 15 08            B mpopaddret $r1 0x8

0000291d: 8f 50 5f 00        C  mov $r15 0x5f50
00002921: bf ff                 ld b32 $r15 D[$r15]
00002923: f4 30 fc              add $sp -0x4
00002926: fe 49 01              mov $r9 $sp
00002929: 8a 00 02 01           mov $r10 0x10200
0000292d: a0 9f                 st b32 D[$r9] $r15
0000292f: 7e 0c 7b 00           lcall 0x7b0c
00002933: 89 00 00 10           mov $r9 0x100000
00002937: fd a9 04              and $r10 $r9
0000293a: f4 1b 14              bra ne 0x294e
0000293d: da 34 04 82 00        mov $r10 0x820434
00002942: 7e 5b 26 00           lcall 0x265b
00002946: 0e 6e                 mov $r14 0x6e
00002948: f0 a4 01              and $r10 0x1
0000294b: f4 0b 05              bra e 0x2950
0000294e: bd e4               B clear b32 $r14
00002950: fe 49 01            B mov $r9 $sp
00002953: bf 9f                 ld b32 $r15 D[$r9]
00002955: 89 50 5f 00           mov $r9 0x5f50
00002959: bf 99                 ld b32 $r9 D[$r9]
0000295b: b2 ea                 mov b32 $r10 $r14
0000295d: a6 f9                 cmp b32 $r15 $r9
0000295f: f4 0b 07              bra e 0x2966
00002962: 7e 4b 76 00           lcall 0x764b
00002966: f4 30 04            B add $sp 0x4
00002969: f8 00                 ret

0000296b: 89 50 5f 00        C  mov $r9 0x5f50
0000296f: bf 99                 ld b32 $r9 D[$r9]
00002971: f4 30 fc              add $sp -0x4
00002974: fe 4f 01              mov $r15 $sp
00002977: 4a 00 4f              mov $r10 0x4f00
0000297a: a0 f9                 st b32 D[$r15] $r9
0000297c: 7e 0c 7b 00           lcall 0x7b0c
00002980: 0e 32                 mov $r14 0x32
00002982: c7 aa e8              extr $r10 $r10 0x8:0xf
00002985: b3 a4 01 06           bra b32 $r10 0x1 ne 0x298b
00002989: bd e4                 clear b32 $r14
0000298b: fe 49 01            B mov $r9 $sp
0000298e: bf 9f                 ld b32 $r15 D[$r9]
00002990: 89 50 5f 00           mov $r9 0x5f50
00002994: bf 99                 ld b32 $r9 D[$r9]
00002996: b2 ea                 mov b32 $r10 $r14
00002998: a6 f9                 cmp b32 $r15 $r9
0000299a: f4 0b 07              bra e 0x29a1
0000299d: 7e 4b 76 00           lcall 0x764b
000029a1: f4 30 04            B add $sp 0x4
000029a4: f8 00                 ret

000029a6: f4 30 fc           C  add $sp -0x4
000029a9: 8f 50 5f 00           mov $r15 0x5f50
000029ad: f9 12                 mpush $r1
000029af: bf ff                 ld b32 $r15 D[$r15]
000029b1: fe 49 01              mov $r9 $sp
000029b4: 90 99 08              add b32 $r9 $r9 0x8
000029b7: de ff ff ff 0f        mov $r14 0xfffffff
000029bc: a0 9f                 st b32 D[$r9] $r15
000029be: 89 00 00 00           mov $r9 0x0
000029c2: ff 9e 14              and $r1 $r9 $r14
000029c5: 89 00 7e 00           mov $r9 0x7e00
000029c9: 4a 00 42              mov $r10 0x4200
000029cc: ff 9e 04              and $r0 $r9 $r14
000029cf: 7e 0c 7b 00           lcall 0x7b0c
000029d3: bd f4                 clear b32 $r15
000029d5: f1 a4 ff 01           and $r10 0x1ff
000029d9: dc 00 00 00 03        mov $r12 0x3000000
000029de: dd ff ff ff 00        mov $r13 0xffffff
000029e3: 3e 02 2a 00           lbra 0x2a02
000029e7: fe fe 02            B ptlb $r14 $r15
000029ea: ff ec 94              and $r9 $r14 $r12
000029ed: f4 0b 12              bra e 0x29ff
000029f0: ff ed 94              and $r9 $r14 $r13
000029f3: a6 91                 cmp b32 $r9 $r1
000029f5: f4 08 08              bra b 0x29fd
000029f8: a6 90                 cmp b32 $r9 $r0
000029fa: f4 08 05              bra b 0x29ff
000029fd: f9 f8               B itlb $r15
000029ff: 90 ff 01            B add b32 $r15 $r15 0x1
00002a02: a6 fa               B cmp b32 $r15 $r10
00002a04: f4 08 e3              bra b 0x29e7
00002a07: fe 49 01              mov $r9 $sp
00002a0a: 90 99 08              add b32 $r9 $r9 0x8
00002a0d: bf 9f                 ld b32 $r15 D[$r9]
00002a0f: 89 50 5f 00           mov $r9 0x5f50
00002a13: bf 99                 ld b32 $r9 D[$r9]
00002a15: a6 f9                 cmp b32 $r15 $r9
00002a17: f4 0b 07              bra e 0x2a1e
00002a1a: 7e 4b 76 00           lcall 0x764b
00002a1e: fb 15 04            B mpopaddret $r1 0x4

00002a21: fc f0              C  pop $r15
00002a23: f4 30 fc              add $sp -0x4
00002a26: f9 f0                 push $r15
00002a28: 8f 50 5f 00           mov $r15 0x5f50
00002a2c: f4 30 cc              add $sp -0x34
00002a2f: f9 82                 mpush $r8
00002a31: bf ff                 ld b32 $r15 D[$r15]
00002a33: fe 49 01              mov $r9 $sp
00002a36: 90 99 54              add b32 $r9 $r9 0x54
00002a39: b2 a8                 mov b32 $r8 $r10
00002a3b: a0 9f                 st b32 D[$r9] $r15
00002a3d: bf af                 ld b32 $r15 D[$r10]
00002a3f: b0 e1 17              st b32 D[$sp+0x5c] $r14
00002a42: b0 c1 0a              st b32 D[$sp+0x28] $r12
00002a45: b0 d1 09              st b32 D[$sp+0x24] $r13
00002a48: b4 c0 17              ld b32 $r12 D[$sp+0x5c]
00002a4b: b4 d0 18              ld b32 $r13 D[$sp+0x60]
00002a4e: b0 d1 0c              st b32 D[$sp+0x30] $r13
00002a51: b0 c1 0b              st b32 D[$sp+0x2c] $r12
00002a54: d9 b3 60 1a 37        mov $r9 0x371a60b3
00002a59: 34 d0 64              ld b8 $r13 D[$sp+0x64]
00002a5c: a6 f9                 cmp b32 $r15 $r9
00002a5e: f5 1b c9 02           bra ne 0x2d27
00002a62: 98 af 01              ld b32 $r15 D[$r10+0x4]
00002a65: d9 21 ae 3a dc        mov $r9 0xdc3aae21
00002a6a: a6 f9                 cmp b32 $r15 $r9
00002a6c: f5 1b bb 02           bra ne 0x2d27
00002a70: 98 a9 02              ld b32 $r9 D[$r10+0x8]
00002a73: b3 9d 01 b4 02        bra b32 $r9 0x1 ne 0x2d27
00002a78: 98 a9 03              ld b32 $r9 D[$r10+0xc]
00002a7b: b3 9d 00 ac 02        bra b32 $r9 0x0 ne 0x2d27
00002a80: 98 a1 2b              ld b32 $r1 D[$r10+0xac]
00002a83: 98 ae 1d              ld b32 $r14 D[$r10+0x74]
00002a86: 98 a0 2a              ld b32 $r0 D[$r10+0xa8]
00002a89: 98 af 1c              ld b32 $r15 D[$r10+0x70]
00002a8c: a6 e1                 cmp b32 $r14 $r1
00002a8e: f5 0c a0 02           bra a 0x2d2e
00002a92: f4 1b 09              bra ne 0x2a9b
00002a95: a6 f0                 cmp b32 $r15 $r0
00002a97: f5 0c 97 02           bra a 0x2d2e
00002a9b: ff f0 95            B or $r9 $r15 $r0
00002a9e: 82 ff ff 01           mov $r2 0x1ffff
00002aa2: 4a 8e 00              mov $r10 0x8e
00002aa5: fd 92 04              and $r9 $r2
00002aa8: f5 1b a5 02           bra ne 0x2d4d
00002aac: b3 e4 00 0a           bra b32 $r14 0x0 ne 0x2ab6
00002ab0: a6 f2                 cmp b32 $r15 $r2
00002ab2: f5 0d 7c 02           bra be 0x2d2e
00002ab6: 33 d4 00 27         B bra b8 $r13 0x0 ne 0x2add
00002aba: 33 b0 00 15           bra b8 $r11 0x0 e 0x2acf
00002abe: 98 89 26              ld b32 $r9 D[$r8+0x98]
00002ac1: 4a 8f 00              mov $r10 0x8f
00002ac4: f1 94 ff 0f           and $r9 0xfff
00002ac8: f4 0b 15              bra e 0x2add
00002acb: 3e 4d 2d 00           lbra 0x2d4d
00002acf: bd 94               B clear b32 $r9
00002ad1: b5 80 26              st b32 D[$r8+0x98] $r0
00002ad4: b5 81 27              st b32 D[$r8+0x9c] $r1
00002ad7: b5 89 29              st b32 D[$r8+0xa4] $r9
00002ada: b5 89 28              st b32 D[$r8+0xa0] $r9
00002add: 98 8e 22            B ld b32 $r14 D[$r8+0x88]
00002ae0: 98 8f 23              ld b32 $r15 D[$r8+0x8c]
00002ae3: b0 f1 0e              st b32 D[$sp+0x38] $r15
00002ae6: b0 e1 0d              st b32 D[$sp+0x34] $r14
00002ae9: 98 86 1c              ld b32 $r6 D[$r8+0x70]
00002aec: 98 87 1d              ld b32 $r7 D[$r8+0x74]
00002aef: a6 f7                 cmp b32 $r15 $r7
00002af1: f4 0c 12              bra a 0x2b03
00002af4: b4 f0 0e              ld b32 $r15 D[$sp+0x38]
00002af7: a6 f7                 cmp b32 $r15 $r7
00002af9: f5 1b 3c 02           bra ne 0x2d35
00002afd: a6 e6                 cmp b32 $r14 $r6
00002aff: f5 0d 36 02           bra be 0x2d35
00002b03: b4 90 0e            B ld b32 $r9 D[$sp+0x38]
00002b06: 98 80 2a              ld b32 $r0 D[$r8+0xa8]
00002b09: 98 81 2b              ld b32 $r1 D[$r8+0xac]
00002b0c: a6 19                 cmp b32 $r1 $r9
00002b0e: f4 0c 10              bra a 0x2b1e
00002b11: f5 1b 24 02           bra ne 0x2d35
00002b15: b4 e0 0d              ld b32 $r14 D[$sp+0x34]
00002b18: a6 0e                 cmp b32 $r0 $r14
00002b1a: f5 0d 1b 02           bra be 0x2d35
00002b1e: b4 e0 0d            B ld b32 $r14 D[$sp+0x34]
00002b21: b4 f0 0e              ld b32 $r15 D[$sp+0x38]
00002b24: bc 0e e2              sub b32 $r14 $r0 $r14
00002b27: bc 1f f3              sbb b32 $r15 $r1 $r15
00002b2a: b0 f1 10              st b32 D[$sp+0x40] $r15
00002b2d: b0 e1 0f              st b32 D[$sp+0x3c] $r14
00002b30: b4 90 10              ld b32 $r9 D[$sp+0x40]
00002b33: 98 8e 06              ld b32 $r14 D[$r8+0x18]
00002b36: 98 8f 07              ld b32 $r15 D[$r8+0x1c]
00002b39: b0 f1 12              st b32 D[$sp+0x48] $r15
00002b3c: b0 e1 11              st b32 D[$sp+0x44] $r14
00002b3f: a6 f9                 cmp b32 $r15 $r9
00002b41: f5 0c f4 01           bra a 0x2d35
00002b45: b4 c0 12              ld b32 $r12 D[$sp+0x48]
00002b48: a6 c9                 cmp b32 $r12 $r9
00002b4a: f4 1b 0f              bra ne 0x2b59
00002b4d: b4 f0 11              ld b32 $r15 D[$sp+0x44]
00002b50: b4 90 0f              ld b32 $r9 D[$sp+0x3c]
00002b53: a6 f9                 cmp b32 $r15 $r9
00002b55: f5 0c e0 01           bra a 0x2d35
00002b59: 98 84 24            B ld b32 $r4 D[$r8+0x90]
00002b5c: 98 85 25              ld b32 $r5 D[$r8+0x94]
00002b5f: a6 57                 cmp b32 $r5 $r7
00002b61: f4 0c 0d              bra a 0x2b6e
00002b64: f5 1b d8 01           bra ne 0x2d3c
00002b68: a6 46                 cmp b32 $r4 $r6
00002b6a: f5 0d d2 01           bra be 0x2d3c
00002b6e: a6 15               B cmp b32 $r1 $r5
00002b70: f4 0c 0d              bra a 0x2b7d
00002b73: f5 1b c9 01           bra ne 0x2d3c
00002b77: a6 04                 cmp b32 $r0 $r4
00002b79: f5 0d c3 01           bra be 0x2d3c
00002b7d: bc 04 e2            B sub b32 $r14 $r0 $r4
00002b80: bc 15 f3              sbb b32 $r15 $r1 $r5
00002b83: b0 f1 14              st b32 D[$sp+0x50] $r15
00002b86: b0 e1 13              st b32 D[$sp+0x4c] $r14
00002b89: 98 82 0a              ld b32 $r2 D[$r8+0x28]
00002b8c: 98 83 0b              ld b32 $r3 D[$r8+0x2c]
00002b8f: a6 3f                 cmp b32 $r3 $r15
00002b91: f5 0c ab 01           bra a 0x2d3c
00002b95: b4 f0 14              ld b32 $r15 D[$sp+0x50]
00002b98: a6 3f                 cmp b32 $r3 $r15
00002b9a: f4 1b 09              bra ne 0x2ba3
00002b9d: a6 2e                 cmp b32 $r2 $r14
00002b9f: f5 0c 9d 01           bra a 0x2d3c
00002ba3: 33 dd 00 84 00      B bra b8 $r13 0x0 ne 0x2c27
00002ba8: 33 b0 00 7f           bra b8 $r11 0x0 e 0x2c27
00002bac: 98 8c 26              ld b32 $r12 D[$r8+0x98]
00002baf: 98 8d 27              ld b32 $r13 D[$r8+0x9c]
00002bb2: a6 d7                 cmp b32 $r13 $r7
00002bb4: f4 0c 0d              bra a 0x2bc1
00002bb7: f5 1b 8c 01           bra ne 0x2d43
00002bbb: a6 c6                 cmp b32 $r12 $r6
00002bbd: f5 0d 86 01           bra be 0x2d43
00002bc1: a6 1d               B cmp b32 $r1 $r13
00002bc3: f4 0c 0d              bra a 0x2bd0
00002bc6: f5 1b 7d 01           bra ne 0x2d43
00002bca: a6 0c                 cmp b32 $r0 $r12
00002bcc: f5 0d 77 01           bra be 0x2d43
00002bd0: 98 8a 28            B ld b32 $r10 D[$r8+0xa0]
00002bd3: 98 8b 29              ld b32 $r11 D[$r8+0xa4]
00002bd6: bc 0c e2              sub b32 $r14 $r0 $r12
00002bd9: bc 1d f3              sbb b32 $r15 $r1 $r13
00002bdc: a6 bf                 cmp b32 $r11 $r15
00002bde: f5 0c 65 01           bra a 0x2d43
00002be2: f4 1b 09              bra ne 0x2beb
00002be5: a6 ae                 cmp b32 $r10 $r14
00002be7: f5 0c 5c 01           bra a 0x2d43
00002beb: b4 90 0a            B ld b32 $r9 D[$sp+0x28]
00002bee: a6 c9                 cmp b32 $r12 $r9
00002bf0: f5 1b 53 01           bra ne 0x2d43
00002bf4: b4 e0 09              ld b32 $r14 D[$sp+0x24]
00002bf7: a6 de                 cmp b32 $r13 $r14
00002bf9: f5 1b 4a 01           bra ne 0x2d43
00002bfd: b4 e0 0b              ld b32 $r14 D[$sp+0x2c]
00002c00: b4 f0 0c              ld b32 $r15 D[$sp+0x30]
00002c03: bb ec 02              sub b32 $r14 $r12
00002c06: bb fd 03              sbb b32 $r15 $r13
00002c09: a6 ae                 cmp b32 $r10 $r14
00002c0b: f5 1b 38 01           bra ne 0x2d43
00002c0f: a6 bf                 cmp b32 $r11 $r15
00002c11: f5 1b 32 01           bra ne 0x2d43
00002c15: bc 0a e2              sub b32 $r14 $r0 $r10
00002c18: bc 1b f3              sbb b32 $r15 $r1 $r11
00002c1b: a6 ce                 cmp b32 $r12 $r14
00002c1d: f5 1b 26 01           bra ne 0x2d43
00002c21: a6 df                 cmp b32 $r13 $r15
00002c23: f5 1b 20 01           bra ne 0x2d43
00002c27: b4 f0 0e            B ld b32 $r15 D[$sp+0x38]
00002c2a: a6 5f                 cmp b32 $r5 $r15
00002c2c: f4 0c 0e              bra a 0x2c3a
00002c2f: f4 1b 69              bra ne 0x2c98
00002c32: b4 c0 0d              ld b32 $r12 D[$sp+0x34]
00002c35: a6 4c                 cmp b32 $r4 $r12
00002c37: f4 0d 61              bra be 0x2c98
00002c3a: b4 e0 0d            B ld b32 $r14 D[$sp+0x34]
00002c3d: b4 f0 0e              ld b32 $r15 D[$sp+0x38]
00002c40: bb e6 02              sub b32 $r14 $r6
00002c43: bb f7 03              sbb b32 $r15 $r7
00002c46: b3 f4 00 0c           bra b32 $r15 0x0 ne 0x2c52
00002c4a: b1 e6 ff 00           cmp b32 $r14 0xff
00002c4e: f5 0d e7 00           bra be 0x2d35
00002c52: 98 89 29            B ld b32 $r9 D[$r8+0xa4]
00002c55: b4 e0 13              ld b32 $r14 D[$sp+0x4c]
00002c58: b4 f0 14              ld b32 $r15 D[$sp+0x50]
00002c5b: bb e2 02              sub b32 $r14 $r2
00002c5e: bb f3 03              sbb b32 $r15 $r3
00002c61: a6 9f                 cmp b32 $r9 $r15
00002c63: f5 0c d9 00           bra a 0x2d3c
00002c67: f4 1b 0c              bra ne 0x2c73
00002c6a: 98 89 28              ld b32 $r9 D[$r8+0xa0]
00002c6d: a6 9e                 cmp b32 $r9 $r14
00002c6f: f5 0c cd 00           bra a 0x2d3c
00002c73: b4 c0 0d            B ld b32 $r12 D[$sp+0x34]
00002c76: b4 d0 0e              ld b32 $r13 D[$sp+0x38]
00002c79: bc 4c e2              sub b32 $r14 $r4 $r12
00002c7c: bc 5d f3              sbb b32 $r15 $r5 $r13
00002c7f: b4 d0 12              ld b32 $r13 D[$sp+0x48]
00002c82: a6 df                 cmp b32 $r13 $r15
00002c84: f5 0c b8 00           bra a 0x2d3c
00002c88: f4 1b 60              bra ne 0x2ce8
00002c8b: b4 c0 11              ld b32 $r12 D[$sp+0x44]
00002c8e: a6 ce                 cmp b32 $r12 $r14
00002c90: f5 0c ac 00           bra a 0x2d3c
00002c94: 3e e8 2c 00           lbra 0x2ce8
00002c98: bc 46 e2            B sub b32 $r14 $r4 $r6
00002c9b: bc 57 f3              sbb b32 $r15 $r5 $r7
00002c9e: b3 f4 00 0c           bra b32 $r15 0x0 ne 0x2caa
00002ca2: b1 e6 ff 00           cmp b32 $r14 0xff
00002ca6: f5 0d 96 00           bra be 0x2d3c
00002caa: 98 89 29            B ld b32 $r9 D[$r8+0xa4]
00002cad: b4 e0 0f              ld b32 $r14 D[$sp+0x3c]
00002cb0: b4 f0 10              ld b32 $r15 D[$sp+0x40]
00002cb3: b4 c0 11              ld b32 $r12 D[$sp+0x44]
00002cb6: b4 d0 12              ld b32 $r13 D[$sp+0x48]
00002cb9: bb ec 02              sub b32 $r14 $r12
00002cbc: bb fd 03              sbb b32 $r15 $r13
00002cbf: a6 9f                 cmp b32 $r9 $r15
00002cc1: f4 0c 74              bra a 0x2d35
00002cc4: f4 1b 0b              bra ne 0x2ccf
00002cc7: 98 89 28              ld b32 $r9 D[$r8+0xa0]
00002cca: a6 9e                 cmp b32 $r9 $r14
00002ccc: f4 0c 69              bra a 0x2d35
00002ccf: b4 e0 0d            B ld b32 $r14 D[$sp+0x34]
00002cd2: b4 f0 0e              ld b32 $r15 D[$sp+0x38]
00002cd5: bb e4 02              sub b32 $r14 $r4
00002cd8: bb f5 03              sbb b32 $r15 $r5
00002cdb: a6 3f                 cmp b32 $r3 $r15
00002cdd: f4 0c 58              bra a 0x2d35
00002ce0: f4 1b 08              bra ne 0x2ce8
00002ce3: a6 2e                 cmp b32 $r2 $r14
00002ce5: f4 0c 50              bra a 0x2d35
00002ce8: 98 89 0d            B ld b32 $r9 D[$r8+0x34]
00002ceb: a6 93                 cmp b32 $r9 $r3
00002ced: f4 08 0e              bra b 0x2cfb
00002cf0: f4 1b 5a              bra ne 0x2d4a
00002cf3: 98 89 0c              ld b32 $r9 D[$r8+0x30]
00002cf6: a6 92                 cmp b32 $r9 $r2
00002cf8: f4 18 52              bra ae 0x2d4a
00002cfb: 98 89 0f            B ld b32 $r9 D[$r8+0x3c]
00002cfe: a6 93                 cmp b32 $r9 $r3
00002d00: f4 08 0e              bra b 0x2d0e
00002d03: f4 1b 47              bra ne 0x2d4a
00002d06: 98 89 0e              ld b32 $r9 D[$r8+0x38]
00002d09: a6 92                 cmp b32 $r9 $r2
00002d0b: f4 18 3f              bra ae 0x2d4a
00002d0e: 98 89 11            B ld b32 $r9 D[$r8+0x44]
00002d11: a6 93                 cmp b32 $r9 $r3
00002d13: f4 08 0e              bra b 0x2d21
00002d16: f4 1b 34              bra ne 0x2d4a
00002d19: 98 89 10              ld b32 $r9 D[$r8+0x40]
00002d1c: a6 92                 cmp b32 $r9 $r2
00002d1e: f4 18 2c              bra ae 0x2d4a
00002d21: bd a4               B clear b32 $r10
00002d23: 3e 4d 2d 00           lbra 0x2d4d
00002d27: 4a 89 00            B mov $r10 0x89
00002d2a: 3e 4d 2d 00           lbra 0x2d4d
00002d2e: 4a 8a 00            B mov $r10 0x8a
00002d31: 3e 4d 2d 00           lbra 0x2d4d
00002d35: 4a 8c 00            B mov $r10 0x8c
00002d38: 3e 4d 2d 00           lbra 0x2d4d
00002d3c: 4a 8b 00            B mov $r10 0x8b
00002d3f: 3e 4d 2d 00           lbra 0x2d4d
00002d43: 4a 8d 00            B mov $r10 0x8d
00002d46: 3e 4d 2d 00           lbra 0x2d4d
00002d4a: 4a 90 00            B mov $r10 0x90
00002d4d: fe 49 01            B mov $r9 $sp
00002d50: 90 99 54              add b32 $r9 $r9 0x54
00002d53: bf 9f                 ld b32 $r15 D[$r9]
00002d55: 89 50 5f 00           mov $r9 0x5f50
00002d59: bf 99                 ld b32 $r9 D[$r9]
00002d5b: a6 f9                 cmp b32 $r15 $r9
00002d5d: f4 0b 07              bra e 0x2d64
00002d60: 7e 4b 76 00           lcall 0x764b
00002d64: fb 80               B mpop $r8
00002d66: f4 30 34              add $sp 0x34
00002d69: fc f0                 pop $r15
00002d6b: f4 30 04              add $sp 0x4
00002d6e: f9 f4                 bra $r15

00002d70: 8f 10 03 00        C  mov $r15 0x310
00002d74: f4 30 fc              add $sp -0x4
00002d77: f9 12                 mpush $r1
00002d79: 81 50 5f 00           mov $r1 0x5f50
00002d7d: f4 30 f8              add $sp -0x8
00002d80: b0 f1 01              st b32 D[$sp+0x4] $r15
00002d83: bf 1f                 ld b32 $r15 D[$r1]
00002d85: b2 c9                 mov b32 $r9 $r12
00002d87: fe 40 01              mov $r0 $sp
00002d8a: b6 94 18              shl b32 $r9 0x18
00002d8d: 90 00 10              add b32 $r0 $r0 0x10
00002d90: a0 0f                 st b32 D[$r0] $r15
00002d92: 95 ce 08              shr b32 $r14 $r12 0x8
00002d95: 8f 00 03 00           mov $r15 0x300
00002d99: c4 bc ff              and $r12 $r11 0xff
00002d9c: b5 fe 05              st b32 D[$r15+0x14] $r14
00002d9f: b6 b5 08              shr b32 $r11 0x8
00002da2: fd b9 05              or $r11 $r9
00002da5: 09 01                 mov $r9 0x1
00002da7: b5 fb 04              st b32 D[$r15+0x10] $r11
00002daa: b0 91 00              st b32 D[$sp] $r9
00002dad: 3d b4                 clear b8 $r11
00002daf: 4d 00 01              mov $r13 0x100
00002db2: bd e4                 clear b32 $r14
00002db4: 7e d7 1c 00           lcall 0x1cd7
00002db8: bf 0f                 ld b32 $r15 D[$r0]
00002dba: bf 19                 ld b32 $r9 D[$r1]
00002dbc: b1 a6 00 01           cmp b32 $r10 0x100
00002dc0: f0 ac 0b              xbit $r10 $flags z
00002dc3: f0 a6 01              xor $r10 0x1
00002dc6: b6 a4 01              shl b32 $r10 0x1
00002dc9: a6 f9                 cmp b32 $r15 $r9
00002dcb: f4 0b 07              bra e 0x2dd2
00002dce: 7e 4b 76 00           lcall 0x764b
00002dd2: f4 30 08            B add $sp 0x8
00002dd5: fb 15 04              mpopaddret $r1 0x4

00002dd8: 8f 50 5f 00        C  mov $r15 0x5f50
00002ddc: bf ff                 ld b32 $r15 D[$r15]
00002dde: f4 30 fc              add $sp -0x4
00002de1: f4 30 f8              add $sp -0x8
00002de4: fe 49 01              mov $r9 $sp
00002de7: 90 99 08              add b32 $r9 $r9 0x8
00002dea: a0 9f                 st b32 D[$r9] $r15
00002dec: b2 cf                 mov b32 $r15 $r12
00002dee: b2 dc                 mov b32 $r12 $r13
00002df0: 0d 01                 mov $r13 0x1
00002df2: b3 be 00 01 35        bra b32 $r11 0x100 ne 0x2e27
00002df7: b0 e1 01              st b32 D[$sp+0x4] $r14
00002dfa: 95 c9 08              shr b32 $r9 $r12 0x8
00002dfd: b6 f5 08              shr b32 $r15 0x8
00002e00: b5 e9 01              st b32 D[$r14+0x4] $r9
00002e03: 94 c9 18              shl b32 $r9 $r12 0x18
00002e06: fd f9 05              or $r15 $r9
00002e09: a0 ef                 st b32 D[$r14] $r15
00002e0b: b2 bd                 mov b32 $r13 $r11
00002e0d: 0e 01                 mov $r14 0x1
00002e0f: 3d b4                 clear b8 $r11
00002e11: b0 e1 00              st b32 D[$sp] $r14
00002e14: bd c4                 clear b32 $r12
00002e16: 7e d7 1c 00           lcall 0x1cd7
00002e1a: b1 a6 00 01           cmp b32 $r10 0x100
00002e1e: f0 9c 0b              xbit $r9 $flags z
00002e21: f0 96 01              xor $r9 0x1
00002e24: 94 9d 01              shl b32 $r13 $r9 0x1
00002e27: fe 49 01            B mov $r9 $sp
00002e2a: 90 99 08              add b32 $r9 $r9 0x8
00002e2d: bf 9f                 ld b32 $r15 D[$r9]
00002e2f: 89 50 5f 00           mov $r9 0x5f50
00002e33: bf 99                 ld b32 $r9 D[$r9]
00002e35: b2 da                 mov b32 $r10 $r13
00002e37: a6 f9                 cmp b32 $r15 $r9
00002e39: f4 0b 07              bra e 0x2e40
00002e3c: 7e 4b 76 00           lcall 0x764b
00002e40: f4 30 08            B add $sp 0x8
00002e43: f4 30 04              add $sp 0x4
00002e46: f8 00                 ret

00002e48: f4 30 fc           C  add $sp -0x4
00002e4b: 8f 50 5f 00           mov $r15 0x5f50
00002e4f: f9 52                 mpush $r5
00002e51: bf ff                 ld b32 $r15 D[$r15]
00002e53: f4 30 f8              add $sp -0x8
00002e56: fe 49 01              mov $r9 $sp
00002e59: 90 99 20              add b32 $r9 $r9 0x20
00002e5c: a0 9f                 st b32 D[$r9] $r15
00002e5e: b2 a1                 mov b32 $r1 $r10
00002e60: b2 b0                 mov b32 $r0 $r11
00002e62: b2 c3                 mov b32 $r3 $r12
00002e64: b2 d4                 mov b32 $r4 $r13
00002e66: b2 e2                 mov b32 $r2 $r14
00002e68: b4 50 0a              ld b32 $r5 D[$sp+0x28]
00002e6b: b1 d6 7f 00           cmp b32 $r13 0x7f
00002e6f: f5 0c 5c 01           bra a 0x2fcb
00002e73: 8f 04 17 00           mov $r15 0x1704
00002e77: bf f9                 ld b32 $r9 D[$r15]
00002e79: a6 9a                 cmp b32 $r9 $r10
00002e7b: f4 1b 0b              bra ne 0x2e86
00002e7e: 98 f9 01              ld b32 $r9 D[$r15+0x4]
00002e81: a6 9b                 cmp b32 $r9 $r11
00002e83: f4 0b 4f              bra e 0x2ed2
00002e86: b0 21 01            B st b32 D[$sp+0x4] $r2
00002e89: 0e 01                 mov $r14 0x1
00002e8b: 94 0f 18              shl b32 $r15 $r0 0x18
00002e8e: b0 e1 00              st b32 D[$sp] $r14
00002e91: 95 19 08              shr b32 $r9 $r1 0x8
00002e94: fd 9f 05              or $r9 $r15
00002e97: a0 29                 st b32 D[$r2] $r9
00002e99: 95 09 08              shr b32 $r9 $r0 0x8
00002e9c: 8a 00 18 00           mov $r10 0x1800
00002ea0: b5 29 01              st b32 D[$r2+0x4] $r9
00002ea3: 3d b4                 clear b8 $r11
00002ea5: c4 1c ff              and $r12 $r1 0xff
00002ea8: 4d 00 10              mov $r13 0x1000
00002eab: 7e d7 1c 00           lcall 0x1cd7
00002eaf: b3 af 00 10 1c 01     bra b32 $r10 0x1000 ne 0x2fcb
00002eb5: 89 04 17 00           mov $r9 0x1704
00002eb9: b5 90 01              st b32 D[$r9+0x4] $r0
00002ebc: a0 91                 st b32 D[$r9] $r1
00002ebe: 89 0c 17 00           mov $r9 0x170c
00002ec2: bd f4                 clear b32 $r15
00002ec4: b5 9f 01              st b32 D[$r9+0x4] $r15
00002ec7: a0 9f                 st b32 D[$r9] $r15
00002ec9: 89 14 17 00           mov $r9 0x1714
00002ecd: b5 9f 01              st b32 D[$r9+0x4] $r15
00002ed0: a0 9f                 st b32 D[$r9] $r15
00002ed2: 94 49 02            B shl b32 $r9 $r4 0x2
00002ed5: 95 3f 1e              shr b32 $r15 $r3 0x1e
00002ed8: ff 9f f5              or $r15 $r9 $r15
00002edb: 89 00 18 00           mov $r9 0x1800
00002edf: f1 f4 ff 01           and $r15 0x1ff
00002ee3: 8e 0c 17 00           mov $r14 0x170c
00002ee7: b6 f4 03              shl b32 $r15 0x3
00002eea: bc f9 f0              add b32 $r15 $r15 $r9
00002eed: bf e9                 ld b32 $r9 D[$r14]
00002eef: bf f1                 ld b32 $r1 D[$r15]
00002ef1: 98 f0 01              ld b32 $r0 D[$r15+0x4]
00002ef4: a6 91                 cmp b32 $r9 $r1
00002ef6: f4 1b 0b              bra ne 0x2f01
00002ef9: 98 e9 01              ld b32 $r9 D[$r14+0x4]
00002efc: a6 90                 cmp b32 $r9 $r0
00002efe: f4 0b 46              bra e 0x2f44
00002f01: b0 21 01            B st b32 D[$sp+0x4] $r2
00002f04: 0e 01                 mov $r14 0x1
00002f06: 94 0f 18              shl b32 $r15 $r0 0x18
00002f09: b0 e1 00              st b32 D[$sp] $r14
00002f0c: 95 19 08              shr b32 $r9 $r1 0x8
00002f0f: fd 9f 05              or $r9 $r15
00002f12: a0 29                 st b32 D[$r2] $r9
00002f14: 95 09 08              shr b32 $r9 $r0 0x8
00002f17: 8a 00 28 00           mov $r10 0x2800
00002f1b: b5 29 01              st b32 D[$r2+0x4] $r9
00002f1e: 3d b4                 clear b8 $r11
00002f20: c4 1c ff              and $r12 $r1 0xff
00002f23: 4d 00 10              mov $r13 0x1000
00002f26: 7e d7 1c 00           lcall 0x1cd7
00002f2a: b3 af 00 10 a1 00     bra b32 $r10 0x1000 ne 0x2fcb
00002f30: 89 0c 17 00           mov $r9 0x170c
00002f34: 8f 14 17 00           mov $r15 0x1714
00002f38: b5 90 01              st b32 D[$r9+0x4] $r0
00002f3b: a0 91                 st b32 D[$r9] $r1
00002f3d: bd 94                 clear b32 $r9
00002f3f: b5 f9 01              st b32 D[$r15+0x4] $r9
00002f42: a0 f9                 st b32 D[$r15] $r9
00002f44: 8f 00 28 00         B mov $r15 0x2800
00002f48: e7 39 15 01           extr $r9 $r3 0x15:0x1d
00002f4c: 8e 14 17 00           mov $r14 0x1714
00002f50: b6 94 03              shl b32 $r9 0x3
00002f53: bc 9f 90              add b32 $r9 $r9 $r15
00002f56: bf ef                 ld b32 $r15 D[$r14]
00002f58: bf 91                 ld b32 $r1 D[$r9]
00002f5a: 98 90 01              ld b32 $r0 D[$r9+0x4]
00002f5d: a6 f1                 cmp b32 $r15 $r1
00002f5f: f4 1b 0b              bra ne 0x2f6a
00002f62: 98 e9 01              ld b32 $r9 D[$r14+0x4]
00002f65: a6 90                 cmp b32 $r9 $r0
00002f67: f4 0b 3a              bra e 0x2fa1
00002f6a: b0 21 01            B st b32 D[$sp+0x4] $r2
00002f6d: 0e 01                 mov $r14 0x1
00002f6f: 94 0f 18              shl b32 $r15 $r0 0x18
00002f72: b0 e1 00              st b32 D[$sp] $r14
00002f75: 95 19 08              shr b32 $r9 $r1 0x8
00002f78: fd 9f 05              or $r9 $r15
00002f7b: a0 29                 st b32 D[$r2] $r9
00002f7d: 95 09 08              shr b32 $r9 $r0 0x8
00002f80: 8a 00 38 00           mov $r10 0x3800
00002f84: b5 29 01              st b32 D[$r2+0x4] $r9
00002f87: 3d b4                 clear b8 $r11
00002f89: c4 1c ff              and $r12 $r1 0xff
00002f8c: 4d 00 10              mov $r13 0x1000
00002f8f: 7e d7 1c 00           lcall 0x1cd7
00002f93: b3 ae 00 10 38        bra b32 $r10 0x1000 ne 0x2fcb
00002f98: 89 14 17 00           mov $r9 0x1714
00002f9c: b5 90 01              st b32 D[$r9+0x4] $r0
00002f9f: a0 91                 st b32 D[$r9] $r1
00002fa1: 8f 00 38 00         B mov $r15 0x3800
00002fa5: e7 39 0c 01           extr $r9 $r3 0xc:0x14
00002fa9: e4 3e ff 0f           and $r14 $r3 0xfff
00002fad: b6 94 03              shl b32 $r9 0x3
00002fb0: bd a4                 clear b32 $r10
00002fb2: bc 9f 90              add b32 $r9 $r9 $r15
00002fb5: bd f4                 clear b32 $r15
00002fb7: bf 9c                 ld b32 $r12 D[$r9]
00002fb9: 98 9d 01              ld b32 $r13 D[$r9+0x4]
00002fbc: bc ce c0              add b32 $r12 $r12 $r14
00002fbf: bc df d1              adc b32 $r13 $r13 $r15
00002fc2: b5 5d 01              st b32 D[$r5+0x4] $r13
00002fc5: a0 5c                 st b32 D[$r5] $r12
00002fc7: 3e cd 2f 00           lbra 0x2fcd
00002fcb: 0a 02               B mov $r10 0x2
00002fcd: fe 49 01            B mov $r9 $sp
00002fd0: 90 99 20              add b32 $r9 $r9 0x20
00002fd3: bf 9f                 ld b32 $r15 D[$r9]
00002fd5: 89 50 5f 00           mov $r9 0x5f50
00002fd9: bf 99                 ld b32 $r9 D[$r9]
00002fdb: a6 f9                 cmp b32 $r15 $r9
00002fdd: f4 0b 07              bra e 0x2fe4
00002fe0: 7e 4b 76 00           lcall 0x764b
00002fe4: f4 30 08            B add $sp 0x8
00002fe7: fb 55 04              mpopaddret $r5 0x4

00002fea: f4 30 f8           C  add $sp -0x8
00002fed: 8f 50 5f 00           mov $r15 0x5f50
00002ff1: f9 02                 mpush $r0
00002ff3: bf ff                 ld b32 $r15 D[$r15]
00002ff5: fe 49 01              mov $r9 $sp
00002ff8: 90 99 08              add b32 $r9 $r9 0x8
00002ffb: fe 40 01              mov $r0 $sp
00002ffe: a0 9f                 st b32 D[$r9] $r15
00003000: 90 00 07              add b32 $r0 $r0 0x7
00003003: 0a 02                 mov $r10 0x2
00003005: b2 0b                 mov b32 $r11 $r0
00003007: 7e 5b 22 00           lcall 0x225b
0000300b: b3 a4 00 24           bra b32 $r10 0x0 ne 0x302f
0000300f: 8a f8 80 11           mov $r10 0x1180f8
00003013: 7e 5b 26 00           lcall 0x265b
00003017: d9 00 00 00 01        mov $r9 0x1000000
0000301c: ff a9 b5              or $r11 $r10 $r9
0000301f: 8a f8 80 11           mov $r10 0x1180f8
00003023: 7e 6f 25 00           lcall 0x256f
00003027: 3f 0b                 ld b8 $r11 D[$r0]
00003029: 0a 02                 mov $r10 0x2
0000302b: 7e c0 21 00           lcall 0x21c0
0000302f: fe 49 01            B mov $r9 $sp
00003032: 90 99 08              add b32 $r9 $r9 0x8
00003035: bf 9f                 ld b32 $r15 D[$r9]
00003037: 89 50 5f 00           mov $r9 0x5f50
0000303b: bf 99                 ld b32 $r9 D[$r9]
0000303d: a6 f9                 cmp b32 $r15 $r9
0000303f: f4 0b 07              bra e 0x3046
00003042: 7e 4b 76 00           lcall 0x764b
00003046: fb 05 08            B mpopaddret $r0 0x8

00003049: f4 30 f8           C  add $sp -0x8
0000304c: 8f 50 5f 00           mov $r15 0x5f50
00003050: f9 02                 mpush $r0
00003052: bf ff                 ld b32 $r15 D[$r15]
00003054: fe 49 01              mov $r9 $sp
00003057: 90 99 08              add b32 $r9 $r9 0x8
0000305a: 0a 02                 mov $r10 0x2
0000305c: a0 9f                 st b32 D[$r9] $r15
0000305e: fe 4b 01              mov $r11 $sp
00003061: 90 bb 07              add b32 $r11 $r11 0x7
00003064: 7e 5b 22 00           lcall 0x225b
00003068: b2 a0                 mov b32 $r0 $r10
0000306a: b3 a4 00 2e           bra b32 $r10 0x0 ne 0x3098
0000306e: 8a f8 80 11           mov $r10 0x1180f8
00003072: 7e 5b 26 00           lcall 0x265b
00003076: d9 00 00 00 0f        mov $r9 0xf000000
0000307b: fd a9 04              and $r10 $r9
0000307e: f4 0b 06              bra e 0x3084
00003081: 40 88 00              mov $r0 0x88
00003084: fe 49 01            B mov $r9 $sp
00003087: 90 99 07              add b32 $r9 $r9 0x7
0000308a: 3f 9b                 ld b8 $r11 D[$r9]
0000308c: 0a 02                 mov $r10 0x2
0000308e: 7e c0 21 00           lcall 0x21c0
00003092: b3 04 00 06           bra b32 $r0 0x0 ne 0x3098
00003096: b2 a0                 mov b32 $r0 $r10
00003098: fe 49 01            B mov $r9 $sp
0000309b: 90 99 08              add b32 $r9 $r9 0x8
0000309e: bf 9f                 ld b32 $r15 D[$r9]
000030a0: 89 50 5f 00           mov $r9 0x5f50
000030a4: bf 99                 ld b32 $r9 D[$r9]
000030a6: b2 0a                 mov b32 $r10 $r0
000030a8: a6 f9                 cmp b32 $r15 $r9
000030aa: f4 0b 07              bra e 0x30b1
000030ad: 7e 4b 76 00           lcall 0x764b
000030b1: fb 05 08            B mpopaddret $r0 0x8

000030b4: f4 30 f8           C  add $sp -0x8
000030b7: 8f 50 5f 00           mov $r15 0x5f50
000030bb: f9 12                 mpush $r1
000030bd: bf ff                 ld b32 $r15 D[$r15]
000030bf: fe 49 01              mov $r9 $sp
000030c2: 90 99 0c              add b32 $r9 $r9 0xc
000030c5: b2 a0                 mov b32 $r0 $r10
000030c7: fe 41 01              mov $r1 $sp
000030ca: a0 9f                 st b32 D[$r9] $r15
000030cc: 90 11 0b              add b32 $r1 $r1 0xb
000030cf: 0a 02                 mov $r10 0x2
000030d1: b2 1b                 mov b32 $r11 $r1
000030d3: 7e 5b 22 00           lcall 0x225b
000030d7: b3 a4 00 2a           bra b32 $r10 0x0 ne 0x3101
000030db: 8a f8 80 11           mov $r10 0x1180f8
000030df: 7e 5b 26 00           lcall 0x265b
000030e3: d9 ff ff ff 0f        mov $r9 0xfffffff
000030e8: fd a9 04              and $r10 $r9
000030eb: 94 0b 1c              shl b32 $r11 $r0 0x1c
000030ee: ff ab b5              or $r11 $r10 $r11
000030f1: 8a f8 80 11           mov $r10 0x1180f8
000030f5: 7e 6f 25 00           lcall 0x256f
000030f9: 3f 1b                 ld b8 $r11 D[$r1]
000030fb: 0a 02                 mov $r10 0x2
000030fd: 7e c0 21 00           lcall 0x21c0
00003101: fe 49 01            B mov $r9 $sp
00003104: 90 99 0c              add b32 $r9 $r9 0xc
00003107: bf 9f                 ld b32 $r15 D[$r9]
00003109: 89 50 5f 00           mov $r9 0x5f50
0000310d: bf 99                 ld b32 $r9 D[$r9]
0000310f: a6 f9                 cmp b32 $r15 $r9
00003111: f4 0b 07              bra e 0x3118
00003114: 7e 4b 76 00           lcall 0x764b
00003118: fb 15 08            B mpopaddret $r1 0x8

0000311b: f4 30 f8           C  add $sp -0x8
0000311e: 8f 50 5f 00           mov $r15 0x5f50
00003122: f9 02                 mpush $r0
00003124: bf ff                 ld b32 $r15 D[$r15]
00003126: fe 49 01              mov $r9 $sp
00003129: 90 99 08              add b32 $r9 $r9 0x8
0000312c: 0a 02                 mov $r10 0x2
0000312e: a0 9f                 st b32 D[$r9] $r15
00003130: fe 4b 01              mov $r11 $sp
00003133: 90 bb 07              add b32 $r11 $r11 0x7
00003136: 7e 5b 22 00           lcall 0x225b
0000313a: b2 a0                 mov b32 $r0 $r10
0000313c: b3 a4 00 2f           bra b32 $r10 0x0 ne 0x316b
00003140: 8a f8 80 11           mov $r10 0x1180f8
00003144: 7e 5b 26 00           lcall 0x265b
00003148: 95 a9 1c              shr b32 $r9 $r10 0x1c
0000314b: f4 1b 0a              bra ne 0x3155
0000314e: c7 a9 74              extr $r9 $r10 0x14:0x17
00003151: b3 90 00 06           bra b32 $r9 0x0 e 0x3157
00003155: 00 29               B mov $r0 0x29
00003157: fe 49 01            B mov $r9 $sp
0000315a: 90 99 07              add b32 $r9 $r9 0x7
0000315d: 3f 9b                 ld b8 $r11 D[$r9]
0000315f: 0a 02                 mov $r10 0x2
00003161: 7e c0 21 00           lcall 0x21c0
00003165: b3 04 00 06           bra b32 $r0 0x0 ne 0x316b
00003169: b2 a0                 mov b32 $r0 $r10
0000316b: fe 49 01            B mov $r9 $sp
0000316e: 90 99 08              add b32 $r9 $r9 0x8
00003171: bf 9f                 ld b32 $r15 D[$r9]
00003173: 89 50 5f 00           mov $r9 0x5f50
00003177: bf 99                 ld b32 $r9 D[$r9]
00003179: b2 0a                 mov b32 $r10 $r0
0000317b: a6 f9                 cmp b32 $r15 $r9
0000317d: f4 0b 07              bra e 0x3184
00003180: 7e 4b 76 00           lcall 0x764b
00003184: fb 05 08            B mpopaddret $r0 0x8

00003187: f4 30 fc           C  add $sp -0x4
0000318a: f9 12                 mpush $r1
0000318c: 81 50 5f 00           mov $r1 0x5f50
00003190: bf 19                 ld b32 $r9 D[$r1]
00003192: fe 40 01              mov $r0 $sp
00003195: 8a 00 02 01           mov $r10 0x10200
00003199: 90 00 08              add b32 $r0 $r0 0x8
0000319c: a0 09                 st b32 D[$r0] $r9
0000319e: 7e 0c 7b 00           lcall 0x7b0c
000031a2: bf 0f                 ld b32 $r15 D[$r0]
000031a4: bf 19                 ld b32 $r9 D[$r1]
000031a6: c7 aa 14              extr $r10 $r10 0x14:0x14
000031a9: a6 f9                 cmp b32 $r15 $r9
000031ab: f4 0b 07              bra e 0x31b2
000031ae: 7e 4b 76 00           lcall 0x764b
000031b2: fb 15 04            B mpopaddret $r1 0x4

000031b5: f4 30 fc           C  add $sp -0x4
000031b8: f9 12                 mpush $r1
000031ba: 81 50 5f 00           mov $r1 0x5f50
000031be: bf 19                 ld b32 $r9 D[$r1]
000031c0: b2 ab                 mov b32 $r11 $r10
000031c2: fe 40 01              mov $r0 $sp
000031c5: 4a 00 10              mov $r10 0x1000
000031c8: 90 00 08              add b32 $r0 $r0 0x8
000031cb: a0 09                 st b32 D[$r0] $r9
000031cd: 7e cc 7a 00           lcall 0x7acc
000031d1: bf 0f                 ld b32 $r15 D[$r0]
000031d3: bf 19                 ld b32 $r9 D[$r1]
000031d5: a6 f9                 cmp b32 $r15 $r9
000031d7: f4 0b 07              bra e 0x31de
000031da: 7e 4b 76 00           lcall 0x764b
000031de: fb 15 04            B mpopaddret $r1 0x4

000031e1: f4 30 fc           C  add $sp -0x4
000031e4: f9 12                 mpush $r1
000031e6: 81 50 5f 00           mov $r1 0x5f50
000031ea: bf 19                 ld b32 $r9 D[$r1]
000031ec: fe 40 01              mov $r0 $sp
000031ef: 90 00 08              add b32 $r0 $r0 0x8
000031f2: bd f4                 clear b32 $r15
000031f4: a0 09                 st b32 D[$r0] $r9
000031f6: 89 04 17 00           mov $r9 0x1704
000031fa: b5 9f 01              st b32 D[$r9+0x4] $r15
000031fd: a0 9f                 st b32 D[$r9] $r15
000031ff: 89 0c 17 00           mov $r9 0x170c
00003203: b5 9f 01              st b32 D[$r9+0x4] $r15
00003206: a0 9f                 st b32 D[$r9] $r15
00003208: 89 14 17 00           mov $r9 0x1714
0000320c: bd b4                 clear b32 $r11
0000320e: b5 9f 01              st b32 D[$r9+0x4] $r15
00003211: a0 9f                 st b32 D[$r9] $r15
00003213: 4c 00 10              mov $r12 0x1000
00003216: 8a 00 18 00           mov $r10 0x1800
0000321a: 7e 41 23 00           lcall 0x2341
0000321e: bd b4                 clear b32 $r11
00003220: 4c 00 10              mov $r12 0x1000
00003223: 8a 00 28 00           mov $r10 0x2800
00003227: 7e 41 23 00           lcall 0x2341
0000322b: 8a 00 38 00           mov $r10 0x3800
0000322f: bd b4                 clear b32 $r11
00003231: 4c 00 10              mov $r12 0x1000
00003234: 7e 41 23 00           lcall 0x2341
00003238: bf 0f                 ld b32 $r15 D[$r0]
0000323a: bf 19                 ld b32 $r9 D[$r1]
0000323c: a6 f9                 cmp b32 $r15 $r9
0000323e: f4 0b 07              bra e 0x3245
00003241: 7e 4b 76 00           lcall 0x764b
00003245: fb 15 04            B mpopaddret $r1 0x4

00003248: 8f 50 5f 00        C  mov $r15 0x5f50
0000324c: bf ff                 ld b32 $r15 D[$r15]
0000324e: f4 30 fc              add $sp -0x4
00003251: fe 49 01              mov $r9 $sp
00003254: a0 9f                 st b32 D[$r9] $r15
00003256: b3 a9 00 9b 00        bra b32 $r10 0x0 e 0x32f1
0000325b: 33 b4 01 0c           bra b8 $r11 0x1 ne 0x3267
0000325f: f5 3c 77 c3           ??? 0xc377 [unknown: 00 3c 00 00] [unknown instruction]
00003263: 3e 70 32 00           lbra 0x3270
00003267: 33 bd 02 8a 00      B bra b8 $r11 0x2 ne 0x32f1
0000326c: f5 3c 67 c3           ??? 0xc367 [unknown: 00 3c 00 00] [unknown instruction]
00003270: f5 3c 07 c4         B ??? 0xc407 [unknown: 00 3c 00 00] [unknown instruction]
00003274: f4 3c 02              ??? 0x2 [unknown: 00 3c 00] [unknown instruction]
00003277: b2 a9                 mov b32 $r9 $r10
00003279: f0 93 06              sethi $r9 0x60000
0000327c: fa 99 06              xdst $r9 $r9
0000327f: f8 03                 xdwait
00003281: f5 3c 63 d0           ??? 0xd063 [unknown: 00 3c 00 00] [unknown instruction]
00003285: f4 3c 02              ??? 0x2 [unknown: 00 3c 00] [unknown instruction]
00003288: 90 a9 10              add b32 $r9 $r10 0x10
0000328b: f0 93 06              sethi $r9 0x60000
0000328e: fa 99 06              xdst $r9 $r9
00003291: f8 03                 xdwait
00003293: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
00003297: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
0000329b: f5 3c 01 d0           ??? 0xd001 [unknown: 00 3c 00 00] [unknown instruction]
0000329f: f5 3c 12 bc           ??? 0xbc12 [unknown: 00 3c 00 00] [unknown instruction]
000032a3: f5 3c 26 ac           ??? 0xac26 [unknown: 00 3c 00 00] [unknown instruction]
000032a7: f5 3c 36 ac           ??? 0xac36 [unknown: 00 3c 00 00] [unknown instruction]
000032ab: f5 3c 65 d0           ??? 0xd065 [unknown: 00 3c 00 00] [unknown instruction]
000032af: f5 3c 50 84           ??? 0x8450 [unknown: 00 3c 00 00] [unknown instruction]
000032b3: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
000032b7: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
000032bb: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
000032bf: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
000032c3: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
000032c7: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
000032cb: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
000032cf: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
000032d3: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
000032d7: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
000032db: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
000032df: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
000032e3: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
000032e7: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
000032eb: bd a4                 clear b32 $r10
000032ed: 3e f3 32 00           lbra 0x32f3
000032f1: 0a 1c               B mov $r10 0x1c
000032f3: fe 49 01            B mov $r9 $sp
000032f6: bf 9f                 ld b32 $r15 D[$r9]
000032f8: 89 50 5f 00           mov $r9 0x5f50
000032fc: bf 99                 ld b32 $r9 D[$r9]
000032fe: a6 f9                 cmp b32 $r15 $r9
00003300: f4 0b 07              bra e 0x3307
00003303: 7e 4b 76 00           lcall 0x764b
00003307: f4 30 04            B add $sp 0x4
0000330a: f8 00                 ret

0000330c: 8f 50 5f 00        C  mov $r15 0x5f50
00003310: bf ff                 ld b32 $r15 D[$r15]
00003312: f4 30 fc              add $sp -0x4
00003315: fe 49 01              mov $r9 $sp
00003318: a0 9f                 st b32 D[$r9] $r15
0000331a: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
0000331e: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
00003322: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
00003326: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
0000332a: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
0000332e: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
00003332: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
00003336: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
0000333a: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
0000333e: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
00003342: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
00003346: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
0000334a: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
0000334e: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
00003352: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
00003356: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
0000335a: 8e 00 01 01           mov $r14 0x10100
0000335e: ce ef 00              iords $r15 I[$r14]
00003361: 89 00 91 00           mov $r9 0x9100
00003365: ce 99 00              iords $r9 I[$r9]
00003368: b6 95 1f              shr b32 $r9 0x1f
0000336b: b3 94 01 08           bra b32 $r9 0x1 ne 0x3373
0000336f: 3e 6f 33 00         B lbra 0x336f
00003373: e5 f9 01 01         B or $r9 $r15 0x101
00003377: f7 e9 00              iowrs I[$r14] $r9
0000337a: 8f 00 91 00           mov $r15 0x9100
0000337e: ce f9 00              iords $r9 I[$r15]
00003381: b6 95 1f              shr b32 $r9 0x1f
00003384: b3 94 01 14           bra b32 $r9 0x1 ne 0x3398
00003388: 3e 88 33 00         B lbra 0x3388
0000338c: 90 ff 01            B add b32 $r15 $r15 0x1
0000338f: b3 fe 00 04 11        bra b32 $r15 0x400 ne 0x33a0
00003394: 3e 94 33 00         B lbra 0x3394
00003398: b2 fc               B mov b32 $r12 $r15
0000339a: 8d 00 01 01           mov $r13 0x10100
0000339e: bd f4                 clear b32 $r15
000033a0: ce de 00            B iords $r14 I[$r13]
000033a3: ce c9 00              iords $r9 I[$r12]
000033a6: b6 95 1f              shr b32 $r9 0x1f
000033a9: b3 94 01 08           bra b32 $r9 0x1 ne 0x33b1
000033ad: 3e ad 33 00         B lbra 0x33ad
000033b1: e4 e9 00 01         B and $r9 $r14 0x100
000033b5: f4 1b d7              bra ne 0x338c
000033b8: fe 49 01              mov $r9 $sp
000033bb: bf 9f                 ld b32 $r15 D[$r9]
000033bd: 89 50 5f 00           mov $r9 0x5f50
000033c1: bf 99                 ld b32 $r9 D[$r9]
000033c3: a6 f9                 cmp b32 $r15 $r9
000033c5: f4 0b 07              bra e 0x33cc
000033c8: 7e 4b 76 00           lcall 0x764b
000033cc: f4 30 04            B add $sp 0x4
000033cf: f8 00                 ret

000033d1: f4 30 fc           C  add $sp -0x4
000033d4: f9 22                 mpush $r2
000033d6: 82 50 5f 00           mov $r2 0x5f50
000033da: bf 29                 ld b32 $r9 D[$r2]
000033dc: fe 41 01              mov $r1 $sp
000033df: da 44 03 82 00        mov $r10 0x820344
000033e4: 90 11 0c              add b32 $r1 $r1 0xc
000033e7: a0 19                 st b32 D[$r1] $r9
000033e9: 7e 5b 26 00           lcall 0x265b
000033ed: b2 a0                 mov b32 $r0 $r10
000033ef: da 48 03 82 00        mov $r10 0x820348
000033f4: 7e 5b 26 00           lcall 0x265b
000033f8: bf 1f                 ld b32 $r15 D[$r1]
000033fa: bf 29                 ld b32 $r9 D[$r2]
000033fc: b2 ab                 mov b32 $r11 $r10
000033fe: b2 0a                 mov b32 $r10 $r0
00003400: a6 f9                 cmp b32 $r15 $r9
00003402: f4 0b 07              bra e 0x3409
00003405: 7e 4b 76 00           lcall 0x764b
00003409: fb 25 04            B mpopaddret $r2 0x4

0000340c: f4 30 fc           C  add $sp -0x4
0000340f: 8f 50 5f 00           mov $r15 0x5f50
00003413: f9 02                 mpush $r0
00003415: bf ff                 ld b32 $r15 D[$r15]
00003417: fe 49 01              mov $r9 $sp
0000341a: 90 99 04              add b32 $r9 $r9 0x4
0000341d: b2 a0                 mov b32 $r0 $r10
0000341f: a0 9f                 st b32 D[$r9] $r15
00003421: 0e 1c                 mov $r14 0x1c
00003423: b3 a0 00 30           bra b32 $r10 0x0 e 0x3453
00003427: bd b4                 clear b32 $r11
00003429: 0c 20                 mov $r12 0x20
0000342b: 7e 41 23 00           lcall 0x2341
0000342f: 09 01                 mov $r9 0x1
00003431: 20 09                 st b8 D[$r0] $r9
00003433: 7e d1 33 00           lcall 0x33d1
00003437: 09 6b                 mov $r9 0x6b
00003439: 35 09 19              st b8 D[$r0+0x19] $r9
0000343c: 09 65                 mov $r9 0x65
0000343e: 35 09 1a              st b8 D[$r0+0x1a] $r9
00003441: 09 79                 mov $r9 0x79
00003443: b5 0b 04              st b32 D[$r0+0x10] $r11
00003446: b5 0a 03              st b32 D[$r0+0xc] $r10
00003449: 35 09 1b              st b8 D[$r0+0x1b] $r9
0000344c: bd e4                 clear b32 $r14
0000344e: 09 80                 mov $r9 -0x80
00003450: 35 09 1c              st b8 D[$r0+0x1c] $r9
00003453: fe 49 01            B mov $r9 $sp
00003456: 90 99 04              add b32 $r9 $r9 0x4
00003459: bf 9f                 ld b32 $r15 D[$r9]
0000345b: 89 50 5f 00           mov $r9 0x5f50
0000345f: bf 99                 ld b32 $r9 D[$r9]
00003461: b2 ea                 mov b32 $r10 $r14
00003463: a6 f9                 cmp b32 $r15 $r9
00003465: f4 0b 07              bra e 0x346c
00003468: 7e 4b 76 00           lcall 0x764b
0000346c: fb 05 04            B mpopaddret $r0 0x4

0000346f: f4 30 fc           C  add $sp -0x4
00003472: 8f 50 5f 00           mov $r15 0x5f50
00003476: f9 02                 mpush $r0
00003478: bf ff                 ld b32 $r15 D[$r15]
0000347a: fe 49 01              mov $r9 $sp
0000347d: 90 99 04              add b32 $r9 $r9 0x4
00003480: b2 a0                 mov b32 $r0 $r10
00003482: a0 9f                 st b32 D[$r9] $r15
00003484: 8a 10 5d 00           mov $r10 0x5d10
00003488: 7e 0c 34 00           lcall 0x340c
0000348c: b3 a4 00 25           bra b32 $r10 0x0 ne 0x34b1
00003490: 8a 10 5d 00           mov $r10 0x5d10
00003494: 0b 02                 mov $r11 0x2
00003496: 7e 48 32 00           lcall 0x3248
0000349a: b3 a4 00 17           bra b32 $r10 0x0 ne 0x34b1
0000349e: f4 3c 02              ??? 0x2 [unknown: 00 3c 00] [unknown instruction]
000034a1: f0 03 00              sethi $r0 0x0
000034a4: fa 00 05              xdld $r0 $r0
000034a7: f8 03                 xdwait
000034a9: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
000034ad: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
000034b1: fe 49 01            B mov $r9 $sp
000034b4: 90 99 04              add b32 $r9 $r9 0x4
000034b7: bf 9f                 ld b32 $r15 D[$r9]
000034b9: 89 50 5f 00           mov $r9 0x5f50
000034bd: bf 99                 ld b32 $r9 D[$r9]
000034bf: a6 f9                 cmp b32 $r15 $r9
000034c1: f4 0b 07              bra e 0x34c8
000034c4: 7e 4b 76 00           lcall 0x764b
000034c8: fb 05 04            B mpopaddret $r0 0x4

000034cb: 8f 50 5f 00        C  mov $r15 0x5f50
000034cf: bf ff                 ld b32 $r15 D[$r15]
000034d1: f4 30 fc              add $sp -0x4
000034d4: fe 49 01              mov $r9 $sp
000034d7: a0 9f                 st b32 D[$r9] $r15
000034d9: 89 00 0f 04           mov $r9 0x40f00
000034dd: 8f 00 1f 04           mov $r15 0x41f00
000034e1: a6 a9               B cmp b32 $r10 $r9
000034e3: f4 1b 09              bra ne 0x34ec
000034e6: 0a 01                 mov $r10 0x1
000034e8: 3e f8 34 00           lbra 0x34f8
000034ec: b8 99 00 01 00      B add b32 $r9 $r9 0x100
000034f1: a6 9f                 cmp b32 $r9 $r15
000034f3: f4 1b ee              bra ne 0x34e1
000034f6: 3d a4                 clear b8 $r10
000034f8: fe 49 01            B mov $r9 $sp
000034fb: bf 9f                 ld b32 $r15 D[$r9]
000034fd: 89 50 5f 00           mov $r9 0x5f50
00003501: bf 99                 ld b32 $r9 D[$r9]
00003503: a6 f9                 cmp b32 $r15 $r9
00003505: f4 0b 07              bra e 0x350c
00003508: 7e 4b 76 00           lcall 0x764b
0000350c: f4 30 04            B add $sp 0x4
0000350f: f8 00                 ret

00003511: 89 50 5f 00        C  mov $r9 0x5f50
00003515: bf 99                 ld b32 $r9 D[$r9]
00003517: f4 30 fc              add $sp -0x4
0000351a: fe 4f 01              mov $r15 $sp
0000351d: a0 f9                 st b32 D[$r15] $r9
0000351f: 89 2c a0 10           mov $r9 0x10a02c
00003523: a6 a9                 cmp b32 $r10 $r9
00003525: f4 0b 1f              bra e 0x3544
00003528: b8 99 10 10 00        add b32 $r9 $r9 0x1010
0000352d: 8f 7c b0 10           mov $r15 0x10b07c
00003531: a6 a9               B cmp b32 $r10 $r9
00003533: f4 0b 11              bra e 0x3544
00003536: 90 99 04              add b32 $r9 $r9 0x4
00003539: a6 9f                 cmp b32 $r9 $r15
0000353b: f4 1b f6              bra ne 0x3531
0000353e: 3d a4                 clear b8 $r10
00003540: 3e 46 35 00           lbra 0x3546
00003544: 0a 01               B mov $r10 0x1
00003546: fe 49 01            B mov $r9 $sp
00003549: bf 9f                 ld b32 $r15 D[$r9]
0000354b: 89 50 5f 00           mov $r9 0x5f50
0000354f: bf 99                 ld b32 $r9 D[$r9]
00003551: a6 f9                 cmp b32 $r15 $r9
00003553: f4 0b 07              bra e 0x355a
00003556: 7e 4b 76 00           lcall 0x764b
0000355a: f4 30 04            B add $sp 0x4
0000355d: f8 00                 ret

0000355f: f4 30 fc           C  add $sp -0x4
00003562: f9 32                 mpush $r3
00003564: 98 af 09              ld b32 $r15 D[$r10+0x24]
00003567: 98 a9 08              ld b32 $r9 D[$r10+0x20]
0000356a: 8d 00 03 00           mov $r13 0x300
0000356e: 8e 50 5f 00           mov $r14 0x5f50
00003572: b6 f4 18              shl b32 $r15 0x18
00003575: b6 95 08              shr b32 $r9 0x8
00003578: fd 9f 05              or $r9 $r15
0000357b: b5 d9 08              st b32 D[$r13+0x20] $r9
0000357e: 98 af 09              ld b32 $r15 D[$r10+0x24]
00003581: bf ee                 ld b32 $r14 D[$r14]
00003583: f4 30 f8              add $sp -0x8
00003586: fe 49 01              mov $r9 $sp
00003589: b6 f5 08              shr b32 $r15 0x8
0000358c: 90 99 18              add b32 $r9 $r9 0x18
0000358f: a0 9e                 st b32 D[$r9] $r14
00003591: b5 df 09              st b32 D[$r13+0x24] $r15
00003594: 98 af 25              ld b32 $r15 D[$r10+0x94]
00003597: 98 a9 24              ld b32 $r9 D[$r10+0x90]
0000359a: bd 24                 clear b32 $r2
0000359c: 03 01                 mov $r3 0x1
0000359e: b6 f4 18              shl b32 $r15 0x18
000035a1: b6 95 08              shr b32 $r9 0x8
000035a4: fd 9f 05              or $r9 $r15
000035a7: b5 d9 04              st b32 D[$r13+0x10] $r9
000035aa: 98 a9 25              ld b32 $r9 D[$r10+0x94]
000035ad: b6 95 08              shr b32 $r9 0x8
000035b0: b5 d9 05              st b32 D[$r13+0x14] $r9
000035b3: 98 a1 0a              ld b32 $r1 D[$r10+0x28]
000035b6: 3e 0a 36 00           lbra 0x360a
000035ba: b2 10               B mov b32 $r0 $r1
000035bc: b1 16 00 01           cmp b32 $r1 0x100
000035c0: f4 0d 06              bra be 0x35c6
000035c3: 40 00 01              mov $r0 0x100
000035c6: 89 20 03 00         B mov $r9 0x320
000035ca: b0 31 00              st b32 D[$sp] $r3
000035cd: b0 91 01              st b32 D[$sp+0x4] $r9
000035d0: 8a 00 49 00           mov $r10 0x4900
000035d4: 3d b4                 clear b8 $r11
000035d6: b2 2c                 mov b32 $r12 $r2
000035d8: b2 0d                 mov b32 $r13 $r0
000035da: b2 3e                 mov b32 $r14 $r3
000035dc: 7e d7 1c 00           lcall 0x1cd7
000035e0: a6 a0                 cmp b32 $r10 $r0
000035e2: f4 1b 32              bra ne 0x3614
000035e5: 89 10 03 00           mov $r9 0x310
000035e9: b0 31 00              st b32 D[$sp] $r3
000035ec: b0 91 01              st b32 D[$sp+0x4] $r9
000035ef: 8a 00 49 00           mov $r10 0x4900
000035f3: 3d b4                 clear b8 $r11
000035f5: b2 2c                 mov b32 $r12 $r2
000035f7: b2 0d                 mov b32 $r13 $r0
000035f9: bd e4                 clear b32 $r14
000035fb: 7e d7 1c 00           lcall 0x1cd7
000035ff: a6 a0                 cmp b32 $r10 $r0
00003601: f4 1b 13              bra ne 0x3614
00003604: bc 20 20              add b32 $r2 $r2 $r0
00003607: bb 10 02              sub b32 $r1 $r0
0000360a: b3 14 00 b0         B bra b32 $r1 0x0 ne 0x35ba
0000360e: bd a4                 clear b32 $r10
00003610: 3e 16 36 00           lbra 0x3616
00003614: 0a 02               B mov $r10 0x2
00003616: fe 49 01            B mov $r9 $sp
00003619: 90 99 18              add b32 $r9 $r9 0x18
0000361c: bf 9f                 ld b32 $r15 D[$r9]
0000361e: 89 50 5f 00           mov $r9 0x5f50
00003622: bf 99                 ld b32 $r9 D[$r9]
00003624: a6 f9                 cmp b32 $r15 $r9
00003626: f4 0b 07              bra e 0x362d
00003629: 7e 4b 76 00           lcall 0x764b
0000362d: f4 30 08            B add $sp 0x8
00003630: fb 35 04              mpopaddret $r3 0x4

00003633: f4 30 f4           C  add $sp -0xc
00003636: 8d 50 5f 00           mov $r13 0x5f50
0000363a: f9 82                 mpush $r8
0000363c: bf dd                 ld b32 $r13 D[$r13]
0000363e: f4 30 f0              add $sp -0x10
00003641: fe 49 01              mov $r9 $sp
00003644: 90 99 3c              add b32 $r9 $r9 0x3c
00003647: 98 ae 06              ld b32 $r14 D[$r10+0x18]
0000364a: 98 af 07              ld b32 $r15 D[$r10+0x1c]
0000364d: a0 9d                 st b32 D[$r9] $r13
0000364f: b8 ee ff 0f 00        add b32 $r14 $r14 0xfff
00003654: 91 ff 00              adc b32 $r15 $r15 0x0
00003657: 49 00 f0              mov $r9 -0x1000
0000365a: b2 a4                 mov b32 $r4 $r10
0000365c: b2 f5                 mov b32 $r5 $r15
0000365e: 98 a6 04              ld b32 $r6 D[$r10+0x10]
00003661: 98 a7 05              ld b32 $r7 D[$r10+0x14]
00003664: ff e9 84              and $r8 $r14 $r9
00003667: bd 04                 clear b32 $r0
00003669: 7e e1 31 00           lcall 0x31e1
0000366d: bd 14                 clear b32 $r1
0000366f: 3e cd 36 00           lbra 0x36cd
00003673: fe 49 01            B mov $r9 $sp
00003676: 90 99 34              add b32 $r9 $r9 0x34
00003679: b2 7b                 mov b32 $r11 $r7
0000367b: b2 6a                 mov b32 $r10 $r6
0000367d: b0 91 00              st b32 D[$sp] $r9
00003680: b2 1d                 mov b32 $r13 $r1
00003682: b2 0c                 mov b32 $r12 $r0
00003684: 98 42 22              ld b32 $r2 D[$r4+0x88]
00003687: 98 43 23              ld b32 $r3 D[$r4+0x8c]
0000368a: 8e 20 03 00           mov $r14 0x320
0000368e: 7e 48 2e 00           lcall 0x2e48
00003692: b3 a4 00 4a           bra b32 $r10 0x0 ne 0x36dc
00003696: 49 00 10              mov $r9 0x1000
00003699: b0 91 00              st b32 D[$sp] $r9
0000369c: 89 20 03 00           mov $r9 0x320
000036a0: b0 91 02              st b32 D[$sp+0x8] $r9
000036a3: 89 10 03 00           mov $r9 0x310
000036a7: b0 a1 01              st b32 D[$sp+0x4] $r10
000036aa: b0 91 03              st b32 D[$sp+0xc] $r9
000036ad: bc 02 c0              add b32 $r12 $r0 $r2
000036b0: bc 13 d1              adc b32 $r13 $r1 $r3
000036b3: b4 a0 0d              ld b32 $r10 D[$sp+0x34]
000036b6: b4 b0 0e              ld b32 $r11 D[$sp+0x38]
000036b9: 8e 00 06 00           mov $r14 0x600
000036bd: 7e 05 1e 00           lcall 0x1e05
000036c1: b3 a4 00 1b           bra b32 $r10 0x0 ne 0x36dc
000036c5: b8 00 00 10 00        add b32 $r0 $r0 0x1000
000036ca: 91 11 00              adc b32 $r1 $r1 0x0
000036cd: a6 51               B cmp b32 $r5 $r1
000036cf: f4 0c a4              bra a 0x3673
000036d2: f4 1b 08              bra ne 0x36da
000036d5: a6 80                 cmp b32 $r8 $r0
000036d7: f4 0c 9c              bra a 0x3673
000036da: bd a4               B clear b32 $r10
000036dc: fe 49 01            B mov $r9 $sp
000036df: 90 99 3c              add b32 $r9 $r9 0x3c
000036e2: bf 9f                 ld b32 $r15 D[$r9]
000036e4: 89 50 5f 00           mov $r9 0x5f50
000036e8: bf 99                 ld b32 $r9 D[$r9]
000036ea: a6 f9                 cmp b32 $r15 $r9
000036ec: f4 0b 07              bra e 0x36f3
000036ef: 7e 4b 76 00           lcall 0x764b
000036f3: f4 30 10            B add $sp 0x10
000036f6: fb 85 0c              mpopaddret $r8 0xc

000036f9: f4 30 e4           C  add $sp -0x1c
000036fc: 8f 50 5f 00           mov $r15 0x5f50
00003700: f9 62                 mpush $r6
00003702: bf ff                 ld b32 $r15 D[$r15]
00003704: f4 30 f0              add $sp -0x10
00003707: fe 49 01              mov $r9 $sp
0000370a: 90 99 44              add b32 $r9 $r9 0x44
0000370d: 8a 44 82 11           mov $r10 0x118244
00003711: a0 9f                 st b32 D[$r9] $r15
00003713: 7e 5b 26 00           lcall 0x265b
00003717: b2 a4                 mov b32 $r4 $r10
00003719: 8a 48 82 11           mov $r10 0x118248
0000371d: 7e 5b 26 00           lcall 0x265b
00003721: b2 a1                 mov b32 $r1 $r10
00003723: 7e 49 30 00           lcall 0x3049
00003727: b2 a0                 mov b32 $r0 $r10
00003729: b3 ad 00 c0 05        bra b32 $r10 0x0 ne 0x3ce9
0000372e: 8a 44 82 11           mov $r10 0x118244
00003732: bd b4                 clear b32 $r11
00003734: 7e 6f 25 00           lcall 0x256f
00003738: 8a 48 82 11           mov $r10 0x118248
0000373c: bd b4                 clear b32 $r11
0000373e: 7e 6f 25 00           lcall 0x256f
00003742: 7e 08 3d 00           lcall 0x3d08
00003746: b2 a0                 mov b32 $r0 $r10
00003748: b3 ad 00 a1 05        bra b32 $r10 0x0 ne 0x3ce9
0000374d: 7e 80 24 00           lcall 0x2480
00003751: 7e df 1f 00           lcall 0x1fdf
00003755: b2 a0                 mov b32 $r0 $r10
00003757: b3 ad 00 92 05        bra b32 $r10 0x0 ne 0x3ce9
0000375c: 8a 6c 8c 11           mov $r10 0x118c6c
00003760: 7e 5b 26 00           lcall 0x265b
00003764: f0 a4 01              and $r10 0x1
00003767: f4 1b 10              bra ne 0x3777
0000376a: b3 49 00 4d 01        bra b32 $r4 0x0 e 0x38b7
0000376f: b3 14 00 12           bra b32 $r1 0x0 ne 0x3781
00003773: 3e b7 38 00           lbra 0x38b7
00003777: b3 49 00 61 05      B bra b32 $r4 0x0 e 0x3cd8
0000377c: b3 19 00 5c 05        bra b32 $r1 0x0 e 0x3cd8
00003781: 95 49 04            B shr b32 $r9 $r4 0x4
00003784: 95 1f 18              shr b32 $r15 $r1 0x18
00003787: 94 96 0c              shl b32 $r6 $r9 0xc
0000378a: 8c 00 00 02           mov $r12 0x20000
0000378e: 95 19 04              shr b32 $r9 $r1 0x4
00003791: bd d4                 clear b32 $r13
00003793: 94 9e 0c              shl b32 $r14 $r9 0xc
00003796: 95 45 18              shr b32 $r5 $r4 0x18
00003799: bc ec 20              add b32 $r2 $r14 $r12
0000379c: bc fd 31              adc b32 $r3 $r15 $r13
0000379f: a6 35                 cmp b32 $r3 $r5
000037a1: f4 0c 11              bra a 0x37b2
000037a4: f4 1b 08              bra ne 0x37ac
000037a7: a6 26                 cmp b32 $r2 $r6
000037a9: f4 0c 09              bra a 0x37b2
000037ac: 00 05               B mov $r0 0x5
000037ae: 3e e9 3c 00           lbra 0x3ce9
000037b2: 8a 24 a8 1f         B mov $r10 0x1fa824
000037b6: 7e 5b 26 00           lcall 0x265b
000037ba: b2 a0                 mov b32 $r0 $r10
000037bc: 8a 28 a8 1f           mov $r10 0x1fa828
000037c0: 7e 5b 26 00           lcall 0x265b
000037c4: b3 00 00 12           bra b32 $r0 0x0 e 0x37d6
000037c8: b3 a0 00 0e           bra b32 $r10 0x0 e 0x37d6
000037cc: a6 40                 cmp b32 $r4 $r0
000037ce: f4 1b 08              bra ne 0x37d6
000037d1: a6 1a                 cmp b32 $r1 $r10
000037d3: f4 0b 22              bra e 0x37f5
000037d6: 7e d6 71 00         B lcall 0x71d6
000037da: 40 9b 00              mov $r0 0x9b
000037dd: 33 ad 00 0c 05        bra b8 $r10 0x0 ne 0x3ce9
000037e2: b2 6a                 mov b32 $r10 $r6
000037e4: b2 5b                 mov b32 $r11 $r5
000037e6: b2 3d                 mov b32 $r13 $r3
000037e8: b2 2c                 mov b32 $r12 $r2
000037ea: 7e 1e 3e 00           lcall 0x3e1e
000037ee: b2 a0                 mov b32 $r0 $r10
000037f0: b3 ad 00 f9 04        bra b32 $r10 0x0 ne 0x3ce9
000037f5: 09 08               B mov $r9 0x8
000037f7: b0 31 01              st b32 D[$sp+0x4] $r3
000037fa: b0 21 00              st b32 D[$sp] $r2
000037fd: b0 91 03              st b32 D[$sp+0xc] $r9
00003800: b0 91 02              st b32 D[$sp+0x8] $r9
00003803: 8a 30 03 00           mov $r10 0x330
00003807: 0b 06                 mov $r11 0x6
00003809: 0c 01                 mov $r12 0x1
0000380b: b2 6d                 mov b32 $r13 $r6
0000380d: b2 5e                 mov b32 $r14 $r5
0000380f: 7e 07 3f 00           lcall 0x3f07
00003813: b2 a0                 mov b32 $r0 $r10
00003815: b3 ad 00 d4 04        bra b32 $r10 0x0 ne 0x3ce9
0000381a: 8a 00 04 00           mov $r10 0x400
0000381e: 4b 00 01              mov $r11 0x100
00003821: b2 6c                 mov b32 $r12 $r6
00003823: b2 5d                 mov b32 $r13 $r5
00003825: 8e 10 03 00           mov $r14 0x310
00003829: 7e d8 2d 00           lcall 0x2dd8
0000382d: b2 a0                 mov b32 $r0 $r10
0000382f: b3 ad 00 ba 04        bra b32 $r10 0x0 ne 0x3ce9
00003834: 8e 00 04 00           mov $r14 0x400
00003838: bf ef                 ld b32 $r15 D[$r14]
0000383a: d9 b3 60 1a 37        mov $r9 0x371a60b3
0000383f: a6 f9                 cmp b32 $r15 $r9
00003841: f5 1b 9e 04           bra ne 0x3cdf
00003845: 98 ef 01              ld b32 $r15 D[$r14+0x4]
00003848: d9 21 ae 3a dc        mov $r9 0xdc3aae21
0000384d: a6 f9                 cmp b32 $r15 $r9
0000384f: f5 1b 90 04           bra ne 0x3cdf
00003853: 98 e9 02              ld b32 $r9 D[$r14+0x8]
00003856: b3 9d 01 89 04        bra b32 $r9 0x1 ne 0x3cdf
0000385b: 98 e9 03              ld b32 $r9 D[$r14+0xc]
0000385e: b3 9d 00 81 04        bra b32 $r9 0x0 ne 0x3cdf
00003863: 98 ef 3e              ld b32 $r15 D[$r14+0xf8]
00003866: d9 a0 a0 a0 a0        mov $r9 0xa0a0a0a0
0000386b: a6 f9                 cmp b32 $r15 $r9
0000386d: f5 1b 72 04           bra ne 0x3cdf
00003871: 98 e9 3f              ld b32 $r9 D[$r14+0xfc]
00003874: a6 9f                 cmp b32 $r9 $r15
00003876: f5 1b 69 04           bra ne 0x3cdf
0000387a: 98 e9 1c              ld b32 $r9 D[$r14+0x70]
0000387d: a6 96                 cmp b32 $r9 $r6
0000387f: f5 1b 67 04           bra ne 0x3ce6
00003883: 98 e9 1d              ld b32 $r9 D[$r14+0x74]
00003886: a6 95                 cmp b32 $r9 $r5
00003888: f5 1b 5e 04           bra ne 0x3ce6
0000388c: 98 e9 2a              ld b32 $r9 D[$r14+0xa8]
0000388f: a6 92                 cmp b32 $r9 $r2
00003891: f5 1b 55 04           bra ne 0x3ce6
00003895: 98 e9 2b              ld b32 $r9 D[$r14+0xac]
00003898: a6 93                 cmp b32 $r9 $r3
0000389a: f5 1b 4c 04           bra ne 0x3ce6
0000389e: 18 e9 f1              ld b8 $r9 D[$r14+0xf1]
000038a1: f0 94 01              and $r9 0x1
000038a4: f4 0b 09              bra e 0x38ad
000038a7: 0a 01                 mov $r10 0x1
000038a9: 7e f9 69 00           lcall 0x69f9
000038ad: 3d 14               B clear b8 $r1
000038af: 05 01                 mov $r5 0x1
000038b1: 3d 44                 clear b8 $r4
000038b3: 3e 83 3a 00           lbra 0x3a83
000038b7: 89 50 16 00         B mov $r9 0x1650
000038bb: 98 9f 01              ld b32 $r15 D[$r9+0x4]
000038be: bf 9c                 ld b32 $r12 D[$r9]
000038c0: 89 58 16 00           mov $r9 0x1658
000038c4: bf 9d                 ld b32 $r13 D[$r9]
000038c6: 8a 00 04 00           mov $r10 0x400
000038ca: 4b 00 01              mov $r11 0x100
000038cd: 8e 20 03 00           mov $r14 0x320
000038d1: ff fd d5              or $r13 $r15 $r13
000038d4: 7e d8 2d 00           lcall 0x2dd8
000038d8: b2 a0                 mov b32 $r0 $r10
000038da: b3 ad 00 0f 04        bra b32 $r10 0x0 ne 0x3ce9
000038df: 8e 00 04 00           mov $r14 0x400
000038e3: bf ef                 ld b32 $r15 D[$r14]
000038e5: d9 b3 60 1a 37        mov $r9 0x371a60b3
000038ea: a6 f9                 cmp b32 $r15 $r9
000038ec: f4 1b 16              bra ne 0x3902
000038ef: 98 ef 01              ld b32 $r15 D[$r14+0x4]
000038f2: d9 21 ae 3a dc        mov $r9 0xdc3aae21
000038f7: a6 f9                 cmp b32 $r15 $r9
000038f9: f4 1b 09              bra ne 0x3902
000038fc: 3d 14                 clear b8 $r1
000038fe: 3e 06 3a 00           lbra 0x3a06
00003902: 8b 00 04 00         B mov $r11 0x400
00003906: 4c 00 01              mov $r12 0x100
00003909: 8a 00 05 00           mov $r10 0x500
0000390d: 7e 7a 23 00           lcall 0x237a
00003911: 8a 00 04 00           mov $r10 0x400
00003915: bd b4                 clear b32 $r11
00003917: 4c 00 01              mov $r12 0x100
0000391a: 7e 41 23 00           lcall 0x2341
0000391e: 82 00 05 00           mov $r2 0x500
00003922: bf 2f                 ld b32 $r15 D[$r2]
00003924: d9 93 9d c3 c6        mov $r9 0xc6c39d93
00003929: a6 f9                 cmp b32 $r15 $r9
0000392b: f5 1b b4 03           bra ne 0x3cdf
0000392f: 98 2f 01              ld b32 $r15 D[$r2+0x4]
00003932: d9 e6 b9 3b 8a        mov $r9 0x8a3bb9e6
00003937: a6 f9                 cmp b32 $r15 $r9
00003939: f5 1b a6 03           bra ne 0x3cdf
0000393d: 98 29 02              ld b32 $r9 D[$r2+0x8]
00003940: b3 9d 02 9f 03        bra b32 $r9 0x2 ne 0x3cdf
00003945: 98 29 03              ld b32 $r9 D[$r2+0xc]
00003948: b3 9d 00 97 03        bra b32 $r9 0x0 ne 0x3cdf
0000394d: 98 29 29              ld b32 $r9 D[$r2+0xa4]
00003950: b3 9d 00 8f 03        bra b32 $r9 0x0 ne 0x3cdf
00003955: b2 2a                 mov b32 $r10 $r2
00003957: 0b 01                 mov $r11 0x1
00003959: 0c 04                 mov $r12 0x4
0000395b: 7e a8 4d 00           lcall 0x4da8
0000395f: b2 a0                 mov b32 $r0 $r10
00003961: b3 ad 00 88 03        bra b32 $r10 0x0 ne 0x3ce9
00003966: 98 29 28              ld b32 $r9 D[$r2+0xa0]
00003969: f0 94 01              and $r9 0x1
0000396c: f4 0b 09              bra e 0x3975
0000396f: 0a 01                 mov $r10 0x1
00003971: 7e f9 69 00           lcall 0x69f9
00003975: 8f 00 05 00         B mov $r15 0x500
00003979: 98 f9 07              ld b32 $r9 D[$r15+0x1c]
0000397c: b3 94 00 12           bra b32 $r9 0x0 ne 0x398e
00003980: 98 f9 06              ld b32 $r9 D[$r15+0x18]
00003983: 40 96 00              mov $r0 0x96
00003986: b1 96 ff 00           cmp b32 $r9 0xff
0000398a: f5 0d 5f 03           bra be 0x3ce9
0000398e: 7e e1 31 00         B lcall 0x31e1
00003992: 89 00 05 00           mov $r9 0x500
00003996: fe 41 01              mov $r1 $sp
00003999: bd c4                 clear b32 $r12
0000399b: 90 11 3c              add b32 $r1 $r1 0x3c
0000399e: bd d4                 clear b32 $r13
000039a0: b0 11 00              st b32 D[$sp] $r1
000039a3: 8e 20 03 00           mov $r14 0x320
000039a7: 98 9a 04              ld b32 $r10 D[$r9+0x10]
000039aa: 98 9b 05              ld b32 $r11 D[$r9+0x14]
000039ad: 7e 48 2e 00           lcall 0x2e48
000039b1: b2 a0                 mov b32 $r0 $r10
000039b3: b3 ad 00 36 03        bra b32 $r10 0x0 ne 0x3ce9
000039b8: bf 1c                 ld b32 $r12 D[$r1]
000039ba: 98 1d 01              ld b32 $r13 D[$r1+0x4]
000039bd: 8a 00 04 00           mov $r10 0x400
000039c1: 4b 00 01              mov $r11 0x100
000039c4: 8e 20 03 00           mov $r14 0x320
000039c8: 7e d8 2d 00           lcall 0x2dd8
000039cc: b2 a0                 mov b32 $r0 $r10
000039ce: b3 ad 00 1b 03        bra b32 $r10 0x0 ne 0x3ce9
000039d3: 09 04                 mov $r9 0x4
000039d5: 8a 00 04 00           mov $r10 0x400
000039d9: 30 91 00              st b8 D[$sp] $r9
000039dc: 4b 00 01              mov $r11 0x100
000039df: 8c 40 05 00           mov $r12 0x540
000039e3: 0d 20                 mov $r13 0x20
000039e5: 0e 01                 mov $r14 0x1
000039e7: 7e 65 4f 00           lcall 0x4f65
000039eb: b2 a0                 mov b32 $r0 $r10
000039ed: b3 ad 00 fc 02        bra b32 $r10 0x0 ne 0x3ce9
000039f2: 89 00 04 00           mov $r9 0x400
000039f6: 98 9a 3b              ld b32 $r10 D[$r9+0xec]
000039f9: 7e d9 41 00           lcall 0x41d9
000039fd: b2 a0                 mov b32 $r0 $r10
000039ff: b3 ad 00 ea 02        bra b32 $r10 0x0 ne 0x3ce9
00003a04: 01 01                 mov $r1 0x1
00003a06: bd 94               B clear b32 $r9
00003a08: fe 4f 01              mov $r15 $sp
00003a0b: 90 ff 34              add b32 $r15 $r15 0x34
00003a0e: b5 f9 01              st b32 D[$r15+0x4] $r9
00003a11: a0 f9                 st b32 D[$r15] $r9
00003a13: 92 ff 08              sub b32 $r15 $r15 0x8
00003a16: b5 f9 01              st b32 D[$r15+0x4] $r9
00003a19: a0 f9                 st b32 D[$r15] $r9
00003a1b: 33 14 00 37           bra b8 $r1 0x0 ne 0x3a52
00003a1f: 89 00 04 00           mov $r9 0x400
00003a23: 18 99 f1              ld b8 $r9 D[$r9+0xf1]
00003a26: f0 94 01              and $r9 0x1
00003a29: f4 0b 09              bra e 0x3a32
00003a2c: 0a 01                 mov $r10 0x1
00003a2e: 7e f9 69 00           lcall 0x69f9
00003a32: fe 4a 01            B mov $r10 $sp
00003a35: fe 4b 01              mov $r11 $sp
00003a38: 90 aa 34              add b32 $r10 $r10 0x34
00003a3b: 90 bb 2c              add b32 $r11 $r11 0x2c
00003a3e: 7e 7a 3d 00           lcall 0x3d7a
00003a42: b2 a0                 mov b32 $r0 $r10
00003a44: b3 a0 10 0e           bra b32 $r10 0x10 e 0x3a52
00003a48: 04 01                 mov $r4 0x1
00003a4a: b3 a0 00 0a           bra b32 $r10 0x0 e 0x3a54
00003a4e: 3e e9 3c 00           lbra 0x3ce9
00003a52: 3d 44               B clear b8 $r4
00003a54: fe 49 01            B mov $r9 $sp
00003a57: 90 99 2c              add b32 $r9 $r9 0x2c
00003a5a: bf 9e                 ld b32 $r14 D[$r9]
00003a5c: 30 11 04              st b8 D[$sp+0x4] $r1
00003a5f: 98 99 01              ld b32 $r9 D[$r9+0x4]
00003a62: 8a 00 04 00           mov $r10 0x400
00003a66: 32 4b                 mov b8 $r11 $r4
00003a68: b0 91 00              st b32 D[$sp] $r9
00003a6b: fe 49 01              mov $r9 $sp
00003a6e: 90 99 34              add b32 $r9 $r9 0x34
00003a71: bf 9c                 ld b32 $r12 D[$r9]
00003a73: 98 9d 01              ld b32 $r13 D[$r9+0x4]
00003a76: 7e 21 2a 00           lcall 0x2a21
00003a7a: b2 a0                 mov b32 $r0 $r10
00003a7c: b3 ad 00 6d 02        bra b32 $r10 0x0 ne 0x3ce9
00003a81: 3d 54                 clear b8 $r5
00003a83: bd 24               B clear b32 $r2
00003a85: bd 34                 clear b32 $r3
00003a87: b0 31 00            B st b32 D[$sp] $r3
00003a8a: b0 31 01              st b32 D[$sp+0x4] $r3
00003a8d: b0 31 02              st b32 D[$sp+0x8] $r3
00003a90: b0 31 03              st b32 D[$sp+0xc] $r3
00003a93: 8a 30 03 00           mov $r10 0x330
00003a97: b2 2b                 mov b32 $r11 $r2
00003a99: 3d c4                 clear b8 $r12
00003a9b: bd d4                 clear b32 $r13
00003a9d: bd e4                 clear b32 $r14
00003a9f: 7e 07 3f 00           lcall 0x3f07
00003aa3: b2 a0                 mov b32 $r0 $r10
00003aa5: b3 ad 00 44 02        bra b32 $r10 0x0 ne 0x3ce9
00003aaa: 90 22 01              add b32 $r2 $r2 0x1
00003aad: b3 24 08 da           bra b32 $r2 0x8 ne 0x3a87
00003ab1: bd 24                 clear b32 $r2
00003ab3: bd 34                 clear b32 $r3
00003ab5: b0 31 00            B st b32 D[$sp] $r3
00003ab8: b0 31 01              st b32 D[$sp+0x4] $r3
00003abb: b0 31 02              st b32 D[$sp+0x8] $r3
00003abe: b0 31 03              st b32 D[$sp+0xc] $r3
00003ac1: 8a 48 03 00           mov $r10 0x348
00003ac5: b2 2b                 mov b32 $r11 $r2
00003ac7: 3d c4                 clear b8 $r12
00003ac9: bd d4                 clear b32 $r13
00003acb: bd e4                 clear b32 $r14
00003acd: 7e 07 3f 00           lcall 0x3f07
00003ad1: b2 a0                 mov b32 $r0 $r10
00003ad3: b3 ad 00 16 02        bra b32 $r10 0x0 ne 0x3ce9
00003ad8: 90 22 01              add b32 $r2 $r2 0x1
00003adb: b3 24 08 da           bra b32 $r2 0x8 ne 0x3ab5
00003adf: 33 54 00 3f           bra b8 $r5 0x0 ne 0x3b1e
00003ae3: 33 14 00 20           bra b8 $r1 0x0 ne 0x3b03
00003ae7: 33 40 00 1c           bra b8 $r4 0x0 e 0x3b03
00003aeb: 89 00 04 00           mov $r9 0x400
00003aef: 98 9a 1c              ld b32 $r10 D[$r9+0x70]
00003af2: 98 9b 1d              ld b32 $r11 D[$r9+0x74]
00003af5: 7e b8 3e 00           lcall 0x3eb8
00003af9: b2 a0                 mov b32 $r0 $r10
00003afb: b3 a0 00 2d           bra b32 $r10 0x0 e 0x3b28
00003aff: 3e e9 3c 00           lbra 0x3ce9
00003b03: 89 00 04 00         B mov $r9 0x400
00003b07: 98 9c 2a              ld b32 $r12 D[$r9+0xa8]
00003b0a: 98 9d 2b              ld b32 $r13 D[$r9+0xac]
00003b0d: 98 9a 1c              ld b32 $r10 D[$r9+0x70]
00003b10: 98 9b 1d              ld b32 $r11 D[$r9+0x74]
00003b13: 7e 1e 3e 00           lcall 0x3e1e
00003b17: b2 a0                 mov b32 $r0 $r10
00003b19: b3 ad 00 d0 01        bra b32 $r10 0x0 ne 0x3ce9
00003b1e: 33 1d 00 89 00      B bra b8 $r1 0x0 ne 0x3ba7
00003b23: 33 5d 00 d7 00        bra b8 $r5 0x0 ne 0x3bfa
00003b28: 09 08               B mov $r9 0x8
00003b2a: 82 00 04 00           mov $r2 0x400
00003b2e: 98 2e 26              ld b32 $r14 D[$r2+0x98]
00003b31: 98 2f 27              ld b32 $r15 D[$r2+0x9c]
00003b34: 8a 30 03 00           mov $r10 0x330
00003b38: b0 f1 01              st b32 D[$sp+0x4] $r15
00003b3b: b0 e1 00              st b32 D[$sp] $r14
00003b3e: b0 91 03              st b32 D[$sp+0xc] $r9
00003b41: b0 91 02              st b32 D[$sp+0x8] $r9
00003b44: 0b 06                 mov $r11 0x6
00003b46: 0c 01                 mov $r12 0x1
00003b48: 98 2d 1c              ld b32 $r13 D[$r2+0x70]
00003b4b: 98 2e 1d              ld b32 $r14 D[$r2+0x74]
00003b4e: 7e 07 3f 00           lcall 0x3f07
00003b52: b2 a0                 mov b32 $r0 $r10
00003b54: b3 ad 00 95 01        bra b32 $r10 0x0 ne 0x3ce9
00003b59: b5 2a 3f              st b32 D[$r2+0xfc] $r10
00003b5c: b5 2a 3e              st b32 D[$r2+0xf8] $r10
00003b5f: 98 2b 1c              ld b32 $r11 D[$r2+0x70]
00003b62: 98 2c 1d              ld b32 $r12 D[$r2+0x74]
00003b65: b2 2a                 mov b32 $r10 $r2
00003b67: 7e 70 2d 00           lcall 0x2d70
00003b6b: b2 a0                 mov b32 $r0 $r10
00003b6d: b3 ad 00 7c 01        bra b32 $r10 0x0 ne 0x3ce9
00003b72: b2 2a                 mov b32 $r10 $r2
00003b74: 7e 5f 35 00           lcall 0x355f
00003b78: b2 a0                 mov b32 $r0 $r10
00003b7a: b3 ad 00 6f 01        bra b32 $r10 0x0 ne 0x3ce9
00003b7f: b2 2a                 mov b32 $r10 $r2
00003b81: 7e 33 36 00           lcall 0x3633
00003b85: b2 a0                 mov b32 $r0 $r10
00003b87: b3 ad 00 62 01        bra b32 $r10 0x0 ne 0x3ce9
00003b8c: 7e 87 31 00           lcall 0x3187
00003b90: 89 00 48 00           mov $r9 0x4800
00003b94: 20 9a                 st b8 D[$r9] $r10
00003b96: b2 2a                 mov b32 $r10 $r2
00003b98: 7e 55 4b 00           lcall 0x4b55
00003b9c: b2 a0                 mov b32 $r0 $r10
00003b9e: b3 a9 00 b8 00        bra b32 $r10 0x0 e 0x3c56
00003ba3: 3e e9 3c 00           lbra 0x3ce9
00003ba7: 09 08               B mov $r9 0x8
00003ba9: 81 00 04 00           mov $r1 0x400
00003bad: 98 1c 2a              ld b32 $r12 D[$r1+0xa8]
00003bb0: 98 1d 2b              ld b32 $r13 D[$r1+0xac]
00003bb3: 8a 30 03 00           mov $r10 0x330
00003bb7: b0 d1 01              st b32 D[$sp+0x4] $r13
00003bba: b0 c1 00              st b32 D[$sp] $r12
00003bbd: b0 91 03              st b32 D[$sp+0xc] $r9
00003bc0: b0 91 02              st b32 D[$sp+0x8] $r9
00003bc3: 0b 06                 mov $r11 0x6
00003bc5: 0c 01                 mov $r12 0x1
00003bc7: 98 1d 1c              ld b32 $r13 D[$r1+0x70]
00003bca: 98 1e 1d              ld b32 $r14 D[$r1+0x74]
00003bcd: 7e 07 3f 00           lcall 0x3f07
00003bd1: b2 a0                 mov b32 $r0 $r10
00003bd3: b3 ad 00 16 01        bra b32 $r10 0x0 ne 0x3ce9
00003bd8: 8a 00 05 00           mov $r10 0x500
00003bdc: b2 1b                 mov b32 $r11 $r1
00003bde: 0c 01                 mov $r12 0x1
00003be0: 7e 9d 50 00           lcall 0x509d
00003be4: b2 a0                 mov b32 $r0 $r10
00003be6: b3 ad 00 03 01        bra b32 $r10 0x0 ne 0x3ce9
00003beb: 98 1b 3b              ld b32 $r11 D[$r1+0xec]
00003bee: 8a d0 82 11           mov $r10 0x1182d0
00003bf2: f1 b4 ff 0f           and $r11 0xfff
00003bf6: 7e 6f 25 00           lcall 0x256f
00003bfa: 89 00 04 00         B mov $r9 0x400
00003bfe: 98 9f 29              ld b32 $r15 D[$r9+0xa4]
00003c01: 98 99 28              ld b32 $r9 D[$r9+0xa0]
00003c04: fd 9f 05              or $r9 $r15
00003c07: f4 0b 1a              bra e 0x3c21
00003c0a: 8a 1c 82 11           mov $r10 0x11821c
00003c0e: 7e 5b 26 00           lcall 0x265b
00003c12: 89 00 00 02           mov $r9 0x20000
00003c16: ff a9 b5              or $r11 $r10 $r9
00003c19: 8a 1c 82 11           mov $r10 0x11821c
00003c1d: 7e 6f 25 00           lcall 0x256f
00003c21: 89 00 04 00         B mov $r9 0x400
00003c25: 98 9e 26              ld b32 $r14 D[$r9+0x98]
00003c28: 98 9f 27              ld b32 $r15 D[$r9+0x9c]
00003c2b: b0 f1 01              st b32 D[$sp+0x4] $r15
00003c2e: b0 e1 00              st b32 D[$sp] $r14
00003c31: 98 9d 1c              ld b32 $r13 D[$r9+0x70]
00003c34: 98 9e 1d              ld b32 $r14 D[$r9+0x74]
00003c37: 09 08                 mov $r9 0x8
00003c39: 8a 30 03 00           mov $r10 0x330
00003c3d: b0 91 03              st b32 D[$sp+0xc] $r9
00003c40: b0 91 02              st b32 D[$sp+0x8] $r9
00003c43: 0b 06                 mov $r11 0x6
00003c45: 0c 01                 mov $r12 0x1
00003c47: 7e 07 3f 00           lcall 0x3f07
00003c4b: b2 a0                 mov b32 $r0 $r10
00003c4d: b3 ad 00 9c 00        bra b32 $r10 0x0 ne 0x3ce9
00003c52: 33 54 00 2a           bra b8 $r5 0x0 ne 0x3c7c
00003c56: df a0 a0 a0 a0      B mov $r15 0xa0a0a0a0
00003c5b: 89 00 04 00           mov $r9 0x400
00003c5f: b5 9f 3f              st b32 D[$r9+0xfc] $r15
00003c62: b5 9f 3e              st b32 D[$r9+0xf8] $r15
00003c65: bd f4                 clear b32 $r15
00003c67: b2 9a                 mov b32 $r10 $r9
00003c69: b5 9f 12              st b32 D[$r9+0x48] $r15
00003c6c: 98 9b 1c              ld b32 $r11 D[$r9+0x70]
00003c6f: 98 9c 1d              ld b32 $r12 D[$r9+0x74]
00003c72: 7e 70 2d 00           lcall 0x2d70
00003c76: b2 a0                 mov b32 $r0 $r10
00003c78: b3 a4 00 71           bra b32 $r10 0x0 ne 0x3ce9
00003c7c: 8a 00 04 00         B mov $r10 0x400
00003c80: 7e 45 4d 00           lcall 0x4d45
00003c84: b2 a0                 mov b32 $r0 $r10
00003c86: b3 a4 00 63           bra b32 $r10 0x0 ne 0x3ce9
00003c8a: 89 00 04 00           mov $r9 0x400
00003c8e: b0 a1 03              st b32 D[$sp+0xc] $r10
00003c91: 98 9a 1c              ld b32 $r10 D[$r9+0x70]
00003c94: 98 9b 1d              ld b32 $r11 D[$r9+0x74]
00003c97: 49 00 f0              mov $r9 -0x1000
00003c9a: b2 be                 mov b32 $r14 $r11
00003c9c: b2 ad                 mov b32 $r13 $r10
00003c9e: b8 aa ff 10 00        add b32 $r10 $r10 0x10ff
00003ca3: 91 bb 00              adc b32 $r11 $r11 0x0
00003ca6: fd a9 04              and $r10 $r9
00003ca9: 09 08                 mov $r9 0x8
00003cab: b0 b1 01              st b32 D[$sp+0x4] $r11
00003cae: b0 a1 00              st b32 D[$sp] $r10
00003cb1: b0 91 02              st b32 D[$sp+0x8] $r9
00003cb4: 8a 30 03 00           mov $r10 0x330
00003cb8: 0b 06                 mov $r11 0x6
00003cba: 0c 01                 mov $r12 0x1
00003cbc: 7e 07 3f 00           lcall 0x3f07
00003cc0: b2 a0                 mov b32 $r0 $r10
00003cc2: b3 a4 00 27           bra b32 $r10 0x0 ne 0x3ce9
00003cc6: 7e ea 2f 00           lcall 0x2fea
00003cca: b2 a0                 mov b32 $r0 $r10
00003ccc: b3 a4 00 1d           bra b32 $r10 0x0 ne 0x3ce9
00003cd0: 7e 5b 70 00           lcall 0x705b
00003cd4: 3e e9 3c 00           lbra 0x3ce9
00003cd8: 40 9c 00            B mov $r0 0x9c
00003cdb: 3e e9 3c 00           lbra 0x3ce9
00003cdf: 40 89 00            B mov $r0 0x89
00003ce2: 3e e9 3c 00           lbra 0x3ce9
00003ce6: 40 8a 00            B mov $r0 0x8a
00003ce9: fe 49 01            B mov $r9 $sp
00003cec: 90 99 44              add b32 $r9 $r9 0x44
00003cef: bf 9f                 ld b32 $r15 D[$r9]
00003cf1: 89 50 5f 00           mov $r9 0x5f50
00003cf5: bf 99                 ld b32 $r9 D[$r9]
00003cf7: b2 0a                 mov b32 $r10 $r0
00003cf9: a6 f9                 cmp b32 $r15 $r9
00003cfb: f4 0b 07              bra e 0x3d02
00003cfe: 7e 4b 76 00           lcall 0x764b
00003d02: f4 30 10            B add $sp 0x10
00003d05: fb 65 1c              mpopaddret $r6 0x1c

00003d08: f4 30 fc           C  add $sp -0x4
00003d0b: 8f 50 5f 00           mov $r15 0x5f50
00003d0f: f9 02                 mpush $r0
00003d11: bf ff                 ld b32 $r15 D[$r15]
00003d13: fe 49 01              mov $r9 $sp
00003d16: 90 99 04              add b32 $r9 $r9 0x4
00003d19: 8a 1c a8 1f           mov $r10 0x1fa81c
00003d1d: a0 9f                 st b32 D[$r9] $r15
00003d1f: 7e 5b 26 00           lcall 0x265b
00003d23: 95 a0 04              shr b32 $r0 $r10 0x4
00003d26: 8a 20 a8 1f           mov $r10 0x1fa820
00003d2a: b6 04 0c              shl b32 $r0 0xc
00003d2d: 7e 5b 26 00           lcall 0x265b
00003d31: b6 a5 04              shr b32 $r10 0x4
00003d34: b6 a4 0c              shl b32 $r10 0xc
00003d37: a6 0a                 cmp b32 $r0 $r10
00003d39: f4 0d 25              bra be 0x3d5e
00003d3c: 8a 14 a8 1f           mov $r10 0x1fa814
00003d40: 7e 5b 26 00           lcall 0x265b
00003d44: b2 a0                 mov b32 $r0 $r10
00003d46: 8a 18 a8 1f           mov $r10 0x1fa818
00003d4a: 7e 5b 26 00           lcall 0x265b
00003d4e: fd 0a 05              or $r0 $r10
00003d51: c7 00 64              extr $r0 $r0 0x4:0x7
00003d54: b3 04 00 0a           bra b32 $r0 0x0 ne 0x3d5e
00003d58: bd a4                 clear b32 $r10
00003d5a: 3e 60 3d 00           lbra 0x3d60
00003d5e: 0a 05               B mov $r10 0x5
00003d60: fe 49 01            B mov $r9 $sp
00003d63: 90 99 04              add b32 $r9 $r9 0x4
00003d66: bf 9f                 ld b32 $r15 D[$r9]
00003d68: 89 50 5f 00           mov $r9 0x5f50
00003d6c: bf 99                 ld b32 $r9 D[$r9]
00003d6e: a6 f9                 cmp b32 $r15 $r9
00003d70: f4 0b 07              bra e 0x3d77
00003d73: 7e 4b 76 00           lcall 0x764b
00003d77: fb 05 04            B mpopaddret $r0 0x4

00003d7a: f4 30 fc           C  add $sp -0x4
00003d7d: 8f 50 5f 00           mov $r15 0x5f50
00003d81: f9 32                 mpush $r3
00003d83: bf ff                 ld b32 $r15 D[$r15]
00003d85: fe 49 01              mov $r9 $sp
00003d88: 90 99 10              add b32 $r9 $r9 0x10
00003d8b: b2 a2                 mov b32 $r2 $r10
00003d8d: a0 9f                 st b32 D[$r9] $r15
00003d8f: b2 b3                 mov b32 $r3 $r11
00003d91: 8a 1c 82 11           mov $r10 0x11821c
00003d95: 7e 5b 26 00           lcall 0x265b
00003d99: 89 00 00 02           mov $r9 0x20000
00003d9d: fd a9 04              and $r10 $r9
00003da0: f4 0b 61              bra e 0x3e01
00003da3: 8a 24 a8 1f           mov $r10 0x1fa824
00003da7: 7e 5b 26 00           lcall 0x265b
00003dab: 95 a9 04              shr b32 $r9 $r10 0x4
00003dae: 95 a1 18              shr b32 $r1 $r10 0x18
00003db1: 94 90 0c              shl b32 $r0 $r9 0xc
00003db4: 8a 28 a8 1f           mov $r10 0x1fa828
00003db8: 7e 5b 26 00           lcall 0x265b
00003dbc: 8c 00 00 02           mov $r12 0x20000
00003dc0: 95 a9 04              shr b32 $r9 $r10 0x4
00003dc3: 95 af 18              shr b32 $r15 $r10 0x18
00003dc6: 94 9e 0c              shl b32 $r14 $r9 0xc
00003dc9: bd d4                 clear b32 $r13
00003dcb: bc ec e0              add b32 $r14 $r14 $r12
00003dce: bc fd f1              adc b32 $r15 $r15 $r13
00003dd1: a6 1f                 cmp b32 $r1 $r15
00003dd3: f4 0c 2e              bra a 0x3e01
00003dd6: f4 1b 08              bra ne 0x3dde
00003dd9: a6 0e                 cmp b32 $r0 $r14
00003ddb: f4 0c 26              bra a 0x3e01
00003dde: bc e0 c2            B sub b32 $r12 $r14 $r0
00003de1: bc f1 d3              sbb b32 $r13 $r15 $r1
00003de4: 89 00 00 10           mov $r9 0x100000
00003de8: a6 c9                 cmp b32 $r12 $r9
00003dea: f4 1b 17              bra ne 0x3e01
00003ded: b3 d4 00 14           bra b32 $r13 0x0 ne 0x3e01
00003df1: b5 21 01              st b32 D[$r2+0x4] $r1
00003df4: a0 20                 st b32 D[$r2] $r0
00003df6: b5 3f 01              st b32 D[$r3+0x4] $r15
00003df9: a0 3e                 st b32 D[$r3] $r14
00003dfb: bd a4                 clear b32 $r10
00003dfd: 3e 04 3e 00           lbra 0x3e04
00003e01: 4a 91 00            B mov $r10 0x91
00003e04: fe 49 01            B mov $r9 $sp
00003e07: 90 99 10              add b32 $r9 $r9 0x10
00003e0a: bf 9f                 ld b32 $r15 D[$r9]
00003e0c: 89 50 5f 00           mov $r9 0x5f50
00003e10: bf 99                 ld b32 $r9 D[$r9]
00003e12: a6 f9                 cmp b32 $r15 $r9
00003e14: f4 0b 07              bra e 0x3e1b
00003e17: 7e 4b 76 00           lcall 0x764b
00003e1b: fb 35 04            B mpopaddret $r3 0x4

00003e1e: f4 30 fc           C  add $sp -0x4
00003e21: 8f 50 5f 00           mov $r15 0x5f50
00003e25: f9 52                 mpush $r5
00003e27: bf ff                 ld b32 $r15 D[$r15]
00003e29: fe 49 01              mov $r9 $sp
00003e2c: 90 99 18              add b32 $r9 $r9 0x18
00003e2f: b2 b5                 mov b32 $r5 $r11
00003e31: b2 c2                 mov b32 $r2 $r12
00003e33: b2 d3                 mov b32 $r3 $r13
00003e35: a0 9f                 st b32 D[$r9] $r15
00003e37: b2 a4                 mov b32 $r4 $r10
00003e39: 8a 28 a8 1f           mov $r10 0x1fa828
00003e3d: 7e 5b 26 00           lcall 0x265b
00003e41: b2 a0                 mov b32 $r0 $r10
00003e43: 8a 24 a8 1f           mov $r10 0x1fa824
00003e47: 7e 5b 26 00           lcall 0x265b
00003e4b: b2 a1                 mov b32 $r1 $r10
00003e4d: 0a 05                 mov $r10 0x5
00003e4f: a6 10                 cmp b32 $r1 $r0
00003e51: f4 08 4d              bra b 0x3e9e
00003e54: f0 04 0f              and $r0 0xf
00003e57: 8a 28 a8 1f           mov $r10 0x1fa828
00003e5b: b2 0b                 mov b32 $r11 $r0
00003e5d: 7e 6f 25 00           lcall 0x256f
00003e61: c4 1f 0f              and $r15 $r1 0xf
00003e64: 94 59 14              shl b32 $r9 $r5 0x14
00003e67: 8a 24 a8 1f           mov $r10 0x1fa824
00003e6b: 95 4b 0c              shr b32 $r11 $r4 0xc
00003e6e: ff 9b b5              or $r11 $r9 $r11
00003e71: b6 b4 04              shl b32 $r11 0x4
00003e74: fd bf 05              or $r11 $r15
00003e77: 7e 6f 25 00           lcall 0x256f
00003e7b: 7e af 7b 00           lcall 0x7baf
00003e7f: 92 2e 01              sub b32 $r14 $r2 0x1
00003e82: 93 3f 00              sbb b32 $r15 $r3 0x0
00003e85: 94 f9 14              shl b32 $r9 $r15 0x14
00003e88: 95 eb 0c              shr b32 $r11 $r14 0xc
00003e8b: 8a 28 a8 1f           mov $r10 0x1fa828
00003e8f: ff 9b b5              or $r11 $r9 $r11
00003e92: b6 b4 04              shl b32 $r11 0x4
00003e95: fd b0 05              or $r11 $r0
00003e98: 7e 6f 25 00           lcall 0x256f
00003e9c: bd a4                 clear b32 $r10
00003e9e: fe 49 01            B mov $r9 $sp
00003ea1: 90 99 18              add b32 $r9 $r9 0x18
00003ea4: bf 9f                 ld b32 $r15 D[$r9]
00003ea6: 89 50 5f 00           mov $r9 0x5f50
00003eaa: bf 99                 ld b32 $r9 D[$r9]
00003eac: a6 f9                 cmp b32 $r15 $r9
00003eae: f4 0b 07              bra e 0x3eb5
00003eb1: 7e 4b 76 00           lcall 0x764b
00003eb5: fb 55 04            B mpopaddret $r5 0x4

00003eb8: f4 30 fc           C  add $sp -0x4
00003ebb: f9 32                 mpush $r3
00003ebd: 83 50 5f 00           mov $r3 0x5f50
00003ec1: bf 39                 ld b32 $r9 D[$r3]
00003ec3: b2 b1                 mov b32 $r1 $r11
00003ec5: b2 a0                 mov b32 $r0 $r10
00003ec7: fe 42 01              mov $r2 $sp
00003eca: 90 22 10              add b32 $r2 $r2 0x10
00003ecd: a0 29                 st b32 D[$r2] $r9
00003ecf: 7e af 7b 00           lcall 0x7baf
00003ed3: 8a 24 a8 1f           mov $r10 0x1fa824
00003ed7: 7e 5b 26 00           lcall 0x265b
00003edb: b6 14 14              shl b32 $r1 0x14
00003ede: c4 ab 0f              and $r11 $r10 0xf
00003ee1: b6 05 0c              shr b32 $r0 0xc
00003ee4: 8a 24 a8 1f           mov $r10 0x1fa824
00003ee8: ff 10 05              or $r0 $r1 $r0
00003eeb: b6 04 04              shl b32 $r0 0x4
00003eee: ff 0b b5              or $r11 $r0 $r11
00003ef1: 7e 6f 25 00           lcall 0x256f
00003ef5: bf 2f                 ld b32 $r15 D[$r2]
00003ef7: bf 39                 ld b32 $r9 D[$r3]
00003ef9: bd a4                 clear b32 $r10
00003efb: a6 f9                 cmp b32 $r15 $r9
00003efd: f4 0b 07              bra e 0x3f04
00003f00: 7e 4b 76 00           lcall 0x764b
00003f04: fb 35 04            B mpopaddret $r3 0x4

00003f07: f4 30 fc           C  add $sp -0x4
00003f0a: 89 50 5f 00           mov $r9 0x5f50
00003f0e: f9 42                 mpush $r4
00003f10: bf 99                 ld b32 $r9 D[$r9]
00003f12: fe 4f 01              mov $r15 $sp
00003f15: 90 ff 14              add b32 $r15 $r15 0x14
00003f18: b2 a2                 mov b32 $r2 $r10
00003f1a: a0 f9                 st b32 D[$r15] $r9
00003f1c: 98 a9 05              ld b32 $r9 D[$r10+0x14]
00003f1f: b4 30 09              ld b32 $r3 D[$sp+0x24]
00003f22: b2 da                 mov b32 $r10 $r13
00003f24: b4 40 0a              ld b32 $r4 D[$sp+0x28]
00003f27: b2 ed                 mov b32 $r13 $r14
00003f29: b4 e0 07              ld b32 $r14 D[$sp+0x1c]
00003f2c: b4 f0 08              ld b32 $r15 D[$sp+0x20]
00003f2f: a6 b9                 cmp b32 $r11 $r9
00003f31: f4 18 2d              bra ae 0x3f5e
00003f34: 33 c0 00 43           bra b8 $r12 0x0 e 0x3f77
00003f38: ff ea 95              or $r9 $r14 $r10
00003f3b: f1 94 ff 0f           and $r9 0xfff
00003f3f: f4 1b 1f              bra ne 0x3f5e
00003f42: b6 d4 14              shl b32 $r13 0x14
00003f45: 95 a9 0c              shr b32 $r9 $r10 0xc
00003f48: 92 ee 01              sub b32 $r14 $r14 0x1
00003f4b: 93 ff 00              sbb b32 $r15 $r15 0x0
00003f4e: ff d9 c5              or $r12 $r13 $r9
00003f51: 95 ed 0c              shr b32 $r13 $r14 0xc
00003f54: 94 f9 14              shl b32 $r9 $r15 0x14
00003f57: ff 9d 15              or $r1 $r9 $r13
00003f5a: 3e 7b 3f 00           lbra 0x3f7b
00003f5e: 0a 01               B mov $r10 0x1
00003f60: fe 49 01            B mov $r9 $sp
00003f63: 90 99 14              add b32 $r9 $r9 0x14
00003f66: bf 9f                 ld b32 $r15 D[$r9]
00003f68: 89 50 5f 00           mov $r9 0x5f50
00003f6c: bf 99                 ld b32 $r9 D[$r9]
00003f6e: a6 f9                 cmp b32 $r15 $r9
00003f70: f4 0b 41              bra e 0x3fb1
00003f73: 3e ad 3f 00           lbra 0x3fad
00003f77: 0c ff               B mov $r12 -0x1
00003f79: bd 14                 clear b32 $r1
00003f7b: 98 2a 04            B ld b32 $r10 D[$r2+0x10]
00003f7e: 94 c9 04              shl b32 $r9 $r12 0x4
00003f81: 94 b0 03              shl b32 $r0 $r11 0x3
00003f84: c4 3b 0f              and $r11 $r3 0xf
00003f87: bc 0a a0              add b32 $r10 $r0 $r10
00003f8a: ff 9b b5              or $r11 $r9 $r11
00003f8d: 7e 6f 25 00           lcall 0x256f
00003f91: 98 2a 04              ld b32 $r10 D[$r2+0x10]
00003f94: 94 19 04              shl b32 $r9 $r1 0x4
00003f97: c4 4b 0f              and $r11 $r4 0xf
00003f9a: ff 9b b5              or $r11 $r9 $r11
00003f9d: 90 aa 04              add b32 $r10 $r10 0x4
00003fa0: bc a0 a0              add b32 $r10 $r10 $r0
00003fa3: 7e 6f 25 00           lcall 0x256f
00003fa7: bd a4                 clear b32 $r10
00003fa9: 3e 60 3f 00           lbra 0x3f60
00003fad: 7e 4b 76 00         B lcall 0x764b
00003fb1: fb 45 04            B mpopaddret $r4 0x4

00003fb4: 8f 50 5f 00        C  mov $r15 0x5f50
00003fb8: bf ff                 ld b32 $r15 D[$r15]
00003fba: f4 30 fc              add $sp -0x4
00003fbd: fe 49 01              mov $r9 $sp
00003fc0: 0e 1c                 mov $r14 0x1c
00003fc2: a0 9f                 st b32 D[$r9] $r15
00003fc4: b3 b9 00 f0 01        bra b32 $r11 0x0 e 0x41b4
00003fc9: 58 b9 01              ld b16 $r9 D[$r11+0x2]
00003fcc: 0e 1d                 mov $r14 0x1d
00003fce: 73 9d 02 e6 01        bra b16 $r9 0x2 ne 0x41b4
00003fd3: 0e 1c                 mov $r14 0x1c
00003fd5: b3 c9 00 df 01        bra b32 $r12 0x0 e 0x41b4
00003fda: b3 a9 0d 19 01        bra b32 $r10 0xd e 0x40f3
00003fdf: b0 a6 0d              cmp b32 $r10 0xd
00003fe2: f4 0c 49              bra a 0x402b
00003fe5: b3 a9 08 c7 00        bra b32 $r10 0x8 e 0x40ac
00003fea: b0 a6 08              cmp b32 $r10 0x8
00003fed: f4 0c 24              bra a 0x4011
00003ff0: b3 a9 04 87 00        bra b32 $r10 0x4 e 0x4077
00003ff5: b0 a6 04              cmp b32 $r10 0x4
00003ff8: f4 0c 0c              bra a 0x4004
00003ffb: b3 ad 03 cf 01        bra b32 $r10 0x3 ne 0x41ca
00004000: 3e 5b 41 00           lbra 0x415b
00004004: b3 a0 06 7c         B bra b32 $r10 0x6 e 0x4080
00004008: b3 ad 07 c2 01        bra b32 $r10 0x7 ne 0x41ca
0000400d: 3e 96 40 00           lbra 0x4096
00004011: b3 a9 0a c7 00      B bra b32 $r10 0xa e 0x40d8
00004016: b0 a6 0a              cmp b32 $r10 0xa
00004019: f5 08 a7 00           bra b 0x40c0
0000401d: b3 a9 0b c4 00        bra b32 $r10 0xb e 0x40e1
00004022: b3 ad 0c a8 01        bra b32 $r10 0xc ne 0x41ca
00004027: 3e ea 40 00           lbra 0x40ea
0000402b: b3 a9 12 30 01      B bra b32 $r10 0x12 e 0x415b
00004030: b0 a6 12              cmp b32 $r10 0x12
00004033: f4 0c 1d              bra a 0x4050
00004036: b3 a9 0f d8 00        bra b32 $r10 0xf e 0x410e
0000403b: b0 a6 0f              cmp b32 $r10 0xf
0000403e: f5 08 c7 00           bra b 0x4105
00004042: b3 a9 10 07 01        bra b32 $r10 0x10 e 0x4149
00004047: b3 ad 11 83 01        bra b32 $r10 0x11 ne 0x41ca
0000404c: 3e 99 41 00           lbra 0x4199
00004050: b3 a9 15 26 01      B bra b32 $r10 0x15 e 0x4176
00004055: b0 a6 15              cmp b32 $r10 0x15
00004058: f4 0c 11              bra a 0x4069
0000405b: b3 a9 13 09 01        bra b32 $r10 0x13 e 0x4164
00004060: b3 ad 14 6a 01        bra b32 $r10 0x14 ne 0x41ca
00004065: 3e 6d 41 00           lbra 0x416d
00004069: b3 a9 16 16 01      B bra b32 $r10 0x16 e 0x417f
0000406e: b3 ad 17 5c 01        bra b32 $r10 0x17 ne 0x41ca
00004073: 3e 8c 41 00           lbra 0x418c
00004077: 98 bb 02            B ld b32 $r11 D[$r11+0x8]
0000407a: a0 cb                 st b32 D[$r12] $r11
0000407c: 3e b2 41 00           lbra 0x41b2
00004080: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
00004083: b1 96 00 02           cmp b32 $r9 0x200
00004087: f5 0c 43 01           bra a 0x41ca
0000408b: b2 ca                 mov b32 $r10 $r12
0000408d: b8 bb 14 04 00        add b32 $r11 $r11 0x414
00004092: 3e d2 40 00           lbra 0x40d2
00004096: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
00004099: b1 96 00 02           cmp b32 $r9 0x200
0000409d: f5 0c 2d 01           bra a 0x41ca
000040a1: b2 ca                 mov b32 $r10 $r12
000040a3: b8 bb 14 06 00        add b32 $r11 $r11 0x614
000040a8: 3e d2 40 00           lbra 0x40d2
000040ac: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
000040af: b1 96 00 02           cmp b32 $r9 0x200
000040b3: f5 0c 17 01           bra a 0x41ca
000040b7: b2 ca                 mov b32 $r10 $r12
000040b9: 90 bb 14              add b32 $r11 $r11 0x14
000040bc: 3e d2 40 00           lbra 0x40d2
000040c0: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
000040c3: b1 96 00 02           cmp b32 $r9 0x200
000040c7: f5 0c 03 01           bra a 0x41ca
000040cb: b2 ca                 mov b32 $r10 $r12
000040cd: b8 bb 14 02 00        add b32 $r11 $r11 0x214
000040d2: b2 9c               B mov b32 $r12 $r9
000040d4: 3e ae 41 00           lbra 0x41ae
000040d8: b8 b9 18 08 00      B add b32 $r9 $r11 0x818
000040dd: 3e f8 40 00           lbra 0x40f8
000040e1: b8 b9 1a 08 00      B add b32 $r9 $r11 0x81a
000040e6: 3e f8 40 00           lbra 0x40f8
000040ea: b8 b9 14 08 00      B add b32 $r9 $r11 0x814
000040ef: 3e f8 40 00           lbra 0x40f8
000040f3: b8 b9 16 08 00      B add b32 $r9 $r11 0x816
000040f8: 7f 99               B ld b16 $r9 D[$r9]
000040fa: bd e4                 clear b32 $r14
000040fc: f0 93 00              sethi $r9 0x0
000040ff: a0 c9                 st b32 D[$r12] $r9
00004101: 3e b4 41 00           lbra 0x41b4
00004105: b8 b9 1c 08 00      B add b32 $r9 $r11 0x81c
0000410a: 3e 84 41 00           lbra 0x4184
0000410e: b8 be 20 08 00      B add b32 $r14 $r11 0x820
00004113: b8 b9 78 08 00        add b32 $r9 $r11 0x878
00004118: bd d4                 clear b32 $r13
0000411a: bf 9b                 ld b32 $r11 D[$r9]
0000411c: 0a ff                 mov $r10 -0x1
0000411e: 3e 40 41 00           lbra 0x4140
00004122: bf e9               B ld b32 $r9 D[$r14]
00004124: 98 ef 01              ld b32 $r15 D[$r14+0x4]
00004127: bc c9 98              ld b32 $r9 D[$r12+$r9*0x4]
0000412a: a6 9f                 cmp b32 $r9 $r15
0000412c: f4 18 0e              bra ae 0x413a
0000412f: a6 9a                 cmp b32 $r9 $r10
00004131: f4 0b 09              bra e 0x413a
00004134: 0e 17                 mov $r14 0x17
00004136: 3e b4 41 00           lbra 0x41b4
0000413a: 90 dd 01            B add b32 $r13 $r13 0x1
0000413d: 90 ee 08              add b32 $r14 $r14 0x8
00004140: a6 db               B cmp b32 $r13 $r11
00004142: f4 08 e0              bra b 0x4122
00004145: 3e b2 41 00           lbra 0x41b2
00004149: b8 b9 78 08 00      B add b32 $r9 $r11 0x878
0000414e: bf 99                 ld b32 $r9 D[$r9]
00004150: b3 90 00 36           bra b32 $r9 0x0 e 0x4186
00004154: b6 94 03              shl b32 $r9 0x3
00004157: 3e 86 41 00           lbra 0x4186
0000415b: b8 b9 80 08 00      B add b32 $r9 $r11 0x880
00004160: 3e 84 41 00           lbra 0x4184
00004164: b8 b9 84 08 00      B add b32 $r9 $r11 0x884
00004169: 3e 84 41 00           lbra 0x4184
0000416d: b8 b9 88 08 00      B add b32 $r9 $r11 0x888
00004172: 3e 84 41 00           lbra 0x4184
00004176: b8 b9 8c 08 00      B add b32 $r9 $r11 0x88c
0000417b: 3e 84 41 00           lbra 0x4184
0000417f: b8 b9 90 08 00      B add b32 $r9 $r11 0x890
00004184: bf 99               B ld b32 $r9 D[$r9]
00004186: a0 c9               B st b32 D[$r12] $r9
00004188: 3e b2 41 00           lbra 0x41b2
0000418c: b2 ca               B mov b32 $r10 $r12
0000418e: b8 bb 94 08 00        add b32 $r11 $r11 0x894
00004193: 0c 10                 mov $r12 0x10
00004195: 3e ae 41 00           lbra 0x41ae
00004199: b8 b9 78 08 00      B add b32 $r9 $r11 0x878
0000419e: bf 99                 ld b32 $r9 D[$r9]
000041a0: b3 90 00 12           bra b32 $r9 0x0 e 0x41b2
000041a4: b2 ca                 mov b32 $r10 $r12
000041a6: b8 bb 20 08 00        add b32 $r11 $r11 0x820
000041ab: 94 9c 03              shl b32 $r12 $r9 0x3
000041ae: 7e 7a 23 00         B lcall 0x237a
000041b2: bd e4               B clear b32 $r14
000041b4: fe 49 01            B mov $r9 $sp
000041b7: bf 9f                 ld b32 $r15 D[$r9]
000041b9: 89 50 5f 00           mov $r9 0x5f50
000041bd: bf 99                 ld b32 $r9 D[$r9]
000041bf: b2 ea                 mov b32 $r10 $r14
000041c1: a6 f9                 cmp b32 $r15 $r9
000041c3: f4 0b 11              bra e 0x41d4
000041c6: 3e d0 41 00           lbra 0x41d0
000041ca: 0e 1d               B mov $r14 0x1d
000041cc: 3e b4 41 00           lbra 0x41b4
000041d0: 7e 4b 76 00         B lcall 0x764b
000041d4: f4 30 04            B add $sp 0x4
000041d7: f8 00                 ret

000041d9: f4 30 f8           C  add $sp -0x8
000041dc: 8f 50 5f 00           mov $r15 0x5f50
000041e0: f9 22                 mpush $r2
000041e2: bf ff                 ld b32 $r15 D[$r15]
000041e4: fe 49 01              mov $r9 $sp
000041e7: 90 99 10              add b32 $r9 $r9 0x10
000041ea: c7 a0 a6              extr $r0 $r10 0x6:0xb
000041ed: a0 9f                 st b32 D[$r9] $r15
000041ef: c4 a2 3f              and $r2 $r10 0x3f
000041f2: 92 09 01              sub b32 $r9 $r0 0x1
000041f5: 0f 01                 mov $r15 0x1
000041f7: a6 9f                 cmp b32 $r9 $r15
000041f9: f4 0c 05              bra a 0x41fe
000041fc: 0f 02                 mov $r15 0x2
000041fe: a6 2f               B cmp b32 $r2 $r15
00004200: f4 08 5a              bra b 0x425a
00004203: fe 41 01              mov $r1 $sp
00004206: cc 0a 05              div $r10 $r0 0x5
00004209: 90 11 0c              add b32 $r1 $r1 0xc
0000420c: b3 a4 00 12           bra b32 $r10 0x0 ne 0x421e
00004210: 8a c8 82 11           mov $r10 0x1182c8
00004214: 7e 5b 26 00           lcall 0x265b
00004218: a0 1a                 st b32 D[$r1] $r10
0000421a: 3e 2b 42 00           lbra 0x422b
0000421e: 92 aa 01            B sub b32 $r10 $r10 0x1
00004221: b2 1b                 mov b32 $r11 $r1
00004223: 7e da 70 00           lcall 0x70da
00004227: b3 a4 00 39           bra b32 $r10 0x0 ne 0x4260
0000422b: fe 49 01            B mov $r9 $sp
0000422e: 90 99 0c              add b32 $r9 $r9 0xc
00004231: bf 9a                 ld b32 $r10 D[$r9]
00004233: b0 a6 00              cmp b32 $r10 0x0
00004236: f4 1e 2a              bra l 0x4260
00004239: cd 0f 05              mod $r15 $r0 0x5
0000423c: bc ff 90              add b32 $r9 $r15 $r15
0000423f: bc 9f 90              add b32 $r9 $r9 $r15
00004242: bc 99 90              add b32 $r9 $r9 $r9
00004245: bc a9 95              shr b32 $r9 $r10 $r9
00004248: f0 94 3f              and $r9 0x3f
0000424b: b3 90 3f 15           bra b32 $r9 0x3f e 0x4260
0000424f: a6 29                 cmp b32 $r2 $r9
00004251: f4 08 09              bra b 0x425a
00004254: bd a4                 clear b32 $r10
00004256: 3e 62 42 00           lbra 0x4262
0000425a: 0a 23               B mov $r10 0x23
0000425c: 3e 62 42 00           lbra 0x4262
00004260: 0a 17               B mov $r10 0x17
00004262: fe 49 01            B mov $r9 $sp
00004265: 90 99 10              add b32 $r9 $r9 0x10
00004268: bf 9f                 ld b32 $r15 D[$r9]
0000426a: 89 50 5f 00           mov $r9 0x5f50
0000426e: bf 99                 ld b32 $r9 D[$r9]
00004270: a6 f9                 cmp b32 $r15 $r9
00004272: f4 0b 07              bra e 0x4279
00004275: 7e 4b 76 00           lcall 0x764b
00004279: fb 25 08            B mpopaddret $r2 0x8

0000427c: f5 30 38 ff        C  add $sp -0xc8
00004280: 8f 50 5f 00           mov $r15 0x5f50
00004284: f9 82                 mpush $r8
00004286: bf ff                 ld b32 $r15 D[$r15]
00004288: f4 30 f8              add $sp -0x8
0000428b: fe 49 01              mov $r9 $sp
0000428e: 90 99 f0              add b32 $r9 $r9 0xf0
00004291: a0 9f                 st b32 D[$r9] $r15
00004293: 89 30 03 00           mov $r9 0x330
00004297: 18 99 04              ld b8 $r9 D[$r9+0x4]
0000429a: b0 b1 10              st b32 D[$sp+0x40] $r11
0000429d: b0 d1 0f              st b32 D[$sp+0x3c] $r13
000042a0: b0 c1 0e              st b32 D[$sp+0x38] $r12
000042a3: b0 e1 0d              st b32 D[$sp+0x34] $r14
000042a6: b2 a8                 mov b32 $r8 $r10
000042a8: b4 40 3e              ld b32 $r4 D[$sp+0xf8]
000042ab: b4 70 3f              ld b32 $r7 D[$sp+0xfc]
000042ae: 03 01                 mov $r3 0x1
000042b0: 33 99 00 5b 08        bra b8 $r9 0x0 e 0x4b0b
000042b5: fe 46 01              mov $r6 $sp
000042b8: 0a 0a                 mov $r10 0xa
000042ba: 90 66 c4              add b32 $r6 $r6 0xc4
000042bd: b2 7b                 mov b32 $r11 $r7
000042bf: b2 6c                 mov b32 $r12 $r6
000042c1: 7e b4 3f 00           lcall 0x3fb4
000042c5: b2 a3                 mov b32 $r3 $r10
000042c7: b3 ad 00 44 08        bra b32 $r10 0x0 ne 0x4b0b
000042cc: fe 42 01              mov $r2 $sp
000042cf: 0a 0b                 mov $r10 0xb
000042d1: 90 22 c0              add b32 $r2 $r2 0xc0
000042d4: b2 7b                 mov b32 $r11 $r7
000042d6: b2 2c                 mov b32 $r12 $r2
000042d8: 7e b4 3f 00           lcall 0x3fb4
000042dc: b2 a3                 mov b32 $r3 $r10
000042de: b3 ad 00 2d 08        bra b32 $r10 0x0 ne 0x4b0b
000042e3: fe 45 01              mov $r5 $sp
000042e6: 0a 0c                 mov $r10 0xc
000042e8: 90 55 bc              add b32 $r5 $r5 0xbc
000042eb: b2 7b                 mov b32 $r11 $r7
000042ed: b2 5c                 mov b32 $r12 $r5
000042ef: 7e b4 3f 00           lcall 0x3fb4
000042f3: b2 a3                 mov b32 $r3 $r10
000042f5: b3 ad 00 16 08        bra b32 $r10 0x0 ne 0x4b0b
000042fa: fe 41 01              mov $r1 $sp
000042fd: 0a 0d                 mov $r10 0xd
000042ff: 90 11 b8              add b32 $r1 $r1 0xb8
00004302: b2 7b                 mov b32 $r11 $r7
00004304: b2 1c                 mov b32 $r12 $r1
00004306: 7e b4 3f 00           lcall 0x3fb4
0000430a: b2 a3                 mov b32 $r3 $r10
0000430c: b3 ad 00 ff 07        bra b32 $r10 0x0 ne 0x4b0b
00004311: fe 40 01              mov $r0 $sp
00004314: 0a 0e                 mov $r10 0xe
00004316: 90 00 b4              add b32 $r0 $r0 0xb4
00004319: b2 7b                 mov b32 $r11 $r7
0000431b: b2 0c                 mov b32 $r12 $r0
0000431d: 7e b4 3f 00           lcall 0x3fb4
00004321: b2 a3                 mov b32 $r3 $r10
00004323: b3 ad 00 e8 07        bra b32 $r10 0x0 ne 0x4b0b
00004328: bf 69                 ld b32 $r9 D[$r6]
0000432a: bf 22                 ld b32 $r2 D[$r2]
0000432c: bf 5c                 ld b32 $r12 D[$r5]
0000432e: bf 1f                 ld b32 $r15 D[$r1]
00004330: bf 0e                 ld b32 $r14 D[$r0]
00004332: b3 9d 01 d7 07        bra b32 $r9 0x1 ne 0x4b09
00004337: b3 cd 01 d2 07        bra b32 $r12 0x1 ne 0x4b09
0000433c: b3 fd 01 cd 07        bra b32 $r15 0x1 ne 0x4b09
00004341: b3 ed 01 c8 07        bra b32 $r14 0x1 ne 0x4b09
00004346: b3 2d 01 c3 07        bra b32 $r2 0x1 ne 0x4b09
0000434b: fe 41 01              mov $r1 $sp
0000434e: 0a 02                 mov $r10 0x2
00004350: 90 11 ac              add b32 $r1 $r1 0xac
00004353: b2 1b                 mov b32 $r11 $r1
00004355: 7e cb 5a 00           lcall 0x5acb
00004359: b2 a0                 mov b32 $r0 $r10
0000435b: b3 ad 00 cf 07        bra b32 $r10 0x0 ne 0x4b2a
00004360: bf 1f                 ld b32 $r15 D[$r1]
00004362: ff 4f ec              div $r14 $r4 $r15
00004365: b3 e0 00 59           bra b32 $r14 0x0 e 0x43be
00004369: ff 4f 9d              mod $r9 $r4 $r15
0000436c: b3 99 00 c4 07        bra b32 $r9 0x0 e 0x4b30
00004371: a0 18                 st b32 D[$r1] $r8
00004373: ff ef a0              mulu $r10 $r14 $r15
00004376: 95 e0 10              shr b32 $r0 $r14 0x10
00004379: 95 f9 10              shr b32 $r9 $r15 0x10
0000437c: ff 0f 10              mulu $r1 $r0 $r15
0000437f: bd b4                 clear b32 $r11
00004381: fd 09 00              mulu $r0 $r9
00004384: 95 1f 10              shr b32 $r15 $r1 0x10
00004387: ff e9 90              mulu $r9 $r14 $r9
0000438a: 94 1e 10              shl b32 $r14 $r1 0x10
0000438d: 95 9d 10              shr b32 $r13 $r9 0x10
00004390: 94 9c 10              shl b32 $r12 $r9 0x10
00004393: bc ca c0              add b32 $r12 $r12 $r10
00004396: bc db d1              adc b32 $r13 $r13 $r11
00004399: bc ce c0              add b32 $r12 $r12 $r14
0000439c: bc df d1              adc b32 $r13 $r13 $r15
0000439f: b2 0f                 mov b32 $r15 $r0
000043a1: bd e4                 clear b32 $r14
000043a3: bc ce a0              add b32 $r10 $r12 $r14
000043a6: bc df b1              adc b32 $r11 $r13 $r15
000043a9: b0 b1 12              st b32 D[$sp+0x48] $r11
000043ac: b0 a1 11              st b32 D[$sp+0x44] $r10
000043af: b4 20 11              ld b32 $r2 D[$sp+0x44]
000043b2: 03 1c                 mov $r3 0x1c
000043b4: a6 24                 cmp b32 $r2 $r4
000043b6: f5 18 55 07           bra ae 0x4b0b
000043ba: 3e c4 43 00           lbra 0x43c4
000043be: 00 5d               B mov $r0 0x5d
000043c0: 3e 2a 4b 00           lbra 0x4b2a
000043c4: fe 40 01            B mov $r0 $sp
000043c7: 0a 10                 mov $r10 0x10
000043c9: 90 00 a8              add b32 $r0 $r0 0xa8
000043cc: b2 7b                 mov b32 $r11 $r7
000043ce: b2 0c                 mov b32 $r12 $r0
000043d0: 7e b4 3f 00           lcall 0x3fb4
000043d4: b2 a3                 mov b32 $r3 $r10
000043d6: b3 ad 00 66 03        bra b32 $r10 0x0 ne 0x473c
000043db: bf 09                 ld b32 $r9 D[$r0]
000043dd: bc 42 82              sub b32 $r8 $r4 $r2
000043e0: 03 0b                 mov $r3 0xb
000043e2: 90 90 0c              add b32 $r0 $r9 0xc
000043e5: bc 08 90              add b32 $r9 $r0 $r8
000043e8: b1 96 00 01           cmp b32 $r9 0x100
000043ec: f5 0c 1f 07           bra a 0x4b0b
000043f0: 8a 30 03 00           mov $r10 0x330
000043f4: db 14 84 d7 17        mov $r11 0x17d78414
000043f9: 7e c3 64 00           lcall 0x64c3
000043fd: b2 a3                 mov b32 $r3 $r10
000043ff: b3 ad 00 3d 03        bra b32 $r10 0x0 ne 0x473c
00004404: 8a 30 03 00           mov $r10 0x330
00004408: 0b 03                 mov $r11 0x3
0000440a: 7e 15 63 00           lcall 0x6315
0000440e: b2 a3                 mov b32 $r3 $r10
00004410: b3 ad 00 2c 03        bra b32 $r10 0x0 ne 0x473c
00004415: bc 04 90              add b32 $r9 $r0 $r4
00004418: fe 4f 01              mov $r15 $sp
0000441b: 90 ff 50              add b32 $r15 $r15 0x50
0000441e: b5 f9 01              st b32 D[$r15+0x4] $r9
00004421: 09 02                 mov $r9 0x2
00004423: b2 fb                 mov b32 $r11 $r15
00004425: a0 f9                 st b32 D[$r15] $r9
00004427: 8a 30 03 00           mov $r10 0x330
0000442b: 7e bc 63 00           lcall 0x63bc
0000442f: b2 a3                 mov b32 $r3 $r10
00004431: b3 ad 00 97 01        bra b32 $r10 0x0 ne 0x45c8
00004436: 09 01                 mov $r9 0x1
00004438: fe 4f 01              mov $r15 $sp
0000443b: 90 ff c8              add b32 $r15 $r15 0xc8
0000443e: 35 f9 01              st b8 D[$r15+0x1] $r9
00004441: b5 f9 01              st b32 D[$r15+0x4] $r9
00004444: 09 02                 mov $r9 0x2
00004446: 20 f9                 st b8 D[$r15] $r9
00004448: b4 b0 0d              ld b32 $r11 D[$sp+0x34]
0000444b: b2 f6                 mov b32 $r6 $r15
0000444d: b4 c0 0e              ld b32 $r12 D[$sp+0x38]
00004450: b4 d0 0f              ld b32 $r13 D[$sp+0x3c]
00004453: bd 14                 clear b32 $r1
00004455: 92 be 00              sub b32 $r14 $r11 0x0
00004458: bd f4                 clear b32 $r15
0000445a: bc ec 40              add b32 $r4 $r14 $r12
0000445d: bc fd 51              adc b32 $r5 $r15 $r13
00004460: 3e a6 44 00           lbra 0x44a6
00004464: b2 20               B mov b32 $r0 $r2
00004466: dd 00 00 f0 00        mov $r13 0xf00000
0000446b: a6 2d                 cmp b32 $r2 $r13
0000446d: f4 0d 05              bra be 0x4472
00004470: b2 d0                 mov b32 $r0 $r13
00004472: 92 1e 00            B sub b32 $r14 $r1 0x0
00004475: bd f4                 clear b32 $r15
00004477: bc 4e e0              add b32 $r14 $r4 $r14
0000447a: bc 5f f1              adc b32 $r15 $r5 $r15
0000447d: b5 60 02              st b32 D[$r6+0x8] $r0
00004480: b5 6f 04              st b32 D[$r6+0x10] $r15
00004483: b5 6e 03              st b32 D[$r6+0xc] $r14
00004486: 8a 30 03 00           mov $r10 0x330
0000448a: fe 4b 01              mov $r11 $sp
0000448d: b2 6c                 mov b32 $r12 $r6
0000448f: 90 bb 50              add b32 $r11 $r11 0x50
00004492: 7e 82 62 00           lcall 0x6282
00004496: b2 a3                 mov b32 $r3 $r10
00004498: b3 ad 00 30 01        bra b32 $r10 0x0 ne 0x45c8
0000449d: bb 20 02              sub b32 $r2 $r0
000044a0: 35 6a 01              st b8 D[$r6+0x1] $r10
000044a3: bc 10 10              add b32 $r1 $r1 $r0
000044a6: b3 24 00 be         B bra b32 $r2 0x0 ne 0x4464
000044aa: b4 f0 11              ld b32 $r15 D[$sp+0x44]
000044ad: b4 e0 0d              ld b32 $r14 D[$sp+0x34]
000044b0: 89 10 03 00           mov $r9 0x310
000044b4: b4 a0 0e              ld b32 $r10 D[$sp+0x38]
000044b7: b4 b0 0f              ld b32 $r11 D[$sp+0x3c]
000044ba: b0 91 01              st b32 D[$sp+0x4] $r9
000044bd: bc ef e0              add b32 $r14 $r14 $r15
000044c0: c4 ec ff              and $r12 $r14 0xff
000044c3: bd f4                 clear b32 $r15
000044c5: bc ea e0              add b32 $r14 $r14 $r10
000044c8: bc fb f1              adc b32 $r15 $r15 $r11
000044cb: 95 f9 08              shr b32 $r9 $r15 0x8
000044ce: 8d 00 03 00           mov $r13 0x300
000044d2: b6 e5 08              shr b32 $r14 0x8
000044d5: b5 d9 05              st b32 D[$r13+0x14] $r9
000044d8: 94 f9 18              shl b32 $r9 $r15 0x18
000044db: fd e9 05              or $r14 $r9
000044de: b5 de 04              st b32 D[$r13+0x10] $r14
000044e1: 04 01                 mov $r4 0x1
000044e3: 8a 00 4e 00           mov $r10 0x4e00
000044e7: b0 41 00              st b32 D[$sp] $r4
000044ea: 3d b4                 clear b8 $r11
000044ec: 4d 00 01              mov $r13 0x100
000044ef: b2 4e                 mov b32 $r14 $r4
000044f1: 03 02                 mov $r3 0x2
000044f3: 7e d7 1c 00           lcall 0x1cd7
000044f7: b3 af 00 01 14 06     bra b32 $r10 0x100 ne 0x4b0b
000044fd: 8b 00 4e 00           mov $r11 0x4e00
00004501: 0c 04                 mov $r12 0x4
00004503: bc 8b 00              add b32 $r0 $r8 $r11
00004506: fe 4b 01              mov $r11 $sp
00004509: b2 0a                 mov b32 $r10 $r0
0000450b: 90 bb ac              add b32 $r11 $r11 0xac
0000450e: 7e 7a 23 00           lcall 0x237a
00004512: b3 a9 00 b3 00        bra b32 $r10 0x0 e 0x45c5
00004517: fe 41 01              mov $r1 $sp
0000451a: 0a 12                 mov $r10 0x12
0000451c: 90 11 a4              add b32 $r1 $r1 0xa4
0000451f: b2 7b                 mov b32 $r11 $r7
00004521: b2 1c                 mov b32 $r12 $r1
00004523: 7e b4 3f 00           lcall 0x3fb4
00004527: b2 a3                 mov b32 $r3 $r10
00004529: b3 ad 00 9f 00        bra b32 $r10 0x0 ne 0x45c8
0000452e: 90 0a 04              add b32 $r10 $r0 0x4
00004531: b2 1b                 mov b32 $r11 $r1
00004533: 0c 04                 mov $r12 0x4
00004535: 7e 7a 23 00           lcall 0x237a
00004539: b3 a9 00 8c 00        bra b32 $r10 0x0 e 0x45c5
0000453e: 0a 13                 mov $r10 0x13
00004540: b2 7b                 mov b32 $r11 $r7
00004542: b2 1c                 mov b32 $r12 $r1
00004544: 7e b4 3f 00           lcall 0x3fb4
00004548: b2 a3                 mov b32 $r3 $r10
0000454a: b3 ad 00 f2 01        bra b32 $r10 0x0 ne 0x473c
0000454f: b2 1b                 mov b32 $r11 $r1
00004551: 90 0a 08              add b32 $r10 $r0 0x8
00004554: 0c 04                 mov $r12 0x4
00004556: 7e 7a 23 00           lcall 0x237a
0000455a: b3 a0 00 6b           bra b32 $r10 0x0 e 0x45c5
0000455e: b2 7b                 mov b32 $r11 $r7
00004560: 90 0c 0c              add b32 $r12 $r0 0xc
00004563: 0a 11                 mov $r10 0x11
00004565: 7e b4 3f 00           lcall 0x3fb4
00004569: b2 a3                 mov b32 $r3 $r10
0000456b: b3 ad 00 d1 01        bra b32 $r10 0x0 ne 0x473c
00004570: fe 49 01              mov $r9 $sp
00004573: 90 99 a8              add b32 $r9 $r9 0xa8
00004576: bf 99                 ld b32 $r9 D[$r9]
00004578: 8d 00 4e 00           mov $r13 0x4e00
0000457c: fe 4c 01              mov $r12 $sp
0000457f: fe 40 01              mov $r0 $sp
00004582: 90 99 0c              add b32 $r9 $r9 0xc
00004585: bc 98 90              add b32 $r9 $r9 $r8
00004588: 90 cc c8              add b32 $r12 $r12 0xc8
0000458b: 90 00 50              add b32 $r0 $r0 0x50
0000458e: b5 c2 04              st b32 D[$r12+0x10] $r2
00004591: 20 c2                 st b8 D[$r12] $r2
00004593: b5 c9 02              st b32 D[$r12+0x8] $r9
00004596: 35 c2 01              st b8 D[$r12+0x1] $r2
00004599: b5 c2 01              st b32 D[$r12+0x4] $r2
0000459c: b5 cd 03              st b32 D[$r12+0xc] $r13
0000459f: 8a 30 03 00           mov $r10 0x330
000045a3: b2 0b                 mov b32 $r11 $r0
000045a5: 7e 82 62 00           lcall 0x6282
000045a9: b2 a3                 mov b32 $r3 $r10
000045ab: b3 a4 00 1d           bra b32 $r10 0x0 ne 0x45c8
000045af: b2 0b                 mov b32 $r11 $r0
000045b1: 32 4d                 mov b8 $r13 $r4
000045b3: 8a 30 03 00           mov $r10 0x330
000045b7: 8c 00 16 00           mov $r12 0x1600
000045bb: 7e 7d 5c 00           lcall 0x5c7d
000045bf: b2 a3                 mov b32 $r3 $r10
000045c1: 3e c8 45 00           lbra 0x45c8
000045c5: 43 9a 00            B mov $r3 0x9a
000045c8: 8a 30 03 00         B mov $r10 0x330
000045cc: 0b 03                 mov $r11 0x3
000045ce: 7e c7 62 00           lcall 0x62c7
000045d2: b3 3d 00 6a 01        bra b32 $r3 0x0 ne 0x473c
000045d7: b2 a3                 mov b32 $r3 $r10
000045d9: 3e 3c 47 00           lbra 0x473c
000045dd: bf 11               B ld b32 $r1 D[$r1]
000045df: 8a 30 03 00           mov $r10 0x330
000045e3: db 14 84 d7 17        mov $r11 0x17d78414
000045e8: 7e c3 64 00           lcall 0x64c3
000045ec: b2 a0                 mov b32 $r0 $r10
000045ee: b3 ad 00 3c 05        bra b32 $r10 0x0 ne 0x4b2a
000045f3: 8a 30 03 00           mov $r10 0x330
000045f7: 0b 03                 mov $r11 0x3
000045f9: 7e 15 63 00           lcall 0x6315
000045fd: b2 a0                 mov b32 $r0 $r10
000045ff: b3 ad 00 2b 05        bra b32 $r10 0x0 ne 0x4b2a
00004604: 90 19 0c              add b32 $r9 $r1 0xc
00004607: bc 94 90              add b32 $r9 $r9 $r4
0000460a: fe 41 01              mov $r1 $sp
0000460d: 03 02                 mov $r3 0x2
0000460f: 90 11 9c              add b32 $r1 $r1 0x9c
00004612: 8a 30 03 00           mov $r10 0x330
00004616: b5 19 01              st b32 D[$r1+0x4] $r9
00004619: a0 13                 st b32 D[$r1] $r3
0000461b: b2 1b                 mov b32 $r11 $r1
0000461d: 7e bc 63 00           lcall 0x63bc
00004621: b2 a0                 mov b32 $r0 $r10
00004623: b3 ad 00 08 01        bra b32 $r10 0x0 ne 0x472b
00004628: b4 90 0d              ld b32 $r9 D[$sp+0x34]
0000462b: b4 a0 0e              ld b32 $r10 D[$sp+0x38]
0000462e: b4 b0 0f              ld b32 $r11 D[$sp+0x3c]
00004631: b2 16                 mov b32 $r6 $r1
00004633: d5 00 00 f0 00        mov $r5 0xf00000
00004638: 92 9e 00              sub b32 $r14 $r9 0x0
0000463b: bd f4                 clear b32 $r15
0000463d: bc ea a0              add b32 $r10 $r14 $r10
00004640: bc fb b1              adc b32 $r11 $r15 $r11
00004643: b0 b1 0c              st b32 D[$sp+0x30] $r11
00004646: b0 a1 0b              st b32 D[$sp+0x2c] $r10
00004649: fe 49 01              mov $r9 $sp
0000464c: 90 99 dc              add b32 $r9 $r9 0xdc
0000464f: 20 93                 st b8 D[$r9] $r3
00004651: 35 92 01              st b8 D[$r9+0x1] $r2
00004654: b5 92 01              st b32 D[$r9+0x4] $r2
00004657: b2 93                 mov b32 $r3 $r9
00004659: bd 24                 clear b32 $r2
0000465b: 3e a1 46 00           lbra 0x46a1
0000465f: b2 41               B mov b32 $r1 $r4
00004661: a6 45                 cmp b32 $r4 $r5
00004663: f4 0d 08              bra be 0x466b
00004666: d1 00 00 f0 00        mov $r1 0xf00000
0000466b: b5 31 02            B st b32 D[$r3+0x8] $r1
0000466e: 92 2e 00              sub b32 $r14 $r2 0x0
00004671: bd f4                 clear b32 $r15
00004673: b4 c0 0b              ld b32 $r12 D[$sp+0x2c]
00004676: b4 d0 0c              ld b32 $r13 D[$sp+0x30]
00004679: bc ce e0              add b32 $r14 $r12 $r14
0000467c: bc df f1              adc b32 $r15 $r13 $r15
0000467f: 8a 30 03 00           mov $r10 0x330
00004683: b5 3f 04              st b32 D[$r3+0x10] $r15
00004686: b5 3e 03              st b32 D[$r3+0xc] $r14
00004689: b2 6b                 mov b32 $r11 $r6
0000468b: b2 3c                 mov b32 $r12 $r3
0000468d: 7e 82 62 00           lcall 0x6282
00004691: b2 a0                 mov b32 $r0 $r10
00004693: b3 ad 00 98 00        bra b32 $r10 0x0 ne 0x472b
00004698: bb 41 02              sub b32 $r4 $r1
0000469b: 35 3a 01              st b8 D[$r3+0x1] $r10
0000469e: bc 21 20              add b32 $r2 $r2 $r1
000046a1: b3 44 00 be         B bra b32 $r4 0x0 ne 0x465f
000046a5: 81 00 4e 00           mov $r1 0x4e00
000046a9: 0a 12                 mov $r10 0x12
000046ab: a0 18                 st b32 D[$r1] $r8
000046ad: b2 7b                 mov b32 $r11 $r7
000046af: 8c 04 4e 00           mov $r12 0x4e04
000046b3: 7e b4 3f 00           lcall 0x3fb4
000046b7: b2 a0                 mov b32 $r0 $r10
000046b9: b3 a4 00 72           bra b32 $r10 0x0 ne 0x472b
000046bd: 0a 13                 mov $r10 0x13
000046bf: b2 7b                 mov b32 $r11 $r7
000046c1: 8c 08 4e 00           mov $r12 0x4e08
000046c5: 7e b4 3f 00           lcall 0x3fb4
000046c9: b2 a0                 mov b32 $r0 $r10
000046cb: b3 a4 00 60           bra b32 $r10 0x0 ne 0x472b
000046cf: b2 7b                 mov b32 $r11 $r7
000046d1: 0a 11                 mov $r10 0x11
000046d3: 8c 0c 4e 00           mov $r12 0x4e0c
000046d7: 7e b4 3f 00           lcall 0x3fb4
000046db: b2 a0                 mov b32 $r0 $r10
000046dd: b3 a4 00 4e           bra b32 $r10 0x0 ne 0x472b
000046e1: fe 49 01              mov $r9 $sp
000046e4: 90 99 b0              add b32 $r9 $r9 0xb0
000046e7: bf 99                 ld b32 $r9 D[$r9]
000046e9: fe 4c 01              mov $r12 $sp
000046ec: 8a 30 03 00           mov $r10 0x330
000046f0: 90 cc dc              add b32 $r12 $r12 0xdc
000046f3: 90 99 0c              add b32 $r9 $r9 0xc
000046f6: b5 c1 03              st b32 D[$r12+0xc] $r1
000046f9: b5 c4 04              st b32 D[$r12+0x10] $r4
000046fc: b5 c9 02              st b32 D[$r12+0x8] $r9
000046ff: 20 c4                 st b8 D[$r12] $r4
00004701: 35 c4 01              st b8 D[$r12+0x1] $r4
00004704: b5 c4 01              st b32 D[$r12+0x4] $r4
00004707: fe 41 01              mov $r1 $sp
0000470a: 90 11 9c              add b32 $r1 $r1 0x9c
0000470d: b2 1b                 mov b32 $r11 $r1
0000470f: 7e 82 62 00           lcall 0x6282
00004713: b2 a0                 mov b32 $r0 $r10
00004715: b3 a4 00 16           bra b32 $r10 0x0 ne 0x472b
00004719: b2 1b                 mov b32 $r11 $r1
0000471b: 8a 30 03 00           mov $r10 0x330
0000471f: 8c 00 16 00           mov $r12 0x1600
00004723: 0d 01                 mov $r13 0x1
00004725: 7e 7d 5c 00           lcall 0x5c7d
00004729: b2 a0                 mov b32 $r0 $r10
0000472b: 8a 30 03 00         B mov $r10 0x330
0000472f: 0b 03                 mov $r11 0x3
00004731: 7e c7 62 00           lcall 0x62c7
00004735: b2 a3                 mov b32 $r3 $r10
00004737: b3 0d 00 f3 03        bra b32 $r0 0x0 ne 0x4b2a
0000473c: b3 3d 00 cf 03      B bra b32 $r3 0x0 ne 0x4b0b
00004741: 89 00 48 00           mov $r9 0x4800
00004745: 3f 9f                 ld b8 $r15 D[$r9]
00004747: fe 49 01              mov $r9 $sp
0000474a: 90 99 a4              add b32 $r9 $r9 0xa4
0000474d: a0 93                 st b32 D[$r9] $r3
0000474f: 33 f0 00 18           bra b8 $r15 0x0 e 0x4767
00004753: 8b 00 4c 00           mov $r11 0x4c00
00004757: bd c4                 clear b32 $r12
00004759: bd d4                 clear b32 $r13
0000475b: 8a 00 4a 00           mov $r10 0x4a00
0000475f: 7e 5b 05 00           lcall 0x55b
00004763: 3e 77 47 00           lbra 0x4777
00004767: 8a 00 4a 00         B mov $r10 0x4a00
0000476b: 8b 00 4c 00           mov $r11 0x4c00
0000476f: bd c4                 clear b32 $r12
00004771: bd d4                 clear b32 $r13
00004773: 7e 80 0a 00           lcall 0xa80
00004777: b2 a9               B mov b32 $r9 $r10
00004779: b3 ad 00 ab 03        bra b32 $r10 0x0 ne 0x4b24
0000477e: fe 44 01              mov $r4 $sp
00004781: 0b 02                 mov $r11 0x2
00004783: 90 44 a4              add b32 $r4 $r4 0xa4
00004786: 0c 30                 mov $r12 0x30
00004788: b2 4a                 mov b32 $r10 $r4
0000478a: 7e a5 0f 00           lcall 0xfa5
0000478e: 09 78                 mov $r9 0x78
00004790: b3 af f0 00 94 03     bra b32 $r10 0xf0 ne 0x4b24
00004796: bf 4a                 ld b32 $r10 D[$r4]
00004798: 7e 8d 14 00           lcall 0x148d
0000479c: 09 79                 mov $r9 0x79
0000479e: b3 af f0 00 86 03     bra b32 $r10 0xf0 ne 0x4b24
000047a4: 0b 10                 mov $r11 0x10
000047a6: 3d c4                 clear b8 $r12
000047a8: fe 42 01              mov $r2 $sp
000047ab: 90 22 8c              add b32 $r2 $r2 0x8c
000047ae: b2 2a                 mov b32 $r10 $r2
000047b0: 7e e3 77 00           lcall 0x77e3
000047b4: b4 d0 10              ld b32 $r13 D[$sp+0x40]
000047b7: 41 80 01              mov $r1 0x180
000047ba: 0b 3c                 mov $r11 0x3c
000047bc: fe 40 01              mov $r0 $sp
000047bf: a0 2d                 st b32 D[$r2] $r13
000047c1: 90 00 50              add b32 $r0 $r0 0x50
000047c4: b5 2d 01              st b32 D[$r2+0x4] $r13
000047c7: b2 0a                 mov b32 $r10 $r0
000047c9: b5 21 02              st b32 D[$r2+0x8] $r1
000047cc: b5 21 03              st b32 D[$r2+0xc] $r1
000047cf: 3d c4                 clear b8 $r12
000047d1: 7e e3 77 00           lcall 0x77e3
000047d5: bf 44                 ld b32 $r4 D[$r4]
000047d7: 09 04                 mov $r9 0x4
000047d9: b5 09 02              st b32 D[$r0+0x8] $r9
000047dc: 09 02                 mov $r9 0x2
000047de: 8e 00 4c 00           mov $r14 0x4c00
000047e2: 8f 00 4a 00           mov $r15 0x4a00
000047e6: b5 09 06              st b32 D[$r0+0x18] $r9
000047e9: 49 00 02              mov $r9 0x200
000047ec: a0 04                 st b32 D[$r0] $r4
000047ee: b5 01 08              st b32 D[$r0+0x20] $r1
000047f1: b5 0e 0a              st b32 D[$r0+0x28] $r14
000047f4: b5 0f 0b              st b32 D[$r0+0x2c] $r15
000047f7: b2 2a                 mov b32 $r10 $r2
000047f9: b2 0b                 mov b32 $r11 $r0
000047fb: b5 09 09              st b32 D[$r0+0x24] $r9
000047fe: 7e 57 1a 00           lcall 0x1a57
00004802: b3 aa f0 00 07        bra b32 $r10 0xf0 e 0x4809
00004807: 03 7b                 mov $r3 0x7b
00004809: fe 49 01            B mov $r9 $sp
0000480c: 90 99 a4              add b32 $r9 $r9 0xa4
0000480f: bf 9a                 ld b32 $r10 D[$r9]
00004811: 7e fd 13 00           lcall 0x13fd
00004815: b4 f0 10              ld b32 $r15 D[$sp+0x40]
00004818: bd e4                 clear b32 $r14
0000481a: b8 ff 7f 01 00        add b32 $r15 $r15 0x17f
0000481f: b2 fd                 mov b32 $r13 $r15
00004821: b4 a0 10            B ld b32 $r10 D[$sp+0x40]
00004824: 3f db                 ld b8 $r11 D[$r13]
00004826: 3c ae 98              ld b8 $r9 D[$r10+$r14]
00004829: 3c ab e9              st b8 D[$r10+$r14] $r11
0000482c: 90 ee 01              add b32 $r14 $r14 0x1
0000482f: 20 d9                 st b8 D[$r13] $r9
00004831: 92 dd 01              sub b32 $r13 $r13 0x1
00004834: b3 ee c0 00 ed        bra b32 $r14 0xc0 ne 0x4821
00004839: b3 3d 00 d2 02        bra b32 $r3 0x0 ne 0x4b0b
0000483e: 3f a9                 ld b8 $r9 D[$r10]
00004840: f0 94 80              and $r9 0x80
00004843: f5 1b c6 02           bra ne 0x4b09
00004847: 3f ff                 ld b8 $r15 D[$r15]
00004849: 09 bc                 mov $r9 -0x44
0000484b: 26 f9                 cmp b8 $r15 $r9
0000484d: f5 1b bc 02           bra ne 0x4b09
00004851: 0a 02                 mov $r10 0x2
00004853: fe 4b 01              mov $r11 $sp
00004856: 90 bb a4              add b32 $r11 $r11 0xa4
00004859: 7e 66 5a 00           lcall 0x5a66
0000485d: b4 c0 10              ld b32 $r12 D[$sp+0x40]
00004860: b8 cc 5f 01 00        add b32 $r12 $r12 0x15f
00004865: b0 c1 13              st b32 D[$sp+0x4c] $r12
00004868: b3 ad 00 a1 02        bra b32 $r10 0x0 ne 0x4b09
0000486d: 8a 30 03 00           mov $r10 0x330
00004871: db 14 84 d7 17        mov $r11 0x17d78414
00004876: 7e c3 64 00           lcall 0x64c3
0000487a: b3 ad 00 8f 02        bra b32 $r10 0x0 ne 0x4b09
0000487f: 8a 30 03 00           mov $r10 0x330
00004883: 0b 03                 mov $r11 0x3
00004885: 7e 15 63 00           lcall 0x6315
00004889: b3 ad 00 80 02        bra b32 $r10 0x0 ne 0x4b09
0000488e: bd e4                 clear b32 $r14
00004890: b4 90 10            B ld b32 $r9 D[$sp+0x40]
00004893: 8d 00 52 00           mov $r13 0x5200
00004897: bc ed f0              add b32 $r15 $r14 $r13
0000489a: bc 9e 90              add b32 $r9 $r9 $r14
0000489d: b8 99 5f 01 00        add b32 $r9 $r9 0x15f
000048a2: 3f 99                 ld b8 $r9 D[$r9]
000048a4: 90 ee 01              add b32 $r14 $r14 0x1
000048a7: 20 f9                 st b8 D[$r15] $r9
000048a9: b3 e4 20 e7           bra b32 $r14 0x20 ne 0x4890
000048ad: bd 94                 clear b32 $r9
000048af: fe 4f 01              mov $r15 $sp
000048b2: 90 ff c8              add b32 $r15 $r15 0xc8
000048b5: b5 f9 04              st b32 D[$r15+0x10] $r9
000048b8: b5 f9 01              st b32 D[$r15+0x4] $r9
000048bb: 09 24                 mov $r9 0x24
000048bd: b5 f9 02              st b32 D[$r15+0x8] $r9
000048c0: b2 98                 mov b32 $r8 $r9
000048c2: 09 02                 mov $r9 0x2
000048c4: fe 4e 01              mov $r14 $sp
000048c7: 90 ee 50              add b32 $r14 $r14 0x50
000048ca: a0 e9                 st b32 D[$r14] $r9
000048cc: 3d 94                 clear b8 $r9
000048ce: 86 00 4e 00           mov $r6 0x4e00
000048d2: 20 f9                 st b8 D[$r15] $r9
000048d4: fe 47 01              mov $r7 $sp
000048d7: 09 01                 mov $r9 0x1
000048d9: b5 fd 03              st b32 D[$r15+0xc] $r13
000048dc: b2 e5                 mov b32 $r5 $r14
000048de: 35 f9 01              st b8 D[$r15+0x1] $r9
000048e1: 84 20 52 00           mov $r4 0x5220
000048e5: b2 63                 mov b32 $r3 $r6
000048e7: bd 14                 clear b32 $r1
000048e9: bd 24                 clear b32 $r2
000048eb: 90 77 a4              add b32 $r7 $r7 0xa4
000048ee: 35 41 03            B st b8 D[$r4+0x3] $r1
000048f1: b5 58 01              st b32 D[$r5+0x4] $r8
000048f4: 95 19 18              shr b32 $r9 $r1 0x18
000048f7: 20 49                 st b8 D[$r4] $r9
000048f9: 95 19 10              shr b32 $r9 $r1 0x10
000048fc: 35 49 01              st b8 D[$r4+0x1] $r9
000048ff: 95 19 08              shr b32 $r9 $r1 0x8
00004902: 8a 30 03 00           mov $r10 0x330
00004906: 35 49 02              st b8 D[$r4+0x2] $r9
00004909: b2 5b                 mov b32 $r11 $r5
0000490b: 7e bc 63 00           lcall 0x63bc
0000490f: b2 a0                 mov b32 $r0 $r10
00004911: b3 ad 00 8f 00        bra b32 $r10 0x0 ne 0x49a0
00004916: 8a 30 03 00           mov $r10 0x330
0000491a: b2 5b                 mov b32 $r11 $r5
0000491c: fe 4c 01              mov $r12 $sp
0000491f: 90 cc c8              add b32 $r12 $r12 0xc8
00004922: 7e 82 62 00           lcall 0x6282
00004926: b2 a0                 mov b32 $r0 $r10
00004928: b3 a4 00 78           bra b32 $r10 0x0 ne 0x49a0
0000492c: bf 79                 ld b32 $r9 D[$r7]
0000492e: bc 29 90              add b32 $r9 $r2 $r9
00004931: b1 96 5f 01           cmp b32 $r9 0x15f
00004935: f4 0c 2a              bra a 0x495f
00004938: 8a 30 03 00           mov $r10 0x330
0000493c: b2 5b                 mov b32 $r11 $r5
0000493e: b2 3c                 mov b32 $r12 $r3
00004940: 0d 01                 mov $r13 0x1
00004942: 7e 7d 5c 00           lcall 0x5c7d
00004946: b2 a0                 mov b32 $r0 $r10
00004948: b3 a4 00 58           bra b32 $r10 0x0 ne 0x49a0
0000494c: bf 79                 ld b32 $r9 D[$r7]
0000494e: bc 39 30              add b32 $r3 $r3 $r9
00004951: bc 29 20              add b32 $r2 $r2 $r9
00004954: b1 26 5e 01           cmp b32 $r2 0x15e
00004958: f4 0d 41              bra be 0x4999
0000495b: 3e a0 49 00           lbra 0x49a0
0000495f: b2 5b               B mov b32 $r11 $r5
00004961: 8a 30 03 00           mov $r10 0x330
00004965: 8c 00 52 00           mov $r12 0x5200
00004969: 0d 01                 mov $r13 0x1
0000496b: 7e 7d 5c 00           lcall 0x5c7d
0000496f: b2 a0                 mov b32 $r0 $r10
00004971: b3 a4 00 2f           bra b32 $r10 0x0 ne 0x49a0
00004975: 49 5f 01              mov $r9 0x15f
00004978: bd f4                 clear b32 $r15
0000497a: bc 92 e2              sub b32 $r14 $r9 $r2
0000497d: 3e 90 49 00           lbra 0x4990
00004981: 8a 00 52 00         B mov $r10 0x5200
00004985: bc fa 90              add b32 $r9 $r15 $r10
00004988: 3f 99                 ld b8 $r9 D[$r9]
0000498a: 3c 39 f9              st b8 D[$r3+$r15] $r9
0000498d: 90 ff 01              add b32 $r15 $r15 0x1
00004990: a6 fe               B cmp b32 $r15 $r14
00004992: f4 08 ef              bra b 0x4981
00004995: 3e a0 49 00           lbra 0x49a0
00004999: 90 11 01            B add b32 $r1 $r1 0x1
0000499c: 3e ee 48 00           lbra 0x48ee
000049a0: 8a 30 03 00         B mov $r10 0x330
000049a4: 0b 03                 mov $r11 0x3
000049a6: 7e c7 62 00           lcall 0x62c7
000049aa: b3 0d 00 5f 01        bra b32 $r0 0x0 ne 0x4b09
000049af: b3 ad 00 5a 01        bra b32 $r10 0x0 ne 0x4b09
000049b4: bd d4                 clear b32 $r13
000049b6: b4 c0 10            B ld b32 $r12 D[$sp+0x40]
000049b9: 8b 00 4e 00           mov $r11 0x4e00
000049bd: bc db 90              add b32 $r9 $r13 $r11
000049c0: 3f 9e                 ld b8 $r14 D[$r9]
000049c2: 3c cd f8              ld b8 $r15 D[$r12+$r13]
000049c5: 90 dd 01              add b32 $r13 $r13 0x1
000049c8: fd fe 06              xor $r15 $r14
000049cb: 20 9f                 st b8 D[$r9] $r15
000049cd: b3 de 5f 01 e9        bra b32 $r13 0x15f ne 0x49b6
000049d2: 3f 69                 ld b8 $r9 D[$r6]
000049d4: bd d4                 clear b32 $r13
000049d6: f0 94 7f              and $r9 0x7f
000049d9: 20 69                 st b8 D[$r6] $r9
000049db: 3e e2 49 00           lbra 0x49e2
000049df: 90 dd 01            B add b32 $r13 $r13 0x1
000049e2: 8e 00 4e 00         B mov $r14 0x4e00
000049e6: bc de 90              add b32 $r9 $r13 $r14
000049e9: 3f 99                 ld b8 $r9 D[$r9]
000049eb: 33 90 00 0d           bra b8 $r9 0x0 e 0x49f8
000049ef: 33 9d 01 1a 01        bra b8 $r9 0x1 ne 0x4b09
000049f4: 3e 01 4a 00           lbra 0x4a01
000049f8: b3 de 5e 01 e7      B bra b32 $r13 0x15e ne 0x49df
000049fd: 3e 09 4b 00           lbra 0x4b09
00004a01: 90 dc 01            B add b32 $r12 $r13 0x1
00004a04: b3 cf 3f 01 05 01     bra b32 $r12 0x13f ne 0x4b09
00004a0a: 89 00 56 00           mov $r9 0x5600
00004a0e: 3d e4                 clear b8 $r14
00004a10: 8f 08 56 00           mov $r15 0x5608
00004a14: 20 9e               B st b8 D[$r9] $r14
00004a16: 90 99 01              add b32 $r9 $r9 0x1
00004a19: a6 9f                 cmp b32 $r9 $r15
00004a1b: f4 1b f9              bra ne 0x4a14
00004a1e: bd e4                 clear b32 $r14
00004a20: 89 00 56 00         B mov $r9 0x5600
00004a24: 8a 00 16 00           mov $r10 0x1600
00004a28: bc e9 f0              add b32 $r15 $r14 $r9
00004a2b: bc ea 90              add b32 $r9 $r14 $r10
00004a2e: 3f 99                 ld b8 $r9 D[$r9]
00004a30: 90 ee 01              add b32 $r14 $r14 0x1
00004a33: 35 f9 08              st b8 D[$r15+0x8] $r9
00004a36: b3 e4 20 ea           bra b32 $r14 0x20 ne 0x4a20
00004a3a: 0f 01                 mov $r15 0x1
00004a3c: 02 28                 mov $r2 0x28
00004a3e: b3 ca 5f 01 22        bra b32 $r12 0x15f e 0x4a60
00004a43: 8b 00 4e 00           mov $r11 0x4e00
00004a47: bc db e0              add b32 $r14 $r13 $r11
00004a4a: 3c ef d8            B ld b8 $r13 D[$r14+$r15]
00004a4d: 8c 00 56 00           mov $r12 0x5600
00004a51: bc fc 90              add b32 $r9 $r15 $r12
00004a54: 90 ff 01              add b32 $r15 $r15 0x1
00004a57: 35 9d 27              st b8 D[$r9+0x27] $r13
00004a5a: b3 f4 21 f0           bra b32 $r15 0x21 ne 0x4a4a
00004a5e: 02 48                 mov $r2 0x48
00004a60: 8a 30 03 00         B mov $r10 0x330
00004a64: db 14 84 d7 17        mov $r11 0x17d78414
00004a69: 7e c3 64 00           lcall 0x64c3
00004a6d: b2 a0                 mov b32 $r0 $r10
00004a6f: b3 ad 00 bb 00        bra b32 $r10 0x0 ne 0x4b2a
00004a74: 8a 30 03 00           mov $r10 0x330
00004a78: 0b 03                 mov $r11 0x3
00004a7a: 7e 15 63 00           lcall 0x6315
00004a7e: b2 a0                 mov b32 $r0 $r10
00004a80: b3 ad 00 aa 00        bra b32 $r10 0x0 ne 0x4b2a
00004a85: 8e 00 56 00           mov $r14 0x5600
00004a89: 09 02                 mov $r9 0x2
00004a8b: fe 41 01              mov $r1 $sp
00004a8e: fe 43 01              mov $r3 $sp
00004a91: 90 11 c8              add b32 $r1 $r1 0xc8
00004a94: 90 33 50              add b32 $r3 $r3 0x50
00004a97: b5 1a 04              st b32 D[$r1+0x10] $r10
00004a9a: 20 1a                 st b8 D[$r1] $r10
00004a9c: b5 1a 01              st b32 D[$r1+0x4] $r10
00004a9f: b5 12 02              st b32 D[$r1+0x8] $r2
00004aa2: b5 32 01              st b32 D[$r3+0x4] $r2
00004aa5: b5 1e 03              st b32 D[$r1+0xc] $r14
00004aa8: 02 01                 mov $r2 0x1
00004aaa: a0 39                 st b32 D[$r3] $r9
00004aac: 35 12 01              st b8 D[$r1+0x1] $r2
00004aaf: 8a 30 03 00           mov $r10 0x330
00004ab3: b2 3b                 mov b32 $r11 $r3
00004ab5: 7e bc 63 00           lcall 0x63bc
00004ab9: b2 a0                 mov b32 $r0 $r10
00004abb: b3 a4 00 28           bra b32 $r10 0x0 ne 0x4ae3
00004abf: b2 1c                 mov b32 $r12 $r1
00004ac1: 8a 30 03 00           mov $r10 0x330
00004ac5: b2 3b                 mov b32 $r11 $r3
00004ac7: 7e 82 62 00           lcall 0x6282
00004acb: b2 a0                 mov b32 $r0 $r10
00004acd: b3 a4 00 16           bra b32 $r10 0x0 ne 0x4ae3
00004ad1: b2 3b                 mov b32 $r11 $r3
00004ad3: 32 2d                 mov b8 $r13 $r2
00004ad5: 8a 30 03 00           mov $r10 0x330
00004ad9: 8c 00 56 00           mov $r12 0x5600
00004add: 7e 7d 5c 00           lcall 0x5c7d
00004ae1: b2 a0                 mov b32 $r0 $r10
00004ae3: 8a 30 03 00         B mov $r10 0x330
00004ae7: 0b 03                 mov $r11 0x3
00004ae9: 7e c7 62 00           lcall 0x62c7
00004aed: b2 a3                 mov b32 $r3 $r10
00004aef: b3 0d 00 3b 00        bra b32 $r0 0x0 ne 0x4b2a
00004af4: b3 a4 00 17           bra b32 $r10 0x0 ne 0x4b0b
00004af8: b4 a0 13              ld b32 $r10 D[$sp+0x4c]
00004afb: 8b 00 56 00           mov $r11 0x5600
00004aff: 0c 20                 mov $r12 0x20
00004b01: 7e 9c 77 00           lcall 0x779c
00004b05: 33 a0 00 06           bra b8 $r10 0x0 e 0x4b0b
00004b09: 03 0b               B mov $r3 0xb
00004b0b: fe 49 01            B mov $r9 $sp
00004b0e: 90 99 f0              add b32 $r9 $r9 0xf0
00004b11: bf 9f                 ld b32 $r15 D[$r9]
00004b13: 89 50 5f 00           mov $r9 0x5f50
00004b17: bf 99                 ld b32 $r9 D[$r9]
00004b19: b2 3a                 mov b32 $r10 $r3
00004b1b: a6 f9                 cmp b32 $r15 $r9
00004b1d: f4 0b 31              bra e 0x4b4e
00004b20: 3e 4a 4b 00           lbra 0x4b4a
00004b24: b2 93               B mov b32 $r3 $r9
00004b26: 3e 0b 4b 00           lbra 0x4b0b
00004b2a: b2 03               B mov b32 $r3 $r0
00004b2c: 3e 0b 4b 00           lbra 0x4b0b
00004b30: fe 41 01            B mov $r1 $sp
00004b33: 0a 10                 mov $r10 0x10
00004b35: 90 11 b0              add b32 $r1 $r1 0xb0
00004b38: b2 7b                 mov b32 $r11 $r7
00004b3a: b2 1c                 mov b32 $r12 $r1
00004b3c: 7e b4 3f 00           lcall 0x3fb4
00004b40: b2 a0                 mov b32 $r0 $r10
00004b42: b3 a4 00 e8           bra b32 $r10 0x0 ne 0x4b2a
00004b46: 3e dd 45 00           lbra 0x45dd
00004b4a: 7e 4b 76 00         B lcall 0x764b
00004b4e: f4 30 08            B add $sp 0x8
00004b51: fb 83 c8 00           mpopaddret $r8 0xc8

00004b55: f4 30 f4           C  add $sp -0xc
00004b58: 8f 50 5f 00           mov $r15 0x5f50
00004b5c: f9 72                 mpush $r7
00004b5e: bf ff                 ld b32 $r15 D[$r15]
00004b60: f4 30 f4              add $sp -0xc
00004b63: fe 49 01              mov $r9 $sp
00004b66: 90 99 34              add b32 $r9 $r9 0x34
00004b69: a0 9f                 st b32 D[$r9] $r15
00004b6b: 89 30 03 00           mov $r9 0x330
00004b6f: 18 99 04              ld b8 $r9 D[$r9+0x4]
00004b72: b2 a1                 mov b32 $r1 $r10
00004b74: 00 01                 mov $r0 0x1
00004b76: 98 a2 1c              ld b32 $r2 D[$r10+0x70]
00004b79: 98 a5 1d              ld b32 $r5 D[$r10+0x74]
00004b7c: 98 a3 0a              ld b32 $r3 D[$r10+0x28]
00004b7f: 98 a4 24              ld b32 $r4 D[$r10+0x90]
00004b82: 98 a6 06              ld b32 $r6 D[$r10+0x18]
00004b85: 98 a7 22              ld b32 $r7 D[$r10+0x88]
00004b88: 33 99 00 2d 01        bra b8 $r9 0x0 e 0x4cb5
00004b8d: 98 ac 12              ld b32 $r12 D[$r10+0x48]
00004b90: 98 ae 13              ld b32 $r14 D[$r10+0x4c]
00004b93: 8d 00 03 00           mov $r13 0x300
00004b97: 89 20 03 00           mov $r9 0x320
00004b9b: b0 91 01              st b32 D[$sp+0x4] $r9
00004b9e: 95 cf 08              shr b32 $r15 $r12 0x8
00004ba1: 95 e9 08              shr b32 $r9 $r14 0x8
00004ba4: b6 e4 18              shl b32 $r14 0x18
00004ba7: b5 d9 09              st b32 D[$r13+0x24] $r9
00004baa: fd fe 05              or $r15 $r14
00004bad: b5 df 08              st b32 D[$r13+0x20] $r15
00004bb0: 98 ad 14              ld b32 $r13 D[$r10+0x50]
00004bb3: 0e 01                 mov $r14 0x1
00004bb5: f0 c4 ff              and $r12 0xff
00004bb8: b0 e1 00              st b32 D[$sp] $r14
00004bbb: 8a 00 06 00           mov $r10 0x600
00004bbf: 3d b4                 clear b8 $r11
00004bc1: 7e d7 1c 00           lcall 0x1cd7
00004bc5: 98 19 14              ld b32 $r9 D[$r1+0x50]
00004bc8: a6 9a                 cmp b32 $r9 $r10
00004bca: f4 1b 0a              bra ne 0x4bd4
00004bcd: 98 19 15              ld b32 $r9 D[$r1+0x54]
00004bd0: b3 90 00 0a           bra b32 $r9 0x0 e 0x4bda
00004bd4: 00 02               B mov $r0 0x2
00004bd6: 3e b5 4c 00           lbra 0x4cb5
00004bda: 89 00 48 00         B mov $r9 0x4800
00004bde: 3f 99                 ld b8 $r9 D[$r9]
00004be0: 0a 06                 mov $r10 0x6
00004be2: 33 94 00 06           bra b8 $r9 0x0 ne 0x4be8
00004be6: 0a 08                 mov $r10 0x8
00004be8: 8b 00 06 00         B mov $r11 0x600
00004bec: 8c 00 57 00           mov $r12 0x5700
00004bf0: 7e b4 3f 00           lcall 0x3fb4
00004bf4: b2 a0                 mov b32 $r0 $r10
00004bf6: b3 ad 00 bf 00        bra b32 $r10 0x0 ne 0x4cb5
00004bfb: 89 00 06 00           mov $r9 0x600
00004bff: b0 91 01              st b32 D[$sp+0x4] $r9
00004c02: 09 01                 mov $r9 0x1
00004c04: b0 31 00              st b32 D[$sp] $r3
00004c07: bc 42 e2              sub b32 $r14 $r4 $r2
00004c0a: 30 91 08              st b8 D[$sp+0x8] $r9
00004c0d: 0a 0c                 mov $r10 0xc
00004c0f: 8b 00 57 00           mov $r11 0x5700
00004c13: b2 2c                 mov b32 $r12 $r2
00004c15: b2 5d                 mov b32 $r13 $r5
00004c17: 7e 7c 42 00           lcall 0x427c
00004c1b: b2 a0                 mov b32 $r0 $r10
00004c1d: b3 ad 00 98 00        bra b32 $r10 0x0 ne 0x4cb5
00004c22: 89 00 48 00           mov $r9 0x4800
00004c26: 3f 99                 ld b8 $r9 D[$r9]
00004c28: 0a 07                 mov $r10 0x7
00004c2a: 33 94 00 06           bra b8 $r9 0x0 ne 0x4c30
00004c2e: 0a 09                 mov $r10 0x9
00004c30: 8b 00 06 00         B mov $r11 0x600
00004c34: 8c 00 57 00           mov $r12 0x5700
00004c38: 7e b4 3f 00           lcall 0x3fb4
00004c3c: b2 a0                 mov b32 $r0 $r10
00004c3e: b3 a4 00 77           bra b32 $r10 0x0 ne 0x4cb5
00004c42: 89 00 06 00           mov $r9 0x600
00004c46: b0 91 01              st b32 D[$sp+0x4] $r9
00004c49: 3d 94                 clear b8 $r9
00004c4b: b0 61 00              st b32 D[$sp] $r6
00004c4e: b2 2c                 mov b32 $r12 $r2
00004c50: b2 5d                 mov b32 $r13 $r5
00004c52: bc 72 e2              sub b32 $r14 $r7 $r2
00004c55: 30 91 08              st b8 D[$sp+0x8] $r9
00004c58: 0a 0c                 mov $r10 0xc
00004c5a: 8b 00 57 00           mov $r11 0x5700
00004c5e: 7e 7c 42 00           lcall 0x427c
00004c62: b2 a0                 mov b32 $r0 $r10
00004c64: b3 a4 00 51           bra b32 $r10 0x0 ne 0x4cb5
00004c68: fe 42 01              mov $r2 $sp
00004c6b: 0a 12                 mov $r10 0x12
00004c6d: 90 22 30              add b32 $r2 $r2 0x30
00004c70: 8b 00 06 00           mov $r11 0x600
00004c74: b2 2c                 mov b32 $r12 $r2
00004c76: 7e b4 3f 00           lcall 0x3fb4
00004c7a: b3 a4 00 22           bra b32 $r10 0x0 ne 0x4c9c
00004c7e: fe 4c 01              mov $r12 $sp
00004c81: 0a 13                 mov $r10 0x13
00004c83: 8b 00 06 00           mov $r11 0x600
00004c87: 90 cc 2c              add b32 $r12 $r12 0x2c
00004c8a: 7e b4 3f 00           lcall 0x3fb4
00004c8e: b3 a4 00 0e           bra b32 $r10 0x0 ne 0x4c9c
00004c92: bf 2a                 ld b32 $r10 D[$r2]
00004c94: 7e d9 41 00           lcall 0x41d9
00004c98: b3 a0 00 0a           bra b32 $r10 0x0 e 0x4ca2
00004c9c: b2 a0               B mov b32 $r0 $r10
00004c9e: 3e b5 4c 00           lbra 0x4cb5
00004ca2: bf 29               B ld b32 $r9 D[$r2]
00004ca4: 8a d0 82 11           mov $r10 0x1182d0
00004ca8: b5 19 3b              st b32 D[$r1+0xec] $r9
00004cab: bf 2b                 ld b32 $r11 D[$r2]
00004cad: f1 b4 ff 0f           and $r11 0xfff
00004cb1: 7e 6f 25 00           lcall 0x256f
00004cb5: fe 49 01            B mov $r9 $sp
00004cb8: 90 99 34              add b32 $r9 $r9 0x34
00004cbb: bf 9f                 ld b32 $r15 D[$r9]
00004cbd: 89 50 5f 00           mov $r9 0x5f50
00004cc1: bf 99                 ld b32 $r9 D[$r9]
00004cc3: b2 0a                 mov b32 $r10 $r0
00004cc5: a6 f9                 cmp b32 $r15 $r9
00004cc7: f4 0b 07              bra e 0x4cce
00004cca: 7e 4b 76 00           lcall 0x764b
00004cce: f4 30 0c            B add $sp 0xc
00004cd1: fb 75 0c              mpopaddret $r7 0xc

00004cd4: f4 30 f4           C  add $sp -0xc
00004cd7: 8f 50 5f 00           mov $r15 0x5f50
00004cdb: f9 22                 mpush $r2
00004cdd: bf ff                 ld b32 $r15 D[$r15]
00004cdf: fe 49 01              mov $r9 $sp
00004ce2: 90 99 14              add b32 $r9 $r9 0x14
00004ce5: b2 a0                 mov b32 $r0 $r10
00004ce7: fe 41 01              mov $r1 $sp
00004cea: fe 42 01              mov $r2 $sp
00004ced: 90 11 10              add b32 $r1 $r1 0x10
00004cf0: 90 22 0c              add b32 $r2 $r2 0xc
00004cf3: a0 9f                 st b32 D[$r9] $r15
00004cf5: 0a 01                 mov $r10 0x1
00004cf7: b2 1b                 mov b32 $r11 $r1
00004cf9: b2 2c                 mov b32 $r12 $r2
00004cfb: 7e 05 7c 00           lcall 0x7c05
00004cff: b3 a4 00 2c           bra b32 $r10 0x0 ne 0x4d2b
00004d03: 0a 01                 mov $r10 0x1
00004d05: 32 ab                 mov b8 $r11 $r10
00004d07: 7e af 27 00           lcall 0x27af
00004d0b: b3 a4 00 20           bra b32 $r10 0x0 ne 0x4d2b
00004d0f: 7e 18 70 00           lcall 0x7018
00004d13: b3 a4 00 18           bra b32 $r10 0x0 ne 0x4d2b
00004d17: b2 0b                 mov b32 $r11 $r0
00004d19: 0a 02                 mov $r10 0x2
00004d1b: 7e 48 6f 00           lcall 0x6f48
00004d1f: b3 a4 00 0c           bra b32 $r10 0x0 ne 0x4d2b
00004d23: b2 1b                 mov b32 $r11 $r1
00004d25: b2 2c                 mov b32 $r12 $r2
00004d27: 7e 05 7c 00           lcall 0x7c05
00004d2b: fe 49 01            B mov $r9 $sp
00004d2e: 90 99 14              add b32 $r9 $r9 0x14
00004d31: bf 9f                 ld b32 $r15 D[$r9]
00004d33: 89 50 5f 00           mov $r9 0x5f50
00004d37: bf 99                 ld b32 $r9 D[$r9]
00004d39: a6 f9                 cmp b32 $r15 $r9
00004d3b: f4 0b 07              bra e 0x4d42
00004d3e: 7e 4b 76 00           lcall 0x764b
00004d42: fb 25 0c            B mpopaddret $r2 0xc

00004d45: f4 30 fc           C  add $sp -0x4
00004d48: 8f 50 5f 00           mov $r15 0x5f50
00004d4c: f9 02                 mpush $r0
00004d4e: bf ff                 ld b32 $r15 D[$r15]
00004d50: f4 30 f0              add $sp -0x10
00004d53: fe 49 01              mov $r9 $sp
00004d56: 90 99 14              add b32 $r9 $r9 0x14
00004d59: b2 a0                 mov b32 $r0 $r10
00004d5b: a0 9f                 st b32 D[$r9] $r15
00004d5d: 7e d4 4c 00           lcall 0x4cd4
00004d61: b3 a4 00 2a           bra b32 $r10 0x0 ne 0x4d8b
00004d65: 98 0e 26              ld b32 $r14 D[$r0+0x98]
00004d68: 98 0f 27              ld b32 $r15 D[$r0+0x9c]
00004d6b: 09 0f                 mov $r9 0xf
00004d6d: b0 f1 01              st b32 D[$sp+0x4] $r15
00004d70: b0 e1 00              st b32 D[$sp] $r14
00004d73: 8a 48 03 00           mov $r10 0x348
00004d77: 98 0d 1c              ld b32 $r13 D[$r0+0x70]
00004d7a: 98 0e 1d              ld b32 $r14 D[$r0+0x74]
00004d7d: bd b4                 clear b32 $r11
00004d7f: b0 91 03              st b32 D[$sp+0xc] $r9
00004d82: b0 91 02              st b32 D[$sp+0x8] $r9
00004d85: 0c 01                 mov $r12 0x1
00004d87: 7e 07 3f 00           lcall 0x3f07
00004d8b: fe 49 01            B mov $r9 $sp
00004d8e: 90 99 14              add b32 $r9 $r9 0x14
00004d91: bf 9f                 ld b32 $r15 D[$r9]
00004d93: 89 50 5f 00           mov $r9 0x5f50
00004d97: bf 99                 ld b32 $r9 D[$r9]
00004d99: a6 f9                 cmp b32 $r15 $r9
00004d9b: f4 0b 07              bra e 0x4da2
00004d9e: 7e 4b 76 00           lcall 0x764b
00004da2: f4 30 10            B add $sp 0x10
00004da5: fb 05 04              mpopaddret $r0 0x4

00004da8: f5 30 7c ff        C  add $sp -0x84
00004dac: 8f 50 5f 00           mov $r15 0x5f50
00004db0: f9 42                 mpush $r4
00004db2: bf ff                 ld b32 $r15 D[$r15]
00004db4: fe 49 01              mov $r9 $sp
00004db7: 90 99 94              add b32 $r9 $r9 0x94
00004dba: 32 b3                 mov b8 $r3 $r11
00004dbc: a0 9f                 st b32 D[$r9] $r15
00004dbe: 89 30 03 00           mov $r9 0x330
00004dc2: 18 99 04              ld b8 $r9 D[$r9+0x4]
00004dc5: 32 c4                 mov b8 $r4 $r12
00004dc7: 33 99 00 7f 01        bra b8 $r9 0x0 e 0x4f46
00004dcc: 89 00 05 00           mov $r9 0x500
00004dd0: a6 a9                 cmp b32 $r10 $r9
00004dd2: f5 1b 74 01           bra ne 0x4f46
00004dd6: bd b4                 clear b32 $r11
00004dd8: 0c 40                 mov $r12 0x40
00004dda: 8a 00 16 00           mov $r10 0x1600
00004dde: 7e 41 23 00           lcall 0x2341
00004de2: bd b4                 clear b32 $r11
00004de4: 0c 4c                 mov $r12 0x4c
00004de6: fe 4a 01              mov $r10 $sp
00004de9: 90 aa 14              add b32 $r10 $r10 0x14
00004dec: 7e 41 23 00           lcall 0x2341
00004df0: fe 4a 01              mov $r10 $sp
00004df3: bd b4                 clear b32 $r11
00004df5: 90 aa 60              add b32 $r10 $r10 0x60
00004df8: 0c 14                 mov $r12 0x14
00004dfa: 7e 41 23 00           lcall 0x2341
00004dfe: 33 30 00 14           bra b8 $r3 0x0 e 0x4e12
00004e02: fe 4a 01              mov $r10 $sp
00004e05: 8b 20 05 00           mov $r11 0x520
00004e09: 90 aa 74              add b32 $r10 $r10 0x74
00004e0c: 0c 20                 mov $r12 0x20
00004e0e: 7e 7a 23 00           lcall 0x237a
00004e12: bd b4               B clear b32 $r11
00004e14: 0c 20                 mov $r12 0x20
00004e16: 8a 20 05 00           mov $r10 0x520
00004e1a: 7e 41 23 00           lcall 0x2341
00004e1e: 8a 30 03 00           mov $r10 0x330
00004e22: db 14 84 d7 17        mov $r11 0x17d78414
00004e27: 7e c3 64 00           lcall 0x64c3
00004e2b: b2 a0                 mov b32 $r0 $r10
00004e2d: b3 ad 00 1b 01        bra b32 $r10 0x0 ne 0x4f48
00004e32: 8a 30 03 00           mov $r10 0x330
00004e36: 32 4b                 mov b8 $r11 $r4
00004e38: 7e 15 63 00           lcall 0x6315
00004e3c: b2 a0                 mov b32 $r0 $r10
00004e3e: b3 ad 00 0a 01        bra b32 $r10 0x0 ne 0x4f48
00004e43: 8a 40 16 00           mov $r10 0x1640
00004e47: 7e 6f 34 00           lcall 0x346f
00004e4b: b2 a0                 mov b32 $r0 $r10
00004e4d: b3 ad 00 a7 00        bra b32 $r10 0x0 ne 0x4ef4
00004e52: 8b 40 16 00           mov $r11 0x1640
00004e56: 0c 10                 mov $r12 0x10
00004e58: fe 41 01              mov $r1 $sp
00004e5b: 90 11 14              add b32 $r1 $r1 0x14
00004e5e: 90 1a 08              add b32 $r10 $r1 0x8
00004e61: 7e 7a 23 00           lcall 0x237a
00004e65: 09 02                 mov $r9 0x2
00004e67: a0 19                 st b32 D[$r1] $r9
00004e69: 09 10                 mov $r9 0x10
00004e6b: 42 00 01              mov $r2 0x100
00004e6e: b5 19 12              st b32 D[$r1+0x48] $r9
00004e71: b5 12 01              st b32 D[$r1+0x4] $r2
00004e74: 8a 30 03 00           mov $r10 0x330
00004e78: b2 1b                 mov b32 $r11 $r1
00004e7a: 7e 16 68 00           lcall 0x6816
00004e7e: b2 a0                 mov b32 $r0 $r10
00004e80: b3 a4 00 74           bra b32 $r10 0x0 ne 0x4ef4
00004e84: 8f 00 05 00           mov $r15 0x500
00004e88: fe 49 01              mov $r9 $sp
00004e8b: 90 99 60              add b32 $r9 $r9 0x60
00004e8e: b5 9f 03              st b32 D[$r9+0xc] $r15
00004e91: 0f 01                 mov $r15 0x1
00004e93: b5 9a 04              st b32 D[$r9+0x10] $r10
00004e96: 20 9a                 st b8 D[$r9] $r10
00004e98: b5 9a 01              st b32 D[$r9+0x4] $r10
00004e9b: b5 92 02              st b32 D[$r9+0x8] $r2
00004e9e: b2 9c                 mov b32 $r12 $r9
00004ea0: 35 9f 01              st b8 D[$r9+0x1] $r15
00004ea3: 8a 30 03 00           mov $r10 0x330
00004ea7: b2 1b                 mov b32 $r11 $r1
00004ea9: 7e a5 67 00           lcall 0x67a5
00004ead: b2 a0                 mov b32 $r0 $r10
00004eaf: b3 a4 00 45           bra b32 $r10 0x0 ne 0x4ef4
00004eb3: b2 1b                 mov b32 $r11 $r1
00004eb5: 8a 30 03 00           mov $r10 0x330
00004eb9: 8c 00 16 00           mov $r12 0x1600
00004ebd: 7e 56 65 00           lcall 0x6556
00004ec1: b2 a0                 mov b32 $r0 $r10
00004ec3: b3 a4 00 31           bra b32 $r10 0x0 ne 0x4ef4
00004ec7: 33 30 00 1f           bra b8 $r3 0x0 e 0x4ee6
00004ecb: fe 4b 01              mov $r11 $sp
00004ece: 8a 00 16 00           mov $r10 0x1600
00004ed2: 90 bb 74              add b32 $r11 $r11 0x74
00004ed5: 0c 20                 mov $r12 0x20
00004ed7: 7e 9c 77 00           lcall 0x779c
00004edb: 33 a0 00 1d           bra b8 $r10 0x0 e 0x4ef8
00004edf: 40 98 00              mov $r0 0x98
00004ee2: 3e f8 4e 00           lbra 0x4ef8
00004ee6: 8b 00 16 00         B mov $r11 0x1600
00004eea: 0c 20                 mov $r12 0x20
00004eec: 8a 20 05 00           mov $r10 0x520
00004ef0: 3e 04 4f 00           lbra 0x4f04
00004ef4: 33 30 00 14         B bra b8 $r3 0x0 e 0x4f08
00004ef8: fe 4b 01            B mov $r11 $sp
00004efb: 8a 20 05 00           mov $r10 0x520
00004eff: 90 bb 74              add b32 $r11 $r11 0x74
00004f02: 0c 20                 mov $r12 0x20
00004f04: 7e 7a 23 00         B lcall 0x237a
00004f08: 7e 0c 33 00         B lcall 0x330c
00004f0c: 32 4b                 mov b8 $r11 $r4
00004f0e: 8a 30 03 00           mov $r10 0x330
00004f12: 7e c7 62 00           lcall 0x62c7
00004f16: b3 04 00 06           bra b32 $r0 0x0 ne 0x4f1c
00004f1a: b2 a0                 mov b32 $r0 $r10
00004f1c: bd b4               B clear b32 $r11
00004f1e: 0c 40                 mov $r12 0x40
00004f20: 8a 00 16 00           mov $r10 0x1600
00004f24: 7e 41 23 00           lcall 0x2341
00004f28: bd b4                 clear b32 $r11
00004f2a: 0c 10                 mov $r12 0x10
00004f2c: 8a 40 16 00           mov $r10 0x1640
00004f30: 7e 41 23 00           lcall 0x2341
00004f34: fe 4a 01              mov $r10 $sp
00004f37: bd b4                 clear b32 $r11
00004f39: 0c 4c                 mov $r12 0x4c
00004f3b: 90 aa 14              add b32 $r10 $r10 0x14
00004f3e: 7e 41 23 00           lcall 0x2341
00004f42: 3e 48 4f 00           lbra 0x4f48
00004f46: 00 01               B mov $r0 0x1
00004f48: fe 49 01            B mov $r9 $sp
00004f4b: 90 99 94              add b32 $r9 $r9 0x94
00004f4e: bf 9f                 ld b32 $r15 D[$r9]
00004f50: 89 50 5f 00           mov $r9 0x5f50
00004f54: bf 99                 ld b32 $r9 D[$r9]
00004f56: b2 0a                 mov b32 $r10 $r0
00004f58: a6 f9                 cmp b32 $r15 $r9
00004f5a: f4 0b 07              bra e 0x4f61
00004f5d: 7e 4b 76 00           lcall 0x764b
00004f61: fb 43 84 00         B mpopaddret $r4 0x84

00004f65: f4 30 dc           C  add $sp -0x24
00004f68: 89 50 5f 00           mov $r9 0x5f50
00004f6c: f9 82                 mpush $r8
00004f6e: bf 99                 ld b32 $r9 D[$r9]
00004f70: fe 4f 01              mov $r15 $sp
00004f73: 86 30 03 00           mov $r6 0x330
00004f77: 90 ff 44              add b32 $r15 $r15 0x44
00004f7a: a0 f9                 st b32 D[$r15] $r9
00004f7c: 18 69 04              ld b8 $r9 D[$r6+0x4]
00004f7f: 30 e1 27              st b8 D[$sp+0x27] $r14
00004f82: b2 a7                 mov b32 $r7 $r10
00004f84: b2 b3                 mov b32 $r3 $r11
00004f86: b2 c4                 mov b32 $r4 $r12
00004f88: b2 d5                 mov b32 $r5 $r13
00004f8a: 34 80 4c              ld b8 $r8 D[$sp+0x4c]
00004f8d: 33 99 00 f2 00        bra b8 $r9 0x0 e 0x507f
00004f92: b3 c9 00 ed 00        bra b32 $r12 0x0 e 0x507f
00004f97: b3 dd 20 e8 00        bra b32 $r13 0x20 ne 0x507f
00004f9c: bd b4                 clear b32 $r11
00004f9e: 0c 40                 mov $r12 0x40
00004fa0: 8a 00 16 00           mov $r10 0x1600
00004fa4: 7e 41 23 00           lcall 0x2341
00004fa8: bd b4                 clear b32 $r11
00004faa: 0c 08                 mov $r12 0x8
00004fac: fe 42 01              mov $r2 $sp
00004faf: 90 22 28              add b32 $r2 $r2 0x28
00004fb2: b2 2a                 mov b32 $r10 $r2
00004fb4: 7e 41 23 00           lcall 0x2341
00004fb8: bd b4                 clear b32 $r11
00004fba: 0c 14                 mov $r12 0x14
00004fbc: fe 41 01              mov $r1 $sp
00004fbf: 90 11 30              add b32 $r1 $r1 0x30
00004fc2: b2 1a                 mov b32 $r10 $r1
00004fc4: 7e 41 23 00           lcall 0x2341
00004fc8: b2 6a                 mov b32 $r10 $r6
00004fca: db 14 84 d7 17        mov $r11 0x17d78414
00004fcf: 7e c3 64 00           lcall 0x64c3
00004fd3: b2 a0                 mov b32 $r0 $r10
00004fd5: b3 ad 00 ac 00        bra b32 $r10 0x0 ne 0x5081
00004fda: b2 6a                 mov b32 $r10 $r6
00004fdc: 32 8b                 mov b8 $r11 $r8
00004fde: 7e 15 63 00           lcall 0x6315
00004fe2: b2 a0                 mov b32 $r0 $r10
00004fe4: b3 ad 00 9d 00        bra b32 $r10 0x0 ne 0x5081
00004fe9: 09 02                 mov $r9 0x2
00004feb: b5 23 01              st b32 D[$r2+0x4] $r3
00004fee: a0 29                 st b32 D[$r2] $r9
00004ff0: b2 6a                 mov b32 $r10 $r6
00004ff2: b2 2b                 mov b32 $r11 $r2
00004ff4: 7e bc 63 00           lcall 0x63bc
00004ff8: b2 a0                 mov b32 $r0 $r10
00004ffa: b3 a4 00 65           bra b32 $r10 0x0 ne 0x505f
00004ffe: b5 1a 04              st b32 D[$r1+0x10] $r10
00005001: b5 13 02              st b32 D[$r1+0x8] $r3
00005004: 20 1a                 st b8 D[$r1] $r10
00005006: b5 1a 01              st b32 D[$r1+0x4] $r10
00005009: b5 17 03              st b32 D[$r1+0xc] $r7
0000500c: b2 1c                 mov b32 $r12 $r1
0000500e: 03 01                 mov $r3 0x1
00005010: b2 6a                 mov b32 $r10 $r6
00005012: 35 13 01              st b8 D[$r1+0x1] $r3
00005015: b2 2b                 mov b32 $r11 $r2
00005017: 7e 82 62 00           lcall 0x6282
0000501b: b2 a0                 mov b32 $r0 $r10
0000501d: b3 a4 00 42           bra b32 $r10 0x0 ne 0x505f
00005021: b2 6a                 mov b32 $r10 $r6
00005023: b2 2b                 mov b32 $r11 $r2
00005025: 32 3d                 mov b8 $r13 $r3
00005027: 8c 00 16 00           mov $r12 0x1600
0000502b: 7e 7d 5c 00           lcall 0x5c7d
0000502f: b2 a0                 mov b32 $r0 $r10
00005031: b3 a4 00 2e           bra b32 $r10 0x0 ne 0x505f
00005035: 34 90 27              ld b8 $r9 D[$sp+0x27]
00005038: 33 90 00 1b           bra b8 $r9 0x0 e 0x5053
0000503c: b2 4b                 mov b32 $r11 $r4
0000503e: b2 5c                 mov b32 $r12 $r5
00005040: 8a 00 16 00           mov $r10 0x1600
00005044: 7e 9c 77 00           lcall 0x779c
00005048: 33 a0 00 17           bra b8 $r10 0x0 e 0x505f
0000504c: 40 a4 00              mov $r0 0xa4
0000504f: 3e 5f 50 00           lbra 0x505f
00005053: b2 4a               B mov b32 $r10 $r4
00005055: b2 5c                 mov b32 $r12 $r5
00005057: 8b 00 16 00           mov $r11 0x1600
0000505b: 7e 7a 23 00           lcall 0x237a
0000505f: 32 8b               B mov b8 $r11 $r8
00005061: 8a 30 03 00           mov $r10 0x330
00005065: 7e c7 62 00           lcall 0x62c7
00005069: b3 04 00 06           bra b32 $r0 0x0 ne 0x506f
0000506d: b2 a0                 mov b32 $r0 $r10
0000506f: bd b4               B clear b32 $r11
00005071: 0c 40                 mov $r12 0x40
00005073: 8a 00 16 00           mov $r10 0x1600
00005077: 7e 41 23 00           lcall 0x2341
0000507b: 3e 81 50 00           lbra 0x5081
0000507f: 00 01               B mov $r0 0x1
00005081: fe 49 01            B mov $r9 $sp
00005084: 90 99 44              add b32 $r9 $r9 0x44
00005087: bf 9f                 ld b32 $r15 D[$r9]
00005089: 89 50 5f 00           mov $r9 0x5f50
0000508d: bf 99                 ld b32 $r9 D[$r9]
0000508f: b2 0a                 mov b32 $r10 $r0
00005091: a6 f9                 cmp b32 $r15 $r9
00005093: f4 0b 07              bra e 0x509a
00005096: 7e 4b 76 00           lcall 0x764b
0000509a: fb 85 24            B mpopaddret $r8 0x24

0000509d: f5 30 78 ff        C  add $sp -0x88
000050a1: 89 50 5f 00           mov $r9 0x5f50
000050a5: f9 82                 mpush $r8
000050a7: bf 99                 ld b32 $r9 D[$r9]
000050a9: f4 30 f0              add $sp -0x10
000050ac: fe 4f 01              mov $r15 $sp
000050af: 90 ff b8              add b32 $r15 $r15 0xb8
000050b2: a0 f9                 st b32 D[$r15] $r9
000050b4: 30 c1 36              st b8 D[$sp+0x36] $r12
000050b7: 89 00 05 00           mov $r9 0x500
000050bb: a6 a9                 cmp b32 $r10 $r9
000050bd: f5 1b 22 07           bra ne 0x57df
000050c1: 89 00 04 00           mov $r9 0x400
000050c5: a6 b9                 cmp b32 $r11 $r9
000050c7: f5 1b 18 07           bra ne 0x57df
000050cb: 98 a9 28              ld b32 $r9 D[$r10+0xa0]
000050ce: 98 a2 04              ld b32 $r2 D[$r10+0x10]
000050d1: 98 a3 05              ld b32 $r3 D[$r10+0x14]
000050d4: b0 31 0f              st b32 D[$sp+0x3c] $r3
000050d7: b0 21 0e              st b32 D[$sp+0x38] $r2
000050da: 98 b2 1c              ld b32 $r2 D[$r11+0x70]
000050dd: 98 b3 1d              ld b32 $r3 D[$r11+0x74]
000050e0: f0 94 01              and $r9 0x1
000050e3: 98 be 2a              ld b32 $r14 D[$r11+0xa8]
000050e6: 98 bf 2b              ld b32 $r15 D[$r11+0xac]
000050e9: 30 91 37              st b8 D[$sp+0x37] $r9
000050ec: b0 31 11              st b32 D[$sp+0x44] $r3
000050ef: b0 21 10              st b32 D[$sp+0x40] $r2
000050f2: bc e2 62              sub b32 $r6 $r14 $r2
000050f5: bc f3 73              sbb b32 $r7 $r15 $r3
000050f8: 34 30 37              ld b8 $r3 D[$sp+0x37]
000050fb: 30 c6 00              cmp b8 $r12 0x0
000050fe: f0 dc 0b              xbit $r13 $flags z
00005101: f0 d6 01              xor $r13 0x1
00005104: 09 05                 mov $r9 0x5
00005106: 3b 9d 02              sub b8 $r9 $r13
00005109: 30 91 4b              st b8 D[$sp+0x4b] $r9
0000510c: 33 30 00 16           bra b8 $r3 0x0 e 0x5122
00005110: 89 30 03 00           mov $r9 0x330
00005114: 8a 10 03 00           mov $r10 0x310
00005118: b0 91 14              st b32 D[$sp+0x50] $r9
0000511b: b0 a1 13              st b32 D[$sp+0x4c] $r10
0000511e: 3e 32 51 00           lbra 0x5132
00005122: 8b 60 03 00         B mov $r11 0x360
00005126: fe 4c 01              mov $r12 $sp
00005129: b0 b1 14              st b32 D[$sp+0x50] $r11
0000512c: 90 cc 74              add b32 $r12 $r12 0x74
0000512f: b0 c1 13              st b32 D[$sp+0x4c] $r12
00005132: bd b4               B clear b32 $r11
00005134: 4c 00 10              mov $r12 0x1000
00005137: 8a 00 06 00           mov $r10 0x600
0000513b: 7e 41 23 00           lcall 0x2341
0000513f: bd b4                 clear b32 $r11
00005141: 0c 40                 mov $r12 0x40
00005143: 8a 00 16 00           mov $r10 0x1600
00005147: 7e 41 23 00           lcall 0x2341
0000514b: bd b4                 clear b32 $r11
0000514d: 4c 0c 04              mov $r12 0x40c
00005150: 8a 00 59 00           mov $r10 0x5900
00005154: 7e 41 23 00           lcall 0x2341
00005158: bd b4                 clear b32 $r11
0000515a: 0c 08                 mov $r12 0x8
0000515c: fe 4a 01              mov $r10 $sp
0000515f: 90 aa 9c              add b32 $r10 $r10 0x9c
00005162: 7e 41 23 00           lcall 0x2341
00005166: bd b4                 clear b32 $r11
00005168: 0c 10                 mov $r12 0x10
0000516a: fe 4a 01              mov $r10 $sp
0000516d: 90 aa 74              add b32 $r10 $r10 0x74
00005170: 7e 41 23 00           lcall 0x2341
00005174: bd b4                 clear b32 $r11
00005176: 0c 08                 mov $r12 0x8
00005178: fe 4a 01              mov $r10 $sp
0000517b: 90 aa 94              add b32 $r10 $r10 0x94
0000517e: 7e 41 23 00           lcall 0x2341
00005182: bd b4                 clear b32 $r11
00005184: 0c 14                 mov $r12 0x14
00005186: fe 4a 01              mov $r10 $sp
00005189: 90 aa a4              add b32 $r10 $r10 0xa4
0000518c: 7e 41 23 00           lcall 0x2341
00005190: 7e e1 31 00           lcall 0x31e1
00005194: b4 d0 10              ld b32 $r13 D[$sp+0x40]
00005197: b0 61 1c              st b32 D[$sp+0x70] $r6
0000519a: b2 69                 mov b32 $r9 $r6
0000519c: fd 9d 05              or $r9 $r13
0000519f: f1 94 ff 0f           and $r9 0xfff
000051a3: f5 1b 42 06           bra ne 0x57e5
000051a7: b3 74 00 0c           bra b32 $r7 0x0 ne 0x51b3
000051ab: b1 66 ff 1f           cmp b32 $r6 0x1fff
000051af: f5 0d 36 06           bra be 0x57e5
000051b3: 8f 00 05 00         B mov $r15 0x500
000051b7: 98 f9 07              ld b32 $r9 D[$r15+0x1c]
000051ba: a6 97                 cmp b32 $r9 $r7
000051bc: f4 08 0e              bra b 0x51ca
000051bf: f4 1b 12              bra ne 0x51d1
000051c2: 98 f9 06              ld b32 $r9 D[$r15+0x18]
000051c5: a6 96                 cmp b32 $r9 $r6
000051c7: f4 18 0a              bra ae 0x51d1
000051ca: 42 96 00            B mov $r2 0x96
000051cd: 3e e7 57 00           lbra 0x57e7
000051d1: 34 e0 36            B ld b8 $r14 D[$sp+0x36]
000051d4: 33 e4 00 14           bra b8 $r14 0x0 ne 0x51e8
000051d8: 81 00 04 00           mov $r1 0x400
000051dc: 98 10 12              ld b32 $r0 D[$r1+0x48]
000051df: b3 09 00 5a 02        bra b32 $r0 0x0 e 0x5439
000051e4: 3e 6a 53 00           lbra 0x536a
000051e8: bd b4               B clear b32 $r11
000051ea: 0c 40                 mov $r12 0x40
000051ec: 8a 00 16 00           mov $r10 0x1600
000051f0: 7e 41 23 00           lcall 0x2341
000051f4: 8a 60 05 00           mov $r10 0x560
000051f8: 8b 00 16 00           mov $r11 0x1600
000051fc: 0c 20                 mov $r12 0x20
000051fe: 7e 9c 77 00           lcall 0x779c
00005202: 33 a9 00 58 06        bra b8 $r10 0x0 e 0x585a
00005207: 89 00 04 00           mov $r9 0x400
0000520b: 98 91 12              ld b32 $r1 D[$r9+0x48]
0000520e: fe 40 01              mov $r0 $sp
00005211: 90 00 8c              add b32 $r0 $r0 0x8c
00005214: b0 01 00              st b32 D[$sp] $r0
00005217: bd 94                 clear b32 $r9
00005219: b5 09 01              st b32 D[$r0+0x4] $r9
0000521c: a0 09                 st b32 D[$r0] $r9
0000521e: 92 1a 00              sub b32 $r10 $r1 0x0
00005221: bd b4                 clear b32 $r11
00005223: b0 b1 1b              st b32 D[$sp+0x6c] $r11
00005226: b0 a1 1a              st b32 D[$sp+0x68] $r10
00005229: b4 40 1a              ld b32 $r4 D[$sp+0x68]
0000522c: 89 00 05 00           mov $r9 0x500
00005230: 98 92 04              ld b32 $r2 D[$r9+0x10]
00005233: 98 93 05              ld b32 $r3 D[$r9+0x14]
00005236: 8e 20 03 00           mov $r14 0x320
0000523a: b0 31 19              st b32 D[$sp+0x64] $r3
0000523d: b0 21 18              st b32 D[$sp+0x60] $r2
00005240: bd 54                 clear b32 $r5
00005242: 43 00 f0              mov $r3 -0x1000
00005245: b4 a0 18              ld b32 $r10 D[$sp+0x60]
00005248: b4 b0 19              ld b32 $r11 D[$sp+0x64]
0000524b: fd 43 04              and $r4 $r3
0000524e: b2 5d                 mov b32 $r13 $r5
00005250: b2 4c                 mov b32 $r12 $r4
00005252: 7e 48 2e 00           lcall 0x2e48
00005256: b2 a2                 mov b32 $r2 $r10
00005258: b3 ad 00 8f 05        bra b32 $r10 0x0 ne 0x57e7
0000525d: 98 0e 01              ld b32 $r14 D[$r0+0x4]
00005260: bf 0f                 ld b32 $r15 D[$r0]
00005262: 8b 20 03 00           mov $r11 0x320
00005266: b0 b1 01              st b32 D[$sp+0x4] $r11
00005269: 8d 00 03 00           mov $r13 0x300
0000526d: 95 e9 08              shr b32 $r9 $r14 0x8
00005270: c4 fc ff              and $r12 $r15 0xff
00005273: b5 d9 09              st b32 D[$r13+0x24] $r9
00005276: b6 e4 18              shl b32 $r14 0x18
00005279: b6 f5 08              shr b32 $r15 0x8
0000527c: fd fe 05              or $r15 $r14
0000527f: b5 df 08              st b32 D[$r13+0x20] $r15
00005282: 0e 01                 mov $r14 0x1
00005284: 8a 00 06 00           mov $r10 0x600
00005288: b0 e1 00              st b32 D[$sp] $r14
0000528b: 3d b4                 clear b8 $r11
0000528d: 4d 00 10              mov $r13 0x1000
00005290: 7e d7 1c 00           lcall 0x1cd7
00005294: b3 af 00 10 d0 00     bra b32 $r10 0x1000 ne 0x5364
0000529a: b8 19 0c 04 00        add b32 $r9 $r1 0x40c
0000529f: b4 c0 1a              ld b32 $r12 D[$sp+0x68]
000052a2: b4 d0 1b              ld b32 $r13 D[$sp+0x6c]
000052a5: fd 93 04              and $r9 $r3
000052a8: bb c4 02              sub b32 $r12 $r4
000052ab: bb d5 03              sbb b32 $r13 $r5
000052ae: a6 25                 cmp b32 $r2 $r5
000052b0: f4 1b 08              bra ne 0x52b8
000052b3: a6 94                 cmp b32 $r9 $r4
000052b5: f4 0c 0c              bra a 0x52c1
000052b8: bd 14               B clear b32 $r1
000052ba: 40 0c 04              mov $r0 0x40c
000052bd: 3e cb 52 00           lbra 0x52cb
000052c1: bd f4               B clear b32 $r15
000052c3: b2 ae                 mov b32 $r14 $r10
000052c5: bc ec 02              sub b32 $r0 $r14 $r12
000052c8: bc fd 13              sbb b32 $r1 $r15 $r13
000052cb: 8e 00 06 00         B mov $r14 0x600
000052cf: 8a 00 59 00           mov $r10 0x5900
000052d3: bc ce b0              add b32 $r11 $r12 $r14
000052d6: b2 0c                 mov b32 $r12 $r0
000052d8: 7e 7a 23 00           lcall 0x237a
000052dc: b3 1d 00 3c 05        bra b32 $r1 0x0 ne 0x5818
000052e1: b1 06 0b 04           cmp b32 $r0 0x40b
000052e5: f5 0c 33 05           bra a 0x5818
000052e9: b8 4c 00 10 00        add b32 $r12 $r4 0x1000
000052ee: 91 5d 00              adc b32 $r13 $r5 0x0
000052f1: b4 a0 18              ld b32 $r10 D[$sp+0x60]
000052f4: b4 b0 19              ld b32 $r11 D[$sp+0x64]
000052f7: fe 44 01              mov $r4 $sp
000052fa: 8e 20 03 00           mov $r14 0x320
000052fe: 90 44 8c              add b32 $r4 $r4 0x8c
00005301: b0 41 00              st b32 D[$sp] $r4
00005304: 7e 48 2e 00           lcall 0x2e48
00005308: b2 a2                 mov b32 $r2 $r10
0000530a: b3 ad 00 dd 04        bra b32 $r10 0x0 ne 0x57e7
0000530f: 98 4d 01              ld b32 $r13 D[$r4+0x4]
00005312: bf 4f                 ld b32 $r15 D[$r4]
00005314: 82 20 03 00           mov $r2 0x320
00005318: b0 21 01              st b32 D[$sp+0x4] $r2
0000531b: 8b 00 03 00           mov $r11 0x300
0000531f: 95 d9 08              shr b32 $r9 $r13 0x8
00005322: b5 b9 09              st b32 D[$r11+0x24] $r9
00005325: b6 d4 18              shl b32 $r13 0x18
00005328: c4 fc ff              and $r12 $r15 0xff
0000532b: 0e 01                 mov $r14 0x1
0000532d: b6 f5 08              shr b32 $r15 0x8
00005330: b0 e1 00              st b32 D[$sp] $r14
00005333: fd fd 05              or $r15 $r13
00005336: 8a 00 06 00           mov $r10 0x600
0000533a: b5 bf 08              st b32 D[$r11+0x20] $r15
0000533d: 4d 00 10              mov $r13 0x1000
00005340: 3d b4                 clear b8 $r11
00005342: 7e d7 1c 00           lcall 0x1cd7
00005346: b3 ae 00 10 1e        bra b32 $r10 0x1000 ne 0x5364
0000534b: 89 00 59 00           mov $r9 0x5900
0000534f: 4c 0c 04              mov $r12 0x40c
00005352: bc 09 a0              add b32 $r10 $r0 $r9
00005355: bb c0 02              sub b32 $r12 $r0
00005358: 8b 00 06 00           mov $r11 0x600
0000535c: 7e 7a 23 00           lcall 0x237a
00005360: 3e 18 58 00           lbra 0x5818
00005364: 02 02               B mov $r2 0x2
00005366: 3e e7 57 00           lbra 0x57e7
0000536a: fe 49 01            B mov $r9 $sp
0000536d: 90 99 84              add b32 $r9 $r9 0x84
00005370: 42 0c 04              mov $r2 0x40c
00005373: a0 90                 st b32 D[$r9] $r0
00005375: b2 9b                 mov b32 $r11 $r9
00005377: b5 92 01              st b32 D[$r9+0x4] $r2
0000537a: b2 1a                 mov b32 $r10 $r1
0000537c: 7e bc 7c 00           lcall 0x7cbc
00005380: b3 ad 00 b9 00        bra b32 $r10 0x0 ne 0x5439
00005385: 98 1c 1c              ld b32 $r12 D[$r1+0x70]
00005388: 98 1d 1d              ld b32 $r13 D[$r1+0x74]
0000538b: 8a 10 03 00           mov $r10 0x310
0000538f: 92 0e 00              sub b32 $r14 $r0 0x0
00005392: bd f4                 clear b32 $r15
00005394: b0 a1 01              st b32 D[$sp+0x4] $r10
00005397: bc ec e0              add b32 $r14 $r14 $r12
0000539a: bc fd f1              adc b32 $r15 $r15 $r13
0000539d: 94 fb 18              shl b32 $r11 $r15 0x18
000053a0: 95 e9 08              shr b32 $r9 $r14 0x8
000053a3: fd 9b 05              or $r9 $r11
000053a6: 8a 00 03 00           mov $r10 0x300
000053aa: b5 a9 04              st b32 D[$r10+0x10] $r9
000053ad: 95 f9 08              shr b32 $r9 $r15 0x8
000053b0: b5 a9 05              st b32 D[$r10+0x14] $r9
000053b3: c4 ec ff              and $r12 $r14 0xff
000053b6: b2 2d                 mov b32 $r13 $r2
000053b8: 0e 01                 mov $r14 0x1
000053ba: 8a 00 59 00           mov $r10 0x5900
000053be: b0 e1 00              st b32 D[$sp] $r14
000053c1: 3d b4                 clear b8 $r11
000053c3: 02 02                 mov $r2 0x2
000053c5: 7e d7 1c 00           lcall 0x1cd7
000053c9: b3 af 0c 04 1e 04     bra b32 $r10 0x40c ne 0x57e7
000053cf: 3e 30 58 00           lbra 0x5830
000053d3: 98 e3 02            B ld b32 $r3 D[$r14+0x8]
000053d6: 42 9d 00              mov $r2 0x9d
000053d9: b1 36 80 00           cmp b32 $r3 0x80
000053dd: f5 0c 0a 04           bra a 0x57e7
000053e1: b3 39 00 58 00        bra b32 $r3 0x0 e 0x5439
000053e6: 81 0c 59 00           mov $r1 0x590c
000053ea: bd 04                 clear b32 $r0
000053ec: bd 44                 clear b32 $r4
000053ee: 8c 0c 59 00         B mov $r12 0x590c
000053f2: 94 0b 03              shl b32 $r11 $r0 0x3
000053f5: 8a 00 04 00           mov $r10 0x400
000053f9: bc bc b0              add b32 $r11 $r11 $r12
000053fc: 7e bc 7c 00           lcall 0x7cbc
00005400: b2 a2                 mov b32 $r2 $r10
00005402: b3 ad 00 e5 03        bra b32 $r10 0x0 ne 0x57e7
00005407: bf 1e                 ld b32 $r14 D[$r1]
00005409: c4 e9 3f              and $r9 $r14 0x3f
0000540c: f5 1b 47 04           bra ne 0x5853
00005410: 98 1f 01              ld b32 $r15 D[$r1+0x4]
00005413: c4 f9 3f              and $r9 $r15 0x3f
00005416: f5 1b 3d 04           bra ne 0x5853
0000541a: b0 f6 3f              cmp b32 $r15 0x3f
0000541d: f5 0d 36 04           bra be 0x5853
00005421: 90 11 08              add b32 $r1 $r1 0x8
00005424: a6 e4                 cmp b32 $r14 $r4
00005426: f5 08 2d 04           bra b 0x5853
0000542a: bc fe 40              add b32 $r4 $r15 $r14
0000542d: 90 00 01              add b32 $r0 $r0 0x1
00005430: a6 03                 cmp b32 $r0 $r3
00005432: f4 08 bc              bra b 0x53ee
00005435: 3e 68 58 00           lbra 0x5868
00005439: bd b4               B clear b32 $r11
0000543b: 0c 20                 mov $r12 0x20
0000543d: 8a 60 05 00           mov $r10 0x560
00005441: 7e 41 23 00           lcall 0x2341
00005445: 3e 5a 58 00           lbra 0x585a
00005449: 89 00 59 00         B mov $r9 0x5900
0000544d: 98 99 02              ld b32 $r9 D[$r9+0x8]
00005450: 88 0c 59 00           mov $r8 0x590c
00005454: 8d 04 59 00           mov $r13 0x5904
00005458: 00 01                 mov $r0 0x1
0000545a: b6 94 03              shl b32 $r9 0x3
0000545d: b0 81 16              st b32 D[$sp+0x58] $r8
00005460: bc 9d 90              add b32 $r9 $r9 $r13
00005463: b0 91 17              st b32 D[$sp+0x5c] $r9
00005466: 34 e0 37            B ld b8 $r14 D[$sp+0x37]
00005469: 33 e0 00 0d           bra b8 $r14 0x0 e 0x5476
0000546d: 3d f4                 clear b8 $r15
0000546f: 30 f1 57              st b8 D[$sp+0x57] $r15
00005472: 3e 9e 54 00           lbra 0x549e
00005476: b4 e0 13            B ld b32 $r14 D[$sp+0x4c]
00005479: fe 49 01              mov $r9 $sp
0000547c: 90 99 9c              add b32 $r9 $r9 0x9c
0000547f: b4 a0 10              ld b32 $r10 D[$sp+0x40]
00005482: b4 b0 11              ld b32 $r11 D[$sp+0x44]
00005485: b0 91 00              st b32 D[$sp] $r9
00005488: bc 6a c0              add b32 $r12 $r6 $r10
0000548b: bc 7b d1              adc b32 $r13 $r7 $r11
0000548e: 7e 0c 59 00           lcall 0x590c
00005492: b2 a2                 mov b32 $r2 $r10
00005494: b3 ad 00 21 03        bra b32 $r10 0x0 ne 0x57b5
00005499: 02 01                 mov $r2 0x1
0000549b: 30 21 57              st b8 D[$sp+0x57] $r2
0000549e: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
000054a1: db 14 84 d7 17        mov $r11 0x17d78414
000054a6: 7e c3 64 00           lcall 0x64c3
000054aa: b2 a2                 mov b32 $r2 $r10
000054ac: b3 ad 00 f2 02        bra b32 $r10 0x0 ne 0x579e
000054b1: b4 a0 14              ld b32 $r10 D[$sp+0x50]
000054b4: 34 b0 4b              ld b8 $r11 D[$sp+0x4b]
000054b7: 7e 15 63 00           lcall 0x6315
000054bb: b2 a2                 mov b32 $r2 $r10
000054bd: b3 ad 00 e1 02        bra b32 $r10 0x0 ne 0x579e
000054c2: b4 30 1c              ld b32 $r3 D[$sp+0x70]
000054c5: fe 4f 01              mov $r15 $sp
000054c8: 09 02                 mov $r9 0x2
000054ca: 90 ff 94              add b32 $r15 $r15 0x94
000054cd: b5 f3 01              st b32 D[$r15+0x4] $r3
000054d0: a0 f9                 st b32 D[$r15] $r9
000054d2: 33 00 00 32           bra b8 $r0 0x0 e 0x5504
000054d6: 89 00 59 00           mov $r9 0x5900
000054da: 98 99 02              ld b32 $r9 D[$r9+0x8]
000054dd: 8f 10 59 00           mov $r15 0x5910
000054e1: b4 d0 1c              ld b32 $r13 D[$sp+0x70]
000054e4: 94 9e 03              shl b32 $r14 $r9 0x3
000054e7: bc ef e0              add b32 $r14 $r14 $r15
000054ea: 3e f6 54 00           lbra 0x54f6
000054ee: bf f9               B ld b32 $r9 D[$r15]
000054f0: 90 ff 08              add b32 $r15 $r15 0x8
000054f3: bb d9 02              sub b32 $r13 $r9
000054f6: a6 fe               B cmp b32 $r15 $r14
000054f8: f4 1b f6              bra ne 0x54ee
000054fb: fe 49 01              mov $r9 $sp
000054fe: 90 99 94              add b32 $r9 $r9 0x94
00005501: b5 9d 01              st b32 D[$r9+0x4] $r13
00005504: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
00005507: fe 40 01              mov $r0 $sp
0000550a: 90 00 94              add b32 $r0 $r0 0x94
0000550d: b2 0b                 mov b32 $r11 $r0
0000550f: 7e bc 63 00           lcall 0x63bc
00005513: b2 a2                 mov b32 $r2 $r10
00005515: b3 ad 00 ef 02        bra b32 $r10 0x0 ne 0x5804
0000551a: 0f 02                 mov $r15 0x2
0000551c: fe 49 01              mov $r9 $sp
0000551f: 90 99 a4              add b32 $r9 $r9 0xa4
00005522: 20 9f                 st b8 D[$r9] $r15
00005524: 0f 01                 mov $r15 0x1
00005526: 35 9f 01              st b8 D[$r9+0x1] $r15
00005529: b4 a0 13              ld b32 $r10 D[$sp+0x4c]
0000552c: bd 04                 clear b32 $r0
0000552e: bd 44                 clear b32 $r4
00005530: bd 14                 clear b32 $r1
00005532: 98 aa 02              ld b32 $r10 D[$r10+0x8]
00005535: bd 54                 clear b32 $r5
00005537: b5 92 02              st b32 D[$r9+0x8] $r2
0000553a: b5 9a 01              st b32 D[$r9+0x4] $r10
0000553d: 3e 04 57 00           lbra 0x5704
00005541: b3 80 00 4f         B bra b32 $r8 0x0 e 0x5590
00005545: bf 8d                 ld b32 $r13 D[$r8]
00005547: bd b4                 clear b32 $r11
00005549: a6 b1                 cmp b32 $r11 $r1
0000554b: f4 1b 08              bra ne 0x5553
0000554e: a6 d0                 cmp b32 $r13 $r0
00005550: f4 0c 40              bra a 0x5590
00005553: 98 89 01            B ld b32 $r9 D[$r8+0x4]
00005556: b8 0e 00 10 00        add b32 $r14 $r0 0x1000
0000555b: 91 1f 00              adc b32 $r15 $r1 0x0
0000555e: bc d9 90              add b32 $r9 $r13 $r9
00005561: b0 f6 00              cmp b32 $r15 0x0
00005564: f4 0c 17              bra a 0x557b
00005567: f4 1b 08              bra ne 0x556f
0000556a: a6 e9                 cmp b32 $r14 $r9
0000556c: f4 0c 0f              bra a 0x557b
0000556f: 4c 00 f0            B mov $r12 -0x1000
00005572: bd 14                 clear b32 $r1
00005574: ff 9c 04              and $r0 $r9 $r12
00005577: 3e 04 57 00           lbra 0x5704
0000557b: b4 d0 17            B ld b32 $r13 D[$sp+0x5c]
0000557e: a6 8d                 cmp b32 $r8 $r13
00005580: f4 1b 09              bra ne 0x5589
00005583: bd 84                 clear b32 $r8
00005585: 3e 04 57 00           lbra 0x5704
00005589: 90 88 08            B add b32 $r8 $r8 0x8
0000558c: 3e 04 57 00           lbra 0x5704
00005590: fe 4e 01            B mov $r14 $sp
00005593: 90 ee 8c              add b32 $r14 $r14 0x8c
00005596: b4 a0 0e              ld b32 $r10 D[$sp+0x38]
00005599: b4 b0 0f              ld b32 $r11 D[$sp+0x3c]
0000559c: b0 e1 00              st b32 D[$sp] $r14
0000559f: b2 1d                 mov b32 $r13 $r1
000055a1: b2 0c                 mov b32 $r12 $r0
000055a3: 8e 20 03 00           mov $r14 0x320
000055a7: 7e 48 2e 00           lcall 0x2e48
000055ab: b2 a2                 mov b32 $r2 $r10
000055ad: b3 ad 00 57 02        bra b32 $r10 0x0 ne 0x5804
000055b2: 34 20 36              ld b8 $r2 D[$sp+0x36]
000055b5: 4f 00 10              mov $r15 0x1000
000055b8: b0 f1 00              st b32 D[$sp] $r15
000055bb: b4 e0 10              ld b32 $r14 D[$sp+0x40]
000055be: b4 f0 11              ld b32 $r15 D[$sp+0x44]
000055c1: 30 26 00              cmp b8 $r2 0x0
000055c4: f0 9c 0b              xbit $r9 $flags z
000055c7: b0 91 01              st b32 D[$sp+0x4] $r9
000055ca: 89 10 03 00           mov $r9 0x310
000055ce: bc 0e c0              add b32 $r12 $r0 $r14
000055d1: bc 1f d1              adc b32 $r13 $r1 $r15
000055d4: 83 20 03 00           mov $r3 0x320
000055d8: b0 91 03              st b32 D[$sp+0xc] $r9
000055db: b0 31 02              st b32 D[$sp+0x8] $r3
000055de: b4 a0 23              ld b32 $r10 D[$sp+0x8c]
000055e1: b4 b0 24              ld b32 $r11 D[$sp+0x90]
000055e4: 8e 00 06 00           mov $r14 0x600
000055e8: 7e 05 1e 00           lcall 0x1e05
000055ec: b2 a2                 mov b32 $r2 $r10
000055ee: b3 ad 00 16 02        bra b32 $r10 0x0 ne 0x5804
000055f3: b8 00 00 10 00        add b32 $r0 $r0 0x1000
000055f8: 91 11 00              adc b32 $r1 $r1 0x0
000055fb: a6 75                 cmp b32 $r7 $r5
000055fd: f5 0c 0e 00           bra a 0x560b
00005601: f5 1b 03 01           bra ne 0x5704
00005605: a6 64                 cmp b32 $r6 $r4
00005607: f5 0d fd 00           bra be 0x5704
0000560b: b4 f0 16            B ld b32 $r15 D[$sp+0x58]
0000560e: b3 f0 00 4d           bra b32 $r15 0x0 e 0x565b
00005612: bf f9                 ld b32 $r9 D[$r15]
00005614: b0 56 00              cmp b32 $r5 0x0
00005617: f4 0c 0b              bra a 0x5622
0000561a: f4 1b 0e              bra ne 0x5628
0000561d: a6 49                 cmp b32 $r4 $r9
0000561f: f4 0d 09              bra be 0x5628
00005622: 02 01               B mov $r2 0x1
00005624: 3e 04 58 00           lbra 0x5804
00005628: bc 94 e2            B sub b32 $r14 $r9 $r4
0000562b: b3 e4 00 36           bra b32 $r14 0x0 ne 0x5661
0000562f: b4 20 16              ld b32 $r2 D[$sp+0x58]
00005632: b4 30 17              ld b32 $r3 D[$sp+0x5c]
00005635: 98 2e 01              ld b32 $r14 D[$r2+0x4]
00005638: bd f4                 clear b32 $r15
0000563a: bc 4e 40              add b32 $r4 $r4 $r14
0000563d: bc 5f 51              adc b32 $r5 $r5 $r15
00005640: a6 23                 cmp b32 $r2 $r3
00005642: f4 1b 0c              bra ne 0x564e
00005645: bd 94                 clear b32 $r9
00005647: b0 91 16              st b32 D[$sp+0x58] $r9
0000564a: 3e 04 57 00           lbra 0x5704
0000564e: b4 a0 16            B ld b32 $r10 D[$sp+0x58]
00005651: 90 aa 08              add b32 $r10 $r10 0x8
00005654: b0 a1 16              st b32 D[$sp+0x58] $r10
00005657: 3e 04 57 00           lbra 0x5704
0000565b: b4 e0 1c            B ld b32 $r14 D[$sp+0x70]
0000565e: bb e4 02              sub b32 $r14 $r4
00005661: b2 e3               B mov b32 $r3 $r14
00005663: 8b 00 00 10           mov $r11 0x100000
00005667: a6 eb                 cmp b32 $r14 $r11
00005669: f4 0d 05              bra be 0x566e
0000566c: b2 b3                 mov b32 $r3 $r11
0000566e: 34 c0 36            B ld b8 $r12 D[$sp+0x36]
00005671: 33 c0 00 1d           bra b8 $r12 0x0 e 0x568e
00005675: 92 3e 00              sub b32 $r14 $r3 0x0
00005678: bd f4                 clear b32 $r15
0000567a: bc e4 e0              add b32 $r14 $r14 $r4
0000567d: bc f5 f1              adc b32 $r15 $r15 $r5
00005680: a6 f1                 cmp b32 $r15 $r1
00005682: f5 0c 82 00           bra a 0x5704
00005686: f4 1b 08              bra ne 0x568e
00005689: a6 e0                 cmp b32 $r14 $r0
0000568b: f4 0c 79              bra a 0x5704
0000568e: b4 90 2b            B ld b32 $r9 D[$sp+0xac]
00005691: b3 90 00 39           bra b32 $r9 0x0 e 0x56ca
00005695: a6 71                 cmp b32 $r7 $r1
00005697: f4 0c 0b              bra a 0x56a2
0000569a: f4 1b 13              bra ne 0x56ad
0000569d: a6 60                 cmp b32 $r6 $r0
0000569f: f4 0d 0e              bra be 0x56ad
000056a2: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
000056a5: 7e 47 5c 00           lcall 0x5c47
000056a9: 33 a0 00 5b           bra b8 $r10 0x0 e 0x5704
000056ad: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
000056b0: fe 4b 01              mov $r11 $sp
000056b3: fe 4c 01              mov $r12 $sp
000056b6: 90 bb 94              add b32 $r11 $r11 0x94
000056b9: 90 cc a4              add b32 $r12 $r12 0xa4
000056bc: 7e 7e 5b 00           lcall 0x5b7e
000056c0: b2 a2                 mov b32 $r2 $r10
000056c2: b3 ad 00 42 01        bra b32 $r10 0x0 ne 0x5804
000056c7: 30 a1 a5              st b8 D[$sp+0xa5] $r10
000056ca: b4 a0 10            B ld b32 $r10 D[$sp+0x40]
000056cd: b4 b0 11              ld b32 $r11 D[$sp+0x44]
000056d0: bc 4a e0              add b32 $r14 $r4 $r10
000056d3: bc 5b f1              adc b32 $r15 $r5 $r11
000056d6: b4 a0 14              ld b32 $r10 D[$sp+0x50]
000056d9: b0 31 2b              st b32 D[$sp+0xac] $r3
000056dc: b0 f1 2d              st b32 D[$sp+0xb4] $r15
000056df: b0 e1 2c              st b32 D[$sp+0xb0] $r14
000056e2: fe 4b 01              mov $r11 $sp
000056e5: fe 4c 01              mov $r12 $sp
000056e8: 90 bb 94              add b32 $r11 $r11 0x94
000056eb: 90 cc a4              add b32 $r12 $r12 0xa4
000056ee: 7e 88 5e 00           lcall 0x5e88
000056f2: b2 a2                 mov b32 $r2 $r10
000056f4: b3 ad 00 10 01        bra b32 $r10 0x0 ne 0x5804
000056f9: 92 3e 00              sub b32 $r14 $r3 0x0
000056fc: bd f4                 clear b32 $r15
000056fe: bc 4e 40              add b32 $r4 $r4 $r14
00005701: bc 5f 51              adc b32 $r5 $r5 $r15
00005704: a6 71               B cmp b32 $r7 $r1
00005706: f5 0c 3b fe           bra a 0x5541
0000570a: f4 1b 09              bra ne 0x5713
0000570d: a6 60                 cmp b32 $r6 $r0
0000570f: f5 0c 32 fe           bra a 0x5541
00005713: a6 75               B cmp b32 $r7 $r5
00005715: f5 0c f6 fe           bra a 0x560b
00005719: f4 1b 09              bra ne 0x5722
0000571c: a6 64                 cmp b32 $r6 $r4
0000571e: f5 0c ed fe           bra a 0x560b
00005722: fe 40 01            B mov $r0 $sp
00005725: 90 00 a4              add b32 $r0 $r0 0xa4
00005728: 98 09 02              ld b32 $r9 D[$r0+0x8]
0000572b: b3 90 00 1d           bra b32 $r9 0x0 e 0x5748
0000572f: b4 a0 14              ld b32 $r10 D[$sp+0x50]
00005732: fe 4b 01              mov $r11 $sp
00005735: b2 0c                 mov b32 $r12 $r0
00005737: 90 bb 94              add b32 $r11 $r11 0x94
0000573a: 7e 7e 5b 00           lcall 0x5b7e
0000573e: b2 a2                 mov b32 $r2 $r10
00005740: b3 ad 00 c4 00        bra b32 $r10 0x0 ne 0x5804
00005745: b5 0a 02              st b32 D[$r0+0x8] $r10
00005748: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
0000574b: fe 4b 01              mov $r11 $sp
0000574e: 8c 00 16 00           mov $r12 0x1600
00005752: 90 bb 94              add b32 $r11 $r11 0x94
00005755: 0d 01                 mov $r13 0x1
00005757: 7e 7d 5c 00           lcall 0x5c7d
0000575b: b2 a2                 mov b32 $r2 $r10
0000575d: b3 ad 00 a7 00        bra b32 $r10 0x0 ne 0x5804
00005762: 34 b0 36              ld b8 $r11 D[$sp+0x36]
00005765: 33 b0 00 1b           bra b8 $r11 0x0 e 0x5780
00005769: 8a 00 16 00           mov $r10 0x1600
0000576d: 8b 80 05 00           mov $r11 0x580
00005771: 0c 20                 mov $r12 0x20
00005773: 7e 9c 77 00           lcall 0x779c
00005777: 33 ad 00 8a 00        bra b8 $r10 0x0 ne 0x5801
0000577c: 3e 04 58 00           lbra 0x5804
00005780: 8b 00 16 00         B mov $r11 0x1600
00005784: 0c 20                 mov $r12 0x20
00005786: 8a 80 05 00           mov $r10 0x580
0000578a: 7e 7a 23 00           lcall 0x237a
0000578e: bd b4                 clear b32 $r11
00005790: 0c 58                 mov $r12 0x58
00005792: 8a a8 05 00           mov $r10 0x5a8
00005796: 7e 41 23 00           lcall 0x2341
0000579a: 3e 04 58 00           lbra 0x5804
0000579e: 34 c0 57            B ld b8 $r12 D[$sp+0x57]
000057a1: 33 c0 00 14           bra b8 $r12 0x0 e 0x57b5
000057a5: fe 4a 01              mov $r10 $sp
000057a8: 90 aa 9c              add b32 $r10 $r10 0x9c
000057ab: 7e 96 58 00           lcall 0x5896
000057af: b3 24 00 06           bra b32 $r2 0x0 ne 0x57b5
000057b3: b2 a2                 mov b32 $r2 $r10
000057b5: bd b4               B clear b32 $r11
000057b7: 4c 00 10              mov $r12 0x1000
000057ba: 8a 00 06 00           mov $r10 0x600
000057be: 7e 41 23 00           lcall 0x2341
000057c2: bd b4                 clear b32 $r11
000057c4: 0c 40                 mov $r12 0x40
000057c6: 8a 00 16 00           mov $r10 0x1600
000057ca: 7e 41 23 00           lcall 0x2341
000057ce: bd b4                 clear b32 $r11
000057d0: 4c 0c 04              mov $r12 0x40c
000057d3: 8a 00 59 00           mov $r10 0x5900
000057d7: 7e 41 23 00           lcall 0x2341
000057db: 3e e7 57 00           lbra 0x57e7
000057df: 02 01               B mov $r2 0x1
000057e1: 3e e7 57 00           lbra 0x57e7
000057e5: 02 2d               B mov $r2 0x2d
000057e7: fe 49 01            B mov $r9 $sp
000057ea: 90 99 b8              add b32 $r9 $r9 0xb8
000057ed: bf 9f                 ld b32 $r15 D[$r9]
000057ef: 89 50 5f 00           mov $r9 0x5f50
000057f3: bf 99                 ld b32 $r9 D[$r9]
000057f5: b2 2a                 mov b32 $r10 $r2
000057f7: a6 f9                 cmp b32 $r15 $r9
000057f9: f5 0b 96 00           bra e 0x588f
000057fd: 3e 8b 58 00           lbra 0x588b
00005801: 42 a5 00            B mov $r2 0xa5
00005804: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
00005807: 34 b0 4b              ld b8 $r11 D[$sp+0x4b]
0000580a: 7e c7 62 00           lcall 0x62c7
0000580e: b3 24 00 90           bra b32 $r2 0x0 ne 0x579e
00005812: b2 a2                 mov b32 $r2 $r10
00005814: 3e 9e 57 00           lbra 0x579e
00005818: 09 04               B mov $r9 0x4
0000581a: 8a 00 59 00           mov $r10 0x5900
0000581e: 30 91 00              st b8 D[$sp] $r9
00005821: 4b 0c 04              mov $r11 0x40c
00005824: 8c 60 05 00           mov $r12 0x560
00005828: 0d 20                 mov $r13 0x20
0000582a: 0e 01                 mov $r14 0x1
0000582c: 3e 7c 58 00           lbra 0x587c
00005830: 8e 00 59 00         B mov $r14 0x5900
00005834: bf ef                 ld b32 $r15 D[$r14]
00005836: d9 45 45 52 46        mov $r9 0x46524545
0000583b: a6 f9                 cmp b32 $r15 $r9
0000583d: f5 1b fc fb           bra ne 0x5439
00005841: 98 ef 01              ld b32 $r15 D[$r14+0x4]
00005844: d9 50 41 45 48        mov $r9 0x48454150
00005849: a6 f9                 cmp b32 $r15 $r9
0000584b: f5 1b ee fb           bra ne 0x5439
0000584f: 3e d3 53 00           lbra 0x53d3
00005853: 42 9e 00            B mov $r2 0x9e
00005856: 3e e7 57 00           lbra 0x57e7
0000585a: bd 84               B clear b32 $r8
0000585c: 3d 04                 clear b8 $r0
0000585e: b0 81 16              st b32 D[$sp+0x58] $r8
00005861: b0 81 17              st b32 D[$sp+0x5c] $r8
00005864: 3e 66 54 00           lbra 0x5466
00005868: 09 05               B mov $r9 0x5
0000586a: 8a 00 59 00           mov $r10 0x5900
0000586e: 30 91 00              st b8 D[$sp] $r9
00005871: 4b 0c 04              mov $r11 0x40c
00005874: 8c 60 05 00           mov $r12 0x560
00005878: 0d 20                 mov $r13 0x20
0000587a: 3d e4                 clear b8 $r14
0000587c: 7e 65 4f 00         B lcall 0x4f65
00005880: b2 a2                 mov b32 $r2 $r10
00005882: b3 a9 00 c7 fb        bra b32 $r10 0x0 e 0x5449
00005887: 3e e7 57 00           lbra 0x57e7
0000588b: 7e 4b 76 00         B lcall 0x764b
0000588f: f4 30 10            B add $sp 0x10
00005892: fb 83 88 00           mpopaddret $r8 0x88

00005896: f4 30 fc           C  add $sp -0x4
00005899: 8f 50 5f 00           mov $r15 0x5f50
0000589d: f9 12                 mpush $r1
0000589f: bf ff                 ld b32 $r15 D[$r15]
000058a1: f4 30 f0              add $sp -0x10
000058a4: fe 49 01              mov $r9 $sp
000058a7: 90 99 18              add b32 $r9 $r9 0x18
000058aa: a0 9f                 st b32 D[$r9] $r15
000058ac: b2 a1                 mov b32 $r1 $r10
000058ae: 00 01                 mov $r0 0x1
000058b0: b3 a0 00 3d           bra b32 $r10 0x0 e 0x58ed
000058b4: bd 94                 clear b32 $r9
000058b6: 8a 60 03 00           mov $r10 0x360
000058ba: b0 91 03              st b32 D[$sp+0xc] $r9
000058bd: b0 91 00              st b32 D[$sp] $r9
000058c0: b0 91 01              st b32 D[$sp+0x4] $r9
000058c3: b0 91 02              st b32 D[$sp+0x8] $r9
000058c6: 0b 03                 mov $r11 0x3
000058c8: 3d c4                 clear b8 $r12
000058ca: bd d4                 clear b32 $r13
000058cc: bd e4                 clear b32 $r14
000058ce: 7e 07 3f 00           lcall 0x3f07
000058d2: b2 a0                 mov b32 $r0 $r10
000058d4: b3 a4 00 19           bra b32 $r10 0x0 ne 0x58ed
000058d8: 98 1b 01              ld b32 $r11 D[$r1+0x4]
000058db: 8a 28 b1 10           mov $r10 0x10b128
000058df: 7e 6f 25 00           lcall 0x256f
000058e3: bf 1b                 ld b32 $r11 D[$r1]
000058e5: 8a c4 a3 10           mov $r10 0x10a3c4
000058e9: 7e 6f 25 00           lcall 0x256f
000058ed: fe 49 01            B mov $r9 $sp
000058f0: 90 99 18              add b32 $r9 $r9 0x18
000058f3: bf 9f                 ld b32 $r15 D[$r9]
000058f5: 89 50 5f 00           mov $r9 0x5f50
000058f9: bf 99                 ld b32 $r9 D[$r9]
000058fb: b2 0a                 mov b32 $r10 $r0
000058fd: a6 f9                 cmp b32 $r15 $r9
000058ff: f4 0b 07              bra e 0x5906
00005902: 7e 4b 76 00           lcall 0x764b
00005906: f4 30 10            B add $sp 0x10
00005909: fb 15 04              mpopaddret $r1 0x4

0000590c: f4 30 fc           C  add $sp -0x4
0000590f: 8f 50 5f 00           mov $r15 0x5f50
00005913: f9 62                 mpush $r6
00005915: bf ff                 ld b32 $r15 D[$r15]
00005917: f4 30 f0              add $sp -0x10
0000591a: fe 49 01              mov $r9 $sp
0000591d: 90 99 2c              add b32 $r9 $r9 0x2c
00005920: a0 9f                 st b32 D[$r9] $r15
00005922: b2 a4                 mov b32 $r4 $r10
00005924: b2 b5                 mov b32 $r5 $r11
00005926: b2 c2                 mov b32 $r2 $r12
00005928: b2 d3                 mov b32 $r3 $r13
0000592a: b2 e6                 mov b32 $r6 $r14
0000592c: b4 10 0d              ld b32 $r1 D[$sp+0x34]
0000592f: b3 e9 00 b8 00        bra b32 $r14 0x0 e 0x59e7
00005934: b3 19 00 b3 00        bra b32 $r1 0x0 e 0x59e7
00005939: 7e 78 7d 00           lcall 0x7d78
0000593d: b2 a0                 mov b32 $r0 $r10
0000593f: b3 ad 00 aa 00        bra b32 $r10 0x0 ne 0x59e9
00005944: 8a c4 a3 10           mov $r10 0x10a3c4
00005948: b2 1b                 mov b32 $r11 $r1
0000594a: 7e 2b 71 00           lcall 0x712b
0000594e: b2 a0                 mov b32 $r0 $r10
00005950: b3 ad 00 99 00        bra b32 $r10 0x0 ne 0x59e9
00005955: 8a 88 a2 10           mov $r10 0x10a288
00005959: 7e 5b 26 00           lcall 0x265b
0000595d: f1 a4 10 02           and $r10 0x210
00005961: b3 af 00 02 a1 00     bra b32 $r10 0x200 ne 0x5a02
00005967: 8a 8c a2 10           mov $r10 0x10a28c
0000596b: 7e 5b 26 00           lcall 0x265b
0000596f: f1 a4 10 02           and $r10 0x210
00005973: b3 af 00 02 8f 00     bra b32 $r10 0x200 ne 0x5a02
00005979: 7e 78 7d 00           lcall 0x7d78
0000597d: b2 a0                 mov b32 $r0 $r10
0000597f: b3 a4 00 5a           bra b32 $r10 0x0 ne 0x59d9
00005983: 8a 28 b1 10           mov $r10 0x10b128
00005987: 90 1b 04              add b32 $r11 $r1 0x4
0000598a: 7e 2b 71 00           lcall 0x712b
0000598e: b2 a0                 mov b32 $r0 $r10
00005990: b3 a4 00 49           bra b32 $r10 0x0 ne 0x59d9
00005994: b0 a1 00              st b32 D[$sp] $r10
00005997: b0 a1 01              st b32 D[$sp+0x4] $r10
0000599a: b2 6d                 mov b32 $r13 $r6
0000599c: 8a 60 03 00           mov $r10 0x360
000059a0: bd b4                 clear b32 $r11
000059a2: bd c4                 clear b32 $r12
000059a4: bd e4                 clear b32 $r14
000059a6: 7e 20 1f 00           lcall 0x1f20
000059aa: 09 08                 mov $r9 0x8
000059ac: b0 01 03              st b32 D[$sp+0xc] $r0
000059af: b0 31 01              st b32 D[$sp+0x4] $r3
000059b2: b0 21 00              st b32 D[$sp] $r2
000059b5: b2 5e                 mov b32 $r14 $r5
000059b7: b2 4d                 mov b32 $r13 $r4
000059b9: b0 91 02              st b32 D[$sp+0x8] $r9
000059bc: 8a 60 03 00           mov $r10 0x360
000059c0: 0b 03                 mov $r11 0x3
000059c2: 0c 01                 mov $r12 0x1
000059c4: 7e 07 3f 00           lcall 0x3f07
000059c8: b2 a0                 mov b32 $r0 $r10
000059ca: b3 a0 00 1f           bra b32 $r10 0x0 e 0x59e9
000059ce: 98 1b 01              ld b32 $r11 D[$r1+0x4]
000059d1: 8a 28 b1 10           mov $r10 0x10b128
000059d5: 7e 6f 25 00           lcall 0x256f
000059d9: bf 1b               B ld b32 $r11 D[$r1]
000059db: 8a c4 a3 10           mov $r10 0x10a3c4
000059df: 7e 6f 25 00           lcall 0x256f
000059e3: 3e e9 59 00           lbra 0x59e9
000059e7: 00 01               B mov $r0 0x1
000059e9: fe 49 01            B mov $r9 $sp
000059ec: 90 99 2c              add b32 $r9 $r9 0x2c
000059ef: bf 9f                 ld b32 $r15 D[$r9]
000059f1: 89 50 5f 00           mov $r9 0x5f50
000059f5: bf 99                 ld b32 $r9 D[$r9]
000059f7: b2 0a                 mov b32 $r10 $r0
000059f9: a6 f9                 cmp b32 $r15 $r9
000059fb: f4 0b 12              bra e 0x5a0d
000059fe: 3e 09 5a 00           lbra 0x5a09
00005a02: 40 9f 00            B mov $r0 0x9f
00005a05: 3e d9 59 00           lbra 0x59d9
00005a09: 7e 4b 76 00         B lcall 0x764b
00005a0d: f4 30 10            B add $sp 0x10
00005a10: fb 65 04              mpopaddret $r6 0x4

00005a13: 8f 50 5f 00        C  mov $r15 0x5f50
00005a17: bf ff                 ld b32 $r15 D[$r15]
00005a19: f4 30 fc              add $sp -0x4
00005a1c: fe 49 01              mov $r9 $sp
00005a1f: 0e 5d                 mov $r14 0x5d
00005a21: a0 9f                 st b32 D[$r9] $r15
00005a23: b0 a6 06              cmp b32 $r10 0x6
00005a26: f4 0c 25              bra a 0x5a4b
00005a29: b3 a4 00 0a           bra b32 $r10 0x0 ne 0x5a33
00005a2d: 20 ba                 st b8 D[$r11] $r10
00005a2f: 3e 49 5a 00           lbra 0x5a49
00005a33: 09 04               B mov $r9 0x4
00005a35: b3 a0 01 12           bra b32 $r10 0x1 e 0x5a47
00005a39: 09 05                 mov $r9 0x5
00005a3b: b3 a0 02 0c           bra b32 $r10 0x2 e 0x5a47
00005a3f: 09 06                 mov $r9 0x6
00005a41: b3 a0 03 06           bra b32 $r10 0x3 e 0x5a47
00005a45: 09 07                 mov $r9 0x7
00005a47: 20 b9               B st b8 D[$r11] $r9
00005a49: bd e4               B clear b32 $r14
00005a4b: fe 49 01            B mov $r9 $sp
00005a4e: bf 9f                 ld b32 $r15 D[$r9]
00005a50: 89 50 5f 00           mov $r9 0x5f50
00005a54: bf 99                 ld b32 $r9 D[$r9]
00005a56: b2 ea                 mov b32 $r10 $r14
00005a58: a6 f9                 cmp b32 $r15 $r9
00005a5a: f4 0b 07              bra e 0x5a61
00005a5d: 7e 4b 76 00           lcall 0x764b
00005a61: f4 30 04            B add $sp 0x4
00005a64: f8 00                 ret

00005a66: 8f 50 5f 00        C  mov $r15 0x5f50
00005a6a: bf ff                 ld b32 $r15 D[$r15]
00005a6c: f4 30 fc              add $sp -0x4
00005a6f: fe 49 01              mov $r9 $sp
00005a72: a0 9f                 st b32 D[$r9] $r15
00005a74: b3 b0 00 3c           bra b32 $r11 0x0 e 0x5ab0
00005a78: b3 a4 00 0c           bra b32 $r10 0x0 ne 0x5a84
00005a7c: 09 14                 mov $r9 0x14
00005a7e: a0 b9                 st b32 D[$r11] $r9
00005a80: 3e b2 5a 00           lbra 0x5ab2
00005a84: b3 a0 01 22         B bra b32 $r10 0x1 e 0x5aa6
00005a88: b3 a4 02 0e           bra b32 $r10 0x2 ne 0x5a96
00005a8c: 09 20               B mov $r9 0x20
00005a8e: a0 b9               B st b32 D[$r11] $r9
00005a90: bd a4                 clear b32 $r10
00005a92: 3e b2 5a 00           lbra 0x5ab2
00005a96: 09 30               B mov $r9 0x30
00005a98: b3 a0 03 f6           bra b32 $r10 0x3 e 0x5a8e
00005a9c: 09 40                 mov $r9 0x40
00005a9e: b3 a0 04 f0           bra b32 $r10 0x4 e 0x5a8e
00005aa2: b3 a4 05 0a           bra b32 $r10 0x5 ne 0x5aac
00005aa6: 09 1c               B mov $r9 0x1c
00005aa8: 3e 8e 5a 00           lbra 0x5a8e
00005aac: b3 a0 06 e0         B bra b32 $r10 0x6 e 0x5a8c
00005ab0: 0a 5d               B mov $r10 0x5d
00005ab2: fe 49 01            B mov $r9 $sp
00005ab5: bf 9f                 ld b32 $r15 D[$r9]
00005ab7: 89 50 5f 00           mov $r9 0x5f50
00005abb: bf 99                 ld b32 $r9 D[$r9]
00005abd: a6 f9                 cmp b32 $r15 $r9
00005abf: f4 0b 07              bra e 0x5ac6
00005ac2: 7e 4b 76 00           lcall 0x764b
00005ac6: f4 30 04            B add $sp 0x4
00005ac9: f8 00                 ret

00005acb: 8f 50 5f 00        C  mov $r15 0x5f50
00005acf: bf ff                 ld b32 $r15 D[$r15]
00005ad1: f4 30 fc              add $sp -0x4
00005ad4: fe 49 01              mov $r9 $sp
00005ad7: a0 9f                 st b32 D[$r9] $r15
00005ad9: b2 a9                 mov b32 $r9 $r10
00005adb: b0 a6 02              cmp b32 $r10 0x2
00005ade: f4 0d 0f              bra be 0x5aed
00005ae1: 0a 5d                 mov $r10 0x5d
00005ae3: b0 96 06              cmp b32 $r9 0x6
00005ae6: f4 0c 14              bra a 0x5afa
00005ae9: 3e f3 5a 00           lbra 0x5af3
00005aed: 09 40               B mov $r9 0x40
00005aef: 3e f6 5a 00           lbra 0x5af6
00005af3: 49 80 00            B mov $r9 0x80
00005af6: a0 b9               B st b32 D[$r11] $r9
00005af8: bd a4                 clear b32 $r10
00005afa: fe 49 01            B mov $r9 $sp
00005afd: bf 9f                 ld b32 $r15 D[$r9]
00005aff: 89 50 5f 00           mov $r9 0x5f50
00005b03: bf 99                 ld b32 $r9 D[$r9]
00005b05: a6 f9                 cmp b32 $r15 $r9
00005b07: f4 0b 07              bra e 0x5b0e
00005b0a: 7e 4b 76 00           lcall 0x764b
00005b0e: f4 30 04            B add $sp 0x4
00005b11: f8 00                 ret

00005b13: f4 30 fc           C  add $sp -0x4
00005b16: 8f 50 5f 00           mov $r15 0x5f50
00005b1a: f9 32                 mpush $r3
00005b1c: bf ff                 ld b32 $r15 D[$r15]
00005b1e: fe 49 01              mov $r9 $sp
00005b21: 90 99 10              add b32 $r9 $r9 0x10
00005b24: b2 b3                 mov b32 $r3 $r11
00005b26: b2 a1                 mov b32 $r1 $r10
00005b28: a0 9f                 st b32 D[$r9] $r15
00005b2a: 0b 2c                 mov $r11 0x2c
00005b2c: 7e 26 27 00           lcall 0x2726
00005b30: b2 a2                 mov b32 $r2 $r10
00005b32: b2 1a               B mov b32 $r10 $r1
00005b34: 4b 80 10              mov $r11 0x1080
00005b37: 7e 26 27 00           lcall 0x2726
00005b3b: c4 a0 07              and $r0 $r10 0x7
00005b3e: b3 04 07 0a           bra b32 $r0 0x7 ne 0x5b48
00005b42: 0a 5c                 mov $r10 0x5c
00005b44: 3e 64 5b 00           lbra 0x5b64
00005b48: b2 1a               B mov b32 $r10 $r1
00005b4a: 0b 2c                 mov $r11 0x2c
00005b4c: 7e 26 27 00           lcall 0x2726
00005b50: bb a2 02              sub b32 $r10 $r2
00005b53: a6 a3                 cmp b32 $r10 $r3
00005b55: f4 0d 09              bra be 0x5b5e
00005b58: 0a 60                 mov $r10 0x60
00005b5a: 3e 64 5b 00           lbra 0x5b64
00005b5e: b3 00 01 d4         B bra b32 $r0 0x1 e 0x5b32
00005b62: bd a4                 clear b32 $r10
00005b64: fe 49 01            B mov $r9 $sp
00005b67: 90 99 10              add b32 $r9 $r9 0x10
00005b6a: bf 9f                 ld b32 $r15 D[$r9]
00005b6c: 89 50 5f 00           mov $r9 0x5f50
00005b70: bf 99                 ld b32 $r9 D[$r9]
00005b72: a6 f9                 cmp b32 $r15 $r9
00005b74: f4 0b 07              bra e 0x5b7b
00005b77: 7e 4b 76 00           lcall 0x764b
00005b7b: fb 35 04            B mpopaddret $r3 0x4

00005b7e: f4 30 fc           C  add $sp -0x4
00005b81: 8f 50 5f 00           mov $r15 0x5f50
00005b85: f9 32                 mpush $r3
00005b87: bf ff                 ld b32 $r15 D[$r15]
00005b89: fe 49 01              mov $r9 $sp
00005b8c: 90 99 10              add b32 $r9 $r9 0x10
00005b8f: b2 b1                 mov b32 $r1 $r11
00005b91: b2 c0                 mov b32 $r0 $r12
00005b93: b2 a2                 mov b32 $r2 $r10
00005b95: a0 9f                 st b32 D[$r9] $r15
00005b97: db 00 84 d7 17        mov $r11 0x17d78400
00005b9c: 7e 13 5b 00           lcall 0x5b13
00005ba0: b2 a3                 mov b32 $r3 $r10
00005ba2: b3 ad 00 89 00        bra b32 $r10 0x0 ne 0x5c2b
00005ba7: b2 2a                 mov b32 $r10 $r2
00005ba9: 4b 30 11              mov $r11 0x1130
00005bac: 7e 26 27 00           lcall 0x2726
00005bb0: b3 a0 00 0a           bra b32 $r10 0x0 e 0x5bba
00005bb4: 03 5c                 mov $r3 0x5c
00005bb6: 3e 2b 5c 00           lbra 0x5c2b
00005bba: 18 0c 08            B ld b8 $r12 D[$r0+0x8]
00005bbd: 18 09 09              ld b8 $r9 D[$r0+0x9]
00005bc0: 18 0b 0b              ld b8 $r11 D[$r0+0xb]
00005bc3: 18 0f 0a              ld b8 $r15 D[$r0+0xa]
00005bc6: 18 1a 04              ld b8 $r10 D[$r1+0x4]
00005bc9: 18 1e 05              ld b8 $r14 D[$r1+0x5]
00005bcc: 18 1d 06              ld b8 $r13 D[$r1+0x6]
00005bcf: 18 10 07              ld b8 $r0 D[$r1+0x7]
00005bd2: f0 c4 ff              and $r12 0xff
00005bd5: f0 94 ff              and $r9 0xff
00005bd8: b6 94 08              shl b32 $r9 0x8
00005bdb: fd 9c 05              or $r9 $r12
00005bde: f0 f4 ff              and $r15 0xff
00005be1: b6 b4 18              shl b32 $r11 0x18
00005be4: b6 f4 10              shl b32 $r15 0x10
00005be7: f0 a4 ff              and $r10 0xff
00005bea: fd f9 05              or $r15 $r9
00005bed: f0 e4 ff              and $r14 0xff
00005bf0: f0 d4 ff              and $r13 0xff
00005bf3: b6 e4 08              shl b32 $r14 0x8
00005bf6: b6 d4 10              shl b32 $r13 0x10
00005bf9: fd ea 05              or $r14 $r10
00005bfc: b6 04 18              shl b32 $r0 0x18
00005bff: fd de 05              or $r13 $r14
00005c02: ff bf 95              or $r9 $r11 $r15
00005c05: fd 0d 05              or $r0 $r13
00005c08: a6 90                 cmp b32 $r9 $r0
00005c0a: f4 0d 09              bra be 0x5c13
00005c0d: 03 01                 mov $r3 0x1
00005c0f: 3e 2b 5c 00           lbra 0x5c2b
00005c13: bc 09 92            B sub b32 $r9 $r0 $r9
00005c16: 95 9f 18              shr b32 $r15 $r9 0x18
00005c19: 35 19 04              st b8 D[$r1+0x4] $r9
00005c1c: 35 1f 07              st b8 D[$r1+0x7] $r15
00005c1f: c7 9f e8              extr $r15 $r9 0x8:0xf
00005c22: c7 99 f0              extr $r9 $r9 0x10:0x17
00005c25: 35 1f 05              st b8 D[$r1+0x5] $r15
00005c28: 35 19 06              st b8 D[$r1+0x6] $r9
00005c2b: fe 49 01            B mov $r9 $sp
00005c2e: 90 99 10              add b32 $r9 $r9 0x10
00005c31: bf 9f                 ld b32 $r15 D[$r9]
00005c33: 89 50 5f 00           mov $r9 0x5f50
00005c37: bf 99                 ld b32 $r9 D[$r9]
00005c39: b2 3a                 mov b32 $r10 $r3
00005c3b: a6 f9                 cmp b32 $r15 $r9
00005c3d: f4 0b 07              bra e 0x5c44
00005c40: 7e 4b 76 00           lcall 0x764b
00005c44: fb 35 04            B mpopaddret $r3 0x4

00005c47: f4 30 fc           C  add $sp -0x4
00005c4a: f9 12                 mpush $r1
00005c4c: 81 50 5f 00           mov $r1 0x5f50
00005c50: bf 19                 ld b32 $r9 D[$r1]
00005c52: fe 40 01              mov $r0 $sp
00005c55: 4b 80 10              mov $r11 0x1080
00005c58: 90 00 08              add b32 $r0 $r0 0x8
00005c5b: a0 09                 st b32 D[$r0] $r9
00005c5d: 7e 26 27 00           lcall 0x2726
00005c61: bf 0f                 ld b32 $r15 D[$r0]
00005c63: bf 19                 ld b32 $r9 D[$r1]
00005c65: f0 a4 07              and $r10 0x7
00005c68: b0 a6 01              cmp b32 $r10 0x1
00005c6b: f0 ac 0b              xbit $r10 $flags z
00005c6e: f0 a6 01              xor $r10 0x1
00005c71: a6 f9                 cmp b32 $r15 $r9
00005c73: f4 0b 07              bra e 0x5c7a
00005c76: 7e 4b 76 00           lcall 0x764b
00005c7a: fb 15 04            B mpopaddret $r1 0x4

00005c7d: f4 30 e4           C  add $sp -0x1c
00005c80: 8f 50 5f 00           mov $r15 0x5f50
00005c84: f9 82                 mpush $r8
00005c86: bf ff                 ld b32 $r15 D[$r15]
00005c88: fe 49 01              mov $r9 $sp
00005c8b: 90 99 3c              add b32 $r9 $r9 0x3c
00005c8e: a0 9f                 st b32 D[$r9] $r15
00005c90: b0 a1 0b              st b32 D[$sp+0x2c] $r10
00005c93: 30 d1 2b              st b8 D[$sp+0x2b] $r13
00005c96: b3 b9 00 9d 01        bra b32 $r11 0x0 e 0x5e33
00005c9b: b3 c9 00 98 01        bra b32 $r12 0x0 e 0x5e33
00005ca0: 18 bd 03              ld b8 $r13 D[$r11+0x3]
00005ca3: 3f be                 ld b8 $r14 D[$r11]
00005ca5: 18 b9 01              ld b8 $r9 D[$r11+0x1]
00005ca8: 18 bf 02              ld b8 $r15 D[$r11+0x2]
00005cab: b6 d4 18              shl b32 $r13 0x18
00005cae: f0 e4 ff              and $r14 0xff
00005cb1: f0 94 ff              and $r9 0xff
00005cb4: f0 f4 ff              and $r15 0xff
00005cb7: b6 94 08              shl b32 $r9 0x8
00005cba: b6 f4 10              shl b32 $r15 0x10
00005cbd: fd 9e 05              or $r9 $r14
00005cc0: 03 05                 mov $r3 0x5
00005cc2: fd f9 05              or $r15 $r9
00005cc5: ff df b5              or $r11 $r13 $r15
00005cc8: f4 0b 34              bra e 0x5cfc
00005ccb: 03 07                 mov $r3 0x7
00005ccd: b3 b0 01 2f           bra b32 $r11 0x1 e 0x5cfc
00005cd1: 03 08                 mov $r3 0x8
00005cd3: b3 b0 02 29           bra b32 $r11 0x2 e 0x5cfc
00005cd7: 09 0c                 mov $r9 0xc
00005cd9: b3 b9 03 81 01        bra b32 $r11 0x3 e 0x5e5a
00005cde: 09 10                 mov $r9 0x10
00005ce0: b3 b9 04 7a 01        bra b32 $r11 0x4 e 0x5e5a
00005ce5: b3 b4 05 0c           bra b32 $r11 0x5 ne 0x5cf1
00005ce9: 09 07                 mov $r9 0x7
00005ceb: 02 01                 mov $r2 0x1
00005ced: 3e 5c 5e 00           lbra 0x5e5c
00005cf1: 0a 5d               B mov $r10 0x5d
00005cf3: b3 bd 06 4e 01        bra b32 $r11 0x6 ne 0x5e41
00005cf8: 3e 58 5e 00           lbra 0x5e58
00005cfc: 3d 84               B clear b8 $r8
00005cfe: 3e 66 5e 00           lbra 0x5e66
00005d02: 90 33 01            B add b32 $r3 $r3 0x1
00005d05: 32 28                 mov b8 $r8 $r2
00005d07: 3e 68 5e 00           lbra 0x5e68
00005d0b: b4 a0 0b            B ld b32 $r10 D[$sp+0x2c]
00005d0e: 94 49 02              shl b32 $r9 $r4 0x2
00005d11: b8 91 3c 10 00        add b32 $r1 $r9 0x103c
00005d16: b2 1b                 mov b32 $r11 $r1
00005d18: 7e 26 27 00           lcall 0x2726
00005d1c: 34 90 2b              ld b8 $r9 D[$sp+0x2b]
00005d1f: b0 a1 0e              st b32 D[$sp+0x38] $r10
00005d22: fd 6a 04              and $r6 $r10
00005d25: fd 5a 05              or $r5 $r10
00005d28: 33 90 00 0f           bra b8 $r9 0x0 e 0x5d37
00005d2c: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00005d2f: b2 1b                 mov b32 $r11 $r1
00005d31: bd c4                 clear b32 $r12
00005d33: 7e 11 26 00           lcall 0x2611
00005d37: b4 f0 0e            B ld b32 $r15 D[$sp+0x38]
00005d3a: 90 44 01              add b32 $r4 $r4 0x1
00005d3d: 95 fe 18              shr b32 $r14 $r15 0x18
00005d40: e4 fd 00 ff           and $r13 $r15 0xff00
00005d44: 94 f9 18              shl b32 $r9 $r15 0x18
00005d47: b6 d4 08              shl b32 $r13 0x8
00005d4a: fd 9e 05              or $r9 $r14
00005d4d: de 00 00 ff 00        mov $r14 0xff0000
00005d52: fd fe 04              and $r15 $r14
00005d55: b6 f5 08              shr b32 $r15 0x8
00005d58: fd 9f 05              or $r9 $r15
00005d5b: fd 9d 05              or $r9 $r13
00005d5e: b0 91 0e              st b32 D[$sp+0x38] $r9
00005d61: 33 89 00 87 00        bra b8 $r8 0x0 e 0x5de8
00005d66: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00005d69: 94 49 02              shl b32 $r9 $r4 0x2
00005d6c: b8 91 3c 10 00        add b32 $r1 $r9 0x103c
00005d71: b2 1b                 mov b32 $r11 $r1
00005d73: 7e 26 27 00           lcall 0x2726
00005d77: 34 90 2b              ld b8 $r9 D[$sp+0x2b]
00005d7a: b0 a1 0d              st b32 D[$sp+0x34] $r10
00005d7d: fd 6a 04              and $r6 $r10
00005d80: fd 5a 05              or $r5 $r10
00005d83: 33 90 00 0f           bra b8 $r9 0x0 e 0x5d92
00005d87: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00005d8a: b2 1b                 mov b32 $r11 $r1
00005d8c: bd c4                 clear b32 $r12
00005d8e: 7e 11 26 00           lcall 0x2611
00005d92: b4 f0 0d            B ld b32 $r15 D[$sp+0x34]
00005d95: 90 44 01              add b32 $r4 $r4 0x1
00005d98: 95 fe 18              shr b32 $r14 $r15 0x18
00005d9b: e4 fd 00 ff           and $r13 $r15 0xff00
00005d9f: 94 f9 18              shl b32 $r9 $r15 0x18
00005da2: b6 d4 08              shl b32 $r13 0x8
00005da5: fd 9e 05              or $r9 $r14
00005da8: de 00 00 ff 00        mov $r14 0xff0000
00005dad: fd fe 04              and $r15 $r14
00005db0: b6 f5 08              shr b32 $r15 0x8
00005db3: fd 9f 05              or $r9 $r15
00005db6: fd 9d 05              or $r9 $r13
00005db9: b0 91 0d              st b32 D[$sp+0x34] $r9
00005dbc: 20 09                 st b8 D[$r0] $r9
00005dbe: 34 90 35              ld b8 $r9 D[$sp+0x35]
00005dc1: 35 09 01              st b8 D[$r0+0x1] $r9
00005dc4: 34 e0 36              ld b8 $r14 D[$sp+0x36]
00005dc7: 35 0e 02              st b8 D[$r0+0x2] $r14
00005dca: 34 90 37              ld b8 $r9 D[$sp+0x37]
00005dcd: 35 09 03              st b8 D[$r0+0x3] $r9
00005dd0: b4 e0 09              ld b32 $r14 D[$sp+0x24]
00005dd3: 90 00 04              add b32 $r0 $r0 0x4
00005dd6: a6 7e                 cmp b32 $r7 $r14
00005dd8: f4 1b 10              bra ne 0x5de8
00005ddb: 33 20 00 0d           bra b8 $r2 0x0 e 0x5de8
00005ddf: bd 94                 clear b32 $r9
00005de1: b0 91 0c              st b32 D[$sp+0x30] $r9
00005de4: 3e 09 5e 00           lbra 0x5e09
00005de8: b4 e0 0c            B ld b32 $r14 D[$sp+0x30]
00005deb: b3 e0 00 1e           bra b32 $r14 0x0 e 0x5e09
00005def: 34 90 38              ld b8 $r9 D[$sp+0x38]
00005df2: 20 09                 st b8 D[$r0] $r9
00005df4: 34 e0 39              ld b8 $r14 D[$sp+0x39]
00005df7: 35 0e 01              st b8 D[$r0+0x1] $r14
00005dfa: 34 90 3a              ld b8 $r9 D[$sp+0x3a]
00005dfd: 35 09 02              st b8 D[$r0+0x2] $r9
00005e00: 34 e0 3b              ld b8 $r14 D[$sp+0x3b]
00005e03: 35 0e 03              st b8 D[$r0+0x3] $r14
00005e06: 90 00 04              add b32 $r0 $r0 0x4
00005e09: 90 77 01            B add b32 $r7 $r7 0x1
00005e0c: a6 73                 cmp b32 $r7 $r3
00005e0e: f5 08 fd fe           bra b 0x5d0b
00005e12: d9 00 00 df ba        mov $r9 0xbadf0000
00005e17: ff 59 f4              and $r15 $r5 $r9
00005e1a: a6 f9                 cmp b32 $r15 $r9
00005e1c: f4 1b 0b              bra ne 0x5e27
00005e1f: ff 6f 94              and $r9 $r6 $r15
00005e22: a6 9f                 cmp b32 $r9 $r15
00005e24: f4 0b 15              bra e 0x5e39
00005e27: b3 54 00 18         B bra b32 $r5 0x0 ne 0x5e3f
00005e2b: b3 64 00 14           bra b32 $r6 0x0 ne 0x5e3f
00005e2f: 3e 39 5e 00           lbra 0x5e39
00005e33: 0a 1c               B mov $r10 0x1c
00005e35: 3e 41 5e 00           lbra 0x5e41
00005e39: 0a 7d               B mov $r10 0x7d
00005e3b: 3e 41 5e 00           lbra 0x5e41
00005e3f: bd a4               B clear b32 $r10
00005e41: fe 49 01            B mov $r9 $sp
00005e44: 90 99 3c              add b32 $r9 $r9 0x3c
00005e47: bf 9f                 ld b32 $r15 D[$r9]
00005e49: 89 50 5f 00           mov $r9 0x5f50
00005e4d: bf 99                 ld b32 $r9 D[$r9]
00005e4f: a6 f9                 cmp b32 $r15 $r9
00005e51: f4 0b 34              bra e 0x5e85
00005e54: 3e 81 5e 00           lbra 0x5e81
00005e58: 09 08               B mov $r9 0x8
00005e5a: 3d 24               B clear b8 $r2
00005e5c: 95 93 01            B shr b32 $r3 $r9 0x1
00005e5f: 33 29 01 a3 fe        bra b8 $r2 0x1 e 0x5d02
00005e64: 08 01                 mov $r8 0x1
00005e66: 3d 24               B clear b8 $r2
00005e68: 09 01               B mov $r9 0x1
00005e6a: 06 ff                 mov $r6 -0x1
00005e6c: b2 c0                 mov b32 $r0 $r12
00005e6e: bc 36 e0              add b32 $r14 $r3 $r6
00005e71: bd 74                 clear b32 $r7
00005e73: bd 44                 clear b32 $r4
00005e75: b0 91 0c              st b32 D[$sp+0x30] $r9
00005e78: bd 54                 clear b32 $r5
00005e7a: b0 e1 09              st b32 D[$sp+0x24] $r14
00005e7d: 3e 0b 5d 00           lbra 0x5d0b
00005e81: 7e 4b 76 00         B lcall 0x764b
00005e85: fb 85 1c            B mpopaddret $r8 0x1c

00005e88: f4 30 fc           C  add $sp -0x4
00005e8b: 8f 50 5f 00           mov $r15 0x5f50
00005e8f: f9 62                 mpush $r6
00005e91: bf ff                 ld b32 $r15 D[$r15]
00005e93: fe 49 01              mov $r9 $sp
00005e96: 90 99 1c              add b32 $r9 $r9 0x1c
00005e99: b2 b2                 mov b32 $r2 $r11
00005e9b: a0 9f                 st b32 D[$r9] $r15
00005e9d: b2 c4                 mov b32 $r4 $r12
00005e9f: b2 a3                 mov b32 $r3 $r10
00005ea1: b3 b9 00 bd 03        bra b32 $r11 0x0 e 0x625e
00005ea6: b3 c9 00 b8 03        bra b32 $r12 0x0 e 0x625e
00005eab: 3f bc                 ld b8 $r12 D[$r11]
00005ead: 18 b9 01              ld b8 $r9 D[$r11+0x1]
00005eb0: 18 bf 02              ld b8 $r15 D[$r11+0x2]
00005eb3: 18 20 04              ld b8 $r0 D[$r2+0x4]
00005eb6: 18 bb 03              ld b8 $r11 D[$r11+0x3]
00005eb9: 18 2e 05              ld b8 $r14 D[$r2+0x5]
00005ebc: 18 2d 06              ld b8 $r13 D[$r2+0x6]
00005ebf: 18 21 07              ld b8 $r1 D[$r2+0x7]
00005ec2: f0 c4 ff              and $r12 0xff
00005ec5: b6 b4 18              shl b32 $r11 0x18
00005ec8: f0 94 ff              and $r9 0xff
00005ecb: f0 f4 ff              and $r15 0xff
00005ece: b6 94 08              shl b32 $r9 0x8
00005ed1: b6 f4 10              shl b32 $r15 0x10
00005ed4: fd 9c 05              or $r9 $r12
00005ed7: f0 04 ff              and $r0 0xff
00005eda: fd f9 05              or $r15 $r9
00005edd: f0 e4 ff              and $r14 0xff
00005ee0: f0 d4 ff              and $r13 0xff
00005ee3: b6 e4 08              shl b32 $r14 0x8
00005ee6: b6 d4 10              shl b32 $r13 0x10
00005ee9: fd e0 05              or $r14 $r0
00005eec: fd de 05              or $r13 $r14
00005eef: ff bf 55              or $r5 $r11 $r15
00005ef2: b6 14 18              shl b32 $r1 0x18
00005ef5: db 00 84 d7 17        mov $r11 0x17d78400
00005efa: fd 1d 05              or $r1 $r13
00005efd: 7e 13 5b 00           lcall 0x5b13
00005f01: b2 a6                 mov b32 $r6 $r10
00005f03: b3 ad 00 63 03        bra b32 $r10 0x0 ne 0x6266
00005f08: 18 4e 08              ld b8 $r14 D[$r4+0x8]
00005f0b: 18 49 09              ld b8 $r9 D[$r4+0x9]
00005f0e: 18 4f 0a              ld b8 $r15 D[$r4+0xa]
00005f11: 18 4d 0b              ld b8 $r13 D[$r4+0xb]
00005f14: f0 e4 ff              and $r14 0xff
00005f17: f0 94 ff              and $r9 0xff
00005f1a: f0 f4 ff              and $r15 0xff
00005f1d: b6 94 08              shl b32 $r9 0x8
00005f20: b6 f4 10              shl b32 $r15 0x10
00005f23: fd 9e 05              or $r9 $r14
00005f26: b6 d4 18              shl b32 $r13 0x18
00005f29: fd f9 05              or $r15 $r9
00005f2c: ff df c5              or $r12 $r13 $r15
00005f2f: a6 c1                 cmp b32 $r12 $r1
00005f31: f5 0c 33 03           bra a 0x6264
00005f35: 18 2e 04              ld b8 $r14 D[$r2+0x4]
00005f38: 18 29 05              ld b8 $r9 D[$r2+0x5]
00005f3b: 18 2f 06              ld b8 $r15 D[$r2+0x6]
00005f3e: 18 2d 07              ld b8 $r13 D[$r2+0x7]
00005f41: f0 e4 ff              and $r14 0xff
00005f44: f0 94 ff              and $r9 0xff
00005f47: f0 f4 ff              and $r15 0xff
00005f4a: b6 94 08              shl b32 $r9 0x8
00005f4d: b6 f4 10              shl b32 $r15 0x10
00005f50: fd 9e 05              or $r9 $r14
00005f53: b6 d4 18              shl b32 $r13 0x18
00005f56: fd f9 05              or $r15 $r9
00005f59: fd df 05              or $r13 $r15
00005f5c: a6 dc                 cmp b32 $r13 $r12
00005f5e: f4 0b 53              bra e 0x5fb1
00005f61: f5 08 03 03           bra b 0x6264
00005f65: 18 2d 03              ld b8 $r13 D[$r2+0x3]
00005f68: 3f 2e                 ld b8 $r14 D[$r2]
00005f6a: 18 29 01              ld b8 $r9 D[$r2+0x1]
00005f6d: 18 2f 02              ld b8 $r15 D[$r2+0x2]
00005f70: b6 d4 18              shl b32 $r13 0x18
00005f73: f0 e4 ff              and $r14 0xff
00005f76: f0 94 ff              and $r9 0xff
00005f79: f0 f4 ff              and $r15 0xff
00005f7c: b6 94 08              shl b32 $r9 0x8
00005f7f: b6 f4 10              shl b32 $r15 0x10
00005f82: fd 9e 05              or $r9 $r14
00005f85: fd f9 05              or $r15 $r9
00005f88: ff df b5              or $r11 $r13 $r15
00005f8b: b0 b6 02              cmp b32 $r11 0x2
00005f8e: f4 0d 0e              bra be 0x5f9c
00005f91: b0 b6 06              cmp b32 $r11 0x6
00005f94: f5 0c d0 02           bra a 0x6264
00005f98: 3e a3 5f 00           lbra 0x5fa3
00005f9c: c4 c9 3f            B and $r9 $r12 0x3f
00005f9f: 3e a6 5f 00           lbra 0x5fa6
00005fa3: c4 c9 7f            B and $r9 $r12 0x7f
00005fa6: b0 96 00            B cmp b32 $r9 0x0
00005fa9: f0 9c 0b              xbit $r9 $flags z
00005fac: 33 99 00 b8 02        bra b8 $r9 0x0 e 0x6264
00005fb1: 94 1c 03            B shl b32 $r12 $r1 0x3
00005fb4: b2 3a                 mov b32 $r10 $r3
00005fb6: 4b 2c 10              mov $r11 0x102c
00005fb9: 7e 11 26 00           lcall 0x2611
00005fbd: 18 4d 0c              ld b8 $r13 D[$r4+0xc]
00005fc0: 18 49 0d              ld b8 $r9 D[$r4+0xd]
00005fc3: 18 4b 0f              ld b8 $r11 D[$r4+0xf]
00005fc6: 18 4a 10              ld b8 $r10 D[$r4+0x10]
00005fc9: 18 4f 11              ld b8 $r15 D[$r4+0x11]
00005fcc: 18 4e 12              ld b8 $r14 D[$r4+0x12]
00005fcf: 18 4c 0e              ld b8 $r12 D[$r4+0xe]
00005fd2: 18 40 13              ld b8 $r0 D[$r4+0x13]
00005fd5: f0 d4 ff              and $r13 0xff
00005fd8: b6 b4 18              shl b32 $r11 0x18
00005fdb: f0 a4 ff              and $r10 0xff
00005fde: f0 94 ff              and $r9 0xff
00005fe1: f0 f4 ff              and $r15 0xff
00005fe4: b6 94 08              shl b32 $r9 0x8
00005fe7: f0 e4 ff              and $r14 0xff
00005fea: fd 9d 05              or $r9 $r13
00005fed: b6 f4 08              shl b32 $r15 0x8
00005ff0: b6 e4 10              shl b32 $r14 0x10
00005ff3: fd fa 05              or $r15 $r10
00005ff6: fd ef 05              or $r14 $r15
00005ff9: b2 3a                 mov b32 $r10 $r3
00005ffb: f0 c4 ff              and $r12 0xff
00005ffe: b6 04 18              shl b32 $r0 0x18
00006001: b6 c4 10              shl b32 $r12 0x10
00006004: fd 0e 05              or $r0 $r14
00006007: fd c9 05              or $r12 $r9
0000600a: ff bc c5              or $r12 $r11 $r12
0000600d: 4b 0c 10              mov $r11 0x100c
00006010: 7e 11 26 00           lcall 0x2611
00006014: 18 4f 08              ld b8 $r15 D[$r4+0x8]
00006017: 18 49 09              ld b8 $r9 D[$r4+0x9]
0000601a: 18 4c 0a              ld b8 $r12 D[$r4+0xa]
0000601d: b2 3a                 mov b32 $r10 $r3
0000601f: f0 f4 ff              and $r15 0xff
00006022: f0 94 ff              and $r9 0xff
00006025: b6 94 08              shl b32 $r9 0x8
00006028: fd 9f 05              or $r9 $r15
0000602b: f0 c4 ff              and $r12 0xff
0000602e: b6 c4 10              shl b32 $r12 0x10
00006031: fd c9 05              or $r12 $r9
00006034: 94 09 18              shl b32 $r9 $r0 0x18
00006037: 4b 10 10              mov $r11 0x1010
0000603a: ff 9c c5              or $r12 $r9 $r12
0000603d: 7e 11 26 00           lcall 0x2611
00006041: 18 49 04              ld b8 $r9 D[$r4+0x4]
00006044: 3f 4c                 ld b8 $r12 D[$r4]
00006046: e7 00 08 01           extr $r0 $r0 0x8:0x10
0000604a: b2 3a                 mov b32 $r10 $r3
0000604c: f0 94 07              and $r9 0x7
0000604f: b6 94 04              shl b32 $r9 0x4
00006052: b6 04 10              shl b32 $r0 0x10
00006055: f0 c4 03              and $r12 0x3
00006058: 4b 10 11              mov $r11 0x1110
0000605b: fd c9 05              or $r12 $r9
0000605e: fd c0 05              or $r12 $r0
00006061: 7e 11 26 00           lcall 0x2611
00006065: 18 49 01              ld b8 $r9 D[$r4+0x1]
00006068: 33 99 00 da 01        bra b8 $r9 0x0 e 0x6242
0000606d: 92 59 05              sub b32 $r9 $r5 0x5
00006070: 0c 01                 mov $r12 0x1
00006072: a6 9c                 cmp b32 $r9 $r12
00006074: f5 0c d0 01           bra a 0x6244
00006078: b3 5d 05 e5 00        bra b32 $r5 0x5 ne 0x615d
0000607d: 4b 3c 10              mov $r11 0x103c
00006080: dc a2 4d 54 19        mov $r12 0x19544da2
00006085: b2 3a                 mov b32 $r10 $r3
00006087: 7e 11 26 00           lcall 0x2611
0000608b: b2 3a                 mov b32 $r10 $r3
0000608d: 4b 40 10              mov $r11 0x1040
00006090: dc c8 37 3d 8c        mov $r12 0x8c3d37c8
00006095: 7e 11 26 00           lcall 0x2611
00006099: b2 3a                 mov b32 $r10 $r3
0000609b: 4b 44 10              mov $r11 0x1044
0000609e: dc d6 d4 dc 89        mov $r12 0x89dcd4d6
000060a3: 7e 11 26 00           lcall 0x2611
000060a7: b2 3a                 mov b32 $r10 $r3
000060a9: 4b 48 10              mov $r11 0x1048
000060ac: dc 66 99 e1 73        mov $r12 0x73e19966
000060b1: 7e 11 26 00           lcall 0x2611
000060b5: b2 3a                 mov b32 $r10 $r3
000060b7: 4b 4c 10              mov $r11 0x104c
000060ba: dc 82 9c ff 32        mov $r12 0x32ff9c82
000060bf: 7e 11 26 00           lcall 0x2611
000060c3: b2 3a                 mov b32 $r10 $r3
000060c5: 4b 50 10              mov $r11 0x1050
000060c8: dc ae b7 fa 1d        mov $r12 0x1dfab7ae
000060cd: 7e 11 26 00           lcall 0x2611
000060d1: b2 3a                 mov b32 $r10 $r3
000060d3: 4b 54 10              mov $r11 0x1054
000060d6: dc cf 9f 2f 58        mov $r12 0x582f9fcf
000060db: 7e 11 26 00           lcall 0x2611
000060df: b2 3a                 mov b32 $r10 $r3
000060e1: 4b 58 10              mov $r11 0x1058
000060e4: dc 14 d5 9d 67        mov $r12 0x679dd514
000060e9: 7e 11 26 00           lcall 0x2611
000060ed: b2 3a                 mov b32 $r10 $r3
000060ef: 4b 5c 10              mov $r11 0x105c
000060f2: dc a8 4d d4 7b        mov $r12 0x7bd44da8
000060f7: 7e 11 26 00           lcall 0x2611
000060fb: b2 3a                 mov b32 $r10 $r3
000060fd: 4b 60 10              mov $r11 0x1060
00006100: dc 69 2b 6d 0f        mov $r12 0xf6d2b69
00006105: 7e 11 26 00           lcall 0x2611
00006109: b2 3a                 mov b32 $r10 $r3
0000610b: 4b 64 10              mov $r11 0x1064
0000610e: dc 42 89 c4 04        mov $r12 0x4c48942
00006113: 7e 11 26 00           lcall 0x2611
00006117: b2 3a                 mov b32 $r10 $r3
00006119: 4b 68 10              mov $r11 0x1068
0000611c: dc 73 6f e3 77        mov $r12 0x77e36f73
00006121: 7e 11 26 00           lcall 0x2611
00006125: b2 3a                 mov b32 $r10 $r3
00006127: 4b 6c 10              mov $r11 0x106c
0000612a: dc c8 36 1d 6a        mov $r12 0x6a1d36c8
0000612f: 7e 11 26 00           lcall 0x2611
00006133: b2 3a                 mov b32 $r10 $r3
00006135: 4b 70 10              mov $r11 0x1070
00006138: dc a8 85 9d 3f        mov $r12 0x3f9d85a8
0000613d: 7e 11 26 00           lcall 0x2611
00006141: b2 3a                 mov b32 $r10 $r3
00006143: 4b 74 10              mov $r11 0x1074
00006146: dc a1 92 d6 91        mov $r12 0x91d692a1
0000614b: 7e 11 26 00           lcall 0x2611
0000614f: b2 3a                 mov b32 $r10 $r3
00006151: 4b 78 10              mov $r11 0x1078
00006154: dc ad e6 12 11        mov $r12 0x1112e6ad
00006159: 3e 3e 62 00           lbra 0x623e
0000615d: b3 5d 06 e5 00      B bra b32 $r5 0x6 ne 0x6242
00006162: 4b 3c 10              mov $r11 0x103c
00006165: dc 2c f7 2b fc        mov $r12 0xfc2bf72c
0000616a: b2 3a                 mov b32 $r10 $r3
0000616c: 7e 11 26 00           lcall 0x2611
00006170: b2 3a                 mov b32 $r10 $r3
00006172: 4b 40 10              mov $r11 0x1040
00006175: dc 94 21 31 22        mov $r12 0x22312194
0000617a: 7e 11 26 00           lcall 0x2611
0000617e: b2 3a                 mov b32 $r10 $r3
00006180: 4b 44 10              mov $r11 0x1044
00006183: dc c2 64 4c c8        mov $r12 0xc84c64c2
00006188: 7e 11 26 00           lcall 0x2611
0000618c: b2 3a                 mov b32 $r10 $r3
0000618e: 4b 48 10              mov $r11 0x1048
00006191: dc a3 5f 55 9f        mov $r12 0x9f555fa3
00006196: 7e 11 26 00           lcall 0x2611
0000619a: b2 3a                 mov b32 $r10 $r3
0000619c: 4b 4c 10              mov $r11 0x104c
0000619f: dc 51 b1 53 6f        mov $r12 0x6f53b151
000061a4: 7e 11 26 00           lcall 0x2611
000061a8: b2 3a                 mov b32 $r10 $r3
000061aa: 4b 50 10              mov $r11 0x1050
000061ad: dc 6b b8 93 23        mov $r12 0x2393b86b
000061b2: 7e 11 26 00           lcall 0x2611
000061b6: b2 3a                 mov b32 $r10 $r3
000061b8: 4b 54 10              mov $r11 0x1054
000061bb: dc bd ea 40 59        mov $r12 0x5940eabd
000061c0: 7e 11 26 00           lcall 0x2611
000061c4: b2 3a                 mov b32 $r10 $r3
000061c6: 4b 58 10              mov $r11 0x1058
000061c9: dc 19 77 38 96        mov $r12 0x96387719
000061ce: 7e 11 26 00           lcall 0x2611
000061d2: b2 3a                 mov b32 $r10 $r3
000061d4: 4b 5c 10              mov $r11 0x105c
000061d7: dc e3 ff 8e a8        mov $r12 0xa88effe3
000061dc: 7e 11 26 00           lcall 0x2611
000061e0: b2 3a                 mov b32 $r10 $r3
000061e2: 4b 60 10              mov $r11 0x1060
000061e5: dc e2 3e 28 96        mov $r12 0x96283ee2
000061ea: 7e 11 26 00           lcall 0x2611
000061ee: b2 3a                 mov b32 $r10 $r3
000061f0: 4b 64 10              mov $r11 0x1064
000061f3: dc 92 39 86 53        mov $r12 0x53863992
000061f8: 7e 11 26 00           lcall 0x2611
000061fc: b2 3a                 mov b32 $r10 $r3
000061fe: 4b 68 10              mov $r11 0x1068
00006201: dc 25 1e 5e be        mov $r12 0xbe5e1e25
00006206: 7e 11 26 00           lcall 0x2611
0000620a: b2 3a                 mov b32 $r10 $r3
0000620c: 4b 6c 10              mov $r11 0x106c
0000620f: dc aa b8 85 2c        mov $r12 0x2c85b8aa
00006214: 7e 11 26 00           lcall 0x2611
00006218: b2 3a                 mov b32 $r10 $r3
0000621a: 4b 70 10              mov $r11 0x1070
0000621d: dc fc 99 01 2b        mov $r12 0x2b0199fc
00006222: 7e 11 26 00           lcall 0x2611
00006226: b2 3a                 mov b32 $r10 $r3
00006228: 4b 74 10              mov $r11 0x1074
0000622b: dc a2 2c c5 81        mov $r12 0x81c52ca2
00006230: 7e 11 26 00           lcall 0x2611
00006234: b2 3a                 mov b32 $r10 $r3
00006236: 4b 78 10              mov $r11 0x1078
00006239: dc dc 2d b7 0e        mov $r12 0xeb72ddc
0000623e: 7e 11 26 00         B lcall 0x2611
00006242: bd c4               B clear b32 $r12
00006244: b2 3a               B mov b32 $r10 $r3
00006246: 4b 08 10              mov $r11 0x1008
00006249: 7e 11 26 00           lcall 0x2611
0000624d: b2 3a                 mov b32 $r10 $r3
0000624f: 4b 7c 10              mov $r11 0x107c
00006252: 8c 01 00 01           mov $r12 0x10001
00006256: 7e 11 26 00           lcall 0x2611
0000625a: 3e 66 62 00           lbra 0x6266
0000625e: 06 1c               B mov $r6 0x1c
00006260: 3e 66 62 00           lbra 0x6266
00006264: 06 5d               B mov $r6 0x5d
00006266: fe 49 01            B mov $r9 $sp
00006269: 90 99 1c              add b32 $r9 $r9 0x1c
0000626c: bf 9f                 ld b32 $r15 D[$r9]
0000626e: 89 50 5f 00           mov $r9 0x5f50
00006272: bf 99                 ld b32 $r9 D[$r9]
00006274: b2 6a                 mov b32 $r10 $r6
00006276: a6 f9                 cmp b32 $r15 $r9
00006278: f4 0b 07              bra e 0x627f
0000627b: 7e 4b 76 00           lcall 0x764b
0000627f: fb 65 04            B mpopaddret $r6 0x4

00006282: f4 30 fc           C  add $sp -0x4
00006285: 8f 50 5f 00           mov $r15 0x5f50
00006289: f9 22                 mpush $r2
0000628b: bf ff                 ld b32 $r15 D[$r15]
0000628d: fe 49 01              mov $r9 $sp
00006290: 90 99 0c              add b32 $r9 $r9 0xc
00006293: b2 a0                 mov b32 $r0 $r10
00006295: b2 b1                 mov b32 $r1 $r11
00006297: b2 c2                 mov b32 $r2 $r12
00006299: a0 9f                 st b32 D[$r9] $r15
0000629b: 7e 88 5e 00           lcall 0x5e88
0000629f: b3 a4 00 0e           bra b32 $r10 0x0 ne 0x62ad
000062a3: b2 0a                 mov b32 $r10 $r0
000062a5: b2 1b                 mov b32 $r11 $r1
000062a7: b2 2c                 mov b32 $r12 $r2
000062a9: 7e 7e 5b 00           lcall 0x5b7e
000062ad: fe 49 01            B mov $r9 $sp
000062b0: 90 99 0c              add b32 $r9 $r9 0xc
000062b3: bf 9f                 ld b32 $r15 D[$r9]
000062b5: 89 50 5f 00           mov $r9 0x5f50
000062b9: bf 99                 ld b32 $r9 D[$r9]
000062bb: a6 f9                 cmp b32 $r15 $r9
000062bd: f4 0b 07              bra e 0x62c4
000062c0: 7e 4b 76 00           lcall 0x764b
000062c4: fb 25 04            B mpopaddret $r2 0x4

000062c7: f4 30 fc           C  add $sp -0x4
000062ca: 8f 50 5f 00           mov $r15 0x5f50
000062ce: f9 02                 mpush $r0
000062d0: bf ff                 ld b32 $r15 D[$r15]
000062d2: fe 49 01              mov $r9 $sp
000062d5: 90 99 04              add b32 $r9 $r9 0x4
000062d8: 32 bc                 mov b8 $r12 $r11
000062da: b2 a0                 mov b32 $r0 $r10
000062dc: f0 c4 ff              and $r12 0xff
000062df: 4b 04 11              mov $r11 0x1104
000062e2: a0 9f                 st b32 D[$r9] $r15
000062e4: 7e 11 26 00           lcall 0x2611
000062e8: b2 0a                 mov b32 $r10 $r0
000062ea: 4b 08 11              mov $r11 0x1108
000062ed: 7e 26 27 00           lcall 0x2726
000062f1: 0e 5f                 mov $r14 0x5f
000062f3: 33 a4 00 06           bra b8 $r10 0x0 ne 0x62f9
000062f7: bd e4                 clear b32 $r14
000062f9: fe 49 01            B mov $r9 $sp
000062fc: 90 99 04              add b32 $r9 $r9 0x4
000062ff: bf 9f                 ld b32 $r15 D[$r9]
00006301: 89 50 5f 00           mov $r9 0x5f50
00006305: bf 99                 ld b32 $r9 D[$r9]
00006307: b2 ea                 mov b32 $r10 $r14
00006309: a6 f9                 cmp b32 $r15 $r9
0000630b: f4 0b 07              bra e 0x6312
0000630e: 7e 4b 76 00           lcall 0x764b
00006312: fb 05 04            B mpopaddret $r0 0x4

00006315: f4 30 fc           C  add $sp -0x4
00006318: 8f 50 5f 00           mov $r15 0x5f50
0000631c: f9 12                 mpush $r1
0000631e: bf ff                 ld b32 $r15 D[$r15]
00006320: fe 49 01              mov $r9 $sp
00006323: 90 99 08              add b32 $r9 $r9 0x8
00006326: 32 b1                 mov b8 $r1 $r11
00006328: b2 a0                 mov b32 $r0 $r10
0000632a: 4b 00 11              mov $r11 0x1100
0000632d: c4 1c ff              and $r12 $r1 0xff
00006330: a0 9f                 st b32 D[$r9] $r15
00006332: 7e 11 26 00           lcall 0x2611
00006336: b2 0a                 mov b32 $r10 $r0
00006338: 4b 08 11              mov $r11 0x1108
0000633b: 7e 26 27 00           lcall 0x2726
0000633f: 0e 5e                 mov $r14 0x5e
00006341: 26 1a                 cmp b8 $r1 $r10
00006343: f4 1b 05              bra ne 0x6348
00006346: bd e4                 clear b32 $r14
00006348: fe 49 01            B mov $r9 $sp
0000634b: 90 99 08              add b32 $r9 $r9 0x8
0000634e: bf 9f                 ld b32 $r15 D[$r9]
00006350: 89 50 5f 00           mov $r9 0x5f50
00006354: bf 99                 ld b32 $r9 D[$r9]
00006356: b2 ea                 mov b32 $r10 $r14
00006358: a6 f9                 cmp b32 $r15 $r9
0000635a: f4 0b 07              bra e 0x6361
0000635d: 7e 4b 76 00           lcall 0x764b
00006361: fb 15 04            B mpopaddret $r1 0x4

00006364: f4 30 fc           C  add $sp -0x4
00006367: 8f 50 5f 00           mov $r15 0x5f50
0000636b: f9 02                 mpush $r0
0000636d: bf ff                 ld b32 $r15 D[$r15]
0000636f: fe 49 01              mov $r9 $sp
00006372: 90 99 04              add b32 $r9 $r9 0x4
00006375: b2 a0                 mov b32 $r0 $r10
00006377: a0 9f                 st b32 D[$r9] $r15
00006379: 4b 7c 10              mov $r11 0x107c
0000637c: 7e 26 27 00           lcall 0x2726
00006380: 4b 7c 10              mov $r11 0x107c
00006383: c5 ac 20              or $r12 $r10 0x20
00006386: b2 0a                 mov b32 $r10 $r0
00006388: 7e 11 26 00           lcall 0x2611
0000638c: b2 0a                 mov b32 $r10 $r0
0000638e: 4b 80 10              mov $r11 0x1080
00006391: 7e 26 27 00           lcall 0x2726
00006395: 0e 5c                 mov $r14 0x5c
00006397: f0 a4 07              and $r10 0x7
0000639a: b3 a4 07 06           bra b32 $r10 0x7 ne 0x63a0
0000639e: bd e4                 clear b32 $r14
000063a0: fe 49 01            B mov $r9 $sp
000063a3: 90 99 04              add b32 $r9 $r9 0x4
000063a6: bf 9f                 ld b32 $r15 D[$r9]
000063a8: 89 50 5f 00           mov $r9 0x5f50
000063ac: bf 99                 ld b32 $r9 D[$r9]
000063ae: b2 ea                 mov b32 $r10 $r14
000063b0: a6 f9                 cmp b32 $r15 $r9
000063b2: f4 0b 07              bra e 0x63b9
000063b5: 7e 4b 76 00           lcall 0x764b
000063b9: fb 05 04            B mpopaddret $r0 0x4

000063bc: f4 30 f8           C  add $sp -0x8
000063bf: 8f 50 5f 00           mov $r15 0x5f50
000063c3: f9 32                 mpush $r3
000063c5: bf ff                 ld b32 $r15 D[$r15]
000063c7: fe 49 01              mov $r9 $sp
000063ca: 90 99 14              add b32 $r9 $r9 0x14
000063cd: b2 b0                 mov b32 $r0 $r11
000063cf: a0 9f                 st b32 D[$r9] $r15
000063d1: b2 a2                 mov b32 $r2 $r10
000063d3: b3 b9 00 d2 00        bra b32 $r11 0x0 e 0x64a5
000063d8: 4b 80 10              mov $r11 0x1080
000063db: 7e 26 27 00           lcall 0x2726
000063df: f0 a4 07              and $r10 0x7
000063e2: b3 a4 01 10           bra b32 $r10 0x1 ne 0x63f2
000063e6: b2 2a                 mov b32 $r10 $r2
000063e8: 01 7d                 mov $r1 0x7d
000063ea: 7e 64 63 00           lcall 0x6364
000063ee: 3e a7 64 00           lbra 0x64a7
000063f2: 18 0e 04            B ld b8 $r14 D[$r0+0x4]
000063f5: 18 09 05              ld b8 $r9 D[$r0+0x5]
000063f8: 18 0f 06              ld b8 $r15 D[$r0+0x6]
000063fb: 18 0d 07              ld b8 $r13 D[$r0+0x7]
000063fe: f0 e4 ff              and $r14 0xff
00006401: f0 94 ff              and $r9 0xff
00006404: b6 94 08              shl b32 $r9 0x8
00006407: fd 9e 05              or $r9 $r14
0000640a: f0 f4 ff              and $r15 0xff
0000640d: b6 d4 18              shl b32 $r13 0x18
00006410: b6 f4 10              shl b32 $r15 0x10
00006413: fd f9 05              or $r15 $r9
00006416: d9 ff ff ff 1f        mov $r9 0x1fffffff
0000641b: ff df 35              or $r3 $r13 $r15
0000641e: a6 39                 cmp b32 $r3 $r9
00006420: f5 0c 85 00           bra a 0x64a5
00006424: 18 0e 03              ld b8 $r14 D[$r0+0x3]
00006427: 3f 0f                 ld b8 $r15 D[$r0]
00006429: 18 09 01              ld b8 $r9 D[$r0+0x1]
0000642c: 18 0a 02              ld b8 $r10 D[$r0+0x2]
0000642f: b6 e4 18              shl b32 $r14 0x18
00006432: f0 f4 ff              and $r15 0xff
00006435: f0 94 ff              and $r9 0xff
00006438: b6 94 08              shl b32 $r9 0x8
0000643b: fd 9f 05              or $r9 $r15
0000643e: f0 a4 ff              and $r10 0xff
00006441: fe 40 01              mov $r0 $sp
00006444: b6 a4 10              shl b32 $r10 0x10
00006447: 90 00 13              add b32 $r0 $r0 0x13
0000644a: fd a9 05              or $r10 $r9
0000644d: b2 0b                 mov b32 $r11 $r0
0000644f: ff ea a5              or $r10 $r14 $r10
00006452: 7e 13 5a 00           lcall 0x5a13
00006456: b2 a1                 mov b32 $r1 $r10
00006458: b3 a4 00 4f           bra b32 $r10 0x0 ne 0x64a7
0000645c: 3f 0c                 ld b8 $r12 D[$r0]
0000645e: b2 2a                 mov b32 $r10 $r2
00006460: 4b 04 10              mov $r11 0x1004
00006463: 40 1c 10              mov $r0 0x101c
00006466: b6 c4 18              shl b32 $r12 0x18
00006469: f1 c5 04 30           or $r12 0x3004
0000646d: 7e 11 26 00           lcall 0x2611
00006471: b2 0b               B mov b32 $r11 $r0
00006473: b2 2a                 mov b32 $r10 $r2
00006475: 90 00 04              add b32 $r0 $r0 0x4
00006478: bd c4                 clear b32 $r12
0000647a: 7e 11 26 00           lcall 0x2611
0000647e: b3 0e 2c 10 f3        bra b32 $r0 0x102c ne 0x6471
00006483: b2 0b               B mov b32 $r11 $r0
00006485: b2 2a                 mov b32 $r10 $r2
00006487: 90 00 04              add b32 $r0 $r0 0x4
0000648a: bd c4                 clear b32 $r12
0000648c: 7e 11 26 00           lcall 0x2611
00006490: b3 0e 3c 10 f3        bra b32 $r0 0x103c ne 0x6483
00006495: b2 2a                 mov b32 $r10 $r2
00006497: 94 3c 03              shl b32 $r12 $r3 0x3
0000649a: 4b 1c 10              mov $r11 0x101c
0000649d: 7e 11 26 00           lcall 0x2611
000064a1: 3e a7 64 00           lbra 0x64a7
000064a5: 01 1c               B mov $r1 0x1c
000064a7: fe 49 01            B mov $r9 $sp
000064aa: 90 99 14              add b32 $r9 $r9 0x14
000064ad: bf 9f                 ld b32 $r15 D[$r9]
000064af: 89 50 5f 00           mov $r9 0x5f50
000064b3: bf 99                 ld b32 $r9 D[$r9]
000064b5: b2 1a                 mov b32 $r10 $r1
000064b7: a6 f9                 cmp b32 $r15 $r9
000064b9: f4 0b 07              bra e 0x64c0
000064bc: 7e 4b 76 00           lcall 0x764b
000064c0: fb 35 08            B mpopaddret $r3 0x8

000064c3: f4 30 fc           C  add $sp -0x4
000064c6: 89 50 5f 00           mov $r9 0x5f50
000064ca: f9 32                 mpush $r3
000064cc: bf 99                 ld b32 $r9 D[$r9]
000064ce: fe 4f 01              mov $r15 $sp
000064d1: 90 ff 10              add b32 $r15 $r15 0x10
000064d4: b2 b3                 mov b32 $r3 $r11
000064d6: b2 a0                 mov b32 $r0 $r10
000064d8: a0 f9                 st b32 D[$r15] $r9
000064da: 4b 08 11              mov $r11 0x1108
000064dd: 7e 26 27 00           lcall 0x2726
000064e1: 0e 7e                 mov $r14 0x7e
000064e3: 33 a4 00 57           bra b8 $r10 0x0 ne 0x653a
000064e7: 4b 7c 10              mov $r11 0x107c
000064ea: b2 0a                 mov b32 $r10 $r0
000064ec: 7e 26 27 00           lcall 0x2726
000064f0: 4b 7c 10              mov $r11 0x107c
000064f3: c5 ac 40              or $r12 $r10 0x40
000064f6: b2 0a                 mov b32 $r10 $r0
000064f8: 7e 11 26 00           lcall 0x2611
000064fc: b2 0a                 mov b32 $r10 $r0
000064fe: 0b 2c                 mov $r11 0x2c
00006500: 7e 26 27 00           lcall 0x2726
00006504: b2 a2                 mov b32 $r2 $r10
00006506: 4b 7c 10            B mov $r11 0x107c
00006509: b2 0a                 mov b32 $r10 $r0
0000650b: 7e 26 27 00           lcall 0x2726
0000650f: 0b 2c                 mov $r11 0x2c
00006511: b2 a1                 mov b32 $r1 $r10
00006513: b2 0a                 mov b32 $r10 $r0
00006515: 7e 26 27 00           lcall 0x2726
00006519: bb a2 02              sub b32 $r10 $r2
0000651c: a6 a3                 cmp b32 $r10 $r3
0000651e: f4 0d 09              bra be 0x6527
00006521: 0e 61                 mov $r14 0x61
00006523: 3e 3a 65 00           lbra 0x653a
00006527: c4 19 40            B and $r9 $r1 0x40
0000652a: f4 1b dc              bra ne 0x6506
0000652d: b2 0a                 mov b32 $r10 $r0
0000652f: db 00 84 d7 17        mov $r11 0x17d78400
00006534: 7e 13 5b 00           lcall 0x5b13
00006538: b2 ae                 mov b32 $r14 $r10
0000653a: fe 49 01            B mov $r9 $sp
0000653d: 90 99 10              add b32 $r9 $r9 0x10
00006540: bf 9f                 ld b32 $r15 D[$r9]
00006542: 89 50 5f 00           mov $r9 0x5f50
00006546: bf 99                 ld b32 $r9 D[$r9]
00006548: b2 ea                 mov b32 $r10 $r14
0000654a: a6 f9                 cmp b32 $r15 $r9
0000654c: f4 0b 07              bra e 0x6553
0000654f: 7e 4b 76 00           lcall 0x764b
00006553: fb 35 04            B mpopaddret $r3 0x4

00006556: f5 30 78 ff        C  add $sp -0x88
0000655a: 8f 50 5f 00           mov $r15 0x5f50
0000655e: f9 82                 mpush $r8
00006560: bf ff                 ld b32 $r15 D[$r15]
00006562: bd e4                 clear b32 $r14
00006564: fe 49 01              mov $r9 $sp
00006567: 90 99 a8              add b32 $r9 $r9 0xa8
0000656a: a0 9f                 st b32 D[$r9] $r15
0000656c: 92 99 7c              sub b32 $r9 $r9 0x7c
0000656f: b2 c8                 mov b32 $r8 $r12
00006571: a0 9e                 st b32 D[$r9] $r14
00006573: b2 a5                 mov b32 $r5 $r10
00006575: 0c 40                 mov $r12 0x40
00006577: b2 b1                 mov b32 $r1 $r11
00006579: fe 44 01              mov $r4 $sp
0000657c: bd b4                 clear b32 $r11
0000657e: 90 44 30              add b32 $r4 $r4 0x30
00006581: fe 46 01              mov $r6 $sp
00006584: a0 4e                 st b32 D[$r4] $r14
00006586: 90 66 48              add b32 $r6 $r6 0x48
00006589: b2 6a                 mov b32 $r10 $r6
0000658b: 7e 41 23 00           lcall 0x2341
0000658f: fe 47 01              mov $r7 $sp
00006592: bd b4                 clear b32 $r11
00006594: 90 77 88              add b32 $r7 $r7 0x88
00006597: 0c 20                 mov $r12 0x20
00006599: b2 7a                 mov b32 $r10 $r7
0000659b: 7e 41 23 00           lcall 0x2341
0000659f: 18 59 04              ld b8 $r9 D[$r5+0x4]
000065a2: 33 99 00 e6 01        bra b8 $r9 0x0 e 0x6788
000065a7: b3 19 00 e1 01        bra b32 $r1 0x0 e 0x6788
000065ac: 3f 1f                 ld b8 $r15 D[$r1]
000065ae: 18 19 01              ld b8 $r9 D[$r1+0x1]
000065b1: 18 1e 03              ld b8 $r14 D[$r1+0x3]
000065b4: 18 1a 02              ld b8 $r10 D[$r1+0x2]
000065b7: f0 f4 ff              and $r15 0xff
000065ba: f0 94 ff              and $r9 0xff
000065bd: b6 e4 18              shl b32 $r14 0x18
000065c0: b6 94 08              shl b32 $r9 0x8
000065c3: fd 9f 05              or $r9 $r15
000065c6: f0 a4 ff              and $r10 0xff
000065c9: b2 4b                 mov b32 $r11 $r4
000065cb: b6 a4 10              shl b32 $r10 0x10
000065ce: fd a9 05              or $r10 $r9
000065d1: ff ea a5              or $r10 $r14 $r10
000065d4: 7e cb 5a 00           lcall 0x5acb
000065d8: b3 ad 00 b2 01        bra b32 $r10 0x0 ne 0x678a
000065dd: 3f 1a                 ld b8 $r10 D[$r1]
000065df: 18 10 01              ld b8 $r0 D[$r1+0x1]
000065e2: 18 12 02              ld b8 $r2 D[$r1+0x2]
000065e5: 18 13 03              ld b8 $r3 D[$r1+0x3]
000065e8: c4 af ff              and $r15 $r10 0xff
000065eb: c4 09 ff              and $r9 $r0 0xff
000065ee: b6 94 08              shl b32 $r9 0x8
000065f1: fd 9f 05              or $r9 $r15
000065f4: c4 2f ff              and $r15 $r2 0xff
000065f7: b6 f4 10              shl b32 $r15 0x10
000065fa: fd f9 05              or $r15 $r9
000065fd: 94 39 18              shl b32 $r9 $r3 0x18
00006600: fd 9f 05              or $r9 $r15
00006603: b3 9d 02 85 01        bra b32 $r9 0x2 ne 0x6788
00006608: 18 1e 48              ld b8 $r14 D[$r1+0x48]
0000660b: 18 19 49              ld b8 $r9 D[$r1+0x49]
0000660e: 18 1f 4a              ld b8 $r15 D[$r1+0x4a]
00006611: 18 1d 4b              ld b8 $r13 D[$r1+0x4b]
00006614: bf 4c                 ld b32 $r12 D[$r4]
00006616: f0 e4 ff              and $r14 0xff
00006619: f0 94 ff              and $r9 0xff
0000661c: f0 f4 ff              and $r15 0xff
0000661f: b6 94 08              shl b32 $r9 0x8
00006622: b6 f4 10              shl b32 $r15 0x10
00006625: fd 9e 05              or $r9 $r14
00006628: b6 d4 18              shl b32 $r13 0x18
0000662b: fd f9 05              or $r15 $r9
0000662e: fd df 05              or $r13 $r15
00006631: a6 dc                 cmp b32 $r13 $r12
00006633: f5 0c 55 01           bra a 0x6788
00006637: b3 d9 00 51 01        bra b32 $r13 0x0 e 0x6788
0000663c: fe 4b 01              mov $r11 $sp
0000663f: 90 bb 24              add b32 $r11 $r11 0x24
00006642: 20 ba                 st b8 D[$r11] $r10
00006644: 35 b0 01              st b8 D[$r11+0x1] $r0
00006647: 35 b2 02              st b8 D[$r11+0x2] $r2
0000664a: 35 b3 03              st b8 D[$r11+0x3] $r3
0000664d: 18 19 04              ld b8 $r9 D[$r1+0x4]
00006650: b2 7c                 mov b32 $r12 $r7
00006652: b2 5a                 mov b32 $r10 $r5
00006654: 0d 01                 mov $r13 0x1
00006656: 35 b9 04              st b8 D[$r11+0x4] $r9
00006659: 18 19 05              ld b8 $r9 D[$r1+0x5]
0000665c: 35 b9 05              st b8 D[$r11+0x5] $r9
0000665f: 18 19 06              ld b8 $r9 D[$r1+0x6]
00006662: 35 b9 06              st b8 D[$r11+0x6] $r9
00006665: 18 19 07              ld b8 $r9 D[$r1+0x7]
00006668: 35 b9 07              st b8 D[$r11+0x7] $r9
0000666b: 7e 7d 5c 00           lcall 0x5c7d
0000666f: b3 ad 00 1b 01        bra b32 $r10 0x0 ne 0x678a
00006674: bf 4c                 ld b32 $r12 D[$r4]
00006676: bd b4                 clear b32 $r11
00006678: b2 6a                 mov b32 $r10 $r6
0000667a: 7e 41 23 00           lcall 0x2341
0000667e: 18 1f 48              ld b8 $r15 D[$r1+0x48]
00006681: 18 19 49              ld b8 $r9 D[$r1+0x49]
00006684: 18 1e 4b              ld b8 $r14 D[$r1+0x4b]
00006687: 18 1c 4a              ld b8 $r12 D[$r1+0x4a]
0000668a: f0 f4 ff              and $r15 0xff
0000668d: f0 94 ff              and $r9 0xff
00006690: b6 e4 18              shl b32 $r14 0x18
00006693: b6 94 08              shl b32 $r9 0x8
00006696: fd 9f 05              or $r9 $r15
00006699: 90 1b 08              add b32 $r11 $r1 0x8
0000669c: f0 c4 ff              and $r12 0xff
0000669f: b2 6a                 mov b32 $r10 $r6
000066a1: b6 c4 10              shl b32 $r12 0x10
000066a4: fd c9 05              or $r12 $r9
000066a7: ff ec c5              or $r12 $r14 $r12
000066aa: 7e 7a 23 00           lcall 0x237a
000066ae: bf 4b                 ld b32 $r11 D[$r4]
000066b0: b2 6a                 mov b32 $r10 $r6
000066b2: bd f4                 clear b32 $r15
000066b4: 3e c4 66 00           lbra 0x66c4
000066b8: 3c af 98            B ld b8 $r9 D[$r10+$r15]
000066bb: f0 96 5c              xor $r9 0x5c
000066be: 3c a9 f9              st b8 D[$r10+$r15] $r9
000066c1: 90 ff 01              add b32 $r15 $r15 0x1
000066c4: a6 fb               B cmp b32 $r15 $r11
000066c6: f4 08 f2              bra b 0x66b8
000066c9: 3f 1f                 ld b8 $r15 D[$r1]
000066cb: 18 19 01              ld b8 $r9 D[$r1+0x1]
000066ce: 18 1e 03              ld b8 $r14 D[$r1+0x3]
000066d1: 18 1a 02              ld b8 $r10 D[$r1+0x2]
000066d4: f0 f4 ff              and $r15 0xff
000066d7: f0 94 ff              and $r9 0xff
000066da: b6 e4 18              shl b32 $r14 0x18
000066dd: b6 94 08              shl b32 $r9 0x8
000066e0: fd 9f 05              or $r9 $r15
000066e3: f0 a4 ff              and $r10 0xff
000066e6: fe 44 01              mov $r4 $sp
000066e9: b6 a4 10              shl b32 $r10 0x10
000066ec: 90 44 2c              add b32 $r4 $r4 0x2c
000066ef: fd a9 05              or $r10 $r9
000066f2: b2 4b                 mov b32 $r11 $r4
000066f4: ff ea a5              or $r10 $r14 $r10
000066f7: 7e 66 5a 00           lcall 0x5a66
000066fb: b3 ad 00 8f 00        bra b32 $r10 0x0 ne 0x678a
00006700: bf 49                 ld b32 $r9 D[$r4]
00006702: fe 43 01              mov $r3 $sp
00006705: 90 33 30              add b32 $r3 $r3 0x30
00006708: bf 3f                 ld b32 $r15 D[$r3]
0000670a: fe 42 01              mov $r2 $sp
0000670d: b2 5a                 mov b32 $r10 $r5
0000670f: 90 22 24              add b32 $r2 $r2 0x24
00006712: bc 9f 90              add b32 $r9 $r9 $r15
00006715: b2 2b                 mov b32 $r11 $r2
00006717: b5 29 01              st b32 D[$r2+0x4] $r9
0000671a: 7e bc 63 00           lcall 0x63bc
0000671e: b3 a4 00 6c           bra b32 $r10 0x0 ne 0x678a
00006722: bf 33                 ld b32 $r3 D[$r3]
00006724: fe 49 01              mov $r9 $sp
00006727: 90 99 48              add b32 $r9 $r9 0x48
0000672a: fe 40 01              mov $r0 $sp
0000672d: b2 2b                 mov b32 $r11 $r2
0000672f: 90 00 34              add b32 $r0 $r0 0x34
00006732: b5 03 02              st b32 D[$r0+0x8] $r3
00006735: b5 0a 04              st b32 D[$r0+0x10] $r10
00006738: 20 0a                 st b8 D[$r0] $r10
0000673a: b5 0a 01              st b32 D[$r0+0x4] $r10
0000673d: 03 01                 mov $r3 0x1
0000673f: b5 09 03              st b32 D[$r0+0xc] $r9
00006742: 35 03 01              st b8 D[$r0+0x1] $r3
00006745: b2 5a                 mov b32 $r10 $r5
00006747: b2 0c                 mov b32 $r12 $r0
00006749: 7e 82 62 00           lcall 0x6282
0000674d: b3 a4 00 3d           bra b32 $r10 0x0 ne 0x678a
00006751: bf 44                 ld b32 $r4 D[$r4]
00006753: fe 49 01              mov $r9 $sp
00006756: 90 99 88              add b32 $r9 $r9 0x88
00006759: b5 0a 04              st b32 D[$r0+0x10] $r10
0000675c: 20 0a                 st b8 D[$r0] $r10
0000675e: 35 0a 01              st b8 D[$r0+0x1] $r10
00006761: b5 0a 01              st b32 D[$r0+0x4] $r10
00006764: b5 04 02              st b32 D[$r0+0x8] $r4
00006767: b2 2b                 mov b32 $r11 $r2
00006769: b2 0c                 mov b32 $r12 $r0
0000676b: b5 09 03              st b32 D[$r0+0xc] $r9
0000676e: b2 5a                 mov b32 $r10 $r5
00006770: 7e 82 62 00           lcall 0x6282
00006774: b3 a4 00 16           bra b32 $r10 0x0 ne 0x678a
00006778: b2 5a                 mov b32 $r10 $r5
0000677a: b2 1b                 mov b32 $r11 $r1
0000677c: b2 8c                 mov b32 $r12 $r8
0000677e: 32 3d                 mov b8 $r13 $r3
00006780: 7e 7d 5c 00           lcall 0x5c7d
00006784: 3e 8a 67 00           lbra 0x678a
00006788: 0a 1c               B mov $r10 0x1c
0000678a: fe 49 01            B mov $r9 $sp
0000678d: 90 99 a8              add b32 $r9 $r9 0xa8
00006790: bf 9f                 ld b32 $r15 D[$r9]
00006792: 89 50 5f 00           mov $r9 0x5f50
00006796: bf 99                 ld b32 $r9 D[$r9]
00006798: a6 f9                 cmp b32 $r15 $r9
0000679a: f4 0b 07              bra e 0x67a1
0000679d: 7e 4b 76 00           lcall 0x764b
000067a1: fb 83 88 00         B mpopaddret $r8 0x88

000067a5: f4 30 fc           C  add $sp -0x4
000067a8: 89 50 5f 00           mov $r9 0x5f50
000067ac: f9 02                 mpush $r0
000067ae: bf 99                 ld b32 $r9 D[$r9]
000067b0: fe 4f 01              mov $r15 $sp
000067b3: 90 ff 04              add b32 $r15 $r15 0x4
000067b6: a0 f9                 st b32 D[$r15] $r9
000067b8: 18 a9 04              ld b8 $r9 D[$r10+0x4]
000067bb: 33 90 00 3f           bra b8 $r9 0x0 e 0x67fa
000067bf: b3 b0 00 3b           bra b32 $r11 0x0 e 0x67fa
000067c3: 18 bd 03              ld b8 $r13 D[$r11+0x3]
000067c6: 3f be                 ld b8 $r14 D[$r11]
000067c8: 18 b9 01              ld b8 $r9 D[$r11+0x1]
000067cb: 18 bf 02              ld b8 $r15 D[$r11+0x2]
000067ce: b6 d4 18              shl b32 $r13 0x18
000067d1: f0 e4 ff              and $r14 0xff
000067d4: f0 94 ff              and $r9 0xff
000067d7: f0 f4 ff              and $r15 0xff
000067da: b6 94 08              shl b32 $r9 0x8
000067dd: b6 f4 10              shl b32 $r15 0x10
000067e0: fd 9e 05              or $r9 $r14
000067e3: fd f9 05              or $r15 $r9
000067e6: fd df 05              or $r13 $r15
000067e9: b3 d4 02 11           bra b32 $r13 0x2 ne 0x67fa
000067ed: 3d 94                 clear b8 $r9
000067ef: 35 c9 01              st b8 D[$r12+0x1] $r9
000067f2: 7e 82 62 00           lcall 0x6282
000067f6: 3e fc 67 00           lbra 0x67fc
000067fa: 0a 1c               B mov $r10 0x1c
000067fc: fe 49 01            B mov $r9 $sp
000067ff: 90 99 04              add b32 $r9 $r9 0x4
00006802: bf 9f                 ld b32 $r15 D[$r9]
00006804: 89 50 5f 00           mov $r9 0x5f50
00006808: bf 99                 ld b32 $r9 D[$r9]
0000680a: a6 f9                 cmp b32 $r15 $r9
0000680c: f4 0b 07              bra e 0x6813
0000680f: 7e 4b 76 00           lcall 0x764b
00006813: fb 05 04            B mpopaddret $r0 0x4

00006816: f4 30 a4           C  add $sp -0x5c
00006819: 8f 50 5f 00           mov $r15 0x5f50
0000681d: f9 32                 mpush $r3
0000681f: bf ff                 ld b32 $r15 D[$r15]
00006821: fe 49 01              mov $r9 $sp
00006824: 90 99 68              add b32 $r9 $r9 0x68
00006827: fe 43 01              mov $r3 $sp
0000682a: a0 9f                 st b32 D[$r9] $r15
0000682c: 18 af 04              ld b8 $r15 D[$r10+0x4]
0000682f: 90 33 10              add b32 $r3 $r3 0x10
00006832: bd 94                 clear b32 $r9
00006834: a0 39                 st b32 D[$r3] $r9
00006836: b2 a2                 mov b32 $r2 $r10
00006838: b2 b1                 mov b32 $r1 $r11
0000683a: 33 f9 00 75 01        bra b8 $r15 0x0 e 0x69af
0000683f: b3 b9 00 70 01        bra b32 $r11 0x0 e 0x69af
00006844: 3f bf                 ld b8 $r15 D[$r11]
00006846: 18 b9 01              ld b8 $r9 D[$r11+0x1]
00006849: 18 be 03              ld b8 $r14 D[$r11+0x3]
0000684c: 18 ba 02              ld b8 $r10 D[$r11+0x2]
0000684f: f0 f4 ff              and $r15 0xff
00006852: f0 94 ff              and $r9 0xff
00006855: b6 e4 18              shl b32 $r14 0x18
00006858: b6 94 08              shl b32 $r9 0x8
0000685b: fd 9f 05              or $r9 $r15
0000685e: f0 a4 ff              and $r10 0xff
00006861: b2 3b                 mov b32 $r11 $r3
00006863: b6 a4 10              shl b32 $r10 0x10
00006866: fd a9 05              or $r10 $r9
00006869: ff ea a5              or $r10 $r14 $r10
0000686c: 7e cb 5a 00           lcall 0x5acb
00006870: b3 ad 00 41 01        bra b32 $r10 0x0 ne 0x69b1
00006875: 18 1e 04              ld b8 $r14 D[$r1+0x4]
00006878: 18 19 05              ld b8 $r9 D[$r1+0x5]
0000687b: 18 1f 06              ld b8 $r15 D[$r1+0x6]
0000687e: 18 1d 07              ld b8 $r13 D[$r1+0x7]
00006881: f0 e4 ff              and $r14 0xff
00006884: f0 94 ff              and $r9 0xff
00006887: f0 f4 ff              and $r15 0xff
0000688a: b6 94 08              shl b32 $r9 0x8
0000688d: b6 f4 10              shl b32 $r15 0x10
00006890: fd 9e 05              or $r9 $r14
00006893: b6 d4 18              shl b32 $r13 0x18
00006896: fd f9 05              or $r15 $r9
00006899: ff df b5              or $r11 $r13 $r15
0000689c: f5 0b 13 01           bra e 0x69af
000068a0: 3f 1d                 ld b8 $r13 D[$r1]
000068a2: 18 19 01              ld b8 $r9 D[$r1+0x1]
000068a5: 18 1f 02              ld b8 $r15 D[$r1+0x2]
000068a8: 18 1e 03              ld b8 $r14 D[$r1+0x3]
000068ab: f0 d4 ff              and $r13 0xff
000068ae: f0 94 ff              and $r9 0xff
000068b1: f0 f4 ff              and $r15 0xff
000068b4: b6 94 08              shl b32 $r9 0x8
000068b7: b6 f4 10              shl b32 $r15 0x10
000068ba: fd 9d 05              or $r9 $r13
000068bd: b6 e4 18              shl b32 $r14 0x18
000068c0: fd f9 05              or $r15 $r9
000068c3: fd ef 05              or $r14 $r15
000068c6: b3 ed 02 e9 00        bra b32 $r14 0x2 ne 0x69af
000068cb: 18 1e 48              ld b8 $r14 D[$r1+0x48]
000068ce: 18 19 49              ld b8 $r9 D[$r1+0x49]
000068d1: 18 1f 4a              ld b8 $r15 D[$r1+0x4a]
000068d4: 18 1d 4b              ld b8 $r13 D[$r1+0x4b]
000068d7: bf 3c                 ld b32 $r12 D[$r3]
000068d9: f0 e4 ff              and $r14 0xff
000068dc: f0 94 ff              and $r9 0xff
000068df: f0 f4 ff              and $r15 0xff
000068e2: b6 94 08              shl b32 $r9 0x8
000068e5: b6 f4 10              shl b32 $r15 0x10
000068e8: fd 9e 05              or $r9 $r14
000068eb: b6 d4 18              shl b32 $r13 0x18
000068ee: fd f9 05              or $r15 $r9
000068f1: fd df 05              or $r13 $r15
000068f4: a6 dc                 cmp b32 $r13 $r12
000068f6: f5 0c b9 00           bra a 0x69af
000068fa: b3 d9 00 b5 00        bra b32 $r13 0x0 e 0x69af
000068ff: b9 c9 00              not b32 $r9 $r12
00006902: a6 b9                 cmp b32 $r11 $r9
00006904: f5 0c ab 00           bra a 0x69af
00006908: bc cb 90              add b32 $r9 $r12 $r11
0000690b: 95 9f 18              shr b32 $r15 $r9 0x18
0000690e: 35 19 04              st b8 D[$r1+0x4] $r9
00006911: 35 1f 07              st b8 D[$r1+0x7] $r15
00006914: c7 9f e8              extr $r15 $r9 0x8:0xf
00006917: c7 99 f0              extr $r9 $r9 0x10:0x17
0000691a: 35 1f 05              st b8 D[$r1+0x5] $r15
0000691d: 35 19 06              st b8 D[$r1+0x6] $r9
00006920: b2 2a                 mov b32 $r10 $r2
00006922: b2 1b                 mov b32 $r11 $r1
00006924: 7e bc 63 00           lcall 0x63bc
00006928: b3 ad 00 89 00        bra b32 $r10 0x0 ne 0x69b1
0000692d: bf 3c                 ld b32 $r12 D[$r3]
0000692f: bd b4                 clear b32 $r11
00006931: fe 40 01              mov $r0 $sp
00006934: 90 00 28              add b32 $r0 $r0 0x28
00006937: b2 0a                 mov b32 $r10 $r0
00006939: 7e 41 23 00           lcall 0x2341
0000693d: 18 1f 48              ld b8 $r15 D[$r1+0x48]
00006940: 18 19 49              ld b8 $r9 D[$r1+0x49]
00006943: 18 1e 4b              ld b8 $r14 D[$r1+0x4b]
00006946: 18 1c 4a              ld b8 $r12 D[$r1+0x4a]
00006949: f0 f4 ff              and $r15 0xff
0000694c: f0 94 ff              and $r9 0xff
0000694f: b6 e4 18              shl b32 $r14 0x18
00006952: b6 94 08              shl b32 $r9 0x8
00006955: fd 9f 05              or $r9 $r15
00006958: f0 c4 ff              and $r12 0xff
0000695b: b2 0a                 mov b32 $r10 $r0
0000695d: b6 c4 10              shl b32 $r12 0x10
00006960: 90 1b 08              add b32 $r11 $r1 0x8
00006963: fd c9 05              or $r12 $r9
00006966: ff ec c5              or $r12 $r14 $r12
00006969: 7e 7a 23 00           lcall 0x237a
0000696d: bf 3c                 ld b32 $r12 D[$r3]
0000696f: bd f4                 clear b32 $r15
00006971: 3e 81 69 00           lbra 0x6981
00006975: 3c 0f 98            B ld b8 $r9 D[$r0+$r15]
00006978: f0 96 36              xor $r9 0x36
0000697b: 3c 09 f9              st b8 D[$r0+$r15] $r9
0000697e: 90 ff 01              add b32 $r15 $r15 0x1
00006981: a6 fc               B cmp b32 $r15 $r12
00006983: f4 08 f2              bra b 0x6975
00006986: bd f4                 clear b32 $r15
00006988: fe 49 01              mov $r9 $sp
0000698b: 90 99 14              add b32 $r9 $r9 0x14
0000698e: b5 9f 04              st b32 D[$r9+0x10] $r15
00006991: b5 9f 01              st b32 D[$r9+0x4] $r15
00006994: 20 9f                 st b8 D[$r9] $r15
00006996: 0f 01                 mov $r15 0x1
00006998: b5 9c 02              st b32 D[$r9+0x8] $r12
0000699b: b2 2a                 mov b32 $r10 $r2
0000699d: b2 1b                 mov b32 $r11 $r1
0000699f: b5 90 03              st b32 D[$r9+0xc] $r0
000069a2: b2 9c                 mov b32 $r12 $r9
000069a4: 35 9f 01              st b8 D[$r9+0x1] $r15
000069a7: 7e 82 62 00           lcall 0x6282
000069ab: 3e b1 69 00           lbra 0x69b1
000069af: 0a 1c               B mov $r10 0x1c
000069b1: fe 49 01            B mov $r9 $sp
000069b4: 90 99 68              add b32 $r9 $r9 0x68
000069b7: bf 9f                 ld b32 $r15 D[$r9]
000069b9: 89 50 5f 00           mov $r9 0x5f50
000069bd: bf 99                 ld b32 $r9 D[$r9]
000069bf: a6 f9                 cmp b32 $r15 $r9
000069c1: f4 0b 07              bra e 0x69c8
000069c4: 7e 4b 76 00           lcall 0x764b
000069c8: fb 35 5c            B mpopaddret $r3 0x5c

000069cb: f4 30 fc           C  add $sp -0x4
000069ce: f9 12                 mpush $r1
000069d0: 81 50 5f 00           mov $r1 0x5f50
000069d4: bf 19                 ld b32 $r9 D[$r1]
000069d6: fe 40 01              mov $r0 $sp
000069d9: 8a 4c 82 11           mov $r10 0x11824c
000069dd: 90 00 08              add b32 $r0 $r0 0x8
000069e0: a0 09                 st b32 D[$r0] $r9
000069e2: 7e 5b 26 00           lcall 0x265b
000069e6: bf 0f                 ld b32 $r15 D[$r0]
000069e8: bf 19                 ld b32 $r9 D[$r1]
000069ea: f0 a4 01              and $r10 0x1
000069ed: a6 f9                 cmp b32 $r15 $r9
000069ef: f4 0b 07              bra e 0x69f6
000069f2: 7e 4b 76 00           lcall 0x764b
000069f6: fb 15 04            B mpopaddret $r1 0x4

000069f9: 89 50 5f 00        C  mov $r9 0x5f50
000069fd: bf 99                 ld b32 $r9 D[$r9]
000069ff: f4 30 fc              add $sp -0x4
00006a02: fe 4f 01              mov $r15 $sp
00006a05: a0 f9                 st b32 D[$r15] $r9
00006a07: 33 a0 00 18           bra b8 $r10 0x0 e 0x6a1f
00006a0b: 7e cb 69 00           lcall 0x69cb
00006a0f: 33 a0 01 14           bra b8 $r10 0x1 e 0x6a23
00006a13: 7e 06 6e 00           lcall 0x6e06
00006a17: 7e 8e 6c 00           lcall 0x6c8e
00006a1b: 3e 23 6a 00           lbra 0x6a23
00006a1f: 7e 89 6a 00         B lcall 0x6a89
00006a23: fe 49 01            B mov $r9 $sp
00006a26: bf 9f                 ld b32 $r15 D[$r9]
00006a28: 89 50 5f 00           mov $r9 0x5f50
00006a2c: bf 99                 ld b32 $r9 D[$r9]
00006a2e: a6 f9                 cmp b32 $r15 $r9
00006a30: f4 0b 07              bra e 0x6a37
00006a33: 7e 4b 76 00           lcall 0x764b
00006a37: f4 30 04            B add $sp 0x4
00006a3a: f8 00                 ret

00006a3c: f4 30 fc           C  add $sp -0x4
00006a3f: 8f 50 5f 00           mov $r15 0x5f50
00006a43: f9 02                 mpush $r0
00006a45: bf ff                 ld b32 $r15 D[$r15]
00006a47: fe 49 01              mov $r9 $sp
00006a4a: 90 99 04              add b32 $r9 $r9 0x4
00006a4d: b2 a0                 mov b32 $r0 $r10
00006a4f: a0 9f                 st b32 D[$r9] $r15
00006a51: da 10 43 82 00        mov $r10 0x824310
00006a56: 7e 5b 26 00           lcall 0x265b
00006a5a: bd 94                 clear b32 $r9
00006a5c: f0 a4 ff              and $r10 0xff
00006a5f: 3e 69 6a 00           lbra 0x6a69
00006a63: 90 99 01            B add b32 $r9 $r9 0x1
00006a66: b6 a5 01              shr b32 $r10 0x1
00006a69: b3 a4 00 fa         B bra b32 $r10 0x0 ne 0x6a63
00006a6d: a0 09                 st b32 D[$r0] $r9
00006a6f: fe 49 01              mov $r9 $sp
00006a72: 90 99 04              add b32 $r9 $r9 0x4
00006a75: bf 9f                 ld b32 $r15 D[$r9]
00006a77: 89 50 5f 00           mov $r9 0x5f50
00006a7b: bf 99                 ld b32 $r9 D[$r9]
00006a7d: a6 f9                 cmp b32 $r15 $r9
00006a7f: f4 0b 07              bra e 0x6a86
00006a82: 7e 4b 76 00           lcall 0x764b
00006a86: fb 05 04            B mpopaddret $r0 0x4

00006a89: f4 30 f0           C  add $sp -0x10
00006a8c: 89 50 5f 00           mov $r9 0x5f50
00006a90: f9 42                 mpush $r4
00006a92: bf 99                 ld b32 $r9 D[$r9]
00006a94: fe 4f 01              mov $r15 $sp
00006a97: 90 ff 20              add b32 $r15 $r15 0x20
00006a9a: 8a 4c 82 11           mov $r10 0x11824c
00006a9e: a0 f9                 st b32 D[$r15] $r9
00006aa0: 7e 5b 26 00           lcall 0x265b
00006aa4: b2 a3                 mov b32 $r3 $r10
00006aa6: c4 a9 01              and $r9 $r10 0x1
00006aa9: 33 99 00 cb 01        bra b8 $r9 0x0 e 0x6c74
00006aae: 8a 50 82 11           mov $r10 0x118250
00006ab2: 7e 5b 26 00           lcall 0x265b
00006ab6: 01 f3                 mov $r1 -0xd
00006ab8: b2 a0                 mov b32 $r0 $r10
00006aba: 8a 58 66 13           mov $r10 0x136658
00006abe: 7e 5b 26 00           lcall 0x265b
00006ac2: ff a1 94              and $r9 $r10 $r1
00006ac5: c7 0b 29              extr $r11 $r0 0x9:0xa
00006ac8: b6 b4 02              shl b32 $r11 0x2
00006acb: fd b9 05              or $r11 $r9
00006ace: e7 39 0d 01           extr $r9 $r3 0xd:0x15
00006ad2: b6 94 04              shl b32 $r9 0x4
00006ad5: 42 0f e0              mov $r2 -0x1ff1
00006ad8: 8a 58 66 13           mov $r10 0x136658
00006adc: fd b2 04              and $r11 $r2
00006adf: fd b9 05              or $r11 $r9
00006ae2: 7e 6f 25 00           lcall 0x256f
00006ae6: 8a 58 6e 13           mov $r10 0x136e58
00006aea: 7e 5b 26 00           lcall 0x265b
00006aee: c7 09 2b              extr $r9 $r0 0xb:0xc
00006af1: fd a1 04              and $r10 $r1
00006af4: b6 94 02              shl b32 $r9 0x2
00006af7: fd 9a 05              or $r9 $r10
00006afa: fd 92 04              and $r9 $r2
00006afd: 8a 58 6e 13           mov $r10 0x136e58
00006b01: e7 3b 16 01           extr $r11 $r3 0x16:0x1e
00006b05: b6 b4 04              shl b32 $r11 0x4
00006b08: ff 9b b5              or $r11 $r9 $r11
00006b0b: 7e 6f 25 00           lcall 0x256f
00006b0f: 8a 58 64 13           mov $r10 0x136458
00006b13: 7e 5b 26 00           lcall 0x265b
00006b17: ff a1 94              and $r9 $r10 $r1
00006b1a: e4 0b ff 01           and $r11 $r0 0x1ff
00006b1e: 8a 58 64 13           mov $r10 0x136458
00006b22: b6 b4 04              shl b32 $r11 0x4
00006b25: c7 00 2d              extr $r0 $r0 0xd:0xe
00006b28: b6 04 02              shl b32 $r0 0x2
00006b2b: fd 09 05              or $r0 $r9
00006b2e: fd 02 04              and $r0 $r2
00006b31: ff 0b b5              or $r11 $r0 $r11
00006b34: 7e 6f 25 00           lcall 0x256f
00006b38: bd 94                 clear b32 $r9
00006b3a: fe 40 01              mov $r0 $sp
00006b3d: 8a 00 66 13           mov $r10 0x136600
00006b41: 90 00 1c              add b32 $r0 $r0 0x1c
00006b44: a0 09                 st b32 D[$r0] $r9
00006b46: 7e 5b 26 00           lcall 0x265b
00006b4a: b2 04                 mov b32 $r4 $r0
00006b4c: b2 a1                 mov b32 $r1 $r10
00006b4e: 80 00 00 0a           mov $r0 0xa0000
00006b52: fe 4a 01              mov $r10 $sp
00006b55: 90 aa 14              add b32 $r10 $r10 0x14
00006b58: b2 a2                 mov b32 $r2 $r10
00006b5a: 7e 2e 24 00           lcall 0x242e
00006b5e: 3e 8c 6b 00           lbra 0x6b8c
00006b62: bf 2b               B ld b32 $r11 D[$r2]
00006b64: 98 2c 01              ld b32 $r12 D[$r2+0x4]
00006b67: 8a a0 86 01           mov $r10 0x186a0
00006b6b: b2 4d                 mov b32 $r13 $r4
00006b6d: 7e e8 23 00           lcall 0x23e8
00006b71: b3 a4 04 11           bra b32 $r10 0x4 ne 0x6b82
00006b75: 4a a6 00              mov $r10 0xa6
00006b78: 7e b5 31 00           lcall 0x31b5
00006b7c: f8 02                 exit
00006b7e: 3e 92 6b 00           lbra 0x6b92
00006b82: 8a 00 66 13         B mov $r10 0x136600
00006b86: 7e 5b 26 00           lcall 0x265b
00006b8a: b2 a1                 mov b32 $r1 $r10
00006b8c: ff 10 94            B and $r9 $r1 $r0
00006b8f: f4 0b d3              bra e 0x6b62
00006b92: bd 94               B clear b32 $r9
00006b94: fe 40 01              mov $r0 $sp
00006b97: 8a 00 6e 13           mov $r10 0x136e00
00006b9b: 90 00 1c              add b32 $r0 $r0 0x1c
00006b9e: a0 09                 st b32 D[$r0] $r9
00006ba0: 7e 5b 26 00           lcall 0x265b
00006ba4: b2 04                 mov b32 $r4 $r0
00006ba6: b2 a1                 mov b32 $r1 $r10
00006ba8: 80 00 00 0a           mov $r0 0xa0000
00006bac: fe 4a 01              mov $r10 $sp
00006baf: 90 aa 14              add b32 $r10 $r10 0x14
00006bb2: b2 a2                 mov b32 $r2 $r10
00006bb4: 7e 2e 24 00           lcall 0x242e
00006bb8: 3e e6 6b 00           lbra 0x6be6
00006bbc: bf 2b               B ld b32 $r11 D[$r2]
00006bbe: 98 2c 01              ld b32 $r12 D[$r2+0x4]
00006bc1: 8a a0 86 01           mov $r10 0x186a0
00006bc5: b2 4d                 mov b32 $r13 $r4
00006bc7: 7e e8 23 00           lcall 0x23e8
00006bcb: b3 a4 04 11           bra b32 $r10 0x4 ne 0x6bdc
00006bcf: 4a a6 00              mov $r10 0xa6
00006bd2: 7e b5 31 00           lcall 0x31b5
00006bd6: f8 02                 exit
00006bd8: 3e ec 6b 00           lbra 0x6bec
00006bdc: 8a 00 6e 13         B mov $r10 0x136e00
00006be0: 7e 5b 26 00           lcall 0x265b
00006be4: b2 a1                 mov b32 $r1 $r10
00006be6: ff 10 94            B and $r9 $r1 $r0
00006be9: f4 0b d3              bra e 0x6bbc
00006bec: bd 94               B clear b32 $r9
00006bee: fe 40 01              mov $r0 $sp
00006bf1: 8a 00 64 13           mov $r10 0x136400
00006bf5: 90 00 1c              add b32 $r0 $r0 0x1c
00006bf8: a0 09                 st b32 D[$r0] $r9
00006bfa: 7e 5b 26 00           lcall 0x265b
00006bfe: b2 04                 mov b32 $r4 $r0
00006c00: b2 a1                 mov b32 $r1 $r10
00006c02: 80 00 00 0a           mov $r0 0xa0000
00006c06: fe 4a 01              mov $r10 $sp
00006c09: 90 aa 14              add b32 $r10 $r10 0x14
00006c0c: b2 a2                 mov b32 $r2 $r10
00006c0e: 7e 2e 24 00           lcall 0x242e
00006c12: 3e 40 6c 00           lbra 0x6c40
00006c16: bf 2b               B ld b32 $r11 D[$r2]
00006c18: 98 2c 01              ld b32 $r12 D[$r2+0x4]
00006c1b: 8a a0 86 01           mov $r10 0x186a0
00006c1f: b2 4d                 mov b32 $r13 $r4
00006c21: 7e e8 23 00           lcall 0x23e8
00006c25: b3 a4 04 11           bra b32 $r10 0x4 ne 0x6c36
00006c29: 4a a6 00              mov $r10 0xa6
00006c2c: 7e b5 31 00           lcall 0x31b5
00006c30: f8 02                 exit
00006c32: 3e 46 6c 00           lbra 0x6c46
00006c36: 8a 00 64 13         B mov $r10 0x136400
00006c3a: 7e 5b 26 00           lcall 0x265b
00006c3e: b2 a1                 mov b32 $r1 $r10
00006c40: ff 10 94            B and $r9 $r1 $r0
00006c43: f4 0b d3              bra e 0x6c16
00006c46: e7 3b 61 01         B extr $r11 $r3 0x1:0xc
00006c4a: 8a 14 04 02           mov $r10 0x20414
00006c4e: 7e 6f 25 00           lcall 0x256f
00006c52: 8a 3c 03 02           mov $r10 0x2033c
00006c56: 0b 01                 mov $r11 0x1
00006c58: 7e 6f 25 00           lcall 0x256f
00006c5c: 7e 96 74 00           lcall 0x7496
00006c60: 8a 4c 82 11           mov $r10 0x11824c
00006c64: bd b4                 clear b32 $r11
00006c66: 7e 6f 25 00           lcall 0x256f
00006c6a: 8a 50 82 11           mov $r10 0x118250
00006c6e: bd b4                 clear b32 $r11
00006c70: 7e 6f 25 00           lcall 0x256f
00006c74: fe 49 01            B mov $r9 $sp
00006c77: 90 99 20              add b32 $r9 $r9 0x20
00006c7a: bf 9f                 ld b32 $r15 D[$r9]
00006c7c: 89 50 5f 00           mov $r9 0x5f50
00006c80: bf 99                 ld b32 $r9 D[$r9]
00006c82: a6 f9                 cmp b32 $r15 $r9
00006c84: f4 0b 07              bra e 0x6c8b
00006c87: 7e 4b 76 00           lcall 0x764b
00006c8b: fb 45 10            B mpopaddret $r4 0x10

00006c8e: f4 30 e4           C  add $sp -0x1c
00006c91: 8f 50 5f 00           mov $r15 0x5f50
00006c95: f9 22                 mpush $r2
00006c97: bf ff                 ld b32 $r15 D[$r15]
00006c99: fe 49 01              mov $r9 $sp
00006c9c: 90 99 24              add b32 $r9 $r9 0x24
00006c9f: fe 4a 01              mov $r10 $sp
00006ca2: a0 9f                 st b32 D[$r9] $r15
00006ca4: bd f4                 clear b32 $r15
00006ca6: 92 99 10              sub b32 $r9 $r9 0x10
00006ca9: fe 4b 01              mov $r11 $sp
00006cac: fe 4c 01              mov $r12 $sp
00006caf: fe 4d 01              mov $r13 $sp
00006cb2: a0 9f                 st b32 D[$r9] $r15
00006cb4: 90 aa 18              add b32 $r10 $r10 0x18
00006cb7: 90 bb 22              add b32 $r11 $r11 0x22
00006cba: 90 cc 20              add b32 $r12 $r12 0x20
00006cbd: 90 dd 1e              add b32 $r13 $r13 0x1e
00006cc0: 7e 44 74 00           lcall 0x7444
00006cc4: b3 a0 00 0d           bra b32 $r10 0x0 e 0x6cd1
00006cc8: 4a a7 00              mov $r10 0xa7
00006ccb: 7e b5 31 00           lcall 0x31b5
00006ccf: f8 02                 exit
00006cd1: 7e 64 75 00         B lcall 0x7564
00006cd5: fe 49 01              mov $r9 $sp
00006cd8: 90 99 18              add b32 $r9 $r9 0x18
00006cdb: bf 9b                 ld b32 $r11 D[$r9]
00006cdd: 8a 14 04 02           mov $r10 0x20414
00006ce1: fe 40 01              mov $r0 $sp
00006ce4: 90 00 0c              add b32 $r0 $r0 0xc
00006ce7: 7e 6f 25 00           lcall 0x256f
00006ceb: 8a 3c 03 02           mov $r10 0x2033c
00006cef: 0b 01                 mov $r11 0x1
00006cf1: 7e 6f 25 00           lcall 0x256f
00006cf5: b2 0a                 mov b32 $r10 $r0
00006cf7: b2 01                 mov b32 $r1 $r0
00006cf9: 7e 2e 24 00           lcall 0x242e
00006cfd: fe 40 01              mov $r0 $sp
00006d00: 90 00 14              add b32 $r0 $r0 0x14
00006d03: bf 1b               B ld b32 $r11 D[$r1]
00006d05: 98 1c 01              ld b32 $r12 D[$r1+0x4]
00006d08: 8a 48 e8 01           mov $r10 0x1e848
00006d0c: b2 0d                 mov b32 $r13 $r0
00006d0e: 7e e8 23 00           lcall 0x23e8
00006d12: b3 a4 04 f1           bra b32 $r10 0x4 ne 0x6d03
00006d16: 8a 78 71 13           mov $r10 0x137178
00006d1a: 7e 5b 26 00           lcall 0x265b
00006d1e: b2 a1                 mov b32 $r1 $r10
00006d20: 8a 04 66 13           mov $r10 0x136604
00006d24: 7e 5b 26 00           lcall 0x265b
00006d28: fe 49 01              mov $r9 $sp
00006d2b: 90 99 22              add b32 $r9 $r9 0x22
00006d2e: 7f 9f                 ld b16 $r15 D[$r9]
00006d30: f0 14 03              and $r1 0x3
00006d33: c4 a9 3f              and $r9 $r10 0x3f
00006d36: 90 11 01              add b32 $r1 $r1 0x1
00006d39: 42 2a 03              mov $r2 0x32a
00006d3c: ff 21 2c              div $r2 $r2 $r1
00006d3f: ff 29 9c              div $r9 $r2 $r9
00006d42: c7 a0 b0              extr $r0 $r10 0x10:0x15
00006d45: 8a 58 66 13           mov $r10 0x136658
00006d49: fd 0f 00              mulu $r0 $r15
00006d4c: ff 09 0c              div $r0 $r0 $r9
00006d4f: 7e 5b 26 00           lcall 0x265b
00006d53: 41 0f e0              mov $r1 -0x1ff1
00006d56: c5 ab 0c              or $r11 $r10 0xc
00006d59: f1 04 ff 01           and $r0 0x1ff
00006d5d: 8a 58 66 13           mov $r10 0x136658
00006d61: b6 04 04              shl b32 $r0 0x4
00006d64: fd b1 04              and $r11 $r1
00006d67: ff 0b b5              or $r11 $r0 $r11
00006d6a: 7e 6f 25 00           lcall 0x256f
00006d6e: 8a 04 6e 13           mov $r10 0x136e04
00006d72: 7e 5b 26 00           lcall 0x265b
00006d76: fe 49 01              mov $r9 $sp
00006d79: 90 99 20              add b32 $r9 $r9 0x20
00006d7c: 7f 9f                 ld b16 $r15 D[$r9]
00006d7e: c4 a9 3f              and $r9 $r10 0x3f
00006d81: ff 29 9c              div $r9 $r2 $r9
00006d84: c7 a0 b0              extr $r0 $r10 0x10:0x15
00006d87: 8a 58 6e 13           mov $r10 0x136e58
00006d8b: fd 0f 00              mulu $r0 $r15
00006d8e: ff 09 0c              div $r0 $r0 $r9
00006d91: 7e 5b 26 00           lcall 0x265b
00006d95: f1 04 ff 01           and $r0 0x1ff
00006d99: c5 ab 0c              or $r11 $r10 0xc
00006d9c: b6 04 04              shl b32 $r0 0x4
00006d9f: 8a 58 6e 13           mov $r10 0x136e58
00006da3: fd b1 04              and $r11 $r1
00006da6: ff 0b b5              or $r11 $r0 $r11
00006da9: 7e 6f 25 00           lcall 0x256f
00006dad: 8a 04 64 13           mov $r10 0x136404
00006db1: 7e 5b 26 00           lcall 0x265b
00006db5: fe 49 01              mov $r9 $sp
00006db8: 90 99 1e              add b32 $r9 $r9 0x1e
00006dbb: 7f 9f                 ld b16 $r15 D[$r9]
00006dbd: c4 a9 3f              and $r9 $r10 0x3f
00006dc0: c7 a0 b0              extr $r0 $r10 0x10:0x15
00006dc3: ff 29 2c              div $r2 $r2 $r9
00006dc6: fd 0f 00              mulu $r0 $r15
00006dc9: 8a 58 64 13           mov $r10 0x136458
00006dcd: 7e 5b 26 00           lcall 0x265b
00006dd1: ff 02 0c              div $r0 $r0 $r2
00006dd4: c5 ab 0c              or $r11 $r10 0xc
00006dd7: f1 04 ff 01           and $r0 0x1ff
00006ddb: fd b1 04              and $r11 $r1
00006dde: b6 04 04              shl b32 $r0 0x4
00006de1: 8a 58 64 13           mov $r10 0x136458
00006de5: ff 0b b5              or $r11 $r0 $r11
00006de8: 7e 6f 25 00           lcall 0x256f
00006dec: fe 49 01              mov $r9 $sp
00006def: 90 99 24              add b32 $r9 $r9 0x24
00006df2: bf 9f                 ld b32 $r15 D[$r9]
00006df4: 89 50 5f 00           mov $r9 0x5f50
00006df8: bf 99                 ld b32 $r9 D[$r9]
00006dfa: a6 f9                 cmp b32 $r15 $r9
00006dfc: f4 0b 07              bra e 0x6e03
00006dff: 7e 4b 76 00           lcall 0x764b
00006e03: fb 25 1c            B mpopaddret $r2 0x1c

00006e06: f4 30 fc           C  add $sp -0x4
00006e09: f9 52                 mpush $r5
00006e0b: 85 50 5f 00           mov $r5 0x5f50
00006e0f: bf 59                 ld b32 $r9 D[$r5]
00006e11: fe 44 01              mov $r4 $sp
00006e14: 90 44 18              add b32 $r4 $r4 0x18
00006e17: a0 49                 st b32 D[$r4] $r9
00006e19: 7e c3 75 00           lcall 0x75c3
00006e1d: 8a 14 04 02           mov $r10 0x20414
00006e21: 7e 5b 26 00           lcall 0x265b
00006e25: b2 a0                 mov b32 $r0 $r10
00006e27: 8a 58 66 13           mov $r10 0x136658
00006e2b: 7e 5b 26 00           lcall 0x265b
00006e2f: b2 a1                 mov b32 $r1 $r10
00006e31: 8a 58 6e 13           mov $r10 0x136e58
00006e35: 7e 5b 26 00           lcall 0x265b
00006e39: b2 a2                 mov b32 $r2 $r10
00006e3b: 8a 58 64 13           mov $r10 0x136458
00006e3f: 7e 5b 26 00           lcall 0x265b
00006e43: e7 19 04 01           extr $r9 $r1 0x4:0xc
00006e47: b6 94 0d              shl b32 $r9 0xd
00006e4a: b2 a3                 mov b32 $r3 $r10
00006e4c: e7 2b 04 01           extr $r11 $r2 0x4:0xc
00006e50: 8a 4c 82 11           mov $r10 0x11824c
00006e54: f1 04 ff 0f           and $r0 0xfff
00006e58: b6 b4 16              shl b32 $r11 0x16
00006e5b: bc 00 00              add b32 $r0 $r0 $r0
00006e5e: f0 05 01              or $r0 0x1
00006e61: fd 09 05              or $r0 $r9
00006e64: ff 0b b5              or $r11 $r0 $r11
00006e67: 7e 6f 25 00           lcall 0x256f
00006e6b: c7 3b 22              extr $r11 $r3 0x2:0x3
00006e6e: c7 11 22              extr $r1 $r1 0x2:0x3
00006e71: c7 22 22              extr $r2 $r2 0x2:0x3
00006e74: b6 14 09              shl b32 $r1 0x9
00006e77: b6 24 0b              shl b32 $r2 0xb
00006e7a: b6 b4 0d              shl b32 $r11 0xd
00006e7d: e7 33 04 01           extr $r3 $r3 0x4:0xc
00006e81: 8a 50 82 11           mov $r10 0x118250
00006e85: fd 13 05              or $r1 $r3
00006e88: fd 12 05              or $r1 $r2
00006e8b: ff 1b b5              or $r11 $r1 $r11
00006e8e: 7e 6f 25 00           lcall 0x256f
00006e92: bf 4f                 ld b32 $r15 D[$r4]
00006e94: bf 59                 ld b32 $r9 D[$r5]
00006e96: a6 f9                 cmp b32 $r15 $r9
00006e98: f4 0b 07              bra e 0x6e9f
00006e9b: 7e 4b 76 00           lcall 0x764b
00006e9f: fb 55 04            B mpopaddret $r5 0x4

00006ea2: f4 30 f0           C  add $sp -0x10
00006ea5: 8f 50 5f 00           mov $r15 0x5f50
00006ea9: f9 12                 mpush $r1
00006eab: bf ff                 ld b32 $r15 D[$r15]
00006ead: fe 49 01              mov $r9 $sp
00006eb0: 90 99 14              add b32 $r9 $r9 0x14
00006eb3: fe 40 01              mov $r0 $sp
00006eb6: a0 9f                 st b32 D[$r9] $r15
00006eb8: 90 00 08              add b32 $r0 $r0 0x8
00006ebb: b2 0a                 mov b32 $r10 $r0
00006ebd: 7e 2e 24 00           lcall 0x242e
00006ec1: fe 41 01              mov $r1 $sp
00006ec4: 8a f4 00 11           mov $r10 0x1100f4
00006ec8: 90 11 10              add b32 $r1 $r1 0x10
00006ecb: 3e e7 6e 00           lbra 0x6ee7
00006ecf: bf 0b               B ld b32 $r11 D[$r0]
00006ed1: 98 0c 01              ld b32 $r12 D[$r0+0x4]
00006ed4: da 00 e1 f5 05        mov $r10 0x5f5e100
00006ed9: b2 1d                 mov b32 $r13 $r1
00006edb: 7e e8 23 00           lcall 0x23e8
00006edf: b3 a4 00 15           bra b32 $r10 0x0 ne 0x6ef4
00006ee3: 8a f4 00 11           mov $r10 0x1100f4
00006ee7: 7e 5b 26 00         B lcall 0x265b
00006eeb: e4 a9 00 10           and $r9 $r10 0x1000
00006eef: f4 1b e0              bra ne 0x6ecf
00006ef2: bd a4                 clear b32 $r10
00006ef4: fe 49 01            B mov $r9 $sp
00006ef7: 90 99 14              add b32 $r9 $r9 0x14
00006efa: bf 9f                 ld b32 $r15 D[$r9]
00006efc: 89 50 5f 00           mov $r9 0x5f50
00006f00: bf 99                 ld b32 $r9 D[$r9]
00006f02: a6 f9                 cmp b32 $r15 $r9
00006f04: f4 0b 07              bra e 0x6f0b
00006f07: 7e 4b 76 00           lcall 0x764b
00006f0b: fb 15 10            B mpopaddret $r1 0x10

00006f0e: 89 50 5f 00        C  mov $r9 0x5f50
00006f12: bf 99                 ld b32 $r9 D[$r9]
00006f14: f4 30 fc              add $sp -0x4
00006f17: fe 4f 01              mov $r15 $sp
00006f1a: 4b 10 01              mov $r11 0x110
00006f1d: a0 f9                 st b32 D[$r15] $r9
00006f1f: 33 a4 00 06           bra b8 $r10 0x0 ne 0x6f25
00006f23: bd b4                 clear b32 $r11
00006f25: 8a 68 16 11         B mov $r10 0x111668
00006f29: 7e 6f 25 00           lcall 0x256f
00006f2d: fe 49 01              mov $r9 $sp
00006f30: bf 9f                 ld b32 $r15 D[$r9]
00006f32: 89 50 5f 00           mov $r9 0x5f50
00006f36: bf 99                 ld b32 $r9 D[$r9]
00006f38: bd a4                 clear b32 $r10
00006f3a: a6 f9                 cmp b32 $r15 $r9
00006f3c: f4 0b 07              bra e 0x6f43
00006f3f: 7e 4b 76 00           lcall 0x764b
00006f43: f4 30 04            B add $sp 0x4
00006f46: f8 00                 ret

00006f48: f4 30 fc           C  add $sp -0x4
00006f4b: f9 42                 mpush $r4
00006f4d: 83 50 5f 00           mov $r3 0x5f50
00006f51: bf 39                 ld b32 $r9 D[$r3]
00006f53: fe 42 01              mov $r2 $sp
00006f56: 90 22 14              add b32 $r2 $r2 0x14
00006f59: b2 b0                 mov b32 $r0 $r11
00006f5b: a0 29                 st b32 D[$r2] $r9
00006f5d: 98 bc 24              ld b32 $r12 D[$r11+0x90]
00006f60: 98 bd 25              ld b32 $r13 D[$r11+0x94]
00006f63: 98 be 0c              ld b32 $r14 D[$r11+0x30]
00006f66: 98 bf 0d              ld b32 $r15 D[$r11+0x34]
00006f69: bc ec e0              add b32 $r14 $r14 $r12
00006f6c: bc fd f1              adc b32 $r15 $r15 $r13
00006f6f: b6 e5 08              shr b32 $r14 0x8
00006f72: 95 f1 08              shr b32 $r1 $r15 0x8
00006f75: 94 fb 18              shl b32 $r11 $r15 0x18
00006f78: b2 a4                 mov b32 $r4 $r10
00006f7a: fd be 05              or $r11 $r14
00006f7d: 8a 78 16 11           mov $r10 0x111678
00006f81: 7e 6f 25 00           lcall 0x256f
00006f85: b2 1b                 mov b32 $r11 $r1
00006f87: 8a 7c 16 11           mov $r10 0x11167c
00006f8b: 7e 6f 25 00           lcall 0x256f
00006f8f: 98 0c 24              ld b32 $r12 D[$r0+0x90]
00006f92: 98 0d 25              ld b32 $r13 D[$r0+0x94]
00006f95: 98 0e 0e              ld b32 $r14 D[$r0+0x38]
00006f98: 98 0f 0f              ld b32 $r15 D[$r0+0x3c]
00006f9b: bc ec e0              add b32 $r14 $r14 $r12
00006f9e: bc fd f1              adc b32 $r15 $r15 $r13
00006fa1: b6 e5 08              shr b32 $r14 0x8
00006fa4: 95 f1 08              shr b32 $r1 $r15 0x8
00006fa7: 94 fb 18              shl b32 $r11 $r15 0x18
00006faa: 8a 80 16 11           mov $r10 0x111680
00006fae: fd be 05              or $r11 $r14
00006fb1: 7e 6f 25 00           lcall 0x256f
00006fb5: b2 1b                 mov b32 $r11 $r1
00006fb7: 8a 84 16 11           mov $r10 0x111684
00006fbb: 7e 6f 25 00           lcall 0x256f
00006fbf: 98 0e 24              ld b32 $r14 D[$r0+0x90]
00006fc2: 98 0f 25              ld b32 $r15 D[$r0+0x94]
00006fc5: 98 01 11              ld b32 $r1 D[$r0+0x44]
00006fc8: 98 00 10              ld b32 $r0 D[$r0+0x40]
00006fcb: bc 0e 00              add b32 $r0 $r0 $r14
00006fce: bc 1f 11              adc b32 $r1 $r1 $r15
00006fd1: 94 19 18              shl b32 $r9 $r1 0x18
00006fd4: 95 1b 08              shr b32 $r11 $r1 0x8
00006fd7: 8a 74 16 11           mov $r10 0x111674
00006fdb: b6 05 08              shr b32 $r0 0x8
00006fde: ff 90 05              or $r0 $r9 $r0
00006fe1: 7e 6f 25 00           lcall 0x256f
00006fe5: b2 0b                 mov b32 $r11 $r0
00006fe7: 8a 70 16 11           mov $r10 0x111670
00006feb: 7e 6f 25 00           lcall 0x256f
00006fef: b2 4b                 mov b32 $r11 $r4
00006ff1: 8a 94 16 11           mov $r10 0x111694
00006ff5: 7e 6f 25 00           lcall 0x256f
00006ff9: 8a 6c 16 11           mov $r10 0x11166c
00006ffd: db 00 00 00 80        mov $r11 0x80000000
00007002: 7e 6f 25 00           lcall 0x256f
00007006: bf 2f                 ld b32 $r15 D[$r2]
00007008: bf 39                 ld b32 $r9 D[$r3]
0000700a: bd a4                 clear b32 $r10
0000700c: a6 f9                 cmp b32 $r15 $r9
0000700e: f4 0b 07              bra e 0x7015
00007011: 7e 4b 76 00           lcall 0x764b
00007015: fb 45 04            B mpopaddret $r4 0x4

00007018: f4 30 fc           C  add $sp -0x4
0000701b: f9 12                 mpush $r1
0000701d: 81 50 5f 00           mov $r1 0x5f50
00007021: bf 19                 ld b32 $r9 D[$r1]
00007023: 8a 64 16 11           mov $r10 0x111664
00007027: 0b 8f                 mov $r11 -0x71
00007029: fe 40 01              mov $r0 $sp
0000702c: 90 00 08              add b32 $r0 $r0 0x8
0000702f: a0 09                 st b32 D[$r0] $r9
00007031: 7e 6f 25 00           lcall 0x256f
00007035: 8a 9c 0b 11           mov $r10 0x110b9c
00007039: 0b 8f                 mov $r11 -0x71
0000703b: 7e 6f 25 00           lcall 0x256f
0000703f: 8a a0 0b 11           mov $r10 0x110ba0
00007043: 0b 8f                 mov $r11 -0x71
00007045: 7e 6f 25 00           lcall 0x256f
00007049: bf 0f                 ld b32 $r15 D[$r0]
0000704b: bf 19                 ld b32 $r9 D[$r1]
0000704d: bd a4                 clear b32 $r10
0000704f: a6 f9                 cmp b32 $r15 $r9
00007051: f4 0b 07              bra e 0x7058
00007054: 7e 4b 76 00           lcall 0x764b
00007058: fb 15 04            B mpopaddret $r1 0x4

0000705b: f4 30 f0           C  add $sp -0x10
0000705e: 89 50 5f 00           mov $r9 0x5f50
00007062: f9 12                 mpush $r1
00007064: bf 99                 ld b32 $r9 D[$r9]
00007066: fe 4f 01              mov $r15 $sp
00007069: 90 ff 14              add b32 $r15 $r15 0x14
0000706c: 8a 68 16 11           mov $r10 0x111668
00007070: a0 f9                 st b32 D[$r15] $r9
00007072: 4b 11 01              mov $r11 0x111
00007075: 7e 6f 25 00           lcall 0x256f
00007079: 0b 01                 mov $r11 0x1
0000707b: 8a 88 13 11           mov $r10 0x111388
0000707f: 7e 6f 25 00           lcall 0x256f
00007083: fe 40 01              mov $r0 $sp
00007086: 90 00 08              add b32 $r0 $r0 0x8
00007089: b2 0a                 mov b32 $r10 $r0
0000708b: 7e 2e 24 00           lcall 0x242e
0000708f: fe 41 01              mov $r1 $sp
00007092: 8a f4 00 11           mov $r10 0x1100f4
00007096: 90 11 10              add b32 $r1 $r1 0x10
00007099: 3e b5 70 00           lbra 0x70b5
0000709d: bf 0b               B ld b32 $r11 D[$r0]
0000709f: 98 0c 01              ld b32 $r12 D[$r0+0x4]
000070a2: da 00 e1 f5 05        mov $r10 0x5f5e100
000070a7: b2 1d                 mov b32 $r13 $r1
000070a9: 7e e8 23 00           lcall 0x23e8
000070ad: b3 a4 00 13           bra b32 $r10 0x0 ne 0x70c0
000070b1: 8a f4 00 11           mov $r10 0x1100f4
000070b5: 7e 5b 26 00         B lcall 0x265b
000070b9: e4 a9 00 20           and $r9 $r10 0x2000
000070bd: f4 1b e0              bra ne 0x709d
000070c0: fe 49 01            B mov $r9 $sp
000070c3: 90 99 14              add b32 $r9 $r9 0x14
000070c6: bf 9f                 ld b32 $r15 D[$r9]
000070c8: 89 50 5f 00           mov $r9 0x5f50
000070cc: bf 99                 ld b32 $r9 D[$r9]
000070ce: a6 f9                 cmp b32 $r15 $r9
000070d0: f4 0b 07              bra e 0x70d7
000070d3: 7e 4b 76 00           lcall 0x764b
000070d7: fb 15 10            B mpopaddret $r1 0x10

000070da: f4 30 fc           C  add $sp -0x4
000070dd: 8f 50 5f 00           mov $r15 0x5f50
000070e1: f9 02                 mpush $r0
000070e3: bf ff                 ld b32 $r15 D[$r15]
000070e5: fe 49 01              mov $r9 $sp
000070e8: 90 99 04              add b32 $r9 $r9 0x4
000070eb: b2 b0                 mov b32 $r0 $r11
000070ed: a0 9f                 st b32 D[$r9] $r15
000070ef: b3 b0 00 20           bra b32 $r11 0x0 e 0x710f
000070f3: b0 a6 03              cmp b32 $r10 0x3
000070f6: f4 0c 19              bra a 0x710f
000070f9: 89 c5 60 04           mov $r9 0x460c5
000070fd: bc a9 a0              add b32 $r10 $r10 $r9
00007100: b6 a4 02              shl b32 $r10 0x2
00007103: 7e 5b 26 00           lcall 0x265b
00007107: a0 0a                 st b32 D[$r0] $r10
00007109: bd a4                 clear b32 $r10
0000710b: 3e 11 71 00           lbra 0x7111
0000710f: 0a 1c               B mov $r10 0x1c
00007111: fe 49 01            B mov $r9 $sp
00007114: 90 99 04              add b32 $r9 $r9 0x4
00007117: bf 9f                 ld b32 $r15 D[$r9]
00007119: 89 50 5f 00           mov $r9 0x5f50
0000711d: bf 99                 ld b32 $r9 D[$r9]
0000711f: a6 f9                 cmp b32 $r15 $r9
00007121: f4 0b 07              bra e 0x7128
00007124: 7e 4b 76 00           lcall 0x764b
00007128: fb 05 04            B mpopaddret $r0 0x4

0000712b: f4 30 fc           C  add $sp -0x4
0000712e: 8f 50 5f 00           mov $r15 0x5f50
00007132: f9 12                 mpush $r1
00007134: bf ff                 ld b32 $r15 D[$r15]
00007136: fe 49 01              mov $r9 $sp
00007139: 90 99 08              add b32 $r9 $r9 0x8
0000713c: b2 b0                 mov b32 $r0 $r11
0000713e: b2 a1                 mov b32 $r1 $r10
00007140: a0 9f                 st b32 D[$r9] $r15
00007142: 7e 5b 26 00           lcall 0x265b
00007146: b3 00 00 06           bra b32 $r0 0x0 e 0x714c
0000714a: a0 0a                 st b32 D[$r0] $r10
0000714c: e4 a9 00 40         B and $r9 $r10 0x4000
00007150: 0e 6f                 mov $r14 0x6f
00007152: f4 0b 13              bra e 0x7165
00007155: e4 ab 0f 05           and $r11 $r10 0x50f
00007159: b2 1a                 mov b32 $r10 $r1
0000715b: f1 b5 80 4a           or $r11 0x4a80
0000715f: 7e 6f 25 00           lcall 0x256f
00007163: bd e4                 clear b32 $r14
00007165: fe 49 01            B mov $r9 $sp
00007168: 90 99 08              add b32 $r9 $r9 0x8
0000716b: bf 9f                 ld b32 $r15 D[$r9]
0000716d: 89 50 5f 00           mov $r9 0x5f50
00007171: bf 99                 ld b32 $r9 D[$r9]
00007173: b2 ea                 mov b32 $r10 $r14
00007175: a6 f9                 cmp b32 $r15 $r9
00007177: f4 0b 07              bra e 0x717e
0000717a: 7e 4b 76 00           lcall 0x764b
0000717e: fb 15 04            B mpopaddret $r1 0x4

00007181: f4 30 fc           C  add $sp -0x4
00007184: 8f 50 5f 00           mov $r15 0x5f50
00007188: f9 02                 mpush $r0
0000718a: bf ff                 ld b32 $r15 D[$r15]
0000718c: fe 49 01              mov $r9 $sp
0000718f: 90 99 04              add b32 $r9 $r9 0x4
00007192: a0 9f                 st b32 D[$r9] $r15
00007194: 7e 7e 28 00           lcall 0x287e
00007198: b2 a0                 mov b32 $r0 $r10
0000719a: b3 a4 00 20           bra b32 $r10 0x0 ne 0x71ba
0000719e: 7e 64 72 00           lcall 0x7264
000071a2: b2 a0                 mov b32 $r0 $r10
000071a4: b3 a4 00 16           bra b32 $r10 0x0 ne 0x71ba
000071a8: 8a f4 a0 10           mov $r10 0x10a0f4
000071ac: 7e 5b 26 00           lcall 0x265b
000071b0: f1 a4 00 20           and $r10 0x2000
000071b4: f4 0b 06              bra e 0x71ba
000071b7: 40 9f 00              mov $r0 0x9f
000071ba: fe 49 01            B mov $r9 $sp
000071bd: 90 99 04              add b32 $r9 $r9 0x4
000071c0: bf 9f                 ld b32 $r15 D[$r9]
000071c2: 89 50 5f 00           mov $r9 0x5f50
000071c6: bf 99                 ld b32 $r9 D[$r9]
000071c8: b2 0a                 mov b32 $r10 $r0
000071ca: a6 f9                 cmp b32 $r15 $r9
000071cc: f4 0b 07              bra e 0x71d3
000071cf: 7e 4b 76 00           lcall 0x764b
000071d3: fb 05 04            B mpopaddret $r0 0x4

000071d6: f4 30 fc           C  add $sp -0x4
000071d9: f9 12                 mpush $r1
000071db: 81 50 5f 00           mov $r1 0x5f50
000071df: bf 19                 ld b32 $r9 D[$r1]
000071e1: fe 40 01              mov $r0 $sp
000071e4: 8a 20 82 11           mov $r10 0x118220
000071e8: 90 00 08              add b32 $r0 $r0 0x8
000071eb: a0 09                 st b32 D[$r0] $r9
000071ed: 7e 5b 26 00           lcall 0x265b
000071f1: bf 0f                 ld b32 $r15 D[$r0]
000071f3: bf 19                 ld b32 $r9 D[$r1]
000071f5: f0 a4 01              and $r10 0x1
000071f8: a6 f9                 cmp b32 $r15 $r9
000071fa: f4 0b 07              bra e 0x7201
000071fd: 7e 4b 76 00           lcall 0x764b
00007201: fb 15 04            B mpopaddret $r1 0x4

00007204: f4 30 fc           C  add $sp -0x4
00007207: 8f 50 5f 00           mov $r15 0x5f50
0000720b: f9 02                 mpush $r0
0000720d: bf ff                 ld b32 $r15 D[$r15]
0000720f: fe 49 01              mov $r9 $sp
00007212: 90 99 04              add b32 $r9 $r9 0x4
00007215: b2 a0                 mov b32 $r0 $r10
00007217: a0 9f                 st b32 D[$r9] $r15
00007219: 0a 1c                 mov $r10 0x1c
0000721b: b3 00 00 2f           bra b32 $r0 0x0 e 0x724a
0000721f: 4a 00 0a              mov $r10 0xa00
00007222: 7e 5b 26 00           lcall 0x265b
00007226: e7 aa 14 01           extr $r10 $r10 0x14:0x1c
0000722a: b8 aa 92 01 02        sub b32 $r10 $r10 0x192
0000722f: b0 a6 05              cmp b32 $r10 0x5
00007232: f4 0c 0e              bra a 0x7240
00007235: 0f 01                 mov $r15 0x1
00007237: bc fa 94              shl b32 $r9 $r15 $r10
0000723a: f0 94 37              and $r9 0x37
0000723d: f4 1b 09              bra ne 0x7246
00007240: 0a 0f               B mov $r10 0xf
00007242: 3e 4a 72 00           lbra 0x724a
00007246: a0 0f               B st b32 D[$r0] $r15
00007248: bd a4                 clear b32 $r10
0000724a: fe 49 01            B mov $r9 $sp
0000724d: 90 99 04              add b32 $r9 $r9 0x4
00007250: bf 9f                 ld b32 $r15 D[$r9]
00007252: 89 50 5f 00           mov $r9 0x5f50
00007256: bf 99                 ld b32 $r9 D[$r9]
00007258: a6 f9                 cmp b32 $r15 $r9
0000725a: f4 0b 07              bra e 0x7261
0000725d: 7e 4b 76 00           lcall 0x764b
00007261: fb 05 04            B mpopaddret $r0 0x4

00007264: f4 30 fc           C  add $sp -0x4
00007267: 89 50 5f 00           mov $r9 0x5f50
0000726b: f9 02                 mpush $r0
0000726d: bf 99                 ld b32 $r9 D[$r9]
0000726f: fe 4f 01              mov $r15 $sp
00007272: 90 ff 04              add b32 $r15 $r15 0x4
00007275: 8a 10 24 02           mov $r10 0x22410
00007279: a0 f9                 st b32 D[$r15] $r9
0000727b: 7e 5b 26 00           lcall 0x265b
0000727f: f0 a4 07              and $r10 0x7
00007282: f4 1b 2b              bra ne 0x72ad
00007285: 8a 9c 83 11           mov $r10 0x11839c
00007289: 7e 5b 26 00           lcall 0x265b
0000728d: b2 a0                 mov b32 $r0 $r10
0000728f: 8a a0 83 11           mov $r10 0x1183a0
00007293: f0 04 ff              and $r0 0xff
00007296: 7e 5b 26 00           lcall 0x265b
0000729a: b3 0e ff 00 0d        bra b32 $r0 0xff ne 0x72a7
0000729f: c4 a9 ff              and $r9 $r10 0xff
000072a2: b3 9a ff 00 0b        bra b32 $r9 0xff e 0x72ad
000072a7: 0a 74               B mov $r10 0x74
000072a9: 3e af 72 00           lbra 0x72af
000072ad: bd a4               B clear b32 $r10
000072af: fe 49 01            B mov $r9 $sp
000072b2: 90 99 04              add b32 $r9 $r9 0x4
000072b5: bf 9f                 ld b32 $r15 D[$r9]
000072b7: 89 50 5f 00           mov $r9 0x5f50
000072bb: bf 99                 ld b32 $r9 D[$r9]
000072bd: a6 f9                 cmp b32 $r15 $r9
000072bf: f4 0b 07              bra e 0x72c6
000072c2: 7e 4b 76 00           lcall 0x764b
000072c6: fb 05 04            B mpopaddret $r0 0x4

000072c9: 89 50 5f 00        C  mov $r9 0x5f50
000072cd: bf 99                 ld b32 $r9 D[$r9]
000072cf: f4 30 fc              add $sp -0x4
000072d2: fe 4f 01              mov $r15 $sp
000072d5: 4a 00 0a              mov $r10 0xa00
000072d8: a0 f9                 st b32 D[$r15] $r9
000072da: 7e 5b 26 00           lcall 0x265b
000072de: e7 aa 14 01           extr $r10 $r10 0x14:0x1c
000072e2: b8 a9 92 01 02        sub b32 $r9 $r10 0x192
000072e7: b0 96 02              cmp b32 $r9 0x2
000072ea: f4 0d 27              bra be 0x7311
000072ed: b3 aa 96 01 24        bra b32 $r10 0x196 e 0x7311
000072f2: b3 aa 97 01 1f        bra b32 $r10 0x197 e 0x7311
000072f7: 8a 10 24 02           mov $r10 0x22410
000072fb: 7e 5b 26 00           lcall 0x265b
000072ff: 0e 0f                 mov $r14 0xf
00007301: f0 a4 07              and $r10 0x7
00007304: f4 0b 0f              bra e 0x7313
00007307: 7e 87 31 00           lcall 0x3187
0000730b: 0e 4b                 mov $r14 0x4b
0000730d: 33 a0 00 06           bra b8 $r10 0x0 e 0x7313
00007311: bd e4               B clear b32 $r14
00007313: fe 49 01            B mov $r9 $sp
00007316: bf 9f                 ld b32 $r15 D[$r9]
00007318: 89 50 5f 00           mov $r9 0x5f50
0000731c: bf 99                 ld b32 $r9 D[$r9]
0000731e: b2 ea                 mov b32 $r10 $r14
00007320: a6 f9                 cmp b32 $r15 $r9
00007322: f4 0b 07              bra e 0x7329
00007325: 7e 4b 76 00           lcall 0x764b
00007329: f4 30 04            B add $sp 0x4
0000732c: f8 00                 ret

0000732e: f4 30 d8           C  add $sp -0x28
00007331: 89 50 5f 00           mov $r9 0x5f50
00007335: f9 22                 mpush $r2
00007337: bf 99                 ld b32 $r9 D[$r9]
00007339: fe 4f 01              mov $r15 $sp
0000733c: 90 ff 30              add b32 $r15 $r15 0x30
0000733f: b2 a2                 mov b32 $r2 $r10
00007341: a0 f9                 st b32 D[$r15] $r9
00007343: bd 94                 clear b32 $r9
00007345: 32 b1                 mov b8 $r1 $r11
00007347: fe 40 01              mov $r0 $sp
0000734a: 8a 00 d8 00           mov $r10 0xd800
0000734e: 90 00 2c              add b32 $r0 $r0 0x2c
00007351: a0 09                 st b32 D[$r0] $r9
00007353: 7e 4b 1c 00           lcall 0x1c4b
00007357: 4e 94 00              mov $r14 0x94
0000735a: b3 ae f0 00 40        bra b32 $r10 0xf0 ne 0x739a
0000735f: b2 0a                 mov b32 $r10 $r0
00007361: 0b 20                 mov $r11 0x20
00007363: 0c 31                 mov $r12 0x31
00007365: 7e a5 0f 00           lcall 0xfa5
00007369: 0e 78                 mov $r14 0x78
0000736b: b3 ae f0 00 2f        bra b32 $r10 0xf0 ne 0x739a
00007370: bf 00                 ld b32 $r0 D[$r0]
00007372: c4 19 ff              and $r9 $r1 0xff
00007375: b6 94 02              shl b32 $r9 0x2
00007378: fe 4a 01              mov $r10 $sp
0000737b: fe 4b 01              mov $r11 $sp
0000737e: 90 aa 1c              add b32 $r10 $r10 0x1c
00007381: 90 bb 0c              add b32 $r11 $r11 0xc
00007384: b5 a2 01              st b32 D[$r10+0x4] $r2
00007387: b5 a9 03              st b32 D[$r10+0xc] $r9
0000738a: a0 b0                 st b32 D[$r11] $r0
0000738c: 7e 27 1c 00           lcall 0x1c27
00007390: 4e 93 00              mov $r14 0x93
00007393: b3 ae f0 00 07        bra b32 $r10 0xf0 ne 0x739a
00007398: bd e4                 clear b32 $r14
0000739a: fe 49 01            B mov $r9 $sp
0000739d: 90 99 30              add b32 $r9 $r9 0x30
000073a0: bf 9f                 ld b32 $r15 D[$r9]
000073a2: 89 50 5f 00           mov $r9 0x5f50
000073a6: bf 99                 ld b32 $r9 D[$r9]
000073a8: b2 ea                 mov b32 $r10 $r14
000073aa: a6 f9                 cmp b32 $r15 $r9
000073ac: f4 0b 07              bra e 0x73b3
000073af: 7e 4b 76 00           lcall 0x764b
000073b3: fb 25 28            B mpopaddret $r2 0x28

000073b6: 8f 50 5f 00        C  mov $r15 0x5f50
000073ba: bf ff                 ld b32 $r15 D[$r15]
000073bc: f4 30 fc              add $sp -0x4
000073bf: fe 49 01              mov $r9 $sp
000073c2: a0 9f                 st b32 D[$r9] $r15
000073c4: 7e 6f 10 00           lcall 0x106f
000073c8: 0e 77                 mov $r14 0x77
000073ca: b3 ae f0 00 07        bra b32 $r10 0xf0 ne 0x73d1
000073cf: bd e4                 clear b32 $r14
000073d1: fe 49 01            B mov $r9 $sp
000073d4: bf 9f                 ld b32 $r15 D[$r9]
000073d6: 89 50 5f 00           mov $r9 0x5f50
000073da: bf 99                 ld b32 $r9 D[$r9]
000073dc: b2 ea                 mov b32 $r10 $r14
000073de: a6 f9                 cmp b32 $r15 $r9
000073e0: f4 0b 07              bra e 0x73e7
000073e3: 7e 4b 76 00           lcall 0x764b
000073e7: f4 30 04            B add $sp 0x4
000073ea: f8 00                 ret

000073ec: f4 30 f0           C  add $sp -0x10
000073ef: 8f 50 5f 00           mov $r15 0x5f50
000073f3: f9 12                 mpush $r1
000073f5: bf ff                 ld b32 $r15 D[$r15]
000073f7: fe 49 01              mov $r9 $sp
000073fa: 90 99 14              add b32 $r9 $r9 0x14
000073fd: fe 4e 01              mov $r14 $sp
00007400: a0 9f                 st b32 D[$r9] $r15
00007402: 90 ee 10              add b32 $r14 $r14 0x10
00007405: bd 94                 clear b32 $r9
00007407: fe 4a 01              mov $r10 $sp
0000740a: b2 e1                 mov b32 $r1 $r14
0000740c: 90 aa 08              add b32 $r10 $r10 0x8
0000740f: a0 e9                 st b32 D[$r14] $r9
00007411: b2 a0                 mov b32 $r0 $r10
00007413: 7e 2e 24 00           lcall 0x242e
00007417: bf 0b               B ld b32 $r11 D[$r0]
00007419: 98 0c 01              ld b32 $r12 D[$r0+0x4]
0000741c: 8a f0 49 02           mov $r10 0x249f0
00007420: b2 1d                 mov b32 $r13 $r1
00007422: 7e e8 23 00           lcall 0x23e8
00007426: b3 a4 04 f1           bra b32 $r10 0x4 ne 0x7417
0000742a: fe 49 01              mov $r9 $sp
0000742d: 90 99 14              add b32 $r9 $r9 0x14
00007430: bf 9f                 ld b32 $r15 D[$r9]
00007432: 89 50 5f 00           mov $r9 0x5f50
00007436: bf 99                 ld b32 $r9 D[$r9]
00007438: a6 f9                 cmp b32 $r15 $r9
0000743a: f4 0b 07              bra e 0x7441
0000743d: 7e 4b 76 00           lcall 0x764b
00007441: fb 15 10            B mpopaddret $r1 0x10

00007444: 8f 50 5f 00        C  mov $r15 0x5f50
00007448: bf ff                 ld b32 $r15 D[$r15]
0000744a: f4 30 fc              add $sp -0x4
0000744d: fe 49 01              mov $r9 $sp
00007450: a0 9f                 st b32 D[$r9] $r15
00007452: b3 a0 00 29           bra b32 $r10 0x0 e 0x747b
00007456: b3 b0 00 25           bra b32 $r11 0x0 e 0x747b
0000745a: b3 c0 00 21           bra b32 $r12 0x0 e 0x747b
0000745e: b3 d0 00 1d           bra b32 $r13 0x0 e 0x747b
00007462: 09 78                 mov $r9 0x78
00007464: a0 a9                 st b32 D[$r10] $r9
00007466: 49 27 06              mov $r9 0x627
00007469: 60 b9                 st b16 D[$r11] $r9
0000746b: 49 d2 05              mov $r9 0x5d2
0000746e: 60 c9                 st b16 D[$r12] $r9
00007470: bd a4                 clear b32 $r10
00007472: 49 40 06              mov $r9 0x640
00007475: 60 d9                 st b16 D[$r13] $r9
00007477: 3e 7d 74 00           lbra 0x747d
0000747b: 0a 1c               B mov $r10 0x1c
0000747d: fe 49 01            B mov $r9 $sp
00007480: bf 9f                 ld b32 $r15 D[$r9]
00007482: 89 50 5f 00           mov $r9 0x5f50
00007486: bf 99                 ld b32 $r9 D[$r9]
00007488: a6 f9                 cmp b32 $r15 $r9
0000748a: f4 0b 07              bra e 0x7491
0000748d: 7e 4b 76 00           lcall 0x764b
00007491: f4 30 04            B add $sp 0x4
00007494: f8 00                 ret

00007496: f4 30 f0           C  add $sp -0x10
00007499: 8f 50 5f 00           mov $r15 0x5f50
0000749d: f9 22                 mpush $r2
0000749f: bf ff                 ld b32 $r15 D[$r15]
000074a1: fe 49 01              mov $r9 $sp
000074a4: 90 99 18              add b32 $r9 $r9 0x18
000074a7: 8a 2c 82 11           mov $r10 0x11822c
000074ab: a0 9f                 st b32 D[$r9] $r15
000074ad: 7e 5b 26 00           lcall 0x265b
000074b1: fe 4f 01              mov $r15 $sp
000074b4: bd 94                 clear b32 $r9
000074b6: 90 ff 14              add b32 $r15 $r15 0x14
000074b9: b2 a0                 mov b32 $r0 $r10
000074bb: b2 f2                 mov b32 $r2 $r15
000074bd: fe 4a 01              mov $r10 $sp
000074c0: a0 f9                 st b32 D[$r15] $r9
000074c2: 90 aa 0c              add b32 $r10 $r10 0xc
000074c5: b2 a1                 mov b32 $r1 $r10
000074c7: 7e 2e 24 00           lcall 0x242e
000074cb: bf 1b               B ld b32 $r11 D[$r1]
000074cd: 98 1c 01              ld b32 $r12 D[$r1+0x4]
000074d0: 8a 48 e8 01           mov $r10 0x1e848
000074d4: b2 2d                 mov b32 $r13 $r2
000074d6: 7e e8 23 00           lcall 0x23e8
000074da: b3 a4 04 f1           bra b32 $r10 0x4 ne 0x74cb
000074de: 8a d4 0b 02           mov $r10 0x20bd4
000074e2: 7e 5b 26 00           lcall 0x265b
000074e6: 95 a9 1f              shr b32 $r9 $r10 0x1f
000074e9: b3 94 01 26           bra b32 $r9 0x1 ne 0x750f
000074ed: c4 0f 7f              and $r15 $r0 0x7f
000074f0: 09 80                 mov $r9 -0x80
000074f2: ff a9 94              and $r9 $r10 $r9
000074f5: fd 9f 05              or $r9 $r15
000074f8: 4f ff 80              mov $r15 -0x7f01
000074fb: fd 9f 04              and $r9 $r15
000074fe: c7 0b c7              extr $r11 $r0 0x7:0xd
00007501: 8a d4 0b 02           mov $r10 0x20bd4
00007505: b6 b4 08              shl b32 $r11 0x8
00007508: ff 9b b5              or $r11 $r9 $r11
0000750b: 7e 6f 25 00           lcall 0x256f
0000750f: 8a d8 0b 02         B mov $r10 0x20bd8
00007513: 7e 5b 26 00           lcall 0x265b
00007517: 95 a9 1f              shr b32 $r9 $r10 0x1f
0000751a: b3 94 01 26           bra b32 $r9 0x1 ne 0x7540
0000751e: c7 09 ce              extr $r9 $r0 0xe:0x14
00007521: c7 0f d5              extr $r15 $r0 0x15:0x1b
00007524: 0b 80                 mov $r11 -0x80
00007526: b6 f4 08              shl b32 $r15 0x8
00007529: ff ab b4              and $r11 $r10 $r11
0000752c: fd b9 05              or $r11 $r9
0000752f: 49 ff 80              mov $r9 -0x7f01
00007532: 8a d8 0b 02           mov $r10 0x20bd8
00007536: fd b9 04              and $r11 $r9
00007539: fd bf 05              or $r11 $r15
0000753c: 7e 6f 25 00           lcall 0x256f
00007540: 8a 2c 82 11         B mov $r10 0x11822c
00007544: bd b4                 clear b32 $r11
00007546: 7e 6f 25 00           lcall 0x256f
0000754a: fe 49 01              mov $r9 $sp
0000754d: 90 99 18              add b32 $r9 $r9 0x18
00007550: bf 9f                 ld b32 $r15 D[$r9]
00007552: 89 50 5f 00           mov $r9 0x5f50
00007556: bf 99                 ld b32 $r9 D[$r9]
00007558: a6 f9                 cmp b32 $r15 $r9
0000755a: f4 0b 07              bra e 0x7561
0000755d: 7e 4b 76 00           lcall 0x764b
00007561: fb 25 10            B mpopaddret $r2 0x10

00007564: 89 50 5f 00        C  mov $r9 0x5f50
00007568: bf 99                 ld b32 $r9 D[$r9]
0000756a: f4 30 fc              add $sp -0x4
0000756d: fe 4f 01              mov $r15 $sp
00007570: 8a d4 0b 02           mov $r10 0x20bd4
00007574: a0 f9                 st b32 D[$r15] $r9
00007576: 7e 5b 26 00           lcall 0x265b
0000757a: b6 a5 1f              shr b32 $r10 0x1f
0000757d: b3 a4 01 11           bra b32 $r10 0x1 ne 0x758e
00007581: 8a d4 0b 02           mov $r10 0x20bd4
00007585: db 4f 44 00 80        mov $r11 0x8000444f
0000758a: 7e 6f 25 00           lcall 0x256f
0000758e: 8a d8 0b 02         B mov $r10 0x20bd8
00007592: 7e 5b 26 00           lcall 0x265b
00007596: b6 a5 1f              shr b32 $r10 0x1f
00007599: b3 a4 01 11           bra b32 $r10 0x1 ne 0x75aa
0000759d: 8a d8 0b 02           mov $r10 0x20bd8
000075a1: db 4b 41 00 80        mov $r11 0x8000414b
000075a6: 7e 6f 25 00           lcall 0x256f
000075aa: fe 49 01            B mov $r9 $sp
000075ad: bf 9f                 ld b32 $r15 D[$r9]
000075af: 89 50 5f 00           mov $r9 0x5f50
000075b3: bf 99                 ld b32 $r9 D[$r9]
000075b5: a6 f9                 cmp b32 $r15 $r9
000075b7: f4 0b 07              bra e 0x75be
000075ba: 7e 4b 76 00           lcall 0x764b
000075be: f4 30 04            B add $sp 0x4
000075c1: f8 00                 ret

000075c3: f4 30 fc           C  add $sp -0x4
000075c6: 89 50 5f 00           mov $r9 0x5f50
000075ca: f9 02                 mpush $r0
000075cc: bf 99                 ld b32 $r9 D[$r9]
000075ce: fe 4f 01              mov $r15 $sp
000075d1: 90 ff 04              add b32 $r15 $r15 0x4
000075d4: 8a d4 0b 02           mov $r10 0x20bd4
000075d8: a0 f9                 st b32 D[$r15] $r9
000075da: 7e 5b 26 00           lcall 0x265b
000075de: 95 a9 1f              shr b32 $r9 $r10 0x1f
000075e1: b3 90 01 0a           bra b32 $r9 0x1 e 0x75eb
000075e5: bd 04                 clear b32 $r0
000075e7: 3e f7 75 00           lbra 0x75f7
000075eb: c4 af 7f            B and $r15 $r10 0x7f
000075ee: c7 a9 c8              extr $r9 $r10 0x8:0xe
000075f1: b6 94 07              shl b32 $r9 0x7
000075f4: ff 9f 05              or $r0 $r9 $r15
000075f7: 8a d8 0b 02         B mov $r10 0x20bd8
000075fb: 7e 5b 26 00           lcall 0x265b
000075ff: 95 a9 1f              shr b32 $r9 $r10 0x1f
00007602: b3 94 01 25           bra b32 $r9 0x1 ne 0x7627
00007606: c4 a9 7f              and $r9 $r10 0x7f
00007609: b6 94 0e              shl b32 $r9 0xe
0000760c: c7 ae c8              extr $r14 $r10 0x8:0xe
0000760f: 8f ff 3f e0           mov $r15 -0x1fc001
00007613: b6 e4 15              shl b32 $r14 0x15
00007616: ff 0f f4              and $r15 $r0 $r15
00007619: fd f9 05              or $r15 $r9
0000761c: d9 ff ff 1f f0        mov $r9 0xf01fffff
00007621: fd f9 04              and $r15 $r9
00007624: ff fe 05              or $r0 $r15 $r14
00007627: b2 0b               B mov b32 $r11 $r0
00007629: 8a 2c 82 11           mov $r10 0x11822c
0000762d: 7e 6f 25 00           lcall 0x256f
00007631: fe 49 01              mov $r9 $sp
00007634: 90 99 04              add b32 $r9 $r9 0x4
00007637: bf 9f                 ld b32 $r15 D[$r9]
00007639: 89 50 5f 00           mov $r9 0x5f50
0000763d: bf 99                 ld b32 $r9 D[$r9]
0000763f: a6 f9                 cmp b32 $r15 $r9
00007641: f4 0b 07              bra e 0x7648
00007644: 7e 4b 76 00           lcall 0x764b
00007648: fb 05 04            B mpopaddret $r0 0x4

0000764b: 8f 50 5f 00        C  mov $r15 0x5f50
0000764f: bf ff                 ld b32 $r15 D[$r15]
00007651: f4 30 fc              add $sp -0x4
00007654: fe 49 01              mov $r9 $sp
00007657: a0 9f                 st b32 D[$r9] $r15
00007659: 0f 47                 mov $r15 0x47
0000765b: 49 00 10              mov $r9 0x1000
0000765e: f7 9f 00              iowrs I[$r9] $r15
00007661: 3e 61 76 00         B lbra 0x7661

00007665: 8f 50 5f 00        C  mov $r15 0x5f50
00007669: bf ff                 ld b32 $r15 D[$r15]
0000766b: f4 30 fc              add $sp -0x4
0000766e: 8e 00 01 01           mov $r14 0x10100
00007672: fe 49 01              mov $r9 $sp
00007675: a0 9f                 st b32 D[$r9] $r15
00007677: ce ef 00              iords $r15 I[$r14]
0000767a: 89 00 91 00           mov $r9 0x9100
0000767e: ce 99 00              iords $r9 I[$r9]
00007681: b6 95 1f              shr b32 $r9 0x1f
00007684: b3 94 01 08           bra b32 $r9 0x1 ne 0x768c
00007688: 3e 88 76 00         B lbra 0x7688
0000768c: e5 f9 01 01         B or $r9 $r15 0x101
00007690: f7 e9 00              iowrs I[$r14] $r9
00007693: 8f 00 91 00           mov $r15 0x9100
00007697: ce f9 00              iords $r9 I[$r15]
0000769a: b6 95 1f              shr b32 $r9 0x1f
0000769d: b3 94 01 14           bra b32 $r9 0x1 ne 0x76b1
000076a1: 3e a1 76 00         B lbra 0x76a1
000076a5: 90 ff 01            B add b32 $r15 $r15 0x1
000076a8: b3 fe 00 04 11        bra b32 $r15 0x400 ne 0x76b9
000076ad: 3e ad 76 00         B lbra 0x76ad
000076b1: b2 fc               B mov b32 $r12 $r15
000076b3: 8d 00 01 01           mov $r13 0x10100
000076b7: bd f4                 clear b32 $r15
000076b9: ce de 00            B iords $r14 I[$r13]
000076bc: ce c9 00              iords $r9 I[$r12]
000076bf: b6 95 1f              shr b32 $r9 0x1f
000076c2: b3 94 01 08           bra b32 $r9 0x1 ne 0x76ca
000076c6: 3e c6 76 00         B lbra 0x76c6
000076ca: e4 e9 00 01         B and $r9 $r14 0x100
000076ce: f4 1b d7              bra ne 0x76a5
000076d1: fe a9 01              mov $r9 $s10
000076d4: 8f 00 00 08           mov $r15 0x80000
000076d8: fd 9f 05              or $r9 $r15
000076db: fe 9a 00              mov $s10 $r9
000076de: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
000076e2: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
000076e6: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
000076ea: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
000076ee: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
000076f2: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
000076f6: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
000076fa: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
000076fe: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
00007702: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
00007706: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
0000770a: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
0000770e: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
00007712: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
00007716: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
0000771a: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
0000771e: 8e 00 f1 00           mov $r14 0xf100
00007722: ce ef 00              iords $r15 I[$r14]
00007725: 89 00 91 00           mov $r9 0x9100
00007729: ce 99 00              iords $r9 I[$r9]
0000772c: b6 95 1f              shr b32 $r9 0x1f
0000772f: b3 94 01 08           bra b32 $r9 0x1 ne 0x7737
00007733: 3e 33 77 00         B lbra 0x7733
00007737: c5 f9 70            B or $r9 $r15 0x70
0000773a: f7 e9 00              iowrs I[$r14] $r9
0000773d: 89 00 91 00           mov $r9 0x9100
00007741: ce 99 00              iords $r9 I[$r9]
00007744: b6 95 1f              shr b32 $r9 0x1f
00007747: b3 94 01 08           bra b32 $r9 0x1 ne 0x774f
0000774b: 3e 4b 77 00         B lbra 0x774b
0000774f: bd 94               B clear b32 $r9
00007751: bd e4                 clear b32 $r14
00007753: 8f 00 00 01           mov $r15 0x10000
00007757: a0 9e               B st b32 D[$r9] $r14
00007759: 90 99 04              add b32 $r9 $r9 0x4
0000775c: a6 9f                 cmp b32 $r9 $r15
0000775e: f4 1b f9              bra ne 0x7757
00007761: bd 04                 clear b32 $r0
00007763: bd 14                 clear b32 $r1
00007765: bd 24                 clear b32 $r2
00007767: bd 34                 clear b32 $r3
00007769: bd 44                 clear b32 $r4
0000776b: bd 54                 clear b32 $r5
0000776d: bd 64                 clear b32 $r6
0000776f: bd 74                 clear b32 $r7
00007771: bd 84                 clear b32 $r8
00007773: bd 94                 clear b32 $r9
00007775: bd a4                 clear b32 $r10
00007777: bd b4                 clear b32 $r11
00007779: bd c4                 clear b32 $r12
0000777b: bd d4                 clear b32 $r13
0000777d: bd e4                 clear b32 $r14
0000777f: bd f4                 clear b32 $r15
00007781: f8 02                 exit
00007783: fe 49 01              mov $r9 $sp
00007786: bf 9f                 ld b32 $r15 D[$r9]
00007788: 89 50 5f 00           mov $r9 0x5f50
0000778c: bf 99                 ld b32 $r9 D[$r9]
0000778e: a6 f9                 cmp b32 $r15 $r9
00007790: f4 0b 07              bra e 0x7797
00007793: 7e 4b 76 00           lcall 0x764b
00007797: f4 30 04            B add $sp 0x4
0000779a: f8 00                 ret

0000779c: 8f 50 5f 00        C  mov $r15 0x5f50
000077a0: bf ff                 ld b32 $r15 D[$r15]
000077a2: f4 30 fc              add $sp -0x4
000077a5: fe 49 01              mov $r9 $sp
000077a8: b2 ad                 mov b32 $r13 $r10
000077aa: a0 9f                 st b32 D[$r9] $r15
000077ac: 0a ff                 mov $r10 -0x1
000077ae: b3 c0 00 1c           bra b32 $r12 0x0 e 0x77ca
000077b2: 3d a4                 clear b8 $r10
000077b4: bd e4                 clear b32 $r14
000077b6: 3c be 98            B ld b8 $r9 D[$r11+$r14]
000077b9: 3c de f8              ld b8 $r15 D[$r13+$r14]
000077bc: 90 ee 01              add b32 $r14 $r14 0x1
000077bf: fd 9f 06              xor $r9 $r15
000077c2: fd a9 05              or $r10 $r9
000077c5: a6 ce                 cmp b32 $r12 $r14
000077c7: f4 1b ef              bra ne 0x77b6
000077ca: fe 49 01            B mov $r9 $sp
000077cd: bf 9f                 ld b32 $r15 D[$r9]
000077cf: 89 50 5f 00           mov $r9 0x5f50
000077d3: bf 99                 ld b32 $r9 D[$r9]
000077d5: a6 f9                 cmp b32 $r15 $r9
000077d7: f4 0b 07              bra e 0x77de
000077da: 7e 4b 76 00           lcall 0x764b
000077de: f4 30 04            B add $sp 0x4
000077e1: f8 00                 ret

000077e3: 8f 50 5f 00        C  mov $r15 0x5f50
000077e7: bf ff                 ld b32 $r15 D[$r15]
000077e9: f4 30 fc              add $sp -0x4
000077ec: fe 49 01              mov $r9 $sp
000077ef: a0 9f                 st b32 D[$r9] $r15
000077f1: b3 a0 00 15           bra b32 $r10 0x0 e 0x7806
000077f5: bd 94                 clear b32 $r9
000077f7: 3e 01 78 00           lbra 0x7801
000077fb: 3c ac 99            B st b8 D[$r10+$r9] $r12
000077fe: 90 99 01              add b32 $r9 $r9 0x1
00007801: a6 9b               B cmp b32 $r9 $r11
00007803: f4 08 f8              bra b 0x77fb
00007806: fe 49 01            B mov $r9 $sp
00007809: bf 9f                 ld b32 $r15 D[$r9]
0000780b: 89 50 5f 00           mov $r9 0x5f50
0000780f: bf 99                 ld b32 $r9 D[$r9]
00007811: a6 f9                 cmp b32 $r15 $r9
00007813: f4 0b 07              bra e 0x781a
00007816: 7e 4b 76 00           lcall 0x764b
0000781a: f4 30 04            B add $sp 0x4
0000781d: f8 00                 ret

0000781f: f4 30 f0           C  add $sp -0x10
00007822: 8f 50 5f 00           mov $r15 0x5f50
00007826: f9 02                 mpush $r0
00007828: bf ff                 ld b32 $r15 D[$r15]
0000782a: fe 49 01              mov $r9 $sp
0000782d: 90 99 10              add b32 $r9 $r9 0x10
00007830: a0 9f                 st b32 D[$r9] $r15
00007832: df 01 11 11 11        mov $r15 0x11111101
00007837: 89 00 20 01           mov $r9 0x12000
0000783b: f7 9f 00              iowrs I[$r9] $r15
0000783e: 89 00 91 00           mov $r9 0x9100
00007842: ce 99 00              iords $r9 I[$r9]
00007845: b6 95 1f              shr b32 $r9 0x1f
00007848: b3 94 01 08           bra b32 $r9 0x1 ne 0x7850
0000784c: 3e 4c 78 00         B lbra 0x784c
00007850: 4f 11 01            B mov $r15 0x111
00007853: 89 00 24 01           mov $r9 0x12400
00007857: f7 9f 00              iowrs I[$r9] $r15
0000785a: 89 00 91 00           mov $r9 0x9100
0000785e: ce 99 00              iords $r9 I[$r9]
00007861: b6 95 1f              shr b32 $r9 0x1f
00007864: b3 94 01 08           bra b32 $r9 0x1 ne 0x786c
00007868: 3e 68 78 00         B lbra 0x7868
0000786c: df 11 11 11 11      B mov $r15 0x11111111
00007871: 89 00 26 01           mov $r9 0x12600
00007875: f7 9f 00              iowrs I[$r9] $r15
00007878: 89 00 91 00           mov $r9 0x9100
0000787c: ce 99 00              iords $r9 I[$r9]
0000787f: b6 95 1f              shr b32 $r9 0x1f
00007882: b3 94 01 08           bra b32 $r9 0x1 ne 0x788a
00007886: 3e 86 78 00         B lbra 0x7886
0000788a: 8f 00 11 01         B mov $r15 0x11100
0000788e: 89 00 21 01           mov $r9 0x12100
00007892: f7 9f 00              iowrs I[$r9] $r15
00007895: 89 00 91 00           mov $r9 0x9100
00007899: ce 99 00              iords $r9 I[$r9]
0000789c: b6 95 1f              shr b32 $r9 0x1f
0000789f: b3 94 01 08           bra b32 $r9 0x1 ne 0x78a7
000078a3: 3e a3 78 00         B lbra 0x78a3
000078a7: bd 94               B clear b32 $r9
000078a9: fe 4f 01              mov $r15 $sp
000078ac: 90 ff 08              add b32 $r15 $r15 0x8
000078af: a0 f9                 st b32 D[$r15] $r9
000078b1: 7e b6 73 00           lcall 0x73b6
000078b5: b3 a0 00 0a           bra b32 $r10 0x0 e 0x78bf
000078b9: 7e b5 31 00           lcall 0x31b5
000078bd: f8 02                 exit
000078bf: fe 40 01            B mov $r0 $sp
000078c2: 0b 01                 mov $r11 0x1
000078c4: 90 00 04              add b32 $r0 $r0 0x4
000078c7: b2 0a                 mov b32 $r10 $r0
000078c9: 7e 2e 73 00           lcall 0x732e
000078cd: b3 a0 00 0e           bra b32 $r10 0x0 e 0x78db
000078d1: 7e b5 31 00           lcall 0x31b5
000078d5: f8 02                 exit
000078d7: 3e e3 78 00           lbra 0x78e3
000078db: bf 00               B ld b32 $r0 D[$r0]
000078dd: 89 50 5f 00           mov $r9 0x5f50
000078e1: a0 90                 st b32 D[$r9] $r0
000078e3: 7e c9 72 00         B lcall 0x72c9
000078e7: b3 a0 00 0a           bra b32 $r10 0x0 e 0x78f1
000078eb: 7e b5 31 00           lcall 0x31b5
000078ef: f8 02                 exit
000078f1: 7e 6b 29 00         B lcall 0x296b
000078f5: b3 a0 00 0a           bra b32 $r10 0x0 e 0x78ff
000078f9: 7e b5 31 00           lcall 0x31b5
000078fd: f8 02                 exit
000078ff: fe 4a 01            B mov $r10 $sp
00007902: 90 aa 08              add b32 $r10 $r10 0x8
00007905: 7e 04 72 00           lcall 0x7204
00007909: b3 a0 00 0a           bra b32 $r10 0x0 e 0x7913
0000790d: 7e b5 31 00           lcall 0x31b5
00007911: f8 02                 exit
00007913: fe 49 01            B mov $r9 $sp
00007916: 90 99 08              add b32 $r9 $r9 0x8
00007919: bf 9a                 ld b32 $r10 D[$r9]
0000791b: 7e cb 28 00           lcall 0x28cb
0000791f: b3 a0 00 0a           bra b32 $r10 0x0 e 0x7929
00007923: 7e b5 31 00           lcall 0x31b5
00007927: f8 02                 exit
00007929: 7e 64 72 00         B lcall 0x7264
0000792d: b3 a0 00 0a           bra b32 $r10 0x0 e 0x7937
00007931: 7e b5 31 00           lcall 0x31b5
00007935: f8 02                 exit
00007937: 7e 1d 29 00         B lcall 0x291d
0000793b: b3 a0 00 0a           bra b32 $r10 0x0 e 0x7945
0000793f: 7e b5 31 00           lcall 0x31b5
00007943: f8 02                 exit
00007945: fe 49 01            B mov $r9 $sp
00007948: 90 99 08              add b32 $r9 $r9 0x8
0000794b: bf 9a                 ld b32 $r10 D[$r9]
0000794d: 7e 1b 31 00           lcall 0x311b
00007951: b3 a0 00 0a           bra b32 $r10 0x0 e 0x795b
00007955: 7e b5 31 00           lcall 0x31b5
00007959: f8 02                 exit
0000795b: fe 49 01            B mov $r9 $sp
0000795e: 3d f4                 clear b8 $r15
00007960: 90 99 0f              add b32 $r9 $r9 0xf
00007963: 0a 03                 mov $r10 0x3
00007965: b2 9b                 mov b32 $r11 $r9
00007967: 20 9f                 st b8 D[$r9] $r15
00007969: 7e 5b 22 00           lcall 0x225b
0000796d: b3 a0 00 0a           bra b32 $r10 0x0 e 0x7977
00007971: 7e b5 31 00           lcall 0x31b5
00007975: f8 02                 exit
00007977: 7e a6 29 00         B lcall 0x29a6
0000797b: 7e df 79 00           lcall 0x79df
0000797f: fe 49 01              mov $r9 $sp
00007982: 90 99 0f              add b32 $r9 $r9 0xf
00007985: 3f 9b                 ld b8 $r11 D[$r9]
00007987: b2 a0                 mov b32 $r0 $r10
00007989: 0a 03                 mov $r10 0x3
0000798b: 7e c0 21 00           lcall 0x21c0
0000798f: b3 04 00 0a           bra b32 $r0 0x0 ne 0x7999
00007993: b2 a0                 mov b32 $r0 $r10
00007995: 3e a3 79 00           lbra 0x79a3
00007999: 0f ff               B mov $r15 -0x1
0000799b: fe 49 01              mov $r9 $sp
0000799e: 90 99 08              add b32 $r9 $r9 0x8
000079a1: a0 9f                 st b32 D[$r9] $r15
000079a3: fe 49 01            B mov $r9 $sp
000079a6: 90 99 08              add b32 $r9 $r9 0x8
000079a9: bf 9a                 ld b32 $r10 D[$r9]
000079ab: 7e b4 30 00           lcall 0x30b4
000079af: b3 04 00 06           bra b32 $r0 0x0 ne 0x79b5
000079b3: b2 a0                 mov b32 $r0 $r10
000079b5: b2 0a               B mov b32 $r10 $r0
000079b7: 7e b5 31 00           lcall 0x31b5
000079bb: b3 00 00 06           bra b32 $r0 0x0 e 0x79c1
000079bf: f8 02                 exit
000079c1: 7e 65 76 00         B lcall 0x7665
000079c5: fe 49 01              mov $r9 $sp
000079c8: 90 99 10              add b32 $r9 $r9 0x10
000079cb: bf 9f                 ld b32 $r15 D[$r9]
000079cd: 89 50 5f 00           mov $r9 0x5f50
000079d1: bf 99                 ld b32 $r9 D[$r9]
000079d3: a6 f9                 cmp b32 $r15 $r9
000079d5: f4 0b 07              bra e 0x79dc
000079d8: 7e 4b 76 00           lcall 0x764b
000079dc: fb 05 10            B mpopaddret $r0 0x10

000079df: f4 30 fc           C  add $sp -0x4
000079e2: 8f 50 5f 00           mov $r15 0x5f50
000079e6: f9 02                 mpush $r0
000079e8: bf ff                 ld b32 $r15 D[$r15]
000079ea: fe 49 01              mov $r9 $sp
000079ed: 90 99 04              add b32 $r9 $r9 0x4
000079f0: a0 9f                 st b32 D[$r9] $r15
000079f2: 7e f9 36 00           lcall 0x36f9
000079f6: b2 a0                 mov b32 $r0 $r10
000079f8: b3 a0 00 0a           bra b32 $r10 0x0 e 0x7a02
000079fc: 3d a4                 clear b8 $r10
000079fe: 7e f9 69 00           lcall 0x69f9
00007a02: fe 49 01            B mov $r9 $sp
00007a05: 90 99 04              add b32 $r9 $r9 0x4
00007a08: bf 9f                 ld b32 $r15 D[$r9]
00007a0a: 89 50 5f 00           mov $r9 0x5f50
00007a0e: bf 99                 ld b32 $r9 D[$r9]
00007a10: b2 0a                 mov b32 $r10 $r0
00007a12: a6 f9                 cmp b32 $r15 $r9
00007a14: f4 0b 07              bra e 0x7a1b
00007a17: 7e 4b 76 00           lcall 0x764b
00007a1b: fb 05 04            B mpopaddret $r0 0x4

00007a1e: f4 30 fc           C  add $sp -0x4
00007a21: f9 42                 mpush $r4
00007a23: 83 50 5f 00           mov $r3 0x5f50
00007a27: bf 39                 ld b32 $r9 D[$r3]
00007a29: b2 c0                 mov b32 $r0 $r12
00007a2b: 94 b1 02              shl b32 $r1 $r11 0x2
00007a2e: b2 a4                 mov b32 $r4 $r10
00007a30: 0b 6c                 mov $r11 0x6c
00007a32: fe 42 01              mov $r2 $sp
00007a35: 90 22 14              add b32 $r2 $r2 0x14
00007a38: a0 29                 st b32 D[$r2] $r9
00007a3a: 7e e0 26 00           lcall 0x26e0
00007a3e: 09 0f                 mov $r9 0xf
00007a40: bb 91 04              shl b32 $r9 $r1
00007a43: b9 99 00              not b32 $r9 $r9
00007a46: f0 04 0f              and $r0 0xf
00007a49: ff a9 c4              and $r12 $r10 $r9
00007a4c: bb 01 04              shl b32 $r0 $r1
00007a4f: b2 4a                 mov b32 $r10 $r4
00007a51: fd c0 05              or $r12 $r0
00007a54: 0b 6c                 mov $r11 0x6c
00007a56: 7e c7 25 00           lcall 0x25c7
00007a5a: bf 2f                 ld b32 $r15 D[$r2]
00007a5c: bf 39                 ld b32 $r9 D[$r3]
00007a5e: a6 f9                 cmp b32 $r15 $r9
00007a60: f4 0b 07              bra e 0x7a67
00007a63: 7e 4b 76 00           lcall 0x764b
00007a67: fb 45 04            B mpopaddret $r4 0x4

00007a6a: f4 30 fc           C  add $sp -0x4
00007a6d: 89 50 5f 00           mov $r9 0x5f50
00007a71: f9 12                 mpush $r1
00007a73: bf 99                 ld b32 $r9 D[$r9]
00007a75: fe 4f 01              mov $r15 $sp
00007a78: 90 ff 08              add b32 $r15 $r15 0x8
00007a7b: 94 b0 02              shl b32 $r0 $r11 0x2
00007a7e: a0 f9                 st b32 D[$r15] $r9
00007a80: b2 a1                 mov b32 $r1 $r10
00007a82: 33 c0 00 1a           bra b8 $r12 0x0 e 0x7a9c
00007a86: b2 0b                 mov b32 $r11 $r0
00007a88: 7e e0 26 00           lcall 0x26e0
00007a8c: 09 fc                 mov $r9 -0x4
00007a8e: b2 0b                 mov b32 $r11 $r0
00007a90: ff a9 c4              and $r12 $r10 $r9
00007a93: b2 1a                 mov b32 $r10 $r1
00007a95: f0 c5 04              or $r12 0x4
00007a98: 3e ae 7a 00           lbra 0x7aae
00007a9c: b2 0b               B mov b32 $r11 $r0
00007a9e: 7e e0 26 00           lcall 0x26e0
00007aa2: 09 fc                 mov $r9 -0x4
00007aa4: b2 0b                 mov b32 $r11 $r0
00007aa6: ff a9 c4              and $r12 $r10 $r9
00007aa9: b2 1a                 mov b32 $r10 $r1
00007aab: f0 c5 05              or $r12 0x5
00007aae: 7e c7 25 00         B lcall 0x25c7
00007ab2: fe 49 01              mov $r9 $sp
00007ab5: 90 99 08              add b32 $r9 $r9 0x8
00007ab8: bf 9f                 ld b32 $r15 D[$r9]
00007aba: 89 50 5f 00           mov $r9 0x5f50
00007abe: bf 99                 ld b32 $r9 D[$r9]
00007ac0: a6 f9                 cmp b32 $r15 $r9
00007ac2: f4 0b 07              bra e 0x7ac9
00007ac5: 7e 4b 76 00           lcall 0x764b
00007ac9: fb 15 04            B mpopaddret $r1 0x4

00007acc: 8f 50 5f 00        C  mov $r15 0x5f50
00007ad0: bf ff                 ld b32 $r15 D[$r15]
00007ad2: f4 30 fc              add $sp -0x4
00007ad5: fe 49 01              mov $r9 $sp
00007ad8: a0 9f                 st b32 D[$r9] $r15
00007ada: f7 ab 00              iowrs I[$r10] $r11
00007add: 89 00 91 00           mov $r9 0x9100
00007ae1: ce 99 00              iords $r9 I[$r9]
00007ae4: b6 95 1f              shr b32 $r9 0x1f
00007ae7: b3 94 01 0c           bra b32 $r9 0x1 ne 0x7af3
00007aeb: 0a 15                 mov $r10 0x15
00007aed: 7e b5 31 00           lcall 0x31b5
00007af1: f8 02                 exit
00007af3: fe 49 01            B mov $r9 $sp
00007af6: bf 9f                 ld b32 $r15 D[$r9]
00007af8: 89 50 5f 00           mov $r9 0x5f50
00007afc: bf 99                 ld b32 $r9 D[$r9]
00007afe: a6 f9                 cmp b32 $r15 $r9
00007b00: f4 0b 07              bra e 0x7b07
00007b03: 7e 4b 76 00           lcall 0x764b
00007b07: f4 30 04            B add $sp 0x4
00007b0a: f8 00                 ret

00007b0c: f4 30 fc           C  add $sp -0x4
00007b0f: 8f 50 5f 00           mov $r15 0x5f50
00007b13: f9 12                 mpush $r1
00007b15: bf ff                 ld b32 $r15 D[$r15]
00007b17: fe 49 01              mov $r9 $sp
00007b1a: b2 a0                 mov b32 $r0 $r10
00007b1c: 90 99 08              add b32 $r9 $r9 0x8
00007b1f: a0 9f                 st b32 D[$r9] $r15
00007b21: ce a1 00              iords $r1 I[$r10]
00007b24: 89 00 91 00           mov $r9 0x9100
00007b28: ce 99 00              iords $r9 I[$r9]
00007b2b: b6 95 1f              shr b32 $r9 0x1f
00007b2e: b3 90 01 5d           bra b32 $r9 0x1 e 0x7b8b
00007b32: 89 00 00 ff           mov $r9 -0x10000
00007b36: df 00 00 df ba        mov $r15 0xbadf0000
00007b3b: ff 19 94              and $r9 $r1 $r9
00007b3e: a6 9f                 cmp b32 $r9 $r15
00007b40: f4 1b 53              bra ne 0x7b93
00007b43: 7e cb 34 00           lcall 0x34cb
00007b47: 33 a4 00 4c           bra b8 $r10 0x0 ne 0x7b93
00007b4b: 89 00 c2 01           mov $r9 0x1c200
00007b4f: a6 09                 cmp b32 $r0 $r9
00007b51: f4 0b 42              bra e 0x7b93
00007b54: b3 0a 00 0c 3f        bra b32 $r0 0xc00 e 0x7b93
00007b59: b3 0e 00 0b 29        bra b32 $r0 0xb00 ne 0x7b82
00007b5e: cf 0f 00              iord $r15 I[$r0]
00007b61: a6 f1                 cmp b32 $r15 $r1
00007b63: f4 1b 19              bra ne 0x7b7c
00007b66: cf 09 00              iord $r9 I[$r0]
00007b69: a6 9f                 cmp b32 $r9 $r15
00007b6b: f4 0b 09              bra e 0x7b74
00007b6e: b2 9f                 mov b32 $r15 $r9
00007b70: 3e 7c 7b 00           lbra 0x7b7c
00007b74: cf 0f 00            B iord $r15 I[$r0]
00007b77: a6 f9                 cmp b32 $r15 $r9
00007b79: f4 0b 12              bra e 0x7b8b
00007b7c: b2 f1               B mov b32 $r1 $r15
00007b7e: 3e 93 7b 00           lbra 0x7b93
00007b82: 89 00 d5 00         B mov $r9 0xd500
00007b86: a6 09                 cmp b32 $r0 $r9
00007b88: f4 0b 0b              bra e 0x7b93
00007b8b: 0a 15               B mov $r10 0x15
00007b8d: 7e b5 31 00           lcall 0x31b5
00007b91: f8 02                 exit
00007b93: fe 49 01            B mov $r9 $sp
00007b96: 90 99 08              add b32 $r9 $r9 0x8
00007b99: bf 9f                 ld b32 $r15 D[$r9]
00007b9b: 89 50 5f 00           mov $r9 0x5f50
00007b9f: bf 99                 ld b32 $r9 D[$r9]
00007ba1: b2 1a                 mov b32 $r10 $r1
00007ba3: a6 f9                 cmp b32 $r15 $r9
00007ba5: f4 0b 07              bra e 0x7bac
00007ba8: 7e 4b 76 00           lcall 0x764b
00007bac: fb 15 04            B mpopaddret $r1 0x4

00007baf: f4 30 fc           C  add $sp -0x4
00007bb2: f9 22                 mpush $r2
00007bb4: 82 50 5f 00           mov $r2 0x5f50
00007bb8: bf 29                 ld b32 $r9 D[$r2]
00007bba: fe 41 01              mov $r1 $sp
00007bbd: 8a 14 a8 1f           mov $r10 0x1fa814
00007bc1: 90 11 0c              add b32 $r1 $r1 0xc
00007bc4: a0 19                 st b32 D[$r1] $r9
00007bc6: 7e 5b 26 00           lcall 0x265b
00007bca: d0 ff f8 ff 0f        mov $r0 0xffff8ff
00007bcf: ff a0 b4              and $r11 $r10 $r0
00007bd2: 8a 14 a8 1f           mov $r10 0x1fa814
00007bd6: f1 b5 00 08           or $r11 0x800
00007bda: 7e 6f 25 00           lcall 0x256f
00007bde: 8a 18 a8 1f           mov $r10 0x1fa818
00007be2: 7e 5b 26 00           lcall 0x265b
00007be6: ff a0 b4              and $r11 $r10 $r0
00007be9: 8a 18 a8 1f           mov $r10 0x1fa818
00007bed: f1 b5 00 08           or $r11 0x800
00007bf1: 7e 6f 25 00           lcall 0x256f
00007bf5: bf 1f                 ld b32 $r15 D[$r1]
00007bf7: bf 29                 ld b32 $r9 D[$r2]
00007bf9: a6 f9                 cmp b32 $r15 $r9
00007bfb: f4 0b 07              bra e 0x7c02
00007bfe: 7e 4b 76 00           lcall 0x764b
00007c02: fb 25 04            B mpopaddret $r2 0x4

00007c05: f4 30 fc           C  add $sp -0x4
00007c08: 89 50 5f 00           mov $r9 0x5f50
00007c0c: f9 12                 mpush $r1
00007c0e: bf 99                 ld b32 $r9 D[$r9]
00007c10: fe 4f 01              mov $r15 $sp
00007c13: 90 ff 08              add b32 $r15 $r15 0x8
00007c16: b2 b0                 mov b32 $r0 $r11
00007c18: a0 f9                 st b32 D[$r15] $r9
00007c1a: b2 c1                 mov b32 $r1 $r12
00007c1c: 33 a0 00 56           bra b8 $r10 0x0 e 0x7c72
00007c20: 8a 3c 22 12           mov $r10 0x12223c
00007c24: 7e 5b 26 00           lcall 0x265b
00007c28: a0 0a                 st b32 D[$r0] $r10
00007c2a: e4 a9 00 40           and $r9 $r10 0x4000
00007c2e: 0e 6f                 mov $r14 0x6f
00007c30: f4 0b 70              bra e 0x7ca0
00007c33: e4 ab ff 0f           and $r11 $r10 0xfff
00007c37: 8a 3c 22 12           mov $r10 0x12223c
00007c3b: f1 b5 00 4c           or $r11 0x4c00
00007c3f: 7e 6f 25 00           lcall 0x256f
00007c43: 8a 40 22 12           mov $r10 0x122240
00007c47: 7e 5b 26 00           lcall 0x265b
00007c4b: 09 80                 mov $r9 -0x80
00007c4d: ff a9 b4              and $r11 $r10 $r9
00007c50: 8a 40 22 12           mov $r10 0x122240
00007c54: f0 b5 32              or $r11 0x32
00007c57: 7e 6f 25 00           lcall 0x256f
00007c5b: 8a 44 22 12           mov $r10 0x122244
00007c5f: 7e 5b 26 00           lcall 0x265b
00007c63: db 75 55 55 55        mov $r11 0x55555575
00007c68: a0 1a                 st b32 D[$r1] $r10
00007c6a: 8a 44 22 12           mov $r10 0x122244
00007c6e: 3e 9a 7c 00           lbra 0x7c9a
00007c72: 8a 40 22 12         B mov $r10 0x122240
00007c76: 7e 5b 26 00           lcall 0x265b
00007c7a: 09 80                 mov $r9 -0x80
00007c7c: ff a9 b4              and $r11 $r10 $r9
00007c7f: 8a 40 22 12           mov $r10 0x122240
00007c83: f0 b5 32              or $r11 0x32
00007c86: 7e 6f 25 00           lcall 0x256f
00007c8a: bf 1b                 ld b32 $r11 D[$r1]
00007c8c: 8a 44 22 12           mov $r10 0x122244
00007c90: 7e 6f 25 00           lcall 0x256f
00007c94: bf 0b                 ld b32 $r11 D[$r0]
00007c96: 8a 3c 22 12           mov $r10 0x12223c
00007c9a: 7e 6f 25 00         B lcall 0x256f
00007c9e: bd e4                 clear b32 $r14
00007ca0: fe 49 01            B mov $r9 $sp
00007ca3: 90 99 08              add b32 $r9 $r9 0x8
00007ca6: bf 9f                 ld b32 $r15 D[$r9]
00007ca8: 89 50 5f 00           mov $r9 0x5f50
00007cac: bf 99                 ld b32 $r9 D[$r9]
00007cae: b2 ea                 mov b32 $r10 $r14
00007cb0: a6 f9                 cmp b32 $r15 $r9
00007cb2: f4 0b 07              bra e 0x7cb9
00007cb5: 7e 4b 76 00           lcall 0x764b
00007cb9: fb 15 04            B mpopaddret $r1 0x4

00007cbc: f4 30 fc           C  add $sp -0x4
00007cbf: 8f 50 5f 00           mov $r15 0x5f50
00007cc3: f9 72                 mpush $r7
00007cc5: bf ff                 ld b32 $r15 D[$r15]
00007cc7: 98 bd 01              ld b32 $r13 D[$r11+0x4]
00007cca: fe 49 01              mov $r9 $sp
00007ccd: 90 99 20              add b32 $r9 $r9 0x20
00007cd0: a0 9f                 st b32 D[$r9] $r15
00007cd2: bf bb                 ld b32 $r11 D[$r11]
00007cd4: 98 ae 2a              ld b32 $r14 D[$r10+0xa8]
00007cd7: 98 af 2b              ld b32 $r15 D[$r10+0xac]
00007cda: 98 a0 1c              ld b32 $r0 D[$r10+0x70]
00007cdd: 98 a1 1d              ld b32 $r1 D[$r10+0x74]
00007ce0: 98 a2 20              ld b32 $r2 D[$r10+0x80]
00007ce3: 98 a3 21              ld b32 $r3 D[$r10+0x84]
00007ce6: bc bd 90              add b32 $r9 $r11 $r13
00007ce9: 98 a4 22              ld b32 $r4 D[$r10+0x88]
00007cec: 98 a5 23              ld b32 $r5 D[$r10+0x8c]
00007cef: 98 ac 1e              ld b32 $r12 D[$r10+0x78]
00007cf2: 98 ad 1f              ld b32 $r13 D[$r10+0x7c]
00007cf5: 98 a6 06              ld b32 $r6 D[$r10+0x18]
00007cf8: 98 a7 07              ld b32 $r7 D[$r10+0x1c]
00007cfb: bb e0 02              sub b32 $r14 $r0
00007cfe: bb f1 03              sbb b32 $r15 $r1
00007d01: bd a4                 clear b32 $r10
00007d03: a6 af                 cmp b32 $r10 $r15
00007d05: f4 1b 08              bra ne 0x7d0d
00007d08: a6 9e                 cmp b32 $r9 $r14
00007d0a: f4 0c 4b              bra a 0x7d55
00007d0d: bc c0 e2            B sub b32 $r14 $r12 $r0
00007d10: bc d1 f3              sbb b32 $r15 $r13 $r1
00007d13: b0 f6 00              cmp b32 $r15 0x0
00007d16: f4 0c 1b              bra a 0x7d31
00007d19: f4 1b 08              bra ne 0x7d21
00007d1c: a6 eb                 cmp b32 $r14 $r11
00007d1e: f4 0c 13              bra a 0x7d31
00007d21: bc e2 e0            B add b32 $r14 $r14 $r2
00007d24: bc f3 f1              adc b32 $r15 $r15 $r3
00007d27: a6 af                 cmp b32 $r10 $r15
00007d29: f4 1b 33              bra ne 0x7d5c
00007d2c: a6 9e                 cmp b32 $r9 $r14
00007d2e: f4 0d 2e              bra be 0x7d5c
00007d31: bc 40 e2            B sub b32 $r14 $r4 $r0
00007d34: bc 51 f3              sbb b32 $r15 $r5 $r1
00007d37: b0 f6 00              cmp b32 $r15 0x0
00007d3a: f4 0c 1b              bra a 0x7d55
00007d3d: f4 1b 08              bra ne 0x7d45
00007d40: a6 eb                 cmp b32 $r14 $r11
00007d42: f4 0c 13              bra a 0x7d55
00007d45: bc e6 e0            B add b32 $r14 $r14 $r6
00007d48: bc f7 f1              adc b32 $r15 $r15 $r7
00007d4b: a6 af                 cmp b32 $r10 $r15
00007d4d: f4 1b 0f              bra ne 0x7d5c
00007d50: a6 9e                 cmp b32 $r9 $r14
00007d52: f4 0d 0a              bra be 0x7d5c
00007d55: 4a 9e 00            B mov $r10 0x9e
00007d58: 3e 5e 7d 00           lbra 0x7d5e
00007d5c: bd a4               B clear b32 $r10
00007d5e: fe 49 01            B mov $r9 $sp
00007d61: 90 99 20              add b32 $r9 $r9 0x20
00007d64: bf 9f                 ld b32 $r15 D[$r9]
00007d66: 89 50 5f 00           mov $r9 0x5f50
00007d6a: bf 99                 ld b32 $r9 D[$r9]
00007d6c: a6 f9                 cmp b32 $r15 $r9
00007d6e: f4 0b 07              bra e 0x7d75
00007d71: 7e 4b 76 00           lcall 0x764b
00007d75: fb 75 04            B mpopaddret $r7 0x4

00007d78: f4 30 fc           C  add $sp -0x4
00007d7b: 8f 50 5f 00           mov $r15 0x5f50
00007d7f: f9 02                 mpush $r0
00007d81: bf ff                 ld b32 $r15 D[$r15]
00007d83: fe 49 01              mov $r9 $sp
00007d86: 90 99 04              add b32 $r9 $r9 0x4
00007d89: a0 9f                 st b32 D[$r9] $r15
00007d8b: 7e 81 71 00           lcall 0x7181
00007d8f: b2 a0                 mov b32 $r0 $r10
00007d91: b3 a4 00 4c           bra b32 $r10 0x0 ne 0x7ddd
00007d95: 7e 08 3d 00           lcall 0x3d08
00007d99: b2 a0                 mov b32 $r0 $r10
00007d9b: b3 a4 00 42           bra b32 $r10 0x0 ne 0x7ddd
00007d9f: 8a 98 a2 10           mov $r10 0x10a298
00007da3: 7e 5b 26 00           lcall 0x265b
00007da7: f0 a4 0f              and $r10 0xf
00007daa: b3 a4 0f 30           bra b32 $r10 0xf ne 0x7dda
00007dae: 8a 88 a2 10           mov $r10 0x10a288
00007db2: 7e 5b 26 00           lcall 0x265b
00007db6: f0 a4 0f              and $r10 0xf
00007db9: b3 a4 0f 21           bra b32 $r10 0xf ne 0x7dda
00007dbd: 8a 40 a2 10           mov $r10 0x10a240
00007dc1: 7e 5b 26 00           lcall 0x265b
00007dc5: f0 a4 03              and $r10 0x3
00007dc8: b3 a4 01 12           bra b32 $r10 0x1 ne 0x7dda
00007dcc: 8a 00 a1 10           mov $r10 0x10a100
00007dd0: 7e 5b 26 00           lcall 0x265b
00007dd4: f0 a4 10              and $r10 0x10
00007dd7: f4 0b 06              bra e 0x7ddd
00007dda: 40 9f 00            B mov $r0 0x9f
00007ddd: fe 49 01            B mov $r9 $sp
00007de0: 90 99 04              add b32 $r9 $r9 0x4
00007de3: bf 9f                 ld b32 $r15 D[$r9]
00007de5: 89 50 5f 00           mov $r9 0x5f50
00007de9: bf 99                 ld b32 $r9 D[$r9]
00007deb: b2 0a                 mov b32 $r10 $r0
00007ded: a6 f9                 cmp b32 $r15 $r9
00007def: f4 0b 07              bra e 0x7df6
00007df2: 7e 4b 76 00           lcall 0x764b
00007df6: fb 05 04            B mpopaddret $r0 0x4
00007df9: 00 00                 mov $r0 0x0
00007dfb: 00 00                 mov $r0 0x0
00007dfd: 00 00                 mov $r0 0x0
00007dff: 00 ??                 mov $r0 0x0 [incomplete]
