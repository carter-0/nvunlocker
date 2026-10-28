import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.FunctionIterator;

public class DecompileContaining extends GhidraScript {
    @Override
    public void run() throws Exception {
        DecompInterface d = new DecompInterface();
        d.openProgram(currentProgram);
        for (String s : getScriptArgs()) {
            Address a = toAddr(Long.decode(s));
            Function f = getFunctionContaining(a);
            if (f == null) {
                FunctionIterator it = currentProgram.getFunctionManager()
                    .getFunctions(a, false);
                if (it.hasNext()) f = it.next();
                println("NEAREST-BEFORE " + f);
            }
            println("TARGET " + a + " FUNCTION " + f);
            if (f == null) continue;
            Instruction p = getInstructionAt(a.subtract(0x80));
            if (p == null) p = getInstructionContaining(a.subtract(0x80));
            for (int i = 0; i < 160 && p != null; i++, p = p.getNext())
                println(p.getAddress() + " " + p);
            DecompileResults r = d.decompileFunction(f, 90, monitor);
            println(r.decompileCompleted() ? r.getDecompiledFunction().getC()
                                           : r.getErrorMessage());
        }
        d.dispose();
    }
}
