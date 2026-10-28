import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;

public class CreateAndDecompileFuseRoutine extends GhidraScript {
    @Override
    public void run() throws Exception {
        Address address = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(0x0140a380L);
        Function f = currentProgram.getFunctionManager().getFunctionAt(address);
        if (f == null) f = createFunction(address, "fuseRegisterBatchOperation");
        println("FUNCTION " + f.getName() + "@" + f.getEntryPoint());
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        DecompileResults result = decompiler.decompileFunction(f, 300, monitor);
        if (result.decompileCompleted()) println(result.getDecompiledFunction().getC());
        else println("DECOMPILE FAILED: " + result.getErrorMessage());
        decompiler.dispose();
    }
}
