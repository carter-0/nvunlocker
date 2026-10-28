import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;

import java.util.LinkedHashSet;
import java.util.Set;

public class DecompileFuseAddressHits extends GhidraScript {
    private static final long[] HITS = {
        0x0108e57cL, 0x013ff2d8L, 0x013ff2f8L, 0x014043a6L,
        0x0140a4aaL, 0x0140a50eL, 0x0140a5b4L, 0x0140a64cL,
        0x0144202eL, 0x01463514L, 0x014f9648L, 0x0151e85aL,
        0x01554d46L, 0x01861d26L, 0x018c6cbaL
    };

    @Override
    public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new LinkedHashSet<>();
        for (long raw : HITS) {
            Address address = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            Function f = currentProgram.getFunctionManager().getFunctionContaining(address);
            if (f == null) {
                FunctionIterator it = currentProgram.getFunctionManager().getFunctions(address, false);
                if (it.hasNext()) {
                    Function before = it.next();
                    if (address.subtract(before.getEntryPoint()) < 0x10000) f = before;
                }
            }
            println("\n===== HIT " + address + " FUNCTION " +
                (f == null ? "<none>" : f.getName() + "@" + f.getEntryPoint()) + " =====");
            if (f == null || !emitted.add(f.getEntryPoint())) continue;
            DecompileResults result = decompiler.decompileFunction(f, 240, monitor);
            if (result.decompileCompleted()) println(result.getDecompiledFunction().getC());
            else println("DECOMPILE FAILED: " + result.getErrorMessage());
        }
        decompiler.dispose();
    }
}
