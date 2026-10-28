import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;
import java.io.FileWriter;
import java.io.PrintWriter;

public class ProbeGspFunction extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        try (PrintWriter out = new PrintWriter(new FileWriter(args[0]))) {
            for (int i = 1; i < args.length; i++) {
                Address address = toAddr(Long.decode(args[i]));
                Function inside = getFunctionContaining(address);
                FunctionIterator prevIter = currentProgram.getFunctionManager().getFunctions(address, false);
                FunctionIterator nextIter = currentProgram.getFunctionManager().getFunctions(address, true);
                Function before = prevIter.hasNext() ? prevIter.next() : null;
                Function after = nextIter.hasNext() ? nextIter.next() : null;
                out.println(address + " inside=" + (inside == null ? "none" : inside.getEntryPoint())
                    + " before=" + (before == null ? "none" : before.getEntryPoint())
                    + " after=" + (after == null ? "none" : after.getEntryPoint()));
            }
        }
    }
}
