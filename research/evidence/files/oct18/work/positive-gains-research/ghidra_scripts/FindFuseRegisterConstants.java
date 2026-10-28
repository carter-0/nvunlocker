import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import ghidra.program.model.scalar.Scalar;

import java.util.LinkedHashSet;
import java.util.Set;

public class FindFuseRegisterConstants extends GhidraScript {
    private static final long[] TARGETS = {
        0x820000L, 0x820040L, 0x820078L, 0x82007cL, 0x820080L,
        0x820084L, 0x820350L, 0x8205c4L, 0x82081cL, 0x820838L,
        0x820a40L, 0x820c1cL, 0x820c38L, 0x110100L
    };

    private boolean target(long v) {
        v &= 0xffffffffL;
        for (long t : TARGETS) if (v == t) return true;
        // RISC-V LUI operands are represented as the upper 20-bit immediate.
        if (v == 0x820L || v == 0x823L || v == 0x110L) return true;
        return false;
    }

    @Override
    public void run() throws Exception {
        Set<Function> functions = new LinkedHashSet<>();
        InstructionIterator iter = currentProgram.getListing().getInstructions(true);
        while (iter.hasNext() && !monitor.isCancelled()) {
            Instruction ins = iter.next();
            boolean hit = false;
            for (int op = 0; op < ins.getNumOperands(); op++) {
                for (Object obj : ins.getOpObjects(op)) {
                    if (obj instanceof Scalar && target(((Scalar)obj).getUnsignedValue())) {
                        hit = true;
                    }
                }
            }
            if (hit) {
                Function f = currentProgram.getFunctionManager().getFunctionContaining(ins.getAddress());
                println("HIT " + ins.getAddress() + " " + ins + " function=" +
                    (f == null ? "<none>" : f.getName() + "@" + f.getEntryPoint()));
                if (f != null) functions.add(f);
            }
        }

        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        for (Function f : functions) {
            println("\n===== " + f.getName() + "@" + f.getEntryPoint() + " =====");
            DecompileResults result = decompiler.decompileFunction(f, 180, monitor);
            if (result.decompileCompleted()) println(result.getDecompiledFunction().getC());
            else println("DECOMPILE FAILED: " + result.getErrorMessage());
        }
        decompiler.dispose();
    }
}
