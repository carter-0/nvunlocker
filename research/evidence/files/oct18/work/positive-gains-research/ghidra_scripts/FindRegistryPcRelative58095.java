import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FindRegistryPcRelative58095 extends GhidraScript {
    private static final Object[][] TARGETS = {
        {0x01deae28L, "RMROPL2FuseMaskForFModel"},
        {0x01deb260L, "RMNoECCFuseCheck"},
        {0x01e43df8L, "RmGrRegInitOverride"},
        {0x01e43f08L, "RMSetupBetaAsTpcPerPpcMax"},
        {0x01e43fd8L, "RMGpcTileMap"},
        {0x01e44328L, "RmVirtualTpcEnumerationType"},
        {0x01e479d8L, "RMDebugSMCDynamicTpcFs"},
        {0x01e479f0L, "RMDebugOverrideSMCHwGpcReorder"},
        {0x01e47a90L, "RmVgpcSkyline"},
        {0x01e47aa0L, "RmVgpcSkyline1"},
        {0x01e47ab0L, "RmVgpcSingletonMask"},
        {0x01e47ac8L, "RmVgpcSkylineHalf"},
        {0x01e47ae0L, "RmVgpcSkylineHalf1"},
        {0x01e47af8L, "RmVgpcSingletonMaskHalf"},
        {0x01e47b10L, "RmVgpcSkylineMiniHalf"},
        {0x01e47b28L, "RmVgpcSkylineMiniHalf1"},
        {0x01e47b40L, "RmVgpcSingletonMaskMiniHalf"},
        {0x01e47b60L, "RmVgpcSkylineQuarter"},
        {0x01e47b78L, "RmVgpcSkylineQuarter1"},
        {0x01e47b90L, "RmVgpcSingletonMaskQuarter"},
        {0x01e47bb0L, "RmVgpcSkylineMiniQuarter"},
        {0x01e47bd0L, "RmVgpcSkylineMiniQuarter1"},
        {0x01e47bf0L, "RmVgpcSingletonMaskMiniQuarter"},
        {0x01e47c10L, "RmVgpcSkylineEighth"},
        {0x01e47c28L, "RmVgpcSkylineEighth1"},
        {0x01e47c40L, "RmVgpcSingletonMaskEighth"},
        {0x01e562b0L, "OverrideGpuInit"},
        {0x01e562d8L, "RMDisableFeatureDisablement"},
    };

    private static final Pattern AUIPC =
        Pattern.compile("auipc ([^,]+),0x([0-9a-f]+)");
    private static final Pattern ADDI =
        Pattern.compile("(?:c\\.)?addi ([^,]+),([^,]+),(-?0x[0-9a-f]+)");

    private long signedImmediate(String value) {
        boolean negative = value.startsWith("-");
        if (negative)
            value = value.substring(1);
        long result = Long.parseLong(value.substring(2), 16);
        return negative ? -result : result;
    }

    @Override
    public void run() throws Exception {
        Map<Long, String> wanted = new HashMap<>();
        Map<Long, Integer> counts = new HashMap<>();
        for (Object[] target : TARGETS) {
            long address = (Long) target[0];
            wanted.put(address, (String) target[1]);
            counts.put(address, 0);
        }

        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();
        InstructionIterator instructions = currentProgram.getListing().getInstructions(true);
        while (instructions.hasNext() && !monitor.isCancelled()) {
            Instruction instruction = instructions.next();
            Matcher auipc = AUIPC.matcher(instruction.toString());
            if (!auipc.matches())
                continue;
            String register = auipc.group(1);
            long high = Long.parseLong(auipc.group(2), 16);
            if ((high & 0x80000) != 0)
                high -= 0x100000;

            Instruction next = instruction.getNext();
            for (int distance = 0; distance < 8 && next != null;
                 distance++, next = next.getNext()) {
                Matcher addi = ADDI.matcher(next.toString());
                if (!addi.matches() || !addi.group(1).equals(register) ||
                    !addi.group(2).equals(register))
                    continue;
                long target = instruction.getAddress().getOffset() +
                              (high << 12) + signedImmediate(addi.group(3));
                String name = wanted.get(target);
                if (name == null)
                    continue;
                counts.put(target, counts.get(target) + 1);
                Function function = getFunctionContaining(instruction.getAddress());
                println("MATCH " + name + " target=" + toAddr(target) +
                        " auipc=" + instruction.getAddress() + " " + instruction +
                        " addi=" + next.getAddress() + " " + next +
                        " function=" + (function == null ? "<none>" :
                            function.getName() + "@" + function.getEntryPoint()));
                if (function != null && emitted.add(function.getEntryPoint())) {
                    DecompileResults result =
                        decompiler.decompileFunction(function, 300, monitor);
                    println(result.decompileCompleted() ?
                        result.getDecompiledFunction().getC() :
                        "DECOMPILE FAILED: " + result.getErrorMessage());
                }
            }
        }

        for (Object[] target : TARGETS) {
            long address = (Long) target[0];
            println("COUNT " + target[1] + " " + counts.get(address));
        }
        decompiler.dispose();
    }
}
