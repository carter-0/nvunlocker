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

public class DecompileDynamicTpcRegistry extends GhidraScript {
    private static final String[] TARGETS = {
        "RMDebugSMCDynamicTpcFs", "RmVgpcSingletonMask", "RmVgpcSingletonMaskHalf",
        "RmVgpcSingletonMaskMiniHalf", "RmVgpcSingletonMaskQuarter",
        "RmVgpcSingletonMaskMiniQuarter", "RmVgpcSingletonMaskEighth",
        "RmGrRegInitOverride", "RMGpcTileMap", "RmVirtualTpcEnumerationType",
        "RMSetupBetaAsTpcPerPpcMax", "OverrideGpuInit"
    };
    private boolean wanted(String value) {
        for (String target : TARGETS) if (value.equals(target)) return true;
        return false;
    }
    @Override public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();
        for (Data data : currentProgram.getListing().getDefinedData(true)) {
            Object raw = data.getValue();
            if (raw == null || !wanted(raw.toString())) continue;
            println("\n===== STRING " + raw + " @ " + data.getAddress() + " =====");
            ReferenceIterator refs = currentProgram.getReferenceManager().getReferencesTo(data.getAddress());
            while (refs.hasNext()) {
                Reference ref = refs.next();
                Function function = getFunctionContaining(ref.getFromAddress());
                println("XREF " + ref.getFromAddress() + " function=" +
                        (function == null ? "<none>" : function.getName()+"@"+function.getEntryPoint()));
                if (function == null || !emitted.add(function.getEntryPoint())) continue;
                DecompileResults result = decompiler.decompileFunction(function, 180, monitor);
                println(result.decompileCompleted() ? result.getDecompiledFunction().getC() : result.getErrorMessage());
            }
        }
        decompiler.dispose();
    }
}
