import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.Listing;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.symbol.Reference;
import ghidra.util.task.ConsoleTaskMonitor;

public class AnalyzeFuseBatchCallers extends GhidraScript {
    private String readCString(Address address, int limit) throws Exception {
        Memory memory = currentProgram.getMemory();
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < limit; i++) {
            int value = memory.getByte(address.add(i)) & 0xff;
            if (value == 0) break;
            out.append(value >= 0x20 && value < 0x7f ? (char)value : '.');
        }
        return out.toString();
    }

    private void decompile(Function function, DecompInterface decompiler) {
        if (function == null) return;
        DecompileResults result = decompiler.decompileFunction(function, 120, monitor);
        println("\n===== " + function.getName() + " @ " + function.getEntryPoint() + " =====");
        if (result.decompileCompleted()) {
            println(result.getDecompiledFunction().getC());
        } else {
            println("DECOMPILE FAILED: " + result.getErrorMessage());
        }
    }

    @Override
    public void run() throws Exception {
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        Address target = toAddr(0x0140a380L);
        println("TARGET " + getFunctionAt(target));
        for (Reference reference : getReferencesTo(target)) {
            Address from = reference.getFromAddress();
            Function caller = getFunctionContaining(from);
            println("XREF " + from + " type=" + reference.getReferenceType() +
                    " caller=" + (caller == null ? "<none>" : caller.getName() + "@" + caller.getEntryPoint()));
            decompile(caller, decompiler);
        }

        // Also search instructions whose operand text names the entry point. This
        // catches references that analysis did not turn into a formal xref.
        Listing listing = currentProgram.getListing();
        for (Instruction instruction : listing.getInstructions(true)) {
            String text = instruction.toString();
            if (text.contains("0140a380") || text.contains("fuseRegisterBatchOperation")) {
                println("TEXTREF " + instruction.getAddress() + " " + text);
                decompile(getFunctionContaining(instruction.getAddress()), decompiler);
            }
        }

        long[] strings = {0x20285a00L, 0x20285a18L, 0x20285a30L, 0x20285a48L,
                          0x20285a60L, 0x20285a78L, 0x20285a90L};
        for (long value : strings) {
            Address address = toAddr(value);
            println("STRING " + address + " = " + readCString(address, 512));
        }
        decompiler.dispose();
    }
}
