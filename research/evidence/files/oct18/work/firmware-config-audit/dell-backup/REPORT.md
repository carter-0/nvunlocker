# Dell updater: offline backup-mode audit

**No safe, explicit board-backup invocation was established for this wrapper.** Its active command parser does not accept `--save`. The hidden `--backup` option is present in parser metadata, but the audited dispatcher does not give it a separate backup-and-exit path. It must not be equated with the full NVFlash utility's documented save operation.

Input: `work/root-analysis/gb202/dell-pro6000-98.02.8d/RTXPRO6000_98.02.8D.00.01_FW_upgrade.bin`, 100,223,360 bytes, SHA-256 `6e1ccf97addee26c3c836cc4c87b4fdd0151cf78edb4df921b35338479e6ab61`.

The binary was read and disassembled only. It was not invoked, renamed, patched, or used against hardware.

## Active command surface

Main at `0x8128db` unconditionally constructs the wrapper with `0x8326d8` and calls dispatcher `0x8d5eac`. The constructor writes vtable `0xd5b9f8` at `0x83275e` and calls parser factory `0x554a2a` at `0x8327f7` with count **11**, descriptor table `0x658dde0`, and the supplied argc/argv.

The table has 0x28-byte records:

| Name | Short option | Arguments | Help description |
| --- | --- | --- | --- |
| help | ? | 0 | Display help information |
| licenseinfo | — | 0 | Display license information |
| silence | s | 1 | none |
| append | — | 0 | none |
| log | L | 1 | none |
| backup | b | 1 | none |
| restore | r | 1 | none |
| dump | — | 0 | Dump the embedded firmware information in the tool |
| offswdriver | S | 0 | none |
| version | v | 0 | Display firmware version information |
| noconsolechk | — | 0 | none |

`save` is absent. The parser inserts only the supplied descriptor records into its option-name map (`0x564d54` onward, advancing by 0x28 at `0x56503d`). Long options strip `--` and look up the resulting name (`0x5650d0` onward; `0x5651ea`–`0x56520b`). The missing-name branch at `0x565264` sets parser base `+0x70`.

The returned parser interface is parser base `+0x10` (`0x554adc`). Its parse thunk at `0x5659d9` subtracts 0x10 before running `0x564be8`; its error-query method `0x5559ab` reads interface `+0x60`, i.e. that same parser base `+0x70`. The dispatcher tests this at `0x8d6953`–`0x8d695f`, prints `Unknown command` using the string at `0xd5603b`, invokes the wrapper's help method, and takes an exit path rather than entering its normal fallback.

Thus `--save` is not an exposed operation of this main/parser combination. The `--save <filename>` text at `0xd4be61` belongs to other linked full-utility usage text; the string alone does not make that command reachable through the wrapper.

## Hidden backup option and fallback

The table record at `0x658dea8` defines `backup` / `b` with one argument and no description. A neighbouring hidden `restore` / `r` record also exists. Neither is in the wrapper's advertised help text.

The audited dispatcher has explicit early branches for help, license information, embedded-data dump and version display. If those do not apply, it proceeds to virtual method `+0x430` at `0x8d6fa9`, dispatched at `0x8d7430`. Wrapper vtable `0xd5b9f8 + 0x430` resolves to `0x82816a`, the normal processing path. No separate `backup`-only exit is shown before this path.

This does not prove that every effect of the hidden backup option is a flash operation; it establishes that this audit cannot certify it as a standalone read-only board dump. No invocation of that hidden option is recommended from these findings.

`--dump` is explicitly described as dumping **embedded firmware information**. An image extracted from the updater is likewise the package's image, not evidence of the ROM currently installed on a board.

## Program name and extraction

The wrapper vtable's `+0x38` method is `0x81b910`, which returns `nvuflash` from `0xd4b640`. A different linked vtable contains method `0x81b93a`, which returns `nvflash_eng` from `0xd4b649`. Main does not choose between these vtables based on argv[0]; it always uses the wrapper constructor above. Renaming the file is therefore not a demonstrated way to select a full-utility main.

The 96 MiB file contains exactly one raw ELF magic, at file offset zero. Its 76 `MZ` byte occurrences contain no valid `PE\0\0` header at their declared `e_lfanew` offsets. No standalone embedded Linux ELF or Windows PE utility was identified for ordinary extraction. This is a raw-container inventory, not proof that every possible compressed or encoded payload has been classified. Creating a new executable from linked code or changing entry points would be a different task and was not attempted.

## Receipts

`inventory.json` records the input hash, all 11 option descriptors, and executable-header scan results. `disassembly.txt` records the relevant main, constructor, parser, error query, dispatcher, program-name methods and fallback entry. `make_receipts.py` reproduces these files offline from the unchanged input. `xrefs.txt` records the targeted cross-reference scan.
