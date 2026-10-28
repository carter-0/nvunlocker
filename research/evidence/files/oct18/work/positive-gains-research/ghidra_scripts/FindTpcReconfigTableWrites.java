import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import ghidra.program.model.scalar.Scalar;
import java.util.LinkedHashMap;
import java.util.Map;

public class FindTpcReconfigTableWrites extends GhidraScript {
    public void run() throws Exception {
        Map<String, Function> funcs = new LinkedHashMap<>();
        InstructionIterator it = currentProgram.getListing().getInstructions(true);
        while (it.hasNext()) {
            Instruction ins = it.next();
            boolean hit = false;
            for (int i = 0; i < ins.getNumOperands(); i++) {
                for (Object o : ins.getOpObjects(i)) {
                    if (o instanceof Scalar) {
                        long v = ((Scalar)o).getSignedValue();
                        long u = ((Scalar)o).getUnsignedValue();
                        if (v == 0x2b0 || u == 0x2b0 || v == 0x2b8 || u == 0x2b8) hit = true;
                    }
                }
            }
            if (hit) {
                Function f = getFunctionContaining(ins.getAddress());
                println("HIT " + ins.getAddress() + " " + ins + " function=" +
                        (f == null ? "<none>" : f.getName()+"@"+f.getEntryPoint()));
                if (f != null) funcs.put(f.getEntryPoint().toString(), f);
            }
        }
        boolean doDecompile = false;
        if (!doDecompile) return;
        DecompInterface d = new DecompInterface();
        d.openProgram(currentProgram);
        for (Function f : funcs.values()) {
            println("\n===== " + f.getName() + " @ " + f.getEntryPoint() + " =====");
            DecompileResults r = d.decompileFunction(f, 300, monitor);
            println(r.decompileCompleted() ? r.getDecompiledFunction().getC() : "FAILED: "+r.getErrorMessage());
        }
        d.dispose();
    }
}
