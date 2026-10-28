import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

import java.util.HashSet;
import java.util.Set;

public class FindFeatureDisablementConsumers58095 extends GhidraScript {
    @Override
    public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();
        InstructionIterator instructions = currentProgram.getListing().getInstructions(true);
        while (instructions.hasNext() && !monitor.isCancelled()) {
            Instruction instruction = instructions.next();
            String text = instruction.toString();
            if (!(text.contains("-0x7b6(") || text.contains("0x684a(")))
                continue;
            Function function = getFunctionContaining(instruction.getAddress());
            println("HIT " + instruction.getAddress() + " " + instruction +
                    " function=" + (function == null ? "<none>" :
                        function.getName() + "@" + function.getEntryPoint()));
            Instruction around = instruction;
            for (int i = 0; i < 20 && around.getPrevious() != null; i++)
                around = around.getPrevious();
            for (int i = 0; i < 48 && around != null; i++, around = around.getNext())
                println((around.equals(instruction) ? "> " : "  ") +
                        around.getAddress() + " " + around);
            if (function != null && emitted.add(function.getEntryPoint())) {
                DecompileResults result =
                    decompiler.decompileFunction(function, 300, monitor);
                println(result.decompileCompleted() ?
                    result.getDecompiledFunction().getC() :
                    "DECOMPILE FAILED: " + result.getErrorMessage());
            }
        }
        decompiler.dispose();
    }
}
