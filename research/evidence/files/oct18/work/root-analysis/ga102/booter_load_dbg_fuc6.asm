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
000001d5: 89 30 61 00           mov $r9 0x6130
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
00000456: 8f 30 61 00           mov $r15 0x6130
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
00000483: 89 30 61 00           mov $r9 0x6130
00000487: 8f 40 61 00           mov $r15 0x6140
0000048b: bf 9c               B ld b32 $r12 D[$r9]
0000048d: 90 99 04              add b32 $r9 $r9 0x4
00000490: b3 c4 00 09           bra b32 $r12 0x0 ne 0x499
00000494: a6 9f                 cmp b32 $r9 $r15
00000496: f4 1b f5              bra ne 0x48b
00000499: f5 3c 33 ac         B ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
0000049d: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
000004a1: 8f 30 61 00           mov $r15 0x6130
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
000004e6: 89 40 61 00         B mov $r9 0x6140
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
00000541: 7e ef 82 00           lcall 0x82ef
00000545: f8 02                 exit
00000547: f8 00                 ret
00000549: 8f 40 61 00           mov $r15 0x6140
0000054d: bf ff                 ld b32 $r15 D[$r15]
0000054f: f4 30 fc              add $sp -0x4
00000552: fe 49 01              mov $r9 $sp
00000555: a0 9f                 st b32 D[$r9] $r15
00000557: 3e 57 05 00         B lbra 0x557

0000055b: f4 30 fc           C  add $sp -0x4
0000055e: f9 62                 mpush $r6
00000560: b4 00 0a              ld b32 $r0 D[$sp+0x28]
00000563: 32 b1                 mov b8 $r1 $r11
00000565: b2 c4                 mov b32 $r4 $r12
00000567: 8f 40 61 00           mov $r15 0x6140
0000056b: 98 0b 02              ld b32 $r11 D[$r0+0x8]
0000056e: bf ff                 ld b32 $r15 D[$r15]
00000570: 98 0c 03              ld b32 $r12 D[$r0+0xc]
00000573: fe 49 01              mov $r9 $sp
00000576: 90 99 1c              add b32 $r9 $r9 0x1c
00000579: b2 a2                 mov b32 $r2 $r10
0000057b: a0 9f                 st b32 D[$r9] $r15
0000057d: b2 d5                 mov b32 $r5 $r13
0000057f: b2 e3                 mov b32 $r3 $r14
00000581: b4 60 09              ld b32 $r6 D[$sp+0x24]
00000584: 8a 30 03 00           mov $r10 0x330
00000588: 7e e4 84 00           lcall 0x84e4
0000058c: bf 0f                 ld b32 $r15 D[$r0]
0000058e: 98 09 01              ld b32 $r9 D[$r0+0x4]
00000591: 33 10 00 0e           bra b8 $r1 0x0 e 0x59f
00000595: fe f6 00              mov $xcbase $r15
00000598: fe 9e 00              mov $xcbase1 $r9
0000059b: 3e a5 05 00           lbra 0x5a5
0000059f: fe f7 00            B mov $xdbase $r15
000005a2: fe 9f 00              mov $xdbase1 $r9
000005a5: fe be 01            B mov $r14 $xtargets
000005a8: 33 10 00 16           bra b8 $r1 0x0 e 0x5be
000005ac: 98 0f 02              ld b32 $r15 D[$r0+0x8]
000005af: 09 f8                 mov $r9 -0x8
000005b1: ff e9 94              and $r9 $r14 $r9
000005b4: fd 9f 05              or $r9 $r15
000005b7: fe 9b 00              mov $xtargets $r9
000005ba: 3e de 05 00           lbra 0x5de
000005be: 98 0f 02            B ld b32 $r15 D[$r0+0x8]
000005c1: b3 34 01 0e           bra b32 $r3 0x1 ne 0x5cf
000005c5: b6 f4 08              shl b32 $r15 0x8
000005c8: 49 ff f8              mov $r9 -0x701
000005cb: 3e d5 05 00           lbra 0x5d5
000005cf: b6 f4 0c            B shl b32 $r15 0xc
000005d2: 49 ff 8f              mov $r9 -0x7001
000005d5: ff e9 94            B and $r9 $r14 $r9
000005d8: fd 9f 05              or $r9 $r15
000005db: fe 9b 00              mov $xtargets $r9
000005de: bd a4               B clear b32 $r10
000005e0: 4d 00 01              mov $r13 0x100
000005e3: 0f 06                 mov $r15 0x6
000005e5: 0b 01                 mov $r11 0x1
000005e7: ff 24 c5              or $r12 $r2 $r4
000005ea: 3e 5a 06 00           lbra 0x65a
000005ee: bc 5a 92            B sub b32 $r9 $r5 $r10
000005f1: a6 9d                 cmp b32 $r9 $r13
000005f3: f4 08 5a              bra b 0x64d
000005f6: 92 d9 01              sub b32 $r9 $r13 0x1
000005f9: fd 9c 04              and $r9 $r12
000005fc: f4 1b 51              bra ne 0x64d
000005ff: b3 30 00 0e           bra b32 $r3 0x0 e 0x60d
00000603: b3 34 02 21           bra b32 $r3 0x2 ne 0x624
00000607: b2 2e                 mov b32 $r14 $r2
00000609: 3e 10 06 00           lbra 0x610
0000060d: bc 2a e0            B add b32 $r14 $r2 $r10
00000610: 33 14 00 5f         B bra b8 $r1 0x0 ne 0x66f
00000614: 94 f9 10              shl b32 $r9 $r15 0x10
00000617: bc a4 f0              add b32 $r15 $r10 $r4
0000061a: ff e9 95              or $r9 $r14 $r9
0000061d: fa f9 06              xdst $r15 $r9
00000620: 3e 41 06 00           lbra 0x641
00000624: 94 fe 10            B shl b32 $r14 $r15 0x10
00000627: bc 2a 90              add b32 $r9 $r2 $r10
0000062a: bc a4 f0              add b32 $r15 $r10 $r4
0000062d: 33 10 00 0e           bra b8 $r1 0x0 e 0x63b
00000631: ff e9 95              or $r9 $r14 $r9
00000634: fa f9 04              xcld $r15 $r9
00000637: 3e 41 06 00           lbra 0x641
0000063b: ff e9 95            B or $r9 $r14 $r9
0000063e: fa f9 05              xdld $r15 $r9
00000641: bc ad a0            B add b32 $r10 $r10 $r13
00000644: 0f 06                 mov $r15 0x6
00000646: 4d 00 01              mov $r13 0x100
00000649: 3e 5a 06 00           lbra 0x65a
0000064d: b3 f0 00 12         B bra b32 $r15 0x0 e 0x65f
00000651: 92 ff 01              sub b32 $r15 $r15 0x1
00000654: 90 f9 02              add b32 $r9 $r15 0x2
00000657: bc b9 d4              shl b32 $r13 $r11 $r9
0000065a: a6 a5               B cmp b32 $r10 $r5
0000065c: f4 1b 92              bra ne 0x5ee
0000065f: b3 64 01 10         B bra b32 $r6 0x1 ne 0x66f
00000663: 33 10 00 0a           bra b8 $r1 0x0 e 0x66d
00000667: f8 07                 xcwait
00000669: 3e 6f 06 00           lbra 0x66f
0000066d: f8 03               B xdwait
0000066f: fe 49 01            B mov $r9 $sp
00000672: 90 99 1c              add b32 $r9 $r9 0x1c
00000675: bf 9f                 ld b32 $r15 D[$r9]
00000677: 89 40 61 00           mov $r9 0x6140
0000067b: bf 99                 ld b32 $r9 D[$r9]
0000067d: a6 f9                 cmp b32 $r15 $r9
0000067f: f4 0b 07              bra e 0x686
00000682: 7e 1b 81 00           lcall 0x811b
00000686: fb 65 04            B mpopaddret $r6 0x4

00000689: f4 30 f8           C  add $sp -0x8
0000068c: 8f 40 61 00           mov $r15 0x6140
00000690: f9 82                 mpush $r8
00000692: bf ff                 ld b32 $r15 D[$r15]
00000694: f4 30 f8              add $sp -0x8
00000697: b4 10 0f              ld b32 $r1 D[$sp+0x3c]
0000069a: fe 49 01              mov $r9 $sp
0000069d: 90 99 30              add b32 $r9 $r9 0x30
000006a0: a0 9f                 st b32 D[$r9] $r15
000006a2: b0 e1 0b              st b32 D[$sp+0x2c] $r14
000006a5: b2 a8                 mov b32 $r8 $r10
000006a7: b2 b6                 mov b32 $r6 $r11
000006a9: b2 c7                 mov b32 $r7 $r12
000006ab: b2 d4                 mov b32 $r4 $r13
000006ad: b4 50 0e              ld b32 $r5 D[$sp+0x38]
000006b0: b4 30 10              ld b32 $r3 D[$sp+0x40]
000006b3: b4 20 11              ld b32 $r2 D[$sp+0x44]
000006b6: b3 14 00 66           bra b32 $r1 0x0 ne 0x71c
000006ba: b0 31 01              st b32 D[$sp+0x4] $r3
000006bd: 95 b9 08              shr b32 $r9 $r11 0x8
000006c0: b5 39 01              st b32 D[$r3+0x4] $r9
000006c3: 01 01                 mov $r1 0x1
000006c5: b0 11 00              st b32 D[$sp] $r1
000006c8: 94 bf 18              shl b32 $r15 $r11 0x18
000006cb: c4 ac ff              and $r12 $r10 0xff
000006ce: 95 a9 08              shr b32 $r9 $r10 0x8
000006d1: fd 9f 05              or $r9 $r15
000006d4: a0 39                 st b32 D[$r3] $r9
000006d6: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
000006d9: b2 1e                 mov b32 $r14 $r1
000006db: 3d b4                 clear b8 $r11
000006dd: b2 5d                 mov b32 $r13 $r5
000006df: 7e 5b 05 00           lcall 0x55b
000006e3: 4e a0 00              mov $r14 0xa0
000006e6: b2 a0                 mov b32 $r0 $r10
000006e8: a6 a5                 cmp b32 $r10 $r5
000006ea: f5 1b 9b 00           bra ne 0x785
000006ee: b0 11 00              st b32 D[$sp] $r1
000006f1: b0 21 01              st b32 D[$sp+0x4] $r2
000006f4: 95 49 08              shr b32 $r9 $r4 0x8
000006f7: b5 29 01              st b32 D[$r2+0x4] $r9
000006fa: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
000006fd: 94 4f 18              shl b32 $r15 $r4 0x18
00000700: 95 79 08              shr b32 $r9 $r7 0x8
00000703: fd 9f 05              or $r9 $r15
00000706: bd e4                 clear b32 $r14
00000708: c4 7c ff              and $r12 $r7 0xff
0000070b: a0 29                 st b32 D[$r2] $r9
0000070d: 3d b4                 clear b8 $r11
0000070f: b2 0d                 mov b32 $r13 $r0
00000711: 7e 5b 05 00           lcall 0x55b
00000715: 4e a1 00              mov $r14 0xa1
00000718: 3e 7e 07 00           lbra 0x77e
0000071c: 0e 01               B mov $r14 0x1
0000071e: a6 1e                 cmp b32 $r1 $r14
00000720: f4 1b 65              bra ne 0x785
00000723: b0 21 01              st b32 D[$sp+0x4] $r2
00000726: 95 d9 08              shr b32 $r9 $r13 0x8
00000729: b5 29 01              st b32 D[$r2+0x4] $r9
0000072c: b0 11 00              st b32 D[$sp] $r1
0000072f: 94 df 18              shl b32 $r15 $r13 0x18
00000732: 95 79 08              shr b32 $r9 $r7 0x8
00000735: fd 9f 05              or $r9 $r15
00000738: a0 29                 st b32 D[$r2] $r9
0000073a: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
0000073d: b2 1e                 mov b32 $r14 $r1
0000073f: f0 c4 ff              and $r12 0xff
00000742: 3d b4                 clear b8 $r11
00000744: b2 5d                 mov b32 $r13 $r5
00000746: 7e 5b 05 00           lcall 0x55b
0000074a: 4e a2 00              mov $r14 0xa2
0000074d: b2 a0                 mov b32 $r0 $r10
0000074f: a6 a5                 cmp b32 $r10 $r5
00000751: f4 1b 34              bra ne 0x785
00000754: b0 11 00              st b32 D[$sp] $r1
00000757: b0 31 01              st b32 D[$sp+0x4] $r3
0000075a: 95 69 08              shr b32 $r9 $r6 0x8
0000075d: b5 39 01              st b32 D[$r3+0x4] $r9
00000760: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00000763: 94 6f 18              shl b32 $r15 $r6 0x18
00000766: 95 89 08              shr b32 $r9 $r8 0x8
00000769: fd 9f 05              or $r9 $r15
0000076c: bd e4                 clear b32 $r14
0000076e: c4 8c ff              and $r12 $r8 0xff
00000771: a0 39                 st b32 D[$r3] $r9
00000773: 3d b4                 clear b8 $r11
00000775: b2 0d                 mov b32 $r13 $r0
00000777: 7e 5b 05 00           lcall 0x55b
0000077b: 4e a3 00              mov $r14 0xa3
0000077e: a6 a0               B cmp b32 $r10 $r0
00000780: f4 1b 05              bra ne 0x785
00000783: bd e4                 clear b32 $r14
00000785: fe 49 01            B mov $r9 $sp
00000788: 90 99 30              add b32 $r9 $r9 0x30
0000078b: bf 9f                 ld b32 $r15 D[$r9]
0000078d: 89 40 61 00           mov $r9 0x6140
00000791: bf 99                 ld b32 $r9 D[$r9]
00000793: b2 ea                 mov b32 $r10 $r14
00000795: a6 f9                 cmp b32 $r15 $r9
00000797: f4 0b 07              bra e 0x79e
0000079a: 7e 1b 81 00           lcall 0x811b
0000079e: f4 30 08            B add $sp 0x8
000007a1: fb 85 08              mpopaddret $r8 0x8

000007a4: f4 30 fc           C  add $sp -0x4
000007a7: 89 40 61 00           mov $r9 0x6140
000007ab: f9 62                 mpush $r6
000007ad: bf 99                 ld b32 $r9 D[$r9]
000007af: fe 4f 01              mov $r15 $sp
000007b2: 90 ff 1c              add b32 $r15 $r15 0x1c
000007b5: b2 a0                 mov b32 $r0 $r10
000007b7: b2 b1                 mov b32 $r1 $r11
000007b9: b2 d2                 mov b32 $r2 $r13
000007bb: b2 e5                 mov b32 $r5 $r14
000007bd: 4b 0c 01              mov $r11 0x10c
000007c0: a0 f9                 st b32 D[$r15] $r9
000007c2: b2 c4                 mov b32 $r4 $r12
000007c4: b4 30 09              ld b32 $r3 D[$sp+0x24]
000007c7: bd c4                 clear b32 $r12
000007c9: b4 60 0a              ld b32 $r6 D[$sp+0x28]
000007cc: 7e a3 11 00           lcall 0x11a3
000007d0: 0b 24                 mov $r11 0x24
000007d2: b2 0a                 mov b32 $r10 $r0
000007d4: 7e 72 12 00           lcall 0x1272
000007d8: 0b 24                 mov $r11 0x24
000007da: c5 ac 90              or $r12 $r10 0x90
000007dd: b2 0a                 mov b32 $r10 $r0
000007df: 7e 59 11 00           lcall 0x1159
000007e3: b3 10 00 22           bra b32 $r1 0x0 e 0x805
000007e7: bd 94                 clear b32 $r9
000007e9: b2 4b                 mov b32 $r11 $r4
000007eb: 0c 01                 mov $r12 0x1
000007ed: b2 0a                 mov b32 $r10 $r0
000007ef: b5 14 02              st b32 D[$r1+0x8] $r4
000007f2: b5 19 03              st b32 D[$r1+0xc] $r9
000007f5: 7e 30 85 00           lcall 0x8530
000007f9: 98 1c 03              ld b32 $r12 D[$r1+0xc]
000007fc: 98 1b 02              ld b32 $r11 D[$r1+0x8]
000007ff: b2 0a                 mov b32 $r10 $r0
00000801: 7e e4 84 00           lcall 0x84e4
00000805: b3 20 00 22         B bra b32 $r2 0x0 e 0x827
00000809: 09 02                 mov $r9 0x2
0000080b: b2 5b                 mov b32 $r11 $r5
0000080d: 0c 01                 mov $r12 0x1
0000080f: b2 0a                 mov b32 $r10 $r0
00000811: b5 25 02              st b32 D[$r2+0x8] $r5
00000814: b5 29 03              st b32 D[$r2+0xc] $r9
00000817: 7e 30 85 00           lcall 0x8530
0000081b: 98 2c 03              ld b32 $r12 D[$r2+0xc]
0000081e: 98 2b 02              ld b32 $r11 D[$r2+0x8]
00000821: b2 0a                 mov b32 $r10 $r0
00000823: 7e e4 84 00           lcall 0x84e4
00000827: b3 30 00 22         B bra b32 $r3 0x0 e 0x849
0000082b: bd 94                 clear b32 $r9
0000082d: b2 6b                 mov b32 $r11 $r6
0000082f: 3d c4                 clear b8 $r12
00000831: b2 0a                 mov b32 $r10 $r0
00000833: b5 36 02              st b32 D[$r3+0x8] $r6
00000836: b5 39 03              st b32 D[$r3+0xc] $r9
00000839: 7e 30 85 00           lcall 0x8530
0000083d: 98 3c 03              ld b32 $r12 D[$r3+0xc]
00000840: 98 3b 02              ld b32 $r11 D[$r3+0x8]
00000843: b2 0a                 mov b32 $r10 $r0
00000845: 7e e4 84 00           lcall 0x84e4
00000849: fe 49 01            B mov $r9 $sp
0000084c: 90 99 1c              add b32 $r9 $r9 0x1c
0000084f: bf 9f                 ld b32 $r15 D[$r9]
00000851: 89 40 61 00           mov $r9 0x6140
00000855: bf 99                 ld b32 $r9 D[$r9]
00000857: a6 f9                 cmp b32 $r15 $r9
00000859: f4 0b 07              bra e 0x860
0000085c: 7e 1b 81 00           lcall 0x811b
00000860: fb 65 04            B mpopaddret $r6 0x4

00000863: 89 40 61 00        C  mov $r9 0x6140
00000867: bf 99                 ld b32 $r9 D[$r9]
00000869: f4 30 fc              add $sp -0x4
0000086c: f4 30 f8              add $sp -0x8
0000086f: fe 4f 01              mov $r15 $sp
00000872: 90 ff 08              add b32 $r15 $r15 0x8
00000875: a0 f9                 st b32 D[$r15] $r9
00000877: 8f 30 03 00           mov $r15 0x330
0000087b: 18 f9 04              ld b8 $r9 D[$r15+0x4]
0000087e: 0a 01                 mov $r10 0x1
00000880: 33 90 00 24           bra b8 $r9 0x0 e 0x8a4
00000884: 89 20 03 00           mov $r9 0x320
00000888: b0 91 00              st b32 D[$sp] $r9
0000088b: 09 02                 mov $r9 0x2
0000088d: b2 fa                 mov b32 $r10 $r15
0000088f: b0 91 01              st b32 D[$sp+0x4] $r9
00000892: 8b 00 03 00           mov $r11 0x300
00000896: bd c4                 clear b32 $r12
00000898: 8d 10 03 00           mov $r13 0x310
0000089c: 0e 01                 mov $r14 0x1
0000089e: 7e a4 07 00           lcall 0x7a4
000008a2: bd a4                 clear b32 $r10
000008a4: fe 49 01            B mov $r9 $sp
000008a7: 90 99 08              add b32 $r9 $r9 0x8
000008aa: bf 9f                 ld b32 $r15 D[$r9]
000008ac: 89 40 61 00           mov $r9 0x6140
000008b0: bf 99                 ld b32 $r9 D[$r9]
000008b2: a6 f9                 cmp b32 $r15 $r9
000008b4: f4 0b 07              bra e 0x8bb
000008b7: 7e 1b 81 00           lcall 0x811b
000008bb: f4 30 08            B add $sp 0x8
000008be: f4 30 04              add $sp 0x4
000008c1: f8 00                 ret

000008c3: f4 30 f8           C  add $sp -0x8
000008c6: 8f 40 61 00           mov $r15 0x6140
000008ca: f9 42                 mpush $r4
000008cc: bf ff                 ld b32 $r15 D[$r15]
000008ce: fe 49 01              mov $r9 $sp
000008d1: 90 99 18              add b32 $r9 $r9 0x18
000008d4: b2 a4                 mov b32 $r4 $r10
000008d6: a0 9f                 st b32 D[$r9] $r15
000008d8: bd f4                 clear b32 $r15
000008da: 92 99 04              sub b32 $r9 $r9 0x4
000008dd: a0 9f                 st b32 D[$r9] $r15
000008df: b2 c2                 mov b32 $r2 $r12
000008e1: 32 b0                 mov b8 $r0 $r11
000008e3: 30 b6 08              cmp b8 $r11 0x8
000008e6: f4 0d 05              bra be 0x8eb
000008e9: 00 08                 mov $r0 0x8
000008eb: b2 2a               B mov b32 $r10 $r2
000008ed: 4b 14 3f              mov $r11 0x3f14
000008f0: 0c 0f                 mov $r12 0xf
000008f2: 7e 23 0c 00           lcall 0xc23
000008f6: b3 a0 00 0c           bra b32 $r10 0x0 e 0x902
000008fa: 7e 87 1d 00           lcall 0x1d87
000008fe: 7e 35 81 00           lcall 0x8135
00000902: b2 2a               B mov b32 $r10 $r2
00000904: 4b 00 3f              mov $r11 0x3f00
00000907: 0c 01                 mov $r12 0x1
00000909: 7e 23 0c 00           lcall 0xc23
0000090d: b3 a0 00 0c           bra b32 $r10 0x0 e 0x919
00000911: 7e 87 1d 00           lcall 0x1d87
00000915: 7e 35 81 00           lcall 0x8135
00000919: fe 41 01            B mov $r1 $sp
0000091c: 90 11 14              add b32 $r1 $r1 0x14
0000091f: b2 2a               B mov b32 $r10 $r2
00000921: 4b 14 3f              mov $r11 0x3f14
00000924: b2 1c                 mov b32 $r12 $r1
00000926: 7e 03 0d 00           lcall 0xd03
0000092a: b3 a0 00 0c           bra b32 $r10 0x0 e 0x936
0000092e: 7e 87 1d 00           lcall 0x1d87
00000932: 7e 35 81 00           lcall 0x8135
00000936: bf 19               B ld b32 $r9 D[$r1]
00000938: f0 94 01              and $r9 0x1
0000093b: f4 0b e4              bra e 0x91f
0000093e: c4 03 ff              and $r3 $r0 0xff
00000941: bd 14                 clear b32 $r1
00000943: bd 04                 clear b32 $r0
00000945: 3e 69 09 00           lbra 0x969
00000949: b2 2a               B mov b32 $r10 $r2
0000094b: b8 0b 20 3f 00        add b32 $r11 $r0 0x3f20
00000950: bc 40 c0              add b32 $r12 $r4 $r0
00000953: 7e 03 0d 00           lcall 0xd03
00000957: b3 a0 00 0c           bra b32 $r10 0x0 e 0x963
0000095b: 7e 87 1d 00           lcall 0x1d87
0000095f: 7e 35 81 00           lcall 0x8135
00000963: 90 11 01            B add b32 $r1 $r1 0x1
00000966: 90 00 04              add b32 $r0 $r0 0x4
00000969: a6 13               B cmp b32 $r1 $r3
0000096b: f4 08 de              bra b 0x949
0000096e: fe 49 01              mov $r9 $sp
00000971: 90 99 18              add b32 $r9 $r9 0x18
00000974: bf 9f                 ld b32 $r15 D[$r9]
00000976: 89 40 61 00           mov $r9 0x6140
0000097a: bf 99                 ld b32 $r9 D[$r9]
0000097c: a6 f9                 cmp b32 $r15 $r9
0000097e: f4 0b 07              bra e 0x985
00000981: 7e 1b 81 00           lcall 0x811b
00000985: fb 45 08            B mpopaddret $r4 0x8

00000988: f4 30 f8           C  add $sp -0x8
0000098b: 8f 40 61 00           mov $r15 0x6140
0000098f: f9 22                 mpush $r2
00000991: bf ff                 ld b32 $r15 D[$r15]
00000993: fe 49 01              mov $r9 $sp
00000996: 90 99 10              add b32 $r9 $r9 0x10
00000999: b2 a2                 mov b32 $r2 $r10
0000099b: a0 9f                 st b32 D[$r9] $r15
0000099d: 4a 70 10              mov $r10 0x1070
000009a0: 7e ed 11 00           lcall 0x11ed
000009a4: b2 a1                 mov b32 $r1 $r10
000009a6: 4a 74 10              mov $r10 0x1074
000009a9: 7e ed 11 00           lcall 0x11ed
000009ad: fe 4f 01              mov $r15 $sp
000009b0: bd 94                 clear b32 $r9
000009b2: 90 ff 0c              add b32 $r15 $r15 0xc
000009b5: b2 a0                 mov b32 $r0 $r10
000009b7: b2 fc                 mov b32 $r12 $r15
000009b9: a0 f9                 st b32 D[$r15] $r9
000009bb: b2 2a                 mov b32 $r10 $r2
000009bd: 4b 04 3f              mov $r11 0x3f04
000009c0: 7e 03 0d 00           lcall 0xd03
000009c4: b3 a0 00 0c           bra b32 $r10 0x0 e 0x9d0
000009c8: 7e 87 1d 00           lcall 0x1d87
000009cc: 7e 35 81 00           lcall 0x8135
000009d0: fe 4f 01            B mov $r15 $sp
000009d3: ff 01 95              or $r9 $r0 $r1
000009d6: 90 ff 0c              add b32 $r15 $r15 0xc
000009d9: b3 90 00 1b           bra b32 $r9 0x0 e 0x9f4
000009dd: bf f9                 ld b32 $r9 D[$r15]
000009df: f1 94 04 01           and $r9 0x104
000009e3: b1 96 04 01           cmp b32 $r9 0x104
000009e7: f0 9c 0b              xbit $r9 $flags z
000009ea: f0 96 01              xor $r9 0x1
000009ed: c6 9a 01              xor $r10 $r9 0x1
000009f0: 3e 47 0a 00           lbra 0xa47
000009f4: bf ff               B ld b32 $r15 D[$r15]
000009f6: e4 f9 04 03           and $r9 $r15 0x304
000009fa: b3 9e 00 03 4b        bra b32 $r9 0x300 ne 0xa45
000009ff: c7 f9 50              extr $r9 $r15 0x10:0x12
00000a02: b3 90 00 08           bra b32 $r9 0x0 e 0xa0a
00000a06: b3 94 04 3f           bra b32 $r9 0x4 ne 0xa45
00000a0a: d9 00 00 00 40      B mov $r9 0x40000000
00000a0f: ff f9 94              and $r9 $r15 $r9
00000a12: f4 1b 33              bra ne 0xa45
00000a15: b0 f6 00              cmp b32 $r15 0x0
00000a18: f4 1e 2d              bra l 0xa45
00000a1b: fe 4c 01              mov $r12 $sp
00000a1e: b2 2a                 mov b32 $r10 $r2
00000a20: 4b 04 01              mov $r11 0x104
00000a23: 90 cc 0c              add b32 $r12 $r12 0xc
00000a26: 7e 03 0d 00           lcall 0xd03
00000a2a: b3 a0 00 0c           bra b32 $r10 0x0 e 0xa36
00000a2e: 7e 87 1d 00           lcall 0x1d87
00000a32: 7e 35 81 00           lcall 0x8135
00000a36: fe 49 01            B mov $r9 $sp
00000a39: 90 99 0c              add b32 $r9 $r9 0xc
00000a3c: bf 99                 ld b32 $r9 D[$r9]
00000a3e: c4 9a 01              and $r10 $r9 0x1
00000a41: 3e 47 0a 00           lbra 0xa47
00000a45: 3d a4               B clear b8 $r10
00000a47: fe 49 01            B mov $r9 $sp
00000a4a: 90 99 10              add b32 $r9 $r9 0x10
00000a4d: bf 9f                 ld b32 $r15 D[$r9]
00000a4f: 89 40 61 00           mov $r9 0x6140
00000a53: bf 99                 ld b32 $r9 D[$r9]
00000a55: a6 f9                 cmp b32 $r15 $r9
00000a57: f4 0b 07              bra e 0xa5e
00000a5a: 7e 1b 81 00           lcall 0x811b
00000a5e: fb 25 08            B mpopaddret $r2 0x8

00000a61: f4 30 fc           C  add $sp -0x4
00000a64: 89 40 61 00           mov $r9 0x6140
00000a68: f9 42                 mpush $r4
00000a6a: bf 99                 ld b32 $r9 D[$r9]
00000a6c: fe 4f 01              mov $r15 $sp
00000a6f: 90 ff 14              add b32 $r15 $r15 0x14
00000a72: b2 a2                 mov b32 $r2 $r10
00000a74: a0 f9                 st b32 D[$r15] $r9
00000a76: 4a 70 10              mov $r10 0x1070
00000a79: 7e ed 11 00           lcall 0x11ed
00000a7d: b2 a1                 mov b32 $r1 $r10
00000a7f: 4a 74 10              mov $r10 0x1074
00000a82: 7e ed 11 00           lcall 0x11ed
00000a86: b2 a0                 mov b32 $r0 $r10
00000a88: b2 2a                 mov b32 $r10 $r2
00000a8a: 7e 88 09 00           lcall 0x988
00000a8e: 33 a0 00 0a           bra b8 $r10 0x0 e 0xa98
00000a92: bd a4                 clear b32 $r10
00000a94: 3e 0e 0b 00           lbra 0xb0e
00000a98: b2 2a               B mov b32 $r10 $r2
00000a9a: 4b 0c 3f              mov $r11 0x3f0c
00000a9d: 8c 00 01 0a           mov $r12 0xa0100
00000aa1: 7e 23 0c 00           lcall 0xc23
00000aa5: b3 a4 00 69           bra b32 $r10 0x0 ne 0xb0e
00000aa9: ff 01 95              or $r9 $r0 $r1
00000aac: f0 9c 0b              xbit $r9 $flags z
00000aaf: f0 96 01              xor $r9 0x1
00000ab2: 32 93                 mov b8 $r3 $r9
00000ab4: 33 94 00 0c           bra b8 $r9 0x0 ne 0xac0
00000ab8: 8c 00 01 0a           mov $r12 0xa0100
00000abc: 3e e7 0a 00           lbra 0xae7
00000ac0: bd 04               B clear b32 $r0
00000ac2: 41 40 3f              mov $r1 0x3f40
00000ac5: d4 00 00 ed fe        mov $r4 0xfeed0000
00000aca: b2 2a               B mov b32 $r10 $r2
00000acc: b2 1b                 mov b32 $r11 $r1
00000ace: ff 04 c5              or $r12 $r0 $r4
00000ad1: 7e 23 0c 00           lcall 0xc23
00000ad5: b3 a4 00 39           bra b32 $r10 0x0 ne 0xb0e
00000ad9: 90 00 01              add b32 $r0 $r0 0x1
00000adc: 90 11 04              add b32 $r1 $r1 0x4
00000adf: b3 04 08 eb           bra b32 $r0 0x8 ne 0xaca
00000ae3: 8c 04 01 0a           mov $r12 0xa0104
00000ae7: b2 2a               B mov b32 $r10 $r2
00000ae9: 4b 0c 3f              mov $r11 0x3f0c
00000aec: 7e 23 0c 00           lcall 0xc23
00000af0: b3 a4 00 1e           bra b32 $r10 0x0 ne 0xb0e
00000af4: 33 30 00 0f           bra b8 $r3 0x0 e 0xb03
00000af8: b2 2a                 mov b32 $r10 $r2
00000afa: 4b 00 3f              mov $r11 0x3f00
00000afd: 0c 03                 mov $r12 0x3
00000aff: 3e 0a 0b 00           lbra 0xb0a
00000b03: b2 2a               B mov b32 $r10 $r2
00000b05: 4b 04 01              mov $r11 0x104
00000b08: 0c 01                 mov $r12 0x1
00000b0a: 7e 23 0c 00         B lcall 0xc23
00000b0e: fe 49 01            B mov $r9 $sp
00000b11: 90 99 14              add b32 $r9 $r9 0x14
00000b14: bf 9f                 ld b32 $r15 D[$r9]
00000b16: 89 40 61 00           mov $r9 0x6140
00000b1a: bf 99                 ld b32 $r9 D[$r9]
00000b1c: a6 f9                 cmp b32 $r15 $r9
00000b1e: f4 0b 07              bra e 0xb25
00000b21: 7e 1b 81 00           lcall 0x811b
00000b25: fb 45 04            B mpopaddret $r4 0x4

00000b28: f4 30 f8           C  add $sp -0x8
00000b2b: 8f 40 61 00           mov $r15 0x6140
00000b2f: f9 22                 mpush $r2
00000b31: bf ff                 ld b32 $r15 D[$r15]
00000b33: fe 49 01              mov $r9 $sp
00000b36: 90 99 10              add b32 $r9 $r9 0x10
00000b39: b2 a1                 mov b32 $r1 $r10
00000b3b: a0 9f                 st b32 D[$r9] $r15
00000b3d: 32 b2                 mov b8 $r2 $r11
00000b3f: 0e 1c                 mov $r14 0x1c
00000b41: b3 a0 00 52           bra b32 $r10 0x0 e 0xb93
00000b45: bd 94                 clear b32 $r9
00000b47: fe 40 01              mov $r0 $sp
00000b4a: bd a4                 clear b32 $r10
00000b4c: 90 00 0c              add b32 $r0 $r0 0xc
00000b4f: 4b 14 01              mov $r11 0x114
00000b52: a0 09                 st b32 D[$r0] $r9
00000b54: b2 0c                 mov b32 $r12 $r0
00000b56: 7e 03 0d 00           lcall 0xd03
00000b5a: b2 ae                 mov b32 $r14 $r10
00000b5c: b3 a4 00 37           bra b32 $r10 0x0 ne 0xb93
00000b60: bf 09                 ld b32 $r9 D[$r0]
00000b62: 0e 11                 mov $r14 0x11
00000b64: b3 94 01 2f           bra b32 $r9 0x1 ne 0xb93
00000b68: 7e 61 0a 00           lcall 0xa61
00000b6c: b2 ae                 mov b32 $r14 $r10
00000b6e: b3 a4 00 25           bra b32 $r10 0x0 ne 0xb93
00000b72: bd a4               B clear b32 $r10
00000b74: 7e 88 09 00           lcall 0x988
00000b78: 33 a0 00 fa           bra b8 $r10 0x0 e 0xb72
00000b7c: b2 1a                 mov b32 $r10 $r1
00000b7e: 32 2b                 mov b8 $r11 $r2
00000b80: bd c4                 clear b32 $r12
00000b82: 7e c3 08 00           lcall 0x8c3
00000b86: bd a4                 clear b32 $r10
00000b88: 4b 18 01              mov $r11 0x118
00000b8b: 0c 01                 mov $r12 0x1
00000b8d: 7e 23 0c 00           lcall 0xc23
00000b91: b2 ae                 mov b32 $r14 $r10
00000b93: fe 49 01            B mov $r9 $sp
00000b96: 90 99 10              add b32 $r9 $r9 0x10
00000b99: bf 9f                 ld b32 $r15 D[$r9]
00000b9b: 89 40 61 00           mov $r9 0x6140
00000b9f: bf 99                 ld b32 $r9 D[$r9]
00000ba1: b2 ea                 mov b32 $r10 $r14
00000ba3: a6 f9                 cmp b32 $r15 $r9
00000ba5: f4 0b 07              bra e 0xbac
00000ba8: 7e 1b 81 00           lcall 0x811b
00000bac: fb 25 08            B mpopaddret $r2 0x8

00000baf: f4 30 fc           C  add $sp -0x4
00000bb2: 89 40 61 00           mov $r9 0x6140
00000bb6: f9 32                 mpush $r3
00000bb8: bf 99                 ld b32 $r9 D[$r9]
00000bba: fe 4f 01              mov $r15 $sp
00000bbd: 90 ff 10              add b32 $r15 $r15 0x10
00000bc0: 32 b2                 mov b8 $r2 $r11
00000bc2: a0 f9                 st b32 D[$r15] $r9
00000bc4: b2 c0                 mov b32 $r0 $r12
00000bc6: b2 d3                 mov b32 $r3 $r13
00000bc8: 0e 1c                 mov $r14 0x1c
00000bca: b3 a4 00 3d           bra b32 $r10 0x0 ne 0xc07
00000bce: 81 00 00 1c           mov $r1 0x1c0000
00000bd2: 8a 00 d0 00         B mov $r10 0xd000
00000bd6: 7e d2 85 00           lcall 0x85d2
00000bda: fd a1 04              and $r10 $r1
00000bdd: a6 a1                 cmp b32 $r10 $r1
00000bdf: f4 1b f3              bra ne 0xbd2
00000be2: 33 20 00 0f           bra b8 $r2 0x0 e 0xbf1
00000be6: 89 00 00 01           mov $r9 0x10000
00000bea: fd 09 05              or $r0 $r9
00000bed: 3e fb 0b 00           lbra 0xbfb
00000bf1: b2 3b               B mov b32 $r11 $r3
00000bf3: 8a 00 d2 00           mov $r10 0xd200
00000bf7: 7e 92 85 00           lcall 0x8592
00000bfb: b2 0b               B mov b32 $r11 $r0
00000bfd: 8a 00 d1 00           mov $r10 0xd100
00000c01: 7e 92 85 00           lcall 0x8592
00000c05: bd e4                 clear b32 $r14
00000c07: fe 49 01            B mov $r9 $sp
00000c0a: 90 99 10              add b32 $r9 $r9 0x10
00000c0d: bf 9f                 ld b32 $r15 D[$r9]
00000c0f: 89 40 61 00           mov $r9 0x6140
00000c13: bf 99                 ld b32 $r9 D[$r9]
00000c15: b2 ea                 mov b32 $r10 $r14
00000c17: a6 f9                 cmp b32 $r15 $r9
00000c19: f4 0b 07              bra e 0xc20
00000c1c: 7e 1b 81 00           lcall 0x811b
00000c20: fb 35 04            B mpopaddret $r3 0x4

00000c23: f4 30 fc           C  add $sp -0x4
00000c26: f9 12                 mpush $r1
00000c28: 81 40 61 00           mov $r1 0x6140
00000c2c: bf 19                 ld b32 $r9 D[$r1]
00000c2e: b2 cd                 mov b32 $r13 $r12
00000c30: fe 40 01              mov $r0 $sp
00000c33: b2 bc                 mov b32 $r12 $r11
00000c35: 90 00 08              add b32 $r0 $r0 0x8
00000c38: 3d b4                 clear b8 $r11
00000c3a: a0 09                 st b32 D[$r0] $r9
00000c3c: 7e af 0b 00           lcall 0xbaf
00000c40: bf 0f                 ld b32 $r15 D[$r0]
00000c42: bf 19                 ld b32 $r9 D[$r1]
00000c44: a6 f9                 cmp b32 $r15 $r9
00000c46: f4 0b 07              bra e 0xc4d
00000c49: 7e 1b 81 00           lcall 0x811b
00000c4d: fb 15 04            B mpopaddret $r1 0x4

00000c50: f4 30 fc           C  add $sp -0x4
00000c53: 8f 40 61 00           mov $r15 0x6140
00000c57: f9 12                 mpush $r1
00000c59: bf ff                 ld b32 $r15 D[$r15]
00000c5b: fe 49 01              mov $r9 $sp
00000c5e: 90 99 08              add b32 $r9 $r9 0x8
00000c61: b2 b1                 mov b32 $r1 $r11
00000c63: a0 9f                 st b32 D[$r9] $r15
00000c65: b2 c0                 mov b32 $r0 $r12
00000c67: b3 c0 00 78           bra b32 $r12 0x0 e 0xcdf
00000c6b: b3 a4 00 74           bra b32 $r10 0x0 ne 0xcdf
00000c6f: 8a 00 d4 00         B mov $r10 0xd400
00000c73: 7e d2 85 00           lcall 0x85d2
00000c77: 33 a0 00 f8           bra b8 $r10 0x0 e 0xc6f
00000c7b: 8a 00 d4 00           mov $r10 0xd400
00000c7f: 8b 00 00 10           mov $r11 0x100000
00000c83: 7e 92 85 00           lcall 0x8592
00000c87: 8a 00 d0 00           mov $r10 0xd000
00000c8b: 7e d2 85 00           lcall 0x85d2
00000c8f: d9 00 00 c0 00        mov $r9 0xc00000
00000c94: 0e 11                 mov $r14 0x11
00000c96: fd a9 04              and $r10 $r9
00000c99: f4 1b 4e              bra ne 0xce7
00000c9c: 8a 00 d5 00           mov $r10 0xd500
00000ca0: 7e d2 85 00           lcall 0x85d2
00000ca4: a0 0a                 st b32 D[$r0] $r10
00000ca6: b2 1a                 mov b32 $r10 $r1
00000ca8: 7e de 67 00           lcall 0x67de
00000cac: 33 a4 00 39           bra b8 $r10 0x0 ne 0xce5
00000cb0: bf 09                 ld b32 $r9 D[$r0]
00000cb2: 8f 00 00 ff           mov $r15 -0x10000
00000cb6: fd 9f 04              and $r9 $r15
00000cb9: df 00 00 df ba        mov $r15 0xbadf0000
00000cbe: a6 9f                 cmp b32 $r9 $r15
00000cc0: f4 1b 25              bra ne 0xce5
00000cc3: 49 20 3f              mov $r9 0x3f20
00000cc6: a6 19               B cmp b32 $r1 $r9
00000cc8: f4 0b 1d              bra e 0xce5
00000ccb: 90 99 04              add b32 $r9 $r9 0x4
00000cce: b3 9e 40 3f f8        bra b32 $r9 0x3f40 ne 0xcc6
00000cd3: 0a 38                 mov $r10 0x38
00000cd5: 7e 87 1d 00           lcall 0x1d87
00000cd9: f8 02                 exit
00000cdb: 3e e5 0c 00           lbra 0xce5
00000cdf: 0e 1c               B mov $r14 0x1c
00000ce1: 3e e7 0c 00           lbra 0xce7
00000ce5: bd e4               B clear b32 $r14
00000ce7: fe 49 01            B mov $r9 $sp
00000cea: 90 99 08              add b32 $r9 $r9 0x8
00000ced: bf 9f                 ld b32 $r15 D[$r9]
00000cef: 89 40 61 00           mov $r9 0x6140
00000cf3: bf 99                 ld b32 $r9 D[$r9]
00000cf5: b2 ea                 mov b32 $r10 $r14
00000cf7: a6 f9                 cmp b32 $r15 $r9
00000cf9: f4 0b 07              bra e 0xd00
00000cfc: 7e 1b 81 00           lcall 0x811b
00000d00: fb 15 04            B mpopaddret $r1 0x4

00000d03: f4 30 fc           C  add $sp -0x4
00000d06: 8f 40 61 00           mov $r15 0x6140
00000d0a: f9 32                 mpush $r3
00000d0c: bf ff                 ld b32 $r15 D[$r15]
00000d0e: fe 49 01              mov $r9 $sp
00000d11: 90 99 10              add b32 $r9 $r9 0x10
00000d14: b2 b1                 mov b32 $r1 $r11
00000d16: b2 c3                 mov b32 $r3 $r12
00000d18: b2 a2                 mov b32 $r2 $r10
00000d1a: a0 9f                 st b32 D[$r9] $r15
00000d1c: 0b 01                 mov $r11 0x1
00000d1e: b2 1c                 mov b32 $r12 $r1
00000d20: bd d4                 clear b32 $r13
00000d22: 7e af 0b 00           lcall 0xbaf
00000d26: b2 a0                 mov b32 $r0 $r10
00000d28: b3 a4 00 0e           bra b32 $r10 0x0 ne 0xd36
00000d2c: b2 2a                 mov b32 $r10 $r2
00000d2e: b2 1b                 mov b32 $r11 $r1
00000d30: b2 3c                 mov b32 $r12 $r3
00000d32: 7e 50 0c 00           lcall 0xc50
00000d36: fe 49 01            B mov $r9 $sp
00000d39: 90 99 10              add b32 $r9 $r9 0x10
00000d3c: bf 9f                 ld b32 $r15 D[$r9]
00000d3e: 89 40 61 00           mov $r9 0x6140
00000d42: bf 99                 ld b32 $r9 D[$r9]
00000d44: b2 0a                 mov b32 $r10 $r0
00000d46: a6 f9                 cmp b32 $r15 $r9
00000d48: f4 0b 07              bra e 0xd4f
00000d4b: 7e 1b 81 00           lcall 0x811b
00000d4f: fb 35 04            B mpopaddret $r3 0x4

00000d52: f4 30 f8           C  add $sp -0x8
00000d55: 8f 40 61 00           mov $r15 0x6140
00000d59: f9 52                 mpush $r5
00000d5b: bf ff                 ld b32 $r15 D[$r15]
00000d5d: fe 49 01              mov $r9 $sp
00000d60: 90 99 1c              add b32 $r9 $r9 0x1c
00000d63: 32 b5                 mov b8 $r5 $r11
00000d65: a0 9f                 st b32 D[$r9] $r15
00000d67: 00 1c                 mov $r0 0x1c
00000d69: 15 a9 04              shr b8 $r9 $r10 0x4
00000d6c: 30 96 02              cmp b8 $r9 0x2
00000d6f: f4 0c 62              bra a 0xdd1
00000d72: c4 91 ff              and $r1 $r9 0xff
00000d75: c4 af 0f              and $r15 $r10 0xf
00000d78: 94 19 02              shl b32 $r9 $r1 0x2
00000d7b: b8 ff 83 23 00        add b32 $r15 $r15 0x2383
00000d80: 94 14 04              shl b32 $r4 $r1 0x4
00000d83: bc 94 90              add b32 $r9 $r9 $r4
00000d86: bc f9 f0              add b32 $r15 $r15 $r9
00000d89: fe 42 01              mov $r2 $sp
00000d8c: 94 f3 02              shl b32 $r3 $r15 0x2
00000d8f: 90 22 18              add b32 $r2 $r2 0x18
00000d92: bd a4                 clear b32 $r10
00000d94: b2 3b                 mov b32 $r11 $r3
00000d96: b2 2c                 mov b32 $r12 $r2
00000d98: 7e 03 0d 00           lcall 0xd03
00000d9c: b2 a0                 mov b32 $r0 $r10
00000d9e: b3 a4 00 33           bra b32 $r10 0x0 ne 0xdd1
00000da2: bf 29                 ld b32 $r9 D[$r2]
00000da4: 00 35                 mov $r0 0x35
00000da6: c4 92 ff              and $r2 $r9 0xff
00000da9: 26 59                 cmp b8 $r5 $r9
00000dab: f4 1b 26              bra ne 0xdd1
00000dae: b2 3b                 mov b32 $r11 $r3
00000db0: bd c4                 clear b32 $r12
00000db2: 7e 23 0c 00           lcall 0xc23
00000db6: 94 1b 06              shl b32 $r11 $r1 0x6
00000db9: b2 a0                 mov b32 $r0 $r10
00000dbb: bc 4b b0              add b32 $r11 $r4 $r11
00000dbe: b2 2c                 mov b32 $r12 $r2
00000dc0: b8 bb 08 8e 00        add b32 $r11 $r11 0x8e08
00000dc5: bd a4                 clear b32 $r10
00000dc7: 7e 23 0c 00           lcall 0xc23
00000dcb: b3 04 00 06           bra b32 $r0 0x0 ne 0xdd1
00000dcf: b2 a0                 mov b32 $r0 $r10
00000dd1: fe 49 01            B mov $r9 $sp
00000dd4: 90 99 1c              add b32 $r9 $r9 0x1c
00000dd7: bf 9f                 ld b32 $r15 D[$r9]
00000dd9: 89 40 61 00           mov $r9 0x6140
00000ddd: bf 99                 ld b32 $r9 D[$r9]
00000ddf: b2 0a                 mov b32 $r10 $r0
00000de1: a6 f9                 cmp b32 $r15 $r9
00000de3: f4 0b 07              bra e 0xdea
00000de6: 7e 1b 81 00           lcall 0x811b
00000dea: fb 55 08            B mpopaddret $r5 0x8

00000ded: f4 30 f4           C  add $sp -0xc
00000df0: 8f 40 61 00           mov $r15 0x6140
00000df4: f9 52                 mpush $r5
00000df6: bf ff                 ld b32 $r15 D[$r15]
00000df8: fe 49 01              mov $r9 $sp
00000dfb: 90 99 20              add b32 $r9 $r9 0x20
00000dfe: b2 b3                 mov b32 $r3 $r11
00000e00: a0 9f                 st b32 D[$r9] $r15
00000e02: b3 b9 00 af 00        bra b32 $r11 0x0 e 0xeb1
00000e07: c4 a4 0f              and $r4 $r10 0xf
00000e0a: 15 a9 04              shr b8 $r9 $r10 0x4
00000e0d: 30 96 02              cmp b8 $r9 0x2
00000e10: f5 0c a1 00           bra a 0xeb1
00000e14: c4 90 ff              and $r0 $r9 0xff
00000e17: 94 09 06              shl b32 $r9 $r0 0x6
00000e1a: fe 41 01              mov $r1 $sp
00000e1d: 94 02 04              shl b32 $r2 $r0 0x4
00000e20: 90 11 1c              add b32 $r1 $r1 0x1c
00000e23: bc 29 50              add b32 $r5 $r2 $r9
00000e26: bd a4                 clear b32 $r10
00000e28: b8 5b 04 8e 00        add b32 $r11 $r5 0x8e04
00000e2d: b2 1c                 mov b32 $r12 $r1
00000e2f: 7e 03 0d 00           lcall 0xd03
00000e33: b3 ad 00 86 00        bra b32 $r10 0x0 ne 0xeb9
00000e38: bf 19                 ld b32 $r9 D[$r1]
00000e3a: f0 94 ff              and $r9 0xff
00000e3d: b3 9a ff 00 7a        bra b32 $r9 0xff e 0xeb7
00000e42: b3 90 00 75           bra b32 $r9 0x0 e 0xeb7
00000e46: a0 19                 st b32 D[$r1] $r9
00000e48: c4 4f ff              and $r15 $r4 0xff
00000e4b: 94 09 02              shl b32 $r9 $r0 0x2
00000e4e: b8 ff 83 23 00        add b32 $r15 $r15 0x2383
00000e53: bc 92 90              add b32 $r9 $r9 $r2
00000e56: b2 12                 mov b32 $r2 $r1
00000e58: bc f9 f0              add b32 $r15 $r15 $r9
00000e5b: fe 41 01              mov $r1 $sp
00000e5e: 94 f0 02              shl b32 $r0 $r15 0x2
00000e61: 90 11 18              add b32 $r1 $r1 0x18
00000e64: bf 2c               B ld b32 $r12 D[$r2]
00000e66: bd a4                 clear b32 $r10
00000e68: b2 0b                 mov b32 $r11 $r0
00000e6a: 7e 23 0c 00           lcall 0xc23
00000e6e: b3 a4 00 1f           bra b32 $r10 0x0 ne 0xe8d
00000e72: b2 0b                 mov b32 $r11 $r0
00000e74: b2 1c                 mov b32 $r12 $r1
00000e76: 7e 03 0d 00           lcall 0xd03
00000e7a: b3 a4 00 13           bra b32 $r10 0x0 ne 0xe8d
00000e7e: bf 2f                 ld b32 $r15 D[$r2]
00000e80: bf 19                 ld b32 $r9 D[$r1]
00000e82: 26 f9                 cmp b8 $r15 $r9
00000e84: f4 1b e0              bra ne 0xe64
00000e87: 20 3f                 st b8 D[$r3] $r15
00000e89: 3e b9 0e 00           lbra 0xeb9
00000e8d: fe 49 01            B mov $r9 $sp
00000e90: 90 99 1c              add b32 $r9 $r9 0x1c
00000e93: bf 9c                 ld b32 $r12 D[$r9]
00000e95: 3d 94                 clear b8 $r9
00000e97: 20 39                 st b8 D[$r3] $r9
00000e99: b3 c0 00 1e           bra b32 $r12 0x0 e 0xeb7
00000e9d: b3 ca ff 00 1a        bra b32 $r12 0xff e 0xeb7
00000ea2: b8 5b 08 8e 00        add b32 $r11 $r5 0x8e08
00000ea7: bd a4                 clear b32 $r10
00000ea9: 7e 23 0c 00           lcall 0xc23
00000ead: 3e b7 0e 00           lbra 0xeb7
00000eb1: 0a 1c               B mov $r10 0x1c
00000eb3: 3e b9 0e 00           lbra 0xeb9
00000eb7: 0a 1a               B mov $r10 0x1a
00000eb9: fe 49 01            B mov $r9 $sp
00000ebc: 90 99 20              add b32 $r9 $r9 0x20
00000ebf: bf 9f                 ld b32 $r15 D[$r9]
00000ec1: 89 40 61 00           mov $r9 0x6140
00000ec5: bf 99                 ld b32 $r9 D[$r9]
00000ec7: a6 f9                 cmp b32 $r15 $r9
00000ec9: f4 0b 07              bra e 0xed0
00000ecc: 7e 1b 81 00           lcall 0x811b
00000ed0: fb 55 0c            B mpopaddret $r5 0xc

00000ed3: 8f 40 61 00        C  mov $r15 0x6140
00000ed7: bf ff                 ld b32 $r15 D[$r15]
00000ed9: f4 30 fc              add $sp -0x4
00000edc: fe 49 01              mov $r9 $sp
00000edf: a0 9f                 st b32 D[$r9] $r15
00000ee1: b2 a9                 mov b32 $r9 $r10
00000ee3: 3e ef 0e 00           lbra 0xeef
00000ee7: 20 9b               B st b8 D[$r9] $r11
00000ee9: 92 cc 01              sub b32 $r12 $r12 0x1
00000eec: 90 99 01              add b32 $r9 $r9 0x1
00000eef: b3 c4 00 f8         B bra b32 $r12 0x0 ne 0xee7
00000ef3: fe 49 01              mov $r9 $sp
00000ef6: bf 9f                 ld b32 $r15 D[$r9]
00000ef8: 89 40 61 00           mov $r9 0x6140
00000efc: bf 99                 ld b32 $r9 D[$r9]
00000efe: a6 f9                 cmp b32 $r15 $r9
00000f00: f4 0b 07              bra e 0xf07
00000f03: 7e 1b 81 00           lcall 0x811b
00000f07: f4 30 04            B add $sp 0x4
00000f0a: f8 00                 ret

00000f0c: 8f 40 61 00        C  mov $r15 0x6140
00000f10: bf ff                 ld b32 $r15 D[$r15]
00000f12: f4 30 fc              add $sp -0x4
00000f15: fe 49 01              mov $r9 $sp
00000f18: a0 9f                 st b32 D[$r9] $r15
00000f1a: bd 94                 clear b32 $r9
00000f1c: 3e 2c 0f 00           lbra 0xf2c
00000f20: 3c b9 f8            B ld b8 $r15 D[$r11+$r9]
00000f23: 92 cc 01              sub b32 $r12 $r12 0x1
00000f26: 3c af 99              st b8 D[$r10+$r9] $r15
00000f29: 90 99 01              add b32 $r9 $r9 0x1
00000f2c: b3 c4 00 f4         B bra b32 $r12 0x0 ne 0xf20
00000f30: fe 49 01              mov $r9 $sp
00000f33: bf 9f                 ld b32 $r15 D[$r9]
00000f35: 89 40 61 00           mov $r9 0x6140
00000f39: bf 99                 ld b32 $r9 D[$r9]
00000f3b: a6 f9                 cmp b32 $r15 $r9
00000f3d: f4 0b 07              bra e 0xf44
00000f40: 7e 1b 81 00           lcall 0x811b
00000f44: f4 30 04            B add $sp 0x4
00000f47: f8 00                 ret

00000f49: f4 30 fc           C  add $sp -0x4
00000f4c: f9 22                 mpush $r2
00000f4e: 81 40 61 00           mov $r1 0x6140
00000f52: bf 19                 ld b32 $r9 D[$r1]
00000f54: b2 a2                 mov b32 $r2 $r10
00000f56: fe 40 01              mov $r0 $sp
00000f59: 4a 00 0b              mov $r10 0xb00
00000f5c: 90 00 0c              add b32 $r0 $r0 0xc
00000f5f: a0 09                 st b32 D[$r0] $r9
00000f61: 7e d2 85 00           lcall 0x85d2
00000f65: bf 2f                 ld b32 $r15 D[$r2]
00000f67: bf 0e                 ld b32 $r14 D[$r0]
00000f69: bf 19                 ld b32 $r9 D[$r1]
00000f6b: bb af 02              sub b32 $r10 $r15
00000f6e: a6 e9                 cmp b32 $r14 $r9
00000f70: f4 0b 07              bra e 0xf77
00000f73: 7e 1b 81 00           lcall 0x811b
00000f77: fb 25 04            B mpopaddret $r2 0x4

00000f7a: f4 30 f4           C  add $sp -0xc
00000f7d: f9 32                 mpush $r3
00000f7f: 81 40 61 00           mov $r1 0x6140
00000f83: bf 19                 ld b32 $r9 D[$r1]
00000f85: b2 a2                 mov b32 $r2 $r10
00000f87: fe 4a 01              mov $r10 $sp
00000f8a: 90 aa 10              add b32 $r10 $r10 0x10
00000f8d: a0 ab                 st b32 D[$r10] $r11
00000f8f: b5 ac 01              st b32 D[$r10+0x4] $r12
00000f92: b2 d3                 mov b32 $r3 $r13
00000f94: fe 40 01              mov $r0 $sp
00000f97: 90 00 18              add b32 $r0 $r0 0x18
00000f9a: a0 09                 st b32 D[$r0] $r9
00000f9c: 7e 49 0f 00           lcall 0xf49
00000fa0: bc 2a 92              sub b32 $r9 $r2 $r10
00000fa3: bf 0f                 ld b32 $r15 D[$r0]
00000fa5: a0 39                 st b32 D[$r3] $r9
00000fa7: bf 19                 ld b32 $r9 D[$r1]
00000fa9: a6 a2                 cmp b32 $r10 $r2
00000fab: f0 ac 08              xbit $r10 $flags c
00000fae: f0 a6 01              xor $r10 0x1
00000fb1: b6 a4 02              shl b32 $r10 0x2
00000fb4: a6 f9                 cmp b32 $r15 $r9
00000fb6: f4 0b 07              bra e 0xfbd
00000fb9: 7e 1b 81 00           lcall 0x811b
00000fbd: fb 35 0c            B mpopaddret $r3 0xc

00000fc0: f4 30 fc           C  add $sp -0x4
00000fc3: 8f 40 61 00           mov $r15 0x6140
00000fc7: f9 22                 mpush $r2
00000fc9: bf ff                 ld b32 $r15 D[$r15]
00000fcb: fe 49 01              mov $r9 $sp
00000fce: b2 a2                 mov b32 $r2 $r10
00000fd0: 90 99 0c              add b32 $r9 $r9 0xc
00000fd3: a0 9f                 st b32 D[$r9] $r15
00000fd5: 4a 00 0c            B mov $r10 0xc00
00000fd8: 7e d2 85 00           lcall 0x85d2
00000fdc: b2 a0                 mov b32 $r0 $r10
00000fde: 4a 00 0b              mov $r10 0xb00
00000fe1: 7e d2 85 00           lcall 0x85d2
00000fe5: b2 a1                 mov b32 $r1 $r10
00000fe7: 4a 00 0c              mov $r10 0xc00
00000fea: 7e d2 85 00           lcall 0x85d2
00000fee: a6 0a                 cmp b32 $r0 $r10
00000ff0: f4 1b e5              bra ne 0xfd5
00000ff3: fe 49 01              mov $r9 $sp
00000ff6: 90 99 0c              add b32 $r9 $r9 0xc
00000ff9: b5 20 01              st b32 D[$r2+0x4] $r0
00000ffc: a0 21                 st b32 D[$r2] $r1
00000ffe: bf 9f                 ld b32 $r15 D[$r9]
00001000: 89 40 61 00           mov $r9 0x6140
00001004: bf 99                 ld b32 $r9 D[$r9]
00001006: a6 f9                 cmp b32 $r15 $r9
00001008: f4 0b 07              bra e 0x100f
0000100b: 7e 1b 81 00           lcall 0x811b
0000100f: fb 25 04            B mpopaddret $r2 0x4

00001012: 8d 40 61 00        C  mov $r13 0x6140
00001016: bf d9                 ld b32 $r9 D[$r13]
00001018: f4 30 fc              add $sp -0x4
0000101b: fe 4e 01              mov $r14 $sp
0000101e: 8f 30 03 00           mov $r15 0x330
00001022: a0 e9                 st b32 D[$r14] $r9
00001024: bd 94                 clear b32 $r9
00001026: 35 f9 4c              st b8 D[$r15+0x4c] $r9
00001029: bf ec                 ld b32 $r12 D[$r14]
0000102b: bf de                 ld b32 $r14 D[$r13]
0000102d: a0 f9                 st b32 D[$r15] $r9
0000102f: b5 f9 02              st b32 D[$r15+0x8] $r9
00001032: 35 f9 1c              st b8 D[$r15+0x1c] $r9
00001035: 35 f9 34              st b8 D[$r15+0x34] $r9
00001038: 09 08                 mov $r9 0x8
0000103a: b5 f9 11              st b32 D[$r15+0x44] $r9
0000103d: b5 f9 05              st b32 D[$r15+0x14] $r9
00001040: b5 f9 0b              st b32 D[$r15+0x2c] $r9
00001043: 09 01                 mov $r9 0x1
00001045: 35 f9 04              st b8 D[$r15+0x4] $r9
00001048: 89 00 80 01           mov $r9 0x18000
0000104c: b5 f9 03              st b32 D[$r15+0xc] $r9
0000104f: 89 40 90 1f           mov $r9 0x1f9040
00001053: b5 f9 04              st b32 D[$r15+0x10] $r9
00001056: 09 01                 mov $r9 0x1
00001058: b5 f9 06              st b32 D[$r15+0x18] $r9
0000105b: 89 00 00 11           mov $r9 0x110000
0000105f: b5 f9 08              st b32 D[$r15+0x20] $r9
00001062: b8 99 00 06 00        add b32 $r9 $r9 0x600
00001067: b5 f9 09              st b32 D[$r15+0x24] $r9
0000106a: 89 80 90 1f           mov $r9 0x1f9080
0000106e: b5 f9 0a              st b32 D[$r15+0x28] $r9
00001071: 09 02                 mov $r9 0x2
00001073: b5 f9 0c              st b32 D[$r15+0x30] $r9
00001076: 89 00 a0 10           mov $r9 0x10a000
0000107a: b5 f9 0e              st b32 D[$r15+0x38] $r9
0000107d: b8 99 00 0e 00        add b32 $r9 $r9 0xe00
00001082: b5 f9 0f              st b32 D[$r15+0x3c] $r9
00001085: 89 00 90 1f           mov $r9 0x1f9000
00001089: b5 f9 10              st b32 D[$r15+0x40] $r9
0000108c: 09 03                 mov $r9 0x3
0000108e: b5 f9 12              st b32 D[$r15+0x48] $r9
00001091: d9 00 80 84 00        mov $r9 0x848000
00001096: b5 f9 14              st b32 D[$r15+0x50] $r9
00001099: b8 99 00 06 00        add b32 $r9 $r9 0x600
0000109e: b5 f9 15              st b32 D[$r15+0x54] $r9
000010a1: 89 c0 91 1f           mov $r9 0x1f91c0
000010a5: b5 f9 16              st b32 D[$r15+0x58] $r9
000010a8: 09 04                 mov $r9 0x4
000010aa: b5 f9 17              st b32 D[$r15+0x5c] $r9
000010ad: a6 ce                 cmp b32 $r12 $r14
000010af: f4 0b 07              bra e 0x10b6
000010b2: 7e 1b 81 00           lcall 0x811b
000010b6: f4 30 04            B add $sp 0x4
000010b9: f8 00                 ret

000010bb: 8f 40 61 00        C  mov $r15 0x6140
000010bf: bf ff                 ld b32 $r15 D[$r15]
000010c1: f4 30 fc              add $sp -0x4
000010c4: fe 49 01              mov $r9 $sp
000010c7: a0 9f                 st b32 D[$r9] $r15
000010c9: 8a 00 c0 01         B mov $r10 0x1c000
000010cd: 7e d2 85 00           lcall 0x85d2
000010d1: c7 aa 4c              extr $r10 $r10 0xc:0xe
000010d4: b3 a0 00 14           bra b32 $r10 0x0 e 0x10e8
000010d8: b3 a0 01 f1           bra b32 $r10 0x1 e 0x10c9
000010dc: 0a 15                 mov $r10 0x15
000010de: 7e 87 1d 00           lcall 0x1d87
000010e2: f8 02                 exit
000010e4: 3e c9 10 00           lbra 0x10c9
000010e8: fe 49 01            B mov $r9 $sp
000010eb: bf 9f                 ld b32 $r15 D[$r9]
000010ed: 89 40 61 00           mov $r9 0x6140
000010f1: bf 99                 ld b32 $r9 D[$r9]
000010f3: a6 f9                 cmp b32 $r15 $r9
000010f5: f4 0b 07              bra e 0x10fc
000010f8: 7e 1b 81 00           lcall 0x811b
000010fc: f4 30 04            B add $sp 0x4
000010ff: f8 00                 ret

00001101: f4 30 fc           C  add $sp -0x4
00001104: f9 32                 mpush $r3
00001106: 83 40 61 00           mov $r3 0x6140
0000110a: bf 39                 ld b32 $r9 D[$r3]
0000110c: b2 a0                 mov b32 $r0 $r10
0000110e: b2 b1                 mov b32 $r1 $r11
00001110: fe 42 01              mov $r2 $sp
00001113: 90 22 10              add b32 $r2 $r2 0x10
00001116: a0 29                 st b32 D[$r2] $r9
00001118: 7e bb 10 00           lcall 0x10bb
0000111c: b2 0b                 mov b32 $r11 $r0
0000111e: 8a 00 c1 01           mov $r10 0x1c100
00001122: 7e 92 85 00           lcall 0x8592
00001126: b2 1b                 mov b32 $r11 $r1
00001128: 8a 00 c2 01           mov $r10 0x1c200
0000112c: 7e 92 85 00           lcall 0x8592
00001130: db f2 00 00 80        mov $r11 0x800000f2
00001135: 8a 00 c0 01           mov $r10 0x1c000
00001139: 7e 92 85 00           lcall 0x8592
0000113d: 8a 00 c0 01           mov $r10 0x1c000
00001141: 7e d2 85 00           lcall 0x85d2
00001145: 7e bb 10 00           lcall 0x10bb
00001149: bf 2f                 ld b32 $r15 D[$r2]
0000114b: bf 39                 ld b32 $r9 D[$r3]
0000114d: a6 f9                 cmp b32 $r15 $r9
0000114f: f4 0b 07              bra e 0x1156
00001152: 7e 1b 81 00           lcall 0x811b
00001156: fb 35 04            B mpopaddret $r3 0x4

00001159: 8f 40 61 00        C  mov $r15 0x6140
0000115d: bf ff                 ld b32 $r15 D[$r15]
0000115f: f4 30 fc              add $sp -0x4
00001162: fe 49 01              mov $r9 $sp
00001165: a0 9f                 st b32 D[$r9] $r15
00001167: 18 a9 04              ld b8 $r9 D[$r10+0x4]
0000116a: 98 af 03              ld b32 $r15 D[$r10+0xc]
0000116d: 33 90 00 14           bra b8 $r9 0x0 e 0x1181
00001171: 94 ba 06              shl b32 $r10 $r11 0x6
00001174: b2 cb                 mov b32 $r11 $r12
00001176: bc af a0              add b32 $r10 $r10 $r15
00001179: 7e 92 85 00           lcall 0x8592
0000117d: 3e 8a 11 00           lbra 0x118a
00001181: bc bf a0            B add b32 $r10 $r11 $r15
00001184: b2 cb                 mov b32 $r11 $r12
00001186: 7e 01 11 00           lcall 0x1101
0000118a: fe 49 01            B mov $r9 $sp
0000118d: bf 9f                 ld b32 $r15 D[$r9]
0000118f: 89 40 61 00           mov $r9 0x6140
00001193: bf 99                 ld b32 $r9 D[$r9]
00001195: a6 f9                 cmp b32 $r15 $r9
00001197: f4 0b 07              bra e 0x119e
0000119a: 7e 1b 81 00           lcall 0x811b
0000119e: f4 30 04            B add $sp 0x4
000011a1: f8 00                 ret

000011a3: 8f 40 61 00        C  mov $r15 0x6140
000011a7: bf ff                 ld b32 $r15 D[$r15]
000011a9: f4 30 fc              add $sp -0x4
000011ac: fe 49 01              mov $r9 $sp
000011af: a0 9f                 st b32 D[$r9] $r15
000011b1: 18 a9 04              ld b8 $r9 D[$r10+0x4]
000011b4: 98 af 02              ld b32 $r15 D[$r10+0x8]
000011b7: 33 90 00 14           bra b8 $r9 0x0 e 0x11cb
000011bb: 94 ba 06              shl b32 $r10 $r11 0x6
000011be: b2 cb                 mov b32 $r11 $r12
000011c0: bc af a0              add b32 $r10 $r10 $r15
000011c3: 7e 92 85 00           lcall 0x8592
000011c7: 3e d4 11 00           lbra 0x11d4
000011cb: bc bf a0            B add b32 $r10 $r11 $r15
000011ce: b2 cb                 mov b32 $r11 $r12
000011d0: 7e 01 11 00           lcall 0x1101
000011d4: fe 49 01            B mov $r9 $sp
000011d7: bf 9f                 ld b32 $r15 D[$r9]
000011d9: 89 40 61 00           mov $r9 0x6140
000011dd: bf 99                 ld b32 $r9 D[$r9]
000011df: a6 f9                 cmp b32 $r15 $r9
000011e1: f4 0b 07              bra e 0x11e8
000011e4: 7e 1b 81 00           lcall 0x811b
000011e8: f4 30 04            B add $sp 0x4
000011eb: f8 00                 ret

000011ed: f4 30 fc           C  add $sp -0x4
000011f0: 8f 40 61 00           mov $r15 0x6140
000011f4: f9 12                 mpush $r1
000011f6: bf ff                 ld b32 $r15 D[$r15]
000011f8: fe 49 01              mov $r9 $sp
000011fb: 90 99 08              add b32 $r9 $r9 0x8
000011fe: b2 a1                 mov b32 $r1 $r10
00001200: a0 9f                 st b32 D[$r9] $r15
00001202: 7e bb 10 00           lcall 0x10bb
00001206: 8a 00 c1 01           mov $r10 0x1c100
0000120a: b2 1b                 mov b32 $r11 $r1
0000120c: 7e 92 85 00           lcall 0x8592
00001210: db f1 00 00 80        mov $r11 0x800000f1
00001215: 8a 00 c0 01           mov $r10 0x1c000
00001219: 7e 92 85 00           lcall 0x8592
0000121d: 8a 00 c0 01           mov $r10 0x1c000
00001221: 7e d2 85 00           lcall 0x85d2
00001225: 7e bb 10 00           lcall 0x10bb
00001229: 8a 00 c2 01           mov $r10 0x1c200
0000122d: 7e d2 85 00           lcall 0x85d2
00001231: 89 00 00 ff           mov $r9 -0x10000
00001235: b2 a0                 mov b32 $r0 $r10
00001237: ff a9 94              and $r9 $r10 $r9
0000123a: df 00 00 df ba        mov $r15 0xbadf0000
0000123f: a6 9f                 cmp b32 $r9 $r15
00001241: f4 1b 15              bra ne 0x1256
00001244: b2 1a                 mov b32 $r10 $r1
00001246: 7e e3 20 00           lcall 0x20e3
0000124a: 33 a4 00 0c           bra b8 $r10 0x0 ne 0x1256
0000124e: 0a 15                 mov $r10 0x15
00001250: 7e 87 1d 00           lcall 0x1d87
00001254: f8 02                 exit
00001256: fe 49 01            B mov $r9 $sp
00001259: 90 99 08              add b32 $r9 $r9 0x8
0000125c: bf 9f                 ld b32 $r15 D[$r9]
0000125e: 89 40 61 00           mov $r9 0x6140
00001262: bf 99                 ld b32 $r9 D[$r9]
00001264: b2 0a                 mov b32 $r10 $r0
00001266: a6 f9                 cmp b32 $r15 $r9
00001268: f4 0b 07              bra e 0x126f
0000126b: 7e 1b 81 00           lcall 0x811b
0000126f: fb 15 04            B mpopaddret $r1 0x4

00001272: 8f 40 61 00        C  mov $r15 0x6140
00001276: bf ff                 ld b32 $r15 D[$r15]
00001278: f4 30 fc              add $sp -0x4
0000127b: fe 49 01              mov $r9 $sp
0000127e: a0 9f                 st b32 D[$r9] $r15
00001280: 18 a9 04              ld b8 $r9 D[$r10+0x4]
00001283: 98 af 03              ld b32 $r15 D[$r10+0xc]
00001286: 33 90 00 12           bra b8 $r9 0x0 e 0x1298
0000128a: 94 ba 06              shl b32 $r10 $r11 0x6
0000128d: bc af a0              add b32 $r10 $r10 $r15
00001290: 7e d2 85 00           lcall 0x85d2
00001294: 3e 9f 12 00           lbra 0x129f
00001298: bc bf a0            B add b32 $r10 $r11 $r15
0000129b: 7e ed 11 00           lcall 0x11ed
0000129f: fe 49 01            B mov $r9 $sp
000012a2: bf 9f                 ld b32 $r15 D[$r9]
000012a4: 89 40 61 00           mov $r9 0x6140
000012a8: bf 99                 ld b32 $r9 D[$r9]
000012aa: a6 f9                 cmp b32 $r15 $r9
000012ac: f4 0b 07              bra e 0x12b3
000012af: 7e 1b 81 00           lcall 0x811b
000012b3: f4 30 04            B add $sp 0x4
000012b6: f8 00                 ret

000012b8: f4 30 fc           C  add $sp -0x4
000012bb: 89 40 61 00           mov $r9 0x6140
000012bf: f9 22                 mpush $r2
000012c1: bf 99                 ld b32 $r9 D[$r9]
000012c3: fe 4f 01              mov $r15 $sp
000012c6: 90 ff 0c              add b32 $r15 $r15 0xc
000012c9: b2 a2                 mov b32 $r2 $r10
000012cb: a0 f9                 st b32 D[$r15] $r9
000012cd: 18 a9 04              ld b8 $r9 D[$r10+0x4]
000012d0: b2 b0                 mov b32 $r0 $r11
000012d2: 98 af 02              ld b32 $r15 D[$r10+0x8]
000012d5: 33 90 00 12           bra b8 $r9 0x0 e 0x12e7
000012d9: 94 ba 06              shl b32 $r10 $r11 0x6
000012dc: bc af a0              add b32 $r10 $r10 $r15
000012df: 7e d2 85 00           lcall 0x85d2
000012e3: 3e 27 13 00           lbra 0x1327
000012e7: bc bf a0            B add b32 $r10 $r11 $r15
000012ea: 7e ed 11 00           lcall 0x11ed
000012ee: b2 a1                 mov b32 $r1 $r10
000012f0: b3 04 2c 35           bra b32 $r0 0x2c ne 0x1325
000012f4: 89 00 00 ff           mov $r9 -0x10000
000012f8: df 00 00 df ba        mov $r15 0xbadf0000
000012fd: ff a9 94              and $r9 $r10 $r9
00001300: a6 9f                 cmp b32 $r9 $r15
00001302: f4 1b 23              bra ne 0x1325
00001305: bd 04                 clear b32 $r0
00001307: 98 2a 02            B ld b32 $r10 D[$r2+0x8]
0000130a: 90 aa 2c              add b32 $r10 $r10 0x2c
0000130d: 7e ed 11 00           lcall 0x11ed
00001311: a6 a1                 cmp b32 $r10 $r1
00001313: f4 1b 14              bra ne 0x1327
00001316: 90 00 01              add b32 $r0 $r0 0x1
00001319: b3 04 03 ee           bra b32 $r0 0x3 ne 0x1307
0000131d: 0a 15                 mov $r10 0x15
0000131f: 7e 87 1d 00           lcall 0x1d87
00001323: f8 02                 exit
00001325: b2 1a               B mov b32 $r10 $r1
00001327: fe 49 01            B mov $r9 $sp
0000132a: 90 99 0c              add b32 $r9 $r9 0xc
0000132d: bf 9f                 ld b32 $r15 D[$r9]
0000132f: 89 40 61 00           mov $r9 0x6140
00001333: bf 99                 ld b32 $r9 D[$r9]
00001335: a6 f9                 cmp b32 $r15 $r9
00001337: f4 0b 07              bra e 0x133e
0000133a: 7e 1b 81 00           lcall 0x811b
0000133e: fb 25 04            B mpopaddret $r2 0x4

00001341: f4 30 fc           C  add $sp -0x4
00001344: 8f 40 61 00           mov $r15 0x6140
00001348: f9 42                 mpush $r4
0000134a: bf ff                 ld b32 $r15 D[$r15]
0000134c: fe 49 01              mov $r9 $sp
0000134f: 90 99 14              add b32 $r9 $r9 0x14
00001352: 32 a3                 mov b8 $r3 $r10
00001354: a0 9f                 st b32 D[$r9] $r15
00001356: 32 b4                 mov b8 $r4 $r11
00001358: 33 a4 00 0c           bra b8 $r10 0x0 ne 0x1364
0000135c: bd 24                 clear b32 $r2
0000135e: bd 14                 clear b32 $r1
00001360: 3e 78 13 00           lbra 0x1378
00001364: 8a 40 00 11         B mov $r10 0x110040
00001368: 7e ed 11 00           lcall 0x11ed
0000136c: b2 a2                 mov b32 $r2 $r10
0000136e: 8a 44 00 11           mov $r10 0x110044
00001372: 7e ed 11 00           lcall 0x11ed
00001376: b2 a1                 mov b32 $r1 $r10
00001378: 7e 75 6f 00         B lcall 0x6f75
0000137c: b2 a0                 mov b32 $r0 $r10
0000137e: b3 ad 00 85 00        bra b32 $r10 0x0 ne 0x1403
00001383: 8a c0 03 11           mov $r10 0x1103c0
00001387: 7e ed 11 00           lcall 0x11ed
0000138b: c5 ab 01              or $r11 $r10 0x1
0000138e: 8a c0 03 11           mov $r10 0x1103c0
00001392: 7e 01 11 00           lcall 0x1101
00001396: 90 00 01            B add b32 $r0 $r0 0x1
00001399: 8a c0 03 11           mov $r10 0x1103c0
0000139d: 7e ed 11 00           lcall 0x11ed
000013a1: b3 04 0a f5           bra b32 $r0 0xa ne 0x1396
000013a5: 8a c0 03 11           mov $r10 0x1103c0
000013a9: 7e ed 11 00           lcall 0x11ed
000013ad: 09 fe                 mov $r9 -0x2
000013af: bd 04                 clear b32 $r0
000013b1: ff a9 b4              and $r11 $r10 $r9
000013b4: 8a c0 03 11           mov $r10 0x1103c0
000013b8: 7e 01 11 00           lcall 0x1101
000013bc: 90 00 01            B add b32 $r0 $r0 0x1
000013bf: 8a c0 03 11           mov $r10 0x1103c0
000013c3: 7e ed 11 00           lcall 0x11ed
000013c7: b3 04 0a f5           bra b32 $r0 0xa ne 0x13bc
000013cb: 32 4a                 mov b8 $r10 $r4
000013cd: 7e 3b 6f 00           lcall 0x6f3b
000013d1: b2 a0                 mov b32 $r0 $r10
000013d3: b3 a4 00 30           bra b32 $r10 0x0 ne 0x1403
000013d7: 7e 75 6e 00           lcall 0x6e75
000013db: b2 a0                 mov b32 $r0 $r10
000013dd: b3 a4 00 26           bra b32 $r10 0x0 ne 0x1403
000013e1: 7e cf 6e 00           lcall 0x6ecf
000013e5: b2 a0                 mov b32 $r0 $r10
000013e7: b3 a4 00 1c           bra b32 $r10 0x0 ne 0x1403
000013eb: 33 30 00 18           bra b8 $r3 0x0 e 0x1403
000013ef: b2 2b                 mov b32 $r11 $r2
000013f1: 8a 40 00 11           mov $r10 0x110040
000013f5: 7e 01 11 00           lcall 0x1101
000013f9: b2 1b                 mov b32 $r11 $r1
000013fb: 8a 44 00 11           mov $r10 0x110044
000013ff: 7e 01 11 00           lcall 0x1101
00001403: fe 49 01            B mov $r9 $sp
00001406: 90 99 14              add b32 $r9 $r9 0x14
00001409: bf 9f                 ld b32 $r15 D[$r9]
0000140b: 89 40 61 00           mov $r9 0x6140
0000140f: bf 99                 ld b32 $r9 D[$r9]
00001411: b2 0a                 mov b32 $r10 $r0
00001413: a6 f9                 cmp b32 $r15 $r9
00001415: f4 0b 07              bra e 0x141c
00001418: 7e 1b 81 00           lcall 0x811b
0000141c: fb 45 04            B mpopaddret $r4 0x4

0000141f: 89 40 61 00        C  mov $r9 0x6140
00001423: bf 99                 ld b32 $r9 D[$r9]
00001425: f4 30 fc              add $sp -0x4
00001428: fe 4f 01              mov $r15 $sp
0000142b: 8a 28 81 11           mov $r10 0x118128
0000142f: a0 f9                 st b32 D[$r15] $r9
00001431: 7e ed 11 00           lcall 0x11ed
00001435: f0 a4 01              and $r10 0x1
00001438: f4 0b 19              bra e 0x1451
0000143b: 8a 34 82 11           mov $r10 0x118234
0000143f: 7e ed 11 00           lcall 0x11ed
00001443: f0 a4 ff              and $r10 0xff
00001446: b3 ae ff 00 0b        bra b32 $r10 0xff ne 0x1451
0000144b: bd a4                 clear b32 $r10
0000144d: 3e 53 14 00           lbra 0x1453
00001451: 0a 74               B mov $r10 0x74
00001453: fe 49 01            B mov $r9 $sp
00001456: bf 9f                 ld b32 $r15 D[$r9]
00001458: 89 40 61 00           mov $r9 0x6140
0000145c: bf 99                 ld b32 $r9 D[$r9]
0000145e: a6 f9                 cmp b32 $r15 $r9
00001460: f4 0b 07              bra e 0x1467
00001463: 7e 1b 81 00           lcall 0x811b
00001467: f4 30 04            B add $sp 0x4
0000146a: f8 00                 ret

0000146c: f4 30 f8           C  add $sp -0x8
0000146f: 8f 40 61 00           mov $r15 0x6140
00001473: f9 12                 mpush $r1
00001475: bf ff                 ld b32 $r15 D[$r15]
00001477: fe 49 01              mov $r9 $sp
0000147a: 90 99 0c              add b32 $r9 $r9 0xc
0000147d: b2 a1                 mov b32 $r1 $r10
0000147f: a0 9f                 st b32 D[$r9] $r15
00001481: bd 94                 clear b32 $r9
00001483: fe 40 01              mov $r0 $sp
00001486: 90 00 08              add b32 $r0 $r0 0x8
00001489: a0 09                 st b32 D[$r0] $r9
0000148b: b2 0a                 mov b32 $r10 $r0
0000148d: 7e 17 68 00           lcall 0x6817
00001491: 0e 4e                 mov $r14 0x4e
00001493: b3 a4 00 0f           bra b32 $r10 0x0 ne 0x14a2
00001497: bf 09                 ld b32 $r9 D[$r0]
00001499: 0e 23                 mov $r14 0x23
0000149b: a6 19                 cmp b32 $r1 $r9
0000149d: f4 08 05              bra b 0x14a2
000014a0: bd e4                 clear b32 $r14
000014a2: fe 49 01            B mov $r9 $sp
000014a5: 90 99 0c              add b32 $r9 $r9 0xc
000014a8: bf 9f                 ld b32 $r15 D[$r9]
000014aa: 89 40 61 00           mov $r9 0x6140
000014ae: bf 99                 ld b32 $r9 D[$r9]
000014b0: b2 ea                 mov b32 $r10 $r14
000014b2: a6 f9                 cmp b32 $r15 $r9
000014b4: f4 0b 07              bra e 0x14bb
000014b7: 7e 1b 81 00           lcall 0x811b
000014bb: fb 15 08            B mpopaddret $r1 0x8

000014be: 8f 40 61 00        C  mov $r15 0x6140
000014c2: bf ff                 ld b32 $r15 D[$r15]
000014c4: f4 30 fc              add $sp -0x4
000014c7: fe 49 01              mov $r9 $sp
000014ca: 8a 00 02 01           mov $r10 0x10200
000014ce: a0 9f                 st b32 D[$r9] $r15
000014d0: 7e d2 85 00           lcall 0x85d2
000014d4: 89 00 00 10           mov $r9 0x100000
000014d8: fd a9 04              and $r10 $r9
000014db: f4 1b 14              bra ne 0x14ef
000014de: da 34 04 82 00        mov $r10 0x820434
000014e3: 7e ed 11 00           lcall 0x11ed
000014e7: 0e 6e                 mov $r14 0x6e
000014e9: f0 a4 01              and $r10 0x1
000014ec: f4 0b 05              bra e 0x14f1
000014ef: bd e4               B clear b32 $r14
000014f1: fe 49 01            B mov $r9 $sp
000014f4: bf 9f                 ld b32 $r15 D[$r9]
000014f6: 89 40 61 00           mov $r9 0x6140
000014fa: bf 99                 ld b32 $r9 D[$r9]
000014fc: b2 ea                 mov b32 $r10 $r14
000014fe: a6 f9                 cmp b32 $r15 $r9
00001500: f4 0b 07              bra e 0x1507
00001503: 7e 1b 81 00           lcall 0x811b
00001507: f4 30 04            B add $sp 0x4
0000150a: f8 00                 ret

0000150c: 89 40 61 00        C  mov $r9 0x6140
00001510: bf 99                 ld b32 $r9 D[$r9]
00001512: f4 30 fc              add $sp -0x4
00001515: fe 4f 01              mov $r15 $sp
00001518: 4a 00 4f              mov $r10 0x4f00
0000151b: a0 f9                 st b32 D[$r15] $r9
0000151d: 7e d2 85 00           lcall 0x85d2
00001521: 0e 32                 mov $r14 0x32
00001523: c7 aa e8              extr $r10 $r10 0x8:0xf
00001526: b3 a4 01 06           bra b32 $r10 0x1 ne 0x152c
0000152a: bd e4                 clear b32 $r14
0000152c: fe 49 01            B mov $r9 $sp
0000152f: bf 9f                 ld b32 $r15 D[$r9]
00001531: 89 40 61 00           mov $r9 0x6140
00001535: bf 99                 ld b32 $r9 D[$r9]
00001537: b2 ea                 mov b32 $r10 $r14
00001539: a6 f9                 cmp b32 $r15 $r9
0000153b: f4 0b 07              bra e 0x1542
0000153e: 7e 1b 81 00           lcall 0x811b
00001542: f4 30 04            B add $sp 0x4
00001545: f8 00                 ret

00001547: f4 30 fc           C  add $sp -0x4
0000154a: 8f 40 61 00           mov $r15 0x6140
0000154e: f9 12                 mpush $r1
00001550: bf ff                 ld b32 $r15 D[$r15]
00001552: fe 49 01              mov $r9 $sp
00001555: 90 99 08              add b32 $r9 $r9 0x8
00001558: de ff ff ff 0f        mov $r14 0xfffffff
0000155d: a0 9f                 st b32 D[$r9] $r15
0000155f: 89 00 00 00           mov $r9 0x0
00001563: ff 9e 14              and $r1 $r9 $r14
00001566: 89 00 8a 00           mov $r9 0x8a00
0000156a: 4a 00 42              mov $r10 0x4200
0000156d: ff 9e 04              and $r0 $r9 $r14
00001570: 7e d2 85 00           lcall 0x85d2
00001574: bd f4                 clear b32 $r15
00001576: f1 a4 ff 01           and $r10 0x1ff
0000157a: dc 00 00 00 03        mov $r12 0x3000000
0000157f: dd ff ff ff 00        mov $r13 0xffffff
00001584: 3e a3 15 00           lbra 0x15a3
00001588: fe fe 02            B ptlb $r14 $r15
0000158b: ff ec 94              and $r9 $r14 $r12
0000158e: f4 0b 12              bra e 0x15a0
00001591: ff ed 94              and $r9 $r14 $r13
00001594: a6 91                 cmp b32 $r9 $r1
00001596: f4 08 08              bra b 0x159e
00001599: a6 90                 cmp b32 $r9 $r0
0000159b: f4 08 05              bra b 0x15a0
0000159e: f9 f8               B itlb $r15
000015a0: 90 ff 01            B add b32 $r15 $r15 0x1
000015a3: a6 fa               B cmp b32 $r15 $r10
000015a5: f4 08 e3              bra b 0x1588
000015a8: fe 49 01              mov $r9 $sp
000015ab: 90 99 08              add b32 $r9 $r9 0x8
000015ae: bf 9f                 ld b32 $r15 D[$r9]
000015b0: 89 40 61 00           mov $r9 0x6140
000015b4: bf 99                 ld b32 $r9 D[$r9]
000015b6: a6 f9                 cmp b32 $r15 $r9
000015b8: f4 0b 07              bra e 0x15bf
000015bb: 7e 1b 81 00           lcall 0x811b
000015bf: fb 15 04            B mpopaddret $r1 0x4

000015c2: fc f0              C  pop $r15
000015c4: f4 30 fc              add $sp -0x4
000015c7: f9 f0                 push $r15
000015c9: 8f 40 61 00           mov $r15 0x6140
000015cd: f4 30 cc              add $sp -0x34
000015d0: f9 82                 mpush $r8
000015d2: bf ff                 ld b32 $r15 D[$r15]
000015d4: fe 49 01              mov $r9 $sp
000015d7: 90 99 54              add b32 $r9 $r9 0x54
000015da: b2 c5                 mov b32 $r5 $r12
000015dc: a0 9f                 st b32 D[$r9] $r15
000015de: bf af                 ld b32 $r15 D[$r10]
000015e0: b2 d8                 mov b32 $r8 $r13
000015e2: b0 e1 17              st b32 D[$sp+0x5c] $r14
000015e5: b4 c0 17              ld b32 $r12 D[$sp+0x5c]
000015e8: b4 d0 18              ld b32 $r13 D[$sp+0x60]
000015eb: b0 d1 0a              st b32 D[$sp+0x28] $r13
000015ee: b0 c1 09              st b32 D[$sp+0x24] $r12
000015f1: b2 a4                 mov b32 $r4 $r10
000015f3: 34 d0 64              ld b8 $r13 D[$sp+0x64]
000015f6: d9 b3 60 1a 37        mov $r9 0x371a60b3
000015fb: a6 f9                 cmp b32 $r15 $r9
000015fd: f5 1b fc 02           bra ne 0x18f9
00001601: 98 af 01              ld b32 $r15 D[$r10+0x4]
00001604: d9 21 ae 3a dc        mov $r9 0xdc3aae21
00001609: a6 f9                 cmp b32 $r15 $r9
0000160b: f5 1b ee 02           bra ne 0x18f9
0000160f: 98 a9 02              ld b32 $r9 D[$r10+0x8]
00001612: b3 9d 01 e7 02        bra b32 $r9 0x1 ne 0x18f9
00001617: 98 a9 03              ld b32 $r9 D[$r10+0xc]
0000161a: b3 9d 00 df 02        bra b32 $r9 0x0 ne 0x18f9
0000161f: 98 a1 2b              ld b32 $r1 D[$r10+0xac]
00001622: 98 ae 1d              ld b32 $r14 D[$r10+0x74]
00001625: 98 a0 2a              ld b32 $r0 D[$r10+0xa8]
00001628: 98 af 1c              ld b32 $r15 D[$r10+0x70]
0000162b: a6 e1                 cmp b32 $r14 $r1
0000162d: f5 0c d3 02           bra a 0x1900
00001631: f4 1b 09              bra ne 0x163a
00001634: a6 f0                 cmp b32 $r15 $r0
00001636: f5 0c ca 02           bra a 0x1900
0000163a: ff f0 95            B or $r9 $r15 $r0
0000163d: 82 ff ff 01           mov $r2 0x1ffff
00001641: 4a 8e 00              mov $r10 0x8e
00001644: fd 92 04              and $r9 $r2
00001647: f5 1b d8 02           bra ne 0x191f
0000164b: b3 e4 00 0a           bra b32 $r14 0x0 ne 0x1655
0000164f: a6 f2                 cmp b32 $r15 $r2
00001651: f5 0d af 02           bra be 0x1900
00001655: 33 d4 00 27         B bra b8 $r13 0x0 ne 0x167c
00001659: 33 b0 00 15           bra b8 $r11 0x0 e 0x166e
0000165d: 98 49 26              ld b32 $r9 D[$r4+0x98]
00001660: 4a 8f 00              mov $r10 0x8f
00001663: f1 94 ff 0f           and $r9 0xfff
00001667: f4 0b 15              bra e 0x167c
0000166a: 3e 1f 19 00           lbra 0x191f
0000166e: bd 94               B clear b32 $r9
00001670: b5 40 26              st b32 D[$r4+0x98] $r0
00001673: b5 41 27              st b32 D[$r4+0x9c] $r1
00001676: b5 49 29              st b32 D[$r4+0xa4] $r9
00001679: b5 49 28              st b32 D[$r4+0xa0] $r9
0000167c: 98 46 22            B ld b32 $r6 D[$r4+0x88]
0000167f: 98 47 23              ld b32 $r7 D[$r4+0x8c]
00001682: 98 4e 1c              ld b32 $r14 D[$r4+0x70]
00001685: 98 4f 1d              ld b32 $r15 D[$r4+0x74]
00001688: b0 f1 12              st b32 D[$sp+0x48] $r15
0000168b: b0 e1 11              st b32 D[$sp+0x44] $r14
0000168e: a6 7f                 cmp b32 $r7 $r15
00001690: f4 0c 12              bra a 0x16a2
00001693: b4 f0 12              ld b32 $r15 D[$sp+0x48]
00001696: a6 7f                 cmp b32 $r7 $r15
00001698: f5 1b 6f 02           bra ne 0x1907
0000169c: a6 6e                 cmp b32 $r6 $r14
0000169e: f5 0d 69 02           bra be 0x1907
000016a2: 98 4e 2a            B ld b32 $r14 D[$r4+0xa8]
000016a5: 98 4f 2b              ld b32 $r15 D[$r4+0xac]
000016a8: b0 f1 14              st b32 D[$sp+0x50] $r15
000016ab: b0 e1 13              st b32 D[$sp+0x4c] $r14
000016ae: a6 f7                 cmp b32 $r15 $r7
000016b0: f4 0c 12              bra a 0x16c2
000016b3: b4 f0 14              ld b32 $r15 D[$sp+0x50]
000016b6: a6 f7                 cmp b32 $r15 $r7
000016b8: f5 1b 4f 02           bra ne 0x1907
000016bc: a6 e6                 cmp b32 $r14 $r6
000016be: f5 0d 49 02           bra be 0x1907
000016c2: b4 e0 13            B ld b32 $r14 D[$sp+0x4c]
000016c5: b4 f0 14              ld b32 $r15 D[$sp+0x50]
000016c8: bb e6 02              sub b32 $r14 $r6
000016cb: bb f7 03              sbb b32 $r15 $r7
000016ce: b0 f1 0c              st b32 D[$sp+0x30] $r15
000016d1: b0 e1 0b              st b32 D[$sp+0x2c] $r14
000016d4: b4 90 0c              ld b32 $r9 D[$sp+0x30]
000016d7: 98 4e 06              ld b32 $r14 D[$r4+0x18]
000016da: 98 4f 07              ld b32 $r15 D[$r4+0x1c]
000016dd: b0 f1 0e              st b32 D[$sp+0x38] $r15
000016e0: b0 e1 0d              st b32 D[$sp+0x34] $r14
000016e3: a6 f9                 cmp b32 $r15 $r9
000016e5: f5 0c 22 02           bra a 0x1907
000016e9: b4 c0 0e              ld b32 $r12 D[$sp+0x38]
000016ec: a6 c9                 cmp b32 $r12 $r9
000016ee: f4 1b 0f              bra ne 0x16fd
000016f1: b4 f0 0d              ld b32 $r15 D[$sp+0x34]
000016f4: b4 90 0b              ld b32 $r9 D[$sp+0x2c]
000016f7: a6 f9                 cmp b32 $r15 $r9
000016f9: f5 0c 0e 02           bra a 0x1907
000016fd: b4 c0 12            B ld b32 $r12 D[$sp+0x48]
00001700: 98 42 24              ld b32 $r2 D[$r4+0x90]
00001703: 98 43 25              ld b32 $r3 D[$r4+0x94]
00001706: a6 3c                 cmp b32 $r3 $r12
00001708: f4 0c 10              bra a 0x1718
0000170b: f5 1b 03 02           bra ne 0x190e
0000170f: b4 f0 11              ld b32 $r15 D[$sp+0x44]
00001712: a6 2f                 cmp b32 $r2 $r15
00001714: f5 0d fa 01           bra be 0x190e
00001718: b4 90 14            B ld b32 $r9 D[$sp+0x50]
0000171b: a6 93                 cmp b32 $r9 $r3
0000171d: f4 0c 10              bra a 0x172d
00001720: f5 1b ee 01           bra ne 0x190e
00001724: b4 e0 13              ld b32 $r14 D[$sp+0x4c]
00001727: a6 e2                 cmp b32 $r14 $r2
00001729: f5 0d e5 01           bra be 0x190e
0000172d: b4 e0 13            B ld b32 $r14 D[$sp+0x4c]
00001730: b4 f0 14              ld b32 $r15 D[$sp+0x50]
00001733: bb e2 02              sub b32 $r14 $r2
00001736: bb f3 03              sbb b32 $r15 $r3
00001739: b0 f1 10              st b32 D[$sp+0x40] $r15
0000173c: b0 e1 0f              st b32 D[$sp+0x3c] $r14
0000173f: 98 40 0a              ld b32 $r0 D[$r4+0x28]
00001742: 98 41 0b              ld b32 $r1 D[$r4+0x2c]
00001745: a6 1f                 cmp b32 $r1 $r15
00001747: f5 0c c7 01           bra a 0x190e
0000174b: b4 f0 10              ld b32 $r15 D[$sp+0x40]
0000174e: a6 1f                 cmp b32 $r1 $r15
00001750: f4 1b 09              bra ne 0x1759
00001753: a6 0e                 cmp b32 $r0 $r14
00001755: f5 0c b9 01           bra a 0x190e
00001759: 33 dd 00 97 00      B bra b8 $r13 0x0 ne 0x17f0
0000175e: 33 b9 00 92 00        bra b8 $r11 0x0 e 0x17f0
00001763: b4 90 12              ld b32 $r9 D[$sp+0x48]
00001766: 98 4c 26              ld b32 $r12 D[$r4+0x98]
00001769: 98 4d 27              ld b32 $r13 D[$r4+0x9c]
0000176c: a6 d9                 cmp b32 $r13 $r9
0000176e: f4 0c 10              bra a 0x177e
00001771: f5 1b a4 01           bra ne 0x1915
00001775: b4 f0 11              ld b32 $r15 D[$sp+0x44]
00001778: a6 cf                 cmp b32 $r12 $r15
0000177a: f5 0d 9b 01           bra be 0x1915
0000177e: b4 90 14            B ld b32 $r9 D[$sp+0x50]
00001781: a6 9d                 cmp b32 $r9 $r13
00001783: f4 0c 10              bra a 0x1793
00001786: f5 1b 8f 01           bra ne 0x1915
0000178a: b4 f0 13              ld b32 $r15 D[$sp+0x4c]
0000178d: a6 fc                 cmp b32 $r15 $r12
0000178f: f5 0d 86 01           bra be 0x1915
00001793: b4 e0 13            B ld b32 $r14 D[$sp+0x4c]
00001796: b4 f0 14              ld b32 $r15 D[$sp+0x50]
00001799: 98 4a 28              ld b32 $r10 D[$r4+0xa0]
0000179c: 98 4b 29              ld b32 $r11 D[$r4+0xa4]
0000179f: bb ec 02              sub b32 $r14 $r12
000017a2: bb fd 03              sbb b32 $r15 $r13
000017a5: a6 bf                 cmp b32 $r11 $r15
000017a7: f5 0c 6e 01           bra a 0x1915
000017ab: f4 1b 09              bra ne 0x17b4
000017ae: a6 ae                 cmp b32 $r10 $r14
000017b0: f5 0c 65 01           bra a 0x1915
000017b4: a6 c5               B cmp b32 $r12 $r5
000017b6: f5 1b 5f 01           bra ne 0x1915
000017ba: a6 d8                 cmp b32 $r13 $r8
000017bc: f5 1b 59 01           bra ne 0x1915
000017c0: b4 e0 09              ld b32 $r14 D[$sp+0x24]
000017c3: b4 f0 0a              ld b32 $r15 D[$sp+0x28]
000017c6: bb ec 02              sub b32 $r14 $r12
000017c9: bb fd 03              sbb b32 $r15 $r13
000017cc: a6 ae                 cmp b32 $r10 $r14
000017ce: f5 1b 47 01           bra ne 0x1915
000017d2: a6 bf                 cmp b32 $r11 $r15
000017d4: f5 1b 41 01           bra ne 0x1915
000017d8: b4 e0 13              ld b32 $r14 D[$sp+0x4c]
000017db: b4 f0 14              ld b32 $r15 D[$sp+0x50]
000017de: bb ea 02              sub b32 $r14 $r10
000017e1: bb fb 03              sbb b32 $r15 $r11
000017e4: a6 ce                 cmp b32 $r12 $r14
000017e6: f5 1b 2f 01           bra ne 0x1915
000017ea: a6 df                 cmp b32 $r13 $r15
000017ec: f5 1b 29 01           bra ne 0x1915
000017f0: a6 37               B cmp b32 $r3 $r7
000017f2: f4 0c 0b              bra a 0x17fd
000017f5: f4 1b 60              bra ne 0x1855
000017f8: a6 26                 cmp b32 $r2 $r6
000017fa: f4 0d 5b              bra be 0x1855
000017fd: b4 c0 11            B ld b32 $r12 D[$sp+0x44]
00001800: b4 d0 12              ld b32 $r13 D[$sp+0x48]
00001803: bc 6c e2              sub b32 $r14 $r6 $r12
00001806: bc 7d f3              sbb b32 $r15 $r7 $r13
00001809: b3 f4 00 0c           bra b32 $r15 0x0 ne 0x1815
0000180d: b1 e6 ff 00           cmp b32 $r14 0xff
00001811: f5 0d f6 00           bra be 0x1907
00001815: 98 49 29            B ld b32 $r9 D[$r4+0xa4]
00001818: b4 e0 0f              ld b32 $r14 D[$sp+0x3c]
0000181b: b4 f0 10              ld b32 $r15 D[$sp+0x40]
0000181e: bb e0 02              sub b32 $r14 $r0
00001821: bb f1 03              sbb b32 $r15 $r1
00001824: a6 9f                 cmp b32 $r9 $r15
00001826: f5 0c e8 00           bra a 0x190e
0000182a: f4 1b 0c              bra ne 0x1836
0000182d: 98 49 28              ld b32 $r9 D[$r4+0xa0]
00001830: a6 9e                 cmp b32 $r9 $r14
00001832: f5 0c dc 00           bra a 0x190e
00001836: b4 d0 0e            B ld b32 $r13 D[$sp+0x38]
00001839: bc 26 e2              sub b32 $r14 $r2 $r6
0000183c: bc 37 f3              sbb b32 $r15 $r3 $r7
0000183f: a6 df                 cmp b32 $r13 $r15
00001841: f5 0c cd 00           bra a 0x190e
00001845: f4 1b 61              bra ne 0x18a6
00001848: b4 c0 0d              ld b32 $r12 D[$sp+0x34]
0000184b: a6 ce                 cmp b32 $r12 $r14
0000184d: f5 0c c1 00           bra a 0x190e
00001851: 3e a6 18 00           lbra 0x18a6
00001855: b4 c0 11            B ld b32 $r12 D[$sp+0x44]
00001858: b4 d0 12              ld b32 $r13 D[$sp+0x48]
0000185b: bc 2c e2              sub b32 $r14 $r2 $r12
0000185e: bc 3d f3              sbb b32 $r15 $r3 $r13
00001861: b3 f4 00 0c           bra b32 $r15 0x0 ne 0x186d
00001865: b1 e6 ff 00           cmp b32 $r14 0xff
00001869: f5 0d a5 00           bra be 0x190e
0000186d: 98 49 29            B ld b32 $r9 D[$r4+0xa4]
00001870: b4 e0 0b              ld b32 $r14 D[$sp+0x2c]
00001873: b4 f0 0c              ld b32 $r15 D[$sp+0x30]
00001876: b4 c0 0d              ld b32 $r12 D[$sp+0x34]
00001879: b4 d0 0e              ld b32 $r13 D[$sp+0x38]
0000187c: bb ec 02              sub b32 $r14 $r12
0000187f: bb fd 03              sbb b32 $r15 $r13
00001882: a6 9f                 cmp b32 $r9 $r15
00001884: f5 0c 83 00           bra a 0x1907
00001888: f4 1b 0b              bra ne 0x1893
0000188b: 98 49 28              ld b32 $r9 D[$r4+0xa0]
0000188e: a6 9e                 cmp b32 $r9 $r14
00001890: f4 0c 77              bra a 0x1907
00001893: bc 62 e2            B sub b32 $r14 $r6 $r2
00001896: bc 73 f3              sbb b32 $r15 $r7 $r3
00001899: a6 1f                 cmp b32 $r1 $r15
0000189b: f4 0c 6c              bra a 0x1907
0000189e: f4 1b 08              bra ne 0x18a6
000018a1: a6 0e                 cmp b32 $r0 $r14
000018a3: f4 0c 64              bra a 0x1907
000018a6: 98 49 0d            B ld b32 $r9 D[$r4+0x34]
000018a9: a6 91                 cmp b32 $r9 $r1
000018ab: f4 08 0e              bra b 0x18b9
000018ae: f4 1b 6e              bra ne 0x191c
000018b1: 98 49 0c              ld b32 $r9 D[$r4+0x30]
000018b4: a6 90                 cmp b32 $r9 $r0
000018b6: f4 18 66              bra ae 0x191c
000018b9: 98 49 0f            B ld b32 $r9 D[$r4+0x3c]
000018bc: a6 91                 cmp b32 $r9 $r1
000018be: f4 08 0e              bra b 0x18cc
000018c1: f4 1b 5b              bra ne 0x191c
000018c4: 98 49 0e              ld b32 $r9 D[$r4+0x38]
000018c7: a6 90                 cmp b32 $r9 $r0
000018c9: f4 18 53              bra ae 0x191c
000018cc: 98 49 11            B ld b32 $r9 D[$r4+0x44]
000018cf: a6 91                 cmp b32 $r9 $r1
000018d1: f4 08 0e              bra b 0x18df
000018d4: f4 1b 48              bra ne 0x191c
000018d7: 98 49 10              ld b32 $r9 D[$r4+0x40]
000018da: a6 90                 cmp b32 $r9 $r0
000018dc: f4 18 40              bra ae 0x191c
000018df: b4 c0 13            B ld b32 $r12 D[$sp+0x4c]
000018e2: b4 d0 14              ld b32 $r13 D[$sp+0x50]
000018e5: b4 a0 11              ld b32 $r10 D[$sp+0x44]
000018e8: b4 b0 12              ld b32 $r11 D[$sp+0x48]
000018eb: 92 cc 01              sub b32 $r12 $r12 0x1
000018ee: 93 dd 00              sbb b32 $r13 $r13 0x0
000018f1: 7e eb 68 00           lcall 0x68eb
000018f5: 3e 1f 19 00           lbra 0x191f
000018f9: 4a 89 00            B mov $r10 0x89
000018fc: 3e 1f 19 00           lbra 0x191f
00001900: 4a 8a 00            B mov $r10 0x8a
00001903: 3e 1f 19 00           lbra 0x191f
00001907: 4a 8c 00            B mov $r10 0x8c
0000190a: 3e 1f 19 00           lbra 0x191f
0000190e: 4a 8b 00            B mov $r10 0x8b
00001911: 3e 1f 19 00           lbra 0x191f
00001915: 4a 8d 00            B mov $r10 0x8d
00001918: 3e 1f 19 00           lbra 0x191f
0000191c: 4a 90 00            B mov $r10 0x90
0000191f: fe 49 01            B mov $r9 $sp
00001922: 90 99 54              add b32 $r9 $r9 0x54
00001925: bf 9f                 ld b32 $r15 D[$r9]
00001927: 89 40 61 00           mov $r9 0x6140
0000192b: bf 99                 ld b32 $r9 D[$r9]
0000192d: a6 f9                 cmp b32 $r15 $r9
0000192f: f4 0b 07              bra e 0x1936
00001932: 7e 1b 81 00           lcall 0x811b
00001936: fb 80               B mpop $r8
00001938: f4 30 34              add $sp 0x34
0000193b: fc f0                 pop $r15
0000193d: f4 30 04              add $sp 0x4
00001940: f9 f4                 bra $r15

00001942: 8f 10 03 00        C  mov $r15 0x310
00001946: f4 30 fc              add $sp -0x4
00001949: f9 12                 mpush $r1
0000194b: 81 40 61 00           mov $r1 0x6140
0000194f: f4 30 f8              add $sp -0x8
00001952: b0 f1 01              st b32 D[$sp+0x4] $r15
00001955: bf 1f                 ld b32 $r15 D[$r1]
00001957: b2 c9                 mov b32 $r9 $r12
00001959: fe 40 01              mov $r0 $sp
0000195c: b6 94 18              shl b32 $r9 0x18
0000195f: 90 00 10              add b32 $r0 $r0 0x10
00001962: a0 0f                 st b32 D[$r0] $r15
00001964: 95 ce 08              shr b32 $r14 $r12 0x8
00001967: 8f 00 03 00           mov $r15 0x300
0000196b: c4 bc ff              and $r12 $r11 0xff
0000196e: b5 fe 05              st b32 D[$r15+0x14] $r14
00001971: b6 b5 08              shr b32 $r11 0x8
00001974: fd b9 05              or $r11 $r9
00001977: 09 01                 mov $r9 0x1
00001979: b5 fb 04              st b32 D[$r15+0x10] $r11
0000197c: b0 91 00              st b32 D[$sp] $r9
0000197f: 3d b4                 clear b8 $r11
00001981: 4d 00 01              mov $r13 0x100
00001984: bd e4                 clear b32 $r14
00001986: 7e 5b 05 00           lcall 0x55b
0000198a: bf 0f                 ld b32 $r15 D[$r0]
0000198c: bf 19                 ld b32 $r9 D[$r1]
0000198e: b1 a6 00 01           cmp b32 $r10 0x100
00001992: f0 ac 0b              xbit $r10 $flags z
00001995: f0 a6 01              xor $r10 0x1
00001998: b6 a4 01              shl b32 $r10 0x1
0000199b: a6 f9                 cmp b32 $r15 $r9
0000199d: f4 0b 07              bra e 0x19a4
000019a0: 7e 1b 81 00           lcall 0x811b
000019a4: f4 30 08            B add $sp 0x8
000019a7: fb 15 04              mpopaddret $r1 0x4

000019aa: 8f 40 61 00        C  mov $r15 0x6140
000019ae: bf ff                 ld b32 $r15 D[$r15]
000019b0: f4 30 fc              add $sp -0x4
000019b3: f4 30 f8              add $sp -0x8
000019b6: fe 49 01              mov $r9 $sp
000019b9: 90 99 08              add b32 $r9 $r9 0x8
000019bc: a0 9f                 st b32 D[$r9] $r15
000019be: b2 cf                 mov b32 $r15 $r12
000019c0: b2 dc                 mov b32 $r12 $r13
000019c2: 0d 01                 mov $r13 0x1
000019c4: b3 be 00 01 35        bra b32 $r11 0x100 ne 0x19f9
000019c9: b0 e1 01              st b32 D[$sp+0x4] $r14
000019cc: 95 c9 08              shr b32 $r9 $r12 0x8
000019cf: b6 f5 08              shr b32 $r15 0x8
000019d2: b5 e9 01              st b32 D[$r14+0x4] $r9
000019d5: 94 c9 18              shl b32 $r9 $r12 0x18
000019d8: fd f9 05              or $r15 $r9
000019db: a0 ef                 st b32 D[$r14] $r15
000019dd: b2 bd                 mov b32 $r13 $r11
000019df: 0e 01                 mov $r14 0x1
000019e1: 3d b4                 clear b8 $r11
000019e3: b0 e1 00              st b32 D[$sp] $r14
000019e6: bd c4                 clear b32 $r12
000019e8: 7e 5b 05 00           lcall 0x55b
000019ec: b1 a6 00 01           cmp b32 $r10 0x100
000019f0: f0 9c 0b              xbit $r9 $flags z
000019f3: f0 96 01              xor $r9 0x1
000019f6: 94 9d 01              shl b32 $r13 $r9 0x1
000019f9: fe 49 01            B mov $r9 $sp
000019fc: 90 99 08              add b32 $r9 $r9 0x8
000019ff: bf 9f                 ld b32 $r15 D[$r9]
00001a01: 89 40 61 00           mov $r9 0x6140
00001a05: bf 99                 ld b32 $r9 D[$r9]
00001a07: b2 da                 mov b32 $r10 $r13
00001a09: a6 f9                 cmp b32 $r15 $r9
00001a0b: f4 0b 07              bra e 0x1a12
00001a0e: 7e 1b 81 00           lcall 0x811b
00001a12: f4 30 08            B add $sp 0x8
00001a15: f4 30 04              add $sp 0x4
00001a18: f8 00                 ret

00001a1a: f4 30 fc           C  add $sp -0x4
00001a1d: 8f 40 61 00           mov $r15 0x6140
00001a21: f9 52                 mpush $r5
00001a23: bf ff                 ld b32 $r15 D[$r15]
00001a25: f4 30 f8              add $sp -0x8
00001a28: fe 49 01              mov $r9 $sp
00001a2b: 90 99 20              add b32 $r9 $r9 0x20
00001a2e: a0 9f                 st b32 D[$r9] $r15
00001a30: b2 a1                 mov b32 $r1 $r10
00001a32: b2 b0                 mov b32 $r0 $r11
00001a34: b2 c3                 mov b32 $r3 $r12
00001a36: b2 d4                 mov b32 $r4 $r13
00001a38: b2 e2                 mov b32 $r2 $r14
00001a3a: b4 50 0a              ld b32 $r5 D[$sp+0x28]
00001a3d: b1 d6 7f 00           cmp b32 $r13 0x7f
00001a41: f5 0c 5c 01           bra a 0x1b9d
00001a45: 8f 04 17 00           mov $r15 0x1704
00001a49: bf f9                 ld b32 $r9 D[$r15]
00001a4b: a6 9a                 cmp b32 $r9 $r10
00001a4d: f4 1b 0b              bra ne 0x1a58
00001a50: 98 f9 01              ld b32 $r9 D[$r15+0x4]
00001a53: a6 9b                 cmp b32 $r9 $r11
00001a55: f4 0b 4f              bra e 0x1aa4
00001a58: b0 21 01            B st b32 D[$sp+0x4] $r2
00001a5b: 0e 01                 mov $r14 0x1
00001a5d: 94 0f 18              shl b32 $r15 $r0 0x18
00001a60: b0 e1 00              st b32 D[$sp] $r14
00001a63: 95 19 08              shr b32 $r9 $r1 0x8
00001a66: fd 9f 05              or $r9 $r15
00001a69: a0 29                 st b32 D[$r2] $r9
00001a6b: 95 09 08              shr b32 $r9 $r0 0x8
00001a6e: 8a 00 18 00           mov $r10 0x1800
00001a72: b5 29 01              st b32 D[$r2+0x4] $r9
00001a75: 3d b4                 clear b8 $r11
00001a77: c4 1c ff              and $r12 $r1 0xff
00001a7a: 4d 00 10              mov $r13 0x1000
00001a7d: 7e 5b 05 00           lcall 0x55b
00001a81: b3 af 00 10 1c 01     bra b32 $r10 0x1000 ne 0x1b9d
00001a87: 89 04 17 00           mov $r9 0x1704
00001a8b: b5 90 01              st b32 D[$r9+0x4] $r0
00001a8e: a0 91                 st b32 D[$r9] $r1
00001a90: 89 0c 17 00           mov $r9 0x170c
00001a94: bd f4                 clear b32 $r15
00001a96: b5 9f 01              st b32 D[$r9+0x4] $r15
00001a99: a0 9f                 st b32 D[$r9] $r15
00001a9b: 89 14 17 00           mov $r9 0x1714
00001a9f: b5 9f 01              st b32 D[$r9+0x4] $r15
00001aa2: a0 9f                 st b32 D[$r9] $r15
00001aa4: 94 49 02            B shl b32 $r9 $r4 0x2
00001aa7: 95 3f 1e              shr b32 $r15 $r3 0x1e
00001aaa: ff 9f f5              or $r15 $r9 $r15
00001aad: 89 00 18 00           mov $r9 0x1800
00001ab1: f1 f4 ff 01           and $r15 0x1ff
00001ab5: 8e 0c 17 00           mov $r14 0x170c
00001ab9: b6 f4 03              shl b32 $r15 0x3
00001abc: bc f9 f0              add b32 $r15 $r15 $r9
00001abf: bf e9                 ld b32 $r9 D[$r14]
00001ac1: bf f1                 ld b32 $r1 D[$r15]
00001ac3: 98 f0 01              ld b32 $r0 D[$r15+0x4]
00001ac6: a6 91                 cmp b32 $r9 $r1
00001ac8: f4 1b 0b              bra ne 0x1ad3
00001acb: 98 e9 01              ld b32 $r9 D[$r14+0x4]
00001ace: a6 90                 cmp b32 $r9 $r0
00001ad0: f4 0b 46              bra e 0x1b16
00001ad3: b0 21 01            B st b32 D[$sp+0x4] $r2
00001ad6: 0e 01                 mov $r14 0x1
00001ad8: 94 0f 18              shl b32 $r15 $r0 0x18
00001adb: b0 e1 00              st b32 D[$sp] $r14
00001ade: 95 19 08              shr b32 $r9 $r1 0x8
00001ae1: fd 9f 05              or $r9 $r15
00001ae4: a0 29                 st b32 D[$r2] $r9
00001ae6: 95 09 08              shr b32 $r9 $r0 0x8
00001ae9: 8a 00 28 00           mov $r10 0x2800
00001aed: b5 29 01              st b32 D[$r2+0x4] $r9
00001af0: 3d b4                 clear b8 $r11
00001af2: c4 1c ff              and $r12 $r1 0xff
00001af5: 4d 00 10              mov $r13 0x1000
00001af8: 7e 5b 05 00           lcall 0x55b
00001afc: b3 af 00 10 a1 00     bra b32 $r10 0x1000 ne 0x1b9d
00001b02: 89 0c 17 00           mov $r9 0x170c
00001b06: 8f 14 17 00           mov $r15 0x1714
00001b0a: b5 90 01              st b32 D[$r9+0x4] $r0
00001b0d: a0 91                 st b32 D[$r9] $r1
00001b0f: bd 94                 clear b32 $r9
00001b11: b5 f9 01              st b32 D[$r15+0x4] $r9
00001b14: a0 f9                 st b32 D[$r15] $r9
00001b16: 8f 00 28 00         B mov $r15 0x2800
00001b1a: e7 39 15 01           extr $r9 $r3 0x15:0x1d
00001b1e: 8e 14 17 00           mov $r14 0x1714
00001b22: b6 94 03              shl b32 $r9 0x3
00001b25: bc 9f 90              add b32 $r9 $r9 $r15
00001b28: bf ef                 ld b32 $r15 D[$r14]
00001b2a: bf 91                 ld b32 $r1 D[$r9]
00001b2c: 98 90 01              ld b32 $r0 D[$r9+0x4]
00001b2f: a6 f1                 cmp b32 $r15 $r1
00001b31: f4 1b 0b              bra ne 0x1b3c
00001b34: 98 e9 01              ld b32 $r9 D[$r14+0x4]
00001b37: a6 90                 cmp b32 $r9 $r0
00001b39: f4 0b 3a              bra e 0x1b73
00001b3c: b0 21 01            B st b32 D[$sp+0x4] $r2
00001b3f: 0e 01                 mov $r14 0x1
00001b41: 94 0f 18              shl b32 $r15 $r0 0x18
00001b44: b0 e1 00              st b32 D[$sp] $r14
00001b47: 95 19 08              shr b32 $r9 $r1 0x8
00001b4a: fd 9f 05              or $r9 $r15
00001b4d: a0 29                 st b32 D[$r2] $r9
00001b4f: 95 09 08              shr b32 $r9 $r0 0x8
00001b52: 8a 00 38 00           mov $r10 0x3800
00001b56: b5 29 01              st b32 D[$r2+0x4] $r9
00001b59: 3d b4                 clear b8 $r11
00001b5b: c4 1c ff              and $r12 $r1 0xff
00001b5e: 4d 00 10              mov $r13 0x1000
00001b61: 7e 5b 05 00           lcall 0x55b
00001b65: b3 ae 00 10 38        bra b32 $r10 0x1000 ne 0x1b9d
00001b6a: 89 14 17 00           mov $r9 0x1714
00001b6e: b5 90 01              st b32 D[$r9+0x4] $r0
00001b71: a0 91                 st b32 D[$r9] $r1
00001b73: 8f 00 38 00         B mov $r15 0x3800
00001b77: e7 39 0c 01           extr $r9 $r3 0xc:0x14
00001b7b: e4 3e ff 0f           and $r14 $r3 0xfff
00001b7f: b6 94 03              shl b32 $r9 0x3
00001b82: bd a4                 clear b32 $r10
00001b84: bc 9f 90              add b32 $r9 $r9 $r15
00001b87: bd f4                 clear b32 $r15
00001b89: bf 9c                 ld b32 $r12 D[$r9]
00001b8b: 98 9d 01              ld b32 $r13 D[$r9+0x4]
00001b8e: bc ce c0              add b32 $r12 $r12 $r14
00001b91: bc df d1              adc b32 $r13 $r13 $r15
00001b94: b5 5d 01              st b32 D[$r5+0x4] $r13
00001b97: a0 5c                 st b32 D[$r5] $r12
00001b99: 3e 9f 1b 00           lbra 0x1b9f
00001b9d: 0a 02               B mov $r10 0x2
00001b9f: fe 49 01            B mov $r9 $sp
00001ba2: 90 99 20              add b32 $r9 $r9 0x20
00001ba5: bf 9f                 ld b32 $r15 D[$r9]
00001ba7: 89 40 61 00           mov $r9 0x6140
00001bab: bf 99                 ld b32 $r9 D[$r9]
00001bad: a6 f9                 cmp b32 $r15 $r9
00001baf: f4 0b 07              bra e 0x1bb6
00001bb2: 7e 1b 81 00           lcall 0x811b
00001bb6: f4 30 08            B add $sp 0x8
00001bb9: fb 55 04              mpopaddret $r5 0x4

00001bbc: f4 30 f8           C  add $sp -0x8
00001bbf: 8f 40 61 00           mov $r15 0x6140
00001bc3: f9 02                 mpush $r0
00001bc5: bf ff                 ld b32 $r15 D[$r15]
00001bc7: fe 49 01              mov $r9 $sp
00001bca: 90 99 08              add b32 $r9 $r9 0x8
00001bcd: fe 40 01              mov $r0 $sp
00001bd0: a0 9f                 st b32 D[$r9] $r15
00001bd2: 90 00 07              add b32 $r0 $r0 0x7
00001bd5: 0a 02                 mov $r10 0x2
00001bd7: b2 0b                 mov b32 $r11 $r0
00001bd9: 7e ed 0d 00           lcall 0xded
00001bdd: b3 a4 00 24           bra b32 $r10 0x0 ne 0x1c01
00001be1: 8a f8 80 11           mov $r10 0x1180f8
00001be5: 7e ed 11 00           lcall 0x11ed
00001be9: d9 00 00 00 01        mov $r9 0x1000000
00001bee: ff a9 b5              or $r11 $r10 $r9
00001bf1: 8a f8 80 11           mov $r10 0x1180f8
00001bf5: 7e 01 11 00           lcall 0x1101
00001bf9: 3f 0b                 ld b8 $r11 D[$r0]
00001bfb: 0a 02                 mov $r10 0x2
00001bfd: 7e 52 0d 00           lcall 0xd52
00001c01: fe 49 01            B mov $r9 $sp
00001c04: 90 99 08              add b32 $r9 $r9 0x8
00001c07: bf 9f                 ld b32 $r15 D[$r9]
00001c09: 89 40 61 00           mov $r9 0x6140
00001c0d: bf 99                 ld b32 $r9 D[$r9]
00001c0f: a6 f9                 cmp b32 $r15 $r9
00001c11: f4 0b 07              bra e 0x1c18
00001c14: 7e 1b 81 00           lcall 0x811b
00001c18: fb 05 08            B mpopaddret $r0 0x8

00001c1b: f4 30 f8           C  add $sp -0x8
00001c1e: 8f 40 61 00           mov $r15 0x6140
00001c22: f9 02                 mpush $r0
00001c24: bf ff                 ld b32 $r15 D[$r15]
00001c26: fe 49 01              mov $r9 $sp
00001c29: 90 99 08              add b32 $r9 $r9 0x8
00001c2c: 0a 02                 mov $r10 0x2
00001c2e: a0 9f                 st b32 D[$r9] $r15
00001c30: fe 4b 01              mov $r11 $sp
00001c33: 90 bb 07              add b32 $r11 $r11 0x7
00001c36: 7e ed 0d 00           lcall 0xded
00001c3a: b2 a0                 mov b32 $r0 $r10
00001c3c: b3 a4 00 2e           bra b32 $r10 0x0 ne 0x1c6a
00001c40: 8a f8 80 11           mov $r10 0x1180f8
00001c44: 7e ed 11 00           lcall 0x11ed
00001c48: d9 00 00 00 0f        mov $r9 0xf000000
00001c4d: fd a9 04              and $r10 $r9
00001c50: f4 0b 06              bra e 0x1c56
00001c53: 40 88 00              mov $r0 0x88
00001c56: fe 49 01            B mov $r9 $sp
00001c59: 90 99 07              add b32 $r9 $r9 0x7
00001c5c: 3f 9b                 ld b8 $r11 D[$r9]
00001c5e: 0a 02                 mov $r10 0x2
00001c60: 7e 52 0d 00           lcall 0xd52
00001c64: b3 04 00 06           bra b32 $r0 0x0 ne 0x1c6a
00001c68: b2 a0                 mov b32 $r0 $r10
00001c6a: fe 49 01            B mov $r9 $sp
00001c6d: 90 99 08              add b32 $r9 $r9 0x8
00001c70: bf 9f                 ld b32 $r15 D[$r9]
00001c72: 89 40 61 00           mov $r9 0x6140
00001c76: bf 99                 ld b32 $r9 D[$r9]
00001c78: b2 0a                 mov b32 $r10 $r0
00001c7a: a6 f9                 cmp b32 $r15 $r9
00001c7c: f4 0b 07              bra e 0x1c83
00001c7f: 7e 1b 81 00           lcall 0x811b
00001c83: fb 05 08            B mpopaddret $r0 0x8

00001c86: f4 30 f8           C  add $sp -0x8
00001c89: 8f 40 61 00           mov $r15 0x6140
00001c8d: f9 12                 mpush $r1
00001c8f: bf ff                 ld b32 $r15 D[$r15]
00001c91: fe 49 01              mov $r9 $sp
00001c94: 90 99 0c              add b32 $r9 $r9 0xc
00001c97: b2 a0                 mov b32 $r0 $r10
00001c99: fe 41 01              mov $r1 $sp
00001c9c: a0 9f                 st b32 D[$r9] $r15
00001c9e: 90 11 0b              add b32 $r1 $r1 0xb
00001ca1: 0a 02                 mov $r10 0x2
00001ca3: b2 1b                 mov b32 $r11 $r1
00001ca5: 7e ed 0d 00           lcall 0xded
00001ca9: b3 a4 00 2a           bra b32 $r10 0x0 ne 0x1cd3
00001cad: 8a f8 80 11           mov $r10 0x1180f8
00001cb1: 7e ed 11 00           lcall 0x11ed
00001cb5: d9 ff ff ff 0f        mov $r9 0xfffffff
00001cba: fd a9 04              and $r10 $r9
00001cbd: 94 0b 1c              shl b32 $r11 $r0 0x1c
00001cc0: ff ab b5              or $r11 $r10 $r11
00001cc3: 8a f8 80 11           mov $r10 0x1180f8
00001cc7: 7e 01 11 00           lcall 0x1101
00001ccb: 3f 1b                 ld b8 $r11 D[$r1]
00001ccd: 0a 02                 mov $r10 0x2
00001ccf: 7e 52 0d 00           lcall 0xd52
00001cd3: fe 49 01            B mov $r9 $sp
00001cd6: 90 99 0c              add b32 $r9 $r9 0xc
00001cd9: bf 9f                 ld b32 $r15 D[$r9]
00001cdb: 89 40 61 00           mov $r9 0x6140
00001cdf: bf 99                 ld b32 $r9 D[$r9]
00001ce1: a6 f9                 cmp b32 $r15 $r9
00001ce3: f4 0b 07              bra e 0x1cea
00001ce6: 7e 1b 81 00           lcall 0x811b
00001cea: fb 15 08            B mpopaddret $r1 0x8

00001ced: f4 30 f8           C  add $sp -0x8
00001cf0: 8f 40 61 00           mov $r15 0x6140
00001cf4: f9 02                 mpush $r0
00001cf6: bf ff                 ld b32 $r15 D[$r15]
00001cf8: fe 49 01              mov $r9 $sp
00001cfb: 90 99 08              add b32 $r9 $r9 0x8
00001cfe: 0a 02                 mov $r10 0x2
00001d00: a0 9f                 st b32 D[$r9] $r15
00001d02: fe 4b 01              mov $r11 $sp
00001d05: 90 bb 07              add b32 $r11 $r11 0x7
00001d08: 7e ed 0d 00           lcall 0xded
00001d0c: b2 a0                 mov b32 $r0 $r10
00001d0e: b3 a4 00 2f           bra b32 $r10 0x0 ne 0x1d3d
00001d12: 8a f8 80 11           mov $r10 0x1180f8
00001d16: 7e ed 11 00           lcall 0x11ed
00001d1a: 95 a9 1c              shr b32 $r9 $r10 0x1c
00001d1d: f4 1b 0a              bra ne 0x1d27
00001d20: c7 a9 74              extr $r9 $r10 0x14:0x17
00001d23: b3 90 00 06           bra b32 $r9 0x0 e 0x1d29
00001d27: 00 29               B mov $r0 0x29
00001d29: fe 49 01            B mov $r9 $sp
00001d2c: 90 99 07              add b32 $r9 $r9 0x7
00001d2f: 3f 9b                 ld b8 $r11 D[$r9]
00001d31: 0a 02                 mov $r10 0x2
00001d33: 7e 52 0d 00           lcall 0xd52
00001d37: b3 04 00 06           bra b32 $r0 0x0 ne 0x1d3d
00001d3b: b2 a0                 mov b32 $r0 $r10
00001d3d: fe 49 01            B mov $r9 $sp
00001d40: 90 99 08              add b32 $r9 $r9 0x8
00001d43: bf 9f                 ld b32 $r15 D[$r9]
00001d45: 89 40 61 00           mov $r9 0x6140
00001d49: bf 99                 ld b32 $r9 D[$r9]
00001d4b: b2 0a                 mov b32 $r10 $r0
00001d4d: a6 f9                 cmp b32 $r15 $r9
00001d4f: f4 0b 07              bra e 0x1d56
00001d52: 7e 1b 81 00           lcall 0x811b
00001d56: fb 05 08            B mpopaddret $r0 0x8

00001d59: f4 30 fc           C  add $sp -0x4
00001d5c: f9 12                 mpush $r1
00001d5e: 81 40 61 00           mov $r1 0x6140
00001d62: bf 19                 ld b32 $r9 D[$r1]
00001d64: fe 40 01              mov $r0 $sp
00001d67: 8a 00 02 01           mov $r10 0x10200
00001d6b: 90 00 08              add b32 $r0 $r0 0x8
00001d6e: a0 09                 st b32 D[$r0] $r9
00001d70: 7e d2 85 00           lcall 0x85d2
00001d74: bf 0f                 ld b32 $r15 D[$r0]
00001d76: bf 19                 ld b32 $r9 D[$r1]
00001d78: c7 aa 14              extr $r10 $r10 0x14:0x14
00001d7b: a6 f9                 cmp b32 $r15 $r9
00001d7d: f4 0b 07              bra e 0x1d84
00001d80: 7e 1b 81 00           lcall 0x811b
00001d84: fb 15 04            B mpopaddret $r1 0x4

00001d87: f4 30 fc           C  add $sp -0x4
00001d8a: f9 12                 mpush $r1
00001d8c: 81 40 61 00           mov $r1 0x6140
00001d90: bf 19                 ld b32 $r9 D[$r1]
00001d92: b2 ab                 mov b32 $r11 $r10
00001d94: fe 40 01              mov $r0 $sp
00001d97: 4a 00 10              mov $r10 0x1000
00001d9a: 90 00 08              add b32 $r0 $r0 0x8
00001d9d: a0 09                 st b32 D[$r0] $r9
00001d9f: 7e 92 85 00           lcall 0x8592
00001da3: bf 0f                 ld b32 $r15 D[$r0]
00001da5: bf 19                 ld b32 $r9 D[$r1]
00001da7: a6 f9                 cmp b32 $r15 $r9
00001da9: f4 0b 07              bra e 0x1db0
00001dac: 7e 1b 81 00           lcall 0x811b
00001db0: fb 15 04            B mpopaddret $r1 0x4

00001db3: f4 30 fc           C  add $sp -0x4
00001db6: f9 12                 mpush $r1
00001db8: 81 40 61 00           mov $r1 0x6140
00001dbc: bf 19                 ld b32 $r9 D[$r1]
00001dbe: fe 40 01              mov $r0 $sp
00001dc1: 90 00 08              add b32 $r0 $r0 0x8
00001dc4: bd f4                 clear b32 $r15
00001dc6: a0 09                 st b32 D[$r0] $r9
00001dc8: 89 04 17 00           mov $r9 0x1704
00001dcc: b5 9f 01              st b32 D[$r9+0x4] $r15
00001dcf: a0 9f                 st b32 D[$r9] $r15
00001dd1: 89 0c 17 00           mov $r9 0x170c
00001dd5: b5 9f 01              st b32 D[$r9+0x4] $r15
00001dd8: a0 9f                 st b32 D[$r9] $r15
00001dda: 89 14 17 00           mov $r9 0x1714
00001dde: bd b4                 clear b32 $r11
00001de0: b5 9f 01              st b32 D[$r9+0x4] $r15
00001de3: a0 9f                 st b32 D[$r9] $r15
00001de5: 4c 00 10              mov $r12 0x1000
00001de8: 8a 00 18 00           mov $r10 0x1800
00001dec: 7e d3 0e 00           lcall 0xed3
00001df0: bd b4                 clear b32 $r11
00001df2: 4c 00 10              mov $r12 0x1000
00001df5: 8a 00 28 00           mov $r10 0x2800
00001df9: 7e d3 0e 00           lcall 0xed3
00001dfd: 8a 00 38 00           mov $r10 0x3800
00001e01: bd b4                 clear b32 $r11
00001e03: 4c 00 10              mov $r12 0x1000
00001e06: 7e d3 0e 00           lcall 0xed3
00001e0a: bf 0f                 ld b32 $r15 D[$r0]
00001e0c: bf 19                 ld b32 $r9 D[$r1]
00001e0e: a6 f9                 cmp b32 $r15 $r9
00001e10: f4 0b 07              bra e 0x1e17
00001e13: 7e 1b 81 00           lcall 0x811b
00001e17: fb 15 04            B mpopaddret $r1 0x4

00001e1a: 8f 40 61 00        C  mov $r15 0x6140
00001e1e: bf ff                 ld b32 $r15 D[$r15]
00001e20: f4 30 fc              add $sp -0x4
00001e23: fe 49 01              mov $r9 $sp
00001e26: a0 9f                 st b32 D[$r9] $r15
00001e28: b3 a9 00 9b 00        bra b32 $r10 0x0 e 0x1ec3
00001e2d: 33 b4 01 0c           bra b8 $r11 0x1 ne 0x1e39
00001e31: f5 3c 77 c3           ??? 0xc377 [unknown: 00 3c 00 00] [unknown instruction]
00001e35: 3e 42 1e 00           lbra 0x1e42
00001e39: 33 bd 02 8a 00      B bra b8 $r11 0x2 ne 0x1ec3
00001e3e: f5 3c 67 c3           ??? 0xc367 [unknown: 00 3c 00 00] [unknown instruction]
00001e42: f5 3c 07 c4         B ??? 0xc407 [unknown: 00 3c 00 00] [unknown instruction]
00001e46: f4 3c 02              ??? 0x2 [unknown: 00 3c 00] [unknown instruction]
00001e49: b2 a9                 mov b32 $r9 $r10
00001e4b: f0 93 06              sethi $r9 0x60000
00001e4e: fa 99 06              xdst $r9 $r9
00001e51: f8 03                 xdwait
00001e53: f5 3c 63 d0           ??? 0xd063 [unknown: 00 3c 00 00] [unknown instruction]
00001e57: f4 3c 02              ??? 0x2 [unknown: 00 3c 00] [unknown instruction]
00001e5a: 90 a9 10              add b32 $r9 $r10 0x10
00001e5d: f0 93 06              sethi $r9 0x60000
00001e60: fa 99 06              xdst $r9 $r9
00001e63: f8 03                 xdwait
00001e65: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
00001e69: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
00001e6d: f5 3c 01 d0           ??? 0xd001 [unknown: 00 3c 00 00] [unknown instruction]
00001e71: f5 3c 12 bc           ??? 0xbc12 [unknown: 00 3c 00 00] [unknown instruction]
00001e75: f5 3c 26 ac           ??? 0xac26 [unknown: 00 3c 00 00] [unknown instruction]
00001e79: f5 3c 36 ac           ??? 0xac36 [unknown: 00 3c 00 00] [unknown instruction]
00001e7d: f5 3c 65 d0           ??? 0xd065 [unknown: 00 3c 00 00] [unknown instruction]
00001e81: f5 3c 50 84           ??? 0x8450 [unknown: 00 3c 00 00] [unknown instruction]
00001e85: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
00001e89: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
00001e8d: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
00001e91: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
00001e95: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
00001e99: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
00001e9d: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
00001ea1: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
00001ea5: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
00001ea9: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
00001ead: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
00001eb1: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
00001eb5: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
00001eb9: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
00001ebd: bd a4                 clear b32 $r10
00001ebf: 3e c5 1e 00           lbra 0x1ec5
00001ec3: 0a 1c               B mov $r10 0x1c
00001ec5: fe 49 01            B mov $r9 $sp
00001ec8: bf 9f                 ld b32 $r15 D[$r9]
00001eca: 89 40 61 00           mov $r9 0x6140
00001ece: bf 99                 ld b32 $r9 D[$r9]
00001ed0: a6 f9                 cmp b32 $r15 $r9
00001ed2: f4 0b 07              bra e 0x1ed9
00001ed5: 7e 1b 81 00           lcall 0x811b
00001ed9: f4 30 04            B add $sp 0x4
00001edc: f8 00                 ret

00001ede: 8f 40 61 00        C  mov $r15 0x6140
00001ee2: bf ff                 ld b32 $r15 D[$r15]
00001ee4: f4 30 fc              add $sp -0x4
00001ee7: fe 49 01              mov $r9 $sp
00001eea: a0 9f                 st b32 D[$r9] $r15
00001eec: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
00001ef0: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
00001ef4: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
00001ef8: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
00001efc: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
00001f00: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
00001f04: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
00001f08: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
00001f0c: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
00001f10: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
00001f14: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
00001f18: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
00001f1c: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
00001f20: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
00001f24: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
00001f28: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
00001f2c: 8e 00 01 01           mov $r14 0x10100
00001f30: ce ef 00              iords $r15 I[$r14]
00001f33: 89 00 91 00           mov $r9 0x9100
00001f37: ce 99 00              iords $r9 I[$r9]
00001f3a: b6 95 1f              shr b32 $r9 0x1f
00001f3d: b3 94 01 08           bra b32 $r9 0x1 ne 0x1f45
00001f41: 3e 41 1f 00         B lbra 0x1f41
00001f45: e5 f9 01 01         B or $r9 $r15 0x101
00001f49: f7 e9 00              iowrs I[$r14] $r9
00001f4c: 8f 00 91 00           mov $r15 0x9100
00001f50: ce f9 00              iords $r9 I[$r15]
00001f53: b6 95 1f              shr b32 $r9 0x1f
00001f56: b3 94 01 14           bra b32 $r9 0x1 ne 0x1f6a
00001f5a: 3e 5a 1f 00         B lbra 0x1f5a
00001f5e: 90 ff 01            B add b32 $r15 $r15 0x1
00001f61: b3 fe 00 04 11        bra b32 $r15 0x400 ne 0x1f72
00001f66: 3e 66 1f 00         B lbra 0x1f66
00001f6a: b2 fc               B mov b32 $r12 $r15
00001f6c: 8d 00 01 01           mov $r13 0x10100
00001f70: bd f4                 clear b32 $r15
00001f72: ce de 00            B iords $r14 I[$r13]
00001f75: ce c9 00              iords $r9 I[$r12]
00001f78: b6 95 1f              shr b32 $r9 0x1f
00001f7b: b3 94 01 08           bra b32 $r9 0x1 ne 0x1f83
00001f7f: 3e 7f 1f 00         B lbra 0x1f7f
00001f83: e4 e9 00 01         B and $r9 $r14 0x100
00001f87: f4 1b d7              bra ne 0x1f5e
00001f8a: fe 49 01              mov $r9 $sp
00001f8d: bf 9f                 ld b32 $r15 D[$r9]
00001f8f: 89 40 61 00           mov $r9 0x6140
00001f93: bf 99                 ld b32 $r9 D[$r9]
00001f95: a6 f9                 cmp b32 $r15 $r9
00001f97: f4 0b 07              bra e 0x1f9e
00001f9a: 7e 1b 81 00           lcall 0x811b
00001f9e: f4 30 04            B add $sp 0x4
00001fa1: f8 00                 ret

00001fa3: f4 30 fc           C  add $sp -0x4
00001fa6: f9 22                 mpush $r2
00001fa8: 82 40 61 00           mov $r2 0x6140
00001fac: bf 29                 ld b32 $r9 D[$r2]
00001fae: fe 41 01              mov $r1 $sp
00001fb1: da 44 03 82 00        mov $r10 0x820344
00001fb6: 90 11 0c              add b32 $r1 $r1 0xc
00001fb9: a0 19                 st b32 D[$r1] $r9
00001fbb: 7e ed 11 00           lcall 0x11ed
00001fbf: b2 a0                 mov b32 $r0 $r10
00001fc1: da 48 03 82 00        mov $r10 0x820348
00001fc6: 7e ed 11 00           lcall 0x11ed
00001fca: bf 1f                 ld b32 $r15 D[$r1]
00001fcc: bf 29                 ld b32 $r9 D[$r2]
00001fce: b2 ab                 mov b32 $r11 $r10
00001fd0: b2 0a                 mov b32 $r10 $r0
00001fd2: a6 f9                 cmp b32 $r15 $r9
00001fd4: f4 0b 07              bra e 0x1fdb
00001fd7: 7e 1b 81 00           lcall 0x811b
00001fdb: fb 25 04            B mpopaddret $r2 0x4

00001fde: f4 30 fc           C  add $sp -0x4
00001fe1: 8f 40 61 00           mov $r15 0x6140
00001fe5: f9 02                 mpush $r0
00001fe7: bf ff                 ld b32 $r15 D[$r15]
00001fe9: fe 49 01              mov $r9 $sp
00001fec: 90 99 04              add b32 $r9 $r9 0x4
00001fef: b2 a0                 mov b32 $r0 $r10
00001ff1: a0 9f                 st b32 D[$r9] $r15
00001ff3: 0e 1c                 mov $r14 0x1c
00001ff5: b3 a0 00 30           bra b32 $r10 0x0 e 0x2025
00001ff9: bd b4                 clear b32 $r11
00001ffb: 0c 20                 mov $r12 0x20
00001ffd: 7e d3 0e 00           lcall 0xed3
00002001: 09 01                 mov $r9 0x1
00002003: 20 09                 st b8 D[$r0] $r9
00002005: 7e a3 1f 00           lcall 0x1fa3
00002009: 09 6b                 mov $r9 0x6b
0000200b: 35 09 19              st b8 D[$r0+0x19] $r9
0000200e: 09 65                 mov $r9 0x65
00002010: 35 09 1a              st b8 D[$r0+0x1a] $r9
00002013: 09 79                 mov $r9 0x79
00002015: b5 0b 04              st b32 D[$r0+0x10] $r11
00002018: b5 0a 03              st b32 D[$r0+0xc] $r10
0000201b: 35 09 1b              st b8 D[$r0+0x1b] $r9
0000201e: bd e4                 clear b32 $r14
00002020: 09 80                 mov $r9 -0x80
00002022: 35 09 1c              st b8 D[$r0+0x1c] $r9
00002025: fe 49 01            B mov $r9 $sp
00002028: 90 99 04              add b32 $r9 $r9 0x4
0000202b: bf 9f                 ld b32 $r15 D[$r9]
0000202d: 89 40 61 00           mov $r9 0x6140
00002031: bf 99                 ld b32 $r9 D[$r9]
00002033: b2 ea                 mov b32 $r10 $r14
00002035: a6 f9                 cmp b32 $r15 $r9
00002037: f4 0b 07              bra e 0x203e
0000203a: 7e 1b 81 00           lcall 0x811b
0000203e: fb 05 04            B mpopaddret $r0 0x4

00002041: f4 30 fc           C  add $sp -0x4
00002044: 8f 40 61 00           mov $r15 0x6140
00002048: f9 02                 mpush $r0
0000204a: bf ff                 ld b32 $r15 D[$r15]
0000204c: fe 49 01              mov $r9 $sp
0000204f: 90 99 04              add b32 $r9 $r9 0x4
00002052: b2 a0                 mov b32 $r0 $r10
00002054: a0 9f                 st b32 D[$r9] $r15
00002056: 8a 10 61 00           mov $r10 0x6110
0000205a: 7e de 1f 00           lcall 0x1fde
0000205e: b3 a4 00 25           bra b32 $r10 0x0 ne 0x2083
00002062: 8a 10 61 00           mov $r10 0x6110
00002066: 0b 02                 mov $r11 0x2
00002068: 7e 1a 1e 00           lcall 0x1e1a
0000206c: b3 a4 00 17           bra b32 $r10 0x0 ne 0x2083
00002070: f4 3c 02              ??? 0x2 [unknown: 00 3c 00] [unknown instruction]
00002073: f0 03 00              sethi $r0 0x0
00002076: fa 00 05              xdld $r0 $r0
00002079: f8 03                 xdwait
0000207b: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
0000207f: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
00002083: fe 49 01            B mov $r9 $sp
00002086: 90 99 04              add b32 $r9 $r9 0x4
00002089: bf 9f                 ld b32 $r15 D[$r9]
0000208b: 89 40 61 00           mov $r9 0x6140
0000208f: bf 99                 ld b32 $r9 D[$r9]
00002091: a6 f9                 cmp b32 $r15 $r9
00002093: f4 0b 07              bra e 0x209a
00002096: 7e 1b 81 00           lcall 0x811b
0000209a: fb 05 04            B mpopaddret $r0 0x4

0000209d: 8f 40 61 00        C  mov $r15 0x6140
000020a1: bf ff                 ld b32 $r15 D[$r15]
000020a3: f4 30 fc              add $sp -0x4
000020a6: fe 49 01              mov $r9 $sp
000020a9: a0 9f                 st b32 D[$r9] $r15
000020ab: 89 00 0f 04           mov $r9 0x40f00
000020af: 8f 00 1f 04           mov $r15 0x41f00
000020b3: a6 a9               B cmp b32 $r10 $r9
000020b5: f4 1b 09              bra ne 0x20be
000020b8: 0a 01                 mov $r10 0x1
000020ba: 3e ca 20 00           lbra 0x20ca
000020be: b8 99 00 01 00      B add b32 $r9 $r9 0x100
000020c3: a6 9f                 cmp b32 $r9 $r15
000020c5: f4 1b ee              bra ne 0x20b3
000020c8: 3d a4                 clear b8 $r10
000020ca: fe 49 01            B mov $r9 $sp
000020cd: bf 9f                 ld b32 $r15 D[$r9]
000020cf: 89 40 61 00           mov $r9 0x6140
000020d3: bf 99                 ld b32 $r9 D[$r9]
000020d5: a6 f9                 cmp b32 $r15 $r9
000020d7: f4 0b 07              bra e 0x20de
000020da: 7e 1b 81 00           lcall 0x811b
000020de: f4 30 04            B add $sp 0x4
000020e1: f8 00                 ret

000020e3: 89 40 61 00        C  mov $r9 0x6140
000020e7: bf 99                 ld b32 $r9 D[$r9]
000020e9: f4 30 fc              add $sp -0x4
000020ec: fe 4f 01              mov $r15 $sp
000020ef: a0 f9                 st b32 D[$r15] $r9
000020f1: 89 2c a0 10           mov $r9 0x10a02c
000020f5: a6 a9                 cmp b32 $r10 $r9
000020f7: f4 0b 1f              bra e 0x2116
000020fa: b8 99 10 10 00        add b32 $r9 $r9 0x1010
000020ff: 8f 7c b0 10           mov $r15 0x10b07c
00002103: a6 a9               B cmp b32 $r10 $r9
00002105: f4 0b 11              bra e 0x2116
00002108: 90 99 04              add b32 $r9 $r9 0x4
0000210b: a6 9f                 cmp b32 $r9 $r15
0000210d: f4 1b f6              bra ne 0x2103
00002110: 3d a4                 clear b8 $r10
00002112: 3e 18 21 00           lbra 0x2118
00002116: 0a 01               B mov $r10 0x1
00002118: fe 49 01            B mov $r9 $sp
0000211b: bf 9f                 ld b32 $r15 D[$r9]
0000211d: 89 40 61 00           mov $r9 0x6140
00002121: bf 99                 ld b32 $r9 D[$r9]
00002123: a6 f9                 cmp b32 $r15 $r9
00002125: f4 0b 07              bra e 0x212c
00002128: 7e 1b 81 00           lcall 0x811b
0000212c: f4 30 04            B add $sp 0x4
0000212f: f8 00                 ret

00002131: f4 30 fc           C  add $sp -0x4
00002134: f9 32                 mpush $r3
00002136: 98 af 09              ld b32 $r15 D[$r10+0x24]
00002139: 98 a9 08              ld b32 $r9 D[$r10+0x20]
0000213c: 8d 00 03 00           mov $r13 0x300
00002140: 8e 40 61 00           mov $r14 0x6140
00002144: b6 f4 18              shl b32 $r15 0x18
00002147: b6 95 08              shr b32 $r9 0x8
0000214a: fd 9f 05              or $r9 $r15
0000214d: b5 d9 08              st b32 D[$r13+0x20] $r9
00002150: 98 af 09              ld b32 $r15 D[$r10+0x24]
00002153: bf ee                 ld b32 $r14 D[$r14]
00002155: f4 30 f8              add $sp -0x8
00002158: fe 49 01              mov $r9 $sp
0000215b: b6 f5 08              shr b32 $r15 0x8
0000215e: 90 99 18              add b32 $r9 $r9 0x18
00002161: a0 9e                 st b32 D[$r9] $r14
00002163: b5 df 09              st b32 D[$r13+0x24] $r15
00002166: 98 af 25              ld b32 $r15 D[$r10+0x94]
00002169: 98 a9 24              ld b32 $r9 D[$r10+0x90]
0000216c: bd 24                 clear b32 $r2
0000216e: 03 01                 mov $r3 0x1
00002170: b6 f4 18              shl b32 $r15 0x18
00002173: b6 95 08              shr b32 $r9 0x8
00002176: fd 9f 05              or $r9 $r15
00002179: b5 d9 04              st b32 D[$r13+0x10] $r9
0000217c: 98 a9 25              ld b32 $r9 D[$r10+0x94]
0000217f: b6 95 08              shr b32 $r9 0x8
00002182: b5 d9 05              st b32 D[$r13+0x14] $r9
00002185: 98 a1 0a              ld b32 $r1 D[$r10+0x28]
00002188: 3e dc 21 00           lbra 0x21dc
0000218c: b2 10               B mov b32 $r0 $r1
0000218e: b1 16 00 01           cmp b32 $r1 0x100
00002192: f4 0d 06              bra be 0x2198
00002195: 40 00 01              mov $r0 0x100
00002198: 89 20 03 00         B mov $r9 0x320
0000219c: b0 31 00              st b32 D[$sp] $r3
0000219f: b0 91 01              st b32 D[$sp+0x4] $r9
000021a2: 8a 00 49 00           mov $r10 0x4900
000021a6: 3d b4                 clear b8 $r11
000021a8: b2 2c                 mov b32 $r12 $r2
000021aa: b2 0d                 mov b32 $r13 $r0
000021ac: b2 3e                 mov b32 $r14 $r3
000021ae: 7e 5b 05 00           lcall 0x55b
000021b2: a6 a0                 cmp b32 $r10 $r0
000021b4: f4 1b 32              bra ne 0x21e6
000021b7: 89 10 03 00           mov $r9 0x310
000021bb: b0 31 00              st b32 D[$sp] $r3
000021be: b0 91 01              st b32 D[$sp+0x4] $r9
000021c1: 8a 00 49 00           mov $r10 0x4900
000021c5: 3d b4                 clear b8 $r11
000021c7: b2 2c                 mov b32 $r12 $r2
000021c9: b2 0d                 mov b32 $r13 $r0
000021cb: bd e4                 clear b32 $r14
000021cd: 7e 5b 05 00           lcall 0x55b
000021d1: a6 a0                 cmp b32 $r10 $r0
000021d3: f4 1b 13              bra ne 0x21e6
000021d6: bc 20 20              add b32 $r2 $r2 $r0
000021d9: bb 10 02              sub b32 $r1 $r0
000021dc: b3 14 00 b0         B bra b32 $r1 0x0 ne 0x218c
000021e0: bd a4                 clear b32 $r10
000021e2: 3e e8 21 00           lbra 0x21e8
000021e6: 0a 02               B mov $r10 0x2
000021e8: fe 49 01            B mov $r9 $sp
000021eb: 90 99 18              add b32 $r9 $r9 0x18
000021ee: bf 9f                 ld b32 $r15 D[$r9]
000021f0: 89 40 61 00           mov $r9 0x6140
000021f4: bf 99                 ld b32 $r9 D[$r9]
000021f6: a6 f9                 cmp b32 $r15 $r9
000021f8: f4 0b 07              bra e 0x21ff
000021fb: 7e 1b 81 00           lcall 0x811b
000021ff: f4 30 08            B add $sp 0x8
00002202: fb 35 04              mpopaddret $r3 0x4

00002205: f4 30 f4           C  add $sp -0xc
00002208: 8d 40 61 00           mov $r13 0x6140
0000220c: f9 82                 mpush $r8
0000220e: bf dd                 ld b32 $r13 D[$r13]
00002210: f4 30 f0              add $sp -0x10
00002213: fe 49 01              mov $r9 $sp
00002216: 90 99 3c              add b32 $r9 $r9 0x3c
00002219: 98 ae 06              ld b32 $r14 D[$r10+0x18]
0000221c: 98 af 07              ld b32 $r15 D[$r10+0x1c]
0000221f: a0 9d                 st b32 D[$r9] $r13
00002221: b8 ee ff 0f 00        add b32 $r14 $r14 0xfff
00002226: 91 ff 00              adc b32 $r15 $r15 0x0
00002229: 49 00 f0              mov $r9 -0x1000
0000222c: b2 a4                 mov b32 $r4 $r10
0000222e: b2 f5                 mov b32 $r5 $r15
00002230: 98 a6 04              ld b32 $r6 D[$r10+0x10]
00002233: 98 a7 05              ld b32 $r7 D[$r10+0x14]
00002236: ff e9 84              and $r8 $r14 $r9
00002239: bd 04                 clear b32 $r0
0000223b: 7e b3 1d 00           lcall 0x1db3
0000223f: bd 14                 clear b32 $r1
00002241: 3e 9f 22 00           lbra 0x229f
00002245: fe 49 01            B mov $r9 $sp
00002248: 90 99 34              add b32 $r9 $r9 0x34
0000224b: b2 7b                 mov b32 $r11 $r7
0000224d: b2 6a                 mov b32 $r10 $r6
0000224f: b0 91 00              st b32 D[$sp] $r9
00002252: b2 1d                 mov b32 $r13 $r1
00002254: b2 0c                 mov b32 $r12 $r0
00002256: 98 42 22              ld b32 $r2 D[$r4+0x88]
00002259: 98 43 23              ld b32 $r3 D[$r4+0x8c]
0000225c: 8e 20 03 00           mov $r14 0x320
00002260: 7e 1a 1a 00           lcall 0x1a1a
00002264: b3 a4 00 4a           bra b32 $r10 0x0 ne 0x22ae
00002268: 49 00 10              mov $r9 0x1000
0000226b: b0 91 00              st b32 D[$sp] $r9
0000226e: 89 20 03 00           mov $r9 0x320
00002272: b0 91 02              st b32 D[$sp+0x8] $r9
00002275: 89 10 03 00           mov $r9 0x310
00002279: b0 a1 01              st b32 D[$sp+0x4] $r10
0000227c: b0 91 03              st b32 D[$sp+0xc] $r9
0000227f: bc 02 c0              add b32 $r12 $r0 $r2
00002282: bc 13 d1              adc b32 $r13 $r1 $r3
00002285: b4 a0 0d              ld b32 $r10 D[$sp+0x34]
00002288: b4 b0 0e              ld b32 $r11 D[$sp+0x38]
0000228b: 8e 00 06 00           mov $r14 0x600
0000228f: 7e 89 06 00           lcall 0x689
00002293: b3 a4 00 1b           bra b32 $r10 0x0 ne 0x22ae
00002297: b8 00 00 10 00        add b32 $r0 $r0 0x1000
0000229c: 91 11 00              adc b32 $r1 $r1 0x0
0000229f: a6 51               B cmp b32 $r5 $r1
000022a1: f4 0c a4              bra a 0x2245
000022a4: f4 1b 08              bra ne 0x22ac
000022a7: a6 80                 cmp b32 $r8 $r0
000022a9: f4 0c 9c              bra a 0x2245
000022ac: bd a4               B clear b32 $r10
000022ae: fe 49 01            B mov $r9 $sp
000022b1: 90 99 3c              add b32 $r9 $r9 0x3c
000022b4: bf 9f                 ld b32 $r15 D[$r9]
000022b6: 89 40 61 00           mov $r9 0x6140
000022ba: bf 99                 ld b32 $r9 D[$r9]
000022bc: a6 f9                 cmp b32 $r15 $r9
000022be: f4 0b 07              bra e 0x22c5
000022c1: 7e 1b 81 00           lcall 0x811b
000022c5: f4 30 10            B add $sp 0x10
000022c8: fb 85 0c              mpopaddret $r8 0xc

000022cb: f4 30 e4           C  add $sp -0x1c
000022ce: 8f 40 61 00           mov $r15 0x6140
000022d2: f9 62                 mpush $r6
000022d4: bf ff                 ld b32 $r15 D[$r15]
000022d6: f4 30 f0              add $sp -0x10
000022d9: fe 49 01              mov $r9 $sp
000022dc: 90 99 44              add b32 $r9 $r9 0x44
000022df: 8a 44 82 11           mov $r10 0x118244
000022e3: a0 9f                 st b32 D[$r9] $r15
000022e5: 7e ed 11 00           lcall 0x11ed
000022e9: b2 a4                 mov b32 $r4 $r10
000022eb: 8a 48 82 11           mov $r10 0x118248
000022ef: 7e ed 11 00           lcall 0x11ed
000022f3: b2 a1                 mov b32 $r1 $r10
000022f5: 7e 1b 1c 00           lcall 0x1c1b
000022f9: b2 a0                 mov b32 $r0 $r10
000022fb: b3 ad 00 c0 05        bra b32 $r10 0x0 ne 0x28bb
00002300: 8a 44 82 11           mov $r10 0x118244
00002304: bd b4                 clear b32 $r11
00002306: 7e 01 11 00           lcall 0x1101
0000230a: 8a 48 82 11           mov $r10 0x118248
0000230e: bd b4                 clear b32 $r11
00002310: 7e 01 11 00           lcall 0x1101
00002314: 7e da 28 00           lcall 0x28da
00002318: b2 a0                 mov b32 $r0 $r10
0000231a: b3 ad 00 a1 05        bra b32 $r10 0x0 ne 0x28bb
0000231f: 7e 12 10 00           lcall 0x1012
00002323: 7e 63 08 00           lcall 0x863
00002327: b2 a0                 mov b32 $r0 $r10
00002329: b3 ad 00 92 05        bra b32 $r10 0x0 ne 0x28bb
0000232e: 8a 6c 8c 11           mov $r10 0x118c6c
00002332: 7e ed 11 00           lcall 0x11ed
00002336: f0 a4 01              and $r10 0x1
00002339: f4 1b 10              bra ne 0x2349
0000233c: b3 49 00 4d 01        bra b32 $r4 0x0 e 0x2489
00002341: b3 14 00 12           bra b32 $r1 0x0 ne 0x2353
00002345: 3e 89 24 00           lbra 0x2489
00002349: b3 49 00 61 05      B bra b32 $r4 0x0 e 0x28aa
0000234e: b3 19 00 5c 05        bra b32 $r1 0x0 e 0x28aa
00002353: 95 49 04            B shr b32 $r9 $r4 0x4
00002356: 95 1f 18              shr b32 $r15 $r1 0x18
00002359: 94 96 0c              shl b32 $r6 $r9 0xc
0000235c: 8c 00 00 02           mov $r12 0x20000
00002360: 95 19 04              shr b32 $r9 $r1 0x4
00002363: bd d4                 clear b32 $r13
00002365: 94 9e 0c              shl b32 $r14 $r9 0xc
00002368: 95 45 18              shr b32 $r5 $r4 0x18
0000236b: bc ec 20              add b32 $r2 $r14 $r12
0000236e: bc fd 31              adc b32 $r3 $r15 $r13
00002371: a6 35                 cmp b32 $r3 $r5
00002373: f4 0c 11              bra a 0x2384
00002376: f4 1b 08              bra ne 0x237e
00002379: a6 26                 cmp b32 $r2 $r6
0000237b: f4 0c 09              bra a 0x2384
0000237e: 00 05               B mov $r0 0x5
00002380: 3e bb 28 00           lbra 0x28bb
00002384: 8a 24 a8 1f         B mov $r10 0x1fa824
00002388: 7e ed 11 00           lcall 0x11ed
0000238c: b2 a0                 mov b32 $r0 $r10
0000238e: 8a 28 a8 1f           mov $r10 0x1fa828
00002392: 7e ed 11 00           lcall 0x11ed
00002396: b3 00 00 12           bra b32 $r0 0x0 e 0x23a8
0000239a: b3 a0 00 0e           bra b32 $r10 0x0 e 0x23a8
0000239e: a6 40                 cmp b32 $r4 $r0
000023a0: f4 1b 08              bra ne 0x23a8
000023a3: a6 1a                 cmp b32 $r1 $r10
000023a5: f4 0b 22              bra e 0x23c7
000023a8: 7e 27 74 00         B lcall 0x7427
000023ac: 40 9b 00              mov $r0 0x9b
000023af: 33 ad 00 0c 05        bra b8 $r10 0x0 ne 0x28bb
000023b4: b2 6a                 mov b32 $r10 $r6
000023b6: b2 5b                 mov b32 $r11 $r5
000023b8: b2 3d                 mov b32 $r13 $r3
000023ba: b2 2c                 mov b32 $r12 $r2
000023bc: 7e f0 29 00           lcall 0x29f0
000023c0: b2 a0                 mov b32 $r0 $r10
000023c2: b3 ad 00 f9 04        bra b32 $r10 0x0 ne 0x28bb
000023c7: 09 08               B mov $r9 0x8
000023c9: b0 31 01              st b32 D[$sp+0x4] $r3
000023cc: b0 21 00              st b32 D[$sp] $r2
000023cf: b0 91 03              st b32 D[$sp+0xc] $r9
000023d2: b0 91 02              st b32 D[$sp+0x8] $r9
000023d5: 8a 30 03 00           mov $r10 0x330
000023d9: 0b 06                 mov $r11 0x6
000023db: 0c 01                 mov $r12 0x1
000023dd: b2 6d                 mov b32 $r13 $r6
000023df: b2 5e                 mov b32 $r14 $r5
000023e1: 7e d9 2a 00           lcall 0x2ad9
000023e5: b2 a0                 mov b32 $r0 $r10
000023e7: b3 ad 00 d4 04        bra b32 $r10 0x0 ne 0x28bb
000023ec: 8a 00 04 00           mov $r10 0x400
000023f0: 4b 00 01              mov $r11 0x100
000023f3: b2 6c                 mov b32 $r12 $r6
000023f5: b2 5d                 mov b32 $r13 $r5
000023f7: 8e 10 03 00           mov $r14 0x310
000023fb: 7e aa 19 00           lcall 0x19aa
000023ff: b2 a0                 mov b32 $r0 $r10
00002401: b3 ad 00 ba 04        bra b32 $r10 0x0 ne 0x28bb
00002406: 8e 00 04 00           mov $r14 0x400
0000240a: bf ef                 ld b32 $r15 D[$r14]
0000240c: d9 b3 60 1a 37        mov $r9 0x371a60b3
00002411: a6 f9                 cmp b32 $r15 $r9
00002413: f5 1b 9e 04           bra ne 0x28b1
00002417: 98 ef 01              ld b32 $r15 D[$r14+0x4]
0000241a: d9 21 ae 3a dc        mov $r9 0xdc3aae21
0000241f: a6 f9                 cmp b32 $r15 $r9
00002421: f5 1b 90 04           bra ne 0x28b1
00002425: 98 e9 02              ld b32 $r9 D[$r14+0x8]
00002428: b3 9d 01 89 04        bra b32 $r9 0x1 ne 0x28b1
0000242d: 98 e9 03              ld b32 $r9 D[$r14+0xc]
00002430: b3 9d 00 81 04        bra b32 $r9 0x0 ne 0x28b1
00002435: 98 ef 3e              ld b32 $r15 D[$r14+0xf8]
00002438: d9 a0 a0 a0 a0        mov $r9 0xa0a0a0a0
0000243d: a6 f9                 cmp b32 $r15 $r9
0000243f: f5 1b 72 04           bra ne 0x28b1
00002443: 98 e9 3f              ld b32 $r9 D[$r14+0xfc]
00002446: a6 9f                 cmp b32 $r9 $r15
00002448: f5 1b 69 04           bra ne 0x28b1
0000244c: 98 e9 1c              ld b32 $r9 D[$r14+0x70]
0000244f: a6 96                 cmp b32 $r9 $r6
00002451: f5 1b 67 04           bra ne 0x28b8
00002455: 98 e9 1d              ld b32 $r9 D[$r14+0x74]
00002458: a6 95                 cmp b32 $r9 $r5
0000245a: f5 1b 5e 04           bra ne 0x28b8
0000245e: 98 e9 2a              ld b32 $r9 D[$r14+0xa8]
00002461: a6 92                 cmp b32 $r9 $r2
00002463: f5 1b 55 04           bra ne 0x28b8
00002467: 98 e9 2b              ld b32 $r9 D[$r14+0xac]
0000246a: a6 93                 cmp b32 $r9 $r3
0000246c: f5 1b 4c 04           bra ne 0x28b8
00002470: 18 e9 f1              ld b8 $r9 D[$r14+0xf1]
00002473: f0 94 01              and $r9 0x1
00002476: f4 0b 09              bra e 0x247f
00002479: 0a 01                 mov $r10 0x1
0000247b: 7e 9b 67 00           lcall 0x679b
0000247f: 3d 14               B clear b8 $r1
00002481: 05 01                 mov $r5 0x1
00002483: 3d 44                 clear b8 $r4
00002485: 3e 55 26 00           lbra 0x2655
00002489: 89 50 16 00         B mov $r9 0x1650
0000248d: 98 9f 01              ld b32 $r15 D[$r9+0x4]
00002490: bf 9c                 ld b32 $r12 D[$r9]
00002492: 89 58 16 00           mov $r9 0x1658
00002496: bf 9d                 ld b32 $r13 D[$r9]
00002498: 8a 00 04 00           mov $r10 0x400
0000249c: 4b 00 01              mov $r11 0x100
0000249f: 8e 20 03 00           mov $r14 0x320
000024a3: ff fd d5              or $r13 $r15 $r13
000024a6: 7e aa 19 00           lcall 0x19aa
000024aa: b2 a0                 mov b32 $r0 $r10
000024ac: b3 ad 00 0f 04        bra b32 $r10 0x0 ne 0x28bb
000024b1: 8e 00 04 00           mov $r14 0x400
000024b5: bf ef                 ld b32 $r15 D[$r14]
000024b7: d9 b3 60 1a 37        mov $r9 0x371a60b3
000024bc: a6 f9                 cmp b32 $r15 $r9
000024be: f4 1b 16              bra ne 0x24d4
000024c1: 98 ef 01              ld b32 $r15 D[$r14+0x4]
000024c4: d9 21 ae 3a dc        mov $r9 0xdc3aae21
000024c9: a6 f9                 cmp b32 $r15 $r9
000024cb: f4 1b 09              bra ne 0x24d4
000024ce: 3d 14                 clear b8 $r1
000024d0: 3e d8 25 00           lbra 0x25d8
000024d4: 8b 00 04 00         B mov $r11 0x400
000024d8: 4c 00 01              mov $r12 0x100
000024db: 8a 00 05 00           mov $r10 0x500
000024df: 7e 0c 0f 00           lcall 0xf0c
000024e3: 8a 00 04 00           mov $r10 0x400
000024e7: bd b4                 clear b32 $r11
000024e9: 4c 00 01              mov $r12 0x100
000024ec: 7e d3 0e 00           lcall 0xed3
000024f0: 82 00 05 00           mov $r2 0x500
000024f4: bf 2f                 ld b32 $r15 D[$r2]
000024f6: d9 93 9d c3 c6        mov $r9 0xc6c39d93
000024fb: a6 f9                 cmp b32 $r15 $r9
000024fd: f5 1b b4 03           bra ne 0x28b1
00002501: 98 2f 01              ld b32 $r15 D[$r2+0x4]
00002504: d9 e6 b9 3b 8a        mov $r9 0x8a3bb9e6
00002509: a6 f9                 cmp b32 $r15 $r9
0000250b: f5 1b a6 03           bra ne 0x28b1
0000250f: 98 29 02              ld b32 $r9 D[$r2+0x8]
00002512: b3 9d 02 9f 03        bra b32 $r9 0x2 ne 0x28b1
00002517: 98 29 03              ld b32 $r9 D[$r2+0xc]
0000251a: b3 9d 00 97 03        bra b32 $r9 0x0 ne 0x28b1
0000251f: 98 29 29              ld b32 $r9 D[$r2+0xa4]
00002522: b3 9d 00 8f 03        bra b32 $r9 0x0 ne 0x28b1
00002527: b2 2a                 mov b32 $r10 $r2
00002529: 0b 01                 mov $r11 0x1
0000252b: 0c 04                 mov $r12 0x4
0000252d: 7e 68 39 00           lcall 0x3968
00002531: b2 a0                 mov b32 $r0 $r10
00002533: b3 ad 00 88 03        bra b32 $r10 0x0 ne 0x28bb
00002538: 98 29 28              ld b32 $r9 D[$r2+0xa0]
0000253b: f0 94 01              and $r9 0x1
0000253e: f4 0b 09              bra e 0x2547
00002541: 0a 01                 mov $r10 0x1
00002543: 7e 9b 67 00           lcall 0x679b
00002547: 8f 00 05 00         B mov $r15 0x500
0000254b: 98 f9 07              ld b32 $r9 D[$r15+0x1c]
0000254e: b3 94 00 12           bra b32 $r9 0x0 ne 0x2560
00002552: 98 f9 06              ld b32 $r9 D[$r15+0x18]
00002555: 40 96 00              mov $r0 0x96
00002558: b1 96 ff 00           cmp b32 $r9 0xff
0000255c: f5 0d 5f 03           bra be 0x28bb
00002560: 7e b3 1d 00         B lcall 0x1db3
00002564: 89 00 05 00           mov $r9 0x500
00002568: fe 41 01              mov $r1 $sp
0000256b: bd c4                 clear b32 $r12
0000256d: 90 11 3c              add b32 $r1 $r1 0x3c
00002570: bd d4                 clear b32 $r13
00002572: b0 11 00              st b32 D[$sp] $r1
00002575: 8e 20 03 00           mov $r14 0x320
00002579: 98 9a 04              ld b32 $r10 D[$r9+0x10]
0000257c: 98 9b 05              ld b32 $r11 D[$r9+0x14]
0000257f: 7e 1a 1a 00           lcall 0x1a1a
00002583: b2 a0                 mov b32 $r0 $r10
00002585: b3 ad 00 36 03        bra b32 $r10 0x0 ne 0x28bb
0000258a: bf 1c                 ld b32 $r12 D[$r1]
0000258c: 98 1d 01              ld b32 $r13 D[$r1+0x4]
0000258f: 8a 00 04 00           mov $r10 0x400
00002593: 4b 00 01              mov $r11 0x100
00002596: 8e 20 03 00           mov $r14 0x320
0000259a: 7e aa 19 00           lcall 0x19aa
0000259e: b2 a0                 mov b32 $r0 $r10
000025a0: b3 ad 00 1b 03        bra b32 $r10 0x0 ne 0x28bb
000025a5: 09 04                 mov $r9 0x4
000025a7: 8a 00 04 00           mov $r10 0x400
000025ab: 30 91 00              st b8 D[$sp] $r9
000025ae: 4b 00 01              mov $r11 0x100
000025b1: 8c 40 05 00           mov $r12 0x540
000025b5: 0d 20                 mov $r13 0x20
000025b7: 0e 01                 mov $r14 0x1
000025b9: 7e 25 3b 00           lcall 0x3b25
000025bd: b2 a0                 mov b32 $r0 $r10
000025bf: b3 ad 00 fc 02        bra b32 $r10 0x0 ne 0x28bb
000025c4: 89 00 04 00           mov $r9 0x400
000025c8: 98 9a 3b              ld b32 $r10 D[$r9+0xec]
000025cb: 7e ab 2d 00           lcall 0x2dab
000025cf: b2 a0                 mov b32 $r0 $r10
000025d1: b3 ad 00 ea 02        bra b32 $r10 0x0 ne 0x28bb
000025d6: 01 01                 mov $r1 0x1
000025d8: bd 94               B clear b32 $r9
000025da: fe 4f 01              mov $r15 $sp
000025dd: 90 ff 34              add b32 $r15 $r15 0x34
000025e0: b5 f9 01              st b32 D[$r15+0x4] $r9
000025e3: a0 f9                 st b32 D[$r15] $r9
000025e5: 92 ff 08              sub b32 $r15 $r15 0x8
000025e8: b5 f9 01              st b32 D[$r15+0x4] $r9
000025eb: a0 f9                 st b32 D[$r15] $r9
000025ed: 33 14 00 37           bra b8 $r1 0x0 ne 0x2624
000025f1: 89 00 04 00           mov $r9 0x400
000025f5: 18 99 f1              ld b8 $r9 D[$r9+0xf1]
000025f8: f0 94 01              and $r9 0x1
000025fb: f4 0b 09              bra e 0x2604
000025fe: 0a 01                 mov $r10 0x1
00002600: 7e 9b 67 00           lcall 0x679b
00002604: fe 4a 01            B mov $r10 $sp
00002607: fe 4b 01              mov $r11 $sp
0000260a: 90 aa 34              add b32 $r10 $r10 0x34
0000260d: 90 bb 2c              add b32 $r11 $r11 0x2c
00002610: 7e 4c 29 00           lcall 0x294c
00002614: b2 a0                 mov b32 $r0 $r10
00002616: b3 a0 10 0e           bra b32 $r10 0x10 e 0x2624
0000261a: 04 01                 mov $r4 0x1
0000261c: b3 a0 00 0a           bra b32 $r10 0x0 e 0x2626
00002620: 3e bb 28 00           lbra 0x28bb
00002624: 3d 44               B clear b8 $r4
00002626: fe 49 01            B mov $r9 $sp
00002629: 90 99 2c              add b32 $r9 $r9 0x2c
0000262c: bf 9e                 ld b32 $r14 D[$r9]
0000262e: 30 11 04              st b8 D[$sp+0x4] $r1
00002631: 98 99 01              ld b32 $r9 D[$r9+0x4]
00002634: 8a 00 04 00           mov $r10 0x400
00002638: 32 4b                 mov b8 $r11 $r4
0000263a: b0 91 00              st b32 D[$sp] $r9
0000263d: fe 49 01              mov $r9 $sp
00002640: 90 99 34              add b32 $r9 $r9 0x34
00002643: bf 9c                 ld b32 $r12 D[$r9]
00002645: 98 9d 01              ld b32 $r13 D[$r9+0x4]
00002648: 7e c2 15 00           lcall 0x15c2
0000264c: b2 a0                 mov b32 $r0 $r10
0000264e: b3 ad 00 6d 02        bra b32 $r10 0x0 ne 0x28bb
00002653: 3d 54                 clear b8 $r5
00002655: bd 24               B clear b32 $r2
00002657: bd 34                 clear b32 $r3
00002659: b0 31 00            B st b32 D[$sp] $r3
0000265c: b0 31 01              st b32 D[$sp+0x4] $r3
0000265f: b0 31 02              st b32 D[$sp+0x8] $r3
00002662: b0 31 03              st b32 D[$sp+0xc] $r3
00002665: 8a 30 03 00           mov $r10 0x330
00002669: b2 2b                 mov b32 $r11 $r2
0000266b: 3d c4                 clear b8 $r12
0000266d: bd d4                 clear b32 $r13
0000266f: bd e4                 clear b32 $r14
00002671: 7e d9 2a 00           lcall 0x2ad9
00002675: b2 a0                 mov b32 $r0 $r10
00002677: b3 ad 00 44 02        bra b32 $r10 0x0 ne 0x28bb
0000267c: 90 22 01              add b32 $r2 $r2 0x1
0000267f: b3 24 08 da           bra b32 $r2 0x8 ne 0x2659
00002683: bd 24                 clear b32 $r2
00002685: bd 34                 clear b32 $r3
00002687: b0 31 00            B st b32 D[$sp] $r3
0000268a: b0 31 01              st b32 D[$sp+0x4] $r3
0000268d: b0 31 02              st b32 D[$sp+0x8] $r3
00002690: b0 31 03              st b32 D[$sp+0xc] $r3
00002693: 8a 48 03 00           mov $r10 0x348
00002697: b2 2b                 mov b32 $r11 $r2
00002699: 3d c4                 clear b8 $r12
0000269b: bd d4                 clear b32 $r13
0000269d: bd e4                 clear b32 $r14
0000269f: 7e d9 2a 00           lcall 0x2ad9
000026a3: b2 a0                 mov b32 $r0 $r10
000026a5: b3 ad 00 16 02        bra b32 $r10 0x0 ne 0x28bb
000026aa: 90 22 01              add b32 $r2 $r2 0x1
000026ad: b3 24 08 da           bra b32 $r2 0x8 ne 0x2687
000026b1: 33 54 00 3f           bra b8 $r5 0x0 ne 0x26f0
000026b5: 33 14 00 20           bra b8 $r1 0x0 ne 0x26d5
000026b9: 33 40 00 1c           bra b8 $r4 0x0 e 0x26d5
000026bd: 89 00 04 00           mov $r9 0x400
000026c1: 98 9a 1c              ld b32 $r10 D[$r9+0x70]
000026c4: 98 9b 1d              ld b32 $r11 D[$r9+0x74]
000026c7: 7e 8a 2a 00           lcall 0x2a8a
000026cb: b2 a0                 mov b32 $r0 $r10
000026cd: b3 a0 00 2d           bra b32 $r10 0x0 e 0x26fa
000026d1: 3e bb 28 00           lbra 0x28bb
000026d5: 89 00 04 00         B mov $r9 0x400
000026d9: 98 9c 2a              ld b32 $r12 D[$r9+0xa8]
000026dc: 98 9d 2b              ld b32 $r13 D[$r9+0xac]
000026df: 98 9a 1c              ld b32 $r10 D[$r9+0x70]
000026e2: 98 9b 1d              ld b32 $r11 D[$r9+0x74]
000026e5: 7e f0 29 00           lcall 0x29f0
000026e9: b2 a0                 mov b32 $r0 $r10
000026eb: b3 ad 00 d0 01        bra b32 $r10 0x0 ne 0x28bb
000026f0: 33 1d 00 89 00      B bra b8 $r1 0x0 ne 0x2779
000026f5: 33 5d 00 d7 00        bra b8 $r5 0x0 ne 0x27cc
000026fa: 09 08               B mov $r9 0x8
000026fc: 82 00 04 00           mov $r2 0x400
00002700: 98 2e 26              ld b32 $r14 D[$r2+0x98]
00002703: 98 2f 27              ld b32 $r15 D[$r2+0x9c]
00002706: 8a 30 03 00           mov $r10 0x330
0000270a: b0 f1 01              st b32 D[$sp+0x4] $r15
0000270d: b0 e1 00              st b32 D[$sp] $r14
00002710: b0 91 03              st b32 D[$sp+0xc] $r9
00002713: b0 91 02              st b32 D[$sp+0x8] $r9
00002716: 0b 06                 mov $r11 0x6
00002718: 0c 01                 mov $r12 0x1
0000271a: 98 2d 1c              ld b32 $r13 D[$r2+0x70]
0000271d: 98 2e 1d              ld b32 $r14 D[$r2+0x74]
00002720: 7e d9 2a 00           lcall 0x2ad9
00002724: b2 a0                 mov b32 $r0 $r10
00002726: b3 ad 00 95 01        bra b32 $r10 0x0 ne 0x28bb
0000272b: b5 2a 3f              st b32 D[$r2+0xfc] $r10
0000272e: b5 2a 3e              st b32 D[$r2+0xf8] $r10
00002731: 98 2b 1c              ld b32 $r11 D[$r2+0x70]
00002734: 98 2c 1d              ld b32 $r12 D[$r2+0x74]
00002737: b2 2a                 mov b32 $r10 $r2
00002739: 7e 42 19 00           lcall 0x1942
0000273d: b2 a0                 mov b32 $r0 $r10
0000273f: b3 ad 00 7c 01        bra b32 $r10 0x0 ne 0x28bb
00002744: b2 2a                 mov b32 $r10 $r2
00002746: 7e 31 21 00           lcall 0x2131
0000274a: b2 a0                 mov b32 $r0 $r10
0000274c: b3 ad 00 6f 01        bra b32 $r10 0x0 ne 0x28bb
00002751: b2 2a                 mov b32 $r10 $r2
00002753: 7e 05 22 00           lcall 0x2205
00002757: b2 a0                 mov b32 $r0 $r10
00002759: b3 ad 00 62 01        bra b32 $r10 0x0 ne 0x28bb
0000275e: 7e 59 1d 00           lcall 0x1d59
00002762: 89 00 48 00           mov $r9 0x4800
00002766: 20 9a                 st b8 D[$r9] $r10
00002768: b2 2a                 mov b32 $r10 $r2
0000276a: 7e 15 37 00           lcall 0x3715
0000276e: b2 a0                 mov b32 $r0 $r10
00002770: b3 a9 00 b8 00        bra b32 $r10 0x0 e 0x2828
00002775: 3e bb 28 00           lbra 0x28bb
00002779: 09 08               B mov $r9 0x8
0000277b: 81 00 04 00           mov $r1 0x400
0000277f: 98 1c 2a              ld b32 $r12 D[$r1+0xa8]
00002782: 98 1d 2b              ld b32 $r13 D[$r1+0xac]
00002785: 8a 30 03 00           mov $r10 0x330
00002789: b0 d1 01              st b32 D[$sp+0x4] $r13
0000278c: b0 c1 00              st b32 D[$sp] $r12
0000278f: b0 91 03              st b32 D[$sp+0xc] $r9
00002792: b0 91 02              st b32 D[$sp+0x8] $r9
00002795: 0b 06                 mov $r11 0x6
00002797: 0c 01                 mov $r12 0x1
00002799: 98 1d 1c              ld b32 $r13 D[$r1+0x70]
0000279c: 98 1e 1d              ld b32 $r14 D[$r1+0x74]
0000279f: 7e d9 2a 00           lcall 0x2ad9
000027a3: b2 a0                 mov b32 $r0 $r10
000027a5: b3 ad 00 16 01        bra b32 $r10 0x0 ne 0x28bb
000027aa: 8a 00 05 00           mov $r10 0x500
000027ae: b2 1b                 mov b32 $r11 $r1
000027b0: 0c 01                 mov $r12 0x1
000027b2: 7e 5d 3c 00           lcall 0x3c5d
000027b6: b2 a0                 mov b32 $r0 $r10
000027b8: b3 ad 00 03 01        bra b32 $r10 0x0 ne 0x28bb
000027bd: 98 1b 3b              ld b32 $r11 D[$r1+0xec]
000027c0: 8a d0 82 11           mov $r10 0x1182d0
000027c4: f1 b4 ff 0f           and $r11 0xfff
000027c8: 7e 01 11 00           lcall 0x1101
000027cc: 89 00 04 00         B mov $r9 0x400
000027d0: 98 9f 29              ld b32 $r15 D[$r9+0xa4]
000027d3: 98 99 28              ld b32 $r9 D[$r9+0xa0]
000027d6: fd 9f 05              or $r9 $r15
000027d9: f4 0b 1a              bra e 0x27f3
000027dc: 8a 1c 82 11           mov $r10 0x11821c
000027e0: 7e ed 11 00           lcall 0x11ed
000027e4: 89 00 00 02           mov $r9 0x20000
000027e8: ff a9 b5              or $r11 $r10 $r9
000027eb: 8a 1c 82 11           mov $r10 0x11821c
000027ef: 7e 01 11 00           lcall 0x1101
000027f3: 89 00 04 00         B mov $r9 0x400
000027f7: 98 9e 26              ld b32 $r14 D[$r9+0x98]
000027fa: 98 9f 27              ld b32 $r15 D[$r9+0x9c]
000027fd: b0 f1 01              st b32 D[$sp+0x4] $r15
00002800: b0 e1 00              st b32 D[$sp] $r14
00002803: 98 9d 1c              ld b32 $r13 D[$r9+0x70]
00002806: 98 9e 1d              ld b32 $r14 D[$r9+0x74]
00002809: 09 08                 mov $r9 0x8
0000280b: 8a 30 03 00           mov $r10 0x330
0000280f: b0 91 03              st b32 D[$sp+0xc] $r9
00002812: b0 91 02              st b32 D[$sp+0x8] $r9
00002815: 0b 06                 mov $r11 0x6
00002817: 0c 01                 mov $r12 0x1
00002819: 7e d9 2a 00           lcall 0x2ad9
0000281d: b2 a0                 mov b32 $r0 $r10
0000281f: b3 ad 00 9c 00        bra b32 $r10 0x0 ne 0x28bb
00002824: 33 54 00 2a           bra b8 $r5 0x0 ne 0x284e
00002828: df a0 a0 a0 a0      B mov $r15 0xa0a0a0a0
0000282d: 89 00 04 00           mov $r9 0x400
00002831: b5 9f 3f              st b32 D[$r9+0xfc] $r15
00002834: b5 9f 3e              st b32 D[$r9+0xf8] $r15
00002837: bd f4                 clear b32 $r15
00002839: b2 9a                 mov b32 $r10 $r9
0000283b: b5 9f 12              st b32 D[$r9+0x48] $r15
0000283e: 98 9b 1c              ld b32 $r11 D[$r9+0x70]
00002841: 98 9c 1d              ld b32 $r12 D[$r9+0x74]
00002844: 7e 42 19 00           lcall 0x1942
00002848: b2 a0                 mov b32 $r0 $r10
0000284a: b3 a4 00 71           bra b32 $r10 0x0 ne 0x28bb
0000284e: 8a 00 04 00         B mov $r10 0x400
00002852: 7e 05 39 00           lcall 0x3905
00002856: b2 a0                 mov b32 $r0 $r10
00002858: b3 a4 00 63           bra b32 $r10 0x0 ne 0x28bb
0000285c: 89 00 04 00           mov $r9 0x400
00002860: b0 a1 03              st b32 D[$sp+0xc] $r10
00002863: 98 9a 1c              ld b32 $r10 D[$r9+0x70]
00002866: 98 9b 1d              ld b32 $r11 D[$r9+0x74]
00002869: 49 00 f0              mov $r9 -0x1000
0000286c: b2 be                 mov b32 $r14 $r11
0000286e: b2 ad                 mov b32 $r13 $r10
00002870: b8 aa ff 10 00        add b32 $r10 $r10 0x10ff
00002875: 91 bb 00              adc b32 $r11 $r11 0x0
00002878: fd a9 04              and $r10 $r9
0000287b: 09 08                 mov $r9 0x8
0000287d: b0 b1 01              st b32 D[$sp+0x4] $r11
00002880: b0 a1 00              st b32 D[$sp] $r10
00002883: b0 91 02              st b32 D[$sp+0x8] $r9
00002886: 8a 30 03 00           mov $r10 0x330
0000288a: 0b 06                 mov $r11 0x6
0000288c: 0c 01                 mov $r12 0x1
0000288e: 7e d9 2a 00           lcall 0x2ad9
00002892: b2 a0                 mov b32 $r0 $r10
00002894: b3 a4 00 27           bra b32 $r10 0x0 ne 0x28bb
00002898: 7e bc 1b 00           lcall 0x1bbc
0000289c: b2 a0                 mov b32 $r0 $r10
0000289e: b3 a4 00 1d           bra b32 $r10 0x0 ne 0x28bb
000028a2: 7e ac 72 00           lcall 0x72ac
000028a6: 3e bb 28 00           lbra 0x28bb
000028aa: 40 9c 00            B mov $r0 0x9c
000028ad: 3e bb 28 00           lbra 0x28bb
000028b1: 40 89 00            B mov $r0 0x89
000028b4: 3e bb 28 00           lbra 0x28bb
000028b8: 40 8a 00            B mov $r0 0x8a
000028bb: fe 49 01            B mov $r9 $sp
000028be: 90 99 44              add b32 $r9 $r9 0x44
000028c1: bf 9f                 ld b32 $r15 D[$r9]
000028c3: 89 40 61 00           mov $r9 0x6140
000028c7: bf 99                 ld b32 $r9 D[$r9]
000028c9: b2 0a                 mov b32 $r10 $r0
000028cb: a6 f9                 cmp b32 $r15 $r9
000028cd: f4 0b 07              bra e 0x28d4
000028d0: 7e 1b 81 00           lcall 0x811b
000028d4: f4 30 10            B add $sp 0x10
000028d7: fb 65 1c              mpopaddret $r6 0x1c

000028da: f4 30 fc           C  add $sp -0x4
000028dd: 8f 40 61 00           mov $r15 0x6140
000028e1: f9 02                 mpush $r0
000028e3: bf ff                 ld b32 $r15 D[$r15]
000028e5: fe 49 01              mov $r9 $sp
000028e8: 90 99 04              add b32 $r9 $r9 0x4
000028eb: 8a 1c a8 1f           mov $r10 0x1fa81c
000028ef: a0 9f                 st b32 D[$r9] $r15
000028f1: 7e ed 11 00           lcall 0x11ed
000028f5: 95 a0 04              shr b32 $r0 $r10 0x4
000028f8: 8a 20 a8 1f           mov $r10 0x1fa820
000028fc: b6 04 0c              shl b32 $r0 0xc
000028ff: 7e ed 11 00           lcall 0x11ed
00002903: b6 a5 04              shr b32 $r10 0x4
00002906: b6 a4 0c              shl b32 $r10 0xc
00002909: a6 0a                 cmp b32 $r0 $r10
0000290b: f4 0d 25              bra be 0x2930
0000290e: 8a 14 a8 1f           mov $r10 0x1fa814
00002912: 7e ed 11 00           lcall 0x11ed
00002916: b2 a0                 mov b32 $r0 $r10
00002918: 8a 18 a8 1f           mov $r10 0x1fa818
0000291c: 7e ed 11 00           lcall 0x11ed
00002920: fd 0a 05              or $r0 $r10
00002923: c7 00 64              extr $r0 $r0 0x4:0x7
00002926: b3 04 00 0a           bra b32 $r0 0x0 ne 0x2930
0000292a: bd a4                 clear b32 $r10
0000292c: 3e 32 29 00           lbra 0x2932
00002930: 0a 05               B mov $r10 0x5
00002932: fe 49 01            B mov $r9 $sp
00002935: 90 99 04              add b32 $r9 $r9 0x4
00002938: bf 9f                 ld b32 $r15 D[$r9]
0000293a: 89 40 61 00           mov $r9 0x6140
0000293e: bf 99                 ld b32 $r9 D[$r9]
00002940: a6 f9                 cmp b32 $r15 $r9
00002942: f4 0b 07              bra e 0x2949
00002945: 7e 1b 81 00           lcall 0x811b
00002949: fb 05 04            B mpopaddret $r0 0x4

0000294c: f4 30 fc           C  add $sp -0x4
0000294f: 8f 40 61 00           mov $r15 0x6140
00002953: f9 32                 mpush $r3
00002955: bf ff                 ld b32 $r15 D[$r15]
00002957: fe 49 01              mov $r9 $sp
0000295a: 90 99 10              add b32 $r9 $r9 0x10
0000295d: b2 a2                 mov b32 $r2 $r10
0000295f: a0 9f                 st b32 D[$r9] $r15
00002961: b2 b3                 mov b32 $r3 $r11
00002963: 8a 1c 82 11           mov $r10 0x11821c
00002967: 7e ed 11 00           lcall 0x11ed
0000296b: 89 00 00 02           mov $r9 0x20000
0000296f: fd a9 04              and $r10 $r9
00002972: f4 0b 61              bra e 0x29d3
00002975: 8a 24 a8 1f           mov $r10 0x1fa824
00002979: 7e ed 11 00           lcall 0x11ed
0000297d: 95 a9 04              shr b32 $r9 $r10 0x4
00002980: 95 a1 18              shr b32 $r1 $r10 0x18
00002983: 94 90 0c              shl b32 $r0 $r9 0xc
00002986: 8a 28 a8 1f           mov $r10 0x1fa828
0000298a: 7e ed 11 00           lcall 0x11ed
0000298e: 8c 00 00 02           mov $r12 0x20000
00002992: 95 a9 04              shr b32 $r9 $r10 0x4
00002995: 95 af 18              shr b32 $r15 $r10 0x18
00002998: 94 9e 0c              shl b32 $r14 $r9 0xc
0000299b: bd d4                 clear b32 $r13
0000299d: bc ec e0              add b32 $r14 $r14 $r12
000029a0: bc fd f1              adc b32 $r15 $r15 $r13
000029a3: a6 1f                 cmp b32 $r1 $r15
000029a5: f4 0c 2e              bra a 0x29d3
000029a8: f4 1b 08              bra ne 0x29b0
000029ab: a6 0e                 cmp b32 $r0 $r14
000029ad: f4 0c 26              bra a 0x29d3
000029b0: bc e0 c2            B sub b32 $r12 $r14 $r0
000029b3: bc f1 d3              sbb b32 $r13 $r15 $r1
000029b6: 89 00 00 10           mov $r9 0x100000
000029ba: a6 c9                 cmp b32 $r12 $r9
000029bc: f4 1b 17              bra ne 0x29d3
000029bf: b3 d4 00 14           bra b32 $r13 0x0 ne 0x29d3
000029c3: b5 21 01              st b32 D[$r2+0x4] $r1
000029c6: a0 20                 st b32 D[$r2] $r0
000029c8: b5 3f 01              st b32 D[$r3+0x4] $r15
000029cb: a0 3e                 st b32 D[$r3] $r14
000029cd: bd a4                 clear b32 $r10
000029cf: 3e d6 29 00           lbra 0x29d6
000029d3: 4a 91 00            B mov $r10 0x91
000029d6: fe 49 01            B mov $r9 $sp
000029d9: 90 99 10              add b32 $r9 $r9 0x10
000029dc: bf 9f                 ld b32 $r15 D[$r9]
000029de: 89 40 61 00           mov $r9 0x6140
000029e2: bf 99                 ld b32 $r9 D[$r9]
000029e4: a6 f9                 cmp b32 $r15 $r9
000029e6: f4 0b 07              bra e 0x29ed
000029e9: 7e 1b 81 00           lcall 0x811b
000029ed: fb 35 04            B mpopaddret $r3 0x4

000029f0: f4 30 fc           C  add $sp -0x4
000029f3: 8f 40 61 00           mov $r15 0x6140
000029f7: f9 52                 mpush $r5
000029f9: bf ff                 ld b32 $r15 D[$r15]
000029fb: fe 49 01              mov $r9 $sp
000029fe: 90 99 18              add b32 $r9 $r9 0x18
00002a01: b2 b5                 mov b32 $r5 $r11
00002a03: b2 c2                 mov b32 $r2 $r12
00002a05: b2 d3                 mov b32 $r3 $r13
00002a07: a0 9f                 st b32 D[$r9] $r15
00002a09: b2 a4                 mov b32 $r4 $r10
00002a0b: 8a 28 a8 1f           mov $r10 0x1fa828
00002a0f: 7e ed 11 00           lcall 0x11ed
00002a13: b2 a0                 mov b32 $r0 $r10
00002a15: 8a 24 a8 1f           mov $r10 0x1fa824
00002a19: 7e ed 11 00           lcall 0x11ed
00002a1d: b2 a1                 mov b32 $r1 $r10
00002a1f: 0a 05                 mov $r10 0x5
00002a21: a6 10                 cmp b32 $r1 $r0
00002a23: f4 08 4d              bra b 0x2a70
00002a26: f0 04 0f              and $r0 0xf
00002a29: 8a 28 a8 1f           mov $r10 0x1fa828
00002a2d: b2 0b                 mov b32 $r11 $r0
00002a2f: 7e 01 11 00           lcall 0x1101
00002a33: c4 1f 0f              and $r15 $r1 0xf
00002a36: 94 59 14              shl b32 $r9 $r5 0x14
00002a39: 8a 24 a8 1f           mov $r10 0x1fa824
00002a3d: 95 4b 0c              shr b32 $r11 $r4 0xc
00002a40: ff 9b b5              or $r11 $r9 $r11
00002a43: b6 b4 04              shl b32 $r11 0x4
00002a46: fd bf 05              or $r11 $r15
00002a49: 7e 01 11 00           lcall 0x1101
00002a4d: 7e 75 86 00           lcall 0x8675
00002a51: 92 2e 01              sub b32 $r14 $r2 0x1
00002a54: 93 3f 00              sbb b32 $r15 $r3 0x0
00002a57: 94 f9 14              shl b32 $r9 $r15 0x14
00002a5a: 95 eb 0c              shr b32 $r11 $r14 0xc
00002a5d: 8a 28 a8 1f           mov $r10 0x1fa828
00002a61: ff 9b b5              or $r11 $r9 $r11
00002a64: b6 b4 04              shl b32 $r11 0x4
00002a67: fd b0 05              or $r11 $r0
00002a6a: 7e 01 11 00           lcall 0x1101
00002a6e: bd a4                 clear b32 $r10
00002a70: fe 49 01            B mov $r9 $sp
00002a73: 90 99 18              add b32 $r9 $r9 0x18
00002a76: bf 9f                 ld b32 $r15 D[$r9]
00002a78: 89 40 61 00           mov $r9 0x6140
00002a7c: bf 99                 ld b32 $r9 D[$r9]
00002a7e: a6 f9                 cmp b32 $r15 $r9
00002a80: f4 0b 07              bra e 0x2a87
00002a83: 7e 1b 81 00           lcall 0x811b
00002a87: fb 55 04            B mpopaddret $r5 0x4

00002a8a: f4 30 fc           C  add $sp -0x4
00002a8d: f9 32                 mpush $r3
00002a8f: 83 40 61 00           mov $r3 0x6140
00002a93: bf 39                 ld b32 $r9 D[$r3]
00002a95: b2 b1                 mov b32 $r1 $r11
00002a97: b2 a0                 mov b32 $r0 $r10
00002a99: fe 42 01              mov $r2 $sp
00002a9c: 90 22 10              add b32 $r2 $r2 0x10
00002a9f: a0 29                 st b32 D[$r2] $r9
00002aa1: 7e 75 86 00           lcall 0x8675
00002aa5: 8a 24 a8 1f           mov $r10 0x1fa824
00002aa9: 7e ed 11 00           lcall 0x11ed
00002aad: b6 14 14              shl b32 $r1 0x14
00002ab0: c4 ab 0f              and $r11 $r10 0xf
00002ab3: b6 05 0c              shr b32 $r0 0xc
00002ab6: 8a 24 a8 1f           mov $r10 0x1fa824
00002aba: ff 10 05              or $r0 $r1 $r0
00002abd: b6 04 04              shl b32 $r0 0x4
00002ac0: ff 0b b5              or $r11 $r0 $r11
00002ac3: 7e 01 11 00           lcall 0x1101
00002ac7: bf 2f                 ld b32 $r15 D[$r2]
00002ac9: bf 39                 ld b32 $r9 D[$r3]
00002acb: bd a4                 clear b32 $r10
00002acd: a6 f9                 cmp b32 $r15 $r9
00002acf: f4 0b 07              bra e 0x2ad6
00002ad2: 7e 1b 81 00           lcall 0x811b
00002ad6: fb 35 04            B mpopaddret $r3 0x4

00002ad9: f4 30 fc           C  add $sp -0x4
00002adc: 89 40 61 00           mov $r9 0x6140
00002ae0: f9 42                 mpush $r4
00002ae2: bf 99                 ld b32 $r9 D[$r9]
00002ae4: fe 4f 01              mov $r15 $sp
00002ae7: 90 ff 14              add b32 $r15 $r15 0x14
00002aea: b2 a2                 mov b32 $r2 $r10
00002aec: a0 f9                 st b32 D[$r15] $r9
00002aee: 98 a9 05              ld b32 $r9 D[$r10+0x14]
00002af1: b4 30 09              ld b32 $r3 D[$sp+0x24]
00002af4: b2 da                 mov b32 $r10 $r13
00002af6: b4 40 0a              ld b32 $r4 D[$sp+0x28]
00002af9: b2 ed                 mov b32 $r13 $r14
00002afb: b4 e0 07              ld b32 $r14 D[$sp+0x1c]
00002afe: b4 f0 08              ld b32 $r15 D[$sp+0x20]
00002b01: a6 b9                 cmp b32 $r11 $r9
00002b03: f4 18 2d              bra ae 0x2b30
00002b06: 33 c0 00 43           bra b8 $r12 0x0 e 0x2b49
00002b0a: ff ea 95              or $r9 $r14 $r10
00002b0d: f1 94 ff 0f           and $r9 0xfff
00002b11: f4 1b 1f              bra ne 0x2b30
00002b14: b6 d4 14              shl b32 $r13 0x14
00002b17: 95 a9 0c              shr b32 $r9 $r10 0xc
00002b1a: 92 ee 01              sub b32 $r14 $r14 0x1
00002b1d: 93 ff 00              sbb b32 $r15 $r15 0x0
00002b20: ff d9 c5              or $r12 $r13 $r9
00002b23: 95 ed 0c              shr b32 $r13 $r14 0xc
00002b26: 94 f9 14              shl b32 $r9 $r15 0x14
00002b29: ff 9d 15              or $r1 $r9 $r13
00002b2c: 3e 4d 2b 00           lbra 0x2b4d
00002b30: 0a 01               B mov $r10 0x1
00002b32: fe 49 01            B mov $r9 $sp
00002b35: 90 99 14              add b32 $r9 $r9 0x14
00002b38: bf 9f                 ld b32 $r15 D[$r9]
00002b3a: 89 40 61 00           mov $r9 0x6140
00002b3e: bf 99                 ld b32 $r9 D[$r9]
00002b40: a6 f9                 cmp b32 $r15 $r9
00002b42: f4 0b 41              bra e 0x2b83
00002b45: 3e 7f 2b 00           lbra 0x2b7f
00002b49: 0c ff               B mov $r12 -0x1
00002b4b: bd 14                 clear b32 $r1
00002b4d: 98 2a 04            B ld b32 $r10 D[$r2+0x10]
00002b50: 94 c9 04              shl b32 $r9 $r12 0x4
00002b53: 94 b0 03              shl b32 $r0 $r11 0x3
00002b56: c4 3b 0f              and $r11 $r3 0xf
00002b59: bc 0a a0              add b32 $r10 $r0 $r10
00002b5c: ff 9b b5              or $r11 $r9 $r11
00002b5f: 7e 01 11 00           lcall 0x1101
00002b63: 98 2a 04              ld b32 $r10 D[$r2+0x10]
00002b66: 94 19 04              shl b32 $r9 $r1 0x4
00002b69: c4 4b 0f              and $r11 $r4 0xf
00002b6c: ff 9b b5              or $r11 $r9 $r11
00002b6f: 90 aa 04              add b32 $r10 $r10 0x4
00002b72: bc a0 a0              add b32 $r10 $r10 $r0
00002b75: 7e 01 11 00           lcall 0x1101
00002b79: bd a4                 clear b32 $r10
00002b7b: 3e 32 2b 00           lbra 0x2b32
00002b7f: 7e 1b 81 00         B lcall 0x811b
00002b83: fb 45 04            B mpopaddret $r4 0x4

00002b86: 8f 40 61 00        C  mov $r15 0x6140
00002b8a: bf ff                 ld b32 $r15 D[$r15]
00002b8c: f4 30 fc              add $sp -0x4
00002b8f: fe 49 01              mov $r9 $sp
00002b92: 0e 1c                 mov $r14 0x1c
00002b94: a0 9f                 st b32 D[$r9] $r15
00002b96: b3 b9 00 f0 01        bra b32 $r11 0x0 e 0x2d86
00002b9b: 58 b9 01              ld b16 $r9 D[$r11+0x2]
00002b9e: 0e 1d                 mov $r14 0x1d
00002ba0: 73 9d 02 e6 01        bra b16 $r9 0x2 ne 0x2d86
00002ba5: 0e 1c                 mov $r14 0x1c
00002ba7: b3 c9 00 df 01        bra b32 $r12 0x0 e 0x2d86
00002bac: b3 a9 0d 19 01        bra b32 $r10 0xd e 0x2cc5
00002bb1: b0 a6 0d              cmp b32 $r10 0xd
00002bb4: f4 0c 49              bra a 0x2bfd
00002bb7: b3 a9 08 c7 00        bra b32 $r10 0x8 e 0x2c7e
00002bbc: b0 a6 08              cmp b32 $r10 0x8
00002bbf: f4 0c 24              bra a 0x2be3
00002bc2: b3 a9 04 87 00        bra b32 $r10 0x4 e 0x2c49
00002bc7: b0 a6 04              cmp b32 $r10 0x4
00002bca: f4 0c 0c              bra a 0x2bd6
00002bcd: b3 ad 03 cf 01        bra b32 $r10 0x3 ne 0x2d9c
00002bd2: 3e 2d 2d 00           lbra 0x2d2d
00002bd6: b3 a0 06 7c         B bra b32 $r10 0x6 e 0x2c52
00002bda: b3 ad 07 c2 01        bra b32 $r10 0x7 ne 0x2d9c
00002bdf: 3e 68 2c 00           lbra 0x2c68
00002be3: b3 a9 0a c7 00      B bra b32 $r10 0xa e 0x2caa
00002be8: b0 a6 0a              cmp b32 $r10 0xa
00002beb: f5 08 a7 00           bra b 0x2c92
00002bef: b3 a9 0b c4 00        bra b32 $r10 0xb e 0x2cb3
00002bf4: b3 ad 0c a8 01        bra b32 $r10 0xc ne 0x2d9c
00002bf9: 3e bc 2c 00           lbra 0x2cbc
00002bfd: b3 a9 12 30 01      B bra b32 $r10 0x12 e 0x2d2d
00002c02: b0 a6 12              cmp b32 $r10 0x12
00002c05: f4 0c 1d              bra a 0x2c22
00002c08: b3 a9 0f d8 00        bra b32 $r10 0xf e 0x2ce0
00002c0d: b0 a6 0f              cmp b32 $r10 0xf
00002c10: f5 08 c7 00           bra b 0x2cd7
00002c14: b3 a9 10 07 01        bra b32 $r10 0x10 e 0x2d1b
00002c19: b3 ad 11 83 01        bra b32 $r10 0x11 ne 0x2d9c
00002c1e: 3e 6b 2d 00           lbra 0x2d6b
00002c22: b3 a9 15 26 01      B bra b32 $r10 0x15 e 0x2d48
00002c27: b0 a6 15              cmp b32 $r10 0x15
00002c2a: f4 0c 11              bra a 0x2c3b
00002c2d: b3 a9 13 09 01        bra b32 $r10 0x13 e 0x2d36
00002c32: b3 ad 14 6a 01        bra b32 $r10 0x14 ne 0x2d9c
00002c37: 3e 3f 2d 00           lbra 0x2d3f
00002c3b: b3 a9 16 16 01      B bra b32 $r10 0x16 e 0x2d51
00002c40: b3 ad 17 5c 01        bra b32 $r10 0x17 ne 0x2d9c
00002c45: 3e 5e 2d 00           lbra 0x2d5e
00002c49: 98 bb 02            B ld b32 $r11 D[$r11+0x8]
00002c4c: a0 cb                 st b32 D[$r12] $r11
00002c4e: 3e 84 2d 00           lbra 0x2d84
00002c52: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
00002c55: b1 96 00 02           cmp b32 $r9 0x200
00002c59: f5 0c 43 01           bra a 0x2d9c
00002c5d: b2 ca                 mov b32 $r10 $r12
00002c5f: b8 bb 14 04 00        add b32 $r11 $r11 0x414
00002c64: 3e a4 2c 00           lbra 0x2ca4
00002c68: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
00002c6b: b1 96 00 02           cmp b32 $r9 0x200
00002c6f: f5 0c 2d 01           bra a 0x2d9c
00002c73: b2 ca                 mov b32 $r10 $r12
00002c75: b8 bb 14 06 00        add b32 $r11 $r11 0x614
00002c7a: 3e a4 2c 00           lbra 0x2ca4
00002c7e: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
00002c81: b1 96 00 02           cmp b32 $r9 0x200
00002c85: f5 0c 17 01           bra a 0x2d9c
00002c89: b2 ca                 mov b32 $r10 $r12
00002c8b: 90 bb 14              add b32 $r11 $r11 0x14
00002c8e: 3e a4 2c 00           lbra 0x2ca4
00002c92: 98 b9 04            B ld b32 $r9 D[$r11+0x10]
00002c95: b1 96 00 02           cmp b32 $r9 0x200
00002c99: f5 0c 03 01           bra a 0x2d9c
00002c9d: b2 ca                 mov b32 $r10 $r12
00002c9f: b8 bb 14 02 00        add b32 $r11 $r11 0x214
00002ca4: b2 9c               B mov b32 $r12 $r9
00002ca6: 3e 80 2d 00           lbra 0x2d80
00002caa: b8 b9 18 08 00      B add b32 $r9 $r11 0x818
00002caf: 3e ca 2c 00           lbra 0x2cca
00002cb3: b8 b9 1a 08 00      B add b32 $r9 $r11 0x81a
00002cb8: 3e ca 2c 00           lbra 0x2cca
00002cbc: b8 b9 14 08 00      B add b32 $r9 $r11 0x814
00002cc1: 3e ca 2c 00           lbra 0x2cca
00002cc5: b8 b9 16 08 00      B add b32 $r9 $r11 0x816
00002cca: 7f 99               B ld b16 $r9 D[$r9]
00002ccc: bd e4                 clear b32 $r14
00002cce: f0 93 00              sethi $r9 0x0
00002cd1: a0 c9                 st b32 D[$r12] $r9
00002cd3: 3e 86 2d 00           lbra 0x2d86
00002cd7: b8 b9 1c 08 00      B add b32 $r9 $r11 0x81c
00002cdc: 3e 56 2d 00           lbra 0x2d56
00002ce0: b8 be 20 08 00      B add b32 $r14 $r11 0x820
00002ce5: b8 b9 78 08 00        add b32 $r9 $r11 0x878
00002cea: bd d4                 clear b32 $r13
00002cec: bf 9b                 ld b32 $r11 D[$r9]
00002cee: 0a ff                 mov $r10 -0x1
00002cf0: 3e 12 2d 00           lbra 0x2d12
00002cf4: bf e9               B ld b32 $r9 D[$r14]
00002cf6: 98 ef 01              ld b32 $r15 D[$r14+0x4]
00002cf9: bc c9 98              ld b32 $r9 D[$r12+$r9*0x4]
00002cfc: a6 9f                 cmp b32 $r9 $r15
00002cfe: f4 18 0e              bra ae 0x2d0c
00002d01: a6 9a                 cmp b32 $r9 $r10
00002d03: f4 0b 09              bra e 0x2d0c
00002d06: 0e 17                 mov $r14 0x17
00002d08: 3e 86 2d 00           lbra 0x2d86
00002d0c: 90 dd 01            B add b32 $r13 $r13 0x1
00002d0f: 90 ee 08              add b32 $r14 $r14 0x8
00002d12: a6 db               B cmp b32 $r13 $r11
00002d14: f4 08 e0              bra b 0x2cf4
00002d17: 3e 84 2d 00           lbra 0x2d84
00002d1b: b8 b9 78 08 00      B add b32 $r9 $r11 0x878
00002d20: bf 99                 ld b32 $r9 D[$r9]
00002d22: b3 90 00 36           bra b32 $r9 0x0 e 0x2d58
00002d26: b6 94 03              shl b32 $r9 0x3
00002d29: 3e 58 2d 00           lbra 0x2d58
00002d2d: b8 b9 80 08 00      B add b32 $r9 $r11 0x880
00002d32: 3e 56 2d 00           lbra 0x2d56
00002d36: b8 b9 84 08 00      B add b32 $r9 $r11 0x884
00002d3b: 3e 56 2d 00           lbra 0x2d56
00002d3f: b8 b9 88 08 00      B add b32 $r9 $r11 0x888
00002d44: 3e 56 2d 00           lbra 0x2d56
00002d48: b8 b9 8c 08 00      B add b32 $r9 $r11 0x88c
00002d4d: 3e 56 2d 00           lbra 0x2d56
00002d51: b8 b9 90 08 00      B add b32 $r9 $r11 0x890
00002d56: bf 99               B ld b32 $r9 D[$r9]
00002d58: a0 c9               B st b32 D[$r12] $r9
00002d5a: 3e 84 2d 00           lbra 0x2d84
00002d5e: b2 ca               B mov b32 $r10 $r12
00002d60: b8 bb 94 08 00        add b32 $r11 $r11 0x894
00002d65: 0c 10                 mov $r12 0x10
00002d67: 3e 80 2d 00           lbra 0x2d80
00002d6b: b8 b9 78 08 00      B add b32 $r9 $r11 0x878
00002d70: bf 99                 ld b32 $r9 D[$r9]
00002d72: b3 90 00 12           bra b32 $r9 0x0 e 0x2d84
00002d76: b2 ca                 mov b32 $r10 $r12
00002d78: b8 bb 20 08 00        add b32 $r11 $r11 0x820
00002d7d: 94 9c 03              shl b32 $r12 $r9 0x3
00002d80: 7e 0c 0f 00         B lcall 0xf0c
00002d84: bd e4               B clear b32 $r14
00002d86: fe 49 01            B mov $r9 $sp
00002d89: bf 9f                 ld b32 $r15 D[$r9]
00002d8b: 89 40 61 00           mov $r9 0x6140
00002d8f: bf 99                 ld b32 $r9 D[$r9]
00002d91: b2 ea                 mov b32 $r10 $r14
00002d93: a6 f9                 cmp b32 $r15 $r9
00002d95: f4 0b 11              bra e 0x2da6
00002d98: 3e a2 2d 00           lbra 0x2da2
00002d9c: 0e 1d               B mov $r14 0x1d
00002d9e: 3e 86 2d 00           lbra 0x2d86
00002da2: 7e 1b 81 00         B lcall 0x811b
00002da6: f4 30 04            B add $sp 0x4
00002da9: f8 00                 ret

00002dab: f4 30 f8           C  add $sp -0x8
00002dae: 8f 40 61 00           mov $r15 0x6140
00002db2: f9 22                 mpush $r2
00002db4: bf ff                 ld b32 $r15 D[$r15]
00002db6: fe 49 01              mov $r9 $sp
00002db9: 90 99 10              add b32 $r9 $r9 0x10
00002dbc: c7 a0 a6              extr $r0 $r10 0x6:0xb
00002dbf: a0 9f                 st b32 D[$r9] $r15
00002dc1: c4 a2 3f              and $r2 $r10 0x3f
00002dc4: 92 09 01              sub b32 $r9 $r0 0x1
00002dc7: 0f 01                 mov $r15 0x1
00002dc9: a6 9f                 cmp b32 $r9 $r15
00002dcb: f4 0c 05              bra a 0x2dd0
00002dce: 0f 02                 mov $r15 0x2
00002dd0: a6 2f               B cmp b32 $r2 $r15
00002dd2: f4 08 5a              bra b 0x2e2c
00002dd5: fe 41 01              mov $r1 $sp
00002dd8: cc 0a 05              div $r10 $r0 0x5
00002ddb: 90 11 0c              add b32 $r1 $r1 0xc
00002dde: b3 a4 00 12           bra b32 $r10 0x0 ne 0x2df0
00002de2: 8a c8 82 11           mov $r10 0x1182c8
00002de6: 7e ed 11 00           lcall 0x11ed
00002dea: a0 1a                 st b32 D[$r1] $r10
00002dec: 3e fd 2d 00           lbra 0x2dfd
00002df0: 92 aa 01            B sub b32 $r10 $r10 0x1
00002df3: b2 1b                 mov b32 $r11 $r1
00002df5: 7e 2b 73 00           lcall 0x732b
00002df9: b3 a4 00 39           bra b32 $r10 0x0 ne 0x2e32
00002dfd: fe 49 01            B mov $r9 $sp
00002e00: 90 99 0c              add b32 $r9 $r9 0xc
00002e03: bf 9a                 ld b32 $r10 D[$r9]
00002e05: b0 a6 00              cmp b32 $r10 0x0
00002e08: f4 1e 2a              bra l 0x2e32
00002e0b: cd 0f 05              mod $r15 $r0 0x5
00002e0e: bc ff 90              add b32 $r9 $r15 $r15
00002e11: bc 9f 90              add b32 $r9 $r9 $r15
00002e14: bc 99 90              add b32 $r9 $r9 $r9
00002e17: bc a9 95              shr b32 $r9 $r10 $r9
00002e1a: f0 94 3f              and $r9 0x3f
00002e1d: b3 90 3f 15           bra b32 $r9 0x3f e 0x2e32
00002e21: a6 29                 cmp b32 $r2 $r9
00002e23: f4 08 09              bra b 0x2e2c
00002e26: bd a4                 clear b32 $r10
00002e28: 3e 34 2e 00           lbra 0x2e34
00002e2c: 0a 23               B mov $r10 0x23
00002e2e: 3e 34 2e 00           lbra 0x2e34
00002e32: 0a 17               B mov $r10 0x17
00002e34: fe 49 01            B mov $r9 $sp
00002e37: 90 99 10              add b32 $r9 $r9 0x10
00002e3a: bf 9f                 ld b32 $r15 D[$r9]
00002e3c: 89 40 61 00           mov $r9 0x6140
00002e40: bf 99                 ld b32 $r9 D[$r9]
00002e42: a6 f9                 cmp b32 $r15 $r9
00002e44: f4 0b 07              bra e 0x2e4b
00002e47: 7e 1b 81 00           lcall 0x811b
00002e4b: fb 25 08            B mpopaddret $r2 0x8

00002e4e: f4 30 80           C  add $sp -0x80
00002e51: 8f 40 61 00           mov $r15 0x6140
00002e55: f9 82                 mpush $r8
00002e57: bf ff                 ld b32 $r15 D[$r15]
00002e59: f4 30 f8              add $sp -0x8
00002e5c: fe 49 01              mov $r9 $sp
00002e5f: 90 99 a8              add b32 $r9 $r9 0xa8
00002e62: a0 9f                 st b32 D[$r9] $r15
00002e64: 89 30 03 00           mov $r9 0x330
00002e68: 18 99 04              ld b8 $r9 D[$r9+0x4]
00002e6b: b0 a1 0f              st b32 D[$sp+0x3c] $r10
00002e6e: b0 b1 0e              st b32 D[$sp+0x38] $r11
00002e71: b0 d1 0d              st b32 D[$sp+0x34] $r13
00002e74: b0 c1 0c              st b32 D[$sp+0x30] $r12
00002e77: b0 e1 0b              st b32 D[$sp+0x2c] $r14
00002e7a: b4 30 2c              ld b32 $r3 D[$sp+0xb0]
00002e7d: b4 50 2d              ld b32 $r5 D[$sp+0xb4]
00002e80: 01 01                 mov $r1 0x1
00002e82: 33 99 00 4f 08        bra b8 $r9 0x0 e 0x36d1
00002e87: fe 47 01              mov $r7 $sp
00002e8a: 0a 0a                 mov $r10 0xa
00002e8c: 90 77 7c              add b32 $r7 $r7 0x7c
00002e8f: b2 5b                 mov b32 $r11 $r5
00002e91: b2 7c                 mov b32 $r12 $r7
00002e93: 7e 86 2b 00           lcall 0x2b86
00002e97: b2 a1                 mov b32 $r1 $r10
00002e99: b3 ad 00 38 08        bra b32 $r10 0x0 ne 0x36d1
00002e9e: fe 42 01              mov $r2 $sp
00002ea1: 0a 0b                 mov $r10 0xb
00002ea3: 90 22 78              add b32 $r2 $r2 0x78
00002ea6: b2 5b                 mov b32 $r11 $r5
00002ea8: b2 2c                 mov b32 $r12 $r2
00002eaa: 7e 86 2b 00           lcall 0x2b86
00002eae: b2 a1                 mov b32 $r1 $r10
00002eb0: b3 ad 00 21 08        bra b32 $r10 0x0 ne 0x36d1
00002eb5: fe 46 01              mov $r6 $sp
00002eb8: 0a 0c                 mov $r10 0xc
00002eba: 90 66 74              add b32 $r6 $r6 0x74
00002ebd: b2 5b                 mov b32 $r11 $r5
00002ebf: b2 6c                 mov b32 $r12 $r6
00002ec1: 7e 86 2b 00           lcall 0x2b86
00002ec5: b2 a1                 mov b32 $r1 $r10
00002ec7: b3 ad 00 0a 08        bra b32 $r10 0x0 ne 0x36d1
00002ecc: fe 44 01              mov $r4 $sp
00002ecf: 0a 0d                 mov $r10 0xd
00002ed1: 90 44 70              add b32 $r4 $r4 0x70
00002ed4: b2 5b                 mov b32 $r11 $r5
00002ed6: b2 4c                 mov b32 $r12 $r4
00002ed8: 7e 86 2b 00           lcall 0x2b86
00002edc: b2 a1                 mov b32 $r1 $r10
00002ede: b3 ad 00 f3 07        bra b32 $r10 0x0 ne 0x36d1
00002ee3: fe 40 01              mov $r0 $sp
00002ee6: 0a 0e                 mov $r10 0xe
00002ee8: 90 00 6c              add b32 $r0 $r0 0x6c
00002eeb: b2 5b                 mov b32 $r11 $r5
00002eed: b2 0c                 mov b32 $r12 $r0
00002eef: 7e 86 2b 00           lcall 0x2b86
00002ef3: b2 a1                 mov b32 $r1 $r10
00002ef5: b3 ad 00 dc 07        bra b32 $r10 0x0 ne 0x36d1
00002efa: bf 79                 ld b32 $r9 D[$r7]
00002efc: bf 22                 ld b32 $r2 D[$r2]
00002efe: bf 6c                 ld b32 $r12 D[$r6]
00002f00: bf 4f                 ld b32 $r15 D[$r4]
00002f02: bf 0e                 ld b32 $r14 D[$r0]
00002f04: b3 9d 01 cb 07        bra b32 $r9 0x1 ne 0x36cf
00002f09: b3 cd 01 c6 07        bra b32 $r12 0x1 ne 0x36cf
00002f0e: b3 fd 01 c1 07        bra b32 $r15 0x1 ne 0x36cf
00002f13: b3 ed 01 bc 07        bra b32 $r14 0x1 ne 0x36cf
00002f18: b3 2d 01 b7 07        bra b32 $r2 0x1 ne 0x36cf
00002f1d: fe 41 01              mov $r1 $sp
00002f20: 0a 02                 mov $r10 0x2
00002f22: 90 11 64              add b32 $r1 $r1 0x64
00002f25: b2 1b                 mov b32 $r11 $r1
00002f27: 7e 6d 58 00           lcall 0x586d
00002f2b: b2 a0                 mov b32 $r0 $r10
00002f2d: b3 ad 00 bd 07        bra b32 $r10 0x0 ne 0x36ea
00002f32: bf 1f                 ld b32 $r15 D[$r1]
00002f34: ff 3f ec              div $r14 $r3 $r15
00002f37: b3 e0 00 5c           bra b32 $r14 0x0 e 0x2f93
00002f3b: ff 3f 9d              mod $r9 $r3 $r15
00002f3e: b3 99 00 b2 07        bra b32 $r9 0x0 e 0x36f0
00002f43: b4 90 0f              ld b32 $r9 D[$sp+0x3c]
00002f46: ff ef a0              mulu $r10 $r14 $r15
00002f49: 95 e0 10              shr b32 $r0 $r14 0x10
00002f4c: bd b4                 clear b32 $r11
00002f4e: a0 19                 st b32 D[$r1] $r9
00002f50: ff 0f 10              mulu $r1 $r0 $r15
00002f53: 95 f9 10              shr b32 $r9 $r15 0x10
00002f56: 95 1f 10              shr b32 $r15 $r1 0x10
00002f59: fd 09 00              mulu $r0 $r9
00002f5c: ff e9 90              mulu $r9 $r14 $r9
00002f5f: 94 1e 10              shl b32 $r14 $r1 0x10
00002f62: 95 9d 10              shr b32 $r13 $r9 0x10
00002f65: 94 9c 10              shl b32 $r12 $r9 0x10
00002f68: bc ca c0              add b32 $r12 $r12 $r10
00002f6b: bc db d1              adc b32 $r13 $r13 $r11
00002f6e: bc ce c0              add b32 $r12 $r12 $r14
00002f71: bc df d1              adc b32 $r13 $r13 $r15
00002f74: b2 0f                 mov b32 $r15 $r0
00002f76: bd e4                 clear b32 $r14
00002f78: bc ce a0              add b32 $r10 $r12 $r14
00002f7b: bc df b1              adc b32 $r11 $r13 $r15
00002f7e: b0 b1 11              st b32 D[$sp+0x44] $r11
00002f81: b0 a1 10              st b32 D[$sp+0x40] $r10
00002f84: b4 40 10              ld b32 $r4 D[$sp+0x40]
00002f87: 01 1c                 mov $r1 0x1c
00002f89: a6 43                 cmp b32 $r4 $r3
00002f8b: f5 18 46 07           bra ae 0x36d1
00002f8f: 3e 99 2f 00           lbra 0x2f99
00002f93: 00 5d               B mov $r0 0x5d
00002f95: 3e ea 36 00           lbra 0x36ea
00002f99: fe 40 01            B mov $r0 $sp
00002f9c: 0a 10                 mov $r10 0x10
00002f9e: 90 00 60              add b32 $r0 $r0 0x60
00002fa1: b2 5b                 mov b32 $r11 $r5
00002fa3: b2 0c                 mov b32 $r12 $r0
00002fa5: 7e 86 2b 00           lcall 0x2b86
00002fa9: b2 a1                 mov b32 $r1 $r10
00002fab: b3 ad 00 5f 03        bra b32 $r10 0x0 ne 0x330a
00002fb0: bf 09                 ld b32 $r9 D[$r0]
00002fb2: bc 34 82              sub b32 $r8 $r3 $r4
00002fb5: 01 0b                 mov $r1 0xb
00002fb7: 90 90 0c              add b32 $r0 $r9 0xc
00002fba: bc 08 90              add b32 $r9 $r0 $r8
00002fbd: b1 96 00 01           cmp b32 $r9 0x100
00002fc1: f5 0c 10 07           bra a 0x36d1
00002fc5: 8a 30 03 00           mov $r10 0x330
00002fc9: db 14 84 d7 17        mov $r11 0x17d78414
00002fce: 7e 65 62 00           lcall 0x6265
00002fd2: b2 a1                 mov b32 $r1 $r10
00002fd4: b3 ad 00 36 03        bra b32 $r10 0x0 ne 0x330a
00002fd9: 8a 30 03 00           mov $r10 0x330
00002fdd: 0b 03                 mov $r11 0x3
00002fdf: 7e b7 60 00           lcall 0x60b7
00002fe3: b2 a1                 mov b32 $r1 $r10
00002fe5: b3 ad 00 25 03        bra b32 $r10 0x0 ne 0x330a
00002fea: bc 03 90              add b32 $r9 $r0 $r3
00002fed: fe 4f 01              mov $r15 $sp
00002ff0: 90 ff 4c              add b32 $r15 $r15 0x4c
00002ff3: b5 f9 01              st b32 D[$r15+0x4] $r9
00002ff6: 09 02                 mov $r9 0x2
00002ff8: b2 fb                 mov b32 $r11 $r15
00002ffa: a0 f9                 st b32 D[$r15] $r9
00002ffc: 8a 30 03 00           mov $r10 0x330
00003000: 7e 5e 61 00           lcall 0x615e
00003004: b2 a1                 mov b32 $r1 $r10
00003006: b3 ad 00 97 01        bra b32 $r10 0x0 ne 0x319d
0000300b: 09 01                 mov $r9 0x1
0000300d: fe 4f 01              mov $r15 $sp
00003010: 90 ff 80              add b32 $r15 $r15 0x80
00003013: 35 f9 01              st b8 D[$r15+0x1] $r9
00003016: b5 f9 01              st b32 D[$r15+0x4] $r9
00003019: 09 02                 mov $r9 0x2
0000301b: 20 f9                 st b8 D[$r15] $r9
0000301d: b4 b0 0b              ld b32 $r11 D[$sp+0x2c]
00003020: b2 f3                 mov b32 $r3 $r15
00003022: b4 c0 0c              ld b32 $r12 D[$sp+0x30]
00003025: b4 d0 0d              ld b32 $r13 D[$sp+0x34]
00003028: bd 24                 clear b32 $r2
0000302a: 92 be 00              sub b32 $r14 $r11 0x0
0000302d: bd f4                 clear b32 $r15
0000302f: bc ec 60              add b32 $r6 $r14 $r12
00003032: bc fd 71              adc b32 $r7 $r15 $r13
00003035: 3e 7b 30 00           lbra 0x307b
00003039: b2 40               B mov b32 $r0 $r4
0000303b: dd 00 00 f0 00        mov $r13 0xf00000
00003040: a6 4d                 cmp b32 $r4 $r13
00003042: f4 0d 05              bra be 0x3047
00003045: b2 d0                 mov b32 $r0 $r13
00003047: 92 2e 00            B sub b32 $r14 $r2 0x0
0000304a: bd f4                 clear b32 $r15
0000304c: bc 6e e0              add b32 $r14 $r6 $r14
0000304f: bc 7f f1              adc b32 $r15 $r7 $r15
00003052: b5 30 02              st b32 D[$r3+0x8] $r0
00003055: b5 3f 04              st b32 D[$r3+0x10] $r15
00003058: b5 3e 03              st b32 D[$r3+0xc] $r14
0000305b: 8a 30 03 00           mov $r10 0x330
0000305f: fe 4b 01              mov $r11 $sp
00003062: b2 3c                 mov b32 $r12 $r3
00003064: 90 bb 4c              add b32 $r11 $r11 0x4c
00003067: 7e 24 60 00           lcall 0x6024
0000306b: b2 a1                 mov b32 $r1 $r10
0000306d: b3 ad 00 30 01        bra b32 $r10 0x0 ne 0x319d
00003072: bb 40 02              sub b32 $r4 $r0
00003075: 35 3a 01              st b8 D[$r3+0x1] $r10
00003078: bc 20 20              add b32 $r2 $r2 $r0
0000307b: b3 44 00 be         B bra b32 $r4 0x0 ne 0x3039
0000307f: b4 f0 10              ld b32 $r15 D[$sp+0x40]
00003082: b4 e0 0b              ld b32 $r14 D[$sp+0x2c]
00003085: 89 10 03 00           mov $r9 0x310
00003089: b4 a0 0c              ld b32 $r10 D[$sp+0x30]
0000308c: b4 b0 0d              ld b32 $r11 D[$sp+0x34]
0000308f: b0 91 01              st b32 D[$sp+0x4] $r9
00003092: bc ef e0              add b32 $r14 $r14 $r15
00003095: c4 ec ff              and $r12 $r14 0xff
00003098: bd f4                 clear b32 $r15
0000309a: bc ea e0              add b32 $r14 $r14 $r10
0000309d: bc fb f1              adc b32 $r15 $r15 $r11
000030a0: 95 f9 08              shr b32 $r9 $r15 0x8
000030a3: 8d 00 03 00           mov $r13 0x300
000030a7: b6 e5 08              shr b32 $r14 0x8
000030aa: b5 d9 05              st b32 D[$r13+0x14] $r9
000030ad: 94 f9 18              shl b32 $r9 $r15 0x18
000030b0: fd e9 05              or $r14 $r9
000030b3: b5 de 04              st b32 D[$r13+0x10] $r14
000030b6: 03 01                 mov $r3 0x1
000030b8: 8a 00 52 00           mov $r10 0x5200
000030bc: b0 31 00              st b32 D[$sp] $r3
000030bf: 3d b4                 clear b8 $r11
000030c1: 4d 00 01              mov $r13 0x100
000030c4: b2 3e                 mov b32 $r14 $r3
000030c6: 01 02                 mov $r1 0x2
000030c8: 7e 5b 05 00           lcall 0x55b
000030cc: b3 af 00 01 05 06     bra b32 $r10 0x100 ne 0x36d1
000030d2: 8b 00 52 00           mov $r11 0x5200
000030d6: 0c 04                 mov $r12 0x4
000030d8: bc 8b 00              add b32 $r0 $r8 $r11
000030db: fe 4b 01              mov $r11 $sp
000030de: b2 0a                 mov b32 $r10 $r0
000030e0: 90 bb 64              add b32 $r11 $r11 0x64
000030e3: 7e 0c 0f 00           lcall 0xf0c
000030e7: b3 a9 00 b3 00        bra b32 $r10 0x0 e 0x319a
000030ec: fe 42 01              mov $r2 $sp
000030ef: 0a 12                 mov $r10 0x12
000030f1: 90 22 5c              add b32 $r2 $r2 0x5c
000030f4: b2 5b                 mov b32 $r11 $r5
000030f6: b2 2c                 mov b32 $r12 $r2
000030f8: 7e 86 2b 00           lcall 0x2b86
000030fc: b2 a1                 mov b32 $r1 $r10
000030fe: b3 ad 00 9f 00        bra b32 $r10 0x0 ne 0x319d
00003103: 90 0a 04              add b32 $r10 $r0 0x4
00003106: b2 2b                 mov b32 $r11 $r2
00003108: 0c 04                 mov $r12 0x4
0000310a: 7e 0c 0f 00           lcall 0xf0c
0000310e: b3 a9 00 8c 00        bra b32 $r10 0x0 e 0x319a
00003113: 0a 13                 mov $r10 0x13
00003115: b2 5b                 mov b32 $r11 $r5
00003117: b2 2c                 mov b32 $r12 $r2
00003119: 7e 86 2b 00           lcall 0x2b86
0000311d: b2 a1                 mov b32 $r1 $r10
0000311f: b3 ad 00 eb 01        bra b32 $r10 0x0 ne 0x330a
00003124: b2 2b                 mov b32 $r11 $r2
00003126: 90 0a 08              add b32 $r10 $r0 0x8
00003129: 0c 04                 mov $r12 0x4
0000312b: 7e 0c 0f 00           lcall 0xf0c
0000312f: b3 a0 00 6b           bra b32 $r10 0x0 e 0x319a
00003133: b2 5b                 mov b32 $r11 $r5
00003135: 90 0c 0c              add b32 $r12 $r0 0xc
00003138: 0a 11                 mov $r10 0x11
0000313a: 7e 86 2b 00           lcall 0x2b86
0000313e: b2 a1                 mov b32 $r1 $r10
00003140: b3 ad 00 ca 01        bra b32 $r10 0x0 ne 0x330a
00003145: fe 49 01              mov $r9 $sp
00003148: 90 99 60              add b32 $r9 $r9 0x60
0000314b: bf 99                 ld b32 $r9 D[$r9]
0000314d: 8d 00 52 00           mov $r13 0x5200
00003151: fe 4c 01              mov $r12 $sp
00003154: fe 40 01              mov $r0 $sp
00003157: 90 99 0c              add b32 $r9 $r9 0xc
0000315a: bc 98 90              add b32 $r9 $r9 $r8
0000315d: 90 cc 80              add b32 $r12 $r12 0x80
00003160: 90 00 4c              add b32 $r0 $r0 0x4c
00003163: b5 c4 04              st b32 D[$r12+0x10] $r4
00003166: 20 c4                 st b8 D[$r12] $r4
00003168: b5 c9 02              st b32 D[$r12+0x8] $r9
0000316b: 35 c4 01              st b8 D[$r12+0x1] $r4
0000316e: b5 c4 01              st b32 D[$r12+0x4] $r4
00003171: b5 cd 03              st b32 D[$r12+0xc] $r13
00003174: 8a 30 03 00           mov $r10 0x330
00003178: b2 0b                 mov b32 $r11 $r0
0000317a: 7e 24 60 00           lcall 0x6024
0000317e: b2 a1                 mov b32 $r1 $r10
00003180: b3 a4 00 1d           bra b32 $r10 0x0 ne 0x319d
00003184: b2 0b                 mov b32 $r11 $r0
00003186: 32 3d                 mov b8 $r13 $r3
00003188: 8a 30 03 00           mov $r10 0x330
0000318c: 8c 00 16 00           mov $r12 0x1600
00003190: 7e 1f 5a 00           lcall 0x5a1f
00003194: b2 a1                 mov b32 $r1 $r10
00003196: 3e 9d 31 00           lbra 0x319d
0000319a: 41 9a 00            B mov $r1 0x9a
0000319d: 8a 30 03 00         B mov $r10 0x330
000031a1: 0b 03                 mov $r11 0x3
000031a3: 7e 69 60 00           lcall 0x6069
000031a7: b3 1d 00 63 01        bra b32 $r1 0x0 ne 0x330a
000031ac: b2 a1                 mov b32 $r1 $r10
000031ae: 3e 0a 33 00           lbra 0x330a
000031b2: bf 11               B ld b32 $r1 D[$r1]
000031b4: 8a 30 03 00           mov $r10 0x330
000031b8: db 14 84 d7 17        mov $r11 0x17d78414
000031bd: 7e 65 62 00           lcall 0x6265
000031c1: b2 a0                 mov b32 $r0 $r10
000031c3: b3 ad 00 27 05        bra b32 $r10 0x0 ne 0x36ea
000031c8: 8a 30 03 00           mov $r10 0x330
000031cc: 0b 03                 mov $r11 0x3
000031ce: 7e b7 60 00           lcall 0x60b7
000031d2: b2 a0                 mov b32 $r0 $r10
000031d4: b3 ad 00 16 05        bra b32 $r10 0x0 ne 0x36ea
000031d9: 90 19 0c              add b32 $r9 $r1 0xc
000031dc: bc 93 90              add b32 $r9 $r9 $r3
000031df: fe 41 01              mov $r1 $sp
000031e2: 04 02                 mov $r4 0x2
000031e4: 90 11 54              add b32 $r1 $r1 0x54
000031e7: 8a 30 03 00           mov $r10 0x330
000031eb: b5 19 01              st b32 D[$r1+0x4] $r9
000031ee: a0 14                 st b32 D[$r1] $r4
000031f0: b2 1b                 mov b32 $r11 $r1
000031f2: 7e 5e 61 00           lcall 0x615e
000031f6: b2 a0                 mov b32 $r0 $r10
000031f8: b3 ad 00 01 01        bra b32 $r10 0x0 ne 0x32f9
000031fd: b4 90 0b              ld b32 $r9 D[$sp+0x2c]
00003200: b4 a0 0c              ld b32 $r10 D[$sp+0x30]
00003203: b4 b0 0d              ld b32 $r11 D[$sp+0x34]
00003206: d8 00 00 f0 00        mov $r8 0xf00000
0000320b: 92 9e 00              sub b32 $r14 $r9 0x0
0000320e: bd f4                 clear b32 $r15
00003210: fe 49 01              mov $r9 $sp
00003213: bc ea 60              add b32 $r6 $r14 $r10
00003216: bc fb 71              adc b32 $r7 $r15 $r11
00003219: 90 99 94              add b32 $r9 $r9 0x94
0000321c: 20 94                 st b8 D[$r9] $r4
0000321e: 35 92 01              st b8 D[$r9+0x1] $r2
00003221: b5 92 01              st b32 D[$r9+0x4] $r2
00003224: b2 94                 mov b32 $r4 $r9
00003226: bd 24                 clear b32 $r2
00003228: 3e 6c 32 00           lbra 0x326c
0000322c: b2 31               B mov b32 $r1 $r3
0000322e: a6 38                 cmp b32 $r3 $r8
00003230: f4 0d 08              bra be 0x3238
00003233: d1 00 00 f0 00        mov $r1 0xf00000
00003238: 92 2e 00            B sub b32 $r14 $r2 0x0
0000323b: bd f4                 clear b32 $r15
0000323d: bc 6e e0              add b32 $r14 $r6 $r14
00003240: bc 7f f1              adc b32 $r15 $r7 $r15
00003243: b5 41 02              st b32 D[$r4+0x8] $r1
00003246: b5 4f 04              st b32 D[$r4+0x10] $r15
00003249: b5 4e 03              st b32 D[$r4+0xc] $r14
0000324c: 8a 30 03 00           mov $r10 0x330
00003250: fe 4b 01              mov $r11 $sp
00003253: b2 4c                 mov b32 $r12 $r4
00003255: 90 bb 54              add b32 $r11 $r11 0x54
00003258: 7e 24 60 00           lcall 0x6024
0000325c: b2 a0                 mov b32 $r0 $r10
0000325e: b3 ad 00 9b 00        bra b32 $r10 0x0 ne 0x32f9
00003263: bb 31 02              sub b32 $r3 $r1
00003266: 35 4a 01              st b8 D[$r4+0x1] $r10
00003269: bc 21 20              add b32 $r2 $r2 $r1
0000326c: b3 34 00 c0         B bra b32 $r3 0x0 ne 0x322c
00003270: b4 b0 0f              ld b32 $r11 D[$sp+0x3c]
00003273: 81 00 52 00           mov $r1 0x5200
00003277: 0a 12                 mov $r10 0x12
00003279: 8c 04 52 00           mov $r12 0x5204
0000327d: a0 1b                 st b32 D[$r1] $r11
0000327f: b2 5b                 mov b32 $r11 $r5
00003281: 7e 86 2b 00           lcall 0x2b86
00003285: b2 a0                 mov b32 $r0 $r10
00003287: b3 a4 00 72           bra b32 $r10 0x0 ne 0x32f9
0000328b: 0a 13                 mov $r10 0x13
0000328d: b2 5b                 mov b32 $r11 $r5
0000328f: 8c 08 52 00           mov $r12 0x5208
00003293: 7e 86 2b 00           lcall 0x2b86
00003297: b2 a0                 mov b32 $r0 $r10
00003299: b3 a4 00 60           bra b32 $r10 0x0 ne 0x32f9
0000329d: b2 5b                 mov b32 $r11 $r5
0000329f: 0a 11                 mov $r10 0x11
000032a1: 8c 0c 52 00           mov $r12 0x520c
000032a5: 7e 86 2b 00           lcall 0x2b86
000032a9: b2 a0                 mov b32 $r0 $r10
000032ab: b3 a4 00 4e           bra b32 $r10 0x0 ne 0x32f9
000032af: fe 49 01              mov $r9 $sp
000032b2: 90 99 68              add b32 $r9 $r9 0x68
000032b5: bf 99                 ld b32 $r9 D[$r9]
000032b7: fe 4c 01              mov $r12 $sp
000032ba: 8a 30 03 00           mov $r10 0x330
000032be: 90 cc 94              add b32 $r12 $r12 0x94
000032c1: 90 99 0c              add b32 $r9 $r9 0xc
000032c4: b5 c1 03              st b32 D[$r12+0xc] $r1
000032c7: b5 c3 04              st b32 D[$r12+0x10] $r3
000032ca: b5 c9 02              st b32 D[$r12+0x8] $r9
000032cd: 20 c3                 st b8 D[$r12] $r3
000032cf: 35 c3 01              st b8 D[$r12+0x1] $r3
000032d2: b5 c3 01              st b32 D[$r12+0x4] $r3
000032d5: fe 41 01              mov $r1 $sp
000032d8: 90 11 54              add b32 $r1 $r1 0x54
000032db: b2 1b                 mov b32 $r11 $r1
000032dd: 7e 24 60 00           lcall 0x6024
000032e1: b2 a0                 mov b32 $r0 $r10
000032e3: b3 a4 00 16           bra b32 $r10 0x0 ne 0x32f9
000032e7: b2 1b                 mov b32 $r11 $r1
000032e9: 8a 30 03 00           mov $r10 0x330
000032ed: 8c 00 16 00           mov $r12 0x1600
000032f1: 0d 01                 mov $r13 0x1
000032f3: 7e 1f 5a 00           lcall 0x5a1f
000032f7: b2 a0                 mov b32 $r0 $r10
000032f9: 8a 30 03 00         B mov $r10 0x330
000032fd: 0b 03                 mov $r11 0x3
000032ff: 7e 69 60 00           lcall 0x6069
00003303: b2 a1                 mov b32 $r1 $r10
00003305: b3 0d 00 e5 03        bra b32 $r0 0x0 ne 0x36ea
0000330a: b3 1d 00 c7 03      B bra b32 $r1 0x0 ne 0x36d1
0000330f: 7e 6b 57 00           lcall 0x576b
00003313: b2 a0                 mov b32 $r0 $r10
00003315: b3 ad 00 d5 03        bra b32 $r10 0x0 ne 0x36ea
0000331a: fe 41 01              mov $r1 $sp
0000331d: 4b 00 0c              mov $r11 0xc00
00003320: 90 11 4c              add b32 $r1 $r1 0x4c
00003323: b2 1a                 mov b32 $r10 $r1
00003325: 7e a8 52 00           lcall 0x52a8
00003329: b2 a0                 mov b32 $r0 $r10
0000332b: b3 ad 00 bf 03        bra b32 $r10 0x0 ne 0x36ea
00003330: 89 00 48 00           mov $r9 0x4800
00003334: 3f 99                 ld b8 $r9 D[$r9]
00003336: 33 90 00 1c           bra b8 $r9 0x0 e 0x3352
0000333a: 8b 00 4c 00           mov $r11 0x4c00
0000333e: 8c 00 4e 00           mov $r12 0x4e00
00003342: 8d 00 50 00           mov $r13 0x5000
00003346: 8a 00 4a 00           mov $r10 0x4a00
0000334a: 7e c4 46 00           lcall 0x46c4
0000334e: 3e 66 33 00           lbra 0x3366
00003352: 8a 00 4a 00         B mov $r10 0x4a00
00003356: 8b 00 4c 00           mov $r11 0x4c00
0000335a: 8c 00 4e 00           mov $r12 0x4e00
0000335e: 8d 00 50 00           mov $r13 0x5000
00003362: 7e 39 75 00           lcall 0x7539
00003366: b2 a0               B mov b32 $r0 $r10
00003368: b3 a4 00 7e           bra b32 $r10 0x0 ne 0x33e6
0000336c: b2 1a                 mov b32 $r10 $r1
0000336e: 8b 00 4a 00           mov $r11 0x4a00
00003372: 8c 00 4c 00           mov $r12 0x4c00
00003376: 8d 00 4e 00           mov $r13 0x4e00
0000337a: 8e 00 50 00           mov $r14 0x5000
0000337e: 7e 48 56 00           lcall 0x5648
00003382: b2 a0                 mov b32 $r0 $r10
00003384: b3 a4 00 62           bra b32 $r10 0x0 ne 0x33e6
00003388: b4 c0 0e              ld b32 $r12 D[$sp+0x38]
0000338b: fe 41 01              mov $r1 $sp
0000338e: 0b 05                 mov $r11 0x5
00003390: 90 11 4c              add b32 $r1 $r1 0x4c
00003393: b2 1a                 mov b32 $r10 $r1
00003395: 7e 83 55 00           lcall 0x5583
00003399: b2 a0                 mov b32 $r0 $r10
0000339b: b3 a4 00 4b           bra b32 $r10 0x0 ne 0x33e6
0000339f: 98 1b 01              ld b32 $r11 D[$r1+0x4]
000033a2: 0a 14                 mov $r10 0x14
000033a4: dc 00 00 00 a0        mov $r12 0xa0000000
000033a9: 7e 07 54 00           lcall 0x5407
000033ad: b2 a0                 mov b32 $r0 $r10
000033af: b3 a4 00 37           bra b32 $r10 0x0 ne 0x33e6
000033b3: b4 c0 0e              ld b32 $r12 D[$sp+0x38]
000033b6: b2 1a                 mov b32 $r10 $r1
000033b8: 0b 06                 mov $r11 0x6
000033ba: 7e ed 56 00           lcall 0x56ed
000033be: b2 a0                 mov b32 $r0 $r10
000033c0: b3 a4 00 26           bra b32 $r10 0x0 ne 0x33e6
000033c4: b4 e0 0e              ld b32 $r14 D[$sp+0x38]
000033c7: bd f4                 clear b32 $r15
000033c9: b8 ee 7f 01 00        add b32 $r14 $r14 0x17f
000033ce: b4 c0 0e            B ld b32 $r12 D[$sp+0x38]
000033d1: 3f ed                 ld b8 $r13 D[$r14]
000033d3: 3c cf 98              ld b8 $r9 D[$r12+$r15]
000033d6: 3c cd f9              st b8 D[$r12+$r15] $r13
000033d9: 90 ff 01              add b32 $r15 $r15 0x1
000033dc: 20 e9                 st b8 D[$r14] $r9
000033de: 92 ee 01              sub b32 $r14 $r14 0x1
000033e1: b3 fe c0 00 ed        bra b32 $r15 0xc0 ne 0x33ce
000033e6: 7e cf 53 00         B lcall 0x53cf
000033ea: b2 a1                 mov b32 $r1 $r10
000033ec: b3 0d 00 fe 02        bra b32 $r0 0x0 ne 0x36ea
000033f1: b3 ad 00 e0 02        bra b32 $r10 0x0 ne 0x36d1
000033f6: b4 e0 0e              ld b32 $r14 D[$sp+0x38]
000033f9: 3f e9                 ld b8 $r9 D[$r14]
000033fb: f0 94 80              and $r9 0x80
000033fe: f5 1b d1 02           bra ne 0x36cf
00003402: b2 e9                 mov b32 $r9 $r14
00003404: b8 99 7f 01 00        add b32 $r9 $r9 0x17f
00003409: 3f 9f                 ld b8 $r15 D[$r9]
0000340b: 09 bc                 mov $r9 -0x44
0000340d: 26 f9                 cmp b8 $r15 $r9
0000340f: f5 1b c0 02           bra ne 0x36cf
00003413: 0a 02                 mov $r10 0x2
00003415: fe 4b 01              mov $r11 $sp
00003418: 90 bb 5c              add b32 $r11 $r11 0x5c
0000341b: 7e 08 58 00           lcall 0x5808
0000341f: b4 f0 0e              ld b32 $r15 D[$sp+0x38]
00003422: b8 ff 5f 01 00        add b32 $r15 $r15 0x15f
00003427: b0 f1 12              st b32 D[$sp+0x48] $r15
0000342a: b3 ad 00 a5 02        bra b32 $r10 0x0 ne 0x36cf
0000342f: 8a 30 03 00           mov $r10 0x330
00003433: db 14 84 d7 17        mov $r11 0x17d78414
00003438: 7e 65 62 00           lcall 0x6265
0000343c: b3 ad 00 93 02        bra b32 $r10 0x0 ne 0x36cf
00003441: 8a 30 03 00           mov $r10 0x330
00003445: 0b 03                 mov $r11 0x3
00003447: 7e b7 60 00           lcall 0x60b7
0000344b: b3 ad 00 84 02        bra b32 $r10 0x0 ne 0x36cf
00003450: bd e4                 clear b32 $r14
00003452: 89 00 56 00         B mov $r9 0x5600
00003456: bc e9 f0              add b32 $r15 $r14 $r9
00003459: b4 90 0e              ld b32 $r9 D[$sp+0x38]
0000345c: bc 9e 90              add b32 $r9 $r9 $r14
0000345f: b8 99 5f 01 00        add b32 $r9 $r9 0x15f
00003464: 3f 99                 ld b8 $r9 D[$r9]
00003466: 90 ee 01              add b32 $r14 $r14 0x1
00003469: 20 f9                 st b8 D[$r15] $r9
0000346b: b3 e4 20 e7           bra b32 $r14 0x20 ne 0x3452
0000346f: bd 94                 clear b32 $r9
00003471: fe 4f 01              mov $r15 $sp
00003474: 90 ff 80              add b32 $r15 $r15 0x80
00003477: b5 f9 04              st b32 D[$r15+0x10] $r9
0000347a: b5 f9 01              st b32 D[$r15+0x4] $r9
0000347d: 09 24                 mov $r9 0x24
0000347f: b5 f9 02              st b32 D[$r15+0x8] $r9
00003482: b2 98                 mov b32 $r8 $r9
00003484: 09 02                 mov $r9 0x2
00003486: fe 4e 01              mov $r14 $sp
00003489: 90 ee 4c              add b32 $r14 $r14 0x4c
0000348c: a0 e9                 st b32 D[$r14] $r9
0000348e: 3d 94                 clear b8 $r9
00003490: 8a 00 56 00           mov $r10 0x5600
00003494: 86 00 52 00           mov $r6 0x5200
00003498: 20 f9                 st b8 D[$r15] $r9
0000349a: fe 47 01              mov $r7 $sp
0000349d: 09 01                 mov $r9 0x1
0000349f: b5 fa 03              st b32 D[$r15+0xc] $r10
000034a2: b2 e5                 mov b32 $r5 $r14
000034a4: 35 f9 01              st b8 D[$r15+0x1] $r9
000034a7: 84 20 56 00           mov $r4 0x5620
000034ab: b2 63                 mov b32 $r3 $r6
000034ad: bd 14                 clear b32 $r1
000034af: bd 24                 clear b32 $r2
000034b1: 90 77 5c              add b32 $r7 $r7 0x5c
000034b4: 35 41 03            B st b8 D[$r4+0x3] $r1
000034b7: b5 58 01              st b32 D[$r5+0x4] $r8
000034ba: 95 19 18              shr b32 $r9 $r1 0x18
000034bd: 20 49                 st b8 D[$r4] $r9
000034bf: 95 19 10              shr b32 $r9 $r1 0x10
000034c2: 35 49 01              st b8 D[$r4+0x1] $r9
000034c5: 95 19 08              shr b32 $r9 $r1 0x8
000034c8: 8a 30 03 00           mov $r10 0x330
000034cc: 35 49 02              st b8 D[$r4+0x2] $r9
000034cf: b2 5b                 mov b32 $r11 $r5
000034d1: 7e 5e 61 00           lcall 0x615e
000034d5: b2 a0                 mov b32 $r0 $r10
000034d7: b3 ad 00 8f 00        bra b32 $r10 0x0 ne 0x3566
000034dc: 8a 30 03 00           mov $r10 0x330
000034e0: b2 5b                 mov b32 $r11 $r5
000034e2: fe 4c 01              mov $r12 $sp
000034e5: 90 cc 80              add b32 $r12 $r12 0x80
000034e8: 7e 24 60 00           lcall 0x6024
000034ec: b2 a0                 mov b32 $r0 $r10
000034ee: b3 a4 00 78           bra b32 $r10 0x0 ne 0x3566
000034f2: bf 79                 ld b32 $r9 D[$r7]
000034f4: bc 29 90              add b32 $r9 $r2 $r9
000034f7: b1 96 5f 01           cmp b32 $r9 0x15f
000034fb: f4 0c 2a              bra a 0x3525
000034fe: 8a 30 03 00           mov $r10 0x330
00003502: b2 5b                 mov b32 $r11 $r5
00003504: b2 3c                 mov b32 $r12 $r3
00003506: 0d 01                 mov $r13 0x1
00003508: 7e 1f 5a 00           lcall 0x5a1f
0000350c: b2 a0                 mov b32 $r0 $r10
0000350e: b3 a4 00 58           bra b32 $r10 0x0 ne 0x3566
00003512: bf 79                 ld b32 $r9 D[$r7]
00003514: bc 39 30              add b32 $r3 $r3 $r9
00003517: bc 29 20              add b32 $r2 $r2 $r9
0000351a: b1 26 5e 01           cmp b32 $r2 0x15e
0000351e: f4 0d 41              bra be 0x355f
00003521: 3e 66 35 00           lbra 0x3566
00003525: b2 5b               B mov b32 $r11 $r5
00003527: 8a 30 03 00           mov $r10 0x330
0000352b: 8c 00 56 00           mov $r12 0x5600
0000352f: 0d 01                 mov $r13 0x1
00003531: 7e 1f 5a 00           lcall 0x5a1f
00003535: b2 a0                 mov b32 $r0 $r10
00003537: b3 a4 00 2f           bra b32 $r10 0x0 ne 0x3566
0000353b: 49 5f 01              mov $r9 0x15f
0000353e: bd f4                 clear b32 $r15
00003540: bc 92 e2              sub b32 $r14 $r9 $r2
00003543: 3e 56 35 00           lbra 0x3556
00003547: 8b 00 56 00         B mov $r11 0x5600
0000354b: bc fb 90              add b32 $r9 $r15 $r11
0000354e: 3f 99                 ld b8 $r9 D[$r9]
00003550: 3c 39 f9              st b8 D[$r3+$r15] $r9
00003553: 90 ff 01              add b32 $r15 $r15 0x1
00003556: a6 fe               B cmp b32 $r15 $r14
00003558: f4 08 ef              bra b 0x3547
0000355b: 3e 66 35 00           lbra 0x3566
0000355f: 90 11 01            B add b32 $r1 $r1 0x1
00003562: 3e b4 34 00           lbra 0x34b4
00003566: 8a 30 03 00         B mov $r10 0x330
0000356a: 0b 03                 mov $r11 0x3
0000356c: 7e 69 60 00           lcall 0x6069
00003570: b3 0d 00 5f 01        bra b32 $r0 0x0 ne 0x36cf
00003575: b3 ad 00 5a 01        bra b32 $r10 0x0 ne 0x36cf
0000357a: bd d4                 clear b32 $r13
0000357c: b4 e0 0e            B ld b32 $r14 D[$sp+0x38]
0000357f: 8c 00 52 00           mov $r12 0x5200
00003583: bc dc 90              add b32 $r9 $r13 $r12
00003586: 3c ed f8              ld b8 $r15 D[$r14+$r13]
00003589: 3f 9e                 ld b8 $r14 D[$r9]
0000358b: 90 dd 01              add b32 $r13 $r13 0x1
0000358e: fd fe 06              xor $r15 $r14
00003591: 20 9f                 st b8 D[$r9] $r15
00003593: b3 de 5f 01 e9        bra b32 $r13 0x15f ne 0x357c
00003598: 3f 69                 ld b8 $r9 D[$r6]
0000359a: bd d4                 clear b32 $r13
0000359c: f0 94 7f              and $r9 0x7f
0000359f: 20 69                 st b8 D[$r6] $r9
000035a1: 3e a8 35 00           lbra 0x35a8
000035a5: 90 dd 01            B add b32 $r13 $r13 0x1
000035a8: 8f 00 52 00         B mov $r15 0x5200
000035ac: bc df 90              add b32 $r9 $r13 $r15
000035af: 3f 99                 ld b8 $r9 D[$r9]
000035b1: 33 90 00 0d           bra b8 $r9 0x0 e 0x35be
000035b5: 33 9d 01 1a 01        bra b8 $r9 0x1 ne 0x36cf
000035ba: 3e c7 35 00           lbra 0x35c7
000035be: b3 de 5e 01 e7      B bra b32 $r13 0x15e ne 0x35a5
000035c3: 3e cf 36 00           lbra 0x36cf
000035c7: 90 dc 01            B add b32 $r12 $r13 0x1
000035ca: b3 cf 3f 01 05 01     bra b32 $r12 0x13f ne 0x36cf
000035d0: 89 00 5a 00           mov $r9 0x5a00
000035d4: 3d e4                 clear b8 $r14
000035d6: 8f 08 5a 00           mov $r15 0x5a08
000035da: 20 9e               B st b8 D[$r9] $r14
000035dc: 90 99 01              add b32 $r9 $r9 0x1
000035df: a6 9f                 cmp b32 $r9 $r15
000035e1: f4 1b f9              bra ne 0x35da
000035e4: bd e4                 clear b32 $r14
000035e6: 89 00 5a 00         B mov $r9 0x5a00
000035ea: 8a 00 16 00           mov $r10 0x1600
000035ee: bc e9 f0              add b32 $r15 $r14 $r9
000035f1: bc ea 90              add b32 $r9 $r14 $r10
000035f4: 3f 99                 ld b8 $r9 D[$r9]
000035f6: 90 ee 01              add b32 $r14 $r14 0x1
000035f9: 35 f9 08              st b8 D[$r15+0x8] $r9
000035fc: b3 e4 20 ea           bra b32 $r14 0x20 ne 0x35e6
00003600: 0f 01                 mov $r15 0x1
00003602: 02 28                 mov $r2 0x28
00003604: b3 ca 5f 01 22        bra b32 $r12 0x15f e 0x3626
00003609: 8b 00 52 00           mov $r11 0x5200
0000360d: bc db e0              add b32 $r14 $r13 $r11
00003610: 3c ef d8            B ld b8 $r13 D[$r14+$r15]
00003613: 8c 00 5a 00           mov $r12 0x5a00
00003617: bc fc 90              add b32 $r9 $r15 $r12
0000361a: 90 ff 01              add b32 $r15 $r15 0x1
0000361d: 35 9d 27              st b8 D[$r9+0x27] $r13
00003620: b3 f4 21 f0           bra b32 $r15 0x21 ne 0x3610
00003624: 02 48                 mov $r2 0x48
00003626: 8a 30 03 00         B mov $r10 0x330
0000362a: db 14 84 d7 17        mov $r11 0x17d78414
0000362f: 7e 65 62 00           lcall 0x6265
00003633: b2 a0                 mov b32 $r0 $r10
00003635: b3 ad 00 b5 00        bra b32 $r10 0x0 ne 0x36ea
0000363a: 8a 30 03 00           mov $r10 0x330
0000363e: 0b 03                 mov $r11 0x3
00003640: 7e b7 60 00           lcall 0x60b7
00003644: b2 a0                 mov b32 $r0 $r10
00003646: b3 ad 00 a4 00        bra b32 $r10 0x0 ne 0x36ea
0000364b: 8e 00 5a 00           mov $r14 0x5a00
0000364f: 09 02                 mov $r9 0x2
00003651: fe 41 01              mov $r1 $sp
00003654: fe 43 01              mov $r3 $sp
00003657: 90 11 80              add b32 $r1 $r1 0x80
0000365a: 90 33 4c              add b32 $r3 $r3 0x4c
0000365d: b5 1a 04              st b32 D[$r1+0x10] $r10
00003660: 20 1a                 st b8 D[$r1] $r10
00003662: b5 1a 01              st b32 D[$r1+0x4] $r10
00003665: b5 12 02              st b32 D[$r1+0x8] $r2
00003668: b5 32 01              st b32 D[$r3+0x4] $r2
0000366b: b5 1e 03              st b32 D[$r1+0xc] $r14
0000366e: 02 01                 mov $r2 0x1
00003670: a0 39                 st b32 D[$r3] $r9
00003672: 35 12 01              st b8 D[$r1+0x1] $r2
00003675: 8a 30 03 00           mov $r10 0x330
00003679: b2 3b                 mov b32 $r11 $r3
0000367b: 7e 5e 61 00           lcall 0x615e
0000367f: b2 a0                 mov b32 $r0 $r10
00003681: b3 a4 00 28           bra b32 $r10 0x0 ne 0x36a9
00003685: b2 1c                 mov b32 $r12 $r1
00003687: 8a 30 03 00           mov $r10 0x330
0000368b: b2 3b                 mov b32 $r11 $r3
0000368d: 7e 24 60 00           lcall 0x6024
00003691: b2 a0                 mov b32 $r0 $r10
00003693: b3 a4 00 16           bra b32 $r10 0x0 ne 0x36a9
00003697: b2 3b                 mov b32 $r11 $r3
00003699: 32 2d                 mov b8 $r13 $r2
0000369b: 8a 30 03 00           mov $r10 0x330
0000369f: 8c 00 5a 00           mov $r12 0x5a00
000036a3: 7e 1f 5a 00           lcall 0x5a1f
000036a7: b2 a0                 mov b32 $r0 $r10
000036a9: 8a 30 03 00         B mov $r10 0x330
000036ad: 0b 03                 mov $r11 0x3
000036af: 7e 69 60 00           lcall 0x6069
000036b3: b2 a1                 mov b32 $r1 $r10
000036b5: b3 0d 00 35 00        bra b32 $r0 0x0 ne 0x36ea
000036ba: b3 a4 00 17           bra b32 $r10 0x0 ne 0x36d1
000036be: b4 a0 12              ld b32 $r10 D[$sp+0x48]
000036c1: 8b 00 5a 00           mov $r11 0x5a00
000036c5: 0c 20                 mov $r12 0x20
000036c7: 7e 6c 82 00           lcall 0x826c
000036cb: 33 a0 00 06           bra b8 $r10 0x0 e 0x36d1
000036cf: 01 0b               B mov $r1 0xb
000036d1: fe 49 01            B mov $r9 $sp
000036d4: 90 99 a8              add b32 $r9 $r9 0xa8
000036d7: bf 9f                 ld b32 $r15 D[$r9]
000036d9: 89 40 61 00           mov $r9 0x6140
000036dd: bf 99                 ld b32 $r9 D[$r9]
000036df: b2 1a                 mov b32 $r10 $r1
000036e1: a6 f9                 cmp b32 $r15 $r9
000036e3: f4 0b 2b              bra e 0x370e
000036e6: 3e 0a 37 00           lbra 0x370a
000036ea: b2 01               B mov b32 $r1 $r0
000036ec: 3e d1 36 00           lbra 0x36d1
000036f0: fe 41 01            B mov $r1 $sp
000036f3: 0a 10                 mov $r10 0x10
000036f5: 90 11 68              add b32 $r1 $r1 0x68
000036f8: b2 5b                 mov b32 $r11 $r5
000036fa: b2 1c                 mov b32 $r12 $r1
000036fc: 7e 86 2b 00           lcall 0x2b86
00003700: b2 a0                 mov b32 $r0 $r10
00003702: b3 a4 00 e8           bra b32 $r10 0x0 ne 0x36ea
00003706: 3e b2 31 00           lbra 0x31b2
0000370a: 7e 1b 81 00         B lcall 0x811b
0000370e: f4 30 08            B add $sp 0x8
00003711: fb 83 80 00           mpopaddret $r8 0x80

00003715: f4 30 f4           C  add $sp -0xc
00003718: 8f 40 61 00           mov $r15 0x6140
0000371c: f9 72                 mpush $r7
0000371e: bf ff                 ld b32 $r15 D[$r15]
00003720: f4 30 f4              add $sp -0xc
00003723: fe 49 01              mov $r9 $sp
00003726: 90 99 34              add b32 $r9 $r9 0x34
00003729: a0 9f                 st b32 D[$r9] $r15
0000372b: 89 30 03 00           mov $r9 0x330
0000372f: 18 99 04              ld b8 $r9 D[$r9+0x4]
00003732: b2 a1                 mov b32 $r1 $r10
00003734: 00 01                 mov $r0 0x1
00003736: 98 a2 1c              ld b32 $r2 D[$r10+0x70]
00003739: 98 a5 1d              ld b32 $r5 D[$r10+0x74]
0000373c: 98 a3 0a              ld b32 $r3 D[$r10+0x28]
0000373f: 98 a4 24              ld b32 $r4 D[$r10+0x90]
00003742: 98 a6 06              ld b32 $r6 D[$r10+0x18]
00003745: 98 a7 22              ld b32 $r7 D[$r10+0x88]
00003748: 33 99 00 2d 01        bra b8 $r9 0x0 e 0x3875
0000374d: 98 ac 12              ld b32 $r12 D[$r10+0x48]
00003750: 98 ae 13              ld b32 $r14 D[$r10+0x4c]
00003753: 8d 00 03 00           mov $r13 0x300
00003757: 89 20 03 00           mov $r9 0x320
0000375b: b0 91 01              st b32 D[$sp+0x4] $r9
0000375e: 95 cf 08              shr b32 $r15 $r12 0x8
00003761: 95 e9 08              shr b32 $r9 $r14 0x8
00003764: b6 e4 18              shl b32 $r14 0x18
00003767: b5 d9 09              st b32 D[$r13+0x24] $r9
0000376a: fd fe 05              or $r15 $r14
0000376d: b5 df 08              st b32 D[$r13+0x20] $r15
00003770: 98 ad 14              ld b32 $r13 D[$r10+0x50]
00003773: 0e 01                 mov $r14 0x1
00003775: f0 c4 ff              and $r12 0xff
00003778: b0 e1 00              st b32 D[$sp] $r14
0000377b: 8a 00 06 00           mov $r10 0x600
0000377f: 3d b4                 clear b8 $r11
00003781: 7e 5b 05 00           lcall 0x55b
00003785: 98 19 14              ld b32 $r9 D[$r1+0x50]
00003788: a6 9a                 cmp b32 $r9 $r10
0000378a: f4 1b 0a              bra ne 0x3794
0000378d: 98 19 15              ld b32 $r9 D[$r1+0x54]
00003790: b3 90 00 0a           bra b32 $r9 0x0 e 0x379a
00003794: 00 02               B mov $r0 0x2
00003796: 3e 75 38 00           lbra 0x3875
0000379a: 89 00 48 00         B mov $r9 0x4800
0000379e: 3f 99                 ld b8 $r9 D[$r9]
000037a0: 0a 06                 mov $r10 0x6
000037a2: 33 94 00 06           bra b8 $r9 0x0 ne 0x37a8
000037a6: 0a 08                 mov $r10 0x8
000037a8: 8b 00 06 00         B mov $r11 0x600
000037ac: 8c 00 5b 00           mov $r12 0x5b00
000037b0: 7e 86 2b 00           lcall 0x2b86
000037b4: b2 a0                 mov b32 $r0 $r10
000037b6: b3 ad 00 bf 00        bra b32 $r10 0x0 ne 0x3875
000037bb: 89 00 06 00           mov $r9 0x600
000037bf: b0 91 01              st b32 D[$sp+0x4] $r9
000037c2: 09 01                 mov $r9 0x1
000037c4: b0 31 00              st b32 D[$sp] $r3
000037c7: bc 42 e2              sub b32 $r14 $r4 $r2
000037ca: 30 91 08              st b8 D[$sp+0x8] $r9
000037cd: 0a 0c                 mov $r10 0xc
000037cf: 8b 00 5b 00           mov $r11 0x5b00
000037d3: b2 2c                 mov b32 $r12 $r2
000037d5: b2 5d                 mov b32 $r13 $r5
000037d7: 7e 4e 2e 00           lcall 0x2e4e
000037db: b2 a0                 mov b32 $r0 $r10
000037dd: b3 ad 00 98 00        bra b32 $r10 0x0 ne 0x3875
000037e2: 89 00 48 00           mov $r9 0x4800
000037e6: 3f 99                 ld b8 $r9 D[$r9]
000037e8: 0a 07                 mov $r10 0x7
000037ea: 33 94 00 06           bra b8 $r9 0x0 ne 0x37f0
000037ee: 0a 09                 mov $r10 0x9
000037f0: 8b 00 06 00         B mov $r11 0x600
000037f4: 8c 00 5b 00           mov $r12 0x5b00
000037f8: 7e 86 2b 00           lcall 0x2b86
000037fc: b2 a0                 mov b32 $r0 $r10
000037fe: b3 a4 00 77           bra b32 $r10 0x0 ne 0x3875
00003802: 89 00 06 00           mov $r9 0x600
00003806: b0 91 01              st b32 D[$sp+0x4] $r9
00003809: 3d 94                 clear b8 $r9
0000380b: b0 61 00              st b32 D[$sp] $r6
0000380e: b2 2c                 mov b32 $r12 $r2
00003810: b2 5d                 mov b32 $r13 $r5
00003812: bc 72 e2              sub b32 $r14 $r7 $r2
00003815: 30 91 08              st b8 D[$sp+0x8] $r9
00003818: 0a 0c                 mov $r10 0xc
0000381a: 8b 00 5b 00           mov $r11 0x5b00
0000381e: 7e 4e 2e 00           lcall 0x2e4e
00003822: b2 a0                 mov b32 $r0 $r10
00003824: b3 a4 00 51           bra b32 $r10 0x0 ne 0x3875
00003828: fe 42 01              mov $r2 $sp
0000382b: 0a 12                 mov $r10 0x12
0000382d: 90 22 30              add b32 $r2 $r2 0x30
00003830: 8b 00 06 00           mov $r11 0x600
00003834: b2 2c                 mov b32 $r12 $r2
00003836: 7e 86 2b 00           lcall 0x2b86
0000383a: b3 a4 00 22           bra b32 $r10 0x0 ne 0x385c
0000383e: fe 4c 01              mov $r12 $sp
00003841: 0a 13                 mov $r10 0x13
00003843: 8b 00 06 00           mov $r11 0x600
00003847: 90 cc 2c              add b32 $r12 $r12 0x2c
0000384a: 7e 86 2b 00           lcall 0x2b86
0000384e: b3 a4 00 0e           bra b32 $r10 0x0 ne 0x385c
00003852: bf 2a                 ld b32 $r10 D[$r2]
00003854: 7e ab 2d 00           lcall 0x2dab
00003858: b3 a0 00 0a           bra b32 $r10 0x0 e 0x3862
0000385c: b2 a0               B mov b32 $r0 $r10
0000385e: 3e 75 38 00           lbra 0x3875
00003862: bf 29               B ld b32 $r9 D[$r2]
00003864: 8a d0 82 11           mov $r10 0x1182d0
00003868: b5 19 3b              st b32 D[$r1+0xec] $r9
0000386b: bf 2b                 ld b32 $r11 D[$r2]
0000386d: f1 b4 ff 0f           and $r11 0xfff
00003871: 7e 01 11 00           lcall 0x1101
00003875: fe 49 01            B mov $r9 $sp
00003878: 90 99 34              add b32 $r9 $r9 0x34
0000387b: bf 9f                 ld b32 $r15 D[$r9]
0000387d: 89 40 61 00           mov $r9 0x6140
00003881: bf 99                 ld b32 $r9 D[$r9]
00003883: b2 0a                 mov b32 $r10 $r0
00003885: a6 f9                 cmp b32 $r15 $r9
00003887: f4 0b 07              bra e 0x388e
0000388a: 7e 1b 81 00           lcall 0x811b
0000388e: f4 30 0c            B add $sp 0xc
00003891: fb 75 0c              mpopaddret $r7 0xc

00003894: f4 30 f4           C  add $sp -0xc
00003897: 8f 40 61 00           mov $r15 0x6140
0000389b: f9 22                 mpush $r2
0000389d: bf ff                 ld b32 $r15 D[$r15]
0000389f: fe 49 01              mov $r9 $sp
000038a2: 90 99 14              add b32 $r9 $r9 0x14
000038a5: b2 a0                 mov b32 $r0 $r10
000038a7: fe 41 01              mov $r1 $sp
000038aa: fe 42 01              mov $r2 $sp
000038ad: 90 11 10              add b32 $r1 $r1 0x10
000038b0: 90 22 0c              add b32 $r2 $r2 0xc
000038b3: a0 9f                 st b32 D[$r9] $r15
000038b5: 0a 01                 mov $r10 0x1
000038b7: b2 1b                 mov b32 $r11 $r1
000038b9: b2 2c                 mov b32 $r12 $r2
000038bb: 7e cb 86 00           lcall 0x86cb
000038bf: b3 a4 00 2c           bra b32 $r10 0x0 ne 0x38eb
000038c3: 0a 01                 mov $r10 0x1
000038c5: 32 ab                 mov b8 $r11 $r10
000038c7: 7e 41 13 00           lcall 0x1341
000038cb: b3 a4 00 20           bra b32 $r10 0x0 ne 0x38eb
000038cf: 7e 69 72 00           lcall 0x7269
000038d3: b3 a4 00 18           bra b32 $r10 0x0 ne 0x38eb
000038d7: b2 0b                 mov b32 $r11 $r0
000038d9: 0a 02                 mov $r10 0x2
000038db: 7e 99 71 00           lcall 0x7199
000038df: b3 a4 00 0c           bra b32 $r10 0x0 ne 0x38eb
000038e3: b2 1b                 mov b32 $r11 $r1
000038e5: b2 2c                 mov b32 $r12 $r2
000038e7: 7e cb 86 00           lcall 0x86cb
000038eb: fe 49 01            B mov $r9 $sp
000038ee: 90 99 14              add b32 $r9 $r9 0x14
000038f1: bf 9f                 ld b32 $r15 D[$r9]
000038f3: 89 40 61 00           mov $r9 0x6140
000038f7: bf 99                 ld b32 $r9 D[$r9]
000038f9: a6 f9                 cmp b32 $r15 $r9
000038fb: f4 0b 07              bra e 0x3902
000038fe: 7e 1b 81 00           lcall 0x811b
00003902: fb 25 0c            B mpopaddret $r2 0xc

00003905: f4 30 fc           C  add $sp -0x4
00003908: 8f 40 61 00           mov $r15 0x6140
0000390c: f9 02                 mpush $r0
0000390e: bf ff                 ld b32 $r15 D[$r15]
00003910: f4 30 f0              add $sp -0x10
00003913: fe 49 01              mov $r9 $sp
00003916: 90 99 14              add b32 $r9 $r9 0x14
00003919: b2 a0                 mov b32 $r0 $r10
0000391b: a0 9f                 st b32 D[$r9] $r15
0000391d: 7e 94 38 00           lcall 0x3894
00003921: b3 a4 00 2a           bra b32 $r10 0x0 ne 0x394b
00003925: 98 0e 26              ld b32 $r14 D[$r0+0x98]
00003928: 98 0f 27              ld b32 $r15 D[$r0+0x9c]
0000392b: 09 0f                 mov $r9 0xf
0000392d: b0 f1 01              st b32 D[$sp+0x4] $r15
00003930: b0 e1 00              st b32 D[$sp] $r14
00003933: 8a 48 03 00           mov $r10 0x348
00003937: 98 0d 1c              ld b32 $r13 D[$r0+0x70]
0000393a: 98 0e 1d              ld b32 $r14 D[$r0+0x74]
0000393d: bd b4                 clear b32 $r11
0000393f: b0 91 03              st b32 D[$sp+0xc] $r9
00003942: b0 91 02              st b32 D[$sp+0x8] $r9
00003945: 0c 01                 mov $r12 0x1
00003947: 7e d9 2a 00           lcall 0x2ad9
0000394b: fe 49 01            B mov $r9 $sp
0000394e: 90 99 14              add b32 $r9 $r9 0x14
00003951: bf 9f                 ld b32 $r15 D[$r9]
00003953: 89 40 61 00           mov $r9 0x6140
00003957: bf 99                 ld b32 $r9 D[$r9]
00003959: a6 f9                 cmp b32 $r15 $r9
0000395b: f4 0b 07              bra e 0x3962
0000395e: 7e 1b 81 00           lcall 0x811b
00003962: f4 30 10            B add $sp 0x10
00003965: fb 05 04              mpopaddret $r0 0x4

00003968: f5 30 7c ff        C  add $sp -0x84
0000396c: 8f 40 61 00           mov $r15 0x6140
00003970: f9 42                 mpush $r4
00003972: bf ff                 ld b32 $r15 D[$r15]
00003974: fe 49 01              mov $r9 $sp
00003977: 90 99 94              add b32 $r9 $r9 0x94
0000397a: 32 b3                 mov b8 $r3 $r11
0000397c: a0 9f                 st b32 D[$r9] $r15
0000397e: 89 30 03 00           mov $r9 0x330
00003982: 18 99 04              ld b8 $r9 D[$r9+0x4]
00003985: 32 c4                 mov b8 $r4 $r12
00003987: 33 99 00 7f 01        bra b8 $r9 0x0 e 0x3b06
0000398c: 89 00 05 00           mov $r9 0x500
00003990: a6 a9                 cmp b32 $r10 $r9
00003992: f5 1b 74 01           bra ne 0x3b06
00003996: bd b4                 clear b32 $r11
00003998: 0c 40                 mov $r12 0x40
0000399a: 8a 00 16 00           mov $r10 0x1600
0000399e: 7e d3 0e 00           lcall 0xed3
000039a2: bd b4                 clear b32 $r11
000039a4: 0c 4c                 mov $r12 0x4c
000039a6: fe 4a 01              mov $r10 $sp
000039a9: 90 aa 14              add b32 $r10 $r10 0x14
000039ac: 7e d3 0e 00           lcall 0xed3
000039b0: fe 4a 01              mov $r10 $sp
000039b3: bd b4                 clear b32 $r11
000039b5: 90 aa 60              add b32 $r10 $r10 0x60
000039b8: 0c 14                 mov $r12 0x14
000039ba: 7e d3 0e 00           lcall 0xed3
000039be: 33 30 00 14           bra b8 $r3 0x0 e 0x39d2
000039c2: fe 4a 01              mov $r10 $sp
000039c5: 8b 20 05 00           mov $r11 0x520
000039c9: 90 aa 74              add b32 $r10 $r10 0x74
000039cc: 0c 20                 mov $r12 0x20
000039ce: 7e 0c 0f 00           lcall 0xf0c
000039d2: bd b4               B clear b32 $r11
000039d4: 0c 20                 mov $r12 0x20
000039d6: 8a 20 05 00           mov $r10 0x520
000039da: 7e d3 0e 00           lcall 0xed3
000039de: 8a 30 03 00           mov $r10 0x330
000039e2: db 14 84 d7 17        mov $r11 0x17d78414
000039e7: 7e 65 62 00           lcall 0x6265
000039eb: b2 a0                 mov b32 $r0 $r10
000039ed: b3 ad 00 1b 01        bra b32 $r10 0x0 ne 0x3b08
000039f2: 8a 30 03 00           mov $r10 0x330
000039f6: 32 4b                 mov b8 $r11 $r4
000039f8: 7e b7 60 00           lcall 0x60b7
000039fc: b2 a0                 mov b32 $r0 $r10
000039fe: b3 ad 00 0a 01        bra b32 $r10 0x0 ne 0x3b08
00003a03: 8a 40 16 00           mov $r10 0x1640
00003a07: 7e 41 20 00           lcall 0x2041
00003a0b: b2 a0                 mov b32 $r0 $r10
00003a0d: b3 ad 00 a7 00        bra b32 $r10 0x0 ne 0x3ab4
00003a12: 8b 40 16 00           mov $r11 0x1640
00003a16: 0c 10                 mov $r12 0x10
00003a18: fe 41 01              mov $r1 $sp
00003a1b: 90 11 14              add b32 $r1 $r1 0x14
00003a1e: 90 1a 08              add b32 $r10 $r1 0x8
00003a21: 7e 0c 0f 00           lcall 0xf0c
00003a25: 09 02                 mov $r9 0x2
00003a27: a0 19                 st b32 D[$r1] $r9
00003a29: 09 10                 mov $r9 0x10
00003a2b: 42 00 01              mov $r2 0x100
00003a2e: b5 19 12              st b32 D[$r1+0x48] $r9
00003a31: b5 12 01              st b32 D[$r1+0x4] $r2
00003a34: 8a 30 03 00           mov $r10 0x330
00003a38: b2 1b                 mov b32 $r11 $r1
00003a3a: 7e b8 65 00           lcall 0x65b8
00003a3e: b2 a0                 mov b32 $r0 $r10
00003a40: b3 a4 00 74           bra b32 $r10 0x0 ne 0x3ab4
00003a44: 8f 00 05 00           mov $r15 0x500
00003a48: fe 49 01              mov $r9 $sp
00003a4b: 90 99 60              add b32 $r9 $r9 0x60
00003a4e: b5 9f 03              st b32 D[$r9+0xc] $r15
00003a51: 0f 01                 mov $r15 0x1
00003a53: b5 9a 04              st b32 D[$r9+0x10] $r10
00003a56: 20 9a                 st b8 D[$r9] $r10
00003a58: b5 9a 01              st b32 D[$r9+0x4] $r10
00003a5b: b5 92 02              st b32 D[$r9+0x8] $r2
00003a5e: b2 9c                 mov b32 $r12 $r9
00003a60: 35 9f 01              st b8 D[$r9+0x1] $r15
00003a63: 8a 30 03 00           mov $r10 0x330
00003a67: b2 1b                 mov b32 $r11 $r1
00003a69: 7e 47 65 00           lcall 0x6547
00003a6d: b2 a0                 mov b32 $r0 $r10
00003a6f: b3 a4 00 45           bra b32 $r10 0x0 ne 0x3ab4
00003a73: b2 1b                 mov b32 $r11 $r1
00003a75: 8a 30 03 00           mov $r10 0x330
00003a79: 8c 00 16 00           mov $r12 0x1600
00003a7d: 7e f8 62 00           lcall 0x62f8
00003a81: b2 a0                 mov b32 $r0 $r10
00003a83: b3 a4 00 31           bra b32 $r10 0x0 ne 0x3ab4
00003a87: 33 30 00 1f           bra b8 $r3 0x0 e 0x3aa6
00003a8b: fe 4b 01              mov $r11 $sp
00003a8e: 8a 00 16 00           mov $r10 0x1600
00003a92: 90 bb 74              add b32 $r11 $r11 0x74
00003a95: 0c 20                 mov $r12 0x20
00003a97: 7e 6c 82 00           lcall 0x826c
00003a9b: 33 a0 00 1d           bra b8 $r10 0x0 e 0x3ab8
00003a9f: 40 98 00              mov $r0 0x98
00003aa2: 3e b8 3a 00           lbra 0x3ab8
00003aa6: 8b 00 16 00         B mov $r11 0x1600
00003aaa: 0c 20                 mov $r12 0x20
00003aac: 8a 20 05 00           mov $r10 0x520
00003ab0: 3e c4 3a 00           lbra 0x3ac4
00003ab4: 33 30 00 14         B bra b8 $r3 0x0 e 0x3ac8
00003ab8: fe 4b 01            B mov $r11 $sp
00003abb: 8a 20 05 00           mov $r10 0x520
00003abf: 90 bb 74              add b32 $r11 $r11 0x74
00003ac2: 0c 20                 mov $r12 0x20
00003ac4: 7e 0c 0f 00         B lcall 0xf0c
00003ac8: 7e de 1e 00         B lcall 0x1ede
00003acc: 32 4b                 mov b8 $r11 $r4
00003ace: 8a 30 03 00           mov $r10 0x330
00003ad2: 7e 69 60 00           lcall 0x6069
00003ad6: b3 04 00 06           bra b32 $r0 0x0 ne 0x3adc
00003ada: b2 a0                 mov b32 $r0 $r10
00003adc: bd b4               B clear b32 $r11
00003ade: 0c 40                 mov $r12 0x40
00003ae0: 8a 00 16 00           mov $r10 0x1600
00003ae4: 7e d3 0e 00           lcall 0xed3
00003ae8: bd b4                 clear b32 $r11
00003aea: 0c 10                 mov $r12 0x10
00003aec: 8a 40 16 00           mov $r10 0x1640
00003af0: 7e d3 0e 00           lcall 0xed3
00003af4: fe 4a 01              mov $r10 $sp
00003af7: bd b4                 clear b32 $r11
00003af9: 0c 4c                 mov $r12 0x4c
00003afb: 90 aa 14              add b32 $r10 $r10 0x14
00003afe: 7e d3 0e 00           lcall 0xed3
00003b02: 3e 08 3b 00           lbra 0x3b08
00003b06: 00 01               B mov $r0 0x1
00003b08: fe 49 01            B mov $r9 $sp
00003b0b: 90 99 94              add b32 $r9 $r9 0x94
00003b0e: bf 9f                 ld b32 $r15 D[$r9]
00003b10: 89 40 61 00           mov $r9 0x6140
00003b14: bf 99                 ld b32 $r9 D[$r9]
00003b16: b2 0a                 mov b32 $r10 $r0
00003b18: a6 f9                 cmp b32 $r15 $r9
00003b1a: f4 0b 07              bra e 0x3b21
00003b1d: 7e 1b 81 00           lcall 0x811b
00003b21: fb 43 84 00         B mpopaddret $r4 0x84

00003b25: f4 30 dc           C  add $sp -0x24
00003b28: 89 40 61 00           mov $r9 0x6140
00003b2c: f9 82                 mpush $r8
00003b2e: bf 99                 ld b32 $r9 D[$r9]
00003b30: fe 4f 01              mov $r15 $sp
00003b33: 86 30 03 00           mov $r6 0x330
00003b37: 90 ff 44              add b32 $r15 $r15 0x44
00003b3a: a0 f9                 st b32 D[$r15] $r9
00003b3c: 18 69 04              ld b8 $r9 D[$r6+0x4]
00003b3f: 30 e1 27              st b8 D[$sp+0x27] $r14
00003b42: b2 a7                 mov b32 $r7 $r10
00003b44: b2 b3                 mov b32 $r3 $r11
00003b46: b2 c4                 mov b32 $r4 $r12
00003b48: b2 d5                 mov b32 $r5 $r13
00003b4a: 34 80 4c              ld b8 $r8 D[$sp+0x4c]
00003b4d: 33 99 00 f2 00        bra b8 $r9 0x0 e 0x3c3f
00003b52: b3 c9 00 ed 00        bra b32 $r12 0x0 e 0x3c3f
00003b57: b3 dd 20 e8 00        bra b32 $r13 0x20 ne 0x3c3f
00003b5c: bd b4                 clear b32 $r11
00003b5e: 0c 40                 mov $r12 0x40
00003b60: 8a 00 16 00           mov $r10 0x1600
00003b64: 7e d3 0e 00           lcall 0xed3
00003b68: bd b4                 clear b32 $r11
00003b6a: 0c 08                 mov $r12 0x8
00003b6c: fe 42 01              mov $r2 $sp
00003b6f: 90 22 28              add b32 $r2 $r2 0x28
00003b72: b2 2a                 mov b32 $r10 $r2
00003b74: 7e d3 0e 00           lcall 0xed3
00003b78: bd b4                 clear b32 $r11
00003b7a: 0c 14                 mov $r12 0x14
00003b7c: fe 41 01              mov $r1 $sp
00003b7f: 90 11 30              add b32 $r1 $r1 0x30
00003b82: b2 1a                 mov b32 $r10 $r1
00003b84: 7e d3 0e 00           lcall 0xed3
00003b88: b2 6a                 mov b32 $r10 $r6
00003b8a: db 14 84 d7 17        mov $r11 0x17d78414
00003b8f: 7e 65 62 00           lcall 0x6265
00003b93: b2 a0                 mov b32 $r0 $r10
00003b95: b3 ad 00 ac 00        bra b32 $r10 0x0 ne 0x3c41
00003b9a: b2 6a                 mov b32 $r10 $r6
00003b9c: 32 8b                 mov b8 $r11 $r8
00003b9e: 7e b7 60 00           lcall 0x60b7
00003ba2: b2 a0                 mov b32 $r0 $r10
00003ba4: b3 ad 00 9d 00        bra b32 $r10 0x0 ne 0x3c41
00003ba9: 09 02                 mov $r9 0x2
00003bab: b5 23 01              st b32 D[$r2+0x4] $r3
00003bae: a0 29                 st b32 D[$r2] $r9
00003bb0: b2 6a                 mov b32 $r10 $r6
00003bb2: b2 2b                 mov b32 $r11 $r2
00003bb4: 7e 5e 61 00           lcall 0x615e
00003bb8: b2 a0                 mov b32 $r0 $r10
00003bba: b3 a4 00 65           bra b32 $r10 0x0 ne 0x3c1f
00003bbe: b5 1a 04              st b32 D[$r1+0x10] $r10
00003bc1: b5 13 02              st b32 D[$r1+0x8] $r3
00003bc4: 20 1a                 st b8 D[$r1] $r10
00003bc6: b5 1a 01              st b32 D[$r1+0x4] $r10
00003bc9: b5 17 03              st b32 D[$r1+0xc] $r7
00003bcc: b2 1c                 mov b32 $r12 $r1
00003bce: 03 01                 mov $r3 0x1
00003bd0: b2 6a                 mov b32 $r10 $r6
00003bd2: 35 13 01              st b8 D[$r1+0x1] $r3
00003bd5: b2 2b                 mov b32 $r11 $r2
00003bd7: 7e 24 60 00           lcall 0x6024
00003bdb: b2 a0                 mov b32 $r0 $r10
00003bdd: b3 a4 00 42           bra b32 $r10 0x0 ne 0x3c1f
00003be1: b2 6a                 mov b32 $r10 $r6
00003be3: b2 2b                 mov b32 $r11 $r2
00003be5: 32 3d                 mov b8 $r13 $r3
00003be7: 8c 00 16 00           mov $r12 0x1600
00003beb: 7e 1f 5a 00           lcall 0x5a1f
00003bef: b2 a0                 mov b32 $r0 $r10
00003bf1: b3 a4 00 2e           bra b32 $r10 0x0 ne 0x3c1f
00003bf5: 34 90 27              ld b8 $r9 D[$sp+0x27]
00003bf8: 33 90 00 1b           bra b8 $r9 0x0 e 0x3c13
00003bfc: b2 4b                 mov b32 $r11 $r4
00003bfe: b2 5c                 mov b32 $r12 $r5
00003c00: 8a 00 16 00           mov $r10 0x1600
00003c04: 7e 6c 82 00           lcall 0x826c
00003c08: 33 a0 00 17           bra b8 $r10 0x0 e 0x3c1f
00003c0c: 40 a4 00              mov $r0 0xa4
00003c0f: 3e 1f 3c 00           lbra 0x3c1f
00003c13: b2 4a               B mov b32 $r10 $r4
00003c15: b2 5c                 mov b32 $r12 $r5
00003c17: 8b 00 16 00           mov $r11 0x1600
00003c1b: 7e 0c 0f 00           lcall 0xf0c
00003c1f: 32 8b               B mov b8 $r11 $r8
00003c21: 8a 30 03 00           mov $r10 0x330
00003c25: 7e 69 60 00           lcall 0x6069
00003c29: b3 04 00 06           bra b32 $r0 0x0 ne 0x3c2f
00003c2d: b2 a0                 mov b32 $r0 $r10
00003c2f: bd b4               B clear b32 $r11
00003c31: 0c 40                 mov $r12 0x40
00003c33: 8a 00 16 00           mov $r10 0x1600
00003c37: 7e d3 0e 00           lcall 0xed3
00003c3b: 3e 41 3c 00           lbra 0x3c41
00003c3f: 00 01               B mov $r0 0x1
00003c41: fe 49 01            B mov $r9 $sp
00003c44: 90 99 44              add b32 $r9 $r9 0x44
00003c47: bf 9f                 ld b32 $r15 D[$r9]
00003c49: 89 40 61 00           mov $r9 0x6140
00003c4d: bf 99                 ld b32 $r9 D[$r9]
00003c4f: b2 0a                 mov b32 $r10 $r0
00003c51: a6 f9                 cmp b32 $r15 $r9
00003c53: f4 0b 07              bra e 0x3c5a
00003c56: 7e 1b 81 00           lcall 0x811b
00003c5a: fb 85 24            B mpopaddret $r8 0x24

00003c5d: f5 30 78 ff        C  add $sp -0x88
00003c61: 89 40 61 00           mov $r9 0x6140
00003c65: f9 82                 mpush $r8
00003c67: bf 99                 ld b32 $r9 D[$r9]
00003c69: f4 30 f0              add $sp -0x10
00003c6c: fe 4f 01              mov $r15 $sp
00003c6f: 90 ff b8              add b32 $r15 $r15 0xb8
00003c72: a0 f9                 st b32 D[$r15] $r9
00003c74: 30 c1 36              st b8 D[$sp+0x36] $r12
00003c77: 89 00 05 00           mov $r9 0x500
00003c7b: a6 a9                 cmp b32 $r10 $r9
00003c7d: f5 1b 22 07           bra ne 0x439f
00003c81: 89 00 04 00           mov $r9 0x400
00003c85: a6 b9                 cmp b32 $r11 $r9
00003c87: f5 1b 18 07           bra ne 0x439f
00003c8b: 98 a9 28              ld b32 $r9 D[$r10+0xa0]
00003c8e: 98 a2 04              ld b32 $r2 D[$r10+0x10]
00003c91: 98 a3 05              ld b32 $r3 D[$r10+0x14]
00003c94: b0 31 0f              st b32 D[$sp+0x3c] $r3
00003c97: b0 21 0e              st b32 D[$sp+0x38] $r2
00003c9a: 98 b2 1c              ld b32 $r2 D[$r11+0x70]
00003c9d: 98 b3 1d              ld b32 $r3 D[$r11+0x74]
00003ca0: f0 94 01              and $r9 0x1
00003ca3: 98 be 2a              ld b32 $r14 D[$r11+0xa8]
00003ca6: 98 bf 2b              ld b32 $r15 D[$r11+0xac]
00003ca9: 30 91 37              st b8 D[$sp+0x37] $r9
00003cac: b0 31 11              st b32 D[$sp+0x44] $r3
00003caf: b0 21 10              st b32 D[$sp+0x40] $r2
00003cb2: bc e2 62              sub b32 $r6 $r14 $r2
00003cb5: bc f3 73              sbb b32 $r7 $r15 $r3
00003cb8: 34 30 37              ld b8 $r3 D[$sp+0x37]
00003cbb: 30 c6 00              cmp b8 $r12 0x0
00003cbe: f0 dc 0b              xbit $r13 $flags z
00003cc1: f0 d6 01              xor $r13 0x1
00003cc4: 09 05                 mov $r9 0x5
00003cc6: 3b 9d 02              sub b8 $r9 $r13
00003cc9: 30 91 4b              st b8 D[$sp+0x4b] $r9
00003ccc: 33 30 00 16           bra b8 $r3 0x0 e 0x3ce2
00003cd0: 89 10 03 00           mov $r9 0x310
00003cd4: 8a 30 03 00           mov $r10 0x330
00003cd8: b0 91 13              st b32 D[$sp+0x4c] $r9
00003cdb: b0 a1 14              st b32 D[$sp+0x50] $r10
00003cde: 3e f2 3c 00           lbra 0x3cf2
00003ce2: fe 4b 01            B mov $r11 $sp
00003ce5: 8c 60 03 00           mov $r12 0x360
00003ce9: 90 bb 74              add b32 $r11 $r11 0x74
00003cec: b0 c1 14              st b32 D[$sp+0x50] $r12
00003cef: b0 b1 13              st b32 D[$sp+0x4c] $r11
00003cf2: bd b4               B clear b32 $r11
00003cf4: 4c 00 10              mov $r12 0x1000
00003cf7: 8a 00 06 00           mov $r10 0x600
00003cfb: 7e d3 0e 00           lcall 0xed3
00003cff: bd b4                 clear b32 $r11
00003d01: 0c 40                 mov $r12 0x40
00003d03: 8a 00 16 00           mov $r10 0x1600
00003d07: 7e d3 0e 00           lcall 0xed3
00003d0b: bd b4                 clear b32 $r11
00003d0d: 4c 0c 04              mov $r12 0x40c
00003d10: 8a 00 5d 00           mov $r10 0x5d00
00003d14: 7e d3 0e 00           lcall 0xed3
00003d18: bd b4                 clear b32 $r11
00003d1a: 0c 08                 mov $r12 0x8
00003d1c: fe 4a 01              mov $r10 $sp
00003d1f: 90 aa 9c              add b32 $r10 $r10 0x9c
00003d22: 7e d3 0e 00           lcall 0xed3
00003d26: bd b4                 clear b32 $r11
00003d28: 0c 10                 mov $r12 0x10
00003d2a: fe 4a 01              mov $r10 $sp
00003d2d: 90 aa 74              add b32 $r10 $r10 0x74
00003d30: 7e d3 0e 00           lcall 0xed3
00003d34: bd b4                 clear b32 $r11
00003d36: 0c 08                 mov $r12 0x8
00003d38: fe 4a 01              mov $r10 $sp
00003d3b: 90 aa 94              add b32 $r10 $r10 0x94
00003d3e: 7e d3 0e 00           lcall 0xed3
00003d42: bd b4                 clear b32 $r11
00003d44: 0c 14                 mov $r12 0x14
00003d46: fe 4a 01              mov $r10 $sp
00003d49: 90 aa a4              add b32 $r10 $r10 0xa4
00003d4c: 7e d3 0e 00           lcall 0xed3
00003d50: 7e b3 1d 00           lcall 0x1db3
00003d54: b4 d0 10              ld b32 $r13 D[$sp+0x40]
00003d57: b0 61 1c              st b32 D[$sp+0x70] $r6
00003d5a: b2 69                 mov b32 $r9 $r6
00003d5c: fd 9d 05              or $r9 $r13
00003d5f: f1 94 ff 0f           and $r9 0xfff
00003d63: f5 1b 42 06           bra ne 0x43a5
00003d67: b3 74 00 0c           bra b32 $r7 0x0 ne 0x3d73
00003d6b: b1 66 ff 1f           cmp b32 $r6 0x1fff
00003d6f: f5 0d 36 06           bra be 0x43a5
00003d73: 8f 00 05 00         B mov $r15 0x500
00003d77: 98 f9 07              ld b32 $r9 D[$r15+0x1c]
00003d7a: a6 97                 cmp b32 $r9 $r7
00003d7c: f4 08 0e              bra b 0x3d8a
00003d7f: f4 1b 12              bra ne 0x3d91
00003d82: 98 f9 06              ld b32 $r9 D[$r15+0x18]
00003d85: a6 96                 cmp b32 $r9 $r6
00003d87: f4 18 0a              bra ae 0x3d91
00003d8a: 42 96 00            B mov $r2 0x96
00003d8d: 3e a7 43 00           lbra 0x43a7
00003d91: 34 e0 36            B ld b8 $r14 D[$sp+0x36]
00003d94: 33 e4 00 14           bra b8 $r14 0x0 ne 0x3da8
00003d98: 81 00 04 00           mov $r1 0x400
00003d9c: 98 10 12              ld b32 $r0 D[$r1+0x48]
00003d9f: b3 09 00 5a 02        bra b32 $r0 0x0 e 0x3ff9
00003da4: 3e 2a 3f 00           lbra 0x3f2a
00003da8: bd b4               B clear b32 $r11
00003daa: 0c 40                 mov $r12 0x40
00003dac: 8a 00 16 00           mov $r10 0x1600
00003db0: 7e d3 0e 00           lcall 0xed3
00003db4: 8a 60 05 00           mov $r10 0x560
00003db8: 8b 00 16 00           mov $r11 0x1600
00003dbc: 0c 20                 mov $r12 0x20
00003dbe: 7e 6c 82 00           lcall 0x826c
00003dc2: 33 a9 00 58 06        bra b8 $r10 0x0 e 0x441a
00003dc7: 89 00 04 00           mov $r9 0x400
00003dcb: 98 91 12              ld b32 $r1 D[$r9+0x48]
00003dce: fe 40 01              mov $r0 $sp
00003dd1: 90 00 8c              add b32 $r0 $r0 0x8c
00003dd4: b0 01 00              st b32 D[$sp] $r0
00003dd7: bd 94                 clear b32 $r9
00003dd9: b5 09 01              st b32 D[$r0+0x4] $r9
00003ddc: a0 09                 st b32 D[$r0] $r9
00003dde: 92 1a 00              sub b32 $r10 $r1 0x0
00003de1: bd b4                 clear b32 $r11
00003de3: b0 b1 1b              st b32 D[$sp+0x6c] $r11
00003de6: b0 a1 1a              st b32 D[$sp+0x68] $r10
00003de9: b4 40 1a              ld b32 $r4 D[$sp+0x68]
00003dec: 89 00 05 00           mov $r9 0x500
00003df0: 98 92 04              ld b32 $r2 D[$r9+0x10]
00003df3: 98 93 05              ld b32 $r3 D[$r9+0x14]
00003df6: 8e 20 03 00           mov $r14 0x320
00003dfa: b0 31 19              st b32 D[$sp+0x64] $r3
00003dfd: b0 21 18              st b32 D[$sp+0x60] $r2
00003e00: bd 54                 clear b32 $r5
00003e02: 43 00 f0              mov $r3 -0x1000
00003e05: b4 a0 18              ld b32 $r10 D[$sp+0x60]
00003e08: b4 b0 19              ld b32 $r11 D[$sp+0x64]
00003e0b: fd 43 04              and $r4 $r3
00003e0e: b2 5d                 mov b32 $r13 $r5
00003e10: b2 4c                 mov b32 $r12 $r4
00003e12: 7e 1a 1a 00           lcall 0x1a1a
00003e16: b2 a2                 mov b32 $r2 $r10
00003e18: b3 ad 00 8f 05        bra b32 $r10 0x0 ne 0x43a7
00003e1d: 98 0e 01              ld b32 $r14 D[$r0+0x4]
00003e20: bf 0f                 ld b32 $r15 D[$r0]
00003e22: 8b 20 03 00           mov $r11 0x320
00003e26: b0 b1 01              st b32 D[$sp+0x4] $r11
00003e29: 8d 00 03 00           mov $r13 0x300
00003e2d: 95 e9 08              shr b32 $r9 $r14 0x8
00003e30: c4 fc ff              and $r12 $r15 0xff
00003e33: b5 d9 09              st b32 D[$r13+0x24] $r9
00003e36: b6 e4 18              shl b32 $r14 0x18
00003e39: b6 f5 08              shr b32 $r15 0x8
00003e3c: fd fe 05              or $r15 $r14
00003e3f: b5 df 08              st b32 D[$r13+0x20] $r15
00003e42: 0e 01                 mov $r14 0x1
00003e44: 8a 00 06 00           mov $r10 0x600
00003e48: b0 e1 00              st b32 D[$sp] $r14
00003e4b: 3d b4                 clear b8 $r11
00003e4d: 4d 00 10              mov $r13 0x1000
00003e50: 7e 5b 05 00           lcall 0x55b
00003e54: b3 af 00 10 d0 00     bra b32 $r10 0x1000 ne 0x3f24
00003e5a: b8 19 0c 04 00        add b32 $r9 $r1 0x40c
00003e5f: b4 c0 1a              ld b32 $r12 D[$sp+0x68]
00003e62: b4 d0 1b              ld b32 $r13 D[$sp+0x6c]
00003e65: fd 93 04              and $r9 $r3
00003e68: bb c4 02              sub b32 $r12 $r4
00003e6b: bb d5 03              sbb b32 $r13 $r5
00003e6e: a6 25                 cmp b32 $r2 $r5
00003e70: f4 1b 08              bra ne 0x3e78
00003e73: a6 94                 cmp b32 $r9 $r4
00003e75: f4 0c 0c              bra a 0x3e81
00003e78: bd 14               B clear b32 $r1
00003e7a: 40 0c 04              mov $r0 0x40c
00003e7d: 3e 8b 3e 00           lbra 0x3e8b
00003e81: bd f4               B clear b32 $r15
00003e83: b2 ae                 mov b32 $r14 $r10
00003e85: bc ec 02              sub b32 $r0 $r14 $r12
00003e88: bc fd 13              sbb b32 $r1 $r15 $r13
00003e8b: 8e 00 06 00         B mov $r14 0x600
00003e8f: 8a 00 5d 00           mov $r10 0x5d00
00003e93: bc ce b0              add b32 $r11 $r12 $r14
00003e96: b2 0c                 mov b32 $r12 $r0
00003e98: 7e 0c 0f 00           lcall 0xf0c
00003e9c: b3 1d 00 3c 05        bra b32 $r1 0x0 ne 0x43d8
00003ea1: b1 06 0b 04           cmp b32 $r0 0x40b
00003ea5: f5 0c 33 05           bra a 0x43d8
00003ea9: b8 4c 00 10 00        add b32 $r12 $r4 0x1000
00003eae: 91 5d 00              adc b32 $r13 $r5 0x0
00003eb1: b4 a0 18              ld b32 $r10 D[$sp+0x60]
00003eb4: b4 b0 19              ld b32 $r11 D[$sp+0x64]
00003eb7: fe 44 01              mov $r4 $sp
00003eba: 8e 20 03 00           mov $r14 0x320
00003ebe: 90 44 8c              add b32 $r4 $r4 0x8c
00003ec1: b0 41 00              st b32 D[$sp] $r4
00003ec4: 7e 1a 1a 00           lcall 0x1a1a
00003ec8: b2 a2                 mov b32 $r2 $r10
00003eca: b3 ad 00 dd 04        bra b32 $r10 0x0 ne 0x43a7
00003ecf: 98 4d 01              ld b32 $r13 D[$r4+0x4]
00003ed2: bf 4f                 ld b32 $r15 D[$r4]
00003ed4: 82 20 03 00           mov $r2 0x320
00003ed8: b0 21 01              st b32 D[$sp+0x4] $r2
00003edb: 8b 00 03 00           mov $r11 0x300
00003edf: 95 d9 08              shr b32 $r9 $r13 0x8
00003ee2: b5 b9 09              st b32 D[$r11+0x24] $r9
00003ee5: b6 d4 18              shl b32 $r13 0x18
00003ee8: c4 fc ff              and $r12 $r15 0xff
00003eeb: 0e 01                 mov $r14 0x1
00003eed: b6 f5 08              shr b32 $r15 0x8
00003ef0: b0 e1 00              st b32 D[$sp] $r14
00003ef3: fd fd 05              or $r15 $r13
00003ef6: 8a 00 06 00           mov $r10 0x600
00003efa: b5 bf 08              st b32 D[$r11+0x20] $r15
00003efd: 4d 00 10              mov $r13 0x1000
00003f00: 3d b4                 clear b8 $r11
00003f02: 7e 5b 05 00           lcall 0x55b
00003f06: b3 ae 00 10 1e        bra b32 $r10 0x1000 ne 0x3f24
00003f0b: 89 00 5d 00           mov $r9 0x5d00
00003f0f: 4c 0c 04              mov $r12 0x40c
00003f12: bc 09 a0              add b32 $r10 $r0 $r9
00003f15: bb c0 02              sub b32 $r12 $r0
00003f18: 8b 00 06 00           mov $r11 0x600
00003f1c: 7e 0c 0f 00           lcall 0xf0c
00003f20: 3e d8 43 00           lbra 0x43d8
00003f24: 02 02               B mov $r2 0x2
00003f26: 3e a7 43 00           lbra 0x43a7
00003f2a: fe 49 01            B mov $r9 $sp
00003f2d: 90 99 84              add b32 $r9 $r9 0x84
00003f30: 42 0c 04              mov $r2 0x40c
00003f33: a0 90                 st b32 D[$r9] $r0
00003f35: b2 9b                 mov b32 $r11 $r9
00003f37: b5 92 01              st b32 D[$r9+0x4] $r2
00003f3a: b2 1a                 mov b32 $r10 $r1
00003f3c: 7e 82 87 00           lcall 0x8782
00003f40: b3 ad 00 b9 00        bra b32 $r10 0x0 ne 0x3ff9
00003f45: 98 1c 1c              ld b32 $r12 D[$r1+0x70]
00003f48: 98 1d 1d              ld b32 $r13 D[$r1+0x74]
00003f4b: 8a 10 03 00           mov $r10 0x310
00003f4f: 92 0e 00              sub b32 $r14 $r0 0x0
00003f52: bd f4                 clear b32 $r15
00003f54: b0 a1 01              st b32 D[$sp+0x4] $r10
00003f57: bc ec e0              add b32 $r14 $r14 $r12
00003f5a: bc fd f1              adc b32 $r15 $r15 $r13
00003f5d: 94 fb 18              shl b32 $r11 $r15 0x18
00003f60: 95 e9 08              shr b32 $r9 $r14 0x8
00003f63: fd 9b 05              or $r9 $r11
00003f66: 8a 00 03 00           mov $r10 0x300
00003f6a: b5 a9 04              st b32 D[$r10+0x10] $r9
00003f6d: 95 f9 08              shr b32 $r9 $r15 0x8
00003f70: b5 a9 05              st b32 D[$r10+0x14] $r9
00003f73: c4 ec ff              and $r12 $r14 0xff
00003f76: b2 2d                 mov b32 $r13 $r2
00003f78: 0e 01                 mov $r14 0x1
00003f7a: 8a 00 5d 00           mov $r10 0x5d00
00003f7e: b0 e1 00              st b32 D[$sp] $r14
00003f81: 3d b4                 clear b8 $r11
00003f83: 02 02                 mov $r2 0x2
00003f85: 7e 5b 05 00           lcall 0x55b
00003f89: b3 af 0c 04 1e 04     bra b32 $r10 0x40c ne 0x43a7
00003f8f: 3e f0 43 00           lbra 0x43f0
00003f93: 98 e3 02            B ld b32 $r3 D[$r14+0x8]
00003f96: 42 9d 00              mov $r2 0x9d
00003f99: b1 36 80 00           cmp b32 $r3 0x80
00003f9d: f5 0c 0a 04           bra a 0x43a7
00003fa1: b3 39 00 58 00        bra b32 $r3 0x0 e 0x3ff9
00003fa6: 81 0c 5d 00           mov $r1 0x5d0c
00003faa: bd 04                 clear b32 $r0
00003fac: bd 44                 clear b32 $r4
00003fae: 8c 0c 5d 00         B mov $r12 0x5d0c
00003fb2: 94 0b 03              shl b32 $r11 $r0 0x3
00003fb5: 8a 00 04 00           mov $r10 0x400
00003fb9: bc bc b0              add b32 $r11 $r11 $r12
00003fbc: 7e 82 87 00           lcall 0x8782
00003fc0: b2 a2                 mov b32 $r2 $r10
00003fc2: b3 ad 00 e5 03        bra b32 $r10 0x0 ne 0x43a7
00003fc7: bf 1e                 ld b32 $r14 D[$r1]
00003fc9: c4 e9 3f              and $r9 $r14 0x3f
00003fcc: f5 1b 47 04           bra ne 0x4413
00003fd0: 98 1f 01              ld b32 $r15 D[$r1+0x4]
00003fd3: c4 f9 3f              and $r9 $r15 0x3f
00003fd6: f5 1b 3d 04           bra ne 0x4413
00003fda: b0 f6 3f              cmp b32 $r15 0x3f
00003fdd: f5 0d 36 04           bra be 0x4413
00003fe1: 90 11 08              add b32 $r1 $r1 0x8
00003fe4: a6 e4                 cmp b32 $r14 $r4
00003fe6: f5 08 2d 04           bra b 0x4413
00003fea: bc fe 40              add b32 $r4 $r15 $r14
00003fed: 90 00 01              add b32 $r0 $r0 0x1
00003ff0: a6 03                 cmp b32 $r0 $r3
00003ff2: f4 08 bc              bra b 0x3fae
00003ff5: 3e 28 44 00           lbra 0x4428
00003ff9: bd b4               B clear b32 $r11
00003ffb: 0c 20                 mov $r12 0x20
00003ffd: 8a 60 05 00           mov $r10 0x560
00004001: 7e d3 0e 00           lcall 0xed3
00004005: 3e 1a 44 00           lbra 0x441a
00004009: 89 00 5d 00         B mov $r9 0x5d00
0000400d: 98 99 02              ld b32 $r9 D[$r9+0x8]
00004010: 88 0c 5d 00           mov $r8 0x5d0c
00004014: 8d 04 5d 00           mov $r13 0x5d04
00004018: 00 01                 mov $r0 0x1
0000401a: b6 94 03              shl b32 $r9 0x3
0000401d: b0 81 16              st b32 D[$sp+0x58] $r8
00004020: bc 9d 90              add b32 $r9 $r9 $r13
00004023: b0 91 17              st b32 D[$sp+0x5c] $r9
00004026: 34 e0 37            B ld b8 $r14 D[$sp+0x37]
00004029: 33 e0 00 0d           bra b8 $r14 0x0 e 0x4036
0000402d: 3d f4                 clear b8 $r15
0000402f: 30 f1 57              st b8 D[$sp+0x57] $r15
00004032: 3e 5e 40 00           lbra 0x405e
00004036: b4 e0 13            B ld b32 $r14 D[$sp+0x4c]
00004039: fe 49 01              mov $r9 $sp
0000403c: 90 99 9c              add b32 $r9 $r9 0x9c
0000403f: b4 a0 10              ld b32 $r10 D[$sp+0x40]
00004042: b4 b0 11              ld b32 $r11 D[$sp+0x44]
00004045: b0 91 00              st b32 D[$sp] $r9
00004048: bc 6a c0              add b32 $r12 $r6 $r10
0000404b: bc 7b d1              adc b32 $r13 $r7 $r11
0000404e: 7e cc 44 00           lcall 0x44cc
00004052: b2 a2                 mov b32 $r2 $r10
00004054: b3 ad 00 21 03        bra b32 $r10 0x0 ne 0x4375
00004059: 02 01                 mov $r2 0x1
0000405b: 30 21 57              st b8 D[$sp+0x57] $r2
0000405e: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
00004061: db 14 84 d7 17        mov $r11 0x17d78414
00004066: 7e 65 62 00           lcall 0x6265
0000406a: b2 a2                 mov b32 $r2 $r10
0000406c: b3 ad 00 f2 02        bra b32 $r10 0x0 ne 0x435e
00004071: b4 a0 14              ld b32 $r10 D[$sp+0x50]
00004074: 34 b0 4b              ld b8 $r11 D[$sp+0x4b]
00004077: 7e b7 60 00           lcall 0x60b7
0000407b: b2 a2                 mov b32 $r2 $r10
0000407d: b3 ad 00 e1 02        bra b32 $r10 0x0 ne 0x435e
00004082: b4 30 1c              ld b32 $r3 D[$sp+0x70]
00004085: fe 4f 01              mov $r15 $sp
00004088: 09 02                 mov $r9 0x2
0000408a: 90 ff 94              add b32 $r15 $r15 0x94
0000408d: b5 f3 01              st b32 D[$r15+0x4] $r3
00004090: a0 f9                 st b32 D[$r15] $r9
00004092: 33 00 00 32           bra b8 $r0 0x0 e 0x40c4
00004096: 89 00 5d 00           mov $r9 0x5d00
0000409a: 98 99 02              ld b32 $r9 D[$r9+0x8]
0000409d: 8f 10 5d 00           mov $r15 0x5d10
000040a1: b4 d0 1c              ld b32 $r13 D[$sp+0x70]
000040a4: 94 9e 03              shl b32 $r14 $r9 0x3
000040a7: bc ef e0              add b32 $r14 $r14 $r15
000040aa: 3e b6 40 00           lbra 0x40b6
000040ae: bf f9               B ld b32 $r9 D[$r15]
000040b0: 90 ff 08              add b32 $r15 $r15 0x8
000040b3: bb d9 02              sub b32 $r13 $r9
000040b6: a6 fe               B cmp b32 $r15 $r14
000040b8: f4 1b f6              bra ne 0x40ae
000040bb: fe 49 01              mov $r9 $sp
000040be: 90 99 94              add b32 $r9 $r9 0x94
000040c1: b5 9d 01              st b32 D[$r9+0x4] $r13
000040c4: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
000040c7: fe 40 01              mov $r0 $sp
000040ca: 90 00 94              add b32 $r0 $r0 0x94
000040cd: b2 0b                 mov b32 $r11 $r0
000040cf: 7e 5e 61 00           lcall 0x615e
000040d3: b2 a2                 mov b32 $r2 $r10
000040d5: b3 ad 00 ef 02        bra b32 $r10 0x0 ne 0x43c4
000040da: 0f 02                 mov $r15 0x2
000040dc: fe 49 01              mov $r9 $sp
000040df: 90 99 a4              add b32 $r9 $r9 0xa4
000040e2: 20 9f                 st b8 D[$r9] $r15
000040e4: 0f 01                 mov $r15 0x1
000040e6: 35 9f 01              st b8 D[$r9+0x1] $r15
000040e9: b4 a0 13              ld b32 $r10 D[$sp+0x4c]
000040ec: bd 04                 clear b32 $r0
000040ee: bd 44                 clear b32 $r4
000040f0: bd 14                 clear b32 $r1
000040f2: 98 aa 02              ld b32 $r10 D[$r10+0x8]
000040f5: bd 54                 clear b32 $r5
000040f7: b5 92 02              st b32 D[$r9+0x8] $r2
000040fa: b5 9a 01              st b32 D[$r9+0x4] $r10
000040fd: 3e c4 42 00           lbra 0x42c4
00004101: b3 80 00 4f         B bra b32 $r8 0x0 e 0x4150
00004105: bf 8d                 ld b32 $r13 D[$r8]
00004107: bd b4                 clear b32 $r11
00004109: a6 b1                 cmp b32 $r11 $r1
0000410b: f4 1b 08              bra ne 0x4113
0000410e: a6 d0                 cmp b32 $r13 $r0
00004110: f4 0c 40              bra a 0x4150
00004113: 98 89 01            B ld b32 $r9 D[$r8+0x4]
00004116: b8 0e 00 10 00        add b32 $r14 $r0 0x1000
0000411b: 91 1f 00              adc b32 $r15 $r1 0x0
0000411e: bc d9 90              add b32 $r9 $r13 $r9
00004121: b0 f6 00              cmp b32 $r15 0x0
00004124: f4 0c 17              bra a 0x413b
00004127: f4 1b 08              bra ne 0x412f
0000412a: a6 e9                 cmp b32 $r14 $r9
0000412c: f4 0c 0f              bra a 0x413b
0000412f: 4c 00 f0            B mov $r12 -0x1000
00004132: bd 14                 clear b32 $r1
00004134: ff 9c 04              and $r0 $r9 $r12
00004137: 3e c4 42 00           lbra 0x42c4
0000413b: b4 d0 17            B ld b32 $r13 D[$sp+0x5c]
0000413e: a6 8d                 cmp b32 $r8 $r13
00004140: f4 1b 09              bra ne 0x4149
00004143: bd 84                 clear b32 $r8
00004145: 3e c4 42 00           lbra 0x42c4
00004149: 90 88 08            B add b32 $r8 $r8 0x8
0000414c: 3e c4 42 00           lbra 0x42c4
00004150: fe 4e 01            B mov $r14 $sp
00004153: 90 ee 8c              add b32 $r14 $r14 0x8c
00004156: b4 a0 0e              ld b32 $r10 D[$sp+0x38]
00004159: b4 b0 0f              ld b32 $r11 D[$sp+0x3c]
0000415c: b0 e1 00              st b32 D[$sp] $r14
0000415f: b2 1d                 mov b32 $r13 $r1
00004161: b2 0c                 mov b32 $r12 $r0
00004163: 8e 20 03 00           mov $r14 0x320
00004167: 7e 1a 1a 00           lcall 0x1a1a
0000416b: b2 a2                 mov b32 $r2 $r10
0000416d: b3 ad 00 57 02        bra b32 $r10 0x0 ne 0x43c4
00004172: 34 20 36              ld b8 $r2 D[$sp+0x36]
00004175: 4f 00 10              mov $r15 0x1000
00004178: b0 f1 00              st b32 D[$sp] $r15
0000417b: b4 e0 10              ld b32 $r14 D[$sp+0x40]
0000417e: b4 f0 11              ld b32 $r15 D[$sp+0x44]
00004181: 30 26 00              cmp b8 $r2 0x0
00004184: f0 9c 0b              xbit $r9 $flags z
00004187: b0 91 01              st b32 D[$sp+0x4] $r9
0000418a: 89 10 03 00           mov $r9 0x310
0000418e: bc 0e c0              add b32 $r12 $r0 $r14
00004191: bc 1f d1              adc b32 $r13 $r1 $r15
00004194: 83 20 03 00           mov $r3 0x320
00004198: b0 91 03              st b32 D[$sp+0xc] $r9
0000419b: b0 31 02              st b32 D[$sp+0x8] $r3
0000419e: b4 a0 23              ld b32 $r10 D[$sp+0x8c]
000041a1: b4 b0 24              ld b32 $r11 D[$sp+0x90]
000041a4: 8e 00 06 00           mov $r14 0x600
000041a8: 7e 89 06 00           lcall 0x689
000041ac: b2 a2                 mov b32 $r2 $r10
000041ae: b3 ad 00 16 02        bra b32 $r10 0x0 ne 0x43c4
000041b3: b8 00 00 10 00        add b32 $r0 $r0 0x1000
000041b8: 91 11 00              adc b32 $r1 $r1 0x0
000041bb: a6 75                 cmp b32 $r7 $r5
000041bd: f5 0c 0e 00           bra a 0x41cb
000041c1: f5 1b 03 01           bra ne 0x42c4
000041c5: a6 64                 cmp b32 $r6 $r4
000041c7: f5 0d fd 00           bra be 0x42c4
000041cb: b4 f0 16            B ld b32 $r15 D[$sp+0x58]
000041ce: b3 f0 00 4d           bra b32 $r15 0x0 e 0x421b
000041d2: bf f9                 ld b32 $r9 D[$r15]
000041d4: b0 56 00              cmp b32 $r5 0x0
000041d7: f4 0c 0b              bra a 0x41e2
000041da: f4 1b 0e              bra ne 0x41e8
000041dd: a6 49                 cmp b32 $r4 $r9
000041df: f4 0d 09              bra be 0x41e8
000041e2: 02 01               B mov $r2 0x1
000041e4: 3e c4 43 00           lbra 0x43c4
000041e8: bc 94 e2            B sub b32 $r14 $r9 $r4
000041eb: b3 e4 00 36           bra b32 $r14 0x0 ne 0x4221
000041ef: b4 20 16              ld b32 $r2 D[$sp+0x58]
000041f2: b4 30 17              ld b32 $r3 D[$sp+0x5c]
000041f5: 98 2e 01              ld b32 $r14 D[$r2+0x4]
000041f8: bd f4                 clear b32 $r15
000041fa: bc 4e 40              add b32 $r4 $r4 $r14
000041fd: bc 5f 51              adc b32 $r5 $r5 $r15
00004200: a6 23                 cmp b32 $r2 $r3
00004202: f4 1b 0c              bra ne 0x420e
00004205: bd 94                 clear b32 $r9
00004207: b0 91 16              st b32 D[$sp+0x58] $r9
0000420a: 3e c4 42 00           lbra 0x42c4
0000420e: b4 a0 16            B ld b32 $r10 D[$sp+0x58]
00004211: 90 aa 08              add b32 $r10 $r10 0x8
00004214: b0 a1 16              st b32 D[$sp+0x58] $r10
00004217: 3e c4 42 00           lbra 0x42c4
0000421b: b4 e0 1c            B ld b32 $r14 D[$sp+0x70]
0000421e: bb e4 02              sub b32 $r14 $r4
00004221: b2 e3               B mov b32 $r3 $r14
00004223: 8b 00 00 10           mov $r11 0x100000
00004227: a6 eb                 cmp b32 $r14 $r11
00004229: f4 0d 05              bra be 0x422e
0000422c: b2 b3                 mov b32 $r3 $r11
0000422e: 34 c0 36            B ld b8 $r12 D[$sp+0x36]
00004231: 33 c0 00 1d           bra b8 $r12 0x0 e 0x424e
00004235: 92 3e 00              sub b32 $r14 $r3 0x0
00004238: bd f4                 clear b32 $r15
0000423a: bc e4 e0              add b32 $r14 $r14 $r4
0000423d: bc f5 f1              adc b32 $r15 $r15 $r5
00004240: a6 f1                 cmp b32 $r15 $r1
00004242: f5 0c 82 00           bra a 0x42c4
00004246: f4 1b 08              bra ne 0x424e
00004249: a6 e0                 cmp b32 $r14 $r0
0000424b: f4 0c 79              bra a 0x42c4
0000424e: b4 90 2b            B ld b32 $r9 D[$sp+0xac]
00004251: b3 90 00 39           bra b32 $r9 0x0 e 0x428a
00004255: a6 71                 cmp b32 $r7 $r1
00004257: f4 0c 0b              bra a 0x4262
0000425a: f4 1b 13              bra ne 0x426d
0000425d: a6 60                 cmp b32 $r6 $r0
0000425f: f4 0d 0e              bra be 0x426d
00004262: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
00004265: 7e e9 59 00           lcall 0x59e9
00004269: 33 a0 00 5b           bra b8 $r10 0x0 e 0x42c4
0000426d: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
00004270: fe 4b 01              mov $r11 $sp
00004273: fe 4c 01              mov $r12 $sp
00004276: 90 bb 94              add b32 $r11 $r11 0x94
00004279: 90 cc a4              add b32 $r12 $r12 0xa4
0000427c: 7e 20 59 00           lcall 0x5920
00004280: b2 a2                 mov b32 $r2 $r10
00004282: b3 ad 00 42 01        bra b32 $r10 0x0 ne 0x43c4
00004287: 30 a1 a5              st b8 D[$sp+0xa5] $r10
0000428a: b4 a0 10            B ld b32 $r10 D[$sp+0x40]
0000428d: b4 b0 11              ld b32 $r11 D[$sp+0x44]
00004290: bc 4a e0              add b32 $r14 $r4 $r10
00004293: bc 5b f1              adc b32 $r15 $r5 $r11
00004296: b4 a0 14              ld b32 $r10 D[$sp+0x50]
00004299: b0 31 2b              st b32 D[$sp+0xac] $r3
0000429c: b0 f1 2d              st b32 D[$sp+0xb4] $r15
0000429f: b0 e1 2c              st b32 D[$sp+0xb0] $r14
000042a2: fe 4b 01              mov $r11 $sp
000042a5: fe 4c 01              mov $r12 $sp
000042a8: 90 bb 94              add b32 $r11 $r11 0x94
000042ab: 90 cc a4              add b32 $r12 $r12 0xa4
000042ae: 7e 2a 5c 00           lcall 0x5c2a
000042b2: b2 a2                 mov b32 $r2 $r10
000042b4: b3 ad 00 10 01        bra b32 $r10 0x0 ne 0x43c4
000042b9: 92 3e 00              sub b32 $r14 $r3 0x0
000042bc: bd f4                 clear b32 $r15
000042be: bc 4e 40              add b32 $r4 $r4 $r14
000042c1: bc 5f 51              adc b32 $r5 $r5 $r15
000042c4: a6 71               B cmp b32 $r7 $r1
000042c6: f5 0c 3b fe           bra a 0x4101
000042ca: f4 1b 09              bra ne 0x42d3
000042cd: a6 60                 cmp b32 $r6 $r0
000042cf: f5 0c 32 fe           bra a 0x4101
000042d3: a6 75               B cmp b32 $r7 $r5
000042d5: f5 0c f6 fe           bra a 0x41cb
000042d9: f4 1b 09              bra ne 0x42e2
000042dc: a6 64                 cmp b32 $r6 $r4
000042de: f5 0c ed fe           bra a 0x41cb
000042e2: fe 40 01            B mov $r0 $sp
000042e5: 90 00 a4              add b32 $r0 $r0 0xa4
000042e8: 98 09 02              ld b32 $r9 D[$r0+0x8]
000042eb: b3 90 00 1d           bra b32 $r9 0x0 e 0x4308
000042ef: b4 a0 14              ld b32 $r10 D[$sp+0x50]
000042f2: fe 4b 01              mov $r11 $sp
000042f5: b2 0c                 mov b32 $r12 $r0
000042f7: 90 bb 94              add b32 $r11 $r11 0x94
000042fa: 7e 20 59 00           lcall 0x5920
000042fe: b2 a2                 mov b32 $r2 $r10
00004300: b3 ad 00 c4 00        bra b32 $r10 0x0 ne 0x43c4
00004305: b5 0a 02              st b32 D[$r0+0x8] $r10
00004308: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
0000430b: fe 4b 01              mov $r11 $sp
0000430e: 8c 00 16 00           mov $r12 0x1600
00004312: 90 bb 94              add b32 $r11 $r11 0x94
00004315: 0d 01                 mov $r13 0x1
00004317: 7e 1f 5a 00           lcall 0x5a1f
0000431b: b2 a2                 mov b32 $r2 $r10
0000431d: b3 ad 00 a7 00        bra b32 $r10 0x0 ne 0x43c4
00004322: 34 b0 36              ld b8 $r11 D[$sp+0x36]
00004325: 33 b0 00 1b           bra b8 $r11 0x0 e 0x4340
00004329: 8a 00 16 00           mov $r10 0x1600
0000432d: 8b 80 05 00           mov $r11 0x580
00004331: 0c 20                 mov $r12 0x20
00004333: 7e 6c 82 00           lcall 0x826c
00004337: 33 ad 00 8a 00        bra b8 $r10 0x0 ne 0x43c1
0000433c: 3e c4 43 00           lbra 0x43c4
00004340: 8b 00 16 00         B mov $r11 0x1600
00004344: 0c 20                 mov $r12 0x20
00004346: 8a 80 05 00           mov $r10 0x580
0000434a: 7e 0c 0f 00           lcall 0xf0c
0000434e: bd b4                 clear b32 $r11
00004350: 0c 58                 mov $r12 0x58
00004352: 8a a8 05 00           mov $r10 0x5a8
00004356: 7e d3 0e 00           lcall 0xed3
0000435a: 3e c4 43 00           lbra 0x43c4
0000435e: 34 c0 57            B ld b8 $r12 D[$sp+0x57]
00004361: 33 c0 00 14           bra b8 $r12 0x0 e 0x4375
00004365: fe 4a 01              mov $r10 $sp
00004368: 90 aa 9c              add b32 $r10 $r10 0x9c
0000436b: 7e 56 44 00           lcall 0x4456
0000436f: b3 24 00 06           bra b32 $r2 0x0 ne 0x4375
00004373: b2 a2                 mov b32 $r2 $r10
00004375: bd b4               B clear b32 $r11
00004377: 4c 00 10              mov $r12 0x1000
0000437a: 8a 00 06 00           mov $r10 0x600
0000437e: 7e d3 0e 00           lcall 0xed3
00004382: bd b4                 clear b32 $r11
00004384: 0c 40                 mov $r12 0x40
00004386: 8a 00 16 00           mov $r10 0x1600
0000438a: 7e d3 0e 00           lcall 0xed3
0000438e: bd b4                 clear b32 $r11
00004390: 4c 0c 04              mov $r12 0x40c
00004393: 8a 00 5d 00           mov $r10 0x5d00
00004397: 7e d3 0e 00           lcall 0xed3
0000439b: 3e a7 43 00           lbra 0x43a7
0000439f: 02 01               B mov $r2 0x1
000043a1: 3e a7 43 00           lbra 0x43a7
000043a5: 02 2d               B mov $r2 0x2d
000043a7: fe 49 01            B mov $r9 $sp
000043aa: 90 99 b8              add b32 $r9 $r9 0xb8
000043ad: bf 9f                 ld b32 $r15 D[$r9]
000043af: 89 40 61 00           mov $r9 0x6140
000043b3: bf 99                 ld b32 $r9 D[$r9]
000043b5: b2 2a                 mov b32 $r10 $r2
000043b7: a6 f9                 cmp b32 $r15 $r9
000043b9: f5 0b 96 00           bra e 0x444f
000043bd: 3e 4b 44 00           lbra 0x444b
000043c1: 42 a5 00            B mov $r2 0xa5
000043c4: b4 a0 14            B ld b32 $r10 D[$sp+0x50]
000043c7: 34 b0 4b              ld b8 $r11 D[$sp+0x4b]
000043ca: 7e 69 60 00           lcall 0x6069
000043ce: b3 24 00 90           bra b32 $r2 0x0 ne 0x435e
000043d2: b2 a2                 mov b32 $r2 $r10
000043d4: 3e 5e 43 00           lbra 0x435e
000043d8: 09 04               B mov $r9 0x4
000043da: 8a 00 5d 00           mov $r10 0x5d00
000043de: 30 91 00              st b8 D[$sp] $r9
000043e1: 4b 0c 04              mov $r11 0x40c
000043e4: 8c 60 05 00           mov $r12 0x560
000043e8: 0d 20                 mov $r13 0x20
000043ea: 0e 01                 mov $r14 0x1
000043ec: 3e 3c 44 00           lbra 0x443c
000043f0: 8e 00 5d 00         B mov $r14 0x5d00
000043f4: bf ef                 ld b32 $r15 D[$r14]
000043f6: d9 45 45 52 46        mov $r9 0x46524545
000043fb: a6 f9                 cmp b32 $r15 $r9
000043fd: f5 1b fc fb           bra ne 0x3ff9
00004401: 98 ef 01              ld b32 $r15 D[$r14+0x4]
00004404: d9 50 41 45 48        mov $r9 0x48454150
00004409: a6 f9                 cmp b32 $r15 $r9
0000440b: f5 1b ee fb           bra ne 0x3ff9
0000440f: 3e 93 3f 00           lbra 0x3f93
00004413: 42 9e 00            B mov $r2 0x9e
00004416: 3e a7 43 00           lbra 0x43a7
0000441a: bd 84               B clear b32 $r8
0000441c: 3d 04                 clear b8 $r0
0000441e: b0 81 16              st b32 D[$sp+0x58] $r8
00004421: b0 81 17              st b32 D[$sp+0x5c] $r8
00004424: 3e 26 40 00           lbra 0x4026
00004428: 09 05               B mov $r9 0x5
0000442a: 8a 00 5d 00           mov $r10 0x5d00
0000442e: 30 91 00              st b8 D[$sp] $r9
00004431: 4b 0c 04              mov $r11 0x40c
00004434: 8c 60 05 00           mov $r12 0x560
00004438: 0d 20                 mov $r13 0x20
0000443a: 3d e4                 clear b8 $r14
0000443c: 7e 25 3b 00         B lcall 0x3b25
00004440: b2 a2                 mov b32 $r2 $r10
00004442: b3 a9 00 c7 fb        bra b32 $r10 0x0 e 0x4009
00004447: 3e a7 43 00           lbra 0x43a7
0000444b: 7e 1b 81 00         B lcall 0x811b
0000444f: f4 30 10            B add $sp 0x10
00004452: fb 83 88 00           mpopaddret $r8 0x88

00004456: f4 30 fc           C  add $sp -0x4
00004459: 8f 40 61 00           mov $r15 0x6140
0000445d: f9 12                 mpush $r1
0000445f: bf ff                 ld b32 $r15 D[$r15]
00004461: f4 30 f0              add $sp -0x10
00004464: fe 49 01              mov $r9 $sp
00004467: 90 99 18              add b32 $r9 $r9 0x18
0000446a: a0 9f                 st b32 D[$r9] $r15
0000446c: b2 a1                 mov b32 $r1 $r10
0000446e: 00 01                 mov $r0 0x1
00004470: b3 a0 00 3d           bra b32 $r10 0x0 e 0x44ad
00004474: bd 94                 clear b32 $r9
00004476: 8a 60 03 00           mov $r10 0x360
0000447a: b0 91 03              st b32 D[$sp+0xc] $r9
0000447d: b0 91 00              st b32 D[$sp] $r9
00004480: b0 91 01              st b32 D[$sp+0x4] $r9
00004483: b0 91 02              st b32 D[$sp+0x8] $r9
00004486: 0b 03                 mov $r11 0x3
00004488: 3d c4                 clear b8 $r12
0000448a: bd d4                 clear b32 $r13
0000448c: bd e4                 clear b32 $r14
0000448e: 7e d9 2a 00           lcall 0x2ad9
00004492: b2 a0                 mov b32 $r0 $r10
00004494: b3 a4 00 19           bra b32 $r10 0x0 ne 0x44ad
00004498: 98 1b 01              ld b32 $r11 D[$r1+0x4]
0000449b: 8a 28 b1 10           mov $r10 0x10b128
0000449f: 7e 01 11 00           lcall 0x1101
000044a3: bf 1b                 ld b32 $r11 D[$r1]
000044a5: 8a c4 a3 10           mov $r10 0x10a3c4
000044a9: 7e 01 11 00           lcall 0x1101
000044ad: fe 49 01            B mov $r9 $sp
000044b0: 90 99 18              add b32 $r9 $r9 0x18
000044b3: bf 9f                 ld b32 $r15 D[$r9]
000044b5: 89 40 61 00           mov $r9 0x6140
000044b9: bf 99                 ld b32 $r9 D[$r9]
000044bb: b2 0a                 mov b32 $r10 $r0
000044bd: a6 f9                 cmp b32 $r15 $r9
000044bf: f4 0b 07              bra e 0x44c6
000044c2: 7e 1b 81 00           lcall 0x811b
000044c6: f4 30 10            B add $sp 0x10
000044c9: fb 15 04              mpopaddret $r1 0x4

000044cc: f4 30 fc           C  add $sp -0x4
000044cf: 8f 40 61 00           mov $r15 0x6140
000044d3: f9 62                 mpush $r6
000044d5: bf ff                 ld b32 $r15 D[$r15]
000044d7: f4 30 f0              add $sp -0x10
000044da: fe 49 01              mov $r9 $sp
000044dd: 90 99 2c              add b32 $r9 $r9 0x2c
000044e0: a0 9f                 st b32 D[$r9] $r15
000044e2: b2 a4                 mov b32 $r4 $r10
000044e4: b2 b5                 mov b32 $r5 $r11
000044e6: b2 c2                 mov b32 $r2 $r12
000044e8: b2 d3                 mov b32 $r3 $r13
000044ea: b2 e6                 mov b32 $r6 $r14
000044ec: b4 10 0d              ld b32 $r1 D[$sp+0x34]
000044ef: b3 e9 00 b8 00        bra b32 $r14 0x0 e 0x45a7
000044f4: b3 19 00 b3 00        bra b32 $r1 0x0 e 0x45a7
000044f9: 7e 3e 88 00           lcall 0x883e
000044fd: b2 a0                 mov b32 $r0 $r10
000044ff: b3 ad 00 aa 00        bra b32 $r10 0x0 ne 0x45a9
00004504: 8a c4 a3 10           mov $r10 0x10a3c4
00004508: b2 1b                 mov b32 $r11 $r1
0000450a: 7e 7c 73 00           lcall 0x737c
0000450e: b2 a0                 mov b32 $r0 $r10
00004510: b3 ad 00 99 00        bra b32 $r10 0x0 ne 0x45a9
00004515: 8a 88 a2 10           mov $r10 0x10a288
00004519: 7e ed 11 00           lcall 0x11ed
0000451d: f1 a4 10 02           and $r10 0x210
00004521: b3 af 00 02 a1 00     bra b32 $r10 0x200 ne 0x45c2
00004527: 8a 8c a2 10           mov $r10 0x10a28c
0000452b: 7e ed 11 00           lcall 0x11ed
0000452f: f1 a4 10 02           and $r10 0x210
00004533: b3 af 00 02 8f 00     bra b32 $r10 0x200 ne 0x45c2
00004539: 7e 3e 88 00           lcall 0x883e
0000453d: b2 a0                 mov b32 $r0 $r10
0000453f: b3 a4 00 5a           bra b32 $r10 0x0 ne 0x4599
00004543: 8a 28 b1 10           mov $r10 0x10b128
00004547: 90 1b 04              add b32 $r11 $r1 0x4
0000454a: 7e 7c 73 00           lcall 0x737c
0000454e: b2 a0                 mov b32 $r0 $r10
00004550: b3 a4 00 49           bra b32 $r10 0x0 ne 0x4599
00004554: b0 a1 00              st b32 D[$sp] $r10
00004557: b0 a1 01              st b32 D[$sp+0x4] $r10
0000455a: b2 6d                 mov b32 $r13 $r6
0000455c: 8a 60 03 00           mov $r10 0x360
00004560: bd b4                 clear b32 $r11
00004562: bd c4                 clear b32 $r12
00004564: bd e4                 clear b32 $r14
00004566: 7e a4 07 00           lcall 0x7a4
0000456a: 09 08                 mov $r9 0x8
0000456c: b0 01 03              st b32 D[$sp+0xc] $r0
0000456f: b0 31 01              st b32 D[$sp+0x4] $r3
00004572: b0 21 00              st b32 D[$sp] $r2
00004575: b2 5e                 mov b32 $r14 $r5
00004577: b2 4d                 mov b32 $r13 $r4
00004579: b0 91 02              st b32 D[$sp+0x8] $r9
0000457c: 8a 60 03 00           mov $r10 0x360
00004580: 0b 03                 mov $r11 0x3
00004582: 0c 01                 mov $r12 0x1
00004584: 7e d9 2a 00           lcall 0x2ad9
00004588: b2 a0                 mov b32 $r0 $r10
0000458a: b3 a0 00 1f           bra b32 $r10 0x0 e 0x45a9
0000458e: 98 1b 01              ld b32 $r11 D[$r1+0x4]
00004591: 8a 28 b1 10           mov $r10 0x10b128
00004595: 7e 01 11 00           lcall 0x1101
00004599: bf 1b               B ld b32 $r11 D[$r1]
0000459b: 8a c4 a3 10           mov $r10 0x10a3c4
0000459f: 7e 01 11 00           lcall 0x1101
000045a3: 3e a9 45 00           lbra 0x45a9
000045a7: 00 01               B mov $r0 0x1
000045a9: fe 49 01            B mov $r9 $sp
000045ac: 90 99 2c              add b32 $r9 $r9 0x2c
000045af: bf 9f                 ld b32 $r15 D[$r9]
000045b1: 89 40 61 00           mov $r9 0x6140
000045b5: bf 99                 ld b32 $r9 D[$r9]
000045b7: b2 0a                 mov b32 $r10 $r0
000045b9: a6 f9                 cmp b32 $r15 $r9
000045bb: f4 0b 12              bra e 0x45cd
000045be: 3e c9 45 00           lbra 0x45c9
000045c2: 40 9f 00            B mov $r0 0x9f
000045c5: 3e 99 45 00           lbra 0x4599
000045c9: 7e 1b 81 00         B lcall 0x811b
000045cd: f4 30 10            B add $sp 0x10
000045d0: fb 65 04              mpopaddret $r6 0x4

000045d3: 8f 40 61 00        C  mov $r15 0x6140
000045d7: bf ff                 ld b32 $r15 D[$r15]
000045d9: f4 30 fc              add $sp -0x4
000045dc: fe 49 01              mov $r9 $sp
000045df: a0 9f                 st b32 D[$r9] $r15
000045e1: b3 b0 00 36           bra b32 $r11 0x0 e 0x4617
000045e5: b3 a0 01 19           bra b32 $r10 0x1 e 0x45fe
000045e9: 49 00 44              mov $r9 0x4400
000045ec: b0 a6 01              cmp b32 $r10 0x1
000045ef: f4 08 12              bra b 0x4601
000045f2: b3 a0 02 17           bra b32 $r10 0x2 e 0x4609
000045f6: b3 a4 03 21           bra b32 $r10 0x3 ne 0x4617
000045fa: 3e 10 46 00           lbra 0x4610
000045fe: 49 00 48            B mov $r9 0x4800
00004601: a0 b9               B st b32 D[$r11] $r9
00004603: bd a4                 clear b32 $r10
00004605: 3e 19 46 00           lbra 0x4619
00004609: 49 00 4c            B mov $r9 0x4c00
0000460c: 3e 01 46 00           lbra 0x4601
00004610: 49 00 50            B mov $r9 0x5000
00004613: 3e 01 46 00           lbra 0x4601
00004617: 0a 1c               B mov $r10 0x1c
00004619: fe 49 01            B mov $r9 $sp
0000461c: bf 9f                 ld b32 $r15 D[$r9]
0000461e: 89 40 61 00           mov $r9 0x6140
00004622: bf 99                 ld b32 $r9 D[$r9]
00004624: a6 f9                 cmp b32 $r15 $r9
00004626: f4 0b 07              bra e 0x462d
00004629: 7e 1b 81 00           lcall 0x811b
0000462d: f4 30 04            B add $sp 0x4
00004630: f8 00                 ret

00004632: f4 30 f8           C  add $sp -0x8
00004635: 8f 40 61 00           mov $r15 0x6140
00004639: f9 42                 mpush $r4
0000463b: bf ff                 ld b32 $r15 D[$r15]
0000463d: fe 49 01              mov $r9 $sp
00004640: 90 99 18              add b32 $r9 $r9 0x18
00004643: b2 b4                 mov b32 $r4 $r11
00004645: a0 9f                 st b32 D[$r9] $r15
00004647: b2 c1                 mov b32 $r1 $r12
00004649: b2 d2                 mov b32 $r2 $r13
0000464b: 03 1c                 mov $r3 0x1c
0000464d: b3 b0 00 5b           bra b32 $r11 0x0 e 0x46a8
00004651: fe 40 01              mov $r0 $sp
00004654: 90 00 14              add b32 $r0 $r0 0x14
00004657: b2 0b                 mov b32 $r11 $r0
00004659: 7e d3 45 00           lcall 0x45d3
0000465d: b2 a3                 mov b32 $r3 $r10
0000465f: b3 a4 00 49           bra b32 $r10 0x0 ne 0x46a8
00004663: bf 0e                 ld b32 $r14 D[$r0]
00004665: 94 1a 02              shl b32 $r10 $r1 0x2
00004668: 95 20 10              shr b32 $r0 $r2 0x10
0000466b: 95 a9 10              shr b32 $r9 $r10 0x10
0000466e: bd f4                 clear b32 $r15
00004670: ff 0a 10              mulu $r1 $r0 $r10
00004673: fd 09 00              mulu $r0 $r9
00004676: ff 2a a0              mulu $r10 $r2 $r10
00004679: fd 92 00              mulu $r9 $r2
0000467c: bd b4                 clear b32 $r11
0000467e: bc ae a0              add b32 $r10 $r10 $r14
00004681: bc bf b1              adc b32 $r11 $r11 $r15
00004684: 95 9f 10              shr b32 $r15 $r9 0x10
00004687: 94 9e 10              shl b32 $r14 $r9 0x10
0000468a: 95 1d 10              shr b32 $r13 $r1 0x10
0000468d: bc ae a0              add b32 $r10 $r10 $r14
00004690: bc bf b1              adc b32 $r11 $r11 $r15
00004693: 94 1c 10              shl b32 $r12 $r1 0x10
00004696: b2 0f                 mov b32 $r15 $r0
00004698: bc ac a0              add b32 $r10 $r10 $r12
0000469b: bc bd b1              adc b32 $r11 $r11 $r13
0000469e: bd e4                 clear b32 $r14
000046a0: bc ae a0              add b32 $r10 $r10 $r14
000046a3: bc bf b1              adc b32 $r11 $r11 $r15
000046a6: a0 4a                 st b32 D[$r4] $r10
000046a8: fe 49 01            B mov $r9 $sp
000046ab: 90 99 18              add b32 $r9 $r9 0x18
000046ae: bf 9f                 ld b32 $r15 D[$r9]
000046b0: 89 40 61 00           mov $r9 0x6140
000046b4: bf 99                 ld b32 $r9 D[$r9]
000046b6: b2 3a                 mov b32 $r10 $r3
000046b8: a6 f9                 cmp b32 $r15 $r9
000046ba: f4 0b 07              bra e 0x46c1
000046bd: 7e 1b 81 00           lcall 0x811b
000046c1: fb 45 08            B mpopaddret $r4 0x8

000046c4: 8f 40 61 00        C  mov $r15 0x6140
000046c8: bf ff                 ld b32 $r15 D[$r15]
000046ca: f4 30 fc              add $sp -0x4
000046cd: fe 49 01              mov $r9 $sp
000046d0: a0 9f                 st b32 D[$r9] $r15
000046d2: b3 a9 00 bb 0b        bra b32 $r10 0x0 e 0x528d
000046d7: b3 b9 00 b6 0b        bra b32 $r11 0x0 e 0x528d
000046dc: b3 c9 00 b1 0b        bra b32 $r12 0x0 e 0x528d
000046e1: b3 d9 00 ac 0b        bra b32 $r13 0x0 e 0x528d
000046e6: d9 8d 28 04 64        mov $r9 0x6404288d
000046eb: a0 a9                 st b32 D[$r10] $r9
000046ed: d9 20 cb ef c3        mov $r9 0xc3efcb20
000046f2: b5 a9 01              st b32 D[$r10+0x4] $r9
000046f5: d9 2c e0 aa d0        mov $r9 0xd0aae02c
000046fa: b5 a9 02              st b32 D[$r10+0x8] $r9
000046fd: d9 70 c5 ad 06        mov $r9 0x6adc570
00004702: b5 a9 03              st b32 D[$r10+0xc] $r9
00004705: d9 e6 4c 3c b2        mov $r9 0xb23c4ce6
0000470a: b5 a9 04              st b32 D[$r10+0x10] $r9
0000470d: d9 ab 46 ed 46        mov $r9 0x46ed46ab
00004712: b5 a9 05              st b32 D[$r10+0x14] $r9
00004715: d9 8c a4 92 43        mov $r9 0x4392a48c
0000471a: b5 a9 06              st b32 D[$r10+0x18] $r9
0000471d: d9 0d a0 3a 9b        mov $r9 0x9b3aa00d
00004722: b5 a9 07              st b32 D[$r10+0x1c] $r9
00004725: d9 00 2d 10 b1        mov $r9 0xb1102d00
0000472a: b5 a9 08              st b32 D[$r10+0x20] $r9
0000472d: d9 94 59 d9 f4        mov $r9 0xf4d95994
00004732: b5 a9 09              st b32 D[$r10+0x24] $r9
00004735: d9 12 f0 5f 5a        mov $r9 0x5a5ff012
0000473a: b5 a9 0a              st b32 D[$r10+0x28] $r9
0000473d: d9 e7 61 5a 2d        mov $r9 0x2d5a61e7
00004742: b5 a9 0b              st b32 D[$r10+0x2c] $r9
00004745: d9 51 82 ab fe        mov $r9 0xfeab8251
0000474a: b5 a9 0c              st b32 D[$r10+0x30] $r9
0000474d: d9 a3 a5 dd 51        mov $r9 0x51dda5a3
00004752: b5 a9 0d              st b32 D[$r10+0x34] $r9
00004755: d9 28 d9 75 c4        mov $r9 0xc475d928
0000475a: b5 a9 0e              st b32 D[$r10+0x38] $r9
0000475d: d9 83 69 03 f1        mov $r9 0xf1036983
00004762: b5 a9 0f              st b32 D[$r10+0x3c] $r9
00004765: d9 7b 7b 20 d9        mov $r9 0xd9207b7b
0000476a: b5 a9 10              st b32 D[$r10+0x40] $r9
0000476d: d9 3b d2 ae c3        mov $r9 0xc3aed23b
00004772: b5 a9 11              st b32 D[$r10+0x44] $r9
00004775: d9 7d 43 33 63        mov $r9 0x6333437d
0000477a: b5 a9 12              st b32 D[$r10+0x48] $r9
0000477d: d9 f6 c5 c6 27        mov $r9 0x27c6c5f6
00004782: b5 a9 13              st b32 D[$r10+0x4c] $r9
00004785: d9 ad f5 40 b1        mov $r9 0xb140f5ad
0000478a: b5 a9 14              st b32 D[$r10+0x50] $r9
0000478d: d9 48 1a 74 02        mov $r9 0x2741a48
00004792: b5 a9 15              st b32 D[$r10+0x54] $r9
00004795: d9 45 dc 27 53        mov $r9 0x5327dc45
0000479a: b5 a9 16              st b32 D[$r10+0x58] $r9
0000479d: d9 d2 27 b9 61        mov $r9 0x61b927d2
000047a2: b5 a9 17              st b32 D[$r10+0x5c] $r9
000047a5: d9 7f f6 50 b0        mov $r9 0xb050f67f
000047aa: b5 a9 18              st b32 D[$r10+0x60] $r9
000047ad: d9 1b 77 67 4e        mov $r9 0x4e67771b
000047b2: b5 a9 19              st b32 D[$r10+0x64] $r9
000047b5: d9 42 28 4c 40        mov $r9 0x404c2842
000047ba: b5 a9 1a              st b32 D[$r10+0x68] $r9
000047bd: d9 9d 16 40 6e        mov $r9 0x6e40169d
000047c2: b5 a9 1b              st b32 D[$r10+0x6c] $r9
000047c5: d9 c5 e5 57 db        mov $r9 0xdb57e5c5
000047ca: b5 a9 1c              st b32 D[$r10+0x70] $r9
000047cd: d9 a1 15 fb 4a        mov $r9 0x4afb15a1
000047d2: b5 a9 1d              st b32 D[$r10+0x74] $r9
000047d5: d9 0c ba c2 3d        mov $r9 0x3dc2ba0c
000047da: b5 a9 1e              st b32 D[$r10+0x78] $r9
000047dd: d9 96 76 0d 6e        mov $r9 0x6e0d7696
000047e2: b5 a9 1f              st b32 D[$r10+0x7c] $r9
000047e5: d9 31 8c e9 39        mov $r9 0x39e98c31
000047ea: b5 a9 20              st b32 D[$r10+0x80] $r9
000047ed: d9 c9 0f e7 d0        mov $r9 0xd0e70fc9
000047f2: b5 a9 21              st b32 D[$r10+0x84] $r9
000047f5: d9 06 64 7c 3d        mov $r9 0x3d7c6406
000047fa: b5 a9 22              st b32 D[$r10+0x88] $r9
000047fd: d9 98 dd 15 93        mov $r9 0x9315dd98
00004802: b5 a9 23              st b32 D[$r10+0x8c] $r9
00004805: d9 22 94 7a 6d        mov $r9 0x6d7a9422
0000480a: b5 a9 24              st b32 D[$r10+0x90] $r9
0000480d: d9 9b 25 b1 f3        mov $r9 0xf3b1259b
00004812: b5 a9 25              st b32 D[$r10+0x94] $r9
00004815: d9 99 16 91 56        mov $r9 0x56911699
0000481a: b5 a9 26              st b32 D[$r10+0x98] $r9
0000481d: d9 4a 4a b3 f3        mov $r9 0xf3b34a4a
00004822: b5 a9 27              st b32 D[$r10+0x9c] $r9
00004825: d9 36 5b 14 e3        mov $r9 0xe3145b36
0000482a: b5 a9 28              st b32 D[$r10+0xa0] $r9
0000482d: d9 42 0b 2f 1c        mov $r9 0x1c2f0b42
00004832: b5 a9 29              st b32 D[$r10+0xa4] $r9
00004835: d9 f8 bb 4c c7        mov $r9 0xc74cbbf8
0000483a: b5 a9 2a              st b32 D[$r10+0xa8] $r9
0000483d: d9 89 c6 50 b7        mov $r9 0xb750c689
00004842: b5 a9 2b              st b32 D[$r10+0xac] $r9
00004845: d9 ed 12 a2 6c        mov $r9 0x6ca212ed
0000484a: b5 a9 2c              st b32 D[$r10+0xb0] $r9
0000484d: d9 ce a1 10 31        mov $r9 0x3110a1ce
00004852: b5 a9 2d              st b32 D[$r10+0xb4] $r9
00004855: d9 bf bc a9 75        mov $r9 0x75a9bcbf
0000485a: b5 a9 2e              st b32 D[$r10+0xb8] $r9
0000485d: d9 65 7f ee 19        mov $r9 0x19ee7f65
00004862: b5 a9 2f              st b32 D[$r10+0xbc] $r9
00004865: d9 fe b3 0c 42        mov $r9 0x420cb3fe
0000486a: b5 a9 30              st b32 D[$r10+0xc0] $r9
0000486d: d9 a1 cd 71 07        mov $r9 0x771cda1
00004872: b5 a9 31              st b32 D[$r10+0xc4] $r9
00004875: d9 1f db 7f 26        mov $r9 0x267fdb1f
0000487a: b5 a9 32              st b32 D[$r10+0xc8] $r9
0000487d: d9 8e fa 3f 69        mov $r9 0x693ffa8e
00004882: b5 a9 33              st b32 D[$r10+0xcc] $r9
00004885: d9 af 8b af 6b        mov $r9 0x6baf8baf
0000488a: b5 a9 34              st b32 D[$r10+0xd0] $r9
0000488d: d9 14 a9 00 43        mov $r9 0x4300a914
00004892: b5 a9 35              st b32 D[$r10+0xd4] $r9
00004895: d9 f6 8d 47 97        mov $r9 0x97478df6
0000489a: b5 a9 36              st b32 D[$r10+0xd8] $r9
0000489d: d9 5b 65 f8 78        mov $r9 0x78f8655b
000048a2: b5 a9 37              st b32 D[$r10+0xdc] $r9
000048a5: d9 45 c4 eb 95        mov $r9 0x95ebc445
000048aa: b5 a9 38              st b32 D[$r10+0xe0] $r9
000048ad: d9 04 e6 1f 62        mov $r9 0x621fe604
000048b2: b5 a9 39              st b32 D[$r10+0xe4] $r9
000048b5: d9 78 c4 99 60        mov $r9 0x6099c478
000048ba: b5 a9 3a              st b32 D[$r10+0xe8] $r9
000048bd: d9 15 c5 7f c1        mov $r9 0xc17fc515
000048c2: b5 a9 3b              st b32 D[$r10+0xec] $r9
000048c5: d9 02 57 87 33        mov $r9 0x33875702
000048ca: b5 a9 3c              st b32 D[$r10+0xf0] $r9
000048cd: d9 35 e1 b4 66        mov $r9 0x66b4e135
000048d2: b5 a9 3d              st b32 D[$r10+0xf4] $r9
000048d5: d9 cf 4d 23 c2        mov $r9 0xc2234dcf
000048da: b5 a9 3e              st b32 D[$r10+0xf8] $r9
000048dd: d9 07 f0 16 54        mov $r9 0x5416f007
000048e2: b5 a9 3f              st b32 D[$r10+0xfc] $r9
000048e5: d9 20 ec e1 06        mov $r9 0x6e1ec20
000048ea: b5 a9 40              st b32 D[$r10+0x100] $r9
000048ed: d9 e5 41 7f c2        mov $r9 0xc27f41e5
000048f2: df c8 66 da 94        mov $r15 0x94da66c8
000048f7: b5 a9 41              st b32 D[$r10+0x104] $r9
000048fa: d9 26 a2 ea 15        mov $r9 0x15eaa226
000048ff: b5 a9 42              st b32 D[$r10+0x108] $r9
00004902: b5 af 43              st b32 D[$r10+0x10c] $r15
00004905: df 7c 71 ed b3        mov $r15 0xb3ed717c
0000490a: b5 af 44              st b32 D[$r10+0x110] $r15
0000490d: df 96 2c f8 05        mov $r15 0x5f82c96
00004912: b5 af 45              st b32 D[$r10+0x114] $r15
00004915: df 83 99 64 1f        mov $r15 0x1f649983
0000491a: b5 af 46              st b32 D[$r10+0x118] $r15
0000491d: df 04 1a 16 1b        mov $r15 0x1b161a04
00004922: b5 af 47              st b32 D[$r10+0x11c] $r15
00004925: df 1f a1 53 46        mov $r15 0x4653a11f
0000492a: b5 af 48              st b32 D[$r10+0x120] $r15
0000492d: df a9 4f c4 08        mov $r15 0x8c44fa9
00004932: b5 af 49              st b32 D[$r10+0x124] $r15
00004935: df 2f 79 5c ff        mov $r15 0xff5c792f
0000493a: b5 af 4a              st b32 D[$r10+0x128] $r15
0000493d: df e3 22 0a 63        mov $r15 0x630a22e3
00004942: b5 af 4b              st b32 D[$r10+0x12c] $r15
00004945: df 1d 1e bc be        mov $r15 0xbebc1e1d
0000494a: b5 af 4c              st b32 D[$r10+0x130] $r15
0000494d: df 96 c5 9f 99        mov $r15 0x999fc596
00004952: b5 af 4d              st b32 D[$r10+0x134] $r15
00004955: df 29 b0 16 ef        mov $r15 0xef16b029
0000495a: b5 af 4e              st b32 D[$r10+0x138] $r15
0000495d: df fc f0 bf 9d        mov $r15 0x9dbff0fc
00004962: b5 af 4f              st b32 D[$r10+0x13c] $r15
00004965: df 31 b5 7e 1b        mov $r15 0x1b7eb531
0000496a: b5 af 50              st b32 D[$r10+0x140] $r15
0000496d: df 18 f9 41 d4        mov $r15 0xd441f918
00004972: b5 af 51              st b32 D[$r10+0x144] $r15
00004975: df 39 04 e4 ea        mov $r15 0xeae40439
0000497a: b5 af 52              st b32 D[$r10+0x148] $r15
0000497d: df e9 f9 b5 88        mov $r15 0x88b5f9e9
00004982: b5 af 53              st b32 D[$r10+0x14c] $r15
00004985: df 8a 30 4d 6f        mov $r15 0x6f4d308a
0000498a: b5 af 54              st b32 D[$r10+0x150] $r15
0000498d: df 29 95 44 35        mov $r15 0x35449529
00004992: b5 af 55              st b32 D[$r10+0x154] $r15
00004995: df e3 7c 33 c8        mov $r15 0xc8337ce3
0000499a: b5 af 56              st b32 D[$r10+0x158] $r15
0000499d: df 45 ae 8e 50        mov $r15 0x508eae45
000049a2: b5 af 57              st b32 D[$r10+0x15c] $r15
000049a5: df 39 f5 59 e0        mov $r15 0xe059f539
000049aa: b5 af 58              st b32 D[$r10+0x160] $r15
000049ad: df ca 3d df 3d        mov $r15 0x3ddf3dca
000049b2: b5 af 59              st b32 D[$r10+0x164] $r15
000049b5: df a7 19 8f 59        mov $r15 0x598f19a7
000049ba: b5 af 5a              st b32 D[$r10+0x168] $r15
000049bd: df e4 ab 12 2f        mov $r15 0x2f12abe4
000049c2: b5 af 5b              st b32 D[$r10+0x16c] $r15
000049c5: df 4f 16 f4 6a        mov $r15 0x6af4164f
000049ca: b5 af 5c              st b32 D[$r10+0x170] $r15
000049cd: df 17 f4 a7 25        mov $r15 0x25a7f417
000049d2: b5 af 5d              st b32 D[$r10+0x174] $r15
000049d5: df 70 55 4a ac        mov $r15 0xac4a5570
000049da: bd 94                 clear b32 $r9
000049dc: b5 af 5e              st b32 D[$r10+0x178] $r15
000049df: b5 a9 60              st b32 D[$r10+0x180] $r9
000049e2: b5 a9 61              st b32 D[$r10+0x184] $r9
000049e5: b5 a9 62              st b32 D[$r10+0x188] $r9
000049e8: b5 a9 63              st b32 D[$r10+0x18c] $r9
000049eb: b5 a9 64              st b32 D[$r10+0x190] $r9
000049ee: df c0 a2 f1 c6        mov $r15 0xc6f1a2c0
000049f3: b5 af 5f              st b32 D[$r10+0x17c] $r15
000049f6: b5 a9 65              st b32 D[$r10+0x194] $r9
000049f9: b5 a9 7f              st b32 D[$r10+0x1fc] $r9
000049fc: b5 a9 66              st b32 D[$r10+0x198] $r9
000049ff: b5 a9 67              st b32 D[$r10+0x19c] $r9
00004a02: b5 a9 68              st b32 D[$r10+0x1a0] $r9
00004a05: b5 a9 69              st b32 D[$r10+0x1a4] $r9
00004a08: b5 a9 6a              st b32 D[$r10+0x1a8] $r9
00004a0b: b5 a9 6b              st b32 D[$r10+0x1ac] $r9
00004a0e: b5 a9 6c              st b32 D[$r10+0x1b0] $r9
00004a11: b5 a9 6d              st b32 D[$r10+0x1b4] $r9
00004a14: b5 a9 6e              st b32 D[$r10+0x1b8] $r9
00004a17: b5 a9 6f              st b32 D[$r10+0x1bc] $r9
00004a1a: b5 a9 70              st b32 D[$r10+0x1c0] $r9
00004a1d: b5 a9 71              st b32 D[$r10+0x1c4] $r9
00004a20: b5 a9 72              st b32 D[$r10+0x1c8] $r9
00004a23: b5 a9 73              st b32 D[$r10+0x1cc] $r9
00004a26: b5 a9 74              st b32 D[$r10+0x1d0] $r9
00004a29: b5 a9 75              st b32 D[$r10+0x1d4] $r9
00004a2c: b5 a9 76              st b32 D[$r10+0x1d8] $r9
00004a2f: b5 a9 77              st b32 D[$r10+0x1dc] $r9
00004a32: b5 a9 78              st b32 D[$r10+0x1e0] $r9
00004a35: b5 a9 79              st b32 D[$r10+0x1e4] $r9
00004a38: b5 a9 7a              st b32 D[$r10+0x1e8] $r9
00004a3b: b5 a9 7b              st b32 D[$r10+0x1ec] $r9
00004a3e: b5 a9 7c              st b32 D[$r10+0x1f0] $r9
00004a41: b5 a9 7d              st b32 D[$r10+0x1f4] $r9
00004a44: b5 a9 7e              st b32 D[$r10+0x1f8] $r9
00004a47: 8f 01 00 01           mov $r15 0x10001
00004a4b: b5 b9 01              st b32 D[$r11+0x4] $r9
00004a4e: a0 bf                 st b32 D[$r11] $r15
00004a50: b5 b9 02              st b32 D[$r11+0x8] $r9
00004a53: b5 b9 03              st b32 D[$r11+0xc] $r9
00004a56: b5 b9 04              st b32 D[$r11+0x10] $r9
00004a59: b5 b9 05              st b32 D[$r11+0x14] $r9
00004a5c: b5 b9 06              st b32 D[$r11+0x18] $r9
00004a5f: b5 b9 07              st b32 D[$r11+0x1c] $r9
00004a62: b5 b9 08              st b32 D[$r11+0x20] $r9
00004a65: b5 b9 09              st b32 D[$r11+0x24] $r9
00004a68: b5 b9 0a              st b32 D[$r11+0x28] $r9
00004a6b: b5 b9 0b              st b32 D[$r11+0x2c] $r9
00004a6e: b5 b9 0c              st b32 D[$r11+0x30] $r9
00004a71: b5 b9 0d              st b32 D[$r11+0x34] $r9
00004a74: b5 b9 0e              st b32 D[$r11+0x38] $r9
00004a77: b5 b9 0f              st b32 D[$r11+0x3c] $r9
00004a7a: b5 b9 10              st b32 D[$r11+0x40] $r9
00004a7d: b5 b9 11              st b32 D[$r11+0x44] $r9
00004a80: b5 b9 12              st b32 D[$r11+0x48] $r9
00004a83: b5 b9 13              st b32 D[$r11+0x4c] $r9
00004a86: b5 b9 14              st b32 D[$r11+0x50] $r9
00004a89: b5 b9 15              st b32 D[$r11+0x54] $r9
00004a8c: b5 b9 16              st b32 D[$r11+0x58] $r9
00004a8f: b5 b9 17              st b32 D[$r11+0x5c] $r9
00004a92: b5 b9 18              st b32 D[$r11+0x60] $r9
00004a95: b5 b9 19              st b32 D[$r11+0x64] $r9
00004a98: b5 b9 1a              st b32 D[$r11+0x68] $r9
00004a9b: b5 b9 1b              st b32 D[$r11+0x6c] $r9
00004a9e: b5 b9 1c              st b32 D[$r11+0x70] $r9
00004aa1: b5 b9 1d              st b32 D[$r11+0x74] $r9
00004aa4: b5 b9 1e              st b32 D[$r11+0x78] $r9
00004aa7: b5 b9 1f              st b32 D[$r11+0x7c] $r9
00004aaa: b5 b9 20              st b32 D[$r11+0x80] $r9
00004aad: b5 b9 21              st b32 D[$r11+0x84] $r9
00004ab0: b5 b9 22              st b32 D[$r11+0x88] $r9
00004ab3: b5 b9 23              st b32 D[$r11+0x8c] $r9
00004ab6: b5 b9 24              st b32 D[$r11+0x90] $r9
00004ab9: b5 b9 25              st b32 D[$r11+0x94] $r9
00004abc: b5 b9 26              st b32 D[$r11+0x98] $r9
00004abf: b5 b9 27              st b32 D[$r11+0x9c] $r9
00004ac2: b5 b9 28              st b32 D[$r11+0xa0] $r9
00004ac5: b5 b9 29              st b32 D[$r11+0xa4] $r9
00004ac8: b5 b9 2a              st b32 D[$r11+0xa8] $r9
00004acb: b5 b9 2b              st b32 D[$r11+0xac] $r9
00004ace: b5 b9 2c              st b32 D[$r11+0xb0] $r9
00004ad1: b5 b9 2d              st b32 D[$r11+0xb4] $r9
00004ad4: b5 b9 2e              st b32 D[$r11+0xb8] $r9
00004ad7: b5 b9 2f              st b32 D[$r11+0xbc] $r9
00004ada: b5 b9 30              st b32 D[$r11+0xc0] $r9
00004add: b5 b9 31              st b32 D[$r11+0xc4] $r9
00004ae0: b5 b9 32              st b32 D[$r11+0xc8] $r9
00004ae3: b5 b9 33              st b32 D[$r11+0xcc] $r9
00004ae6: b5 b9 34              st b32 D[$r11+0xd0] $r9
00004ae9: b5 b9 35              st b32 D[$r11+0xd4] $r9
00004aec: b5 b9 36              st b32 D[$r11+0xd8] $r9
00004aef: b5 b9 37              st b32 D[$r11+0xdc] $r9
00004af2: b5 b9 38              st b32 D[$r11+0xe0] $r9
00004af5: b5 b9 39              st b32 D[$r11+0xe4] $r9
00004af8: b5 b9 3a              st b32 D[$r11+0xe8] $r9
00004afb: b5 b9 3b              st b32 D[$r11+0xec] $r9
00004afe: b5 b9 3c              st b32 D[$r11+0xf0] $r9
00004b01: b5 b9 3d              st b32 D[$r11+0xf4] $r9
00004b04: b5 b9 3e              st b32 D[$r11+0xf8] $r9
00004b07: b5 b9 3f              st b32 D[$r11+0xfc] $r9
00004b0a: b5 b9 40              st b32 D[$r11+0x100] $r9
00004b0d: b5 b9 41              st b32 D[$r11+0x104] $r9
00004b10: b5 b9 42              st b32 D[$r11+0x108] $r9
00004b13: b5 b9 43              st b32 D[$r11+0x10c] $r9
00004b16: b5 b9 44              st b32 D[$r11+0x110] $r9
00004b19: b5 b9 45              st b32 D[$r11+0x114] $r9
00004b1c: b5 b9 46              st b32 D[$r11+0x118] $r9
00004b1f: b5 b9 47              st b32 D[$r11+0x11c] $r9
00004b22: b5 b9 48              st b32 D[$r11+0x120] $r9
00004b25: b5 b9 49              st b32 D[$r11+0x124] $r9
00004b28: b5 b9 4a              st b32 D[$r11+0x128] $r9
00004b2b: b5 b9 4b              st b32 D[$r11+0x12c] $r9
00004b2e: b5 b9 4c              st b32 D[$r11+0x130] $r9
00004b31: b5 b9 4d              st b32 D[$r11+0x134] $r9
00004b34: b5 b9 4e              st b32 D[$r11+0x138] $r9
00004b37: b5 b9 4f              st b32 D[$r11+0x13c] $r9
00004b3a: b5 b9 50              st b32 D[$r11+0x140] $r9
00004b3d: b5 b9 51              st b32 D[$r11+0x144] $r9
00004b40: b5 b9 52              st b32 D[$r11+0x148] $r9
00004b43: b5 b9 53              st b32 D[$r11+0x14c] $r9
00004b46: b5 b9 54              st b32 D[$r11+0x150] $r9
00004b49: b5 b9 55              st b32 D[$r11+0x154] $r9
00004b4c: b5 b9 56              st b32 D[$r11+0x158] $r9
00004b4f: b5 b9 57              st b32 D[$r11+0x15c] $r9
00004b52: b5 b9 58              st b32 D[$r11+0x160] $r9
00004b55: b5 b9 59              st b32 D[$r11+0x164] $r9
00004b58: b5 b9 5a              st b32 D[$r11+0x168] $r9
00004b5b: b5 b9 5b              st b32 D[$r11+0x16c] $r9
00004b5e: b5 b9 5c              st b32 D[$r11+0x170] $r9
00004b61: b5 b9 5d              st b32 D[$r11+0x174] $r9
00004b64: b5 b9 5e              st b32 D[$r11+0x178] $r9
00004b67: b5 b9 5f              st b32 D[$r11+0x17c] $r9
00004b6a: b5 b9 60              st b32 D[$r11+0x180] $r9
00004b6d: b5 b9 61              st b32 D[$r11+0x184] $r9
00004b70: b5 b9 62              st b32 D[$r11+0x188] $r9
00004b73: b5 b9 63              st b32 D[$r11+0x18c] $r9
00004b76: b5 b9 64              st b32 D[$r11+0x190] $r9
00004b79: b5 b9 65              st b32 D[$r11+0x194] $r9
00004b7c: b5 b9 66              st b32 D[$r11+0x198] $r9
00004b7f: b5 b9 67              st b32 D[$r11+0x19c] $r9
00004b82: b5 b9 68              st b32 D[$r11+0x1a0] $r9
00004b85: b5 b9 69              st b32 D[$r11+0x1a4] $r9
00004b88: b5 b9 6a              st b32 D[$r11+0x1a8] $r9
00004b8b: b5 b9 6b              st b32 D[$r11+0x1ac] $r9
00004b8e: b5 b9 6c              st b32 D[$r11+0x1b0] $r9
00004b91: b5 b9 6d              st b32 D[$r11+0x1b4] $r9
00004b94: df bb 25 02 9e        mov $r15 0x9e0225bb
00004b99: b5 b9 7f              st b32 D[$r11+0x1fc] $r9
00004b9c: b5 b9 6e              st b32 D[$r11+0x1b8] $r9
00004b9f: b5 b9 6f              st b32 D[$r11+0x1bc] $r9
00004ba2: b5 b9 70              st b32 D[$r11+0x1c0] $r9
00004ba5: b5 b9 71              st b32 D[$r11+0x1c4] $r9
00004ba8: b5 b9 72              st b32 D[$r11+0x1c8] $r9
00004bab: b5 b9 73              st b32 D[$r11+0x1cc] $r9
00004bae: b5 b9 74              st b32 D[$r11+0x1d0] $r9
00004bb1: b5 b9 75              st b32 D[$r11+0x1d4] $r9
00004bb4: b5 b9 76              st b32 D[$r11+0x1d8] $r9
00004bb7: b5 b9 77              st b32 D[$r11+0x1dc] $r9
00004bba: b5 b9 78              st b32 D[$r11+0x1e0] $r9
00004bbd: b5 b9 79              st b32 D[$r11+0x1e4] $r9
00004bc0: b5 b9 7a              st b32 D[$r11+0x1e8] $r9
00004bc3: b5 b9 7b              st b32 D[$r11+0x1ec] $r9
00004bc6: b5 b9 7c              st b32 D[$r11+0x1f0] $r9
00004bc9: b5 b9 7d              st b32 D[$r11+0x1f4] $r9
00004bcc: b5 b9 7e              st b32 D[$r11+0x1f8] $r9
00004bcf: a0 cf                 st b32 D[$r12] $r15
00004bd1: df df 99 34 b7        mov $r15 0xb73499df
00004bd6: b5 cf 01              st b32 D[$r12+0x4] $r15
00004bd9: df 57 a5 f8 6f        mov $r15 0x6ff8a557
00004bde: b5 cf 02              st b32 D[$r12+0x8] $r15
00004be1: df be eb 08 a0        mov $r15 0xa008ebbe
00004be6: b5 cf 03              st b32 D[$r12+0xc] $r15
00004be9: df be 7a d3 fa        mov $r15 0xfad37abe
00004bee: b5 cf 04              st b32 D[$r12+0x10] $r15
00004bf1: df 40 5a 3e 55        mov $r15 0x553e5a40
00004bf6: b5 cf 05              st b32 D[$r12+0x14] $r15
00004bf9: df 8a 08 40 d6        mov $r15 0xd640088a
00004bfe: b5 cf 06              st b32 D[$r12+0x18] $r15
00004c01: df 9a 45 ff 59        mov $r15 0x59ff459a
00004c06: b5 cf 07              st b32 D[$r12+0x1c] $r15
00004c09: df ef 5e ec e1        mov $r15 0xe1ec5eef
00004c0e: b5 cf 08              st b32 D[$r12+0x20] $r15
00004c11: df e7 a6 60 58        mov $r15 0x5860a6e7
00004c16: b5 cf 09              st b32 D[$r12+0x24] $r15
00004c19: df c8 fc bb b0        mov $r15 0xb0bbfcc8
00004c1e: b5 cf 0a              st b32 D[$r12+0x28] $r15
00004c21: df f7 a7 90 7f        mov $r15 0x7f90a7f7
00004c26: b5 cf 0b              st b32 D[$r12+0x2c] $r15
00004c29: df a3 db 06 5a        mov $r15 0x5a06dba3
00004c2e: b5 cf 0c              st b32 D[$r12+0x30] $r15
00004c31: df 30 ae cc c1        mov $r15 0xc1ccae30
00004c36: b5 cf 0d              st b32 D[$r12+0x34] $r15
00004c39: df 79 20 d2 89        mov $r15 0x89d22079
00004c3e: b5 cf 0e              st b32 D[$r12+0x38] $r15
00004c41: df 7a 9d cf 61        mov $r15 0x61cf9d7a
00004c46: b5 cf 0f              st b32 D[$r12+0x3c] $r15
00004c49: df f5 60 b1 fb        mov $r15 0xfbb160f5
00004c4e: b5 cf 10              st b32 D[$r12+0x40] $r15
00004c51: df 08 f5 58 fb        mov $r15 0xfb58f508
00004c56: b5 cf 11              st b32 D[$r12+0x44] $r15
00004c59: df 64 dc e6 27        mov $r15 0x27e6dc64
00004c5e: b5 cf 12              st b32 D[$r12+0x48] $r15
00004c61: df 25 f9 30 a9        mov $r15 0xa930f925
00004c66: b5 cf 13              st b32 D[$r12+0x4c] $r15
00004c69: df a2 aa c1 4f        mov $r15 0x4fc1aaa2
00004c6e: b5 cf 14              st b32 D[$r12+0x50] $r15
00004c71: df 71 7f 8d e2        mov $r15 0xe28d7f71
00004c76: b5 cf 15              st b32 D[$r12+0x54] $r15
00004c79: df 4a fe 78 c7        mov $r15 0xc778fe4a
00004c7e: b5 cf 16              st b32 D[$r12+0x58] $r15
00004c81: df 8b 66 09 17        mov $r15 0x1709668b
00004c86: b5 cf 17              st b32 D[$r12+0x5c] $r15
00004c89: df 84 9f 54 2d        mov $r15 0x2d549f84
00004c8e: b5 cf 18              st b32 D[$r12+0x60] $r15
00004c91: df 48 80 82 17        mov $r15 0x17828048
00004c96: b5 cf 19              st b32 D[$r12+0x64] $r15
00004c99: df c8 3e f0 dc        mov $r15 0xdcf03ec8
00004c9e: b5 cf 1a              st b32 D[$r12+0x68] $r15
00004ca1: df 42 8e 04 6f        mov $r15 0x6f048e42
00004ca6: b5 cf 1b              st b32 D[$r12+0x6c] $r15
00004ca9: df 72 c2 82 e5        mov $r15 0xe582c272
00004cae: b5 cf 1c              st b32 D[$r12+0x70] $r15
00004cb1: df fd 5b 81 24        mov $r15 0x24815bfd
00004cb6: b5 cf 1d              st b32 D[$r12+0x74] $r15
00004cb9: df 93 a5 95 45        mov $r15 0x4595a593
00004cbe: b5 cf 1e              st b32 D[$r12+0x78] $r15
00004cc1: df a6 62 c3 b0        mov $r15 0xb0c362a6
00004cc6: b5 cf 1f              st b32 D[$r12+0x7c] $r15
00004cc9: df 58 97 c8 9a        mov $r15 0x9ac89758
00004cce: b5 cf 20              st b32 D[$r12+0x80] $r15
00004cd1: df 04 04 b0 ac        mov $r15 0xacb00404
00004cd6: b5 cf 21              st b32 D[$r12+0x84] $r15
00004cd9: df ce 39 e6 4d        mov $r15 0x4de639ce
00004cde: b5 cf 22              st b32 D[$r12+0x88] $r15
00004ce1: df c9 46 59 06        mov $r15 0x65946c9
00004ce6: b5 cf 23              st b32 D[$r12+0x8c] $r15
00004ce9: df ee 13 ce 73        mov $r15 0x73ce13ee
00004cee: b5 cf 24              st b32 D[$r12+0x90] $r15
00004cf1: df e5 37 7c 4a        mov $r15 0x4a7c37e5
00004cf6: b5 cf 25              st b32 D[$r12+0x94] $r15
00004cf9: df 52 39 0b 24        mov $r15 0x240b3952
00004cfe: b5 cf 26              st b32 D[$r12+0x98] $r15
00004d01: df 59 bf bc 3d        mov $r15 0x3dbcbf59
00004d06: b5 cf 27              st b32 D[$r12+0x9c] $r15
00004d09: df 2c c3 d6 d8        mov $r15 0xd8d6c32c
00004d0e: b5 cf 28              st b32 D[$r12+0xa0] $r15
00004d11: df 36 e7 72 ad        mov $r15 0xad72e736
00004d16: b5 cf 29              st b32 D[$r12+0xa4] $r15
00004d19: df 15 36 d5 38        mov $r15 0x38d53615
00004d1e: b5 cf 2a              st b32 D[$r12+0xa8] $r15
00004d21: df c0 e7 5c c2        mov $r15 0xc25ce7c0
00004d26: b5 cf 2b              st b32 D[$r12+0xac] $r15
00004d29: df a9 d3 ff 6a        mov $r15 0x6affd3a9
00004d2e: b5 cf 2c              st b32 D[$r12+0xb0] $r15
00004d31: 8f 94 61 77           mov $r15 0x776194
00004d35: b5 cf 2d              st b32 D[$r12+0xb4] $r15
00004d38: df 8e ce ba 39        mov $r15 0x39bace8e
00004d3d: b5 cf 2e              st b32 D[$r12+0xb8] $r15
00004d40: df 78 03 e3 8a        mov $r15 0x8ae30378
00004d45: b5 cf 2f              st b32 D[$r12+0xbc] $r15
00004d48: df 55 41 4b fd        mov $r15 0xfd4b4155
00004d4d: b5 cf 30              st b32 D[$r12+0xc0] $r15
00004d50: df df 40 fa 59        mov $r15 0x59fa40df
00004d55: b5 cf 31              st b32 D[$r12+0xc4] $r15
00004d58: df 4d 13 06 71        mov $r15 0x7106134d
00004d5d: b5 cf 32              st b32 D[$r12+0xc8] $r15
00004d60: df 0f 0f 29 d0        mov $r15 0xd0290f0f
00004d65: b5 cf 33              st b32 D[$r12+0xcc] $r15
00004d68: df 5f e7 77 1e        mov $r15 0x1e77e75f
00004d6d: b5 cf 34              st b32 D[$r12+0xd0] $r15
00004d70: df d4 8a 91 b5        mov $r15 0xb5918ad4
00004d75: b5 cf 35              st b32 D[$r12+0xd4] $r15
00004d78: df 78 85 2e 0e        mov $r15 0xe2e8578
00004d7d: b5 cf 36              st b32 D[$r12+0xd8] $r15
00004d80: df 79 6e c9 48        mov $r15 0x48c96e79
00004d85: b5 cf 37              st b32 D[$r12+0xdc] $r15
00004d88: df 03 97 5a 64        mov $r15 0x645a9703
00004d8d: b5 cf 38              st b32 D[$r12+0xe0] $r15
00004d90: df bf 05 ad a4        mov $r15 0xa4ad05bf
00004d95: b5 cf 39              st b32 D[$r12+0xe4] $r15
00004d98: df 1d 09 e1 b4        mov $r15 0xb4e1091d
00004d9d: b5 cf 3a              st b32 D[$r12+0xe8] $r15
00004da0: df c9 c0 cd 7f        mov $r15 0x7fcdc0c9
00004da5: b5 cf 3b              st b32 D[$r12+0xec] $r15
00004da8: df ea e7 2f 5a        mov $r15 0x5a2fe7ea
00004dad: b5 cf 3c              st b32 D[$r12+0xf0] $r15
00004db0: df d0 0a 77 60        mov $r15 0x60770ad0
00004db5: b5 cf 3d              st b32 D[$r12+0xf4] $r15
00004db8: df 8c 2c 16 13        mov $r15 0x13162c8c
00004dbd: b5 cf 3e              st b32 D[$r12+0xf8] $r15
00004dc0: df 8f 2c 60 ea        mov $r15 0xea602c8f
00004dc5: b5 cf 3f              st b32 D[$r12+0xfc] $r15
00004dc8: df 04 2a 84 1e        mov $r15 0x1e842a04
00004dcd: b5 cf 40              st b32 D[$r12+0x100] $r15
00004dd0: df 60 d6 be 09        mov $r15 0x9bed660
00004dd5: b5 cf 41              st b32 D[$r12+0x104] $r15
00004dd8: df a1 5f e8 fd        mov $r15 0xfde85fa1
00004ddd: b5 cf 42              st b32 D[$r12+0x108] $r15
00004de0: df cc ab 4f bf        mov $r15 0xbf4fabcc
00004de5: b5 cf 43              st b32 D[$r12+0x10c] $r15
00004de8: df ac 9c 65 7f        mov $r15 0x7f659cac
00004ded: b5 cf 44              st b32 D[$r12+0x110] $r15
00004df0: df 1e 80 c7 7d        mov $r15 0x7dc7801e
00004df5: b5 cf 45              st b32 D[$r12+0x114] $r15
00004df8: df 90 06 c4 70        mov $r15 0x70c40690
00004dfd: b5 cf 46              st b32 D[$r12+0x118] $r15
00004e00: df b7 cb 84 48        mov $r15 0x4884cbb7
00004e05: b5 cf 47              st b32 D[$r12+0x11c] $r15
00004e08: df 71 32 b0 21        mov $r15 0x21b03271
00004e0d: b5 cf 48              st b32 D[$r12+0x120] $r15
00004e10: df ab 69 b0 d8        mov $r15 0xd8b069ab
00004e15: b5 cf 49              st b32 D[$r12+0x124] $r15
00004e18: df 0b 84 1c ee        mov $r15 0xee1c840b
00004e1d: b5 cf 4a              st b32 D[$r12+0x128] $r15
00004e20: df 31 94 76 25        mov $r15 0x25769431
00004e25: b5 cf 4b              st b32 D[$r12+0x12c] $r15
00004e28: df 94 29 8d 99        mov $r15 0x998d2994
00004e2d: b5 cf 4c              st b32 D[$r12+0x130] $r15
00004e30: df f3 33 59 3f        mov $r15 0x3f5933f3
00004e35: b5 cf 4d              st b32 D[$r12+0x134] $r15
00004e38: df df c7 1a 11        mov $r15 0x111ac7df
00004e3d: b5 cf 4e              st b32 D[$r12+0x138] $r15
00004e40: df 2c ca 4a 3d        mov $r15 0x3d4aca2c
00004e45: b5 cf 4f              st b32 D[$r12+0x13c] $r15
00004e48: df 9a 05 26 62        mov $r15 0x6226059a
00004e4d: b5 cf 50              st b32 D[$r12+0x140] $r15
00004e50: df d5 14 79 40        mov $r15 0x407914d5
00004e55: b5 cf 51              st b32 D[$r12+0x144] $r15
00004e58: df 36 fd 14 41        mov $r15 0x4114fd36
00004e5d: b5 cf 52              st b32 D[$r12+0x148] $r15
00004e60: df ae 83 11 93        mov $r15 0x931183ae
00004e65: b5 cf 53              st b32 D[$r12+0x14c] $r15
00004e68: df 5b 9b 72 ec        mov $r15 0xec729b5b
00004e6d: b5 cf 58              st b32 D[$r12+0x160] $r15
00004e70: df ce 3c 90 bb        mov $r15 0xbb903cce
00004e75: b5 cf 59              st b32 D[$r12+0x164] $r15
00004e78: df 36 ad 72 ac        mov $r15 0xac72ad36
00004e7d: b5 cf 5a              st b32 D[$r12+0x168] $r15
00004e80: df 81 c8 6c 01        mov $r15 0x16cc881
00004e85: b5 cf 5b              st b32 D[$r12+0x16c] $r15
00004e88: df ba ad 6a 30        mov $r15 0x306aadba
00004e8d: b5 cf 5c              st b32 D[$r12+0x170] $r15
00004e90: df cd cd 04 9f        mov $r15 0x9f04cdcd
00004e95: b5 cf 54              st b32 D[$r12+0x150] $r15
00004e98: df 7e 37 36 19        mov $r15 0x1936377e
00004e9d: b5 cf 55              st b32 D[$r12+0x154] $r15
00004ea0: df f4 44 2d 57        mov $r15 0x572d44f4
00004ea5: b5 cf 56              st b32 D[$r12+0x158] $r15
00004ea8: df d1 d4 64 97        mov $r15 0x9764d4d1
00004ead: b5 cf 57              st b32 D[$r12+0x15c] $r15
00004eb0: df 4a b0 8f c5        mov $r15 0xc58fb04a
00004eb5: b5 cf 5d              st b32 D[$r12+0x174] $r15
00004eb8: df f1 98 88 9b        mov $r15 0x9b8898f1
00004ebd: b5 c9 60              st b32 D[$r12+0x180] $r9
00004ec0: b5 cf 5e              st b32 D[$r12+0x178] $r15
00004ec3: b5 c9 61              st b32 D[$r12+0x184] $r9
00004ec6: df a5 2b a1 46        mov $r15 0x46a12ba5
00004ecb: b5 c9 62              st b32 D[$r12+0x188] $r9
00004ece: b5 cf 5f              st b32 D[$r12+0x17c] $r15
00004ed1: b5 c9 63              st b32 D[$r12+0x18c] $r9
00004ed4: b5 c9 64              st b32 D[$r12+0x190] $r9
00004ed7: b5 c9 65              st b32 D[$r12+0x194] $r9
00004eda: b5 c9 66              st b32 D[$r12+0x198] $r9
00004edd: b5 c9 67              st b32 D[$r12+0x19c] $r9
00004ee0: b5 c9 68              st b32 D[$r12+0x1a0] $r9
00004ee3: b5 c9 69              st b32 D[$r12+0x1a4] $r9
00004ee6: b5 c9 6a              st b32 D[$r12+0x1a8] $r9
00004ee9: b5 c9 6b              st b32 D[$r12+0x1ac] $r9
00004eec: b5 c9 6c              st b32 D[$r12+0x1b0] $r9
00004eef: b5 c9 6d              st b32 D[$r12+0x1b4] $r9
00004ef2: b5 c9 6e              st b32 D[$r12+0x1b8] $r9
00004ef5: b5 c9 6f              st b32 D[$r12+0x1bc] $r9
00004ef8: b5 c9 70              st b32 D[$r12+0x1c0] $r9
00004efb: b5 c9 71              st b32 D[$r12+0x1c4] $r9
00004efe: b5 c9 72              st b32 D[$r12+0x1c8] $r9
00004f01: b5 c9 73              st b32 D[$r12+0x1cc] $r9
00004f04: b5 c9 74              st b32 D[$r12+0x1d0] $r9
00004f07: b5 c9 75              st b32 D[$r12+0x1d4] $r9
00004f0a: df 68 8f 50 c6        mov $r15 0xc6508f68
00004f0f: b5 c9 7f              st b32 D[$r12+0x1fc] $r9
00004f12: b5 c9 76              st b32 D[$r12+0x1d8] $r9
00004f15: b5 c9 77              st b32 D[$r12+0x1dc] $r9
00004f18: b5 c9 78              st b32 D[$r12+0x1e0] $r9
00004f1b: b5 c9 79              st b32 D[$r12+0x1e4] $r9
00004f1e: b5 c9 7a              st b32 D[$r12+0x1e8] $r9
00004f21: b5 c9 7b              st b32 D[$r12+0x1ec] $r9
00004f24: b5 c9 7c              st b32 D[$r12+0x1f0] $r9
00004f27: b5 c9 7d              st b32 D[$r12+0x1f4] $r9
00004f2a: b5 c9 7e              st b32 D[$r12+0x1f8] $r9
00004f2d: a0 df                 st b32 D[$r13] $r15
00004f2f: df a7 e9 7a 98        mov $r15 0x987ae9a7
00004f34: b5 df 01              st b32 D[$r13+0x4] $r15
00004f37: df e0 1e b5 7e        mov $r15 0x7eb51ee0
00004f3c: b5 df 02              st b32 D[$r13+0x8] $r15
00004f3f: df 51 6d e4 16        mov $r15 0x16e46d51
00004f44: b5 df 03              st b32 D[$r13+0xc] $r15
00004f47: df e9 09 ea ec        mov $r15 0xecea09e9
00004f4c: b5 df 04              st b32 D[$r13+0x10] $r15
00004f4f: df ba 5c 89 59        mov $r15 0x59895cba
00004f54: b5 df 05              st b32 D[$r13+0x14] $r15
00004f57: df 0d 76 92 eb        mov $r15 0xeb92760d
00004f5c: b5 df 06              st b32 D[$r13+0x18] $r15
00004f5f: df 39 f8 0f ab        mov $r15 0xab0ff839
00004f64: b5 df 07              st b32 D[$r13+0x1c] $r15
00004f67: df 8e 07 7b ff        mov $r15 0xff7b078e
00004f6c: b5 df 08              st b32 D[$r13+0x20] $r15
00004f6f: df de 27 ca 3c        mov $r15 0x3cca27de
00004f74: b5 df 09              st b32 D[$r13+0x24] $r15
00004f77: df be 94 c6 59        mov $r15 0x59c694be
00004f7c: b5 df 0a              st b32 D[$r13+0x28] $r15
00004f7f: df 5d 79 8e e3        mov $r15 0xe38e795d
00004f84: b5 df 0b              st b32 D[$r13+0x2c] $r15
00004f87: df e2 6c 0a 6c        mov $r15 0x6c0a6ce2
00004f8c: b5 df 0c              st b32 D[$r13+0x30] $r15
00004f8f: df 26 a5 71 a5        mov $r15 0xa571a526
00004f94: b5 df 0d              st b32 D[$r13+0x34] $r15
00004f97: df bc 68 7f f9        mov $r15 0xf97f68bc
00004f9c: b5 df 0e              st b32 D[$r13+0x38] $r15
00004f9f: df 87 ef c6 64        mov $r15 0x64c6ef87
00004fa4: b5 df 0f              st b32 D[$r13+0x3c] $r15
00004fa7: df 93 f0 ee 15        mov $r15 0x15eef093
00004fac: b5 df 10              st b32 D[$r13+0x40] $r15
00004faf: df 5c 52 c7 3e        mov $r15 0x3ec7525c
00004fb4: b5 df 11              st b32 D[$r13+0x44] $r15
00004fb7: df 91 2a 6b fc        mov $r15 0xfc6b2a91
00004fbc: b5 df 12              st b32 D[$r13+0x48] $r15
00004fbf: df 96 1d a6 48        mov $r15 0x48a61d96
00004fc4: b5 df 13              st b32 D[$r13+0x4c] $r15
00004fc7: df 9c 7e dd 88        mov $r15 0x88dd7e9c
00004fcc: b5 df 14              st b32 D[$r13+0x50] $r15
00004fcf: df 64 f4 cd a6        mov $r15 0xa6cdf464
00004fd4: b5 df 15              st b32 D[$r13+0x54] $r15
00004fd7: df 3e e8 01 24        mov $r15 0x2401e83e
00004fdc: b5 df 16              st b32 D[$r13+0x58] $r15
00004fdf: df 86 0d 69 b2        mov $r15 0xb2690d86
00004fe4: b5 df 17              st b32 D[$r13+0x5c] $r15
00004fe7: df bb 6e cd 96        mov $r15 0x96cd6ebb
00004fec: b5 df 18              st b32 D[$r13+0x60] $r15
00004fef: df 21 38 9b b9        mov $r15 0xb99b3821
00004ff4: b5 df 19              st b32 D[$r13+0x64] $r15
00004ff7: df 55 6d bc ee        mov $r15 0xeebc6d55
00004ffc: b5 df 1a              st b32 D[$r13+0x68] $r15
00004fff: df 8c 41 e2 d0        mov $r15 0xd0e2418c
00005004: b5 df 1b              st b32 D[$r13+0x6c] $r15
00005007: df e7 bf 5f 8b        mov $r15 0x8b5fbfe7
0000500c: b5 df 1c              st b32 D[$r13+0x70] $r15
0000500f: df b9 ca 78 2a        mov $r15 0x2a78cab9
00005014: b5 df 1d              st b32 D[$r13+0x74] $r15
00005017: df a0 a1 a4 71        mov $r15 0x71a4a1a0
0000501c: b5 df 1e              st b32 D[$r13+0x78] $r15
0000501f: df 3d 2b 7c 36        mov $r15 0x367c2b3d
00005024: b5 df 1f              st b32 D[$r13+0x7c] $r15
00005027: df 3e 5b fe d5        mov $r15 0xd5fe5b3e
0000502c: b5 df 20              st b32 D[$r13+0x80] $r15
0000502f: df 96 b1 4d 13        mov $r15 0x134db196
00005034: b5 df 21              st b32 D[$r13+0x84] $r15
00005037: df 8c 94 45 50        mov $r15 0x5045948c
0000503c: b5 df 22              st b32 D[$r13+0x88] $r15
0000503f: df 7d ca 28 03        mov $r15 0x328ca7d
00005044: b5 df 23              st b32 D[$r13+0x8c] $r15
00005047: df e6 c2 4e 25        mov $r15 0x254ec2e6
0000504c: b5 df 24              st b32 D[$r13+0x90] $r15
0000504f: df 2b f3 77 22        mov $r15 0x2277f32b
00005054: b5 df 25              st b32 D[$r13+0x94] $r15
00005057: df 9a 0e 6a a7        mov $r15 0xa76a0e9a
0000505c: b5 df 26              st b32 D[$r13+0x98] $r15
0000505f: df c0 c7 b8 79        mov $r15 0x79b8c7c0
00005064: b5 df 27              st b32 D[$r13+0x9c] $r15
00005067: df e0 dd 60 df        mov $r15 0xdf60dde0
0000506c: b5 df 28              st b32 D[$r13+0xa0] $r15
0000506f: df c1 80 3c 6e        mov $r15 0x6e3c80c1
00005074: b5 df 29              st b32 D[$r13+0xa4] $r15
00005077: df 34 b3 29 f7        mov $r15 0xf729b334
0000507c: b5 df 2a              st b32 D[$r13+0xa8] $r15
0000507f: df 55 a6 80 2f        mov $r15 0x2f80a655
00005084: b5 df 2b              st b32 D[$r13+0xac] $r15
00005087: df f4 d3 01 94        mov $r15 0x9401d3f4
0000508c: b5 df 2c              st b32 D[$r13+0xb0] $r15
0000508f: df 6a a8 a6 4a        mov $r15 0x4aa6a86a
00005094: b5 df 2d              st b32 D[$r13+0xb4] $r15
00005097: df 50 4f 69 1f        mov $r15 0x1f694f50
0000509c: b5 df 2e              st b32 D[$r13+0xb8] $r15
0000509f: df d8 26 64 12        mov $r15 0x126426d8
000050a4: b5 df 2f              st b32 D[$r13+0xbc] $r15
000050a7: df b8 eb f8 f9        mov $r15 0xf9f8ebb8
000050ac: b5 df 30              st b32 D[$r13+0xc0] $r15
000050af: df 1f e2 6d a2        mov $r15 0xa26de21f
000050b4: b5 df 31              st b32 D[$r13+0xc4] $r15
000050b7: df c7 7f 27 46        mov $r15 0x46277fc7
000050bc: b5 df 32              st b32 D[$r13+0xc8] $r15
000050bf: df 50 50 80 bc        mov $r15 0xbc805050
000050c4: b5 df 33              st b32 D[$r13+0xcc] $r15
000050c7: df 06 0a 7d f0        mov $r15 0xf07d0a06
000050cc: b5 df 34              st b32 D[$r13+0xd0] $r15
000050cf: df cf 5f b2 33        mov $r15 0x33b25fcf
000050d4: b5 df 35              st b32 D[$r13+0xd4] $r15
000050d7: df 81 90 a7 4c        mov $r15 0x4ca79081
000050dc: b5 df 36              st b32 D[$r13+0xd8] $r15
000050df: df 8e 43 74 74        mov $r15 0x7474438e
000050e4: b5 df 37              st b32 D[$r13+0xdc] $r15
000050e7: df ae 2a d9 a8        mov $r15 0xa8d92aae
000050ec: b5 df 38              st b32 D[$r13+0xe0] $r15
000050ef: df 71 24 96 ca        mov $r15 0xca962471
000050f4: b5 df 39              st b32 D[$r13+0xe4] $r15
000050f7: df 67 a2 51 62        mov $r15 0x6251a267
000050fc: b5 df 3a              st b32 D[$r13+0xe8] $r15
000050ff: df 53 b1 a9 11        mov $r15 0x11a9b153
00005104: b5 df 3b              st b32 D[$r13+0xec] $r15
00005107: df ce 11 00 92        mov $r15 0x920011ce
0000510c: b5 df 3c              st b32 D[$r13+0xf0] $r15
0000510f: df 68 ca 9f fc        mov $r15 0xfc9fca68
00005114: b5 df 3d              st b32 D[$r13+0xf4] $r15
00005117: df 22 be 0d a6        mov $r15 0xa60dbe22
0000511c: b5 df 3e              st b32 D[$r13+0xf8] $r15
0000511f: df 2d 0e 8f 37        mov $r15 0x378f0e2d
00005124: b5 df 3f              st b32 D[$r13+0xfc] $r15
00005127: df db 8d 82 50        mov $r15 0x50828ddb
0000512c: b5 df 40              st b32 D[$r13+0x100] $r15
0000512f: df 4c b7 64 16        mov $r15 0x1664b74c
00005134: b5 df 41              st b32 D[$r13+0x104] $r15
00005137: df c8 a6 be 5f        mov $r15 0x5fbea6c8
0000513c: b5 df 42              st b32 D[$r13+0x108] $r15
0000513f: df bf 66 b1 51        mov $r15 0x51b166bf
00005144: b5 df 43              st b32 D[$r13+0x10c] $r15
00005147: df 29 a4 a7 1a        mov $r15 0x1aa7a429
0000514c: b5 df 44              st b32 D[$r13+0x110] $r15
0000514f: df d7 c1 43 2e        mov $r15 0x2e43c1d7
00005154: b5 df 45              st b32 D[$r13+0x114] $r15
00005157: df a7 4c 7a b1        mov $r15 0xb17a4ca7
0000515c: b5 df 46              st b32 D[$r13+0x118] $r15
0000515f: df 40 cf 8c be        mov $r15 0xbe8ccf40
00005164: b5 df 47              st b32 D[$r13+0x11c] $r15
00005167: df 8f c3 23 1c        mov $r15 0x1c23c38f
0000516c: b5 df 48              st b32 D[$r13+0x120] $r15
0000516f: b8 ff fd 1e 02        sub b32 $r15 $r15 0x1efd
00005174: b5 df 49              st b32 D[$r13+0x124] $r15
00005177: df 42 1d cf d3        mov $r15 0xd3cf1d42
0000517c: b5 df 4a              st b32 D[$r13+0x128] $r15
0000517f: df d5 c1 71 64        mov $r15 0x6471c1d5
00005184: b5 df 4b              st b32 D[$r13+0x12c] $r15
00005187: df 76 22 09 f8        mov $r15 0xf8092276
0000518c: b5 df 4c              st b32 D[$r13+0x130] $r15
0000518f: df 6c 24 a1 a2        mov $r15 0xa2a1246c
00005194: b5 df 4d              st b32 D[$r13+0x134] $r15
00005197: df 05 97 37 1f        mov $r15 0x1f379705
0000519c: b5 df 4e              st b32 D[$r13+0x138] $r15
0000519f: df 05 f3 f8 25        mov $r15 0x25f8f305
000051a4: b5 df 4f              st b32 D[$r13+0x13c] $r15
000051a7: df a7 c2 a8 ee        mov $r15 0xeea8c2a7
000051ac: b5 df 50              st b32 D[$r13+0x140] $r15
000051af: df c1 1f d5 fb        mov $r15 0xfbd51fc1
000051b4: b5 df 51              st b32 D[$r13+0x144] $r15
000051b7: df d9 97 a4 89        mov $r15 0x89a497d9
000051bc: b5 df 52              st b32 D[$r13+0x148] $r15
000051bf: df 31 d3 d6 c4        mov $r15 0xc4d6d331
000051c4: b5 df 53              st b32 D[$r13+0x14c] $r15
000051c7: df 84 89 13 5e        mov $r15 0x5e138984
000051cc: b5 df 54              st b32 D[$r13+0x150] $r15
000051cf: df 2e 37 68 f6        mov $r15 0xf668372e
000051d4: b5 df 55              st b32 D[$r13+0x154] $r15
000051d7: df 74 7e 4d 44        mov $r15 0x444d7e74
000051dc: b5 df 56              st b32 D[$r13+0x158] $r15
000051df: df 60 ef de 3d        mov $r15 0x3ddeef60
000051e4: b5 df 57              st b32 D[$r13+0x15c] $r15
000051e7: df 94 6f 86 30        mov $r15 0x30866f94
000051ec: b5 df 58              st b32 D[$r13+0x160] $r15
000051ef: df 61 05 65 ef        mov $r15 0xef650561
000051f4: b5 df 59              st b32 D[$r13+0x164] $r15
000051f7: df c9 09 59 a5        mov $r15 0xa55909c9
000051fc: b5 df 5a              st b32 D[$r13+0x168] $r15
000051ff: df 95 3d e8 60        mov $r15 0x60e83d95
00005204: b5 df 5b              st b32 D[$r13+0x16c] $r15
00005207: df 95 ec 94 2c        mov $r15 0x2c94ec95
0000520c: b5 df 5c              st b32 D[$r13+0x170] $r15
0000520f: df 9e 82 ca 90        mov $r15 0x90ca829e
00005214: b5 df 5d              st b32 D[$r13+0x174] $r15
00005217: df 8b 6c bb 64        mov $r15 0x64bb6c8b
0000521c: b5 d9 60              st b32 D[$r13+0x180] $r9
0000521f: b5 df 5e              st b32 D[$r13+0x178] $r15
00005222: b5 d9 61              st b32 D[$r13+0x184] $r9
00005225: b5 d9 62              st b32 D[$r13+0x188] $r9
00005228: b5 d9 63              st b32 D[$r13+0x18c] $r9
0000522b: b5 d9 64              st b32 D[$r13+0x190] $r9
0000522e: b5 d9 65              st b32 D[$r13+0x194] $r9
00005231: b5 d9 66              st b32 D[$r13+0x198] $r9
00005234: b5 d9 67              st b32 D[$r13+0x19c] $r9
00005237: b5 d9 68              st b32 D[$r13+0x1a0] $r9
0000523a: b5 d9 69              st b32 D[$r13+0x1a4] $r9
0000523d: b5 d9 6a              st b32 D[$r13+0x1a8] $r9
00005240: b5 d9 6b              st b32 D[$r13+0x1ac] $r9
00005243: b5 d9 6c              st b32 D[$r13+0x1b0] $r9
00005246: b5 d9 6d              st b32 D[$r13+0x1b4] $r9
00005249: b5 d9 6e              st b32 D[$r13+0x1b8] $r9
0000524c: b5 d9 6f              st b32 D[$r13+0x1bc] $r9
0000524f: b5 d9 70              st b32 D[$r13+0x1c0] $r9
00005252: b5 d9 71              st b32 D[$r13+0x1c4] $r9
00005255: b5 d9 72              st b32 D[$r13+0x1c8] $r9
00005258: b5 d9 73              st b32 D[$r13+0x1cc] $r9
0000525b: b5 d9 74              st b32 D[$r13+0x1d0] $r9
0000525e: b5 d9 75              st b32 D[$r13+0x1d4] $r9
00005261: b5 d9 76              st b32 D[$r13+0x1d8] $r9
00005264: b5 d9 77              st b32 D[$r13+0x1dc] $r9
00005267: b5 d9 78              st b32 D[$r13+0x1e0] $r9
0000526a: b5 d9 79              st b32 D[$r13+0x1e4] $r9
0000526d: b5 d9 7a              st b32 D[$r13+0x1e8] $r9
00005270: b5 d9 7b              st b32 D[$r13+0x1ec] $r9
00005273: b5 d9 7c              st b32 D[$r13+0x1f0] $r9
00005276: df 9e 5d 8a 82        mov $r15 0x828a5d9e
0000527b: b5 df 5f              st b32 D[$r13+0x17c] $r15
0000527e: b5 d9 7d              st b32 D[$r13+0x1f4] $r9
00005281: bd a4                 clear b32 $r10
00005283: b5 d9 7f              st b32 D[$r13+0x1fc] $r9
00005286: b5 d9 7e              st b32 D[$r13+0x1f8] $r9
00005289: 3e 8f 52 00           lbra 0x528f
0000528d: 0a 1c               B mov $r10 0x1c
0000528f: fe 49 01            B mov $r9 $sp
00005292: bf 9f                 ld b32 $r15 D[$r9]
00005294: 89 40 61 00           mov $r9 0x6140
00005298: bf 99                 ld b32 $r9 D[$r9]
0000529a: a6 f9                 cmp b32 $r15 $r9
0000529c: f4 0b 07              bra e 0x52a3
0000529f: 7e 1b 81 00           lcall 0x811b
000052a3: f4 30 04            B add $sp 0x4
000052a6: f8 00                 ret

000052a8: 8f 40 61 00        C  mov $r15 0x6140
000052ac: bf ff                 ld b32 $r15 D[$r15]
000052ae: f4 30 fc              add $sp -0x4
000052b1: fe 49 01              mov $r9 $sp
000052b4: 0e 1c                 mov $r14 0x1c
000052b6: a0 9f                 st b32 D[$r9] $r15
000052b8: 49 00 01              mov $r9 0x100
000052bb: b3 a4 00 0b           bra b32 $r10 0x0 ne 0x52c6
000052bf: 3e 9b 53 00           lbra 0x539b
000052c3: bc 99 90            B add b32 $r9 $r9 $r9
000052c6: a6 9b               B cmp b32 $r9 $r11
000052c8: f4 08 fb              bra b 0x52c3
000052cb: b6 95 05              shr b32 $r9 0x5
000052ce: a0 a9                 st b32 D[$r10] $r9
000052d0: b3 ba 00 02 7f        bra b32 $r11 0x200 e 0x534f
000052d5: b1 b6 00 02           cmp b32 $r11 0x200
000052d9: f4 0c 2b              bra a 0x5304
000052dc: b3 ba e0 00 57        bra b32 $r11 0xe0 e 0x5333
000052e1: b1 b6 e0 00           cmp b32 $r11 0xe0
000052e5: f4 0c 11              bra a 0x52f6
000052e8: b3 ba a0 00 4b        bra b32 $r11 0xa0 e 0x5333
000052ed: b3 be c0 00 40        bra b32 $r11 0xc0 ne 0x532d
000052f2: 3e 33 53 00           lbra 0x5333
000052f6: b3 ba 00 01 48      B bra b32 $r11 0x100 e 0x533e
000052fb: b3 be 80 01 32        bra b32 $r11 0x180 ne 0x532d
00005300: 3e 45 53 00           lbra 0x5345
00005304: b3 ba 00 06 60      B bra b32 $r11 0x600 e 0x5364
00005309: b1 b6 00 06           cmp b32 $r11 0x600
0000530d: f4 0c 11              bra a 0x531e
00005310: b3 ba 00 03 46        bra b32 $r11 0x300 e 0x5356
00005315: b3 be 00 04 18        bra b32 $r11 0x400 ne 0x532d
0000531a: 3e 5d 53 00           lbra 0x535d
0000531e: b3 ba 00 0c 54      B bra b32 $r11 0xc00 e 0x5372
00005323: b3 ba 00 10 56        bra b32 $r11 0x1000 e 0x5379
00005328: b3 ba 00 08 43        bra b32 $r11 0x800 e 0x536b
0000532d: 0e 62               B mov $r14 0x62
0000532f: 3e 9b 53 00           lbra 0x539b
00005333: c7 b9 e5            B extr $r9 $r11 0x5:0xc
00005336: f1 95 00 02           or $r9 0x200
0000533a: 3e 48 53 00           lbra 0x5348
0000533e: 49 00 02            B mov $r9 0x200
00005341: 3e 48 53 00           lbra 0x5348
00005345: 49 0c 03            B mov $r9 0x30c
00005348: b5 a9 01            B st b32 D[$r10+0x4] $r9
0000534b: 3e b1 53 00           lbra 0x53b1
0000534f: 49 00 03            B mov $r9 0x300
00005352: 3e 48 53 00           lbra 0x5348
00005356: 49 18 04            B mov $r9 0x418
00005359: 3e 48 53 00           lbra 0x5348
0000535d: b5 ab 01            B st b32 D[$r10+0x4] $r11
00005360: 3e b1 53 00           lbra 0x53b1
00005364: 49 30 05            B mov $r9 0x530
00005367: 3e 48 53 00           lbra 0x5348
0000536b: 49 00 05            B mov $r9 0x500
0000536e: 3e 48 53 00           lbra 0x5348
00005372: 49 60 06            B mov $r9 0x660
00005375: 3e 48 53 00           lbra 0x5348
00005379: 49 00 06            B mov $r9 0x600
0000537c: 3e 48 53 00           lbra 0x5348
00005380: 4b 2c 01            B mov $r11 0x12c
00005383: 0c 01                 mov $r12 0x1
00005385: 7e 23 0c 00           lcall 0xc23
00005389: b2 ae                 mov b32 $r14 $r10
0000538b: b3 ad 00 10 00        bra b32 $r10 0x0 ne 0x539b
00005390: 4b 44 40              mov $r11 0x4044
00005393: bd c4                 clear b32 $r12
00005395: 7e 23 0c 00           lcall 0xc23
00005399: b2 ae                 mov b32 $r14 $r10
0000539b: fe 49 01            B mov $r9 $sp
0000539e: bf 9f                 ld b32 $r15 D[$r9]
000053a0: 89 40 61 00           mov $r9 0x6140
000053a4: bf 99                 ld b32 $r9 D[$r9]
000053a6: b2 ea                 mov b32 $r10 $r14
000053a8: a6 f9                 cmp b32 $r15 $r9
000053aa: f4 0b 20              bra e 0x53ca
000053ad: 3e c6 53 00           lbra 0x53c6
000053b1: bd a4               B clear b32 $r10
000053b3: 4b 04 01              mov $r11 0x104
000053b6: 0c 01                 mov $r12 0x1
000053b8: 7e 23 0c 00           lcall 0xc23
000053bc: b2 ae                 mov b32 $r14 $r10
000053be: b3 a4 00 dd           bra b32 $r10 0x0 ne 0x539b
000053c2: 3e 80 53 00           lbra 0x5380
000053c6: 7e 1b 81 00         B lcall 0x811b
000053ca: f4 30 04            B add $sp 0x4
000053cd: f8 00                 ret

000053cf: 8f 40 61 00        C  mov $r15 0x6140
000053d3: bf ff                 ld b32 $r15 D[$r15]
000053d5: f4 30 fc              add $sp -0x4
000053d8: fe 49 01              mov $r9 $sp
000053db: bd a4                 clear b32 $r10
000053dd: a0 9f                 st b32 D[$r9] $r15
000053df: 4b 18 01              mov $r11 0x118
000053e2: 0c 01                 mov $r12 0x1
000053e4: 7e 23 0c 00           lcall 0xc23
000053e8: b3 a0 00 06           bra b32 $r10 0x0 e 0x53ee
000053ec: 0a 11                 mov $r10 0x11
000053ee: fe 49 01            B mov $r9 $sp
000053f1: bf 9f                 ld b32 $r15 D[$r9]
000053f3: 89 40 61 00           mov $r9 0x6140
000053f7: bf 99                 ld b32 $r9 D[$r9]
000053f9: a6 f9                 cmp b32 $r15 $r9
000053fb: f4 0b 07              bra e 0x5402
000053fe: 7e 1b 81 00           lcall 0x811b
00005402: f4 30 04            B add $sp 0x4
00005405: f8 00                 ret

00005407: f4 30 f8           C  add $sp -0x8
0000540a: 8f 40 61 00           mov $r15 0x6140
0000540e: f9 32                 mpush $r3
00005410: bf ff                 ld b32 $r15 D[$r15]
00005412: fe 49 01              mov $r9 $sp
00005415: 90 99 14              add b32 $r9 $r9 0x14
00005418: b2 a0                 mov b32 $r0 $r10
0000541a: b2 b1                 mov b32 $r1 $r11
0000541c: b2 c3                 mov b32 $r3 $r12
0000541e: a0 9f                 st b32 D[$r9] $r15
00005420: bd a4                 clear b32 $r10
00005422: 4b 3c 40              mov $r11 0x403c
00005425: bd c4                 clear b32 $r12
00005427: 7e 23 0c 00           lcall 0xc23
0000542b: b2 ae                 mov b32 $r14 $r10
0000542d: b3 ad 00 3a 01        bra b32 $r10 0x0 ne 0x5567
00005432: 4b 24 40              mov $r11 0x4024
00005435: bd c4                 clear b32 $r12
00005437: 7e 23 0c 00           lcall 0xc23
0000543b: b2 ae                 mov b32 $r14 $r10
0000543d: b3 ad 00 2a 01        bra b32 $r10 0x0 ne 0x5567
00005442: 4b 10 40              mov $r11 0x4010
00005445: bd c4                 clear b32 $r12
00005447: 7e 23 0c 00           lcall 0xc23
0000544b: b2 ae                 mov b32 $r14 $r10
0000544d: b3 ad 00 1a 01        bra b32 $r10 0x0 ne 0x5567
00005452: e4 0c ff 0f           and $r12 $r0 0xfff
00005456: 4b 04 40              mov $r11 0x4004
00005459: 7e 23 0c 00           lcall 0xc23
0000545d: b2 ae                 mov b32 $r14 $r10
0000545f: b3 ad 00 08 01        bra b32 $r10 0x0 ne 0x5567
00005464: 4b 40 40              mov $r11 0x4040
00005467: dc 00 00 00 40        mov $r12 0x40000000
0000546c: 7e 23 0c 00           lcall 0xc23
00005470: b2 ae                 mov b32 $r14 $r10
00005472: b3 ad 00 f5 00        bra b32 $r10 0x0 ne 0x5567
00005477: 4b 20 40              mov $r11 0x4020
0000547a: dc 00 00 00 40        mov $r12 0x40000000
0000547f: 7e 23 0c 00           lcall 0xc23
00005483: b2 ae                 mov b32 $r14 $r10
00005485: b3 ad 00 e2 00        bra b32 $r10 0x0 ne 0x5567
0000548a: dc 00 00 00 80        mov $r12 0x80000000
0000548f: 4b 00 40              mov $r11 0x4000
00005492: ff 1c c5              or $r12 $r1 $r12
00005495: 7e 23 0c 00           lcall 0xc23
00005499: b2 ae                 mov b32 $r14 $r10
0000549b: b3 ad 00 cc 00        bra b32 $r10 0x0 ne 0x5567
000054a0: 4a 00 0b              mov $r10 0xb00
000054a3: fe 40 01              mov $r0 $sp
000054a6: 7e d2 85 00           lcall 0x85d2
000054aa: 90 00 10              add b32 $r0 $r0 0x10
000054ad: b2 a1                 mov b32 $r1 $r10
000054af: d2 00 00 00 40        mov $r2 0x40000000
000054b4: 4a 00 0b            B mov $r10 0xb00
000054b7: 7e d2 85 00           lcall 0x85d2
000054bb: bb a1 02              sub b32 $r10 $r1
000054be: a6 a3                 cmp b32 $r10 $r3
000054c0: f4 0d 09              bra be 0x54c9
000054c3: 0e 6c                 mov $r14 0x6c
000054c5: 3e 67 55 00           lbra 0x5567
000054c9: bd a4               B clear b32 $r10
000054cb: 4b 20 40              mov $r11 0x4020
000054ce: b2 0c                 mov b32 $r12 $r0
000054d0: 7e 03 0d 00           lcall 0xd03
000054d4: b2 ae                 mov b32 $r14 $r10
000054d6: b3 ad 00 91 00        bra b32 $r10 0x0 ne 0x5567
000054db: bf 09                 ld b32 $r9 D[$r0]
000054dd: fd 92 04              and $r9 $r2
000054e0: f4 0b d4              bra e 0x54b4
000054e3: 4b 20 40              mov $r11 0x4020
000054e6: dc 00 00 00 40        mov $r12 0x40000000
000054eb: 7e 23 0c 00           lcall 0xc23
000054ef: b2 ae                 mov b32 $r14 $r10
000054f1: b3 a4 00 76           bra b32 $r10 0x0 ne 0x5567
000054f5: 4b 08 40              mov $r11 0x4008
000054f8: b2 0c                 mov b32 $r12 $r0
000054fa: 7e 03 0d 00           lcall 0xd03
000054fe: b2 ae                 mov b32 $r14 $r10
00005500: b3 a4 00 67           bra b32 $r10 0x0 ne 0x5567
00005504: bf 09                 ld b32 $r9 D[$r0]
00005506: c7 99 f0              extr $r9 $r9 0x10:0x17
00005509: b3 90 04 56           bra b32 $r9 0x4 e 0x555f
0000550d: b0 96 04              cmp b32 $r9 0x4
00005510: f4 0c 1d              bra a 0x552d
00005513: b3 90 01 46           bra b32 $r9 0x1 e 0x5559
00005517: b0 96 01              cmp b32 $r9 0x1
0000551a: f4 08 4d              bra b 0x5567
0000551d: 0e 64                 mov $r14 0x64
0000551f: b3 90 02 48           bra b32 $r9 0x2 e 0x5567
00005523: 0e 65                 mov $r14 0x65
00005525: b3 94 03 40           bra b32 $r9 0x3 ne 0x5565
00005529: 3e 67 55 00           lbra 0x5567
0000552d: 0e 69               B mov $r14 0x69
0000552f: b3 90 07 38           bra b32 $r9 0x7 e 0x5567
00005533: b0 96 07              cmp b32 $r9 0x7
00005536: f4 0c 13              bra a 0x5549
00005539: 0e 67                 mov $r14 0x67
0000553b: b3 90 05 2c           bra b32 $r9 0x5 e 0x5567
0000553f: 0e 68                 mov $r14 0x68
00005541: b3 94 06 24           bra b32 $r9 0x6 ne 0x5565
00005545: 3e 67 55 00           lbra 0x5567
00005549: 0e 6a               B mov $r14 0x6a
0000554b: b3 90 08 1c           bra b32 $r9 0x8 e 0x5567
0000554f: 0e 6b                 mov $r14 0x6b
00005551: b3 94 09 14           bra b32 $r9 0x9 ne 0x5565
00005555: 3e 67 55 00           lbra 0x5567
00005559: 0e 63               B mov $r14 0x63
0000555b: 3e 67 55 00           lbra 0x5567
0000555f: 0e 66               B mov $r14 0x66
00005561: 3e 67 55 00           lbra 0x5567
00005565: 0e 6d               B mov $r14 0x6d
00005567: fe 49 01            B mov $r9 $sp
0000556a: 90 99 14              add b32 $r9 $r9 0x14
0000556d: bf 9f                 ld b32 $r15 D[$r9]
0000556f: 89 40 61 00           mov $r9 0x6140
00005573: bf 99                 ld b32 $r9 D[$r9]
00005575: b2 ea                 mov b32 $r10 $r14
00005577: a6 f9                 cmp b32 $r15 $r9
00005579: f4 0b 07              bra e 0x5580
0000557c: 7e 1b 81 00           lcall 0x811b
00005580: fb 35 08            B mpopaddret $r3 0x8

00005583: f4 30 fc           C  add $sp -0x4
00005586: 89 40 61 00           mov $r9 0x6140
0000558a: f9 12                 mpush $r1
0000558c: bf 99                 ld b32 $r9 D[$r9]
0000558e: fe 4f 01              mov $r15 $sp
00005591: 90 ff 08              add b32 $r15 $r15 0x8
00005594: b2 a1                 mov b32 $r1 $r10
00005596: a0 f9                 st b32 D[$r15] $r9
00005598: b2 b0                 mov b32 $r0 $r11
0000559a: b3 c9 00 92 00        bra b32 $r12 0x0 e 0x562c
0000559f: b3 a9 00 8d 00        bra b32 $r10 0x0 e 0x562c
000055a4: b0 b6 01              cmp b32 $r11 0x1
000055a7: f4 0c 4b              bra a 0x55f2
000055aa: bf ad                 ld b32 $r13 D[$r10]
000055ac: bd b4                 clear b32 $r11
000055ae: 0a 03                 mov $r10 0x3
000055b0: 7e bf 88 00           lcall 0x88bf
000055b4: b3 a4 00 7a           bra b32 $r10 0x0 ne 0x562e
000055b8: b3 04 01 76           bra b32 $r0 0x1 ne 0x562e
000055bc: 98 1b 01              ld b32 $r11 D[$r1+0x4]
000055bf: 0a 11                 mov $r10 0x11
000055c1: dc 00 00 00 a0        mov $r12 0xa0000000
000055c6: 7e 07 54 00           lcall 0x5407
000055ca: b3 a4 00 64           bra b32 $r10 0x0 ne 0x562e
000055ce: 98 1b 01              ld b32 $r11 D[$r1+0x4]
000055d1: 0a 10                 mov $r10 0x10
000055d3: dc 00 00 00 a0        mov $r12 0xa0000000
000055d8: 7e 07 54 00           lcall 0x5407
000055dc: b3 a4 00 52           bra b32 $r10 0x0 ne 0x562e
000055e0: 98 1b 01              ld b32 $r11 D[$r1+0x4]
000055e3: dc 00 00 00 a0        mov $r12 0xa0000000
000055e8: 0a 12                 mov $r10 0x12
000055ea: 7e 07 54 00           lcall 0x5407
000055ee: 3e 2e 56 00           lbra 0x562e
000055f2: b3 b4 02 0e         B bra b32 $r11 0x2 ne 0x5600
000055f6: bf ad                 ld b32 $r13 D[$r10]
000055f8: 0b 01                 mov $r11 0x1
000055fa: 0a 03                 mov $r10 0x3
000055fc: 3e 16 56 00           lbra 0x5616
00005600: b3 b4 03 0c         B bra b32 $r11 0x3 ne 0x560c
00005604: bf ad                 ld b32 $r13 D[$r10]
00005606: b2 ba                 mov b32 $r10 $r11
00005608: 3e 16 56 00           lbra 0x5616
0000560c: b3 b4 04 12         B bra b32 $r11 0x4 ne 0x561e
00005610: bf ad                 ld b32 $r13 D[$r10]
00005612: 0b 02                 mov $r11 0x2
00005614: 0a 03                 mov $r10 0x3
00005616: 7e bf 88 00         B lcall 0x88bf
0000561a: 3e 2e 56 00           lbra 0x562e
0000561e: b3 b4 05 0e         B bra b32 $r11 0x5 ne 0x562c
00005622: bf ad                 ld b32 $r13 D[$r10]
00005624: bd b4                 clear b32 $r11
00005626: bd a4                 clear b32 $r10
00005628: 3e 16 56 00           lbra 0x5616
0000562c: 0a 1c               B mov $r10 0x1c
0000562e: fe 49 01            B mov $r9 $sp
00005631: 90 99 08              add b32 $r9 $r9 0x8
00005634: bf 9f                 ld b32 $r15 D[$r9]
00005636: 89 40 61 00           mov $r9 0x6140
0000563a: bf 99                 ld b32 $r9 D[$r9]
0000563c: a6 f9                 cmp b32 $r15 $r9
0000563e: f4 0b 07              bra e 0x5645
00005641: 7e 1b 81 00           lcall 0x811b
00005645: fb 15 04            B mpopaddret $r1 0x4

00005648: f4 30 fc           C  add $sp -0x4
0000564b: 8f 40 61 00           mov $r15 0x6140
0000564f: f9 32                 mpush $r3
00005651: bf ff                 ld b32 $r15 D[$r15]
00005653: fe 49 01              mov $r9 $sp
00005656: 90 99 10              add b32 $r9 $r9 0x10
00005659: b2 c2                 mov b32 $r2 $r12
0000565b: a0 9f                 st b32 D[$r9] $r15
0000565d: b2 d3                 mov b32 $r3 $r13
0000565f: b2 e1                 mov b32 $r1 $r14
00005661: b2 a0                 mov b32 $r0 $r10
00005663: b3 a0 00 68           bra b32 $r10 0x0 e 0x56cb
00005667: b3 b0 00 64           bra b32 $r11 0x0 e 0x56cb
0000566b: b3 c0 00 60           bra b32 $r12 0x0 e 0x56cb
0000566f: b3 d4 00 0c           bra b32 $r13 0x0 ne 0x567b
00005673: b3 e4 00 5e           bra b32 $r14 0x0 ne 0x56d1
00005677: 3e b1 56 00           lbra 0x56b1
0000567b: b3 e0 00 56         B bra b32 $r14 0x0 e 0x56d1
0000567f: b2 bc                 mov b32 $r12 $r11
00005681: bd b4                 clear b32 $r11
00005683: 7e 83 55 00           lcall 0x5583
00005687: b3 a4 00 4c           bra b32 $r10 0x0 ne 0x56d3
0000568b: b2 3c                 mov b32 $r12 $r3
0000568d: b2 0a                 mov b32 $r10 $r0
0000568f: 0b 02                 mov $r11 0x2
00005691: 7e 83 55 00           lcall 0x5583
00005695: b3 a4 00 3e           bra b32 $r10 0x0 ne 0x56d3
00005699: b2 2c                 mov b32 $r12 $r2
0000569b: b2 0a                 mov b32 $r10 $r0
0000569d: 0b 04                 mov $r11 0x4
0000569f: 7e 83 55 00           lcall 0x5583
000056a3: b3 a4 00 30           bra b32 $r10 0x0 ne 0x56d3
000056a7: b2 0a                 mov b32 $r10 $r0
000056a9: b2 1c                 mov b32 $r12 $r1
000056ab: 0b 03                 mov $r11 0x3
000056ad: 3e c3 56 00           lbra 0x56c3
000056b1: b2 bc               B mov b32 $r12 $r11
000056b3: 0b 01                 mov $r11 0x1
000056b5: 7e 83 55 00           lcall 0x5583
000056b9: b3 a4 00 1a           bra b32 $r10 0x0 ne 0x56d3
000056bd: b2 0a                 mov b32 $r10 $r0
000056bf: b2 2c                 mov b32 $r12 $r2
000056c1: 0b 04                 mov $r11 0x4
000056c3: 7e 83 55 00         B lcall 0x5583
000056c7: 3e d3 56 00           lbra 0x56d3
000056cb: 0a 1c               B mov $r10 0x1c
000056cd: 3e d3 56 00           lbra 0x56d3
000056d1: 0a 62               B mov $r10 0x62
000056d3: fe 49 01            B mov $r9 $sp
000056d6: 90 99 10              add b32 $r9 $r9 0x10
000056d9: bf 9f                 ld b32 $r15 D[$r9]
000056db: 89 40 61 00           mov $r9 0x6140
000056df: bf 99                 ld b32 $r9 D[$r9]
000056e1: a6 f9                 cmp b32 $r15 $r9
000056e3: f4 0b 07              bra e 0x56ea
000056e6: 7e 1b 81 00           lcall 0x811b
000056ea: fb 35 04            B mpopaddret $r3 0x4

000056ed: 89 40 61 00        C  mov $r9 0x6140
000056f1: bf 99                 ld b32 $r9 D[$r9]
000056f3: f4 30 fc              add $sp -0x4
000056f6: fe 4f 01              mov $r15 $sp
000056f9: b2 ad                 mov b32 $r13 $r10
000056fb: a0 f9                 st b32 D[$r15] $r9
000056fd: b2 ba                 mov b32 $r10 $r11
000056ff: b3 c0 00 51           bra b32 $r12 0x0 e 0x5750
00005703: b3 d0 00 4d           bra b32 $r13 0x0 e 0x5750
00005707: b3 b4 00 0c           bra b32 $r11 0x0 ne 0x5713
0000570b: bf dd                 ld b32 $r13 D[$r13]
0000570d: 0a 03                 mov $r10 0x3
0000570f: 3e 48 57 00           lbra 0x5748
00005713: b3 b4 02 0e         B bra b32 $r11 0x2 ne 0x5721
00005717: bf dd                 ld b32 $r13 D[$r13]
00005719: 0a 03                 mov $r10 0x3
0000571b: 0b 01                 mov $r11 0x1
0000571d: 3e 48 57 00           lbra 0x5748
00005721: b3 b4 03 0a         B bra b32 $r11 0x3 ne 0x572b
00005725: bf dd                 ld b32 $r13 D[$r13]
00005727: 3e 48 57 00           lbra 0x5748
0000572b: b3 b4 04 0e         B bra b32 $r11 0x4 ne 0x5739
0000572f: bf dd                 ld b32 $r13 D[$r13]
00005731: 0a 03                 mov $r10 0x3
00005733: 0b 02                 mov $r11 0x2
00005735: 3e 48 57 00           lbra 0x5748
00005739: 92 b9 05            B sub b32 $r9 $r11 0x5
0000573c: b0 96 01              cmp b32 $r9 0x1
0000573f: f4 0c 11              bra a 0x5750
00005742: bf dd                 ld b32 $r13 D[$r13]
00005744: bd a4                 clear b32 $r10
00005746: bd b4                 clear b32 $r11
00005748: 7e 3f 89 00         B lcall 0x893f
0000574c: 3e 52 57 00           lbra 0x5752
00005750: 0a 1c               B mov $r10 0x1c
00005752: fe 49 01            B mov $r9 $sp
00005755: bf 9f                 ld b32 $r15 D[$r9]
00005757: 89 40 61 00           mov $r9 0x6140
0000575b: bf 99                 ld b32 $r9 D[$r9]
0000575d: a6 f9                 cmp b32 $r15 $r9
0000575f: f4 0b 07              bra e 0x5766
00005762: 7e 1b 81 00           lcall 0x811b
00005766: f4 30 04            B add $sp 0x4
00005769: f8 00                 ret

0000576b: f4 30 f8           C  add $sp -0x8
0000576e: 8f 40 61 00           mov $r15 0x6140
00005772: f9 02                 mpush $r0
00005774: bf ff                 ld b32 $r15 D[$r15]
00005776: fe 49 01              mov $r9 $sp
00005779: 90 99 08              add b32 $r9 $r9 0x8
0000577c: fe 40 01              mov $r0 $sp
0000577f: a0 9f                 st b32 D[$r9] $r15
00005781: 90 00 04              add b32 $r0 $r0 0x4
00005784: bd a4                 clear b32 $r10
00005786: 4b 14 01              mov $r11 0x114
00005789: b2 0c                 mov b32 $r12 $r0
0000578b: 7e 03 0d 00           lcall 0xd03
0000578f: bf 09                 ld b32 $r9 D[$r0]
00005791: b3 94 01 08           bra b32 $r9 0x1 ne 0x5799
00005795: b3 a0 00 06           bra b32 $r10 0x0 e 0x579b
00005799: 0a 11               B mov $r10 0x11
0000579b: fe 49 01            B mov $r9 $sp
0000579e: 90 99 08              add b32 $r9 $r9 0x8
000057a1: bf 9f                 ld b32 $r15 D[$r9]
000057a3: 89 40 61 00           mov $r9 0x6140
000057a7: bf 99                 ld b32 $r9 D[$r9]
000057a9: a6 f9                 cmp b32 $r15 $r9
000057ab: f4 0b 07              bra e 0x57b2
000057ae: 7e 1b 81 00           lcall 0x811b
000057b2: fb 05 08            B mpopaddret $r0 0x8

000057b5: 8f 40 61 00        C  mov $r15 0x6140
000057b9: bf ff                 ld b32 $r15 D[$r15]
000057bb: f4 30 fc              add $sp -0x4
000057be: fe 49 01              mov $r9 $sp
000057c1: 0e 5d                 mov $r14 0x5d
000057c3: a0 9f                 st b32 D[$r9] $r15
000057c5: b0 a6 06              cmp b32 $r10 0x6
000057c8: f4 0c 25              bra a 0x57ed
000057cb: b3 a4 00 0a           bra b32 $r10 0x0 ne 0x57d5
000057cf: 20 ba                 st b8 D[$r11] $r10
000057d1: 3e eb 57 00           lbra 0x57eb
000057d5: 09 04               B mov $r9 0x4
000057d7: b3 a0 01 12           bra b32 $r10 0x1 e 0x57e9
000057db: 09 05                 mov $r9 0x5
000057dd: b3 a0 02 0c           bra b32 $r10 0x2 e 0x57e9
000057e1: 09 06                 mov $r9 0x6
000057e3: b3 a0 03 06           bra b32 $r10 0x3 e 0x57e9
000057e7: 09 07                 mov $r9 0x7
000057e9: 20 b9               B st b8 D[$r11] $r9
000057eb: bd e4               B clear b32 $r14
000057ed: fe 49 01            B mov $r9 $sp
000057f0: bf 9f                 ld b32 $r15 D[$r9]
000057f2: 89 40 61 00           mov $r9 0x6140
000057f6: bf 99                 ld b32 $r9 D[$r9]
000057f8: b2 ea                 mov b32 $r10 $r14
000057fa: a6 f9                 cmp b32 $r15 $r9
000057fc: f4 0b 07              bra e 0x5803
000057ff: 7e 1b 81 00           lcall 0x811b
00005803: f4 30 04            B add $sp 0x4
00005806: f8 00                 ret

00005808: 8f 40 61 00        C  mov $r15 0x6140
0000580c: bf ff                 ld b32 $r15 D[$r15]
0000580e: f4 30 fc              add $sp -0x4
00005811: fe 49 01              mov $r9 $sp
00005814: a0 9f                 st b32 D[$r9] $r15
00005816: b3 b0 00 3c           bra b32 $r11 0x0 e 0x5852
0000581a: b3 a4 00 0c           bra b32 $r10 0x0 ne 0x5826
0000581e: 09 14                 mov $r9 0x14
00005820: a0 b9                 st b32 D[$r11] $r9
00005822: 3e 54 58 00           lbra 0x5854
00005826: b3 a0 01 22         B bra b32 $r10 0x1 e 0x5848
0000582a: b3 a4 02 0e           bra b32 $r10 0x2 ne 0x5838
0000582e: 09 20               B mov $r9 0x20
00005830: a0 b9               B st b32 D[$r11] $r9
00005832: bd a4                 clear b32 $r10
00005834: 3e 54 58 00           lbra 0x5854
00005838: 09 30               B mov $r9 0x30
0000583a: b3 a0 03 f6           bra b32 $r10 0x3 e 0x5830
0000583e: 09 40                 mov $r9 0x40
00005840: b3 a0 04 f0           bra b32 $r10 0x4 e 0x5830
00005844: b3 a4 05 0a           bra b32 $r10 0x5 ne 0x584e
00005848: 09 1c               B mov $r9 0x1c
0000584a: 3e 30 58 00           lbra 0x5830
0000584e: b3 a0 06 e0         B bra b32 $r10 0x6 e 0x582e
00005852: 0a 5d               B mov $r10 0x5d
00005854: fe 49 01            B mov $r9 $sp
00005857: bf 9f                 ld b32 $r15 D[$r9]
00005859: 89 40 61 00           mov $r9 0x6140
0000585d: bf 99                 ld b32 $r9 D[$r9]
0000585f: a6 f9                 cmp b32 $r15 $r9
00005861: f4 0b 07              bra e 0x5868
00005864: 7e 1b 81 00           lcall 0x811b
00005868: f4 30 04            B add $sp 0x4
0000586b: f8 00                 ret

0000586d: 8f 40 61 00        C  mov $r15 0x6140
00005871: bf ff                 ld b32 $r15 D[$r15]
00005873: f4 30 fc              add $sp -0x4
00005876: fe 49 01              mov $r9 $sp
00005879: a0 9f                 st b32 D[$r9] $r15
0000587b: b2 a9                 mov b32 $r9 $r10
0000587d: b0 a6 02              cmp b32 $r10 0x2
00005880: f4 0d 0f              bra be 0x588f
00005883: 0a 5d                 mov $r10 0x5d
00005885: b0 96 06              cmp b32 $r9 0x6
00005888: f4 0c 14              bra a 0x589c
0000588b: 3e 95 58 00           lbra 0x5895
0000588f: 09 40               B mov $r9 0x40
00005891: 3e 98 58 00           lbra 0x5898
00005895: 49 80 00            B mov $r9 0x80
00005898: a0 b9               B st b32 D[$r11] $r9
0000589a: bd a4                 clear b32 $r10
0000589c: fe 49 01            B mov $r9 $sp
0000589f: bf 9f                 ld b32 $r15 D[$r9]
000058a1: 89 40 61 00           mov $r9 0x6140
000058a5: bf 99                 ld b32 $r9 D[$r9]
000058a7: a6 f9                 cmp b32 $r15 $r9
000058a9: f4 0b 07              bra e 0x58b0
000058ac: 7e 1b 81 00           lcall 0x811b
000058b0: f4 30 04            B add $sp 0x4
000058b3: f8 00                 ret

000058b5: f4 30 fc           C  add $sp -0x4
000058b8: 8f 40 61 00           mov $r15 0x6140
000058bc: f9 32                 mpush $r3
000058be: bf ff                 ld b32 $r15 D[$r15]
000058c0: fe 49 01              mov $r9 $sp
000058c3: 90 99 10              add b32 $r9 $r9 0x10
000058c6: b2 b3                 mov b32 $r3 $r11
000058c8: b2 a1                 mov b32 $r1 $r10
000058ca: a0 9f                 st b32 D[$r9] $r15
000058cc: 0b 2c                 mov $r11 0x2c
000058ce: 7e b8 12 00           lcall 0x12b8
000058d2: b2 a2                 mov b32 $r2 $r10
000058d4: b2 1a               B mov b32 $r10 $r1
000058d6: 4b 80 10              mov $r11 0x1080
000058d9: 7e b8 12 00           lcall 0x12b8
000058dd: c4 a0 07              and $r0 $r10 0x7
000058e0: b3 04 07 0a           bra b32 $r0 0x7 ne 0x58ea
000058e4: 0a 5c                 mov $r10 0x5c
000058e6: 3e 06 59 00           lbra 0x5906
000058ea: b2 1a               B mov b32 $r10 $r1
000058ec: 0b 2c                 mov $r11 0x2c
000058ee: 7e b8 12 00           lcall 0x12b8
000058f2: bb a2 02              sub b32 $r10 $r2
000058f5: a6 a3                 cmp b32 $r10 $r3
000058f7: f4 0d 09              bra be 0x5900
000058fa: 0a 60                 mov $r10 0x60
000058fc: 3e 06 59 00           lbra 0x5906
00005900: b3 00 01 d4         B bra b32 $r0 0x1 e 0x58d4
00005904: bd a4                 clear b32 $r10
00005906: fe 49 01            B mov $r9 $sp
00005909: 90 99 10              add b32 $r9 $r9 0x10
0000590c: bf 9f                 ld b32 $r15 D[$r9]
0000590e: 89 40 61 00           mov $r9 0x6140
00005912: bf 99                 ld b32 $r9 D[$r9]
00005914: a6 f9                 cmp b32 $r15 $r9
00005916: f4 0b 07              bra e 0x591d
00005919: 7e 1b 81 00           lcall 0x811b
0000591d: fb 35 04            B mpopaddret $r3 0x4

00005920: f4 30 fc           C  add $sp -0x4
00005923: 8f 40 61 00           mov $r15 0x6140
00005927: f9 32                 mpush $r3
00005929: bf ff                 ld b32 $r15 D[$r15]
0000592b: fe 49 01              mov $r9 $sp
0000592e: 90 99 10              add b32 $r9 $r9 0x10
00005931: b2 b1                 mov b32 $r1 $r11
00005933: b2 c0                 mov b32 $r0 $r12
00005935: b2 a2                 mov b32 $r2 $r10
00005937: a0 9f                 st b32 D[$r9] $r15
00005939: db 00 84 d7 17        mov $r11 0x17d78400
0000593e: 7e b5 58 00           lcall 0x58b5
00005942: b2 a3                 mov b32 $r3 $r10
00005944: b3 ad 00 89 00        bra b32 $r10 0x0 ne 0x59cd
00005949: b2 2a                 mov b32 $r10 $r2
0000594b: 4b 30 11              mov $r11 0x1130
0000594e: 7e b8 12 00           lcall 0x12b8
00005952: b3 a0 00 0a           bra b32 $r10 0x0 e 0x595c
00005956: 03 5c                 mov $r3 0x5c
00005958: 3e cd 59 00           lbra 0x59cd
0000595c: 18 0c 08            B ld b8 $r12 D[$r0+0x8]
0000595f: 18 09 09              ld b8 $r9 D[$r0+0x9]
00005962: 18 0b 0b              ld b8 $r11 D[$r0+0xb]
00005965: 18 0f 0a              ld b8 $r15 D[$r0+0xa]
00005968: 18 1a 04              ld b8 $r10 D[$r1+0x4]
0000596b: 18 1e 05              ld b8 $r14 D[$r1+0x5]
0000596e: 18 1d 06              ld b8 $r13 D[$r1+0x6]
00005971: 18 10 07              ld b8 $r0 D[$r1+0x7]
00005974: f0 c4 ff              and $r12 0xff
00005977: f0 94 ff              and $r9 0xff
0000597a: b6 94 08              shl b32 $r9 0x8
0000597d: fd 9c 05              or $r9 $r12
00005980: f0 f4 ff              and $r15 0xff
00005983: b6 b4 18              shl b32 $r11 0x18
00005986: b6 f4 10              shl b32 $r15 0x10
00005989: f0 a4 ff              and $r10 0xff
0000598c: fd f9 05              or $r15 $r9
0000598f: f0 e4 ff              and $r14 0xff
00005992: f0 d4 ff              and $r13 0xff
00005995: b6 e4 08              shl b32 $r14 0x8
00005998: b6 d4 10              shl b32 $r13 0x10
0000599b: fd ea 05              or $r14 $r10
0000599e: b6 04 18              shl b32 $r0 0x18
000059a1: fd de 05              or $r13 $r14
000059a4: ff bf 95              or $r9 $r11 $r15
000059a7: fd 0d 05              or $r0 $r13
000059aa: a6 90                 cmp b32 $r9 $r0
000059ac: f4 0d 09              bra be 0x59b5
000059af: 03 01                 mov $r3 0x1
000059b1: 3e cd 59 00           lbra 0x59cd
000059b5: bc 09 92            B sub b32 $r9 $r0 $r9
000059b8: 95 9f 18              shr b32 $r15 $r9 0x18
000059bb: 35 19 04              st b8 D[$r1+0x4] $r9
000059be: 35 1f 07              st b8 D[$r1+0x7] $r15
000059c1: c7 9f e8              extr $r15 $r9 0x8:0xf
000059c4: c7 99 f0              extr $r9 $r9 0x10:0x17
000059c7: 35 1f 05              st b8 D[$r1+0x5] $r15
000059ca: 35 19 06              st b8 D[$r1+0x6] $r9
000059cd: fe 49 01            B mov $r9 $sp
000059d0: 90 99 10              add b32 $r9 $r9 0x10
000059d3: bf 9f                 ld b32 $r15 D[$r9]
000059d5: 89 40 61 00           mov $r9 0x6140
000059d9: bf 99                 ld b32 $r9 D[$r9]
000059db: b2 3a                 mov b32 $r10 $r3
000059dd: a6 f9                 cmp b32 $r15 $r9
000059df: f4 0b 07              bra e 0x59e6
000059e2: 7e 1b 81 00           lcall 0x811b
000059e6: fb 35 04            B mpopaddret $r3 0x4

000059e9: f4 30 fc           C  add $sp -0x4
000059ec: f9 12                 mpush $r1
000059ee: 81 40 61 00           mov $r1 0x6140
000059f2: bf 19                 ld b32 $r9 D[$r1]
000059f4: fe 40 01              mov $r0 $sp
000059f7: 4b 80 10              mov $r11 0x1080
000059fa: 90 00 08              add b32 $r0 $r0 0x8
000059fd: a0 09                 st b32 D[$r0] $r9
000059ff: 7e b8 12 00           lcall 0x12b8
00005a03: bf 0f                 ld b32 $r15 D[$r0]
00005a05: bf 19                 ld b32 $r9 D[$r1]
00005a07: f0 a4 07              and $r10 0x7
00005a0a: b0 a6 01              cmp b32 $r10 0x1
00005a0d: f0 ac 0b              xbit $r10 $flags z
00005a10: f0 a6 01              xor $r10 0x1
00005a13: a6 f9                 cmp b32 $r15 $r9
00005a15: f4 0b 07              bra e 0x5a1c
00005a18: 7e 1b 81 00           lcall 0x811b
00005a1c: fb 15 04            B mpopaddret $r1 0x4

00005a1f: f4 30 e4           C  add $sp -0x1c
00005a22: 8f 40 61 00           mov $r15 0x6140
00005a26: f9 82                 mpush $r8
00005a28: bf ff                 ld b32 $r15 D[$r15]
00005a2a: fe 49 01              mov $r9 $sp
00005a2d: 90 99 3c              add b32 $r9 $r9 0x3c
00005a30: a0 9f                 st b32 D[$r9] $r15
00005a32: b0 a1 0b              st b32 D[$sp+0x2c] $r10
00005a35: 30 d1 2b              st b8 D[$sp+0x2b] $r13
00005a38: b3 b9 00 9d 01        bra b32 $r11 0x0 e 0x5bd5
00005a3d: b3 c9 00 98 01        bra b32 $r12 0x0 e 0x5bd5
00005a42: 18 bd 03              ld b8 $r13 D[$r11+0x3]
00005a45: 3f be                 ld b8 $r14 D[$r11]
00005a47: 18 b9 01              ld b8 $r9 D[$r11+0x1]
00005a4a: 18 bf 02              ld b8 $r15 D[$r11+0x2]
00005a4d: b6 d4 18              shl b32 $r13 0x18
00005a50: f0 e4 ff              and $r14 0xff
00005a53: f0 94 ff              and $r9 0xff
00005a56: f0 f4 ff              and $r15 0xff
00005a59: b6 94 08              shl b32 $r9 0x8
00005a5c: b6 f4 10              shl b32 $r15 0x10
00005a5f: fd 9e 05              or $r9 $r14
00005a62: 03 05                 mov $r3 0x5
00005a64: fd f9 05              or $r15 $r9
00005a67: ff df b5              or $r11 $r13 $r15
00005a6a: f4 0b 34              bra e 0x5a9e
00005a6d: 03 07                 mov $r3 0x7
00005a6f: b3 b0 01 2f           bra b32 $r11 0x1 e 0x5a9e
00005a73: 03 08                 mov $r3 0x8
00005a75: b3 b0 02 29           bra b32 $r11 0x2 e 0x5a9e
00005a79: 09 0c                 mov $r9 0xc
00005a7b: b3 b9 03 81 01        bra b32 $r11 0x3 e 0x5bfc
00005a80: 09 10                 mov $r9 0x10
00005a82: b3 b9 04 7a 01        bra b32 $r11 0x4 e 0x5bfc
00005a87: b3 b4 05 0c           bra b32 $r11 0x5 ne 0x5a93
00005a8b: 09 07                 mov $r9 0x7
00005a8d: 02 01                 mov $r2 0x1
00005a8f: 3e fe 5b 00           lbra 0x5bfe
00005a93: 0a 5d               B mov $r10 0x5d
00005a95: b3 bd 06 4e 01        bra b32 $r11 0x6 ne 0x5be3
00005a9a: 3e fa 5b 00           lbra 0x5bfa
00005a9e: 3d 84               B clear b8 $r8
00005aa0: 3e 08 5c 00           lbra 0x5c08
00005aa4: 90 33 01            B add b32 $r3 $r3 0x1
00005aa7: 32 28                 mov b8 $r8 $r2
00005aa9: 3e 0a 5c 00           lbra 0x5c0a
00005aad: b4 a0 0b            B ld b32 $r10 D[$sp+0x2c]
00005ab0: 94 49 02              shl b32 $r9 $r4 0x2
00005ab3: b8 91 3c 10 00        add b32 $r1 $r9 0x103c
00005ab8: b2 1b                 mov b32 $r11 $r1
00005aba: 7e b8 12 00           lcall 0x12b8
00005abe: 34 90 2b              ld b8 $r9 D[$sp+0x2b]
00005ac1: b0 a1 0e              st b32 D[$sp+0x38] $r10
00005ac4: fd 6a 04              and $r6 $r10
00005ac7: fd 5a 05              or $r5 $r10
00005aca: 33 90 00 0f           bra b8 $r9 0x0 e 0x5ad9
00005ace: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00005ad1: b2 1b                 mov b32 $r11 $r1
00005ad3: bd c4                 clear b32 $r12
00005ad5: 7e a3 11 00           lcall 0x11a3
00005ad9: b4 f0 0e            B ld b32 $r15 D[$sp+0x38]
00005adc: 90 44 01              add b32 $r4 $r4 0x1
00005adf: 95 fe 18              shr b32 $r14 $r15 0x18
00005ae2: e4 fd 00 ff           and $r13 $r15 0xff00
00005ae6: 94 f9 18              shl b32 $r9 $r15 0x18
00005ae9: b6 d4 08              shl b32 $r13 0x8
00005aec: fd 9e 05              or $r9 $r14
00005aef: de 00 00 ff 00        mov $r14 0xff0000
00005af4: fd fe 04              and $r15 $r14
00005af7: b6 f5 08              shr b32 $r15 0x8
00005afa: fd 9f 05              or $r9 $r15
00005afd: fd 9d 05              or $r9 $r13
00005b00: b0 91 0e              st b32 D[$sp+0x38] $r9
00005b03: 33 89 00 87 00        bra b8 $r8 0x0 e 0x5b8a
00005b08: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00005b0b: 94 49 02              shl b32 $r9 $r4 0x2
00005b0e: b8 91 3c 10 00        add b32 $r1 $r9 0x103c
00005b13: b2 1b                 mov b32 $r11 $r1
00005b15: 7e b8 12 00           lcall 0x12b8
00005b19: 34 90 2b              ld b8 $r9 D[$sp+0x2b]
00005b1c: b0 a1 0d              st b32 D[$sp+0x34] $r10
00005b1f: fd 6a 04              and $r6 $r10
00005b22: fd 5a 05              or $r5 $r10
00005b25: 33 90 00 0f           bra b8 $r9 0x0 e 0x5b34
00005b29: b4 a0 0b              ld b32 $r10 D[$sp+0x2c]
00005b2c: b2 1b                 mov b32 $r11 $r1
00005b2e: bd c4                 clear b32 $r12
00005b30: 7e a3 11 00           lcall 0x11a3
00005b34: b4 f0 0d            B ld b32 $r15 D[$sp+0x34]
00005b37: 90 44 01              add b32 $r4 $r4 0x1
00005b3a: 95 fe 18              shr b32 $r14 $r15 0x18
00005b3d: e4 fd 00 ff           and $r13 $r15 0xff00
00005b41: 94 f9 18              shl b32 $r9 $r15 0x18
00005b44: b6 d4 08              shl b32 $r13 0x8
00005b47: fd 9e 05              or $r9 $r14
00005b4a: de 00 00 ff 00        mov $r14 0xff0000
00005b4f: fd fe 04              and $r15 $r14
00005b52: b6 f5 08              shr b32 $r15 0x8
00005b55: fd 9f 05              or $r9 $r15
00005b58: fd 9d 05              or $r9 $r13
00005b5b: b0 91 0d              st b32 D[$sp+0x34] $r9
00005b5e: 20 09                 st b8 D[$r0] $r9
00005b60: 34 90 35              ld b8 $r9 D[$sp+0x35]
00005b63: 35 09 01              st b8 D[$r0+0x1] $r9
00005b66: 34 e0 36              ld b8 $r14 D[$sp+0x36]
00005b69: 35 0e 02              st b8 D[$r0+0x2] $r14
00005b6c: 34 90 37              ld b8 $r9 D[$sp+0x37]
00005b6f: 35 09 03              st b8 D[$r0+0x3] $r9
00005b72: b4 e0 09              ld b32 $r14 D[$sp+0x24]
00005b75: 90 00 04              add b32 $r0 $r0 0x4
00005b78: a6 7e                 cmp b32 $r7 $r14
00005b7a: f4 1b 10              bra ne 0x5b8a
00005b7d: 33 20 00 0d           bra b8 $r2 0x0 e 0x5b8a
00005b81: bd 94                 clear b32 $r9
00005b83: b0 91 0c              st b32 D[$sp+0x30] $r9
00005b86: 3e ab 5b 00           lbra 0x5bab
00005b8a: b4 e0 0c            B ld b32 $r14 D[$sp+0x30]
00005b8d: b3 e0 00 1e           bra b32 $r14 0x0 e 0x5bab
00005b91: 34 90 38              ld b8 $r9 D[$sp+0x38]
00005b94: 20 09                 st b8 D[$r0] $r9
00005b96: 34 e0 39              ld b8 $r14 D[$sp+0x39]
00005b99: 35 0e 01              st b8 D[$r0+0x1] $r14
00005b9c: 34 90 3a              ld b8 $r9 D[$sp+0x3a]
00005b9f: 35 09 02              st b8 D[$r0+0x2] $r9
00005ba2: 34 e0 3b              ld b8 $r14 D[$sp+0x3b]
00005ba5: 35 0e 03              st b8 D[$r0+0x3] $r14
00005ba8: 90 00 04              add b32 $r0 $r0 0x4
00005bab: 90 77 01            B add b32 $r7 $r7 0x1
00005bae: a6 73                 cmp b32 $r7 $r3
00005bb0: f5 08 fd fe           bra b 0x5aad
00005bb4: d9 00 00 df ba        mov $r9 0xbadf0000
00005bb9: ff 59 f4              and $r15 $r5 $r9
00005bbc: a6 f9                 cmp b32 $r15 $r9
00005bbe: f4 1b 0b              bra ne 0x5bc9
00005bc1: ff 6f 94              and $r9 $r6 $r15
00005bc4: a6 9f                 cmp b32 $r9 $r15
00005bc6: f4 0b 15              bra e 0x5bdb
00005bc9: b3 54 00 18         B bra b32 $r5 0x0 ne 0x5be1
00005bcd: b3 64 00 14           bra b32 $r6 0x0 ne 0x5be1
00005bd1: 3e db 5b 00           lbra 0x5bdb
00005bd5: 0a 1c               B mov $r10 0x1c
00005bd7: 3e e3 5b 00           lbra 0x5be3
00005bdb: 0a 7d               B mov $r10 0x7d
00005bdd: 3e e3 5b 00           lbra 0x5be3
00005be1: bd a4               B clear b32 $r10
00005be3: fe 49 01            B mov $r9 $sp
00005be6: 90 99 3c              add b32 $r9 $r9 0x3c
00005be9: bf 9f                 ld b32 $r15 D[$r9]
00005beb: 89 40 61 00           mov $r9 0x6140
00005bef: bf 99                 ld b32 $r9 D[$r9]
00005bf1: a6 f9                 cmp b32 $r15 $r9
00005bf3: f4 0b 34              bra e 0x5c27
00005bf6: 3e 23 5c 00           lbra 0x5c23
00005bfa: 09 08               B mov $r9 0x8
00005bfc: 3d 24               B clear b8 $r2
00005bfe: 95 93 01            B shr b32 $r3 $r9 0x1
00005c01: 33 29 01 a3 fe        bra b8 $r2 0x1 e 0x5aa4
00005c06: 08 01                 mov $r8 0x1
00005c08: 3d 24               B clear b8 $r2
00005c0a: 09 01               B mov $r9 0x1
00005c0c: 06 ff                 mov $r6 -0x1
00005c0e: b2 c0                 mov b32 $r0 $r12
00005c10: bc 36 e0              add b32 $r14 $r3 $r6
00005c13: bd 74                 clear b32 $r7
00005c15: bd 44                 clear b32 $r4
00005c17: b0 91 0c              st b32 D[$sp+0x30] $r9
00005c1a: bd 54                 clear b32 $r5
00005c1c: b0 e1 09              st b32 D[$sp+0x24] $r14
00005c1f: 3e ad 5a 00           lbra 0x5aad
00005c23: 7e 1b 81 00         B lcall 0x811b
00005c27: fb 85 1c            B mpopaddret $r8 0x1c

00005c2a: f4 30 fc           C  add $sp -0x4
00005c2d: 8f 40 61 00           mov $r15 0x6140
00005c31: f9 62                 mpush $r6
00005c33: bf ff                 ld b32 $r15 D[$r15]
00005c35: fe 49 01              mov $r9 $sp
00005c38: 90 99 1c              add b32 $r9 $r9 0x1c
00005c3b: b2 b2                 mov b32 $r2 $r11
00005c3d: a0 9f                 st b32 D[$r9] $r15
00005c3f: b2 c4                 mov b32 $r4 $r12
00005c41: b2 a3                 mov b32 $r3 $r10
00005c43: b3 b9 00 bd 03        bra b32 $r11 0x0 e 0x6000
00005c48: b3 c9 00 b8 03        bra b32 $r12 0x0 e 0x6000
00005c4d: 3f bc                 ld b8 $r12 D[$r11]
00005c4f: 18 b9 01              ld b8 $r9 D[$r11+0x1]
00005c52: 18 bf 02              ld b8 $r15 D[$r11+0x2]
00005c55: 18 20 04              ld b8 $r0 D[$r2+0x4]
00005c58: 18 bb 03              ld b8 $r11 D[$r11+0x3]
00005c5b: 18 2e 05              ld b8 $r14 D[$r2+0x5]
00005c5e: 18 2d 06              ld b8 $r13 D[$r2+0x6]
00005c61: 18 21 07              ld b8 $r1 D[$r2+0x7]
00005c64: f0 c4 ff              and $r12 0xff
00005c67: b6 b4 18              shl b32 $r11 0x18
00005c6a: f0 94 ff              and $r9 0xff
00005c6d: f0 f4 ff              and $r15 0xff
00005c70: b6 94 08              shl b32 $r9 0x8
00005c73: b6 f4 10              shl b32 $r15 0x10
00005c76: fd 9c 05              or $r9 $r12
00005c79: f0 04 ff              and $r0 0xff
00005c7c: fd f9 05              or $r15 $r9
00005c7f: f0 e4 ff              and $r14 0xff
00005c82: f0 d4 ff              and $r13 0xff
00005c85: b6 e4 08              shl b32 $r14 0x8
00005c88: b6 d4 10              shl b32 $r13 0x10
00005c8b: fd e0 05              or $r14 $r0
00005c8e: fd de 05              or $r13 $r14
00005c91: ff bf 55              or $r5 $r11 $r15
00005c94: b6 14 18              shl b32 $r1 0x18
00005c97: db 00 84 d7 17        mov $r11 0x17d78400
00005c9c: fd 1d 05              or $r1 $r13
00005c9f: 7e b5 58 00           lcall 0x58b5
00005ca3: b2 a6                 mov b32 $r6 $r10
00005ca5: b3 ad 00 63 03        bra b32 $r10 0x0 ne 0x6008
00005caa: 18 4e 08              ld b8 $r14 D[$r4+0x8]
00005cad: 18 49 09              ld b8 $r9 D[$r4+0x9]
00005cb0: 18 4f 0a              ld b8 $r15 D[$r4+0xa]
00005cb3: 18 4d 0b              ld b8 $r13 D[$r4+0xb]
00005cb6: f0 e4 ff              and $r14 0xff
00005cb9: f0 94 ff              and $r9 0xff
00005cbc: f0 f4 ff              and $r15 0xff
00005cbf: b6 94 08              shl b32 $r9 0x8
00005cc2: b6 f4 10              shl b32 $r15 0x10
00005cc5: fd 9e 05              or $r9 $r14
00005cc8: b6 d4 18              shl b32 $r13 0x18
00005ccb: fd f9 05              or $r15 $r9
00005cce: ff df c5              or $r12 $r13 $r15
00005cd1: a6 c1                 cmp b32 $r12 $r1
00005cd3: f5 0c 33 03           bra a 0x6006
00005cd7: 18 2e 04              ld b8 $r14 D[$r2+0x4]
00005cda: 18 29 05              ld b8 $r9 D[$r2+0x5]
00005cdd: 18 2f 06              ld b8 $r15 D[$r2+0x6]
00005ce0: 18 2d 07              ld b8 $r13 D[$r2+0x7]
00005ce3: f0 e4 ff              and $r14 0xff
00005ce6: f0 94 ff              and $r9 0xff
00005ce9: f0 f4 ff              and $r15 0xff
00005cec: b6 94 08              shl b32 $r9 0x8
00005cef: b6 f4 10              shl b32 $r15 0x10
00005cf2: fd 9e 05              or $r9 $r14
00005cf5: b6 d4 18              shl b32 $r13 0x18
00005cf8: fd f9 05              or $r15 $r9
00005cfb: fd df 05              or $r13 $r15
00005cfe: a6 dc                 cmp b32 $r13 $r12
00005d00: f4 0b 53              bra e 0x5d53
00005d03: f5 08 03 03           bra b 0x6006
00005d07: 18 2d 03              ld b8 $r13 D[$r2+0x3]
00005d0a: 3f 2e                 ld b8 $r14 D[$r2]
00005d0c: 18 29 01              ld b8 $r9 D[$r2+0x1]
00005d0f: 18 2f 02              ld b8 $r15 D[$r2+0x2]
00005d12: b6 d4 18              shl b32 $r13 0x18
00005d15: f0 e4 ff              and $r14 0xff
00005d18: f0 94 ff              and $r9 0xff
00005d1b: f0 f4 ff              and $r15 0xff
00005d1e: b6 94 08              shl b32 $r9 0x8
00005d21: b6 f4 10              shl b32 $r15 0x10
00005d24: fd 9e 05              or $r9 $r14
00005d27: fd f9 05              or $r15 $r9
00005d2a: ff df b5              or $r11 $r13 $r15
00005d2d: b0 b6 02              cmp b32 $r11 0x2
00005d30: f4 0d 0e              bra be 0x5d3e
00005d33: b0 b6 06              cmp b32 $r11 0x6
00005d36: f5 0c d0 02           bra a 0x6006
00005d3a: 3e 45 5d 00           lbra 0x5d45
00005d3e: c4 c9 3f            B and $r9 $r12 0x3f
00005d41: 3e 48 5d 00           lbra 0x5d48
00005d45: c4 c9 7f            B and $r9 $r12 0x7f
00005d48: b0 96 00            B cmp b32 $r9 0x0
00005d4b: f0 9c 0b              xbit $r9 $flags z
00005d4e: 33 99 00 b8 02        bra b8 $r9 0x0 e 0x6006
00005d53: 94 1c 03            B shl b32 $r12 $r1 0x3
00005d56: b2 3a                 mov b32 $r10 $r3
00005d58: 4b 2c 10              mov $r11 0x102c
00005d5b: 7e a3 11 00           lcall 0x11a3
00005d5f: 18 4d 0c              ld b8 $r13 D[$r4+0xc]
00005d62: 18 49 0d              ld b8 $r9 D[$r4+0xd]
00005d65: 18 4b 0f              ld b8 $r11 D[$r4+0xf]
00005d68: 18 4a 10              ld b8 $r10 D[$r4+0x10]
00005d6b: 18 4f 11              ld b8 $r15 D[$r4+0x11]
00005d6e: 18 4e 12              ld b8 $r14 D[$r4+0x12]
00005d71: 18 4c 0e              ld b8 $r12 D[$r4+0xe]
00005d74: 18 40 13              ld b8 $r0 D[$r4+0x13]
00005d77: f0 d4 ff              and $r13 0xff
00005d7a: b6 b4 18              shl b32 $r11 0x18
00005d7d: f0 a4 ff              and $r10 0xff
00005d80: f0 94 ff              and $r9 0xff
00005d83: f0 f4 ff              and $r15 0xff
00005d86: b6 94 08              shl b32 $r9 0x8
00005d89: f0 e4 ff              and $r14 0xff
00005d8c: fd 9d 05              or $r9 $r13
00005d8f: b6 f4 08              shl b32 $r15 0x8
00005d92: b6 e4 10              shl b32 $r14 0x10
00005d95: fd fa 05              or $r15 $r10
00005d98: fd ef 05              or $r14 $r15
00005d9b: b2 3a                 mov b32 $r10 $r3
00005d9d: f0 c4 ff              and $r12 0xff
00005da0: b6 04 18              shl b32 $r0 0x18
00005da3: b6 c4 10              shl b32 $r12 0x10
00005da6: fd 0e 05              or $r0 $r14
00005da9: fd c9 05              or $r12 $r9
00005dac: ff bc c5              or $r12 $r11 $r12
00005daf: 4b 0c 10              mov $r11 0x100c
00005db2: 7e a3 11 00           lcall 0x11a3
00005db6: 18 4f 08              ld b8 $r15 D[$r4+0x8]
00005db9: 18 49 09              ld b8 $r9 D[$r4+0x9]
00005dbc: 18 4c 0a              ld b8 $r12 D[$r4+0xa]
00005dbf: b2 3a                 mov b32 $r10 $r3
00005dc1: f0 f4 ff              and $r15 0xff
00005dc4: f0 94 ff              and $r9 0xff
00005dc7: b6 94 08              shl b32 $r9 0x8
00005dca: fd 9f 05              or $r9 $r15
00005dcd: f0 c4 ff              and $r12 0xff
00005dd0: b6 c4 10              shl b32 $r12 0x10
00005dd3: fd c9 05              or $r12 $r9
00005dd6: 94 09 18              shl b32 $r9 $r0 0x18
00005dd9: 4b 10 10              mov $r11 0x1010
00005ddc: ff 9c c5              or $r12 $r9 $r12
00005ddf: 7e a3 11 00           lcall 0x11a3
00005de3: 18 49 04              ld b8 $r9 D[$r4+0x4]
00005de6: 3f 4c                 ld b8 $r12 D[$r4]
00005de8: e7 00 08 01           extr $r0 $r0 0x8:0x10
00005dec: b2 3a                 mov b32 $r10 $r3
00005dee: f0 94 07              and $r9 0x7
00005df1: b6 94 04              shl b32 $r9 0x4
00005df4: b6 04 10              shl b32 $r0 0x10
00005df7: f0 c4 03              and $r12 0x3
00005dfa: 4b 10 11              mov $r11 0x1110
00005dfd: fd c9 05              or $r12 $r9
00005e00: fd c0 05              or $r12 $r0
00005e03: 7e a3 11 00           lcall 0x11a3
00005e07: 18 49 01              ld b8 $r9 D[$r4+0x1]
00005e0a: 33 99 00 da 01        bra b8 $r9 0x0 e 0x5fe4
00005e0f: 92 59 05              sub b32 $r9 $r5 0x5
00005e12: 0c 01                 mov $r12 0x1
00005e14: a6 9c                 cmp b32 $r9 $r12
00005e16: f5 0c d0 01           bra a 0x5fe6
00005e1a: b3 5d 05 e5 00        bra b32 $r5 0x5 ne 0x5eff
00005e1f: 4b 3c 10              mov $r11 0x103c
00005e22: dc a2 4d 54 19        mov $r12 0x19544da2
00005e27: b2 3a                 mov b32 $r10 $r3
00005e29: 7e a3 11 00           lcall 0x11a3
00005e2d: b2 3a                 mov b32 $r10 $r3
00005e2f: 4b 40 10              mov $r11 0x1040
00005e32: dc c8 37 3d 8c        mov $r12 0x8c3d37c8
00005e37: 7e a3 11 00           lcall 0x11a3
00005e3b: b2 3a                 mov b32 $r10 $r3
00005e3d: 4b 44 10              mov $r11 0x1044
00005e40: dc d6 d4 dc 89        mov $r12 0x89dcd4d6
00005e45: 7e a3 11 00           lcall 0x11a3
00005e49: b2 3a                 mov b32 $r10 $r3
00005e4b: 4b 48 10              mov $r11 0x1048
00005e4e: dc 66 99 e1 73        mov $r12 0x73e19966
00005e53: 7e a3 11 00           lcall 0x11a3
00005e57: b2 3a                 mov b32 $r10 $r3
00005e59: 4b 4c 10              mov $r11 0x104c
00005e5c: dc 82 9c ff 32        mov $r12 0x32ff9c82
00005e61: 7e a3 11 00           lcall 0x11a3
00005e65: b2 3a                 mov b32 $r10 $r3
00005e67: 4b 50 10              mov $r11 0x1050
00005e6a: dc ae b7 fa 1d        mov $r12 0x1dfab7ae
00005e6f: 7e a3 11 00           lcall 0x11a3
00005e73: b2 3a                 mov b32 $r10 $r3
00005e75: 4b 54 10              mov $r11 0x1054
00005e78: dc cf 9f 2f 58        mov $r12 0x582f9fcf
00005e7d: 7e a3 11 00           lcall 0x11a3
00005e81: b2 3a                 mov b32 $r10 $r3
00005e83: 4b 58 10              mov $r11 0x1058
00005e86: dc 14 d5 9d 67        mov $r12 0x679dd514
00005e8b: 7e a3 11 00           lcall 0x11a3
00005e8f: b2 3a                 mov b32 $r10 $r3
00005e91: 4b 5c 10              mov $r11 0x105c
00005e94: dc a8 4d d4 7b        mov $r12 0x7bd44da8
00005e99: 7e a3 11 00           lcall 0x11a3
00005e9d: b2 3a                 mov b32 $r10 $r3
00005e9f: 4b 60 10              mov $r11 0x1060
00005ea2: dc 69 2b 6d 0f        mov $r12 0xf6d2b69
00005ea7: 7e a3 11 00           lcall 0x11a3
00005eab: b2 3a                 mov b32 $r10 $r3
00005ead: 4b 64 10              mov $r11 0x1064
00005eb0: dc 42 89 c4 04        mov $r12 0x4c48942
00005eb5: 7e a3 11 00           lcall 0x11a3
00005eb9: b2 3a                 mov b32 $r10 $r3
00005ebb: 4b 68 10              mov $r11 0x1068
00005ebe: dc 73 6f e3 77        mov $r12 0x77e36f73
00005ec3: 7e a3 11 00           lcall 0x11a3
00005ec7: b2 3a                 mov b32 $r10 $r3
00005ec9: 4b 6c 10              mov $r11 0x106c
00005ecc: dc c8 36 1d 6a        mov $r12 0x6a1d36c8
00005ed1: 7e a3 11 00           lcall 0x11a3
00005ed5: b2 3a                 mov b32 $r10 $r3
00005ed7: 4b 70 10              mov $r11 0x1070
00005eda: dc a8 85 9d 3f        mov $r12 0x3f9d85a8
00005edf: 7e a3 11 00           lcall 0x11a3
00005ee3: b2 3a                 mov b32 $r10 $r3
00005ee5: 4b 74 10              mov $r11 0x1074
00005ee8: dc a1 92 d6 91        mov $r12 0x91d692a1
00005eed: 7e a3 11 00           lcall 0x11a3
00005ef1: b2 3a                 mov b32 $r10 $r3
00005ef3: 4b 78 10              mov $r11 0x1078
00005ef6: dc ad e6 12 11        mov $r12 0x1112e6ad
00005efb: 3e e0 5f 00           lbra 0x5fe0
00005eff: b3 5d 06 e5 00      B bra b32 $r5 0x6 ne 0x5fe4
00005f04: 4b 3c 10              mov $r11 0x103c
00005f07: dc 2c f7 2b fc        mov $r12 0xfc2bf72c
00005f0c: b2 3a                 mov b32 $r10 $r3
00005f0e: 7e a3 11 00           lcall 0x11a3
00005f12: b2 3a                 mov b32 $r10 $r3
00005f14: 4b 40 10              mov $r11 0x1040
00005f17: dc 94 21 31 22        mov $r12 0x22312194
00005f1c: 7e a3 11 00           lcall 0x11a3
00005f20: b2 3a                 mov b32 $r10 $r3
00005f22: 4b 44 10              mov $r11 0x1044
00005f25: dc c2 64 4c c8        mov $r12 0xc84c64c2
00005f2a: 7e a3 11 00           lcall 0x11a3
00005f2e: b2 3a                 mov b32 $r10 $r3
00005f30: 4b 48 10              mov $r11 0x1048
00005f33: dc a3 5f 55 9f        mov $r12 0x9f555fa3
00005f38: 7e a3 11 00           lcall 0x11a3
00005f3c: b2 3a                 mov b32 $r10 $r3
00005f3e: 4b 4c 10              mov $r11 0x104c
00005f41: dc 51 b1 53 6f        mov $r12 0x6f53b151
00005f46: 7e a3 11 00           lcall 0x11a3
00005f4a: b2 3a                 mov b32 $r10 $r3
00005f4c: 4b 50 10              mov $r11 0x1050
00005f4f: dc 6b b8 93 23        mov $r12 0x2393b86b
00005f54: 7e a3 11 00           lcall 0x11a3
00005f58: b2 3a                 mov b32 $r10 $r3
00005f5a: 4b 54 10              mov $r11 0x1054
00005f5d: dc bd ea 40 59        mov $r12 0x5940eabd
00005f62: 7e a3 11 00           lcall 0x11a3
00005f66: b2 3a                 mov b32 $r10 $r3
00005f68: 4b 58 10              mov $r11 0x1058
00005f6b: dc 19 77 38 96        mov $r12 0x96387719
00005f70: 7e a3 11 00           lcall 0x11a3
00005f74: b2 3a                 mov b32 $r10 $r3
00005f76: 4b 5c 10              mov $r11 0x105c
00005f79: dc e3 ff 8e a8        mov $r12 0xa88effe3
00005f7e: 7e a3 11 00           lcall 0x11a3
00005f82: b2 3a                 mov b32 $r10 $r3
00005f84: 4b 60 10              mov $r11 0x1060
00005f87: dc e2 3e 28 96        mov $r12 0x96283ee2
00005f8c: 7e a3 11 00           lcall 0x11a3
00005f90: b2 3a                 mov b32 $r10 $r3
00005f92: 4b 64 10              mov $r11 0x1064
00005f95: dc 92 39 86 53        mov $r12 0x53863992
00005f9a: 7e a3 11 00           lcall 0x11a3
00005f9e: b2 3a                 mov b32 $r10 $r3
00005fa0: 4b 68 10              mov $r11 0x1068
00005fa3: dc 25 1e 5e be        mov $r12 0xbe5e1e25
00005fa8: 7e a3 11 00           lcall 0x11a3
00005fac: b2 3a                 mov b32 $r10 $r3
00005fae: 4b 6c 10              mov $r11 0x106c
00005fb1: dc aa b8 85 2c        mov $r12 0x2c85b8aa
00005fb6: 7e a3 11 00           lcall 0x11a3
00005fba: b2 3a                 mov b32 $r10 $r3
00005fbc: 4b 70 10              mov $r11 0x1070
00005fbf: dc fc 99 01 2b        mov $r12 0x2b0199fc
00005fc4: 7e a3 11 00           lcall 0x11a3
00005fc8: b2 3a                 mov b32 $r10 $r3
00005fca: 4b 74 10              mov $r11 0x1074
00005fcd: dc a2 2c c5 81        mov $r12 0x81c52ca2
00005fd2: 7e a3 11 00           lcall 0x11a3
00005fd6: b2 3a                 mov b32 $r10 $r3
00005fd8: 4b 78 10              mov $r11 0x1078
00005fdb: dc dc 2d b7 0e        mov $r12 0xeb72ddc
00005fe0: 7e a3 11 00         B lcall 0x11a3
00005fe4: bd c4               B clear b32 $r12
00005fe6: b2 3a               B mov b32 $r10 $r3
00005fe8: 4b 08 10              mov $r11 0x1008
00005feb: 7e a3 11 00           lcall 0x11a3
00005fef: b2 3a                 mov b32 $r10 $r3
00005ff1: 4b 7c 10              mov $r11 0x107c
00005ff4: 8c 01 00 01           mov $r12 0x10001
00005ff8: 7e a3 11 00           lcall 0x11a3
00005ffc: 3e 08 60 00           lbra 0x6008
00006000: 06 1c               B mov $r6 0x1c
00006002: 3e 08 60 00           lbra 0x6008
00006006: 06 5d               B mov $r6 0x5d
00006008: fe 49 01            B mov $r9 $sp
0000600b: 90 99 1c              add b32 $r9 $r9 0x1c
0000600e: bf 9f                 ld b32 $r15 D[$r9]
00006010: 89 40 61 00           mov $r9 0x6140
00006014: bf 99                 ld b32 $r9 D[$r9]
00006016: b2 6a                 mov b32 $r10 $r6
00006018: a6 f9                 cmp b32 $r15 $r9
0000601a: f4 0b 07              bra e 0x6021
0000601d: 7e 1b 81 00           lcall 0x811b
00006021: fb 65 04            B mpopaddret $r6 0x4

00006024: f4 30 fc           C  add $sp -0x4
00006027: 8f 40 61 00           mov $r15 0x6140
0000602b: f9 22                 mpush $r2
0000602d: bf ff                 ld b32 $r15 D[$r15]
0000602f: fe 49 01              mov $r9 $sp
00006032: 90 99 0c              add b32 $r9 $r9 0xc
00006035: b2 a0                 mov b32 $r0 $r10
00006037: b2 b1                 mov b32 $r1 $r11
00006039: b2 c2                 mov b32 $r2 $r12
0000603b: a0 9f                 st b32 D[$r9] $r15
0000603d: 7e 2a 5c 00           lcall 0x5c2a
00006041: b3 a4 00 0e           bra b32 $r10 0x0 ne 0x604f
00006045: b2 0a                 mov b32 $r10 $r0
00006047: b2 1b                 mov b32 $r11 $r1
00006049: b2 2c                 mov b32 $r12 $r2
0000604b: 7e 20 59 00           lcall 0x5920
0000604f: fe 49 01            B mov $r9 $sp
00006052: 90 99 0c              add b32 $r9 $r9 0xc
00006055: bf 9f                 ld b32 $r15 D[$r9]
00006057: 89 40 61 00           mov $r9 0x6140
0000605b: bf 99                 ld b32 $r9 D[$r9]
0000605d: a6 f9                 cmp b32 $r15 $r9
0000605f: f4 0b 07              bra e 0x6066
00006062: 7e 1b 81 00           lcall 0x811b
00006066: fb 25 04            B mpopaddret $r2 0x4

00006069: f4 30 fc           C  add $sp -0x4
0000606c: 8f 40 61 00           mov $r15 0x6140
00006070: f9 02                 mpush $r0
00006072: bf ff                 ld b32 $r15 D[$r15]
00006074: fe 49 01              mov $r9 $sp
00006077: 90 99 04              add b32 $r9 $r9 0x4
0000607a: 32 bc                 mov b8 $r12 $r11
0000607c: b2 a0                 mov b32 $r0 $r10
0000607e: f0 c4 ff              and $r12 0xff
00006081: 4b 04 11              mov $r11 0x1104
00006084: a0 9f                 st b32 D[$r9] $r15
00006086: 7e a3 11 00           lcall 0x11a3
0000608a: b2 0a                 mov b32 $r10 $r0
0000608c: 4b 08 11              mov $r11 0x1108
0000608f: 7e b8 12 00           lcall 0x12b8
00006093: 0e 5f                 mov $r14 0x5f
00006095: 33 a4 00 06           bra b8 $r10 0x0 ne 0x609b
00006099: bd e4                 clear b32 $r14
0000609b: fe 49 01            B mov $r9 $sp
0000609e: 90 99 04              add b32 $r9 $r9 0x4
000060a1: bf 9f                 ld b32 $r15 D[$r9]
000060a3: 89 40 61 00           mov $r9 0x6140
000060a7: bf 99                 ld b32 $r9 D[$r9]
000060a9: b2 ea                 mov b32 $r10 $r14
000060ab: a6 f9                 cmp b32 $r15 $r9
000060ad: f4 0b 07              bra e 0x60b4
000060b0: 7e 1b 81 00           lcall 0x811b
000060b4: fb 05 04            B mpopaddret $r0 0x4

000060b7: f4 30 fc           C  add $sp -0x4
000060ba: 8f 40 61 00           mov $r15 0x6140
000060be: f9 12                 mpush $r1
000060c0: bf ff                 ld b32 $r15 D[$r15]
000060c2: fe 49 01              mov $r9 $sp
000060c5: 90 99 08              add b32 $r9 $r9 0x8
000060c8: 32 b1                 mov b8 $r1 $r11
000060ca: b2 a0                 mov b32 $r0 $r10
000060cc: 4b 00 11              mov $r11 0x1100
000060cf: c4 1c ff              and $r12 $r1 0xff
000060d2: a0 9f                 st b32 D[$r9] $r15
000060d4: 7e a3 11 00           lcall 0x11a3
000060d8: b2 0a                 mov b32 $r10 $r0
000060da: 4b 08 11              mov $r11 0x1108
000060dd: 7e b8 12 00           lcall 0x12b8
000060e1: 0e 5e                 mov $r14 0x5e
000060e3: 26 1a                 cmp b8 $r1 $r10
000060e5: f4 1b 05              bra ne 0x60ea
000060e8: bd e4                 clear b32 $r14
000060ea: fe 49 01            B mov $r9 $sp
000060ed: 90 99 08              add b32 $r9 $r9 0x8
000060f0: bf 9f                 ld b32 $r15 D[$r9]
000060f2: 89 40 61 00           mov $r9 0x6140
000060f6: bf 99                 ld b32 $r9 D[$r9]
000060f8: b2 ea                 mov b32 $r10 $r14
000060fa: a6 f9                 cmp b32 $r15 $r9
000060fc: f4 0b 07              bra e 0x6103
000060ff: 7e 1b 81 00           lcall 0x811b
00006103: fb 15 04            B mpopaddret $r1 0x4

00006106: f4 30 fc           C  add $sp -0x4
00006109: 8f 40 61 00           mov $r15 0x6140
0000610d: f9 02                 mpush $r0
0000610f: bf ff                 ld b32 $r15 D[$r15]
00006111: fe 49 01              mov $r9 $sp
00006114: 90 99 04              add b32 $r9 $r9 0x4
00006117: b2 a0                 mov b32 $r0 $r10
00006119: a0 9f                 st b32 D[$r9] $r15
0000611b: 4b 7c 10              mov $r11 0x107c
0000611e: 7e b8 12 00           lcall 0x12b8
00006122: 4b 7c 10              mov $r11 0x107c
00006125: c5 ac 20              or $r12 $r10 0x20
00006128: b2 0a                 mov b32 $r10 $r0
0000612a: 7e a3 11 00           lcall 0x11a3
0000612e: b2 0a                 mov b32 $r10 $r0
00006130: 4b 80 10              mov $r11 0x1080
00006133: 7e b8 12 00           lcall 0x12b8
00006137: 0e 5c                 mov $r14 0x5c
00006139: f0 a4 07              and $r10 0x7
0000613c: b3 a4 07 06           bra b32 $r10 0x7 ne 0x6142
00006140: bd e4                 clear b32 $r14
00006142: fe 49 01            B mov $r9 $sp
00006145: 90 99 04              add b32 $r9 $r9 0x4
00006148: bf 9f                 ld b32 $r15 D[$r9]
0000614a: 89 40 61 00           mov $r9 0x6140
0000614e: bf 99                 ld b32 $r9 D[$r9]
00006150: b2 ea                 mov b32 $r10 $r14
00006152: a6 f9                 cmp b32 $r15 $r9
00006154: f4 0b 07              bra e 0x615b
00006157: 7e 1b 81 00           lcall 0x811b
0000615b: fb 05 04            B mpopaddret $r0 0x4

0000615e: f4 30 f8           C  add $sp -0x8
00006161: 8f 40 61 00           mov $r15 0x6140
00006165: f9 32                 mpush $r3
00006167: bf ff                 ld b32 $r15 D[$r15]
00006169: fe 49 01              mov $r9 $sp
0000616c: 90 99 14              add b32 $r9 $r9 0x14
0000616f: b2 b0                 mov b32 $r0 $r11
00006171: a0 9f                 st b32 D[$r9] $r15
00006173: b2 a2                 mov b32 $r2 $r10
00006175: b3 b9 00 d2 00        bra b32 $r11 0x0 e 0x6247
0000617a: 4b 80 10              mov $r11 0x1080
0000617d: 7e b8 12 00           lcall 0x12b8
00006181: f0 a4 07              and $r10 0x7
00006184: b3 a4 01 10           bra b32 $r10 0x1 ne 0x6194
00006188: b2 2a                 mov b32 $r10 $r2
0000618a: 01 7d                 mov $r1 0x7d
0000618c: 7e 06 61 00           lcall 0x6106
00006190: 3e 49 62 00           lbra 0x6249
00006194: 18 0e 04            B ld b8 $r14 D[$r0+0x4]
00006197: 18 09 05              ld b8 $r9 D[$r0+0x5]
0000619a: 18 0f 06              ld b8 $r15 D[$r0+0x6]
0000619d: 18 0d 07              ld b8 $r13 D[$r0+0x7]
000061a0: f0 e4 ff              and $r14 0xff
000061a3: f0 94 ff              and $r9 0xff
000061a6: b6 94 08              shl b32 $r9 0x8
000061a9: fd 9e 05              or $r9 $r14
000061ac: f0 f4 ff              and $r15 0xff
000061af: b6 d4 18              shl b32 $r13 0x18
000061b2: b6 f4 10              shl b32 $r15 0x10
000061b5: fd f9 05              or $r15 $r9
000061b8: d9 ff ff ff 1f        mov $r9 0x1fffffff
000061bd: ff df 35              or $r3 $r13 $r15
000061c0: a6 39                 cmp b32 $r3 $r9
000061c2: f5 0c 85 00           bra a 0x6247
000061c6: 18 0e 03              ld b8 $r14 D[$r0+0x3]
000061c9: 3f 0f                 ld b8 $r15 D[$r0]
000061cb: 18 09 01              ld b8 $r9 D[$r0+0x1]
000061ce: 18 0a 02              ld b8 $r10 D[$r0+0x2]
000061d1: b6 e4 18              shl b32 $r14 0x18
000061d4: f0 f4 ff              and $r15 0xff
000061d7: f0 94 ff              and $r9 0xff
000061da: b6 94 08              shl b32 $r9 0x8
000061dd: fd 9f 05              or $r9 $r15
000061e0: f0 a4 ff              and $r10 0xff
000061e3: fe 40 01              mov $r0 $sp
000061e6: b6 a4 10              shl b32 $r10 0x10
000061e9: 90 00 13              add b32 $r0 $r0 0x13
000061ec: fd a9 05              or $r10 $r9
000061ef: b2 0b                 mov b32 $r11 $r0
000061f1: ff ea a5              or $r10 $r14 $r10
000061f4: 7e b5 57 00           lcall 0x57b5
000061f8: b2 a1                 mov b32 $r1 $r10
000061fa: b3 a4 00 4f           bra b32 $r10 0x0 ne 0x6249
000061fe: 3f 0c                 ld b8 $r12 D[$r0]
00006200: b2 2a                 mov b32 $r10 $r2
00006202: 4b 04 10              mov $r11 0x1004
00006205: 40 1c 10              mov $r0 0x101c
00006208: b6 c4 18              shl b32 $r12 0x18
0000620b: f1 c5 04 30           or $r12 0x3004
0000620f: 7e a3 11 00           lcall 0x11a3
00006213: b2 0b               B mov b32 $r11 $r0
00006215: b2 2a                 mov b32 $r10 $r2
00006217: 90 00 04              add b32 $r0 $r0 0x4
0000621a: bd c4                 clear b32 $r12
0000621c: 7e a3 11 00           lcall 0x11a3
00006220: b3 0e 2c 10 f3        bra b32 $r0 0x102c ne 0x6213
00006225: b2 0b               B mov b32 $r11 $r0
00006227: b2 2a                 mov b32 $r10 $r2
00006229: 90 00 04              add b32 $r0 $r0 0x4
0000622c: bd c4                 clear b32 $r12
0000622e: 7e a3 11 00           lcall 0x11a3
00006232: b3 0e 3c 10 f3        bra b32 $r0 0x103c ne 0x6225
00006237: b2 2a                 mov b32 $r10 $r2
00006239: 94 3c 03              shl b32 $r12 $r3 0x3
0000623c: 4b 1c 10              mov $r11 0x101c
0000623f: 7e a3 11 00           lcall 0x11a3
00006243: 3e 49 62 00           lbra 0x6249
00006247: 01 1c               B mov $r1 0x1c
00006249: fe 49 01            B mov $r9 $sp
0000624c: 90 99 14              add b32 $r9 $r9 0x14
0000624f: bf 9f                 ld b32 $r15 D[$r9]
00006251: 89 40 61 00           mov $r9 0x6140
00006255: bf 99                 ld b32 $r9 D[$r9]
00006257: b2 1a                 mov b32 $r10 $r1
00006259: a6 f9                 cmp b32 $r15 $r9
0000625b: f4 0b 07              bra e 0x6262
0000625e: 7e 1b 81 00           lcall 0x811b
00006262: fb 35 08            B mpopaddret $r3 0x8

00006265: f4 30 fc           C  add $sp -0x4
00006268: 89 40 61 00           mov $r9 0x6140
0000626c: f9 32                 mpush $r3
0000626e: bf 99                 ld b32 $r9 D[$r9]
00006270: fe 4f 01              mov $r15 $sp
00006273: 90 ff 10              add b32 $r15 $r15 0x10
00006276: b2 b3                 mov b32 $r3 $r11
00006278: b2 a0                 mov b32 $r0 $r10
0000627a: a0 f9                 st b32 D[$r15] $r9
0000627c: 4b 08 11              mov $r11 0x1108
0000627f: 7e b8 12 00           lcall 0x12b8
00006283: 0e 7e                 mov $r14 0x7e
00006285: 33 a4 00 57           bra b8 $r10 0x0 ne 0x62dc
00006289: 4b 7c 10              mov $r11 0x107c
0000628c: b2 0a                 mov b32 $r10 $r0
0000628e: 7e b8 12 00           lcall 0x12b8
00006292: 4b 7c 10              mov $r11 0x107c
00006295: c5 ac 40              or $r12 $r10 0x40
00006298: b2 0a                 mov b32 $r10 $r0
0000629a: 7e a3 11 00           lcall 0x11a3
0000629e: b2 0a                 mov b32 $r10 $r0
000062a0: 0b 2c                 mov $r11 0x2c
000062a2: 7e b8 12 00           lcall 0x12b8
000062a6: b2 a2                 mov b32 $r2 $r10
000062a8: 4b 7c 10            B mov $r11 0x107c
000062ab: b2 0a                 mov b32 $r10 $r0
000062ad: 7e b8 12 00           lcall 0x12b8
000062b1: 0b 2c                 mov $r11 0x2c
000062b3: b2 a1                 mov b32 $r1 $r10
000062b5: b2 0a                 mov b32 $r10 $r0
000062b7: 7e b8 12 00           lcall 0x12b8
000062bb: bb a2 02              sub b32 $r10 $r2
000062be: a6 a3                 cmp b32 $r10 $r3
000062c0: f4 0d 09              bra be 0x62c9
000062c3: 0e 61                 mov $r14 0x61
000062c5: 3e dc 62 00           lbra 0x62dc
000062c9: c4 19 40            B and $r9 $r1 0x40
000062cc: f4 1b dc              bra ne 0x62a8
000062cf: b2 0a                 mov b32 $r10 $r0
000062d1: db 00 84 d7 17        mov $r11 0x17d78400
000062d6: 7e b5 58 00           lcall 0x58b5
000062da: b2 ae                 mov b32 $r14 $r10
000062dc: fe 49 01            B mov $r9 $sp
000062df: 90 99 10              add b32 $r9 $r9 0x10
000062e2: bf 9f                 ld b32 $r15 D[$r9]
000062e4: 89 40 61 00           mov $r9 0x6140
000062e8: bf 99                 ld b32 $r9 D[$r9]
000062ea: b2 ea                 mov b32 $r10 $r14
000062ec: a6 f9                 cmp b32 $r15 $r9
000062ee: f4 0b 07              bra e 0x62f5
000062f1: 7e 1b 81 00           lcall 0x811b
000062f5: fb 35 04            B mpopaddret $r3 0x4

000062f8: f5 30 78 ff        C  add $sp -0x88
000062fc: 8f 40 61 00           mov $r15 0x6140
00006300: f9 82                 mpush $r8
00006302: bf ff                 ld b32 $r15 D[$r15]
00006304: bd e4                 clear b32 $r14
00006306: fe 49 01              mov $r9 $sp
00006309: 90 99 a8              add b32 $r9 $r9 0xa8
0000630c: a0 9f                 st b32 D[$r9] $r15
0000630e: 92 99 7c              sub b32 $r9 $r9 0x7c
00006311: b2 c8                 mov b32 $r8 $r12
00006313: a0 9e                 st b32 D[$r9] $r14
00006315: b2 a5                 mov b32 $r5 $r10
00006317: 0c 40                 mov $r12 0x40
00006319: b2 b1                 mov b32 $r1 $r11
0000631b: fe 44 01              mov $r4 $sp
0000631e: bd b4                 clear b32 $r11
00006320: 90 44 30              add b32 $r4 $r4 0x30
00006323: fe 46 01              mov $r6 $sp
00006326: a0 4e                 st b32 D[$r4] $r14
00006328: 90 66 48              add b32 $r6 $r6 0x48
0000632b: b2 6a                 mov b32 $r10 $r6
0000632d: 7e d3 0e 00           lcall 0xed3
00006331: fe 47 01              mov $r7 $sp
00006334: bd b4                 clear b32 $r11
00006336: 90 77 88              add b32 $r7 $r7 0x88
00006339: 0c 20                 mov $r12 0x20
0000633b: b2 7a                 mov b32 $r10 $r7
0000633d: 7e d3 0e 00           lcall 0xed3
00006341: 18 59 04              ld b8 $r9 D[$r5+0x4]
00006344: 33 99 00 e6 01        bra b8 $r9 0x0 e 0x652a
00006349: b3 19 00 e1 01        bra b32 $r1 0x0 e 0x652a
0000634e: 3f 1f                 ld b8 $r15 D[$r1]
00006350: 18 19 01              ld b8 $r9 D[$r1+0x1]
00006353: 18 1e 03              ld b8 $r14 D[$r1+0x3]
00006356: 18 1a 02              ld b8 $r10 D[$r1+0x2]
00006359: f0 f4 ff              and $r15 0xff
0000635c: f0 94 ff              and $r9 0xff
0000635f: b6 e4 18              shl b32 $r14 0x18
00006362: b6 94 08              shl b32 $r9 0x8
00006365: fd 9f 05              or $r9 $r15
00006368: f0 a4 ff              and $r10 0xff
0000636b: b2 4b                 mov b32 $r11 $r4
0000636d: b6 a4 10              shl b32 $r10 0x10
00006370: fd a9 05              or $r10 $r9
00006373: ff ea a5              or $r10 $r14 $r10
00006376: 7e 6d 58 00           lcall 0x586d
0000637a: b3 ad 00 b2 01        bra b32 $r10 0x0 ne 0x652c
0000637f: 3f 1a                 ld b8 $r10 D[$r1]
00006381: 18 10 01              ld b8 $r0 D[$r1+0x1]
00006384: 18 12 02              ld b8 $r2 D[$r1+0x2]
00006387: 18 13 03              ld b8 $r3 D[$r1+0x3]
0000638a: c4 af ff              and $r15 $r10 0xff
0000638d: c4 09 ff              and $r9 $r0 0xff
00006390: b6 94 08              shl b32 $r9 0x8
00006393: fd 9f 05              or $r9 $r15
00006396: c4 2f ff              and $r15 $r2 0xff
00006399: b6 f4 10              shl b32 $r15 0x10
0000639c: fd f9 05              or $r15 $r9
0000639f: 94 39 18              shl b32 $r9 $r3 0x18
000063a2: fd 9f 05              or $r9 $r15
000063a5: b3 9d 02 85 01        bra b32 $r9 0x2 ne 0x652a
000063aa: 18 1e 48              ld b8 $r14 D[$r1+0x48]
000063ad: 18 19 49              ld b8 $r9 D[$r1+0x49]
000063b0: 18 1f 4a              ld b8 $r15 D[$r1+0x4a]
000063b3: 18 1d 4b              ld b8 $r13 D[$r1+0x4b]
000063b6: bf 4c                 ld b32 $r12 D[$r4]
000063b8: f0 e4 ff              and $r14 0xff
000063bb: f0 94 ff              and $r9 0xff
000063be: f0 f4 ff              and $r15 0xff
000063c1: b6 94 08              shl b32 $r9 0x8
000063c4: b6 f4 10              shl b32 $r15 0x10
000063c7: fd 9e 05              or $r9 $r14
000063ca: b6 d4 18              shl b32 $r13 0x18
000063cd: fd f9 05              or $r15 $r9
000063d0: fd df 05              or $r13 $r15
000063d3: a6 dc                 cmp b32 $r13 $r12
000063d5: f5 0c 55 01           bra a 0x652a
000063d9: b3 d9 00 51 01        bra b32 $r13 0x0 e 0x652a
000063de: fe 4b 01              mov $r11 $sp
000063e1: 90 bb 24              add b32 $r11 $r11 0x24
000063e4: 20 ba                 st b8 D[$r11] $r10
000063e6: 35 b0 01              st b8 D[$r11+0x1] $r0
000063e9: 35 b2 02              st b8 D[$r11+0x2] $r2
000063ec: 35 b3 03              st b8 D[$r11+0x3] $r3
000063ef: 18 19 04              ld b8 $r9 D[$r1+0x4]
000063f2: b2 7c                 mov b32 $r12 $r7
000063f4: b2 5a                 mov b32 $r10 $r5
000063f6: 0d 01                 mov $r13 0x1
000063f8: 35 b9 04              st b8 D[$r11+0x4] $r9
000063fb: 18 19 05              ld b8 $r9 D[$r1+0x5]
000063fe: 35 b9 05              st b8 D[$r11+0x5] $r9
00006401: 18 19 06              ld b8 $r9 D[$r1+0x6]
00006404: 35 b9 06              st b8 D[$r11+0x6] $r9
00006407: 18 19 07              ld b8 $r9 D[$r1+0x7]
0000640a: 35 b9 07              st b8 D[$r11+0x7] $r9
0000640d: 7e 1f 5a 00           lcall 0x5a1f
00006411: b3 ad 00 1b 01        bra b32 $r10 0x0 ne 0x652c
00006416: bf 4c                 ld b32 $r12 D[$r4]
00006418: bd b4                 clear b32 $r11
0000641a: b2 6a                 mov b32 $r10 $r6
0000641c: 7e d3 0e 00           lcall 0xed3
00006420: 18 1f 48              ld b8 $r15 D[$r1+0x48]
00006423: 18 19 49              ld b8 $r9 D[$r1+0x49]
00006426: 18 1e 4b              ld b8 $r14 D[$r1+0x4b]
00006429: 18 1c 4a              ld b8 $r12 D[$r1+0x4a]
0000642c: f0 f4 ff              and $r15 0xff
0000642f: f0 94 ff              and $r9 0xff
00006432: b6 e4 18              shl b32 $r14 0x18
00006435: b6 94 08              shl b32 $r9 0x8
00006438: fd 9f 05              or $r9 $r15
0000643b: 90 1b 08              add b32 $r11 $r1 0x8
0000643e: f0 c4 ff              and $r12 0xff
00006441: b2 6a                 mov b32 $r10 $r6
00006443: b6 c4 10              shl b32 $r12 0x10
00006446: fd c9 05              or $r12 $r9
00006449: ff ec c5              or $r12 $r14 $r12
0000644c: 7e 0c 0f 00           lcall 0xf0c
00006450: bf 4b                 ld b32 $r11 D[$r4]
00006452: b2 6a                 mov b32 $r10 $r6
00006454: bd f4                 clear b32 $r15
00006456: 3e 66 64 00           lbra 0x6466
0000645a: 3c af 98            B ld b8 $r9 D[$r10+$r15]
0000645d: f0 96 5c              xor $r9 0x5c
00006460: 3c a9 f9              st b8 D[$r10+$r15] $r9
00006463: 90 ff 01              add b32 $r15 $r15 0x1
00006466: a6 fb               B cmp b32 $r15 $r11
00006468: f4 08 f2              bra b 0x645a
0000646b: 3f 1f                 ld b8 $r15 D[$r1]
0000646d: 18 19 01              ld b8 $r9 D[$r1+0x1]
00006470: 18 1e 03              ld b8 $r14 D[$r1+0x3]
00006473: 18 1a 02              ld b8 $r10 D[$r1+0x2]
00006476: f0 f4 ff              and $r15 0xff
00006479: f0 94 ff              and $r9 0xff
0000647c: b6 e4 18              shl b32 $r14 0x18
0000647f: b6 94 08              shl b32 $r9 0x8
00006482: fd 9f 05              or $r9 $r15
00006485: f0 a4 ff              and $r10 0xff
00006488: fe 44 01              mov $r4 $sp
0000648b: b6 a4 10              shl b32 $r10 0x10
0000648e: 90 44 2c              add b32 $r4 $r4 0x2c
00006491: fd a9 05              or $r10 $r9
00006494: b2 4b                 mov b32 $r11 $r4
00006496: ff ea a5              or $r10 $r14 $r10
00006499: 7e 08 58 00           lcall 0x5808
0000649d: b3 ad 00 8f 00        bra b32 $r10 0x0 ne 0x652c
000064a2: bf 49                 ld b32 $r9 D[$r4]
000064a4: fe 43 01              mov $r3 $sp
000064a7: 90 33 30              add b32 $r3 $r3 0x30
000064aa: bf 3f                 ld b32 $r15 D[$r3]
000064ac: fe 42 01              mov $r2 $sp
000064af: b2 5a                 mov b32 $r10 $r5
000064b1: 90 22 24              add b32 $r2 $r2 0x24
000064b4: bc 9f 90              add b32 $r9 $r9 $r15
000064b7: b2 2b                 mov b32 $r11 $r2
000064b9: b5 29 01              st b32 D[$r2+0x4] $r9
000064bc: 7e 5e 61 00           lcall 0x615e
000064c0: b3 a4 00 6c           bra b32 $r10 0x0 ne 0x652c
000064c4: bf 33                 ld b32 $r3 D[$r3]
000064c6: fe 49 01              mov $r9 $sp
000064c9: 90 99 48              add b32 $r9 $r9 0x48
000064cc: fe 40 01              mov $r0 $sp
000064cf: b2 2b                 mov b32 $r11 $r2
000064d1: 90 00 34              add b32 $r0 $r0 0x34
000064d4: b5 03 02              st b32 D[$r0+0x8] $r3
000064d7: b5 0a 04              st b32 D[$r0+0x10] $r10
000064da: 20 0a                 st b8 D[$r0] $r10
000064dc: b5 0a 01              st b32 D[$r0+0x4] $r10
000064df: 03 01                 mov $r3 0x1
000064e1: b5 09 03              st b32 D[$r0+0xc] $r9
000064e4: 35 03 01              st b8 D[$r0+0x1] $r3
000064e7: b2 5a                 mov b32 $r10 $r5
000064e9: b2 0c                 mov b32 $r12 $r0
000064eb: 7e 24 60 00           lcall 0x6024
000064ef: b3 a4 00 3d           bra b32 $r10 0x0 ne 0x652c
000064f3: bf 44                 ld b32 $r4 D[$r4]
000064f5: fe 49 01              mov $r9 $sp
000064f8: 90 99 88              add b32 $r9 $r9 0x88
000064fb: b5 0a 04              st b32 D[$r0+0x10] $r10
000064fe: 20 0a                 st b8 D[$r0] $r10
00006500: 35 0a 01              st b8 D[$r0+0x1] $r10
00006503: b5 0a 01              st b32 D[$r0+0x4] $r10
00006506: b5 04 02              st b32 D[$r0+0x8] $r4
00006509: b2 2b                 mov b32 $r11 $r2
0000650b: b2 0c                 mov b32 $r12 $r0
0000650d: b5 09 03              st b32 D[$r0+0xc] $r9
00006510: b2 5a                 mov b32 $r10 $r5
00006512: 7e 24 60 00           lcall 0x6024
00006516: b3 a4 00 16           bra b32 $r10 0x0 ne 0x652c
0000651a: b2 5a                 mov b32 $r10 $r5
0000651c: b2 1b                 mov b32 $r11 $r1
0000651e: b2 8c                 mov b32 $r12 $r8
00006520: 32 3d                 mov b8 $r13 $r3
00006522: 7e 1f 5a 00           lcall 0x5a1f
00006526: 3e 2c 65 00           lbra 0x652c
0000652a: 0a 1c               B mov $r10 0x1c
0000652c: fe 49 01            B mov $r9 $sp
0000652f: 90 99 a8              add b32 $r9 $r9 0xa8
00006532: bf 9f                 ld b32 $r15 D[$r9]
00006534: 89 40 61 00           mov $r9 0x6140
00006538: bf 99                 ld b32 $r9 D[$r9]
0000653a: a6 f9                 cmp b32 $r15 $r9
0000653c: f4 0b 07              bra e 0x6543
0000653f: 7e 1b 81 00           lcall 0x811b
00006543: fb 83 88 00         B mpopaddret $r8 0x88

00006547: f4 30 fc           C  add $sp -0x4
0000654a: 89 40 61 00           mov $r9 0x6140
0000654e: f9 02                 mpush $r0
00006550: bf 99                 ld b32 $r9 D[$r9]
00006552: fe 4f 01              mov $r15 $sp
00006555: 90 ff 04              add b32 $r15 $r15 0x4
00006558: a0 f9                 st b32 D[$r15] $r9
0000655a: 18 a9 04              ld b8 $r9 D[$r10+0x4]
0000655d: 33 90 00 3f           bra b8 $r9 0x0 e 0x659c
00006561: b3 b0 00 3b           bra b32 $r11 0x0 e 0x659c
00006565: 18 bd 03              ld b8 $r13 D[$r11+0x3]
00006568: 3f be                 ld b8 $r14 D[$r11]
0000656a: 18 b9 01              ld b8 $r9 D[$r11+0x1]
0000656d: 18 bf 02              ld b8 $r15 D[$r11+0x2]
00006570: b6 d4 18              shl b32 $r13 0x18
00006573: f0 e4 ff              and $r14 0xff
00006576: f0 94 ff              and $r9 0xff
00006579: f0 f4 ff              and $r15 0xff
0000657c: b6 94 08              shl b32 $r9 0x8
0000657f: b6 f4 10              shl b32 $r15 0x10
00006582: fd 9e 05              or $r9 $r14
00006585: fd f9 05              or $r15 $r9
00006588: fd df 05              or $r13 $r15
0000658b: b3 d4 02 11           bra b32 $r13 0x2 ne 0x659c
0000658f: 3d 94                 clear b8 $r9
00006591: 35 c9 01              st b8 D[$r12+0x1] $r9
00006594: 7e 24 60 00           lcall 0x6024
00006598: 3e 9e 65 00           lbra 0x659e
0000659c: 0a 1c               B mov $r10 0x1c
0000659e: fe 49 01            B mov $r9 $sp
000065a1: 90 99 04              add b32 $r9 $r9 0x4
000065a4: bf 9f                 ld b32 $r15 D[$r9]
000065a6: 89 40 61 00           mov $r9 0x6140
000065aa: bf 99                 ld b32 $r9 D[$r9]
000065ac: a6 f9                 cmp b32 $r15 $r9
000065ae: f4 0b 07              bra e 0x65b5
000065b1: 7e 1b 81 00           lcall 0x811b
000065b5: fb 05 04            B mpopaddret $r0 0x4

000065b8: f4 30 a4           C  add $sp -0x5c
000065bb: 8f 40 61 00           mov $r15 0x6140
000065bf: f9 32                 mpush $r3
000065c1: bf ff                 ld b32 $r15 D[$r15]
000065c3: fe 49 01              mov $r9 $sp
000065c6: 90 99 68              add b32 $r9 $r9 0x68
000065c9: fe 43 01              mov $r3 $sp
000065cc: a0 9f                 st b32 D[$r9] $r15
000065ce: 18 af 04              ld b8 $r15 D[$r10+0x4]
000065d1: 90 33 10              add b32 $r3 $r3 0x10
000065d4: bd 94                 clear b32 $r9
000065d6: a0 39                 st b32 D[$r3] $r9
000065d8: b2 a2                 mov b32 $r2 $r10
000065da: b2 b1                 mov b32 $r1 $r11
000065dc: 33 f9 00 75 01        bra b8 $r15 0x0 e 0x6751
000065e1: b3 b9 00 70 01        bra b32 $r11 0x0 e 0x6751
000065e6: 3f bf                 ld b8 $r15 D[$r11]
000065e8: 18 b9 01              ld b8 $r9 D[$r11+0x1]
000065eb: 18 be 03              ld b8 $r14 D[$r11+0x3]
000065ee: 18 ba 02              ld b8 $r10 D[$r11+0x2]
000065f1: f0 f4 ff              and $r15 0xff
000065f4: f0 94 ff              and $r9 0xff
000065f7: b6 e4 18              shl b32 $r14 0x18
000065fa: b6 94 08              shl b32 $r9 0x8
000065fd: fd 9f 05              or $r9 $r15
00006600: f0 a4 ff              and $r10 0xff
00006603: b2 3b                 mov b32 $r11 $r3
00006605: b6 a4 10              shl b32 $r10 0x10
00006608: fd a9 05              or $r10 $r9
0000660b: ff ea a5              or $r10 $r14 $r10
0000660e: 7e 6d 58 00           lcall 0x586d
00006612: b3 ad 00 41 01        bra b32 $r10 0x0 ne 0x6753
00006617: 18 1e 04              ld b8 $r14 D[$r1+0x4]
0000661a: 18 19 05              ld b8 $r9 D[$r1+0x5]
0000661d: 18 1f 06              ld b8 $r15 D[$r1+0x6]
00006620: 18 1d 07              ld b8 $r13 D[$r1+0x7]
00006623: f0 e4 ff              and $r14 0xff
00006626: f0 94 ff              and $r9 0xff
00006629: f0 f4 ff              and $r15 0xff
0000662c: b6 94 08              shl b32 $r9 0x8
0000662f: b6 f4 10              shl b32 $r15 0x10
00006632: fd 9e 05              or $r9 $r14
00006635: b6 d4 18              shl b32 $r13 0x18
00006638: fd f9 05              or $r15 $r9
0000663b: ff df b5              or $r11 $r13 $r15
0000663e: f5 0b 13 01           bra e 0x6751
00006642: 3f 1d                 ld b8 $r13 D[$r1]
00006644: 18 19 01              ld b8 $r9 D[$r1+0x1]
00006647: 18 1f 02              ld b8 $r15 D[$r1+0x2]
0000664a: 18 1e 03              ld b8 $r14 D[$r1+0x3]
0000664d: f0 d4 ff              and $r13 0xff
00006650: f0 94 ff              and $r9 0xff
00006653: f0 f4 ff              and $r15 0xff
00006656: b6 94 08              shl b32 $r9 0x8
00006659: b6 f4 10              shl b32 $r15 0x10
0000665c: fd 9d 05              or $r9 $r13
0000665f: b6 e4 18              shl b32 $r14 0x18
00006662: fd f9 05              or $r15 $r9
00006665: fd ef 05              or $r14 $r15
00006668: b3 ed 02 e9 00        bra b32 $r14 0x2 ne 0x6751
0000666d: 18 1e 48              ld b8 $r14 D[$r1+0x48]
00006670: 18 19 49              ld b8 $r9 D[$r1+0x49]
00006673: 18 1f 4a              ld b8 $r15 D[$r1+0x4a]
00006676: 18 1d 4b              ld b8 $r13 D[$r1+0x4b]
00006679: bf 3c                 ld b32 $r12 D[$r3]
0000667b: f0 e4 ff              and $r14 0xff
0000667e: f0 94 ff              and $r9 0xff
00006681: f0 f4 ff              and $r15 0xff
00006684: b6 94 08              shl b32 $r9 0x8
00006687: b6 f4 10              shl b32 $r15 0x10
0000668a: fd 9e 05              or $r9 $r14
0000668d: b6 d4 18              shl b32 $r13 0x18
00006690: fd f9 05              or $r15 $r9
00006693: fd df 05              or $r13 $r15
00006696: a6 dc                 cmp b32 $r13 $r12
00006698: f5 0c b9 00           bra a 0x6751
0000669c: b3 d9 00 b5 00        bra b32 $r13 0x0 e 0x6751
000066a1: b9 c9 00              not b32 $r9 $r12
000066a4: a6 b9                 cmp b32 $r11 $r9
000066a6: f5 0c ab 00           bra a 0x6751
000066aa: bc cb 90              add b32 $r9 $r12 $r11
000066ad: 95 9f 18              shr b32 $r15 $r9 0x18
000066b0: 35 19 04              st b8 D[$r1+0x4] $r9
000066b3: 35 1f 07              st b8 D[$r1+0x7] $r15
000066b6: c7 9f e8              extr $r15 $r9 0x8:0xf
000066b9: c7 99 f0              extr $r9 $r9 0x10:0x17
000066bc: 35 1f 05              st b8 D[$r1+0x5] $r15
000066bf: 35 19 06              st b8 D[$r1+0x6] $r9
000066c2: b2 2a                 mov b32 $r10 $r2
000066c4: b2 1b                 mov b32 $r11 $r1
000066c6: 7e 5e 61 00           lcall 0x615e
000066ca: b3 ad 00 89 00        bra b32 $r10 0x0 ne 0x6753
000066cf: bf 3c                 ld b32 $r12 D[$r3]
000066d1: bd b4                 clear b32 $r11
000066d3: fe 40 01              mov $r0 $sp
000066d6: 90 00 28              add b32 $r0 $r0 0x28
000066d9: b2 0a                 mov b32 $r10 $r0
000066db: 7e d3 0e 00           lcall 0xed3
000066df: 18 1f 48              ld b8 $r15 D[$r1+0x48]
000066e2: 18 19 49              ld b8 $r9 D[$r1+0x49]
000066e5: 18 1e 4b              ld b8 $r14 D[$r1+0x4b]
000066e8: 18 1c 4a              ld b8 $r12 D[$r1+0x4a]
000066eb: f0 f4 ff              and $r15 0xff
000066ee: f0 94 ff              and $r9 0xff
000066f1: b6 e4 18              shl b32 $r14 0x18
000066f4: b6 94 08              shl b32 $r9 0x8
000066f7: fd 9f 05              or $r9 $r15
000066fa: f0 c4 ff              and $r12 0xff
000066fd: b2 0a                 mov b32 $r10 $r0
000066ff: b6 c4 10              shl b32 $r12 0x10
00006702: 90 1b 08              add b32 $r11 $r1 0x8
00006705: fd c9 05              or $r12 $r9
00006708: ff ec c5              or $r12 $r14 $r12
0000670b: 7e 0c 0f 00           lcall 0xf0c
0000670f: bf 3c                 ld b32 $r12 D[$r3]
00006711: bd f4                 clear b32 $r15
00006713: 3e 23 67 00           lbra 0x6723
00006717: 3c 0f 98            B ld b8 $r9 D[$r0+$r15]
0000671a: f0 96 36              xor $r9 0x36
0000671d: 3c 09 f9              st b8 D[$r0+$r15] $r9
00006720: 90 ff 01              add b32 $r15 $r15 0x1
00006723: a6 fc               B cmp b32 $r15 $r12
00006725: f4 08 f2              bra b 0x6717
00006728: bd f4                 clear b32 $r15
0000672a: fe 49 01              mov $r9 $sp
0000672d: 90 99 14              add b32 $r9 $r9 0x14
00006730: b5 9f 04              st b32 D[$r9+0x10] $r15
00006733: b5 9f 01              st b32 D[$r9+0x4] $r15
00006736: 20 9f                 st b8 D[$r9] $r15
00006738: 0f 01                 mov $r15 0x1
0000673a: b5 9c 02              st b32 D[$r9+0x8] $r12
0000673d: b2 2a                 mov b32 $r10 $r2
0000673f: b2 1b                 mov b32 $r11 $r1
00006741: b5 90 03              st b32 D[$r9+0xc] $r0
00006744: b2 9c                 mov b32 $r12 $r9
00006746: 35 9f 01              st b8 D[$r9+0x1] $r15
00006749: 7e 24 60 00           lcall 0x6024
0000674d: 3e 53 67 00           lbra 0x6753
00006751: 0a 1c               B mov $r10 0x1c
00006753: fe 49 01            B mov $r9 $sp
00006756: 90 99 68              add b32 $r9 $r9 0x68
00006759: bf 9f                 ld b32 $r15 D[$r9]
0000675b: 89 40 61 00           mov $r9 0x6140
0000675f: bf 99                 ld b32 $r9 D[$r9]
00006761: a6 f9                 cmp b32 $r15 $r9
00006763: f4 0b 07              bra e 0x676a
00006766: 7e 1b 81 00           lcall 0x811b
0000676a: fb 35 5c            B mpopaddret $r3 0x5c

0000676d: f4 30 fc           C  add $sp -0x4
00006770: f9 12                 mpush $r1
00006772: 81 40 61 00           mov $r1 0x6140
00006776: bf 19                 ld b32 $r9 D[$r1]
00006778: fe 40 01              mov $r0 $sp
0000677b: 8a 4c 82 11           mov $r10 0x11824c
0000677f: 90 00 08              add b32 $r0 $r0 0x8
00006782: a0 09                 st b32 D[$r0] $r9
00006784: 7e ed 11 00           lcall 0x11ed
00006788: bf 0f                 ld b32 $r15 D[$r0]
0000678a: bf 19                 ld b32 $r9 D[$r1]
0000678c: f0 a4 01              and $r10 0x1
0000678f: a6 f9                 cmp b32 $r15 $r9
00006791: f4 0b 07              bra e 0x6798
00006794: 7e 1b 81 00           lcall 0x811b
00006798: fb 15 04            B mpopaddret $r1 0x4

0000679b: 89 40 61 00        C  mov $r9 0x6140
0000679f: bf 99                 ld b32 $r9 D[$r9]
000067a1: f4 30 fc              add $sp -0x4
000067a4: fe 4f 01              mov $r15 $sp
000067a7: a0 f9                 st b32 D[$r15] $r9
000067a9: 33 a0 00 18           bra b8 $r10 0x0 e 0x67c1
000067ad: 7e 6d 67 00           lcall 0x676d
000067b1: 33 a0 01 14           bra b8 $r10 0x1 e 0x67c5
000067b5: 7e 36 6a 00           lcall 0x6a36
000067b9: 7e e7 6c 00           lcall 0x6ce7
000067bd: 3e c5 67 00           lbra 0x67c5
000067c1: 7e ce 6a 00         B lcall 0x6ace
000067c5: fe 49 01            B mov $r9 $sp
000067c8: bf 9f                 ld b32 $r15 D[$r9]
000067ca: 89 40 61 00           mov $r9 0x6140
000067ce: bf 99                 ld b32 $r9 D[$r9]
000067d0: a6 f9                 cmp b32 $r15 $r9
000067d2: f4 0b 07              bra e 0x67d9
000067d5: 7e 1b 81 00           lcall 0x811b
000067d9: f4 30 04            B add $sp 0x4
000067dc: f8 00                 ret

000067de: 89 40 61 00        C  mov $r9 0x6140
000067e2: bf 99                 ld b32 $r9 D[$r9]
000067e4: f4 30 fc              add $sp -0x4
000067e7: fe 4f 01              mov $r15 $sp
000067ea: b8 aa 00 44 02        sub b32 $r10 $r10 0x4400
000067ef: a0 f9                 st b32 D[$r15] $r9
000067f1: 3d e4                 clear b8 $r14
000067f3: b1 a6 fc 13           cmp b32 $r10 0x13fc
000067f7: f4 0c 05              bra a 0x67fc
000067fa: 0e 01                 mov $r14 0x1
000067fc: fe 49 01            B mov $r9 $sp
000067ff: bf 9f                 ld b32 $r15 D[$r9]
00006801: 89 40 61 00           mov $r9 0x6140
00006805: bf 99                 ld b32 $r9 D[$r9]
00006807: 32 ea                 mov b8 $r10 $r14
00006809: a6 f9                 cmp b32 $r15 $r9
0000680b: f4 0b 07              bra e 0x6812
0000680e: 7e 1b 81 00           lcall 0x811b
00006812: f4 30 04            B add $sp 0x4
00006815: f8 00                 ret

00006817: f4 30 fc           C  add $sp -0x4
0000681a: 8f 40 61 00           mov $r15 0x6140
0000681e: f9 02                 mpush $r0
00006820: bf ff                 ld b32 $r15 D[$r15]
00006822: fe 49 01              mov $r9 $sp
00006825: 90 99 04              add b32 $r9 $r9 0x4
00006828: b2 a0                 mov b32 $r0 $r10
0000682a: a0 9f                 st b32 D[$r9] $r15
0000682c: da 10 43 82 00        mov $r10 0x824310
00006831: 7e ed 11 00           lcall 0x11ed
00006835: bd 94                 clear b32 $r9
00006837: f0 a4 ff              and $r10 0xff
0000683a: 3e 44 68 00           lbra 0x6844
0000683e: 90 99 01            B add b32 $r9 $r9 0x1
00006841: b6 a5 01              shr b32 $r10 0x1
00006844: b3 a4 00 fa         B bra b32 $r10 0x0 ne 0x683e
00006848: a0 09                 st b32 D[$r0] $r9
0000684a: fe 49 01              mov $r9 $sp
0000684d: 90 99 04              add b32 $r9 $r9 0x4
00006850: bf 9f                 ld b32 $r15 D[$r9]
00006852: 89 40 61 00           mov $r9 0x6140
00006856: bf 99                 ld b32 $r9 D[$r9]
00006858: a6 f9                 cmp b32 $r15 $r9
0000685a: f4 0b 07              bra e 0x6861
0000685d: 7e 1b 81 00           lcall 0x811b
00006861: fb 05 04            B mpopaddret $r0 0x4

00006864: f4 30 fc           C  add $sp -0x4
00006867: 8f 40 61 00           mov $r15 0x6140
0000686b: f9 12                 mpush $r1
0000686d: bf ff                 ld b32 $r15 D[$r15]
0000686f: fe 49 01              mov $r9 $sp
00006872: 90 99 08              add b32 $r9 $r9 0x8
00006875: 8a e0 0c 10           mov $r10 0x100ce0
00006879: a0 9f                 st b32 D[$r9] $r15
0000687b: 7e ed 11 00           lcall 0x11ed
0000687f: c4 a1 0f              and $r1 $r10 0xf
00006882: 8a e0 0c 10           mov $r10 0x100ce0
00006886: 7e ed 11 00           lcall 0x11ed
0000688a: b2 a0                 mov b32 $r0 $r10
0000688c: 8a e0 0c 10           mov $r10 0x100ce0
00006890: 7e ed 11 00           lcall 0x11ed
00006894: b2 af                 mov b32 $r15 $r10
00006896: 73 10 00 37           bra b16 $r1 0x0 e 0x68cd
0000689a: c7 09 a4              extr $r9 $r0 0x4:0x9
0000689d: 73 90 00 30           bra b16 $r9 0x0 e 0x68cd
000068a1: f0 94 3f              and $r9 0x3f
000068a4: bd b4                 clear b32 $r11
000068a6: bc 91 a4              shl b32 $r10 $r9 $r1
000068a9: d9 00 00 00 40        mov $r9 0x40000000
000068ae: ff f9 94              and $r9 $r15 $r9
000068b1: f4 0b 20              bra e 0x68d1
000068b4: 95 ac 04              shr b32 $r12 $r10 0x4
000068b7: bd d4                 clear b32 $r13
000068b9: 94 ce 04              shl b32 $r14 $r12 0x4
000068bc: 95 cf 1c              shr b32 $r15 $r12 0x1c
000068bf: bb ec 02              sub b32 $r14 $r12
000068c2: bb fd 03              sbb b32 $r15 $r13
000068c5: b2 fb                 mov b32 $r11 $r15
000068c7: b2 ea                 mov b32 $r10 $r14
000068c9: 3e d1 68 00           lbra 0x68d1
000068cd: bd a4               B clear b32 $r10
000068cf: bd b4                 clear b32 $r11
000068d1: fe 49 01            B mov $r9 $sp
000068d4: 90 99 08              add b32 $r9 $r9 0x8
000068d7: bf 9f                 ld b32 $r15 D[$r9]
000068d9: 89 40 61 00           mov $r9 0x6140
000068dd: bf 99                 ld b32 $r9 D[$r9]
000068df: a6 f9                 cmp b32 $r15 $r9
000068e1: f4 0b 07              bra e 0x68e8
000068e4: 7e 1b 81 00           lcall 0x811b
000068e8: fb 15 04            B mpopaddret $r1 0x4

000068eb: f4 30 f4           C  add $sp -0xc
000068ee: 8f 40 61 00           mov $r15 0x6140
000068f2: f9 72                 mpush $r7
000068f4: bf ff                 ld b32 $r15 D[$r15]
000068f6: bd 94                 clear b32 $r9
000068f8: fe 42 01              mov $r2 $sp
000068fb: 90 22 20              add b32 $r2 $r2 0x20
000068fe: b5 29 01              st b32 D[$r2+0x4] $r9
00006901: a0 29                 st b32 D[$r2] $r9
00006903: fe 49 01              mov $r9 $sp
00006906: 90 99 28              add b32 $r9 $r9 0x28
00006909: b2 a6                 mov b32 $r6 $r10
0000690b: b2 b4                 mov b32 $r4 $r11
0000690d: b2 c7                 mov b32 $r7 $r12
0000690f: b2 d5                 mov b32 $r5 $r13
00006911: a0 9f                 st b32 D[$r9] $r15
00006913: b2 2a                 mov b32 $r10 $r2
00006915: 7e 55 74 00           lcall 0x7455
00006919: b2 a3                 mov b32 $r3 $r10
0000691b: b3 ad 00 ad 00        bra b32 $r10 0x0 ne 0x69c8
00006920: bf 29                 ld b32 $r9 D[$r2]
00006922: 98 2f 01              ld b32 $r15 D[$r2+0x4]
00006925: fd 9f 05              or $r9 $r15
00006928: f4 1b 09              bra ne 0x6931
0000692b: 03 73                 mov $r3 0x73
0000692d: 3e c8 69 00           lbra 0x69c8
00006931: 7e 64 68 00         B lcall 0x6864
00006935: bf 2e                 ld b32 $r14 D[$r2]
00006937: 98 2f 01              ld b32 $r15 D[$r2+0x4]
0000693a: b2 a0                 mov b32 $r0 $r10
0000693c: b2 b1                 mov b32 $r1 $r11
0000693e: a6 1f                 cmp b32 $r1 $r15
00006940: f4 0c 0c              bra a 0x694c
00006943: f5 1b 85 00           bra ne 0x69c8
00006947: a6 ae                 cmp b32 $r10 $r14
00006949: f4 0d 7f              bra be 0x69c8
0000694c: bc 0e e2            B sub b32 $r14 $r0 $r14
0000694f: bc 1f f3              sbb b32 $r15 $r1 $r15
00006952: 95 e9 0c              shr b32 $r9 $r14 0xc
00006955: 94 fb 14              shl b32 $r11 $r15 0x14
00006958: 94 ea 14              shl b32 $r10 $r14 0x14
0000695b: ff 9b b5              or $r11 $r9 $r11
0000695e: 92 ae 01              sub b32 $r14 $r10 0x1
00006961: 93 bf 00              sbb b32 $r15 $r11 0x0
00006964: a6 4f                 cmp b32 $r4 $r15
00006966: f4 0c 11              bra a 0x6977
00006969: f4 1b 08              bra ne 0x6971
0000696c: a6 6e                 cmp b32 $r6 $r14
0000696e: f4 0c 09              bra a 0x6977
00006971: 03 54               B mov $r3 0x54
00006973: 3e c8 69 00           lbra 0x69c8
00006977: a6 5f               B cmp b32 $r5 $r15
00006979: f4 0c 11              bra a 0x698a
0000697c: f4 1b 08              bra ne 0x6984
0000697f: a6 7e                 cmp b32 $r7 $r14
00006981: f4 0c 09              bra a 0x698a
00006984: 03 55               B mov $r3 0x55
00006986: 3e c8 69 00           lbra 0x69c8
0000698a: bd e4               B clear b32 $r14
0000698c: 95 09 0c              shr b32 $r9 $r0 0xc
0000698f: bd f4                 clear b32 $r15
00006991: 94 1d 14              shl b32 $r13 $r1 0x14
00006994: 94 0c 14              shl b32 $r12 $r0 0x14
00006997: ff 9d d5              or $r13 $r9 $r13
0000699a: bb ea 02              sub b32 $r14 $r10
0000699d: bb fb 03              sbb b32 $r15 $r11
000069a0: bc ec e0              add b32 $r14 $r14 $r12
000069a3: bc fd f1              adc b32 $r15 $r15 $r13
000069a6: a6 f4                 cmp b32 $r15 $r4
000069a8: f4 0c 11              bra a 0x69b9
000069ab: f4 1b 08              bra ne 0x69b3
000069ae: a6 e6                 cmp b32 $r14 $r6
000069b0: f4 0c 09              bra a 0x69b9
000069b3: 03 56               B mov $r3 0x56
000069b5: 3e c8 69 00           lbra 0x69c8
000069b9: a6 f5               B cmp b32 $r15 $r5
000069bb: f4 0c 0d              bra a 0x69c8
000069be: f4 1b 08              bra ne 0x69c6
000069c1: a6 e7                 cmp b32 $r14 $r7
000069c3: f4 0c 05              bra a 0x69c8
000069c6: 03 57               B mov $r3 0x57
000069c8: fe 49 01            B mov $r9 $sp
000069cb: 90 99 28              add b32 $r9 $r9 0x28
000069ce: bf 9f                 ld b32 $r15 D[$r9]
000069d0: 89 40 61 00           mov $r9 0x6140
000069d4: bf 99                 ld b32 $r9 D[$r9]
000069d6: b2 3a                 mov b32 $r10 $r3
000069d8: a6 f9                 cmp b32 $r15 $r9
000069da: f4 0b 07              bra e 0x69e1
000069dd: 7e 1b 81 00           lcall 0x811b
000069e1: fb 75 0c            B mpopaddret $r7 0xc

000069e4: 8f 40 61 00        C  mov $r15 0x6140
000069e8: bf ff                 ld b32 $r15 D[$r15]
000069ea: f4 30 fc              add $sp -0x4
000069ed: fe 49 01              mov $r9 $sp
000069f0: a0 9f                 st b32 D[$r9] $r15
000069f2: b3 a0 00 29           bra b32 $r10 0x0 e 0x6a1b
000069f6: b3 b0 00 25           bra b32 $r11 0x0 e 0x6a1b
000069fa: b3 c0 00 21           bra b32 $r12 0x0 e 0x6a1b
000069fe: b3 d0 00 1d           bra b32 $r13 0x0 e 0x6a1b
00006a02: 09 5e                 mov $r9 0x5e
00006a04: a0 a9                 st b32 D[$r10] $r9
00006a06: 49 f0 05              mov $r9 0x5f0
00006a09: 60 b9                 st b16 D[$r11] $r9
00006a0b: 49 a0 05              mov $r9 0x5a0
00006a0e: 60 c9                 st b16 D[$r12] $r9
00006a10: bd a4                 clear b32 $r10
00006a12: 49 63 06              mov $r9 0x663
00006a15: 60 d9                 st b16 D[$r13] $r9
00006a17: 3e 1d 6a 00           lbra 0x6a1d
00006a1b: 0a 1c               B mov $r10 0x1c
00006a1d: fe 49 01            B mov $r9 $sp
00006a20: bf 9f                 ld b32 $r15 D[$r9]
00006a22: 89 40 61 00           mov $r9 0x6140
00006a26: bf 99                 ld b32 $r9 D[$r9]
00006a28: a6 f9                 cmp b32 $r15 $r9
00006a2a: f4 0b 07              bra e 0x6a31
00006a2d: 7e 1b 81 00           lcall 0x811b
00006a31: f4 30 04            B add $sp 0x4
00006a34: f8 00                 ret

00006a36: f4 30 fc           C  add $sp -0x4
00006a39: f9 52                 mpush $r5
00006a3b: 85 40 61 00           mov $r5 0x6140
00006a3f: bf 59                 ld b32 $r9 D[$r5]
00006a41: fe 44 01              mov $r4 $sp
00006a44: 8a 14 04 02           mov $r10 0x20414
00006a48: 90 44 18              add b32 $r4 $r4 0x18
00006a4b: a0 49                 st b32 D[$r4] $r9
00006a4d: 7e ed 11 00           lcall 0x11ed
00006a51: b2 a0                 mov b32 $r0 $r10
00006a53: 8a 58 66 13           mov $r10 0x136658
00006a57: 7e ed 11 00           lcall 0x11ed
00006a5b: b2 a1                 mov b32 $r1 $r10
00006a5d: 8a 58 6e 13           mov $r10 0x136e58
00006a61: 7e ed 11 00           lcall 0x11ed
00006a65: b2 a2                 mov b32 $r2 $r10
00006a67: 8a 58 64 13           mov $r10 0x136458
00006a6b: 7e ed 11 00           lcall 0x11ed
00006a6f: e7 19 04 01           extr $r9 $r1 0x4:0xc
00006a73: b6 94 0d              shl b32 $r9 0xd
00006a76: b2 a3                 mov b32 $r3 $r10
00006a78: e7 2b 04 01           extr $r11 $r2 0x4:0xc
00006a7c: 8a 4c 82 11           mov $r10 0x11824c
00006a80: f1 04 ff 0f           and $r0 0xfff
00006a84: b6 b4 16              shl b32 $r11 0x16
00006a87: bc 00 00              add b32 $r0 $r0 $r0
00006a8a: f0 05 01              or $r0 0x1
00006a8d: fd 09 05              or $r0 $r9
00006a90: ff 0b b5              or $r11 $r0 $r11
00006a93: 7e 01 11 00           lcall 0x1101
00006a97: c7 3b 22              extr $r11 $r3 0x2:0x3
00006a9a: c7 11 22              extr $r1 $r1 0x2:0x3
00006a9d: c7 22 22              extr $r2 $r2 0x2:0x3
00006aa0: b6 14 09              shl b32 $r1 0x9
00006aa3: b6 24 0b              shl b32 $r2 0xb
00006aa6: b6 b4 0d              shl b32 $r11 0xd
00006aa9: e7 33 04 01           extr $r3 $r3 0x4:0xc
00006aad: 8a 50 82 11           mov $r10 0x118250
00006ab1: fd 13 05              or $r1 $r3
00006ab4: fd 12 05              or $r1 $r2
00006ab7: ff 1b b5              or $r11 $r1 $r11
00006aba: 7e 01 11 00           lcall 0x1101
00006abe: bf 4f                 ld b32 $r15 D[$r4]
00006ac0: bf 59                 ld b32 $r9 D[$r5]
00006ac2: a6 f9                 cmp b32 $r15 $r9
00006ac4: f4 0b 07              bra e 0x6acb
00006ac7: 7e 1b 81 00           lcall 0x811b
00006acb: fb 55 04            B mpopaddret $r5 0x4

00006ace: f4 30 f0           C  add $sp -0x10
00006ad1: 89 40 61 00           mov $r9 0x6140
00006ad5: f9 42                 mpush $r4
00006ad7: bf 99                 ld b32 $r9 D[$r9]
00006ad9: fe 4f 01              mov $r15 $sp
00006adc: 90 ff 20              add b32 $r15 $r15 0x20
00006adf: 8a 4c 82 11           mov $r10 0x11824c
00006ae3: a0 f9                 st b32 D[$r15] $r9
00006ae5: 7e ed 11 00           lcall 0x11ed
00006ae9: b2 a3                 mov b32 $r3 $r10
00006aeb: c4 a9 01              and $r9 $r10 0x1
00006aee: 33 99 00 df 01        bra b8 $r9 0x0 e 0x6ccd
00006af3: 8a 50 82 11           mov $r10 0x118250
00006af7: 7e ed 11 00           lcall 0x11ed
00006afb: 01 f3                 mov $r1 -0xd
00006afd: b2 a0                 mov b32 $r0 $r10
00006aff: 8a 58 66 13           mov $r10 0x136658
00006b03: 7e ed 11 00           lcall 0x11ed
00006b07: ff a1 94              and $r9 $r10 $r1
00006b0a: c7 0b 29              extr $r11 $r0 0x9:0xa
00006b0d: b6 b4 02              shl b32 $r11 0x2
00006b10: fd b9 05              or $r11 $r9
00006b13: e7 39 0d 01           extr $r9 $r3 0xd:0x15
00006b17: b6 94 04              shl b32 $r9 0x4
00006b1a: 42 0f e0              mov $r2 -0x1ff1
00006b1d: 8a 58 66 13           mov $r10 0x136658
00006b21: fd b2 04              and $r11 $r2
00006b24: fd b9 05              or $r11 $r9
00006b27: 7e 01 11 00           lcall 0x1101
00006b2b: 8a 58 6e 13           mov $r10 0x136e58
00006b2f: 7e ed 11 00           lcall 0x11ed
00006b33: e7 39 16 01           extr $r9 $r3 0x16:0x1e
00006b37: ff a1 f4              and $r15 $r10 $r1
00006b3a: b6 94 04              shl b32 $r9 0x4
00006b3d: 8a 58 6e 13           mov $r10 0x136e58
00006b41: c7 0b 2b              extr $r11 $r0 0xb:0xc
00006b44: b6 b4 02              shl b32 $r11 0x2
00006b47: fd bf 05              or $r11 $r15
00006b4a: fd b2 04              and $r11 $r2
00006b4d: fd b9 05              or $r11 $r9
00006b50: 7e 01 11 00           lcall 0x1101
00006b54: 8a 58 64 13           mov $r10 0x136458
00006b58: 7e ed 11 00           lcall 0x11ed
00006b5c: ff a1 94              and $r9 $r10 $r1
00006b5f: e4 0b ff 01           and $r11 $r0 0x1ff
00006b63: 8a 58 64 13           mov $r10 0x136458
00006b67: b6 b4 04              shl b32 $r11 0x4
00006b6a: c7 00 2d              extr $r0 $r0 0xd:0xe
00006b6d: b6 04 02              shl b32 $r0 0x2
00006b70: fd 09 05              or $r0 $r9
00006b73: fd 02 04              and $r0 $r2
00006b76: ff 0b b5              or $r11 $r0 $r11
00006b79: 7e 01 11 00           lcall 0x1101
00006b7d: bd 94                 clear b32 $r9
00006b7f: fe 40 01              mov $r0 $sp
00006b82: 8a 00 66 13           mov $r10 0x136600
00006b86: 90 00 1c              add b32 $r0 $r0 0x1c
00006b89: a0 09                 st b32 D[$r0] $r9
00006b8b: 7e ed 11 00           lcall 0x11ed
00006b8f: e7 34 61 01           extr $r4 $r3 0x1:0xc
00006b93: b2 a1                 mov b32 $r1 $r10
00006b95: 83 00 00 0a           mov $r3 0xa0000
00006b99: fe 4a 01              mov $r10 $sp
00006b9c: 90 aa 14              add b32 $r10 $r10 0x14
00006b9f: b2 a2                 mov b32 $r2 $r10
00006ba1: 7e c0 0f 00           lcall 0xfc0
00006ba5: 3e d3 6b 00           lbra 0x6bd3
00006ba9: bf 2b               B ld b32 $r11 D[$r2]
00006bab: 98 2c 01              ld b32 $r12 D[$r2+0x4]
00006bae: 8a a0 86 01           mov $r10 0x186a0
00006bb2: b2 0d                 mov b32 $r13 $r0
00006bb4: 7e 7a 0f 00           lcall 0xf7a
00006bb8: b3 a4 04 11           bra b32 $r10 0x4 ne 0x6bc9
00006bbc: 4a a6 00              mov $r10 0xa6
00006bbf: 7e 87 1d 00           lcall 0x1d87
00006bc3: f8 02                 exit
00006bc5: 3e d9 6b 00           lbra 0x6bd9
00006bc9: 8a 00 66 13         B mov $r10 0x136600
00006bcd: 7e ed 11 00           lcall 0x11ed
00006bd1: b2 a1                 mov b32 $r1 $r10
00006bd3: ff 13 94            B and $r9 $r1 $r3
00006bd6: f4 0b d3              bra e 0x6ba9
00006bd9: bd 94               B clear b32 $r9
00006bdb: fe 40 01              mov $r0 $sp
00006bde: 8a 00 6e 13           mov $r10 0x136e00
00006be2: 90 00 1c              add b32 $r0 $r0 0x1c
00006be5: a0 09                 st b32 D[$r0] $r9
00006be7: 7e ed 11 00           lcall 0x11ed
00006beb: 83 00 00 0a           mov $r3 0xa0000
00006bef: b2 a1                 mov b32 $r1 $r10
00006bf1: fe 4a 01              mov $r10 $sp
00006bf4: 90 aa 14              add b32 $r10 $r10 0x14
00006bf7: b2 a2                 mov b32 $r2 $r10
00006bf9: 7e c0 0f 00           lcall 0xfc0
00006bfd: 3e 2b 6c 00           lbra 0x6c2b
00006c01: bf 2b               B ld b32 $r11 D[$r2]
00006c03: 98 2c 01              ld b32 $r12 D[$r2+0x4]
00006c06: 8a a0 86 01           mov $r10 0x186a0
00006c0a: b2 0d                 mov b32 $r13 $r0
00006c0c: 7e 7a 0f 00           lcall 0xf7a
00006c10: b3 a4 04 11           bra b32 $r10 0x4 ne 0x6c21
00006c14: 4a a6 00              mov $r10 0xa6
00006c17: 7e 87 1d 00           lcall 0x1d87
00006c1b: f8 02                 exit
00006c1d: 3e 31 6c 00           lbra 0x6c31
00006c21: 8a 00 6e 13         B mov $r10 0x136e00
00006c25: 7e ed 11 00           lcall 0x11ed
00006c29: b2 a1                 mov b32 $r1 $r10
00006c2b: ff 13 94            B and $r9 $r1 $r3
00006c2e: f4 0b d3              bra e 0x6c01
00006c31: bd 94               B clear b32 $r9
00006c33: fe 40 01              mov $r0 $sp
00006c36: 8a 00 64 13           mov $r10 0x136400
00006c3a: 90 00 1c              add b32 $r0 $r0 0x1c
00006c3d: a0 09                 st b32 D[$r0] $r9
00006c3f: 7e ed 11 00           lcall 0x11ed
00006c43: 83 00 00 0a           mov $r3 0xa0000
00006c47: b2 a1                 mov b32 $r1 $r10
00006c49: fe 4a 01              mov $r10 $sp
00006c4c: 90 aa 14              add b32 $r10 $r10 0x14
00006c4f: b2 a2                 mov b32 $r2 $r10
00006c51: 7e c0 0f 00           lcall 0xfc0
00006c55: 3e 83 6c 00           lbra 0x6c83
00006c59: bf 2b               B ld b32 $r11 D[$r2]
00006c5b: 98 2c 01              ld b32 $r12 D[$r2+0x4]
00006c5e: 8a a0 86 01           mov $r10 0x186a0
00006c62: b2 0d                 mov b32 $r13 $r0
00006c64: 7e 7a 0f 00           lcall 0xf7a
00006c68: b3 a4 04 11           bra b32 $r10 0x4 ne 0x6c79
00006c6c: 4a a6 00              mov $r10 0xa6
00006c6f: 7e 87 1d 00           lcall 0x1d87
00006c73: f8 02                 exit
00006c75: 3e 89 6c 00           lbra 0x6c89
00006c79: 8a 00 64 13         B mov $r10 0x136400
00006c7d: 7e ed 11 00           lcall 0x11ed
00006c81: b2 a1                 mov b32 $r1 $r10
00006c83: ff 13 94            B and $r9 $r1 $r3
00006c86: f4 0b d3              bra e 0x6c59
00006c89: 8a 14 04 02         B mov $r10 0x20414
00006c8d: b2 4b                 mov b32 $r11 $r4
00006c8f: 7e 01 11 00           lcall 0x1101
00006c93: 8a 3c 03 02           mov $r10 0x2033c
00006c97: 0b 01                 mov $r11 0x1
00006c99: 7e 01 11 00           lcall 0x1101
00006c9d: 7e 59 70 00           lcall 0x7059
00006ca1: 33 a0 00 18           bra b8 $r10 0x0 e 0x6cb9
00006ca5: b2 4b                 mov b32 $r11 $r4
00006ca7: 8a 18 04 02           mov $r10 0x20418
00006cab: 7e 01 11 00           lcall 0x1101
00006caf: 8a 3c 03 02           mov $r10 0x2033c
00006cb3: 0b 02                 mov $r11 0x2
00006cb5: 7e 01 11 00           lcall 0x1101
00006cb9: 8a 4c 82 11         B mov $r10 0x11824c
00006cbd: bd b4                 clear b32 $r11
00006cbf: 7e 01 11 00           lcall 0x1101
00006cc3: 8a 50 82 11           mov $r10 0x118250
00006cc7: bd b4                 clear b32 $r11
00006cc9: 7e 01 11 00           lcall 0x1101
00006ccd: fe 49 01            B mov $r9 $sp
00006cd0: 90 99 20              add b32 $r9 $r9 0x20
00006cd3: bf 9f                 ld b32 $r15 D[$r9]
00006cd5: 89 40 61 00           mov $r9 0x6140
00006cd9: bf 99                 ld b32 $r9 D[$r9]
00006cdb: a6 f9                 cmp b32 $r15 $r9
00006cdd: f4 0b 07              bra e 0x6ce4
00006ce0: 7e 1b 81 00           lcall 0x811b
00006ce4: fb 45 10            B mpopaddret $r4 0x10

00006ce7: f4 30 e4           C  add $sp -0x1c
00006cea: 8f 40 61 00           mov $r15 0x6140
00006cee: f9 22                 mpush $r2
00006cf0: bf ff                 ld b32 $r15 D[$r15]
00006cf2: fe 49 01              mov $r9 $sp
00006cf5: 90 99 24              add b32 $r9 $r9 0x24
00006cf8: fe 4a 01              mov $r10 $sp
00006cfb: a0 9f                 st b32 D[$r9] $r15
00006cfd: bd f4                 clear b32 $r15
00006cff: 92 99 10              sub b32 $r9 $r9 0x10
00006d02: fe 4b 01              mov $r11 $sp
00006d05: fe 4c 01              mov $r12 $sp
00006d08: fe 4d 01              mov $r13 $sp
00006d0b: a0 9f                 st b32 D[$r9] $r15
00006d0d: 90 aa 18              add b32 $r10 $r10 0x18
00006d10: 90 bb 22              add b32 $r11 $r11 0x22
00006d13: 90 cc 20              add b32 $r12 $r12 0x20
00006d16: 90 dd 1e              add b32 $r13 $r13 0x1e
00006d19: 7e e4 69 00           lcall 0x69e4
00006d1d: b3 a0 00 0d           bra b32 $r10 0x0 e 0x6d2a
00006d21: 4a a7 00              mov $r10 0xa7
00006d24: 7e 87 1d 00           lcall 0x1d87
00006d28: f8 02                 exit
00006d2a: fe 40 01            B mov $r0 $sp
00006d2d: 90 00 18              add b32 $r0 $r0 0x18
00006d30: bf 0b                 ld b32 $r11 D[$r0]
00006d32: 8a 14 04 02           mov $r10 0x20414
00006d36: 7e 01 11 00           lcall 0x1101
00006d3a: 8a 3c 03 02           mov $r10 0x2033c
00006d3e: 0b 01                 mov $r11 0x1
00006d40: 7e 01 11 00           lcall 0x1101
00006d44: 7e 59 70 00           lcall 0x7059
00006d48: 33 a0 00 18           bra b8 $r10 0x0 e 0x6d60
00006d4c: bf 0b                 ld b32 $r11 D[$r0]
00006d4e: 8a 18 04 02           mov $r10 0x20418
00006d52: 7e 01 11 00           lcall 0x1101
00006d56: 8a 3c 03 02           mov $r10 0x2033c
00006d5a: 0b 02                 mov $r11 0x2
00006d5c: 7e 01 11 00           lcall 0x1101
00006d60: fe 4a 01            B mov $r10 $sp
00006d63: fe 41 01              mov $r1 $sp
00006d66: 90 aa 0c              add b32 $r10 $r10 0xc
00006d69: 90 11 14              add b32 $r1 $r1 0x14
00006d6c: b2 a0                 mov b32 $r0 $r10
00006d6e: 7e c0 0f 00           lcall 0xfc0
00006d72: bf 0b               B ld b32 $r11 D[$r0]
00006d74: 98 0c 01              ld b32 $r12 D[$r0+0x4]
00006d77: 8a 48 e8 01           mov $r10 0x1e848
00006d7b: b2 1d                 mov b32 $r13 $r1
00006d7d: 7e 7a 0f 00           lcall 0xf7a
00006d81: b3 a4 04 f1           bra b32 $r10 0x4 ne 0x6d72
00006d85: 8a 78 71 13           mov $r10 0x137178
00006d89: 7e ed 11 00           lcall 0x11ed
00006d8d: b2 a1                 mov b32 $r1 $r10
00006d8f: 8a 04 66 13           mov $r10 0x136604
00006d93: 7e ed 11 00           lcall 0x11ed
00006d97: fe 49 01              mov $r9 $sp
00006d9a: 90 99 22              add b32 $r9 $r9 0x22
00006d9d: 7f 9f                 ld b16 $r15 D[$r9]
00006d9f: f0 14 03              and $r1 0x3
00006da2: c4 a9 1f              and $r9 $r10 0x1f
00006da5: 90 11 01              add b32 $r1 $r1 0x1
00006da8: 42 2a 03              mov $r2 0x32a
00006dab: ff 21 2c              div $r2 $r2 $r1
00006dae: ff 29 9c              div $r9 $r2 $r9
00006db1: c7 a0 b0              extr $r0 $r10 0x10:0x15
00006db4: 8a 58 66 13           mov $r10 0x136658
00006db8: fd 0f 00              mulu $r0 $r15
00006dbb: ff 09 0c              div $r0 $r0 $r9
00006dbe: 7e ed 11 00           lcall 0x11ed
00006dc2: 41 0f e0              mov $r1 -0x1ff1
00006dc5: c5 ab 0c              or $r11 $r10 0xc
00006dc8: f1 04 ff 01           and $r0 0x1ff
00006dcc: 8a 58 66 13           mov $r10 0x136658
00006dd0: b6 04 04              shl b32 $r0 0x4
00006dd3: fd b1 04              and $r11 $r1
00006dd6: ff 0b b5              or $r11 $r0 $r11
00006dd9: 7e 01 11 00           lcall 0x1101
00006ddd: 8a 04 6e 13           mov $r10 0x136e04
00006de1: 7e ed 11 00           lcall 0x11ed
00006de5: fe 49 01              mov $r9 $sp
00006de8: 90 99 20              add b32 $r9 $r9 0x20
00006deb: 7f 9f                 ld b16 $r15 D[$r9]
00006ded: c4 a9 1f              and $r9 $r10 0x1f
00006df0: ff 29 9c              div $r9 $r2 $r9
00006df3: c7 a0 b0              extr $r0 $r10 0x10:0x15
00006df6: 8a 58 6e 13           mov $r10 0x136e58
00006dfa: fd 0f 00              mulu $r0 $r15
00006dfd: ff 09 0c              div $r0 $r0 $r9
00006e00: 7e ed 11 00           lcall 0x11ed
00006e04: f1 04 ff 01           and $r0 0x1ff
00006e08: c5 ab 0c              or $r11 $r10 0xc
00006e0b: b6 04 04              shl b32 $r0 0x4
00006e0e: 8a 58 6e 13           mov $r10 0x136e58
00006e12: fd b1 04              and $r11 $r1
00006e15: ff 0b b5              or $r11 $r0 $r11
00006e18: 7e 01 11 00           lcall 0x1101
00006e1c: 8a 04 64 13           mov $r10 0x136404
00006e20: 7e ed 11 00           lcall 0x11ed
00006e24: fe 49 01              mov $r9 $sp
00006e27: 90 99 1e              add b32 $r9 $r9 0x1e
00006e2a: 7f 9f                 ld b16 $r15 D[$r9]
00006e2c: c4 a9 1f              and $r9 $r10 0x1f
00006e2f: c7 a0 b0              extr $r0 $r10 0x10:0x15
00006e32: ff 29 2c              div $r2 $r2 $r9
00006e35: fd 0f 00              mulu $r0 $r15
00006e38: 8a 58 64 13           mov $r10 0x136458
00006e3c: 7e ed 11 00           lcall 0x11ed
00006e40: ff 02 0c              div $r0 $r0 $r2
00006e43: c5 ab 0c              or $r11 $r10 0xc
00006e46: f1 04 ff 01           and $r0 0x1ff
00006e4a: fd b1 04              and $r11 $r1
00006e4d: b6 04 04              shl b32 $r0 0x4
00006e50: 8a 58 64 13           mov $r10 0x136458
00006e54: ff 0b b5              or $r11 $r0 $r11
00006e57: 7e 01 11 00           lcall 0x1101
00006e5b: fe 49 01              mov $r9 $sp
00006e5e: 90 99 24              add b32 $r9 $r9 0x24
00006e61: bf 9f                 ld b32 $r15 D[$r9]
00006e63: 89 40 61 00           mov $r9 0x6140
00006e67: bf 99                 ld b32 $r9 D[$r9]
00006e69: a6 f9                 cmp b32 $r15 $r9
00006e6b: f4 0b 07              bra e 0x6e72
00006e6e: 7e 1b 81 00           lcall 0x811b
00006e72: fb 25 1c            B mpopaddret $r2 0x1c

00006e75: 89 40 61 00        C  mov $r9 0x6140
00006e79: bf 99                 ld b32 $r9 D[$r9]
00006e7b: f4 30 fc              add $sp -0x4
00006e7e: fe 4f 01              mov $r15 $sp
00006e81: 8a 68 16 11           mov $r10 0x111668
00006e85: a0 f9                 st b32 D[$r15] $r9
00006e87: 7e ed 11 00           lcall 0x11ed
00006e8b: f0 a4 10              and $r10 0x10
00006e8e: f4 0b 2c              bra e 0x6eba
00006e91: 3e a4 6e 00           lbra 0x6ea4
00006e95: 8a ec 11 11         B mov $r10 0x1111ec
00006e99: 7e ed 11 00           lcall 0x11ed
00006e9d: f0 a4 03              and $r10 0x3
00006ea0: b3 a4 01 f5           bra b32 $r10 0x1 ne 0x6e95
00006ea4: fe 49 01            B mov $r9 $sp
00006ea7: bf 9f                 ld b32 $r15 D[$r9]
00006ea9: 89 40 61 00           mov $r9 0x6140
00006ead: bf 99                 ld b32 $r9 D[$r9]
00006eaf: bd a4                 clear b32 $r10
00006eb1: a6 f9                 cmp b32 $r15 $r9
00006eb3: f4 0b 17              bra e 0x6eca
00006eb6: 3e c6 6e 00           lbra 0x6ec6
00006eba: 8a ec 11 11         B mov $r10 0x1111ec
00006ebe: 7e ed 11 00           lcall 0x11ed
00006ec2: 3e 95 6e 00           lbra 0x6e95
00006ec6: 7e 1b 81 00         B lcall 0x811b
00006eca: f4 30 04            B add $sp 0x4
00006ecd: f8 00                 ret

00006ecf: f4 30 f0           C  add $sp -0x10
00006ed2: 8f 40 61 00           mov $r15 0x6140
00006ed6: f9 12                 mpush $r1
00006ed8: bf ff                 ld b32 $r15 D[$r15]
00006eda: fe 49 01              mov $r9 $sp
00006edd: 90 99 14              add b32 $r9 $r9 0x14
00006ee0: fe 40 01              mov $r0 $sp
00006ee3: a0 9f                 st b32 D[$r9] $r15
00006ee5: 90 00 08              add b32 $r0 $r0 0x8
00006ee8: b2 0a                 mov b32 $r10 $r0
00006eea: 7e c0 0f 00           lcall 0xfc0
00006eee: fe 41 01              mov $r1 $sp
00006ef1: 8a f4 00 11           mov $r10 0x1100f4
00006ef5: 90 11 10              add b32 $r1 $r1 0x10
00006ef8: 3e 14 6f 00           lbra 0x6f14
00006efc: bf 0b               B ld b32 $r11 D[$r0]
00006efe: 98 0c 01              ld b32 $r12 D[$r0+0x4]
00006f01: da 00 e1 f5 05        mov $r10 0x5f5e100
00006f06: b2 1d                 mov b32 $r13 $r1
00006f08: 7e 7a 0f 00           lcall 0xf7a
00006f0c: b3 a4 00 15           bra b32 $r10 0x0 ne 0x6f21
00006f10: 8a f4 00 11           mov $r10 0x1100f4
00006f14: 7e ed 11 00         B lcall 0x11ed
00006f18: e4 a9 00 10           and $r9 $r10 0x1000
00006f1c: f4 1b e0              bra ne 0x6efc
00006f1f: bd a4                 clear b32 $r10
00006f21: fe 49 01            B mov $r9 $sp
00006f24: 90 99 14              add b32 $r9 $r9 0x14
00006f27: bf 9f                 ld b32 $r15 D[$r9]
00006f29: 89 40 61 00           mov $r9 0x6140
00006f2d: bf 99                 ld b32 $r9 D[$r9]
00006f2f: a6 f9                 cmp b32 $r15 $r9
00006f31: f4 0b 07              bra e 0x6f38
00006f34: 7e 1b 81 00           lcall 0x811b
00006f38: fb 15 10            B mpopaddret $r1 0x10

00006f3b: 89 40 61 00        C  mov $r9 0x6140
00006f3f: bf 99                 ld b32 $r9 D[$r9]
00006f41: f4 30 fc              add $sp -0x4
00006f44: fe 4f 01              mov $r15 $sp
00006f47: 4b 10 01              mov $r11 0x110
00006f4a: a0 f9                 st b32 D[$r15] $r9
00006f4c: 33 a4 00 06           bra b8 $r10 0x0 ne 0x6f52
00006f50: bd b4                 clear b32 $r11
00006f52: 8a 68 16 11         B mov $r10 0x111668
00006f56: 7e 01 11 00           lcall 0x1101
00006f5a: fe 49 01              mov $r9 $sp
00006f5d: bf 9f                 ld b32 $r15 D[$r9]
00006f5f: 89 40 61 00           mov $r9 0x6140
00006f63: bf 99                 ld b32 $r9 D[$r9]
00006f65: bd a4                 clear b32 $r10
00006f67: a6 f9                 cmp b32 $r15 $r9
00006f69: f4 0b 07              bra e 0x6f70
00006f6c: 7e 1b 81 00           lcall 0x811b
00006f70: f4 30 04            B add $sp 0x4
00006f73: f8 00                 ret

00006f75: f4 30 f0           C  add $sp -0x10
00006f78: 89 40 61 00           mov $r9 0x6140
00006f7c: f9 12                 mpush $r1
00006f7e: bf 99                 ld b32 $r9 D[$r9]
00006f80: fe 4f 01              mov $r15 $sp
00006f83: 90 ff 14              add b32 $r15 $r15 0x14
00006f86: 8a 68 16 11           mov $r10 0x111668
00006f8a: a0 f9                 st b32 D[$r15] $r9
00006f8c: 7e ed 11 00           lcall 0x11ed
00006f90: f0 a4 01              and $r10 0x1
00006f93: f4 1b 0d              bra ne 0x6fa0
00006f96: 8a 68 16 11           mov $r10 0x111668
00006f9a: bd b4                 clear b32 $r11
00006f9c: 7e 01 11 00           lcall 0x1101
00006fa0: 8a 68 16 11         B mov $r10 0x111668
00006fa4: 7e ed 11 00           lcall 0x11ed
00006fa8: f0 a4 10              and $r10 0x10
00006fab: f5 0b 9b 00           bra e 0x7046
00006faf: 8a 5c 16 11           mov $r10 0x11165c
00006fb3: 7e ed 11 00           lcall 0x11ed
00006fb7: f0 a4 03              and $r10 0x3
00006fba: f4 1b 57              bra ne 0x7011
00006fbd: 3e e4 6f 00           lbra 0x6fe4
00006fc1: 8a ec 11 11         B mov $r10 0x1111ec
00006fc5: 7e ed 11 00           lcall 0x11ed
00006fc9: b2 a0                 mov b32 $r0 $r10
00006fcb: 8a 30 05 11           mov $r10 0x110530
00006fcf: f0 04 03              and $r0 0x3
00006fd2: 7e ed 11 00           lcall 0x11ed
00006fd6: b3 04 01 eb           bra b32 $r0 0x1 ne 0x6fc1
00006fda: c4 a9 08              and $r9 $r10 0x8
00006fdd: f4 0b e4              bra e 0x6fc1
00006fe0: 3e 24 70 00           lbra 0x7024
00006fe4: fe 49 01            B mov $r9 $sp
00006fe7: 90 99 10              add b32 $r9 $r9 0x10
00006fea: a0 9a                 st b32 D[$r9] $r10
00006fec: b2 91                 mov b32 $r1 $r9
00006fee: fe 4a 01              mov $r10 $sp
00006ff1: 90 aa 08              add b32 $r10 $r10 0x8
00006ff4: b2 a0                 mov b32 $r0 $r10
00006ff6: 7e c0 0f 00           lcall 0xfc0
00006ffa: bf 0b               B ld b32 $r11 D[$r0]
00006ffc: 98 0c 01              ld b32 $r12 D[$r0+0x4]
00006fff: 8a f0 49 02           mov $r10 0x249f0
00007003: b2 1d                 mov b32 $r13 $r1
00007005: 7e 7a 0f 00           lcall 0xf7a
00007009: b3 a4 04 f1           bra b32 $r10 0x4 ne 0x6ffa
0000700d: 3e 24 70 00           lbra 0x7024
00007011: b3 a0 02 19         B bra b32 $r10 0x2 e 0x702a
00007015: b3 a0 03 0f           bra b32 $r10 0x3 e 0x7024
00007019: 0e 01                 mov $r14 0x1
0000701b: a6 ae                 cmp b32 $r10 $r14
0000701d: f4 1b 10              bra ne 0x702d
00007020: 3e 2a 70 00           lbra 0x702a
00007024: bd e4               B clear b32 $r14
00007026: 3e 2d 70 00           lbra 0x702d
0000702a: 4e 92 00            B mov $r14 0x92
0000702d: fe 49 01            B mov $r9 $sp
00007030: 90 99 14              add b32 $r9 $r9 0x14
00007033: bf 9f                 ld b32 $r15 D[$r9]
00007035: 89 40 61 00           mov $r9 0x6140
00007039: bf 99                 ld b32 $r9 D[$r9]
0000703b: b2 ea                 mov b32 $r10 $r14
0000703d: a6 f9                 cmp b32 $r15 $r9
0000703f: f4 0b 17              bra e 0x7056
00007042: 3e 52 70 00           lbra 0x7052
00007046: 8a 30 05 11         B mov $r10 0x110530
0000704a: 7e ed 11 00           lcall 0x11ed
0000704e: 3e c1 6f 00           lbra 0x6fc1
00007052: 7e 1b 81 00         B lcall 0x811b
00007056: fb 15 10            B mpopaddret $r1 0x10

00007059: 8e 40 61 00        C  mov $r14 0x6140
0000705d: bf ef                 ld b32 $r15 D[$r14]
0000705f: f4 30 fc              add $sp -0x4
00007062: fe 49 01              mov $r9 $sp
00007065: 0a 01                 mov $r10 0x1
00007067: a0 9f                 st b32 D[$r9] $r15
00007069: bf 9f                 ld b32 $r15 D[$r9]
0000706b: bf e9                 ld b32 $r9 D[$r14]
0000706d: a6 f9                 cmp b32 $r15 $r9
0000706f: f4 0b 07              bra e 0x7076
00007072: 7e 1b 81 00           lcall 0x811b
00007076: f4 30 04            B add $sp 0x4
00007079: f8 00                 ret

0000707b: f4 30 fc           C  add $sp -0x4
0000707e: 89 40 61 00           mov $r9 0x6140
00007082: f9 02                 mpush $r0
00007084: bf 99                 ld b32 $r9 D[$r9]
00007086: fe 4f 01              mov $r15 $sp
00007089: 90 ff 04              add b32 $r15 $r15 0x4
0000708c: 8a 9c 83 11           mov $r10 0x11839c
00007090: a0 f9                 st b32 D[$r15] $r9
00007092: 7e ed 11 00           lcall 0x11ed
00007096: b2 a0                 mov b32 $r0 $r10
00007098: 8a a0 83 11           mov $r10 0x1183a0
0000709c: f0 04 ff              and $r0 0xff
0000709f: 7e ed 11 00           lcall 0x11ed
000070a3: b3 0e ff 00 13        bra b32 $r0 0xff ne 0x70b6
000070a8: c4 a9 ff              and $r9 $r10 0xff
000070ab: b3 9e ff 00 0b        bra b32 $r9 0xff ne 0x70b6
000070b0: bd a4                 clear b32 $r10
000070b2: 3e b8 70 00           lbra 0x70b8
000070b6: 0a 74               B mov $r10 0x74
000070b8: fe 49 01            B mov $r9 $sp
000070bb: 90 99 04              add b32 $r9 $r9 0x4
000070be: bf 9f                 ld b32 $r15 D[$r9]
000070c0: 89 40 61 00           mov $r9 0x6140
000070c4: bf 99                 ld b32 $r9 D[$r9]
000070c6: a6 f9                 cmp b32 $r15 $r9
000070c8: f4 0b 07              bra e 0x70cf
000070cb: 7e 1b 81 00           lcall 0x811b
000070cf: fb 05 04            B mpopaddret $r0 0x4

000070d2: f4 30 fc           C  add $sp -0x4
000070d5: 8f 40 61 00           mov $r15 0x6140
000070d9: f9 02                 mpush $r0
000070db: bf ff                 ld b32 $r15 D[$r15]
000070dd: fe 49 01              mov $r9 $sp
000070e0: 90 99 04              add b32 $r9 $r9 0x4
000070e3: b2 a0                 mov b32 $r0 $r10
000070e5: a0 9f                 st b32 D[$r9] $r15
000070e7: 0a 1c                 mov $r10 0x1c
000070e9: b3 00 00 31           bra b32 $r0 0x0 e 0x711a
000070ed: 4a 00 0a              mov $r10 0xa00
000070f0: 7e ed 11 00           lcall 0x11ed
000070f4: e7 aa 14 01           extr $r10 $r10 0x14:0x1c
000070f8: b8 aa 72 01 02        sub b32 $r10 $r10 0x172
000070fd: b0 a6 05              cmp b32 $r10 0x5
00007100: f4 0c 14              bra a 0x7114
00007103: 0f 01                 mov $r15 0x1
00007105: bc fa 94              shl b32 $r9 $r15 $r10
00007108: f0 94 37              and $r9 0x37
0000710b: f4 0b 09              bra e 0x7114
0000710e: a0 0f                 st b32 D[$r0] $r15
00007110: 3e 18 71 00           lbra 0x7118
00007114: bd 94               B clear b32 $r9
00007116: a0 09                 st b32 D[$r0] $r9
00007118: bd a4               B clear b32 $r10
0000711a: fe 49 01            B mov $r9 $sp
0000711d: 90 99 04              add b32 $r9 $r9 0x4
00007120: bf 9f                 ld b32 $r15 D[$r9]
00007122: 89 40 61 00           mov $r9 0x6140
00007126: bf 99                 ld b32 $r9 D[$r9]
00007128: a6 f9                 cmp b32 $r15 $r9
0000712a: f4 0b 07              bra e 0x7131
0000712d: 7e 1b 81 00           lcall 0x811b
00007131: fb 05 04            B mpopaddret $r0 0x4

00007134: 89 40 61 00        C  mov $r9 0x6140
00007138: bf 99                 ld b32 $r9 D[$r9]
0000713a: f4 30 fc              add $sp -0x4
0000713d: fe 4f 01              mov $r15 $sp
00007140: 4a 00 0a              mov $r10 0xa00
00007143: a0 f9                 st b32 D[$r15] $r9
00007145: 7e ed 11 00           lcall 0x11ed
00007149: e7 aa 14 01           extr $r10 $r10 0x14:0x1c
0000714d: b8 a9 72 01 02        sub b32 $r9 $r10 0x172
00007152: b0 96 02              cmp b32 $r9 0x2
00007155: f4 0d 27              bra be 0x717c
00007158: b3 aa 76 01 24        bra b32 $r10 0x176 e 0x717c
0000715d: b3 aa 77 01 1f        bra b32 $r10 0x177 e 0x717c
00007162: 8a 10 24 02           mov $r10 0x22410
00007166: 7e ed 11 00           lcall 0x11ed
0000716a: 0e 0f                 mov $r14 0xf
0000716c: f0 a4 07              and $r10 0x7
0000716f: f4 0b 0f              bra e 0x717e
00007172: 7e 59 1d 00           lcall 0x1d59
00007176: 0e 4b                 mov $r14 0x4b
00007178: 33 a0 00 06           bra b8 $r10 0x0 e 0x717e
0000717c: bd e4               B clear b32 $r14
0000717e: fe 49 01            B mov $r9 $sp
00007181: bf 9f                 ld b32 $r15 D[$r9]
00007183: 89 40 61 00           mov $r9 0x6140
00007187: bf 99                 ld b32 $r9 D[$r9]
00007189: b2 ea                 mov b32 $r10 $r14
0000718b: a6 f9                 cmp b32 $r15 $r9
0000718d: f4 0b 07              bra e 0x7194
00007190: 7e 1b 81 00           lcall 0x811b
00007194: f4 30 04            B add $sp 0x4
00007197: f8 00                 ret

00007199: f4 30 fc           C  add $sp -0x4
0000719c: f9 42                 mpush $r4
0000719e: 83 40 61 00           mov $r3 0x6140
000071a2: bf 39                 ld b32 $r9 D[$r3]
000071a4: fe 42 01              mov $r2 $sp
000071a7: 90 22 14              add b32 $r2 $r2 0x14
000071aa: b2 b0                 mov b32 $r0 $r11
000071ac: a0 29                 st b32 D[$r2] $r9
000071ae: 98 bc 24              ld b32 $r12 D[$r11+0x90]
000071b1: 98 bd 25              ld b32 $r13 D[$r11+0x94]
000071b4: 98 be 0c              ld b32 $r14 D[$r11+0x30]
000071b7: 98 bf 0d              ld b32 $r15 D[$r11+0x34]
000071ba: bc ec e0              add b32 $r14 $r14 $r12
000071bd: bc fd f1              adc b32 $r15 $r15 $r13
000071c0: b6 e5 08              shr b32 $r14 0x8
000071c3: 95 f1 08              shr b32 $r1 $r15 0x8
000071c6: 94 fb 18              shl b32 $r11 $r15 0x18
000071c9: b2 a4                 mov b32 $r4 $r10
000071cb: fd be 05              or $r11 $r14
000071ce: 8a 78 16 11           mov $r10 0x111678
000071d2: 7e 01 11 00           lcall 0x1101
000071d6: b2 1b                 mov b32 $r11 $r1
000071d8: 8a 7c 16 11           mov $r10 0x11167c
000071dc: 7e 01 11 00           lcall 0x1101
000071e0: 98 0c 24              ld b32 $r12 D[$r0+0x90]
000071e3: 98 0d 25              ld b32 $r13 D[$r0+0x94]
000071e6: 98 0e 0e              ld b32 $r14 D[$r0+0x38]
000071e9: 98 0f 0f              ld b32 $r15 D[$r0+0x3c]
000071ec: bc ec e0              add b32 $r14 $r14 $r12
000071ef: bc fd f1              adc b32 $r15 $r15 $r13
000071f2: b6 e5 08              shr b32 $r14 0x8
000071f5: 95 f1 08              shr b32 $r1 $r15 0x8
000071f8: 94 fb 18              shl b32 $r11 $r15 0x18
000071fb: 8a 80 16 11           mov $r10 0x111680
000071ff: fd be 05              or $r11 $r14
00007202: 7e 01 11 00           lcall 0x1101
00007206: b2 1b                 mov b32 $r11 $r1
00007208: 8a 84 16 11           mov $r10 0x111684
0000720c: 7e 01 11 00           lcall 0x1101
00007210: 98 0e 24              ld b32 $r14 D[$r0+0x90]
00007213: 98 0f 25              ld b32 $r15 D[$r0+0x94]
00007216: 98 01 11              ld b32 $r1 D[$r0+0x44]
00007219: 98 00 10              ld b32 $r0 D[$r0+0x40]
0000721c: bc 0e 00              add b32 $r0 $r0 $r14
0000721f: bc 1f 11              adc b32 $r1 $r1 $r15
00007222: 94 19 18              shl b32 $r9 $r1 0x18
00007225: 95 1b 08              shr b32 $r11 $r1 0x8
00007228: 8a 74 16 11           mov $r10 0x111674
0000722c: b6 05 08              shr b32 $r0 0x8
0000722f: ff 90 05              or $r0 $r9 $r0
00007232: 7e 01 11 00           lcall 0x1101
00007236: b2 0b                 mov b32 $r11 $r0
00007238: 8a 70 16 11           mov $r10 0x111670
0000723c: 7e 01 11 00           lcall 0x1101
00007240: b2 4b                 mov b32 $r11 $r4
00007242: 8a 94 16 11           mov $r10 0x111694
00007246: 7e 01 11 00           lcall 0x1101
0000724a: 8a 6c 16 11           mov $r10 0x11166c
0000724e: db 00 00 00 80        mov $r11 0x80000000
00007253: 7e 01 11 00           lcall 0x1101
00007257: bf 2f                 ld b32 $r15 D[$r2]
00007259: bf 39                 ld b32 $r9 D[$r3]
0000725b: bd a4                 clear b32 $r10
0000725d: a6 f9                 cmp b32 $r15 $r9
0000725f: f4 0b 07              bra e 0x7266
00007262: 7e 1b 81 00           lcall 0x811b
00007266: fb 45 04            B mpopaddret $r4 0x4

00007269: f4 30 fc           C  add $sp -0x4
0000726c: f9 12                 mpush $r1
0000726e: 81 40 61 00           mov $r1 0x6140
00007272: bf 19                 ld b32 $r9 D[$r1]
00007274: 8a 64 16 11           mov $r10 0x111664
00007278: 0b 8f                 mov $r11 -0x71
0000727a: fe 40 01              mov $r0 $sp
0000727d: 90 00 08              add b32 $r0 $r0 0x8
00007280: a0 09                 st b32 D[$r0] $r9
00007282: 7e 01 11 00           lcall 0x1101
00007286: 8a 9c 0b 11           mov $r10 0x110b9c
0000728a: 0b 8f                 mov $r11 -0x71
0000728c: 7e 01 11 00           lcall 0x1101
00007290: 8a a0 0b 11           mov $r10 0x110ba0
00007294: 0b 8f                 mov $r11 -0x71
00007296: 7e 01 11 00           lcall 0x1101
0000729a: bf 0f                 ld b32 $r15 D[$r0]
0000729c: bf 19                 ld b32 $r9 D[$r1]
0000729e: bd a4                 clear b32 $r10
000072a0: a6 f9                 cmp b32 $r15 $r9
000072a2: f4 0b 07              bra e 0x72a9
000072a5: 7e 1b 81 00           lcall 0x811b
000072a9: fb 15 04            B mpopaddret $r1 0x4

000072ac: f4 30 f0           C  add $sp -0x10
000072af: 89 40 61 00           mov $r9 0x6140
000072b3: f9 12                 mpush $r1
000072b5: bf 99                 ld b32 $r9 D[$r9]
000072b7: fe 4f 01              mov $r15 $sp
000072ba: 90 ff 14              add b32 $r15 $r15 0x14
000072bd: 8a 68 16 11           mov $r10 0x111668
000072c1: a0 f9                 st b32 D[$r15] $r9
000072c3: 4b 11 01              mov $r11 0x111
000072c6: 7e 01 11 00           lcall 0x1101
000072ca: 0b 01                 mov $r11 0x1
000072cc: 8a 88 13 11           mov $r10 0x111388
000072d0: 7e 01 11 00           lcall 0x1101
000072d4: fe 40 01              mov $r0 $sp
000072d7: 90 00 08              add b32 $r0 $r0 0x8
000072da: b2 0a                 mov b32 $r10 $r0
000072dc: 7e c0 0f 00           lcall 0xfc0
000072e0: fe 41 01              mov $r1 $sp
000072e3: 8a f4 00 11           mov $r10 0x1100f4
000072e7: 90 11 10              add b32 $r1 $r1 0x10
000072ea: 3e 06 73 00           lbra 0x7306
000072ee: bf 0b               B ld b32 $r11 D[$r0]
000072f0: 98 0c 01              ld b32 $r12 D[$r0+0x4]
000072f3: da 00 e1 f5 05        mov $r10 0x5f5e100
000072f8: b2 1d                 mov b32 $r13 $r1
000072fa: 7e 7a 0f 00           lcall 0xf7a
000072fe: b3 a4 00 13           bra b32 $r10 0x0 ne 0x7311
00007302: 8a f4 00 11           mov $r10 0x1100f4
00007306: 7e ed 11 00         B lcall 0x11ed
0000730a: e4 a9 00 20           and $r9 $r10 0x2000
0000730e: f4 1b e0              bra ne 0x72ee
00007311: fe 49 01            B mov $r9 $sp
00007314: 90 99 14              add b32 $r9 $r9 0x14
00007317: bf 9f                 ld b32 $r15 D[$r9]
00007319: 89 40 61 00           mov $r9 0x6140
0000731d: bf 99                 ld b32 $r9 D[$r9]
0000731f: a6 f9                 cmp b32 $r15 $r9
00007321: f4 0b 07              bra e 0x7328
00007324: 7e 1b 81 00           lcall 0x811b
00007328: fb 15 10            B mpopaddret $r1 0x10

0000732b: f4 30 fc           C  add $sp -0x4
0000732e: 8f 40 61 00           mov $r15 0x6140
00007332: f9 02                 mpush $r0
00007334: bf ff                 ld b32 $r15 D[$r15]
00007336: fe 49 01              mov $r9 $sp
00007339: 90 99 04              add b32 $r9 $r9 0x4
0000733c: b2 b0                 mov b32 $r0 $r11
0000733e: a0 9f                 st b32 D[$r9] $r15
00007340: b3 b0 00 20           bra b32 $r11 0x0 e 0x7360
00007344: b0 a6 03              cmp b32 $r10 0x3
00007347: f4 0c 19              bra a 0x7360
0000734a: 89 c5 60 04           mov $r9 0x460c5
0000734e: bc a9 a0              add b32 $r10 $r10 $r9
00007351: b6 a4 02              shl b32 $r10 0x2
00007354: 7e ed 11 00           lcall 0x11ed
00007358: a0 0a                 st b32 D[$r0] $r10
0000735a: bd a4                 clear b32 $r10
0000735c: 3e 62 73 00           lbra 0x7362
00007360: 0a 1c               B mov $r10 0x1c
00007362: fe 49 01            B mov $r9 $sp
00007365: 90 99 04              add b32 $r9 $r9 0x4
00007368: bf 9f                 ld b32 $r15 D[$r9]
0000736a: 89 40 61 00           mov $r9 0x6140
0000736e: bf 99                 ld b32 $r9 D[$r9]
00007370: a6 f9                 cmp b32 $r15 $r9
00007372: f4 0b 07              bra e 0x7379
00007375: 7e 1b 81 00           lcall 0x811b
00007379: fb 05 04            B mpopaddret $r0 0x4

0000737c: f4 30 fc           C  add $sp -0x4
0000737f: 8f 40 61 00           mov $r15 0x6140
00007383: f9 12                 mpush $r1
00007385: bf ff                 ld b32 $r15 D[$r15]
00007387: fe 49 01              mov $r9 $sp
0000738a: 90 99 08              add b32 $r9 $r9 0x8
0000738d: b2 b0                 mov b32 $r0 $r11
0000738f: b2 a1                 mov b32 $r1 $r10
00007391: a0 9f                 st b32 D[$r9] $r15
00007393: 7e ed 11 00           lcall 0x11ed
00007397: b3 00 00 06           bra b32 $r0 0x0 e 0x739d
0000739b: a0 0a                 st b32 D[$r0] $r10
0000739d: e4 a9 00 40         B and $r9 $r10 0x4000
000073a1: 0e 6f                 mov $r14 0x6f
000073a3: f4 0b 13              bra e 0x73b6
000073a6: e4 ab 0f 05           and $r11 $r10 0x50f
000073aa: b2 1a                 mov b32 $r10 $r1
000073ac: f1 b5 80 4a           or $r11 0x4a80
000073b0: 7e 01 11 00           lcall 0x1101
000073b4: bd e4                 clear b32 $r14
000073b6: fe 49 01            B mov $r9 $sp
000073b9: 90 99 08              add b32 $r9 $r9 0x8
000073bc: bf 9f                 ld b32 $r15 D[$r9]
000073be: 89 40 61 00           mov $r9 0x6140
000073c2: bf 99                 ld b32 $r9 D[$r9]
000073c4: b2 ea                 mov b32 $r10 $r14
000073c6: a6 f9                 cmp b32 $r15 $r9
000073c8: f4 0b 07              bra e 0x73cf
000073cb: 7e 1b 81 00           lcall 0x811b
000073cf: fb 15 04            B mpopaddret $r1 0x4

000073d2: f4 30 fc           C  add $sp -0x4
000073d5: 8f 40 61 00           mov $r15 0x6140
000073d9: f9 02                 mpush $r0
000073db: bf ff                 ld b32 $r15 D[$r15]
000073dd: fe 49 01              mov $r9 $sp
000073e0: 90 99 04              add b32 $r9 $r9 0x4
000073e3: a0 9f                 st b32 D[$r9] $r15
000073e5: 7e 1f 14 00           lcall 0x141f
000073e9: b2 a0                 mov b32 $r0 $r10
000073eb: b3 a4 00 20           bra b32 $r10 0x0 ne 0x740b
000073ef: 7e 7b 70 00           lcall 0x707b
000073f3: b2 a0                 mov b32 $r0 $r10
000073f5: b3 a4 00 16           bra b32 $r10 0x0 ne 0x740b
000073f9: 8a f4 a0 10           mov $r10 0x10a0f4
000073fd: 7e ed 11 00           lcall 0x11ed
00007401: f1 a4 00 20           and $r10 0x2000
00007405: f4 0b 06              bra e 0x740b
00007408: 40 9f 00              mov $r0 0x9f
0000740b: fe 49 01            B mov $r9 $sp
0000740e: 90 99 04              add b32 $r9 $r9 0x4
00007411: bf 9f                 ld b32 $r15 D[$r9]
00007413: 89 40 61 00           mov $r9 0x6140
00007417: bf 99                 ld b32 $r9 D[$r9]
00007419: b2 0a                 mov b32 $r10 $r0
0000741b: a6 f9                 cmp b32 $r15 $r9
0000741d: f4 0b 07              bra e 0x7424
00007420: 7e 1b 81 00           lcall 0x811b
00007424: fb 05 04            B mpopaddret $r0 0x4

00007427: f4 30 fc           C  add $sp -0x4
0000742a: f9 12                 mpush $r1
0000742c: 81 40 61 00           mov $r1 0x6140
00007430: bf 19                 ld b32 $r9 D[$r1]
00007432: fe 40 01              mov $r0 $sp
00007435: 8a 20 82 11           mov $r10 0x118220
00007439: 90 00 08              add b32 $r0 $r0 0x8
0000743c: a0 09                 st b32 D[$r0] $r9
0000743e: 7e ed 11 00           lcall 0x11ed
00007442: bf 0f                 ld b32 $r15 D[$r0]
00007444: bf 19                 ld b32 $r9 D[$r1]
00007446: f0 a4 01              and $r10 0x1
00007449: a6 f9                 cmp b32 $r15 $r9
0000744b: f4 0b 07              bra e 0x7452
0000744e: 7e 1b 81 00           lcall 0x811b
00007452: fb 15 04            B mpopaddret $r1 0x4

00007455: f4 30 fc           C  add $sp -0x4
00007458: 8f 40 61 00           mov $r15 0x6140
0000745c: f9 02                 mpush $r0
0000745e: bf ff                 ld b32 $r15 D[$r15]
00007460: fe 49 01              mov $r9 $sp
00007463: 90 99 04              add b32 $r9 $r9 0x4
00007466: b2 a0                 mov b32 $r0 $r10
00007468: a0 9f                 st b32 D[$r9] $r15
0000746a: 0a 1c                 mov $r10 0x1c
0000746c: b3 00 00 15           bra b32 $r0 0x0 e 0x7481
00007470: 8a a4 83 11           mov $r10 0x1183a4
00007474: 7e ed 11 00           lcall 0x11ed
00007478: bd 94                 clear b32 $r9
0000747a: a0 0a                 st b32 D[$r0] $r10
0000747c: b5 09 01              st b32 D[$r0+0x4] $r9
0000747f: bd a4                 clear b32 $r10
00007481: fe 49 01            B mov $r9 $sp
00007484: 90 99 04              add b32 $r9 $r9 0x4
00007487: bf 9f                 ld b32 $r15 D[$r9]
00007489: 89 40 61 00           mov $r9 0x6140
0000748d: bf 99                 ld b32 $r9 D[$r9]
0000748f: a6 f9                 cmp b32 $r15 $r9
00007491: f4 0b 07              bra e 0x7498
00007494: 7e 1b 81 00           lcall 0x811b
00007498: fb 05 04            B mpopaddret $r0 0x4

0000749b: 89 40 61 00        C  mov $r9 0x6140
0000749f: bf 99                 ld b32 $r9 D[$r9]
000074a1: f4 30 fc              add $sp -0x4
000074a4: fe 4f 01              mov $r15 $sp
000074a7: 8a 00 30 03           mov $r10 0x33000
000074ab: a0 f9                 st b32 D[$r15] $r9
000074ad: 7e d2 85 00           lcall 0x85d2
000074b1: f0 a4 01              and $r10 0x1
000074b4: f4 1b 6c              bra ne 0x7520
000074b7: 8a 00 e1 02           mov $r10 0x2e100
000074bb: 7e d2 85 00           lcall 0x85d2
000074bf: 49 ff fb              mov $r9 -0x401
000074c2: ff a9 94              and $r9 $r10 $r9
000074c5: f1 95 00 08           or $r9 0x800
000074c9: f1 94 0f 0b           and $r9 0xb0f
000074cd: 8a 00 e1 02           mov $r10 0x2e100
000074d1: db 80 00 00 80        mov $r11 0x80000080
000074d6: ff 9b b5              or $r11 $r9 $r11
000074d9: 7e 92 85 00           lcall 0x8592
000074dd: 8a 00 30 03           mov $r10 0x33000
000074e1: 7e d2 85 00           lcall 0x85d2
000074e5: d9 ff ff ff bf        mov $r9 0xbfffffff
000074ea: ff a9 b4              and $r11 $r10 $r9
000074ed: 8a 00 30 03           mov $r10 0x33000
000074f1: 7e 92 85 00           lcall 0x8592
000074f5: 8a 00 30 03           mov $r10 0x33000
000074f9: 7e d2 85 00           lcall 0x85d2
000074fd: c5 ab 01              or $r11 $r10 0x1
00007500: 8a 00 30 03           mov $r10 0x33000
00007504: 7e 92 85 00           lcall 0x8592
00007508: 8a 00 30 03           mov $r10 0x33000
0000750c: 7e d2 85 00           lcall 0x85d2
00007510: d9 00 00 00 40        mov $r9 0x40000000
00007515: ff a9 b5              or $r11 $r10 $r9
00007518: 8a 00 30 03           mov $r10 0x33000
0000751c: 7e 92 85 00           lcall 0x8592
00007520: fe 49 01            B mov $r9 $sp
00007523: bf 9f                 ld b32 $r15 D[$r9]
00007525: 89 40 61 00           mov $r9 0x6140
00007529: bf 99                 ld b32 $r9 D[$r9]
0000752b: a6 f9                 cmp b32 $r15 $r9
0000752d: f4 0b 07              bra e 0x7534
00007530: 7e 1b 81 00           lcall 0x811b
00007534: f4 30 04            B add $sp 0x4
00007537: f8 00                 ret

00007539: 8f 40 61 00        C  mov $r15 0x6140
0000753d: bf ff                 ld b32 $r15 D[$r15]
0000753f: f4 30 fc              add $sp -0x4
00007542: fe 49 01              mov $r9 $sp
00007545: a0 9f                 st b32 D[$r9] $r15
00007547: b3 a9 00 b9 0b        bra b32 $r10 0x0 e 0x8100
0000754c: b3 b9 00 b4 0b        bra b32 $r11 0x0 e 0x8100
00007551: b3 c9 00 af 0b        bra b32 $r12 0x0 e 0x8100
00007556: b3 d9 00 aa 0b        bra b32 $r13 0x0 e 0x8100
0000755b: d9 69 5d e7 7f        mov $r9 0x7fe75d69
00007560: a0 a9                 st b32 D[$r10] $r9
00007562: d9 4b 54 60 65        mov $r9 0x6560544b
00007567: b5 a9 01              st b32 D[$r10+0x4] $r9
0000756a: d9 63 65 95 c0        mov $r9 0xc0956563
0000756f: b5 a9 02              st b32 D[$r10+0x8] $r9
00007572: d9 7d dd e5 82        mov $r9 0x82e5dd7d
00007577: b5 a9 03              st b32 D[$r10+0xc] $r9
0000757a: d9 43 25 b5 4a        mov $r9 0x4ab52543
0000757f: b5 a9 04              st b32 D[$r10+0x10] $r9
00007582: d9 c7 b0 e0 74        mov $r9 0x74e0b0c7
00007587: b5 a9 05              st b32 D[$r10+0x14] $r9
0000758a: d9 13 6a d3 5f        mov $r9 0x5fd36a13
0000758f: b5 a9 06              st b32 D[$r10+0x18] $r9
00007592: d9 d7 d3 2a 6f        mov $r9 0x6f2ad3d7
00007597: b5 a9 07              st b32 D[$r10+0x1c] $r9
0000759a: d9 d1 34 69 03        mov $r9 0x36934d1
0000759f: b5 a9 08              st b32 D[$r10+0x20] $r9
000075a2: d9 a0 36 2a a7        mov $r9 0xa72a36a0
000075a7: b5 a9 09              st b32 D[$r10+0x24] $r9
000075aa: d9 3c 2f ba 2a        mov $r9 0x2aba2f3c
000075af: b5 a9 0a              st b32 D[$r10+0x28] $r9
000075b2: d9 3d cc fd 77        mov $r9 0x77fdcc3d
000075b7: b5 a9 0b              st b32 D[$r10+0x2c] $r9
000075ba: d9 7a 7c df bf        mov $r9 0xbfdf7c7a
000075bf: b5 a9 0c              st b32 D[$r10+0x30] $r9
000075c2: d9 43 36 69 f3        mov $r9 0xf3693643
000075c7: b5 a9 0d              st b32 D[$r10+0x34] $r9
000075ca: d9 f0 c4 50 ed        mov $r9 0xed50c4f0
000075cf: b5 a9 0e              st b32 D[$r10+0x38] $r9
000075d2: d9 73 d9 36 43        mov $r9 0x4336d973
000075d7: b5 a9 0f              st b32 D[$r10+0x3c] $r9
000075da: d9 ae 1d 76 e9        mov $r9 0xe9761dae
000075df: b5 a9 10              st b32 D[$r10+0x40] $r9
000075e2: 89 2b 7a 8e           mov $r9 -0x7185d5
000075e6: b5 a9 11              st b32 D[$r10+0x44] $r9
000075e9: d9 2c 9e cc 03        mov $r9 0x3cc9e2c
000075ee: b5 a9 12              st b32 D[$r10+0x48] $r9
000075f1: d9 09 62 7b 04        mov $r9 0x47b6209
000075f6: b5 a9 13              st b32 D[$r10+0x4c] $r9
000075f9: d9 f7 16 e0 ef        mov $r9 0xefe016f7
000075fe: b5 a9 14              st b32 D[$r10+0x50] $r9
00007601: d9 d7 d8 af ab        mov $r9 0xabafd8d7
00007606: b5 a9 15              st b32 D[$r10+0x54] $r9
00007609: d9 24 76 45 73        mov $r9 0x73457624
0000760e: b5 a9 16              st b32 D[$r10+0x58] $r9
00007611: d9 9d 11 46 7d        mov $r9 0x7d46119d
00007616: b5 a9 17              st b32 D[$r10+0x5c] $r9
00007619: d9 43 7a 5d 73        mov $r9 0x735d7a43
0000761e: b5 a9 18              st b32 D[$r10+0x60] $r9
00007621: d9 4c d1 94 60        mov $r9 0x6094d14c
00007626: b5 a9 19              st b32 D[$r10+0x64] $r9
00007629: d9 88 10 97 02        mov $r9 0x2971088
0000762e: b5 a9 1a              st b32 D[$r10+0x68] $r9
00007631: d9 62 87 e3 24        mov $r9 0x24e38762
00007636: b5 a9 1b              st b32 D[$r10+0x6c] $r9
00007639: d9 d3 53 2b 31        mov $r9 0x312b53d3
0000763e: b5 a9 1c              st b32 D[$r10+0x70] $r9
00007641: d9 db 51 7f 49        mov $r9 0x497f51db
00007646: b5 a9 1d              st b32 D[$r10+0x74] $r9
00007649: d9 e1 7d 72 5e        mov $r9 0x5e727de1
0000764e: b5 a9 1e              st b32 D[$r10+0x78] $r9
00007651: d9 70 94 bf d1        mov $r9 0xd1bf9470
00007656: b5 a9 1f              st b32 D[$r10+0x7c] $r9
00007659: d9 7a cc b2 6f        mov $r9 0x6fb2cc7a
0000765e: b5 a9 20              st b32 D[$r10+0x80] $r9
00007661: d9 49 5b 9c 09        mov $r9 0x99c5b49
00007666: b5 a9 21              st b32 D[$r10+0x84] $r9
00007669: d9 04 57 18 5d        mov $r9 0x5d185704
0000766e: b5 a9 22              st b32 D[$r10+0x88] $r9
00007671: d9 c5 43 e6 ec        mov $r9 0xece643c5
00007676: b5 a9 23              st b32 D[$r10+0x8c] $r9
00007679: d9 80 8f d9 65        mov $r9 0x65d98f80
0000767e: b5 a9 24              st b32 D[$r10+0x90] $r9
00007681: d9 72 5e bb e6        mov $r9 0xe6bb5e72
00007686: b5 a9 25              st b32 D[$r10+0x94] $r9
00007689: d9 35 ac a9 6b        mov $r9 0x6ba9ac35
0000768e: b5 a9 26              st b32 D[$r10+0x98] $r9
00007691: d9 71 8f 4c 11        mov $r9 0x114c8f71
00007696: b5 a9 27              st b32 D[$r10+0x9c] $r9
00007699: d9 0c 1d de 8b        mov $r9 0x8bde1d0c
0000769e: b5 a9 28              st b32 D[$r10+0xa0] $r9
000076a1: d9 25 4e e3 39        mov $r9 0x39e34e25
000076a6: b5 a9 29              st b32 D[$r10+0xa4] $r9
000076a9: d9 b7 ed ef d5        mov $r9 0xd5efedb7
000076ae: b5 a9 2a              st b32 D[$r10+0xa8] $r9
000076b1: d9 64 24 76 1d        mov $r9 0x1d762464
000076b6: b5 a9 2b              st b32 D[$r10+0xac] $r9
000076b9: d9 b0 fd 25 bd        mov $r9 0xbd25fdb0
000076be: b5 a9 2c              st b32 D[$r10+0xb0] $r9
000076c1: d9 21 50 c2 27        mov $r9 0x27c25021
000076c6: b5 a9 2d              st b32 D[$r10+0xb4] $r9
000076c9: d9 9f 8d f5 34        mov $r9 0x34f58d9f
000076ce: b5 a9 2e              st b32 D[$r10+0xb8] $r9
000076d1: d9 fd fb cc 6f        mov $r9 0x6fccfbfd
000076d6: b5 a9 2f              st b32 D[$r10+0xbc] $r9
000076d9: d9 bc f5 c5 2f        mov $r9 0x2fc5f5bc
000076de: b5 a9 30              st b32 D[$r10+0xc0] $r9
000076e1: d9 95 e2 7f 9b        mov $r9 0x9b7fe295
000076e6: b5 a9 31              st b32 D[$r10+0xc4] $r9
000076e9: d9 45 8c db 27        mov $r9 0x27db8c45
000076ee: b5 a9 32              st b32 D[$r10+0xc8] $r9
000076f1: d9 91 e7 43 e9        mov $r9 0xe943e791
000076f6: b5 a9 33              st b32 D[$r10+0xcc] $r9
000076f9: d9 d9 c5 d8 27        mov $r9 0x27d8c5d9
000076fe: b5 a9 34              st b32 D[$r10+0xd0] $r9
00007701: d9 9c 8d 23 6b        mov $r9 0x6b238d9c
00007706: b5 a9 35              st b32 D[$r10+0xd4] $r9
00007709: d9 39 bf 37 a5        mov $r9 0xa537bf39
0000770e: b5 a9 36              st b32 D[$r10+0xd8] $r9
00007711: d9 97 fc 56 10        mov $r9 0x1056fc97
00007716: b5 a9 37              st b32 D[$r10+0xdc] $r9
00007719: d9 0a dc 71 79        mov $r9 0x7971dc0a
0000771e: b5 a9 38              st b32 D[$r10+0xe0] $r9
00007721: d9 99 b2 b6 6d        mov $r9 0x6db6b299
00007726: b5 a9 39              st b32 D[$r10+0xe4] $r9
00007729: d9 9f cc cb f6        mov $r9 0xf6cbcc9f
0000772e: b5 a9 3a              st b32 D[$r10+0xe8] $r9
00007731: d9 1e f7 9e 95        mov $r9 0x959ef71e
00007736: b5 a9 3b              st b32 D[$r10+0xec] $r9
00007739: d9 d7 37 85 2a        mov $r9 0x2a8537d7
0000773e: b5 a9 3c              st b32 D[$r10+0xf0] $r9
00007741: d9 a2 da 1f 67        mov $r9 0x671fdaa2
00007746: b5 a9 3d              st b32 D[$r10+0xf4] $r9
00007749: d9 fc 4c 1e 0a        mov $r9 0xa1e4cfc
0000774e: b5 a9 3e              st b32 D[$r10+0xf8] $r9
00007751: d9 5f 22 56 47        mov $r9 0x4756225f
00007756: b5 a9 3f              st b32 D[$r10+0xfc] $r9
00007759: d9 57 ce fa e3        mov $r9 0xe3face57
0000775e: b5 a9 40              st b32 D[$r10+0x100] $r9
00007761: d9 7b ce 75 5a        mov $r9 0x5a75ce7b
00007766: df fe 8c 61 11        mov $r15 0x11618cfe
0000776b: b5 a9 41              st b32 D[$r10+0x104] $r9
0000776e: d9 df bb 66 95        mov $r9 0x9566bbdf
00007773: b5 a9 42              st b32 D[$r10+0x108] $r9
00007776: b5 af 43              st b32 D[$r10+0x10c] $r15
00007779: df 3e 09 57 5c        mov $r15 0x5c57093e
0000777e: b5 af 44              st b32 D[$r10+0x110] $r15
00007781: df 9c 39 2c f5        mov $r15 0xf52c399c
00007786: b5 af 45              st b32 D[$r10+0x114] $r15
00007789: df 53 72 1c cb        mov $r15 0xcb1c7253
0000778e: b5 af 46              st b32 D[$r10+0x118] $r15
00007791: df fd c6 35 d2        mov $r15 0xd235c6fd
00007796: b5 af 47              st b32 D[$r10+0x11c] $r15
00007799: df b1 53 3f 4f        mov $r15 0x4f3f53b1
0000779e: b5 af 48              st b32 D[$r10+0x120] $r15
000077a1: df 07 fa 32 a0        mov $r15 0xa032fa07
000077a6: b5 af 49              st b32 D[$r10+0x124] $r15
000077a9: df ac 44 ad b1        mov $r15 0xb1ad44ac
000077ae: b5 af 4a              st b32 D[$r10+0x128] $r15
000077b1: df e0 8f d5 a6        mov $r15 0xa6d58fe0
000077b6: b5 af 4b              st b32 D[$r10+0x12c] $r15
000077b9: df 5d 3d 5a c1        mov $r15 0xc15a3d5d
000077be: b5 af 4c              st b32 D[$r10+0x130] $r15
000077c1: df 27 b2 50 33        mov $r15 0x3350b227
000077c6: b5 af 4d              st b32 D[$r10+0x134] $r15
000077c9: df 00 9f 30 2d        mov $r15 0x2d309f00
000077ce: b5 af 4e              st b32 D[$r10+0x138] $r15
000077d1: df e0 f8 3b 65        mov $r15 0x653bf8e0
000077d6: b5 af 4f              st b32 D[$r10+0x13c] $r15
000077d9: df 22 32 07 32        mov $r15 0x32073222
000077de: b5 af 50              st b32 D[$r10+0x140] $r15
000077e1: df f7 ca de 85        mov $r15 0x85decaf7
000077e6: b5 af 51              st b32 D[$r10+0x144] $r15
000077e9: df 79 ef 67 f3        mov $r15 0xf367ef79
000077ee: b5 af 52              st b32 D[$r10+0x148] $r15
000077f1: df 84 05 06 f0        mov $r15 0xf0060584
000077f6: b5 af 53              st b32 D[$r10+0x14c] $r15
000077f9: df 39 15 ac 48        mov $r15 0x48ac1539
000077fe: b5 af 54              st b32 D[$r10+0x150] $r15
00007801: df b1 9f e9 c0        mov $r15 0xc0e99fb1
00007806: b5 af 55              st b32 D[$r10+0x154] $r15
00007809: df e4 2f 5e f2        mov $r15 0xf25e2fe4
0000780e: b5 af 56              st b32 D[$r10+0x158] $r15
00007811: df ac c7 d1 9e        mov $r15 0x9ed1c7ac
00007816: b5 af 57              st b32 D[$r10+0x15c] $r15
00007819: df 73 79 56 f1        mov $r15 0xf1567973
0000781e: b5 af 58              st b32 D[$r10+0x160] $r15
00007821: df 3c b7 f4 0b        mov $r15 0xbf4b73c
00007826: b5 af 59              st b32 D[$r10+0x164] $r15
00007829: df 80 62 5c fa        mov $r15 0xfa5c6280
0000782e: b5 af 5a              st b32 D[$r10+0x168] $r15
00007831: df f1 77 be 8e        mov $r15 0x8ebe77f1
00007836: b5 af 5b              st b32 D[$r10+0x16c] $r15
00007839: df 7f 0a b5 e0        mov $r15 0xe0b50a7f
0000783e: b5 af 5c              st b32 D[$r10+0x170] $r15
00007841: df 28 25 a4 be        mov $r15 0xbea42528
00007846: b5 af 5d              st b32 D[$r10+0x174] $r15
00007849: df 62 46 2b 18        mov $r15 0x182b4662
0000784e: bd 94                 clear b32 $r9
00007850: b5 af 5e              st b32 D[$r10+0x178] $r15
00007853: b5 a9 60              st b32 D[$r10+0x180] $r9
00007856: b5 a9 61              st b32 D[$r10+0x184] $r9
00007859: b5 a9 62              st b32 D[$r10+0x188] $r9
0000785c: b5 a9 63              st b32 D[$r10+0x18c] $r9
0000785f: b5 a9 64              st b32 D[$r10+0x190] $r9
00007862: df f2 f2 67 e3        mov $r15 0xe367f2f2
00007867: b5 af 5f              st b32 D[$r10+0x17c] $r15
0000786a: b5 a9 65              st b32 D[$r10+0x194] $r9
0000786d: b5 a9 7f              st b32 D[$r10+0x1fc] $r9
00007870: b5 a9 66              st b32 D[$r10+0x198] $r9
00007873: b5 a9 67              st b32 D[$r10+0x19c] $r9
00007876: b5 a9 68              st b32 D[$r10+0x1a0] $r9
00007879: b5 a9 69              st b32 D[$r10+0x1a4] $r9
0000787c: b5 a9 6a              st b32 D[$r10+0x1a8] $r9
0000787f: b5 a9 6b              st b32 D[$r10+0x1ac] $r9
00007882: b5 a9 6c              st b32 D[$r10+0x1b0] $r9
00007885: b5 a9 6d              st b32 D[$r10+0x1b4] $r9
00007888: b5 a9 6e              st b32 D[$r10+0x1b8] $r9
0000788b: b5 a9 6f              st b32 D[$r10+0x1bc] $r9
0000788e: b5 a9 70              st b32 D[$r10+0x1c0] $r9
00007891: b5 a9 71              st b32 D[$r10+0x1c4] $r9
00007894: b5 a9 72              st b32 D[$r10+0x1c8] $r9
00007897: b5 a9 73              st b32 D[$r10+0x1cc] $r9
0000789a: b5 a9 74              st b32 D[$r10+0x1d0] $r9
0000789d: b5 a9 75              st b32 D[$r10+0x1d4] $r9
000078a0: b5 a9 76              st b32 D[$r10+0x1d8] $r9
000078a3: b5 a9 77              st b32 D[$r10+0x1dc] $r9
000078a6: b5 a9 78              st b32 D[$r10+0x1e0] $r9
000078a9: b5 a9 79              st b32 D[$r10+0x1e4] $r9
000078ac: b5 a9 7a              st b32 D[$r10+0x1e8] $r9
000078af: b5 a9 7b              st b32 D[$r10+0x1ec] $r9
000078b2: b5 a9 7c              st b32 D[$r10+0x1f0] $r9
000078b5: b5 a9 7d              st b32 D[$r10+0x1f4] $r9
000078b8: b5 a9 7e              st b32 D[$r10+0x1f8] $r9
000078bb: 8f 01 00 01           mov $r15 0x10001
000078bf: b5 b9 01              st b32 D[$r11+0x4] $r9
000078c2: a0 bf                 st b32 D[$r11] $r15
000078c4: b5 b9 02              st b32 D[$r11+0x8] $r9
000078c7: b5 b9 03              st b32 D[$r11+0xc] $r9
000078ca: b5 b9 04              st b32 D[$r11+0x10] $r9
000078cd: b5 b9 05              st b32 D[$r11+0x14] $r9
000078d0: b5 b9 06              st b32 D[$r11+0x18] $r9
000078d3: b5 b9 07              st b32 D[$r11+0x1c] $r9
000078d6: b5 b9 08              st b32 D[$r11+0x20] $r9
000078d9: b5 b9 09              st b32 D[$r11+0x24] $r9
000078dc: b5 b9 0a              st b32 D[$r11+0x28] $r9
000078df: b5 b9 0b              st b32 D[$r11+0x2c] $r9
000078e2: b5 b9 0c              st b32 D[$r11+0x30] $r9
000078e5: b5 b9 0d              st b32 D[$r11+0x34] $r9
000078e8: b5 b9 0e              st b32 D[$r11+0x38] $r9
000078eb: b5 b9 0f              st b32 D[$r11+0x3c] $r9
000078ee: b5 b9 10              st b32 D[$r11+0x40] $r9
000078f1: b5 b9 11              st b32 D[$r11+0x44] $r9
000078f4: b5 b9 12              st b32 D[$r11+0x48] $r9
000078f7: b5 b9 13              st b32 D[$r11+0x4c] $r9
000078fa: b5 b9 14              st b32 D[$r11+0x50] $r9
000078fd: b5 b9 15              st b32 D[$r11+0x54] $r9
00007900: b5 b9 16              st b32 D[$r11+0x58] $r9
00007903: b5 b9 17              st b32 D[$r11+0x5c] $r9
00007906: b5 b9 18              st b32 D[$r11+0x60] $r9
00007909: b5 b9 19              st b32 D[$r11+0x64] $r9
0000790c: b5 b9 1a              st b32 D[$r11+0x68] $r9
0000790f: b5 b9 1b              st b32 D[$r11+0x6c] $r9
00007912: b5 b9 1c              st b32 D[$r11+0x70] $r9
00007915: b5 b9 1d              st b32 D[$r11+0x74] $r9
00007918: b5 b9 1e              st b32 D[$r11+0x78] $r9
0000791b: b5 b9 1f              st b32 D[$r11+0x7c] $r9
0000791e: b5 b9 20              st b32 D[$r11+0x80] $r9
00007921: b5 b9 21              st b32 D[$r11+0x84] $r9
00007924: b5 b9 22              st b32 D[$r11+0x88] $r9
00007927: b5 b9 23              st b32 D[$r11+0x8c] $r9
0000792a: b5 b9 24              st b32 D[$r11+0x90] $r9
0000792d: b5 b9 25              st b32 D[$r11+0x94] $r9
00007930: b5 b9 26              st b32 D[$r11+0x98] $r9
00007933: b5 b9 27              st b32 D[$r11+0x9c] $r9
00007936: b5 b9 28              st b32 D[$r11+0xa0] $r9
00007939: b5 b9 29              st b32 D[$r11+0xa4] $r9
0000793c: b5 b9 2a              st b32 D[$r11+0xa8] $r9
0000793f: b5 b9 2b              st b32 D[$r11+0xac] $r9
00007942: b5 b9 2c              st b32 D[$r11+0xb0] $r9
00007945: b5 b9 2d              st b32 D[$r11+0xb4] $r9
00007948: b5 b9 2e              st b32 D[$r11+0xb8] $r9
0000794b: b5 b9 2f              st b32 D[$r11+0xbc] $r9
0000794e: b5 b9 30              st b32 D[$r11+0xc0] $r9
00007951: b5 b9 31              st b32 D[$r11+0xc4] $r9
00007954: b5 b9 32              st b32 D[$r11+0xc8] $r9
00007957: b5 b9 33              st b32 D[$r11+0xcc] $r9
0000795a: b5 b9 34              st b32 D[$r11+0xd0] $r9
0000795d: b5 b9 35              st b32 D[$r11+0xd4] $r9
00007960: b5 b9 36              st b32 D[$r11+0xd8] $r9
00007963: b5 b9 37              st b32 D[$r11+0xdc] $r9
00007966: b5 b9 38              st b32 D[$r11+0xe0] $r9
00007969: b5 b9 39              st b32 D[$r11+0xe4] $r9
0000796c: b5 b9 3a              st b32 D[$r11+0xe8] $r9
0000796f: b5 b9 3b              st b32 D[$r11+0xec] $r9
00007972: b5 b9 3c              st b32 D[$r11+0xf0] $r9
00007975: b5 b9 3d              st b32 D[$r11+0xf4] $r9
00007978: b5 b9 3e              st b32 D[$r11+0xf8] $r9
0000797b: b5 b9 3f              st b32 D[$r11+0xfc] $r9
0000797e: b5 b9 40              st b32 D[$r11+0x100] $r9
00007981: b5 b9 41              st b32 D[$r11+0x104] $r9
00007984: b5 b9 42              st b32 D[$r11+0x108] $r9
00007987: b5 b9 43              st b32 D[$r11+0x10c] $r9
0000798a: b5 b9 44              st b32 D[$r11+0x110] $r9
0000798d: b5 b9 45              st b32 D[$r11+0x114] $r9
00007990: b5 b9 46              st b32 D[$r11+0x118] $r9
00007993: b5 b9 47              st b32 D[$r11+0x11c] $r9
00007996: b5 b9 48              st b32 D[$r11+0x120] $r9
00007999: b5 b9 49              st b32 D[$r11+0x124] $r9
0000799c: b5 b9 4a              st b32 D[$r11+0x128] $r9
0000799f: b5 b9 4b              st b32 D[$r11+0x12c] $r9
000079a2: b5 b9 4c              st b32 D[$r11+0x130] $r9
000079a5: b5 b9 4d              st b32 D[$r11+0x134] $r9
000079a8: b5 b9 4e              st b32 D[$r11+0x138] $r9
000079ab: b5 b9 4f              st b32 D[$r11+0x13c] $r9
000079ae: b5 b9 50              st b32 D[$r11+0x140] $r9
000079b1: b5 b9 51              st b32 D[$r11+0x144] $r9
000079b4: b5 b9 52              st b32 D[$r11+0x148] $r9
000079b7: b5 b9 53              st b32 D[$r11+0x14c] $r9
000079ba: b5 b9 54              st b32 D[$r11+0x150] $r9
000079bd: b5 b9 55              st b32 D[$r11+0x154] $r9
000079c0: b5 b9 56              st b32 D[$r11+0x158] $r9
000079c3: b5 b9 57              st b32 D[$r11+0x15c] $r9
000079c6: b5 b9 58              st b32 D[$r11+0x160] $r9
000079c9: b5 b9 59              st b32 D[$r11+0x164] $r9
000079cc: b5 b9 5a              st b32 D[$r11+0x168] $r9
000079cf: b5 b9 5b              st b32 D[$r11+0x16c] $r9
000079d2: b5 b9 5c              st b32 D[$r11+0x170] $r9
000079d5: b5 b9 5d              st b32 D[$r11+0x174] $r9
000079d8: b5 b9 5e              st b32 D[$r11+0x178] $r9
000079db: b5 b9 5f              st b32 D[$r11+0x17c] $r9
000079de: b5 b9 60              st b32 D[$r11+0x180] $r9
000079e1: b5 b9 61              st b32 D[$r11+0x184] $r9
000079e4: b5 b9 62              st b32 D[$r11+0x188] $r9
000079e7: b5 b9 63              st b32 D[$r11+0x18c] $r9
000079ea: b5 b9 64              st b32 D[$r11+0x190] $r9
000079ed: b5 b9 65              st b32 D[$r11+0x194] $r9
000079f0: b5 b9 66              st b32 D[$r11+0x198] $r9
000079f3: b5 b9 67              st b32 D[$r11+0x19c] $r9
000079f6: b5 b9 68              st b32 D[$r11+0x1a0] $r9
000079f9: b5 b9 69              st b32 D[$r11+0x1a4] $r9
000079fc: b5 b9 6a              st b32 D[$r11+0x1a8] $r9
000079ff: b5 b9 6b              st b32 D[$r11+0x1ac] $r9
00007a02: b5 b9 6c              st b32 D[$r11+0x1b0] $r9
00007a05: b5 b9 6d              st b32 D[$r11+0x1b4] $r9
00007a08: df 27 fd f0 ba        mov $r15 0xbaf0fd27
00007a0d: b5 b9 7f              st b32 D[$r11+0x1fc] $r9
00007a10: b5 b9 6e              st b32 D[$r11+0x1b8] $r9
00007a13: b5 b9 6f              st b32 D[$r11+0x1bc] $r9
00007a16: b5 b9 70              st b32 D[$r11+0x1c0] $r9
00007a19: b5 b9 71              st b32 D[$r11+0x1c4] $r9
00007a1c: b5 b9 72              st b32 D[$r11+0x1c8] $r9
00007a1f: b5 b9 73              st b32 D[$r11+0x1cc] $r9
00007a22: b5 b9 74              st b32 D[$r11+0x1d0] $r9
00007a25: b5 b9 75              st b32 D[$r11+0x1d4] $r9
00007a28: b5 b9 76              st b32 D[$r11+0x1d8] $r9
00007a2b: b5 b9 77              st b32 D[$r11+0x1dc] $r9
00007a2e: b5 b9 78              st b32 D[$r11+0x1e0] $r9
00007a31: b5 b9 79              st b32 D[$r11+0x1e4] $r9
00007a34: b5 b9 7a              st b32 D[$r11+0x1e8] $r9
00007a37: b5 b9 7b              st b32 D[$r11+0x1ec] $r9
00007a3a: b5 b9 7c              st b32 D[$r11+0x1f0] $r9
00007a3d: b5 b9 7d              st b32 D[$r11+0x1f4] $r9
00007a40: b5 b9 7e              st b32 D[$r11+0x1f8] $r9
00007a43: a0 cf                 st b32 D[$r12] $r15
00007a45: df 82 31 70 87        mov $r15 0x87703182
00007a4a: b5 cf 01              st b32 D[$r12+0x4] $r15
00007a4d: df 50 b9 55 d4        mov $r15 0xd455b950
00007a52: b5 cf 02              st b32 D[$r12+0x8] $r15
00007a55: df 6e 6e ce d5        mov $r15 0xd5ce6e6e
00007a5a: b5 cf 03              st b32 D[$r12+0xc] $r15
00007a5d: df 38 db a4 2d        mov $r15 0x2da4db38
00007a62: b5 cf 04              st b32 D[$r12+0x10] $r15
00007a65: df a5 21 18 ba        mov $r15 0xba1821a5
00007a6a: b5 cf 05              st b32 D[$r12+0x14] $r15
00007a6d: df 21 b6 7b d4        mov $r15 0xd47bb621
00007a72: b5 cf 06              st b32 D[$r12+0x18] $r15
00007a75: df 2f 91 67 90        mov $r15 0x9067912f
00007a7a: b5 cf 07              st b32 D[$r12+0x1c] $r15
00007a7d: df 9b 37 06 6b        mov $r15 0x6b06379b
00007a82: b5 cf 08              st b32 D[$r12+0x20] $r15
00007a85: df 24 05 9b 1a        mov $r15 0x1a9b0524
00007a8a: b5 cf 09              st b32 D[$r12+0x24] $r15
00007a8d: df a7 77 77 22        mov $r15 0x227777a7
00007a92: b5 cf 0a              st b32 D[$r12+0x28] $r15
00007a95: df 28 8c 72 39        mov $r15 0x39728c28
00007a9a: b5 cf 0b              st b32 D[$r12+0x2c] $r15
00007a9d: df 11 6b f7 64        mov $r15 0x64f76b11
00007aa2: b5 cf 0c              st b32 D[$r12+0x30] $r15
00007aa5: df 79 be d4 5e        mov $r15 0x5ed4be79
00007aaa: b5 cf 0d              st b32 D[$r12+0x34] $r15
00007aad: df cd 6d 22 a7        mov $r15 0xa7226dcd
00007ab2: b5 cf 0e              st b32 D[$r12+0x38] $r15
00007ab5: df e0 98 d7 26        mov $r15 0x26d798e0
00007aba: b5 cf 0f              st b32 D[$r12+0x3c] $r15
00007abd: df f7 5f 71 05        mov $r15 0x5715ff7
00007ac2: b5 cf 10              st b32 D[$r12+0x40] $r15
00007ac5: df 68 c7 2f ba        mov $r15 0xba2fc768
00007aca: b5 cf 11              st b32 D[$r12+0x44] $r15
00007acd: df ec 75 d0 71        mov $r15 0x71d075ec
00007ad2: b5 cf 12              st b32 D[$r12+0x48] $r15
00007ad5: df ee 1c 75 4c        mov $r15 0x4c751cee
00007ada: b5 cf 13              st b32 D[$r12+0x4c] $r15
00007add: df 17 2d b1 01        mov $r15 0x1b12d17
00007ae2: b5 cf 14              st b32 D[$r12+0x50] $r15
00007ae5: df 59 98 ce 20        mov $r15 0x20ce9859
00007aea: b5 cf 15              st b32 D[$r12+0x54] $r15
00007aed: df 52 99 66 6f        mov $r15 0x6f669952
00007af2: b5 cf 16              st b32 D[$r12+0x58] $r15
00007af5: df d0 35 6c f1        mov $r15 0xf16c35d0
00007afa: b5 cf 17              st b32 D[$r12+0x5c] $r15
00007afd: df 8e 90 d3 f2        mov $r15 0xf2d3908e
00007b02: b5 cf 18              st b32 D[$r12+0x60] $r15
00007b05: df a3 07 d0 83        mov $r15 0x83d007a3
00007b0a: b5 cf 19              st b32 D[$r12+0x64] $r15
00007b0d: df 21 7b 6b 61        mov $r15 0x616b7b21
00007b12: b5 cf 1a              st b32 D[$r12+0x68] $r15
00007b15: df 14 8a 39 d7        mov $r15 0xd7398a14
00007b1a: b5 cf 1b              st b32 D[$r12+0x6c] $r15
00007b1d: df 9c 8a 86 6a        mov $r15 0x6a868a9c
00007b22: b5 cf 1c              st b32 D[$r12+0x70] $r15
00007b25: df a5 0b c2 e0        mov $r15 0xe0c20ba5
00007b2a: b5 cf 1d              st b32 D[$r12+0x74] $r15
00007b2d: df 04 ef e8 bc        mov $r15 0xbce8ef04
00007b32: b5 cf 1e              st b32 D[$r12+0x78] $r15
00007b35: df 64 69 0c 62        mov $r15 0x620c6964
00007b3a: b5 cf 1f              st b32 D[$r12+0x7c] $r15
00007b3d: df 15 cf 71 66        mov $r15 0x6671cf15
00007b42: b5 cf 20              st b32 D[$r12+0x80] $r15
00007b45: df 24 1c 11 c2        mov $r15 0xc2111c24
00007b4a: b5 cf 21              st b32 D[$r12+0x84] $r15
00007b4d: df c7 32 2b 8e        mov $r15 0x8e2b32c7
00007b52: b5 cf 22              st b32 D[$r12+0x88] $r15
00007b55: df e1 ec 9d a3        mov $r15 0xa39dece1
00007b5a: b5 cf 23              st b32 D[$r12+0x8c] $r15
00007b5d: df d1 3f 21 cd        mov $r15 0xcd213fd1
00007b62: b5 cf 24              st b32 D[$r12+0x90] $r15
00007b65: df 58 fd 07 68        mov $r15 0x6807fd58
00007b6a: b5 cf 25              st b32 D[$r12+0x94] $r15
00007b6d: df b3 ce 19 2e        mov $r15 0x2e19ceb3
00007b72: b5 cf 26              st b32 D[$r12+0x98] $r15
00007b75: df e4 47 a9 d9        mov $r15 0xd9a947e4
00007b7a: b5 cf 27              st b32 D[$r12+0x9c] $r15
00007b7d: df 54 ef 22 ed        mov $r15 0xed22ef54
00007b82: b5 cf 28              st b32 D[$r12+0xa0] $r15
00007b85: df 8b ef 8a c3        mov $r15 0xc38aef8b
00007b8a: b5 cf 29              st b32 D[$r12+0xa4] $r15
00007b8d: df 8d 28 75 2c        mov $r15 0x2c75288d
00007b92: b5 cf 2a              st b32 D[$r12+0xa8] $r15
00007b95: df cc cc b2 68        mov $r15 0x68b2cccc
00007b9a: b5 cf 2b              st b32 D[$r12+0xac] $r15
00007b9d: df 36 14 b1 f9        mov $r15 0xf9b11436
00007ba2: b5 cf 2c              st b32 D[$r12+0xb0] $r15
00007ba5: df 0c af bb 20        mov $r15 0x20bbaf0c
00007baa: b5 cf 2d              st b32 D[$r12+0xb4] $r15
00007bad: df ec 0a 06 eb        mov $r15 0xeb060aec
00007bb2: b5 cf 2e              st b32 D[$r12+0xb8] $r15
00007bb5: df 24 8e 35 92        mov $r15 0x92358e24
00007bba: b5 cf 2f              st b32 D[$r12+0xbc] $r15
00007bbd: df 2f 29 ac d4        mov $r15 0xd4ac292f
00007bc2: b5 cf 30              st b32 D[$r12+0xc0] $r15
00007bc5: df 19 39 9c e5        mov $r15 0xe59c3919
00007bca: b5 cf 31              st b32 D[$r12+0xc4] $r15
00007bcd: df e5 60 df 15        mov $r15 0x15df60e5
00007bd2: b5 cf 32              st b32 D[$r12+0xc8] $r15
00007bd5: df e8 e7 6e 01        mov $r15 0x16ee7e8
00007bda: b5 cf 33              st b32 D[$r12+0xcc] $r15
00007bdd: df dc a7 0f 09        mov $r15 0x90fa7dc
00007be2: b5 cf 34              st b32 D[$r12+0xd0] $r15
00007be5: df e7 89 95 e6        mov $r15 0xe69589e7
00007bea: b5 cf 35              st b32 D[$r12+0xd4] $r15
00007bed: df 71 73 90 14        mov $r15 0x14907371
00007bf2: b5 cf 36              st b32 D[$r12+0xd8] $r15
00007bf5: df 37 ab 00 6f        mov $r15 0x6f00ab37
00007bfa: b5 cf 37              st b32 D[$r12+0xdc] $r15
00007bfd: df 77 9b bb b7        mov $r15 0xb7bb9b77
00007c02: b5 cf 38              st b32 D[$r12+0xe0] $r15
00007c05: df 57 4c b2 e0        mov $r15 0xe0b24c57
00007c0a: b5 cf 39              st b32 D[$r12+0xe4] $r15
00007c0d: df 04 d2 83 d7        mov $r15 0xd783d204
00007c12: b5 cf 3a              st b32 D[$r12+0xe8] $r15
00007c15: df 52 ad 90 06        mov $r15 0x690ad52
00007c1a: b5 cf 3b              st b32 D[$r12+0xec] $r15
00007c1d: df 7c dc c0 02        mov $r15 0x2c0dc7c
00007c22: b5 cf 3c              st b32 D[$r12+0xf0] $r15
00007c25: df eb 45 99 c5        mov $r15 0xc59945eb
00007c2a: b5 cf 3d              st b32 D[$r12+0xf4] $r15
00007c2d: df 82 89 46 10        mov $r15 0x10468982
00007c32: b5 cf 3e              st b32 D[$r12+0xf8] $r15
00007c35: df bb 72 87 30        mov $r15 0x308772bb
00007c3a: b5 cf 3f              st b32 D[$r12+0xfc] $r15
00007c3d: df 1d f5 fd f7        mov $r15 0xf7fdf51d
00007c42: b5 cf 40              st b32 D[$r12+0x100] $r15
00007c45: df 8d 0b 55 0a        mov $r15 0xa550b8d
00007c4a: b5 cf 41              st b32 D[$r12+0x104] $r15
00007c4d: df 2b 34 64 39        mov $r15 0x3964342b
00007c52: b5 cf 42              st b32 D[$r12+0x108] $r15
00007c55: df 1e ed 01 a6        mov $r15 0xa601ed1e
00007c5a: b5 cf 43              st b32 D[$r12+0x10c] $r15
00007c5d: df a4 90 27 82        mov $r15 0x822790a4
00007c62: b5 cf 44              st b32 D[$r12+0x110] $r15
00007c65: df f2 ca 50 cd        mov $r15 0xcd50caf2
00007c6a: b5 cf 45              st b32 D[$r12+0x114] $r15
00007c6d: df 06 ac e4 cf        mov $r15 0xcfe4ac06
00007c72: b5 cf 46              st b32 D[$r12+0x118] $r15
00007c75: df 8f e3 c4 36        mov $r15 0x36c4e38f
00007c7a: b5 cf 47              st b32 D[$r12+0x11c] $r15
00007c7d: df 02 bb 08 03        mov $r15 0x308bb02
00007c82: b5 cf 48              st b32 D[$r12+0x120] $r15
00007c85: df c1 8c ed 63        mov $r15 0x63ed8cc1
00007c8a: b5 cf 49              st b32 D[$r12+0x124] $r15
00007c8d: df 9a de 15 0f        mov $r15 0xf15de9a
00007c92: b5 cf 4a              st b32 D[$r12+0x128] $r15
00007c95: df 01 95 03 b7        mov $r15 0xb7039501
00007c9a: b5 cf 4b              st b32 D[$r12+0x12c] $r15
00007c9d: df 5e a3 74 b1        mov $r15 0xb174a35e
00007ca2: b5 cf 4c              st b32 D[$r12+0x130] $r15
00007ca5: df 86 2e bc f3        mov $r15 0xf3bc2e86
00007caa: b5 cf 4d              st b32 D[$r12+0x134] $r15
00007cad: df a5 a8 cf df        mov $r15 0xdfcfa8a5
00007cb2: b5 cf 4e              st b32 D[$r12+0x138] $r15
00007cb5: df 59 58 02 c4        mov $r15 0xc4025859
00007cba: b5 cf 4f              st b32 D[$r12+0x13c] $r15
00007cbd: df 22 06 27 fb        mov $r15 0xfb270622
00007cc2: b5 cf 50              st b32 D[$r12+0x140] $r15
00007cc5: df 69 44 27 86        mov $r15 0x86274469
00007cca: b5 cf 51              st b32 D[$r12+0x144] $r15
00007ccd: df bd ef f9 76        mov $r15 0x76f9efbd
00007cd2: b5 cf 52              st b32 D[$r12+0x148] $r15
00007cd5: 8f 4c aa 19           mov $r15 0x19aa4c
00007cd9: b5 cf 53              st b32 D[$r12+0x14c] $r15
00007cdc: df 3b 32 50 08        mov $r15 0x850323b
00007ce1: b5 cf 58              st b32 D[$r12+0x160] $r15
00007ce4: df 47 33 db f0        mov $r15 0xf0db3347
00007ce9: b5 cf 59              st b32 D[$r12+0x164] $r15
00007cec: df 6b d9 f8 47        mov $r15 0x47f8d96b
00007cf1: b5 cf 5a              st b32 D[$r12+0x168] $r15
00007cf4: df f0 bf ad 46        mov $r15 0x46adbff0
00007cf9: b5 cf 5b              st b32 D[$r12+0x16c] $r15
00007cfc: df e6 c1 ee 87        mov $r15 0x87eec1e6
00007d01: b5 cf 5c              st b32 D[$r12+0x170] $r15
00007d04: df 2b e0 d1 ba        mov $r15 0xbad1e02b
00007d09: b5 cf 54              st b32 D[$r12+0x150] $r15
00007d0c: df db 54 57 a1        mov $r15 0xa15754db
00007d11: b5 cf 55              st b32 D[$r12+0x154] $r15
00007d14: df 3d a5 40 d6        mov $r15 0xd640a53d
00007d19: b5 cf 56              st b32 D[$r12+0x158] $r15
00007d1c: df b5 2f 93 ad        mov $r15 0xad932fb5
00007d21: b5 cf 57              st b32 D[$r12+0x15c] $r15
00007d24: df b4 b6 35 9c        mov $r15 0x9c35b6b4
00007d29: b5 cf 5d              st b32 D[$r12+0x174] $r15
00007d2c: df 48 02 11 3e        mov $r15 0x3e110248
00007d31: b5 c9 60              st b32 D[$r12+0x180] $r9
00007d34: b5 cf 5e              st b32 D[$r12+0x178] $r15
00007d37: b5 c9 61              st b32 D[$r12+0x184] $r9
00007d3a: df c2 80 78 33        mov $r15 0x337880c2
00007d3f: b5 c9 62              st b32 D[$r12+0x188] $r9
00007d42: b5 cf 5f              st b32 D[$r12+0x17c] $r15
00007d45: b5 c9 63              st b32 D[$r12+0x18c] $r9
00007d48: b5 c9 64              st b32 D[$r12+0x190] $r9
00007d4b: b5 c9 65              st b32 D[$r12+0x194] $r9
00007d4e: b5 c9 66              st b32 D[$r12+0x198] $r9
00007d51: b5 c9 67              st b32 D[$r12+0x19c] $r9
00007d54: b5 c9 68              st b32 D[$r12+0x1a0] $r9
00007d57: b5 c9 69              st b32 D[$r12+0x1a4] $r9
00007d5a: b5 c9 6a              st b32 D[$r12+0x1a8] $r9
00007d5d: b5 c9 6b              st b32 D[$r12+0x1ac] $r9
00007d60: b5 c9 6c              st b32 D[$r12+0x1b0] $r9
00007d63: b5 c9 6d              st b32 D[$r12+0x1b4] $r9
00007d66: b5 c9 6e              st b32 D[$r12+0x1b8] $r9
00007d69: b5 c9 6f              st b32 D[$r12+0x1bc] $r9
00007d6c: b5 c9 70              st b32 D[$r12+0x1c0] $r9
00007d6f: b5 c9 71              st b32 D[$r12+0x1c4] $r9
00007d72: b5 c9 72              st b32 D[$r12+0x1c8] $r9
00007d75: b5 c9 73              st b32 D[$r12+0x1cc] $r9
00007d78: b5 c9 74              st b32 D[$r12+0x1d0] $r9
00007d7b: b5 c9 75              st b32 D[$r12+0x1d4] $r9
00007d7e: df 7a 4a 1c c4        mov $r15 0xc41c4a7a
00007d83: b5 c9 7f              st b32 D[$r12+0x1fc] $r9
00007d86: b5 c9 76              st b32 D[$r12+0x1d8] $r9
00007d89: b5 c9 77              st b32 D[$r12+0x1dc] $r9
00007d8c: b5 c9 78              st b32 D[$r12+0x1e0] $r9
00007d8f: b5 c9 79              st b32 D[$r12+0x1e4] $r9
00007d92: b5 c9 7a              st b32 D[$r12+0x1e8] $r9
00007d95: b5 c9 7b              st b32 D[$r12+0x1ec] $r9
00007d98: b5 c9 7c              st b32 D[$r12+0x1f0] $r9
00007d9b: b5 c9 7d              st b32 D[$r12+0x1f4] $r9
00007d9e: b5 c9 7e              st b32 D[$r12+0x1f8] $r9
00007da1: a0 df                 st b32 D[$r13] $r15
00007da3: df f4 7f f1 00        mov $r15 0xf17ff4
00007da8: b5 df 01              st b32 D[$r13+0x4] $r15
00007dab: df ed 9a 1d fd        mov $r15 0xfd1d9aed
00007db0: b5 df 02              st b32 D[$r13+0x8] $r15
00007db3: df 58 ad ae 24        mov $r15 0x24aead58
00007db8: b5 df 03              st b32 D[$r13+0xc] $r15
00007dbb: df fd 36 2d fb        mov $r15 0xfb2d36fd
00007dc0: b5 df 04              st b32 D[$r13+0x10] $r15
00007dc3: df 54 79 c1 d7        mov $r15 0xd7c17954
00007dc8: b5 df 05              st b32 D[$r13+0x14] $r15
00007dcb: df f5 8f cf b3        mov $r15 0xb3cf8ff5
00007dd0: b5 df 06              st b32 D[$r13+0x18] $r15
00007dd3: df 60 89 87 af        mov $r15 0xaf878960
00007dd8: b5 df 07              st b32 D[$r13+0x1c] $r15
00007ddb: df ed 0d 8a 10        mov $r15 0x108a0ded
00007de0: b5 df 08              st b32 D[$r13+0x20] $r15
00007de3: df 6c f2 28 8c        mov $r15 0x8c28f26c
00007de8: b5 df 09              st b32 D[$r13+0x24] $r15
00007deb: df b1 7a 27 e1        mov $r15 0xe1277ab1
00007df0: b5 df 0a              st b32 D[$r13+0x28] $r15
00007df3: df ef 44 56 c2        mov $r15 0xc25644ef
00007df8: b5 df 0b              st b32 D[$r13+0x2c] $r15
00007dfb: df f5 0f ed d9        mov $r15 0xd9ed0ff5
00007e00: b5 df 0c              st b32 D[$r13+0x30] $r15
00007e03: df d2 7e 9b 4a        mov $r15 0x4a9b7ed2
00007e08: b5 df 0d              st b32 D[$r13+0x34] $r15
00007e0b: df f1 14 3c 3f        mov $r15 0x3f3c14f1
00007e10: b5 df 0e              st b32 D[$r13+0x38] $r15
00007e13: df 08 6d 29 ca        mov $r15 0xca296d08
00007e18: b5 df 0f              st b32 D[$r13+0x3c] $r15
00007e1b: df 72 7b 2f d6        mov $r15 0xd62f7b72
00007e20: b5 df 10              st b32 D[$r13+0x40] $r15
00007e23: df 04 2e bb 30        mov $r15 0x30bb2e04
00007e28: b5 df 11              st b32 D[$r13+0x44] $r15
00007e2b: df 3a 0a ae fd        mov $r15 0xfdae0a3a
00007e30: b5 df 12              st b32 D[$r13+0x48] $r15
00007e33: df 07 41 74 a3        mov $r15 0xa3744107
00007e38: b5 df 13              st b32 D[$r13+0x4c] $r15
00007e3b: df 18 00 d4 b1        mov $r15 0xb1d40018
00007e40: b5 df 14              st b32 D[$r13+0x50] $r15
00007e43: df 74 c4 2a d6        mov $r15 0xd62ac474
00007e48: b5 df 15              st b32 D[$r13+0x54] $r15
00007e4b: df 1d 89 c6 18        mov $r15 0x18c6891d
00007e50: b5 df 16              st b32 D[$r13+0x58] $r15
00007e53: df 2a cb ea 3f        mov $r15 0x3feacb2a
00007e58: b5 df 17              st b32 D[$r13+0x5c] $r15
00007e5b: df 88 8e f4 66        mov $r15 0x66f48e88
00007e60: b5 df 18              st b32 D[$r13+0x60] $r15
00007e63: df b6 24 1e a1        mov $r15 0xa11e24b6
00007e68: b5 df 19              st b32 D[$r13+0x64] $r15
00007e6b: df fa 2f d3 47        mov $r15 0x47d32ffa
00007e70: b5 df 1a              st b32 D[$r13+0x68] $r15
00007e73: df de 04 bc 9a        mov $r15 0x9abc04de
00007e78: b5 df 1b              st b32 D[$r13+0x6c] $r15
00007e7b: df e7 5f 9c 63        mov $r15 0x639c5fe7
00007e80: b5 df 1c              st b32 D[$r13+0x70] $r15
00007e83: df 7e e5 62 4f        mov $r15 0x4f62e57e
00007e88: b5 df 1d              st b32 D[$r13+0x74] $r15
00007e8b: df e7 9c d5 1b        mov $r15 0x1bd59ce7
00007e90: b5 df 1e              st b32 D[$r13+0x78] $r15
00007e93: df 9e 92 4f 82        mov $r15 0x824f929e
00007e98: b5 df 1f              st b32 D[$r13+0x7c] $r15
00007e9b: df 08 6d 88 86        mov $r15 0x86886d08
00007ea0: b5 df 20              st b32 D[$r13+0x80] $r15
00007ea3: df 0a f6 5c 9f        mov $r15 0x9f5cf60a
00007ea8: b5 df 21              st b32 D[$r13+0x84] $r15
00007eab: df fc c9 99 f3        mov $r15 0xf399c9fc
00007eb0: b5 df 22              st b32 D[$r13+0x88] $r15
00007eb3: df 9f 8e c2 ed        mov $r15 0xedc28e9f
00007eb8: b5 df 23              st b32 D[$r13+0x8c] $r15
00007ebb: df da 1b 4b 84        mov $r15 0x844b1bda
00007ec0: b5 df 24              st b32 D[$r13+0x90] $r15
00007ec3: df 18 c4 46 ff        mov $r15 0xff46c418
00007ec8: b5 df 25              st b32 D[$r13+0x94] $r15
00007ecb: df 6f 7e ad b9        mov $r15 0xb9ad7e6f
00007ed0: b5 df 26              st b32 D[$r13+0x98] $r15
00007ed3: df 3a 51 d6 7c        mov $r15 0x7cd6513a
00007ed8: b5 df 27              st b32 D[$r13+0x9c] $r15
00007edb: df 29 d3 32 69        mov $r15 0x6932d329
00007ee0: b5 df 28              st b32 D[$r13+0xa0] $r15
00007ee3: df 2d 0a fe 1c        mov $r15 0x1cfe0a2d
00007ee8: b5 df 29              st b32 D[$r13+0xa4] $r15
00007eeb: df d2 01 f0 79        mov $r15 0x79f001d2
00007ef0: b5 df 2a              st b32 D[$r13+0xa8] $r15
00007ef3: df a4 98 02 16        mov $r15 0x160298a4
00007ef8: b5 df 2b              st b32 D[$r13+0xac] $r15
00007efb: df 60 ab 19 6b        mov $r15 0x6b19ab60
00007f00: b5 df 2c              st b32 D[$r13+0xb0] $r15
00007f03: df e6 5c fa a6        mov $r15 0xa6fa5ce6
00007f08: b5 df 2d              st b32 D[$r13+0xb4] $r15
00007f0b: df c9 bf 54 40        mov $r15 0x4054bfc9
00007f10: b5 df 2e              st b32 D[$r13+0xb8] $r15
00007f13: df 7c 17 c8 ee        mov $r15 0xeec8177c
00007f18: b5 df 2f              st b32 D[$r13+0xbc] $r15
00007f1b: 8f 02 16 0f           mov $r15 0xf1602
00007f1f: b5 df 30              st b32 D[$r13+0xc0] $r15
00007f22: df 2d be 2c dc        mov $r15 0xdc2cbe2d
00007f27: b5 df 31              st b32 D[$r13+0xc4] $r15
00007f2a: df 92 5c 03 0a        mov $r15 0xa035c92
00007f2f: b5 df 32              st b32 D[$r13+0xc8] $r15
00007f32: df b2 72 3b 5e        mov $r15 0x5e3b72b2
00007f37: b5 df 33              st b32 D[$r13+0xcc] $r15
00007f3a: df fd 65 f9 c4        mov $r15 0xc4f965fd
00007f3f: b5 df 34              st b32 D[$r13+0xd0] $r15
00007f42: df 62 f2 0b 0f        mov $r15 0xf0bf262
00007f47: b5 df 35              st b32 D[$r13+0xd4] $r15
00007f4a: df 0e ef 8b f6        mov $r15 0xf68bef0e
00007f4f: b5 df 36              st b32 D[$r13+0xd8] $r15
00007f52: df 39 68 1e f2        mov $r15 0xf21e6839
00007f57: b5 df 37              st b32 D[$r13+0xdc] $r15
00007f5a: df 17 7d 57 81        mov $r15 0x81577d17
00007f5f: b5 df 38              st b32 D[$r13+0xe0] $r15
00007f62: df f3 2e 70 97        mov $r15 0x97702ef3
00007f67: b5 df 39              st b32 D[$r13+0xe4] $r15
00007f6a: df 77 74 4c 65        mov $r15 0x654c7477
00007f6f: b5 df 3a              st b32 D[$r13+0xe8] $r15
00007f72: df 4e f3 93 9a        mov $r15 0x9a93f34e
00007f77: b5 df 3b              st b32 D[$r13+0xec] $r15
00007f7a: df e5 58 5c e9        mov $r15 0xe95c58e5
00007f7f: b5 df 3c              st b32 D[$r13+0xf0] $r15
00007f82: df 03 74 4d bb        mov $r15 0xbb4d7403
00007f87: b5 df 3d              st b32 D[$r13+0xf4] $r15
00007f8a: df e6 69 4f 5b        mov $r15 0x5b4f69e6
00007f8f: b5 df 3e              st b32 D[$r13+0xf8] $r15
00007f92: df ce c2 0e 8a        mov $r15 0x8a0ec2ce
00007f97: b5 df 3f              st b32 D[$r13+0xfc] $r15
00007f9a: df 8c 12 6e 46        mov $r15 0x466e128c
00007f9f: b5 df 40              st b32 D[$r13+0x100] $r15
00007fa2: df ca c4 4e 79        mov $r15 0x794ec4ca
00007fa7: b5 df 41              st b32 D[$r13+0x104] $r15
00007faa: df 6e 83 5d 54        mov $r15 0x545d836e
00007faf: b5 df 42              st b32 D[$r13+0x108] $r15
00007fb2: df b6 d7 3e 5e        mov $r15 0x5e3ed7b6
00007fb7: b5 df 43              st b32 D[$r13+0x10c] $r15
00007fba: df f4 44 c4 3d        mov $r15 0x3dc444f4
00007fbf: b5 df 44              st b32 D[$r13+0x110] $r15
00007fc2: df 1e 20 ef 6d        mov $r15 0x6def201e
00007fc7: b5 df 45              st b32 D[$r13+0x114] $r15
00007fca: df 07 45 7f b5        mov $r15 0xb57f4507
00007fcf: b5 df 46              st b32 D[$r13+0x118] $r15
00007fd2: df 9f 56 a4 40        mov $r15 0x40a4569f
00007fd7: b5 df 47              st b32 D[$r13+0x11c] $r15
00007fda: df d9 45 ab ba        mov $r15 0xbaab45d9
00007fdf: b5 df 48              st b32 D[$r13+0x120] $r15
00007fe2: df d7 df 7f 2b        mov $r15 0x2b7fdfd7
00007fe7: b5 df 49              st b32 D[$r13+0x124] $r15
00007fea: df 09 b7 07 ad        mov $r15 0xad07b709
00007fef: b5 df 4a              st b32 D[$r13+0x128] $r15
00007ff2: df ff 7d 0d 15        mov $r15 0x150d7dff
00007ff7: b5 df 4b              st b32 D[$r13+0x12c] $r15
00007ffa: df f7 27 ed 02        mov $r15 0x2ed27f7
00007fff: b5 df 4c              st b32 D[$r13+0x130] $r15
00008002: df 95 53 80 6d        mov $r15 0x6d805395
00008007: b5 df 4d              st b32 D[$r13+0x134] $r15
0000800a: df 06 58 27 31        mov $r15 0x31275806
0000800f: b5 df 4e              st b32 D[$r13+0x138] $r15
00008012: df 5e e8 0c 2c        mov $r15 0x2c0ce85e
00008017: b5 df 4f              st b32 D[$r13+0x13c] $r15
0000801a: df 94 b4 5b 8c        mov $r15 0x8c5bb494
0000801f: b5 df 50              st b32 D[$r13+0x140] $r15
00008022: df cc 47 61 9e        mov $r15 0x9e6147cc
00008027: b5 df 51              st b32 D[$r13+0x144] $r15
0000802a: df 43 b4 20 77        mov $r15 0x7720b443
0000802f: b5 df 52              st b32 D[$r13+0x148] $r15
00008032: df a5 d0 05 f7        mov $r15 0xf705d0a5
00008037: b5 df 53              st b32 D[$r13+0x14c] $r15
0000803a: df c9 e3 83 2f        mov $r15 0x2f83e3c9
0000803f: b5 df 54              st b32 D[$r13+0x150] $r15
00008042: df 45 dc 7c 12        mov $r15 0x127cdc45
00008047: b5 df 55              st b32 D[$r13+0x154] $r15
0000804a: df 76 91 4b cd        mov $r15 0xcd4b9176
0000804f: b5 df 56              st b32 D[$r13+0x158] $r15
00008052: df a8 b1 81 7f        mov $r15 0x7f81b1a8
00008057: b5 df 57              st b32 D[$r13+0x15c] $r15
0000805a: df 49 5a b7 19        mov $r15 0x19b75a49
0000805f: b5 df 58              st b32 D[$r13+0x160] $r15
00008062: df f4 6c 5f f8        mov $r15 0xf85f6cf4
00008067: b5 df 59              st b32 D[$r13+0x164] $r15
0000806a: df 7e c2 f6 5e        mov $r15 0x5ef6c27e
0000806f: b5 df 5a              st b32 D[$r13+0x168] $r15
00008072: df 0d 9f aa 6f        mov $r15 0x6faa9f0d
00008077: b5 df 5b              st b32 D[$r13+0x16c] $r15
0000807a: df 6e 41 d5 4a        mov $r15 0x4ad5416e
0000807f: b5 df 5c              st b32 D[$r13+0x170] $r15
00008082: df bb 6c 59 c3        mov $r15 0xc3596cbb
00008087: b5 df 5d              st b32 D[$r13+0x174] $r15
0000808a: df 11 67 d3 22        mov $r15 0x22d36711
0000808f: b5 d9 60              st b32 D[$r13+0x180] $r9
00008092: b5 df 5e              st b32 D[$r13+0x178] $r15
00008095: b5 d9 61              st b32 D[$r13+0x184] $r9
00008098: b5 d9 62              st b32 D[$r13+0x188] $r9
0000809b: b5 d9 63              st b32 D[$r13+0x18c] $r9
0000809e: b5 d9 64              st b32 D[$r13+0x190] $r9
000080a1: b5 d9 65              st b32 D[$r13+0x194] $r9
000080a4: b5 d9 66              st b32 D[$r13+0x198] $r9
000080a7: b5 d9 67              st b32 D[$r13+0x19c] $r9
000080aa: b5 d9 68              st b32 D[$r13+0x1a0] $r9
000080ad: b5 d9 69              st b32 D[$r13+0x1a4] $r9
000080b0: b5 d9 6a              st b32 D[$r13+0x1a8] $r9
000080b3: b5 d9 6b              st b32 D[$r13+0x1ac] $r9
000080b6: b5 d9 6c              st b32 D[$r13+0x1b0] $r9
000080b9: b5 d9 6d              st b32 D[$r13+0x1b4] $r9
000080bc: b5 d9 6e              st b32 D[$r13+0x1b8] $r9
000080bf: b5 d9 6f              st b32 D[$r13+0x1bc] $r9
000080c2: b5 d9 70              st b32 D[$r13+0x1c0] $r9
000080c5: b5 d9 71              st b32 D[$r13+0x1c4] $r9
000080c8: b5 d9 72              st b32 D[$r13+0x1c8] $r9
000080cb: b5 d9 73              st b32 D[$r13+0x1cc] $r9
000080ce: b5 d9 74              st b32 D[$r13+0x1d0] $r9
000080d1: b5 d9 75              st b32 D[$r13+0x1d4] $r9
000080d4: b5 d9 76              st b32 D[$r13+0x1d8] $r9
000080d7: b5 d9 77              st b32 D[$r13+0x1dc] $r9
000080da: b5 d9 78              st b32 D[$r13+0x1e0] $r9
000080dd: b5 d9 79              st b32 D[$r13+0x1e4] $r9
000080e0: b5 d9 7a              st b32 D[$r13+0x1e8] $r9
000080e3: b5 d9 7b              st b32 D[$r13+0x1ec] $r9
000080e6: b5 d9 7c              st b32 D[$r13+0x1f0] $r9
000080e9: df a9 32 80 53        mov $r15 0x538032a9
000080ee: b5 df 5f              st b32 D[$r13+0x17c] $r15
000080f1: b5 d9 7d              st b32 D[$r13+0x1f4] $r9
000080f4: bd a4                 clear b32 $r10
000080f6: b5 d9 7f              st b32 D[$r13+0x1fc] $r9
000080f9: b5 d9 7e              st b32 D[$r13+0x1f8] $r9
000080fc: 3e 02 81 00           lbra 0x8102
00008100: 0a 1c               B mov $r10 0x1c
00008102: fe 49 01            B mov $r9 $sp
00008105: bf 9f                 ld b32 $r15 D[$r9]
00008107: 89 40 61 00           mov $r9 0x6140
0000810b: bf 99                 ld b32 $r9 D[$r9]
0000810d: a6 f9                 cmp b32 $r15 $r9
0000810f: f4 0b 07              bra e 0x8116
00008112: 7e 1b 81 00           lcall 0x811b
00008116: f4 30 04            B add $sp 0x4
00008119: f8 00                 ret

0000811b: 8f 40 61 00        C  mov $r15 0x6140
0000811f: bf ff                 ld b32 $r15 D[$r15]
00008121: f4 30 fc              add $sp -0x4
00008124: fe 49 01              mov $r9 $sp
00008127: a0 9f                 st b32 D[$r9] $r15
00008129: 0f 47                 mov $r15 0x47
0000812b: 49 00 10              mov $r9 0x1000
0000812e: f7 9f 00              iowrs I[$r9] $r15
00008131: 3e 31 81 00         B lbra 0x8131

00008135: 8f 40 61 00        C  mov $r15 0x6140
00008139: bf ff                 ld b32 $r15 D[$r15]
0000813b: f4 30 fc              add $sp -0x4
0000813e: 8e 00 01 01           mov $r14 0x10100
00008142: fe 49 01              mov $r9 $sp
00008145: a0 9f                 st b32 D[$r9] $r15
00008147: ce ef 00              iords $r15 I[$r14]
0000814a: 89 00 91 00           mov $r9 0x9100
0000814e: ce 99 00              iords $r9 I[$r9]
00008151: b6 95 1f              shr b32 $r9 0x1f
00008154: b3 94 01 08           bra b32 $r9 0x1 ne 0x815c
00008158: 3e 58 81 00         B lbra 0x8158
0000815c: e5 f9 01 01         B or $r9 $r15 0x101
00008160: f7 e9 00              iowrs I[$r14] $r9
00008163: 8f 00 91 00           mov $r15 0x9100
00008167: ce f9 00              iords $r9 I[$r15]
0000816a: b6 95 1f              shr b32 $r9 0x1f
0000816d: b3 94 01 14           bra b32 $r9 0x1 ne 0x8181
00008171: 3e 71 81 00         B lbra 0x8171
00008175: 90 ff 01            B add b32 $r15 $r15 0x1
00008178: b3 fe 00 04 11        bra b32 $r15 0x400 ne 0x8189
0000817d: 3e 7d 81 00         B lbra 0x817d
00008181: b2 fc               B mov b32 $r12 $r15
00008183: 8d 00 01 01           mov $r13 0x10100
00008187: bd f4                 clear b32 $r15
00008189: ce de 00            B iords $r14 I[$r13]
0000818c: ce c9 00              iords $r9 I[$r12]
0000818f: b6 95 1f              shr b32 $r9 0x1f
00008192: b3 94 01 08           bra b32 $r9 0x1 ne 0x819a
00008196: 3e 96 81 00         B lbra 0x8196
0000819a: e4 e9 00 01         B and $r9 $r14 0x100
0000819e: f4 1b d7              bra ne 0x8175
000081a1: fe a9 01              mov $r9 $s10
000081a4: 8f 00 00 08           mov $r15 0x80000
000081a8: fd 9f 05              or $r9 $r15
000081ab: fe 9a 00              mov $s10 $r9
000081ae: f5 3c 00 c0           ??? 0xc000 [unknown: 00 3c 00 00] [unknown instruction]
000081b2: f5 3c 00 ac           ??? 0xac00 [unknown: 00 3c 00 00] [unknown instruction]
000081b6: f5 3c 01 c0           ??? 0xc001 [unknown: 00 3c 00 00] [unknown instruction]
000081ba: f5 3c 11 ac           ??? 0xac11 [unknown: 00 3c 00 00] [unknown instruction]
000081be: f5 3c 02 c0           ??? 0xc002 [unknown: 00 3c 00 00] [unknown instruction]
000081c2: f5 3c 22 ac           ??? 0xac22 [unknown: 00 3c 00 00] [unknown instruction]
000081c6: f5 3c 03 c0           ??? 0xc003 [unknown: 00 3c 00 00] [unknown instruction]
000081ca: f5 3c 33 ac           ??? 0xac33 [unknown: 00 3c 00 00] [unknown instruction]
000081ce: f5 3c 04 c0           ??? 0xc004 [unknown: 00 3c 00 00] [unknown instruction]
000081d2: f5 3c 44 ac           ??? 0xac44 [unknown: 00 3c 00 00] [unknown instruction]
000081d6: f5 3c 05 c0           ??? 0xc005 [unknown: 00 3c 00 00] [unknown instruction]
000081da: f5 3c 55 ac           ??? 0xac55 [unknown: 00 3c 00 00] [unknown instruction]
000081de: f5 3c 06 c0           ??? 0xc006 [unknown: 00 3c 00 00] [unknown instruction]
000081e2: f5 3c 66 ac           ??? 0xac66 [unknown: 00 3c 00 00] [unknown instruction]
000081e6: f5 3c 07 c0           ??? 0xc007 [unknown: 00 3c 00 00] [unknown instruction]
000081ea: f5 3c 77 ac           ??? 0xac77 [unknown: 00 3c 00 00] [unknown instruction]
000081ee: 8e 00 f1 00           mov $r14 0xf100
000081f2: ce ef 00              iords $r15 I[$r14]
000081f5: 89 00 91 00           mov $r9 0x9100
000081f9: ce 99 00              iords $r9 I[$r9]
000081fc: b6 95 1f              shr b32 $r9 0x1f
000081ff: b3 94 01 08           bra b32 $r9 0x1 ne 0x8207
00008203: 3e 03 82 00         B lbra 0x8203
00008207: c5 f9 70            B or $r9 $r15 0x70
0000820a: f7 e9 00              iowrs I[$r14] $r9
0000820d: 89 00 91 00           mov $r9 0x9100
00008211: ce 99 00              iords $r9 I[$r9]
00008214: b6 95 1f              shr b32 $r9 0x1f
00008217: b3 94 01 08           bra b32 $r9 0x1 ne 0x821f
0000821b: 3e 1b 82 00         B lbra 0x821b
0000821f: bd 94               B clear b32 $r9
00008221: bd e4                 clear b32 $r14
00008223: 8f 00 00 01           mov $r15 0x10000
00008227: a0 9e               B st b32 D[$r9] $r14
00008229: 90 99 04              add b32 $r9 $r9 0x4
0000822c: a6 9f                 cmp b32 $r9 $r15
0000822e: f4 1b f9              bra ne 0x8227
00008231: bd 04                 clear b32 $r0
00008233: bd 14                 clear b32 $r1
00008235: bd 24                 clear b32 $r2
00008237: bd 34                 clear b32 $r3
00008239: bd 44                 clear b32 $r4
0000823b: bd 54                 clear b32 $r5
0000823d: bd 64                 clear b32 $r6
0000823f: bd 74                 clear b32 $r7
00008241: bd 84                 clear b32 $r8
00008243: bd 94                 clear b32 $r9
00008245: bd a4                 clear b32 $r10
00008247: bd b4                 clear b32 $r11
00008249: bd c4                 clear b32 $r12
0000824b: bd d4                 clear b32 $r13
0000824d: bd e4                 clear b32 $r14
0000824f: bd f4                 clear b32 $r15
00008251: f8 02                 exit
00008253: fe 49 01              mov $r9 $sp
00008256: bf 9f                 ld b32 $r15 D[$r9]
00008258: 89 40 61 00           mov $r9 0x6140
0000825c: bf 99                 ld b32 $r9 D[$r9]
0000825e: a6 f9                 cmp b32 $r15 $r9
00008260: f4 0b 07              bra e 0x8267
00008263: 7e 1b 81 00           lcall 0x811b
00008267: f4 30 04            B add $sp 0x4
0000826a: f8 00                 ret

0000826c: 8f 40 61 00        C  mov $r15 0x6140
00008270: bf ff                 ld b32 $r15 D[$r15]
00008272: f4 30 fc              add $sp -0x4
00008275: fe 49 01              mov $r9 $sp
00008278: b2 ad                 mov b32 $r13 $r10
0000827a: a0 9f                 st b32 D[$r9] $r15
0000827c: 0a ff                 mov $r10 -0x1
0000827e: b3 c0 00 1c           bra b32 $r12 0x0 e 0x829a
00008282: 3d a4                 clear b8 $r10
00008284: bd e4                 clear b32 $r14
00008286: 3c be 98            B ld b8 $r9 D[$r11+$r14]
00008289: 3c de f8              ld b8 $r15 D[$r13+$r14]
0000828c: 90 ee 01              add b32 $r14 $r14 0x1
0000828f: fd 9f 06              xor $r9 $r15
00008292: fd a9 05              or $r10 $r9
00008295: a6 ce                 cmp b32 $r12 $r14
00008297: f4 1b ef              bra ne 0x8286
0000829a: fe 49 01            B mov $r9 $sp
0000829d: bf 9f                 ld b32 $r15 D[$r9]
0000829f: 89 40 61 00           mov $r9 0x6140
000082a3: bf 99                 ld b32 $r9 D[$r9]
000082a5: a6 f9                 cmp b32 $r15 $r9
000082a7: f4 0b 07              bra e 0x82ae
000082aa: 7e 1b 81 00           lcall 0x811b
000082ae: f4 30 04            B add $sp 0x4
000082b1: f8 00                 ret
000082b3: 8f 40 61 00           mov $r15 0x6140
000082b7: bf ff                 ld b32 $r15 D[$r15]
000082b9: f4 30 fc              add $sp -0x4
000082bc: fe 49 01              mov $r9 $sp
000082bf: a0 9f                 st b32 D[$r9] $r15
000082c1: b3 a0 00 15           bra b32 $r10 0x0 e 0x82d6
000082c5: bd 94                 clear b32 $r9
000082c7: 3e d1 82 00           lbra 0x82d1
000082cb: 3c ac 99            B st b8 D[$r10+$r9] $r12
000082ce: 90 99 01              add b32 $r9 $r9 0x1
000082d1: a6 9b               B cmp b32 $r9 $r11
000082d3: f4 08 f8              bra b 0x82cb
000082d6: fe 49 01            B mov $r9 $sp
000082d9: bf 9f                 ld b32 $r15 D[$r9]
000082db: 89 40 61 00           mov $r9 0x6140
000082df: bf 99                 ld b32 $r9 D[$r9]
000082e1: a6 f9                 cmp b32 $r15 $r9
000082e3: f4 0b 07              bra e 0x82ea
000082e6: 7e 1b 81 00           lcall 0x811b
000082ea: f4 30 04            B add $sp 0x4
000082ed: f8 00                 ret

000082ef: f4 30 f0           C  add $sp -0x10
000082f2: 8f 40 61 00           mov $r15 0x6140
000082f6: f9 02                 mpush $r0
000082f8: bf ff                 ld b32 $r15 D[$r15]
000082fa: fe 49 01              mov $r9 $sp
000082fd: 90 99 10              add b32 $r9 $r9 0x10
00008300: a0 9f                 st b32 D[$r9] $r15
00008302: df 01 11 11 11        mov $r15 0x11111101
00008307: 89 00 20 01           mov $r9 0x12000
0000830b: f7 9f 00              iowrs I[$r9] $r15
0000830e: 89 00 91 00           mov $r9 0x9100
00008312: ce 99 00              iords $r9 I[$r9]
00008315: b6 95 1f              shr b32 $r9 0x1f
00008318: b3 94 01 08           bra b32 $r9 0x1 ne 0x8320
0000831c: 3e 1c 83 00         B lbra 0x831c
00008320: 4f 11 01            B mov $r15 0x111
00008323: 89 00 24 01           mov $r9 0x12400
00008327: f7 9f 00              iowrs I[$r9] $r15
0000832a: 89 00 91 00           mov $r9 0x9100
0000832e: ce 99 00              iords $r9 I[$r9]
00008331: b6 95 1f              shr b32 $r9 0x1f
00008334: b3 94 01 08           bra b32 $r9 0x1 ne 0x833c
00008338: 3e 38 83 00         B lbra 0x8338
0000833c: df 11 11 11 11      B mov $r15 0x11111111
00008341: 89 00 26 01           mov $r9 0x12600
00008345: f7 9f 00              iowrs I[$r9] $r15
00008348: 89 00 91 00           mov $r9 0x9100
0000834c: ce 99 00              iords $r9 I[$r9]
0000834f: b6 95 1f              shr b32 $r9 0x1f
00008352: b3 94 01 08           bra b32 $r9 0x1 ne 0x835a
00008356: 3e 56 83 00         B lbra 0x8356
0000835a: 8f 00 11 01         B mov $r15 0x11100
0000835e: 89 00 21 01           mov $r9 0x12100
00008362: f7 9f 00              iowrs I[$r9] $r15
00008365: 89 00 91 00           mov $r9 0x9100
00008369: ce 99 00              iords $r9 I[$r9]
0000836c: b6 95 1f              shr b32 $r9 0x1f
0000836f: b3 94 01 08           bra b32 $r9 0x1 ne 0x8377
00008373: 3e 73 83 00         B lbra 0x8373
00008377: bd 94               B clear b32 $r9
00008379: fe 4f 01              mov $r15 $sp
0000837c: 90 ff 08              add b32 $r15 $r15 0x8
0000837f: a0 f9                 st b32 D[$r15] $r9
00008381: 7e 9b 74 00           lcall 0x749b
00008385: fe 40 01              mov $r0 $sp
00008388: 0b 01                 mov $r11 0x1
0000838a: 90 00 04              add b32 $r0 $r0 0x4
0000838d: b2 0a                 mov b32 $r10 $r0
0000838f: 7e 28 0b 00           lcall 0xb28
00008393: b3 a0 00 0e           bra b32 $r10 0x0 e 0x83a1
00008397: 7e 87 1d 00           lcall 0x1d87
0000839b: f8 02                 exit
0000839d: 3e a9 83 00           lbra 0x83a9
000083a1: bf 00               B ld b32 $r0 D[$r0]
000083a3: 89 40 61 00           mov $r9 0x6140
000083a7: a0 90                 st b32 D[$r9] $r0
000083a9: 7e 34 71 00         B lcall 0x7134
000083ad: b3 a0 00 0a           bra b32 $r10 0x0 e 0x83b7
000083b1: 7e 87 1d 00           lcall 0x1d87
000083b5: f8 02                 exit
000083b7: 7e 0c 15 00         B lcall 0x150c
000083bb: b3 a0 00 0a           bra b32 $r10 0x0 e 0x83c5
000083bf: 7e 87 1d 00           lcall 0x1d87
000083c3: f8 02                 exit
000083c5: fe 4a 01            B mov $r10 $sp
000083c8: 90 aa 08              add b32 $r10 $r10 0x8
000083cb: 7e d2 70 00           lcall 0x70d2
000083cf: b3 a0 00 0a           bra b32 $r10 0x0 e 0x83d9
000083d3: 7e 87 1d 00           lcall 0x1d87
000083d7: f8 02                 exit
000083d9: fe 49 01            B mov $r9 $sp
000083dc: 90 99 08              add b32 $r9 $r9 0x8
000083df: bf 9a                 ld b32 $r10 D[$r9]
000083e1: 7e 6c 14 00           lcall 0x146c
000083e5: b3 a0 00 0a           bra b32 $r10 0x0 e 0x83ef
000083e9: 7e 87 1d 00           lcall 0x1d87
000083ed: f8 02                 exit
000083ef: 7e 7b 70 00         B lcall 0x707b
000083f3: b3 a0 00 0a           bra b32 $r10 0x0 e 0x83fd
000083f7: 7e 87 1d 00           lcall 0x1d87
000083fb: f8 02                 exit
000083fd: 7e be 14 00         B lcall 0x14be
00008401: b3 a0 00 0a           bra b32 $r10 0x0 e 0x840b
00008405: 7e 87 1d 00           lcall 0x1d87
00008409: f8 02                 exit
0000840b: fe 49 01            B mov $r9 $sp
0000840e: 90 99 08              add b32 $r9 $r9 0x8
00008411: bf 9a                 ld b32 $r10 D[$r9]
00008413: 7e ed 1c 00           lcall 0x1ced
00008417: b3 a0 00 0a           bra b32 $r10 0x0 e 0x8421
0000841b: 7e 87 1d 00           lcall 0x1d87
0000841f: f8 02                 exit
00008421: fe 49 01            B mov $r9 $sp
00008424: 3d f4                 clear b8 $r15
00008426: 90 99 0f              add b32 $r9 $r9 0xf
00008429: 0a 03                 mov $r10 0x3
0000842b: b2 9b                 mov b32 $r11 $r9
0000842d: 20 9f                 st b8 D[$r9] $r15
0000842f: 7e ed 0d 00           lcall 0xded
00008433: b3 a0 00 0a           bra b32 $r10 0x0 e 0x843d
00008437: 7e 87 1d 00           lcall 0x1d87
0000843b: f8 02                 exit
0000843d: 7e 47 15 00         B lcall 0x1547
00008441: 7e a5 84 00           lcall 0x84a5
00008445: fe 49 01              mov $r9 $sp
00008448: 90 99 0f              add b32 $r9 $r9 0xf
0000844b: 3f 9b                 ld b8 $r11 D[$r9]
0000844d: b2 a0                 mov b32 $r0 $r10
0000844f: 0a 03                 mov $r10 0x3
00008451: 7e 52 0d 00           lcall 0xd52
00008455: b3 04 00 0a           bra b32 $r0 0x0 ne 0x845f
00008459: b2 a0                 mov b32 $r0 $r10
0000845b: 3e 69 84 00           lbra 0x8469
0000845f: 0f ff               B mov $r15 -0x1
00008461: fe 49 01              mov $r9 $sp
00008464: 90 99 08              add b32 $r9 $r9 0x8
00008467: a0 9f                 st b32 D[$r9] $r15
00008469: fe 49 01            B mov $r9 $sp
0000846c: 90 99 08              add b32 $r9 $r9 0x8
0000846f: bf 9a                 ld b32 $r10 D[$r9]
00008471: 7e 86 1c 00           lcall 0x1c86
00008475: b3 04 00 06           bra b32 $r0 0x0 ne 0x847b
00008479: b2 a0                 mov b32 $r0 $r10
0000847b: b2 0a               B mov b32 $r10 $r0
0000847d: 7e 87 1d 00           lcall 0x1d87
00008481: b3 00 00 06           bra b32 $r0 0x0 e 0x8487
00008485: f8 02                 exit
00008487: 7e 35 81 00         B lcall 0x8135
0000848b: fe 49 01              mov $r9 $sp
0000848e: 90 99 10              add b32 $r9 $r9 0x10
00008491: bf 9f                 ld b32 $r15 D[$r9]
00008493: 89 40 61 00           mov $r9 0x6140
00008497: bf 99                 ld b32 $r9 D[$r9]
00008499: a6 f9                 cmp b32 $r15 $r9
0000849b: f4 0b 07              bra e 0x84a2
0000849e: 7e 1b 81 00           lcall 0x811b
000084a2: fb 05 10            B mpopaddret $r0 0x10

000084a5: f4 30 fc           C  add $sp -0x4
000084a8: 8f 40 61 00           mov $r15 0x6140
000084ac: f9 02                 mpush $r0
000084ae: bf ff                 ld b32 $r15 D[$r15]
000084b0: fe 49 01              mov $r9 $sp
000084b3: 90 99 04              add b32 $r9 $r9 0x4
000084b6: a0 9f                 st b32 D[$r9] $r15
000084b8: 7e cb 22 00           lcall 0x22cb
000084bc: b2 a0                 mov b32 $r0 $r10
000084be: b3 a0 00 0a           bra b32 $r10 0x0 e 0x84c8
000084c2: 3d a4                 clear b8 $r10
000084c4: 7e 9b 67 00           lcall 0x679b
000084c8: fe 49 01            B mov $r9 $sp
000084cb: 90 99 04              add b32 $r9 $r9 0x4
000084ce: bf 9f                 ld b32 $r15 D[$r9]
000084d0: 89 40 61 00           mov $r9 0x6140
000084d4: bf 99                 ld b32 $r9 D[$r9]
000084d6: b2 0a                 mov b32 $r10 $r0
000084d8: a6 f9                 cmp b32 $r15 $r9
000084da: f4 0b 07              bra e 0x84e1
000084dd: 7e 1b 81 00           lcall 0x811b
000084e1: fb 05 04            B mpopaddret $r0 0x4

000084e4: f4 30 fc           C  add $sp -0x4
000084e7: f9 42                 mpush $r4
000084e9: 83 40 61 00           mov $r3 0x6140
000084ed: bf 39                 ld b32 $r9 D[$r3]
000084ef: b2 c0                 mov b32 $r0 $r12
000084f1: 94 b1 02              shl b32 $r1 $r11 0x2
000084f4: b2 a4                 mov b32 $r4 $r10
000084f6: 0b 6c                 mov $r11 0x6c
000084f8: fe 42 01              mov $r2 $sp
000084fb: 90 22 14              add b32 $r2 $r2 0x14
000084fe: a0 29                 st b32 D[$r2] $r9
00008500: 7e 72 12 00           lcall 0x1272
00008504: 09 0f                 mov $r9 0xf
00008506: bb 91 04              shl b32 $r9 $r1
00008509: b9 99 00              not b32 $r9 $r9
0000850c: f0 04 0f              and $r0 0xf
0000850f: ff a9 c4              and $r12 $r10 $r9
00008512: bb 01 04              shl b32 $r0 $r1
00008515: b2 4a                 mov b32 $r10 $r4
00008517: fd c0 05              or $r12 $r0
0000851a: 0b 6c                 mov $r11 0x6c
0000851c: 7e 59 11 00           lcall 0x1159
00008520: bf 2f                 ld b32 $r15 D[$r2]
00008522: bf 39                 ld b32 $r9 D[$r3]
00008524: a6 f9                 cmp b32 $r15 $r9
00008526: f4 0b 07              bra e 0x852d
00008529: 7e 1b 81 00           lcall 0x811b
0000852d: fb 45 04            B mpopaddret $r4 0x4

00008530: f4 30 fc           C  add $sp -0x4
00008533: 89 40 61 00           mov $r9 0x6140
00008537: f9 12                 mpush $r1
00008539: bf 99                 ld b32 $r9 D[$r9]
0000853b: fe 4f 01              mov $r15 $sp
0000853e: 90 ff 08              add b32 $r15 $r15 0x8
00008541: 94 b0 02              shl b32 $r0 $r11 0x2
00008544: a0 f9                 st b32 D[$r15] $r9
00008546: b2 a1                 mov b32 $r1 $r10
00008548: 33 c0 00 1a           bra b8 $r12 0x0 e 0x8562
0000854c: b2 0b                 mov b32 $r11 $r0
0000854e: 7e 72 12 00           lcall 0x1272
00008552: 09 fc                 mov $r9 -0x4
00008554: b2 0b                 mov b32 $r11 $r0
00008556: ff a9 c4              and $r12 $r10 $r9
00008559: b2 1a                 mov b32 $r10 $r1
0000855b: f0 c5 04              or $r12 0x4
0000855e: 3e 74 85 00           lbra 0x8574
00008562: b2 0b               B mov b32 $r11 $r0
00008564: 7e 72 12 00           lcall 0x1272
00008568: 09 fc                 mov $r9 -0x4
0000856a: b2 0b                 mov b32 $r11 $r0
0000856c: ff a9 c4              and $r12 $r10 $r9
0000856f: b2 1a                 mov b32 $r10 $r1
00008571: f0 c5 05              or $r12 0x5
00008574: 7e 59 11 00         B lcall 0x1159
00008578: fe 49 01              mov $r9 $sp
0000857b: 90 99 08              add b32 $r9 $r9 0x8
0000857e: bf 9f                 ld b32 $r15 D[$r9]
00008580: 89 40 61 00           mov $r9 0x6140
00008584: bf 99                 ld b32 $r9 D[$r9]
00008586: a6 f9                 cmp b32 $r15 $r9
00008588: f4 0b 07              bra e 0x858f
0000858b: 7e 1b 81 00           lcall 0x811b
0000858f: fb 15 04            B mpopaddret $r1 0x4

00008592: 8f 40 61 00        C  mov $r15 0x6140
00008596: bf ff                 ld b32 $r15 D[$r15]
00008598: f4 30 fc              add $sp -0x4
0000859b: fe 49 01              mov $r9 $sp
0000859e: a0 9f                 st b32 D[$r9] $r15
000085a0: f7 ab 00              iowrs I[$r10] $r11
000085a3: 89 00 91 00           mov $r9 0x9100
000085a7: ce 99 00              iords $r9 I[$r9]
000085aa: b6 95 1f              shr b32 $r9 0x1f
000085ad: b3 94 01 0c           bra b32 $r9 0x1 ne 0x85b9
000085b1: 0a 15                 mov $r10 0x15
000085b3: 7e 87 1d 00           lcall 0x1d87
000085b7: f8 02                 exit
000085b9: fe 49 01            B mov $r9 $sp
000085bc: bf 9f                 ld b32 $r15 D[$r9]
000085be: 89 40 61 00           mov $r9 0x6140
000085c2: bf 99                 ld b32 $r9 D[$r9]
000085c4: a6 f9                 cmp b32 $r15 $r9
000085c6: f4 0b 07              bra e 0x85cd
000085c9: 7e 1b 81 00           lcall 0x811b
000085cd: f4 30 04            B add $sp 0x4
000085d0: f8 00                 ret

000085d2: f4 30 fc           C  add $sp -0x4
000085d5: 8f 40 61 00           mov $r15 0x6140
000085d9: f9 12                 mpush $r1
000085db: bf ff                 ld b32 $r15 D[$r15]
000085dd: fe 49 01              mov $r9 $sp
000085e0: b2 a0                 mov b32 $r0 $r10
000085e2: 90 99 08              add b32 $r9 $r9 0x8
000085e5: a0 9f                 st b32 D[$r9] $r15
000085e7: ce a1 00              iords $r1 I[$r10]
000085ea: 89 00 91 00           mov $r9 0x9100
000085ee: ce 99 00              iords $r9 I[$r9]
000085f1: b6 95 1f              shr b32 $r9 0x1f
000085f4: b3 90 01 5d           bra b32 $r9 0x1 e 0x8651
000085f8: 89 00 00 ff           mov $r9 -0x10000
000085fc: df 00 00 df ba        mov $r15 0xbadf0000
00008601: ff 19 94              and $r9 $r1 $r9
00008604: a6 9f                 cmp b32 $r9 $r15
00008606: f4 1b 53              bra ne 0x8659
00008609: 7e 9d 20 00           lcall 0x209d
0000860d: 33 a4 00 4c           bra b8 $r10 0x0 ne 0x8659
00008611: 89 00 c2 01           mov $r9 0x1c200
00008615: a6 09                 cmp b32 $r0 $r9
00008617: f4 0b 42              bra e 0x8659
0000861a: b3 0a 00 0c 3f        bra b32 $r0 0xc00 e 0x8659
0000861f: b3 0e 00 0b 29        bra b32 $r0 0xb00 ne 0x8648
00008624: cf 0f 00              iord $r15 I[$r0]
00008627: a6 f1                 cmp b32 $r15 $r1
00008629: f4 1b 19              bra ne 0x8642
0000862c: cf 09 00              iord $r9 I[$r0]
0000862f: a6 9f                 cmp b32 $r9 $r15
00008631: f4 0b 09              bra e 0x863a
00008634: b2 9f                 mov b32 $r15 $r9
00008636: 3e 42 86 00           lbra 0x8642
0000863a: cf 0f 00            B iord $r15 I[$r0]
0000863d: a6 f9                 cmp b32 $r15 $r9
0000863f: f4 0b 12              bra e 0x8651
00008642: b2 f1               B mov b32 $r1 $r15
00008644: 3e 59 86 00           lbra 0x8659
00008648: 89 00 d5 00         B mov $r9 0xd500
0000864c: a6 09                 cmp b32 $r0 $r9
0000864e: f4 0b 0b              bra e 0x8659
00008651: 0a 15               B mov $r10 0x15
00008653: 7e 87 1d 00           lcall 0x1d87
00008657: f8 02                 exit
00008659: fe 49 01            B mov $r9 $sp
0000865c: 90 99 08              add b32 $r9 $r9 0x8
0000865f: bf 9f                 ld b32 $r15 D[$r9]
00008661: 89 40 61 00           mov $r9 0x6140
00008665: bf 99                 ld b32 $r9 D[$r9]
00008667: b2 1a                 mov b32 $r10 $r1
00008669: a6 f9                 cmp b32 $r15 $r9
0000866b: f4 0b 07              bra e 0x8672
0000866e: 7e 1b 81 00           lcall 0x811b
00008672: fb 15 04            B mpopaddret $r1 0x4

00008675: f4 30 fc           C  add $sp -0x4
00008678: f9 22                 mpush $r2
0000867a: 82 40 61 00           mov $r2 0x6140
0000867e: bf 29                 ld b32 $r9 D[$r2]
00008680: fe 41 01              mov $r1 $sp
00008683: 8a 14 a8 1f           mov $r10 0x1fa814
00008687: 90 11 0c              add b32 $r1 $r1 0xc
0000868a: a0 19                 st b32 D[$r1] $r9
0000868c: 7e ed 11 00           lcall 0x11ed
00008690: d0 ff f8 ff 0f        mov $r0 0xffff8ff
00008695: ff a0 b4              and $r11 $r10 $r0
00008698: 8a 14 a8 1f           mov $r10 0x1fa814
0000869c: f1 b5 00 08           or $r11 0x800
000086a0: 7e 01 11 00           lcall 0x1101
000086a4: 8a 18 a8 1f           mov $r10 0x1fa818
000086a8: 7e ed 11 00           lcall 0x11ed
000086ac: ff a0 b4              and $r11 $r10 $r0
000086af: 8a 18 a8 1f           mov $r10 0x1fa818
000086b3: f1 b5 00 08           or $r11 0x800
000086b7: 7e 01 11 00           lcall 0x1101
000086bb: bf 1f                 ld b32 $r15 D[$r1]
000086bd: bf 29                 ld b32 $r9 D[$r2]
000086bf: a6 f9                 cmp b32 $r15 $r9
000086c1: f4 0b 07              bra e 0x86c8
000086c4: 7e 1b 81 00           lcall 0x811b
000086c8: fb 25 04            B mpopaddret $r2 0x4

000086cb: f4 30 fc           C  add $sp -0x4
000086ce: 89 40 61 00           mov $r9 0x6140
000086d2: f9 12                 mpush $r1
000086d4: bf 99                 ld b32 $r9 D[$r9]
000086d6: fe 4f 01              mov $r15 $sp
000086d9: 90 ff 08              add b32 $r15 $r15 0x8
000086dc: b2 b0                 mov b32 $r0 $r11
000086de: a0 f9                 st b32 D[$r15] $r9
000086e0: b2 c1                 mov b32 $r1 $r12
000086e2: 33 a0 00 56           bra b8 $r10 0x0 e 0x8738
000086e6: 8a 3c 22 12           mov $r10 0x12223c
000086ea: 7e ed 11 00           lcall 0x11ed
000086ee: a0 0a                 st b32 D[$r0] $r10
000086f0: e4 a9 00 40           and $r9 $r10 0x4000
000086f4: 0e 6f                 mov $r14 0x6f
000086f6: f4 0b 70              bra e 0x8766
000086f9: e4 ab ff 0f           and $r11 $r10 0xfff
000086fd: 8a 3c 22 12           mov $r10 0x12223c
00008701: f1 b5 00 4c           or $r11 0x4c00
00008705: 7e 01 11 00           lcall 0x1101
00008709: 8a 40 22 12           mov $r10 0x122240
0000870d: 7e ed 11 00           lcall 0x11ed
00008711: 09 80                 mov $r9 -0x80
00008713: ff a9 b4              and $r11 $r10 $r9
00008716: 8a 40 22 12           mov $r10 0x122240
0000871a: f0 b5 32              or $r11 0x32
0000871d: 7e 01 11 00           lcall 0x1101
00008721: 8a 44 22 12           mov $r10 0x122244
00008725: 7e ed 11 00           lcall 0x11ed
00008729: db 75 55 55 55        mov $r11 0x55555575
0000872e: a0 1a                 st b32 D[$r1] $r10
00008730: 8a 44 22 12           mov $r10 0x122244
00008734: 3e 60 87 00           lbra 0x8760
00008738: 8a 40 22 12         B mov $r10 0x122240
0000873c: 7e ed 11 00           lcall 0x11ed
00008740: 09 80                 mov $r9 -0x80
00008742: ff a9 b4              and $r11 $r10 $r9
00008745: 8a 40 22 12           mov $r10 0x122240
00008749: f0 b5 32              or $r11 0x32
0000874c: 7e 01 11 00           lcall 0x1101
00008750: bf 1b                 ld b32 $r11 D[$r1]
00008752: 8a 44 22 12           mov $r10 0x122244
00008756: 7e 01 11 00           lcall 0x1101
0000875a: bf 0b                 ld b32 $r11 D[$r0]
0000875c: 8a 3c 22 12           mov $r10 0x12223c
00008760: 7e 01 11 00         B lcall 0x1101
00008764: bd e4                 clear b32 $r14
00008766: fe 49 01            B mov $r9 $sp
00008769: 90 99 08              add b32 $r9 $r9 0x8
0000876c: bf 9f                 ld b32 $r15 D[$r9]
0000876e: 89 40 61 00           mov $r9 0x6140
00008772: bf 99                 ld b32 $r9 D[$r9]
00008774: b2 ea                 mov b32 $r10 $r14
00008776: a6 f9                 cmp b32 $r15 $r9
00008778: f4 0b 07              bra e 0x877f
0000877b: 7e 1b 81 00           lcall 0x811b
0000877f: fb 15 04            B mpopaddret $r1 0x4

00008782: f4 30 fc           C  add $sp -0x4
00008785: 8f 40 61 00           mov $r15 0x6140
00008789: f9 72                 mpush $r7
0000878b: bf ff                 ld b32 $r15 D[$r15]
0000878d: 98 bd 01              ld b32 $r13 D[$r11+0x4]
00008790: fe 49 01              mov $r9 $sp
00008793: 90 99 20              add b32 $r9 $r9 0x20
00008796: a0 9f                 st b32 D[$r9] $r15
00008798: bf bb                 ld b32 $r11 D[$r11]
0000879a: 98 ae 2a              ld b32 $r14 D[$r10+0xa8]
0000879d: 98 af 2b              ld b32 $r15 D[$r10+0xac]
000087a0: 98 a0 1c              ld b32 $r0 D[$r10+0x70]
000087a3: 98 a1 1d              ld b32 $r1 D[$r10+0x74]
000087a6: 98 a2 20              ld b32 $r2 D[$r10+0x80]
000087a9: 98 a3 21              ld b32 $r3 D[$r10+0x84]
000087ac: bc bd 90              add b32 $r9 $r11 $r13
000087af: 98 a4 22              ld b32 $r4 D[$r10+0x88]
000087b2: 98 a5 23              ld b32 $r5 D[$r10+0x8c]
000087b5: 98 ac 1e              ld b32 $r12 D[$r10+0x78]
000087b8: 98 ad 1f              ld b32 $r13 D[$r10+0x7c]
000087bb: 98 a6 06              ld b32 $r6 D[$r10+0x18]
000087be: 98 a7 07              ld b32 $r7 D[$r10+0x1c]
000087c1: bb e0 02              sub b32 $r14 $r0
000087c4: bb f1 03              sbb b32 $r15 $r1
000087c7: bd a4                 clear b32 $r10
000087c9: a6 af                 cmp b32 $r10 $r15
000087cb: f4 1b 08              bra ne 0x87d3
000087ce: a6 9e                 cmp b32 $r9 $r14
000087d0: f4 0c 4b              bra a 0x881b
000087d3: bc c0 e2            B sub b32 $r14 $r12 $r0
000087d6: bc d1 f3              sbb b32 $r15 $r13 $r1
000087d9: b0 f6 00              cmp b32 $r15 0x0
000087dc: f4 0c 1b              bra a 0x87f7
000087df: f4 1b 08              bra ne 0x87e7
000087e2: a6 eb                 cmp b32 $r14 $r11
000087e4: f4 0c 13              bra a 0x87f7
000087e7: bc e2 e0            B add b32 $r14 $r14 $r2
000087ea: bc f3 f1              adc b32 $r15 $r15 $r3
000087ed: a6 af                 cmp b32 $r10 $r15
000087ef: f4 1b 33              bra ne 0x8822
000087f2: a6 9e                 cmp b32 $r9 $r14
000087f4: f4 0d 2e              bra be 0x8822
000087f7: bc 40 e2            B sub b32 $r14 $r4 $r0
000087fa: bc 51 f3              sbb b32 $r15 $r5 $r1
000087fd: b0 f6 00              cmp b32 $r15 0x0
00008800: f4 0c 1b              bra a 0x881b
00008803: f4 1b 08              bra ne 0x880b
00008806: a6 eb                 cmp b32 $r14 $r11
00008808: f4 0c 13              bra a 0x881b
0000880b: bc e6 e0            B add b32 $r14 $r14 $r6
0000880e: bc f7 f1              adc b32 $r15 $r15 $r7
00008811: a6 af                 cmp b32 $r10 $r15
00008813: f4 1b 0f              bra ne 0x8822
00008816: a6 9e                 cmp b32 $r9 $r14
00008818: f4 0d 0a              bra be 0x8822
0000881b: 4a 9e 00            B mov $r10 0x9e
0000881e: 3e 24 88 00           lbra 0x8824
00008822: bd a4               B clear b32 $r10
00008824: fe 49 01            B mov $r9 $sp
00008827: 90 99 20              add b32 $r9 $r9 0x20
0000882a: bf 9f                 ld b32 $r15 D[$r9]
0000882c: 89 40 61 00           mov $r9 0x6140
00008830: bf 99                 ld b32 $r9 D[$r9]
00008832: a6 f9                 cmp b32 $r15 $r9
00008834: f4 0b 07              bra e 0x883b
00008837: 7e 1b 81 00           lcall 0x811b
0000883b: fb 75 04            B mpopaddret $r7 0x4

0000883e: f4 30 fc           C  add $sp -0x4
00008841: 8f 40 61 00           mov $r15 0x6140
00008845: f9 02                 mpush $r0
00008847: bf ff                 ld b32 $r15 D[$r15]
00008849: fe 49 01              mov $r9 $sp
0000884c: 90 99 04              add b32 $r9 $r9 0x4
0000884f: a0 9f                 st b32 D[$r9] $r15
00008851: 7e d2 73 00           lcall 0x73d2
00008855: b2 a0                 mov b32 $r0 $r10
00008857: b3 a4 00 4c           bra b32 $r10 0x0 ne 0x88a3
0000885b: 7e da 28 00           lcall 0x28da
0000885f: b2 a0                 mov b32 $r0 $r10
00008861: b3 a4 00 42           bra b32 $r10 0x0 ne 0x88a3
00008865: 8a 98 a2 10           mov $r10 0x10a298
00008869: 7e ed 11 00           lcall 0x11ed
0000886d: f0 a4 0f              and $r10 0xf
00008870: b3 a4 0f 30           bra b32 $r10 0xf ne 0x88a0
00008874: 8a 88 a2 10           mov $r10 0x10a288
00008878: 7e ed 11 00           lcall 0x11ed
0000887c: f0 a4 0f              and $r10 0xf
0000887f: b3 a4 0f 21           bra b32 $r10 0xf ne 0x88a0
00008883: 8a 40 a2 10           mov $r10 0x10a240
00008887: 7e ed 11 00           lcall 0x11ed
0000888b: f0 a4 03              and $r10 0x3
0000888e: b3 a4 01 12           bra b32 $r10 0x1 ne 0x88a0
00008892: 8a 00 a1 10           mov $r10 0x10a100
00008896: 7e ed 11 00           lcall 0x11ed
0000889a: f0 a4 10              and $r10 0x10
0000889d: f4 0b 06              bra e 0x88a3
000088a0: 40 9f 00            B mov $r0 0x9f
000088a3: fe 49 01            B mov $r9 $sp
000088a6: 90 99 04              add b32 $r9 $r9 0x4
000088a9: bf 9f                 ld b32 $r15 D[$r9]
000088ab: 89 40 61 00           mov $r9 0x6140
000088af: bf 99                 ld b32 $r9 D[$r9]
000088b1: b2 0a                 mov b32 $r10 $r0
000088b3: a6 f9                 cmp b32 $r15 $r9
000088b5: f4 0b 07              bra e 0x88bc
000088b8: 7e 1b 81 00           lcall 0x811b
000088bc: fb 05 04            B mpopaddret $r0 0x4

000088bf: f4 30 f8           C  add $sp -0x8
000088c2: 8f 40 61 00           mov $r15 0x6140
000088c6: f9 52                 mpush $r5
000088c8: bf ff                 ld b32 $r15 D[$r15]
000088ca: fe 49 01              mov $r9 $sp
000088cd: 90 99 1c              add b32 $r9 $r9 0x1c
000088d0: b2 c3                 mov b32 $r3 $r12
000088d2: a0 9f                 st b32 D[$r9] $r15
000088d4: b2 d4                 mov b32 $r4 $r13
000088d6: 02 1c                 mov $r2 0x1c
000088d8: b3 c0 00 4b           bra b32 $r12 0x0 e 0x8923
000088dc: bd 94                 clear b32 $r9
000088de: b2 bc                 mov b32 $r12 $r11
000088e0: fe 40 01              mov $r0 $sp
000088e3: 90 00 18              add b32 $r0 $r0 0x18
000088e6: a0 09                 st b32 D[$r0] $r9
000088e8: b2 0b                 mov b32 $r11 $r0
000088ea: 7e 32 46 00           lcall 0x4632
000088ee: b2 a2                 mov b32 $r2 $r10
000088f0: b3 a4 00 33           bra b32 $r10 0x0 ne 0x8923
000088f4: b2 05                 mov b32 $r5 $r0
000088f6: bd 14                 clear b32 $r1
000088f8: bd 04                 clear b32 $r0
000088fa: 3e 1e 89 00           lbra 0x891e
000088fe: bc 30 90            B add b32 $r9 $r3 $r0
00008901: bf 5b                 ld b32 $r11 D[$r5]
00008903: bf 9c                 ld b32 $r12 D[$r9]
00008905: bd a4                 clear b32 $r10
00008907: bc 0b b0              add b32 $r11 $r0 $r11
0000890a: 90 00 04              add b32 $r0 $r0 0x4
0000890d: 7e 23 0c 00           lcall 0xc23
00008911: b3 a0 00 0a           bra b32 $r10 0x0 e 0x891b
00008915: b2 a2                 mov b32 $r2 $r10
00008917: 3e 23 89 00           lbra 0x8923
0000891b: 90 11 01            B add b32 $r1 $r1 0x1
0000891e: a6 14               B cmp b32 $r1 $r4
00008920: f4 08 de              bra b 0x88fe
00008923: fe 49 01            B mov $r9 $sp
00008926: 90 99 1c              add b32 $r9 $r9 0x1c
00008929: bf 9f                 ld b32 $r15 D[$r9]
0000892b: 89 40 61 00           mov $r9 0x6140
0000892f: bf 99                 ld b32 $r9 D[$r9]
00008931: b2 2a                 mov b32 $r10 $r2
00008933: a6 f9                 cmp b32 $r15 $r9
00008935: f4 0b 07              bra e 0x893c
00008938: 7e 1b 81 00           lcall 0x811b
0000893c: fb 55 08            B mpopaddret $r5 0x8

0000893f: f4 30 f8           C  add $sp -0x8
00008942: 8f 40 61 00           mov $r15 0x6140
00008946: f9 52                 mpush $r5
00008948: bf ff                 ld b32 $r15 D[$r15]
0000894a: fe 49 01              mov $r9 $sp
0000894d: 90 99 1c              add b32 $r9 $r9 0x1c
00008950: b2 c3                 mov b32 $r3 $r12
00008952: a0 9f                 st b32 D[$r9] $r15
00008954: b2 d4                 mov b32 $r4 $r13
00008956: 02 1c                 mov $r2 0x1c
00008958: b3 c0 00 49           bra b32 $r12 0x0 e 0x89a1
0000895c: bd 94                 clear b32 $r9
0000895e: b2 bc                 mov b32 $r12 $r11
00008960: fe 40 01              mov $r0 $sp
00008963: 90 00 18              add b32 $r0 $r0 0x18
00008966: a0 09                 st b32 D[$r0] $r9
00008968: b2 0b                 mov b32 $r11 $r0
0000896a: 7e 32 46 00           lcall 0x4632
0000896e: b2 a2                 mov b32 $r2 $r10
00008970: b3 a4 00 31           bra b32 $r10 0x0 ne 0x89a1
00008974: b2 05                 mov b32 $r5 $r0
00008976: bd 14                 clear b32 $r1
00008978: bd 04                 clear b32 $r0
0000897a: 3e 9c 89 00           lbra 0x899c
0000897e: bf 5b               B ld b32 $r11 D[$r5]
00008980: bc 30 c0              add b32 $r12 $r3 $r0
00008983: bd a4                 clear b32 $r10
00008985: bc 0b b0              add b32 $r11 $r0 $r11
00008988: 90 00 04              add b32 $r0 $r0 0x4
0000898b: 7e 03 0d 00           lcall 0xd03
0000898f: b3 a0 00 0a           bra b32 $r10 0x0 e 0x8999
00008993: b2 a2                 mov b32 $r2 $r10
00008995: 3e a1 89 00           lbra 0x89a1
00008999: 90 11 01            B add b32 $r1 $r1 0x1
0000899c: a6 14               B cmp b32 $r1 $r4
0000899e: f4 08 e0              bra b 0x897e
000089a1: fe 49 01            B mov $r9 $sp
000089a4: 90 99 1c              add b32 $r9 $r9 0x1c
000089a7: bf 9f                 ld b32 $r15 D[$r9]
000089a9: 89 40 61 00           mov $r9 0x6140
000089ad: bf 99                 ld b32 $r9 D[$r9]
000089af: b2 2a                 mov b32 $r10 $r2
000089b1: a6 f9                 cmp b32 $r15 $r9
000089b3: f4 0b 07              bra e 0x89ba
000089b6: 7e 1b 81 00           lcall 0x811b
000089ba: fb 55 08            B mpopaddret $r5 0x8
000089bd: 00 00                 mov $r0 0x0
000089bf: 00 00                 mov $r0 0x0
000089c1: 00 00                 mov $r0 0x0
000089c3: 00 00                 mov $r0 0x0
000089c5: 00 00                 mov $r0 0x0
000089c7: 00 00                 mov $r0 0x0
000089c9: 00 00                 mov $r0 0x0
000089cb: 00 00                 mov $r0 0x0
000089cd: 00 00                 mov $r0 0x0
000089cf: 00 00                 mov $r0 0x0
000089d1: 00 00                 mov $r0 0x0
000089d3: 00 00                 mov $r0 0x0
000089d5: 00 00                 mov $r0 0x0
000089d7: 00 00                 mov $r0 0x0
000089d9: 00 00                 mov $r0 0x0
000089db: 00 00                 mov $r0 0x0
000089dd: 00 00                 mov $r0 0x0
000089df: 00 00                 mov $r0 0x0
000089e1: 00 00                 mov $r0 0x0
000089e3: 00 00                 mov $r0 0x0
000089e5: 00 00                 mov $r0 0x0
000089e7: 00 00                 mov $r0 0x0
000089e9: 00 00                 mov $r0 0x0
000089eb: 00 00                 mov $r0 0x0
000089ed: 00 00                 mov $r0 0x0
000089ef: 00 00                 mov $r0 0x0
000089f1: 00 00                 mov $r0 0x0
000089f3: 00 00                 mov $r0 0x0
000089f5: 00 00                 mov $r0 0x0
000089f7: 00 00                 mov $r0 0x0
000089f9: 00 00                 mov $r0 0x0
000089fb: 00 00                 mov $r0 0x0
000089fd: 00 00                 mov $r0 0x0
000089ff: 00 ??                 mov $r0 0x0 [incomplete]
