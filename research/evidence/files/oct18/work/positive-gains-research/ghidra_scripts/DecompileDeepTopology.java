import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;

import java.util.HashSet;
import java.util.Set;

public class DecompileDeepTopology extends GhidraScript {
    private static final long[] FUNCTIONS = {
        0x01b679ccL, 0x01bc6d8cL, 0x01aaacf8L, 0x014ae79cL
    };
    private static final long[] TARGETS = {
        0x01b679ccL, 0x01bc6d8cL, 0x01e5f0a8L, 0x01e723a0L
    };

    private String name(Function f) {
        return f == null ? "<none>" : f.getName() + "@" + f.getEntryPoint();
    }

    private void decompile(DecompInterface d, Function f, Set<Address> seen) {
        if (f == null || !seen.add(f.getEntryPoint())) return;
        println("\n===== " + name(f) + " =====");
        DecompileResults r = d.decompileFunction(f, 240, monitor);
        println(r.decompileCompleted() ? r.getDecompiledFunction().getC()
                                      : "DECOMPILE FAILED: " + r.getErrorMessage());
    }

    @Override public void run() throws Exception {
        DecompInterface d = new DecompInterface();
        d.openProgram(currentProgram);
        Set<Address> seen = new HashSet<>();
        for (long value : FUNCTIONS) {
            Address a = toAddr(value);
            decompile(d, getFunctionAt(a), seen);
        }
        for (long value : TARGETS) {
            Address target = toAddr(value);
            println("\n===== REFERENCES TO " + target + " =====");
            ReferenceIterator refs = currentProgram.getReferenceManager().getReferencesTo(target);
            while (refs.hasNext()) {
                Reference ref = refs.next();
                Function f = getFunctionContaining(ref.getFromAddress());
                println(ref + " containing=" + name(f));
                decompile(d, f, seen);
            }
        }
        d.dispose();
    }
}
