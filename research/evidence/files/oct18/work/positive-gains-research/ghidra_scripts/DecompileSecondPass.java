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

public class DecompileSecondPass extends GhidraScript {
    private static final String[] TARGETS = {
        "RmEnableNvjpg",
        "RmVirtualTpcEnumerationType",
        "RMOverrideSmSpeedSelect",
        "RMOverrideSmSpeedSelect1",
        "OverrideFbSize",
        "RMEnableOverclockingAllPstates",
        "RmPerfLimitsOverride",
        "RmProfilingAdminOnly",
        "RmForceGridDisplayless",
        "RMGpcTileMap",
        "RMSetSriovHeavyMode",
        "RMDisplayRemapSupport"
    };

    private boolean wanted(String value) {
        for (String target : TARGETS) {
            if (value.equals(target)) return true;
        }
        return false;
    }

    @Override
    public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();

        for (Data data : currentProgram.getListing().getDefinedData(true)) {
            Object valueObject = data.getValue();
            if (valueObject == null) continue;
            String value = valueObject.toString();
            if (!wanted(value)) continue;

            println("\n===== STRING " + value + " @ " + data.getAddress() + " =====");
            ReferenceIterator refs = currentProgram.getReferenceManager().getReferencesTo(data.getAddress());
            while (refs.hasNext()) {
                Reference ref = refs.next();
                Address from = ref.getFromAddress();
                Function function = currentProgram.getFunctionManager().getFunctionContaining(from);
                println("XREF " + from + " function=" +
                    (function == null ? "<none>" : function.getName() + "@" + function.getEntryPoint()));
                if (function == null || !emitted.add(function.getEntryPoint())) continue;
                DecompileResults results = decompiler.decompileFunction(function, 120, monitor);
                if (results.decompileCompleted()) {
                    println(results.getDecompiledFunction().getC());
                } else {
                    println("DECOMPILE FAILED: " + results.getErrorMessage());
                }
            }
        }
        decompiler.dispose();
    }
}
