import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;

import java.util.HashSet;
import java.util.Set;

public class DumpAd102TopologyRegisterWindows extends GhidraScript {
    private static final long[] HITS = {
        0x149fd86L, 0x149fe64L, 0x14ae7eeL, 0x14b1338L,
        0x14b2446L, 0x14bcda0L, 0x14d2c8cL, 0x14d311cL,
        0x14d92dcL, 0x1536b78L, 0x154ea20L, 0x154ea6cL
    };

    @Override
    public void run() throws Exception {
        DecompInterface dec = new DecompInterface();
        dec.openProgram(currentProgram);
        Set<Address> decompiled = new HashSet<>();
        for (long raw : HITS) {
            Address a = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            println("\n===== WINDOW " + a + " =====");
            Instruction at = currentProgram.getListing().getInstructionAt(a);
            if (at == null) at = currentProgram.getListing().getInstructionContaining(a);
            Instruction first = at;
            for (int n = 0; n < 50 && first != null; n++) first = first.getPrevious();
            Instruction cur = first;
            for (int n = 0; n < 110 && cur != null; n++, cur = cur.getNext()) {
                println((cur.getAddress().equals(a) ? ">> " : "   ") + cur.getAddress() + "  " + cur);
            }
            Function f = currentProgram.getFunctionManager().getFunctionContaining(a);
            if (f != null && f.getBody().getNumAddresses() < 0x1000 && decompiled.add(f.getEntryPoint())) {
                println("\n===== DECOMP " + f.getName() + "@" + f.getEntryPoint() + " =====");
                DecompileResults result = dec.decompileFunction(f, 120, monitor);
                if (result.decompileCompleted()) println(result.getDecompiledFunction().getC());
                else println("DECOMPILE FAILED: " + result.getErrorMessage());
            }
        }
        dec.dispose();
    }
}
