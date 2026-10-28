import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Data;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;

import java.util.HashSet;
import java.util.Set;

public class DefineRegistryTargets58095 extends GhidraScript {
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

    @Override
    public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();

        for (Object[] target : TARGETS) {
            Address address = toAddr((Long) target[0]);
            String expected = (String) target[1];
            int length = expected.length() + 1;
            Data data = getDataAt(address);
            if (data == null || data.getLength() != length ||
                data.getValue() == null || !expected.equals(data.getValue().toString())) {
                clearListing(address, address.add(length - 1));
                createAsciiString(address, length);
                data = getDataAt(address);
            }

            println("\n===== STRING " + expected + " @ " + address +
                    " actual=" + (data == null ? "<none>" : data.getValue()) + " =====");
            ReferenceIterator refs = currentProgram.getReferenceManager().getReferencesTo(address);
            int count = 0;
            while (refs.hasNext()) {
                Reference ref = refs.next();
                count++;
                Function function = getFunctionContaining(ref.getFromAddress());
                println("XREF " + ref.getFromAddress() + " function=" +
                        (function == null ? "<none>" :
                         function.getName() + "@" + function.getEntryPoint()));
                if (function == null || !emitted.add(function.getEntryPoint()))
                    continue;
                DecompileResults result = decompiler.decompileFunction(function, 300, monitor);
                println(result.decompileCompleted() ? result.getDecompiledFunction().getC() :
                        "DECOMPILE FAILED: " + result.getErrorMessage());
            }
            println("XREF_COUNT " + count);
        }
        decompiler.dispose();
    }
}
