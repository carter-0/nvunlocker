import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;

public class DecompileAd102TopologyInit extends GhidraScript {
    @Override
    public void run() throws Exception {
        Address start = toAddr(0x014702f0L);
        Address end = toAddr(0x01470b40L);
        Function old = getFunctionContaining(start);
        if (old != null && !old.getEntryPoint().equals(start)) {
            println("REMOVING OVERLAPPING " + old.getName() + "@" + old.getEntryPoint());
            currentProgram.getFunctionManager().removeFunction(old.getEntryPoint());
        }
        clearListing(start, end);
        if (!disassemble(start)) {
            println("DISASSEMBLY FAILED AT " + start);
            return;
        }
        Function f = getFunctionAt(start);
        if (f == null) f = createFunction(start, "ad102TopologyInit");
        println("FUNCTION " + f.getName() + "@" + f.getEntryPoint() +
                " BODY=" + f.getBody());
        Address printStart = toAddr(0x01470360L);
        Address printEnd = toAddr(0x01470470L);
        Instruction ins = getInstructionAt(printStart);
        if (ins == null) ins = getInstructionContaining(printStart);
        while (ins != null && ins.getAddress().compareTo(printEnd) < 0) {
            println(ins.getAddress() + " " + ins);
            ins = ins.getNext();
        }
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        DecompileResults result = decompiler.decompileFunction(f, 300, monitor);
        println(result.decompileCompleted() ? result.getDecompiledFunction().getC()
                                           : "DECOMPILE FAILED: " + result.getErrorMessage());
        decompiler.dispose();
    }
}
