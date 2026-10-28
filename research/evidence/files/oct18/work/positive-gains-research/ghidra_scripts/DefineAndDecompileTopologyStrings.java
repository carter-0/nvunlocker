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

public class DefineAndDecompileTopologyStrings extends GhidraScript {
    private static final long[][] TARGETS = {
        {0x01e5f0a8L, 20}, // RmGrRegInitOverride + NUL
        {0x01e723a0L, 16}, // OverrideGpuInit + NUL
    };

    @Override public void run() throws Exception {
        DecompInterface d = new DecompInterface(); d.openProgram(currentProgram);
        Set<Address> seen = new HashSet<>();
        for (long[] item : TARGETS) {
            Address a = toAddr(item[0]);
            Data existing = getDataAt(a);
            if (existing == null) {
                clearListing(a, a.add(item[1] - 1));
                createAsciiString(a, (int)item[1]);
            }
            println("\n===== STRING @ " + a + " value=" + getDataAt(a) + " =====");
            ReferenceIterator refs = currentProgram.getReferenceManager().getReferencesTo(a);
            while (refs.hasNext()) {
                Reference ref = refs.next();
                Function f = getFunctionContaining(ref.getFromAddress());
                println(ref + " containing=" + (f == null ? "<none>" : f.getName()+"@"+f.getEntryPoint()));
                if (f != null && seen.add(f.getEntryPoint())) {
                    DecompileResults r = d.decompileFunction(f, 240, monitor);
                    println(r.decompileCompleted() ? r.getDecompiledFunction().getC() : r.getErrorMessage());
                }
            }
        }
        d.dispose();
    }
}
