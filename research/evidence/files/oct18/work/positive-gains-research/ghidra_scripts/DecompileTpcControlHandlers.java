import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.SourceType;

public class DecompileTpcControlHandlers extends GhidraScript {
    private Function ensure(long value, String name) throws Exception {
        Address address = toAddr(value);
        Function function = getFunctionAt(address);
        if (function == null) {
            disassemble(address);
            function = createFunction(address, name);
        }
        if (function != null && (function.getName().startsWith("FUN_") || function.getName().startsWith("LAB_"))) {
            function.setName(name, SourceType.USER_DEFINED);
        }
        return function;
    }

    public void run() throws Exception {
        long[] targets = {0x0146fe50L, 0x01470af0L, 0x014e0698L, 0x014e0aa4L, 0x01371b4cL};
        String[] names = {
            "ctrl20801239Handler", "ctrl2080123aHandler", "getTpcReconfigMaskHandler",
            "ctrl2080123cHandler", "ctrl2080123dHandler"
        };
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        for (int i = 0; i < targets.length; i++) {
            Function function = ensure(targets[i], names[i]);
            println("\n===== " + function.getName() + " @ " + function.getEntryPoint() + " =====");
            for (Reference reference : getReferencesTo(function.getEntryPoint())) {
                Function caller = getFunctionContaining(reference.getFromAddress());
                println("XREF " + reference.getFromAddress() + " " + reference.getReferenceType() +
                        " caller=" + (caller == null ? "<none>" : caller.getName()+"@"+caller.getEntryPoint()));
            }
            DecompileResults result = decompiler.decompileFunction(function, 300, monitor);
            println(result.decompileCompleted() ? result.getDecompiledFunction().getC() :
                    "FAILED: " + result.getErrorMessage());
        }
        decompiler.dispose();
    }
}
