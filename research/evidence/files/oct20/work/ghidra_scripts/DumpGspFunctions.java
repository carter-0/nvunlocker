import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import java.io.FileWriter;
import java.io.PrintWriter;

public class DumpGspFunctions extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        try (PrintWriter out = new PrintWriter(new FileWriter(args[0]))) {
            DecompInterface decompiler = new DecompInterface();
            decompiler.openProgram(currentProgram);
            for (int i = 1; i < args.length; i++) {
                Address address = toAddr(Long.decode(args[i]));
                Function function = getFunctionContaining(address);
                out.println("===== " + args[i] + " =====");
                if (function == null) {
                    out.println("Creating function at target address");
                    disassemble(address);
                    function = createFunction(address, "target_" + i);
                    if (function == null) {
                        out.println("Could not create function");
                        continue;
                    }
                }
                out.println("Function " + function.getName() + " @ " + function.getEntryPoint());
                DecompileResults result = decompiler.decompileFunction(function, 120, monitor);
                if (result.decompileCompleted()) {
                    out.println(result.getDecompiledFunction().getC());
                } else {
                    out.println("Decompilation failed: " + result.getErrorMessage());
                }
            }
            decompiler.dispose();
        }
    }
}
