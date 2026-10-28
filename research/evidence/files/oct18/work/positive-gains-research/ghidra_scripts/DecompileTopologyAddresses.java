import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;

import java.util.HashSet;
import java.util.Set;

public class DecompileTopologyAddresses extends GhidraScript {
    private static final long[] ADDRESSES = {
        0x147d65cL,  // RMSetupBetaAsTpcPerPpcMax
        0x147d7e8L,  // RMGpcTileMap
        0x147da2eL,  // RMGpcTileMap diagnostic path
        0x147dfe4L,  // RMOverrideSmSpeedSelect
        0x147e010L,  // RMOverrideSmSpeedSelect1
        0x147e1a2L,  // RmVirtualTpcEnumerationType
        0x14f6030L,  // RMDebugSMCDynamicTpcFs
        0x14f6052L,  // RMDebugOverrideSMCHwGpcReorder
        0x1aac334L,  // RMDisableFeatureDisablement
        0x1aae042L  // second feature-disable reference
    };

    @Override
    public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();
        for (long raw : ADDRESSES) {
            Address address = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            Function f = currentProgram.getFunctionManager().getFunctionContaining(address);
            if (f == null) {
                FunctionIterator iterator = currentProgram.getFunctionManager().getFunctions(address, false);
                Function before = iterator.hasNext() ? iterator.next() : null;
                if (before != null && address.subtract(before.getEntryPoint()) < 0x20000) f = before;
            }
            println("\n===== ADDRESS " + address + " FUNCTION " +
                (f == null ? "<none>" : f.getName() + "@" + f.getEntryPoint()) + " =====");
            if (f == null || !emitted.add(f.getEntryPoint())) continue;
            DecompileResults result = decompiler.decompileFunction(f, 180, monitor);
            if (result.decompileCompleted()) println(result.getDecompiledFunction().getC());
            else println("DECOMPILE FAILED: " + result.getErrorMessage());
        }
        decompiler.dispose();
    }
}
