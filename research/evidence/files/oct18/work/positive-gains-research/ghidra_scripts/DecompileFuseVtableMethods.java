import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.SourceType;

public class DecompileFuseVtableMethods extends GhidraScript {
    private Function ensure(long value, String name) throws Exception {
        Address address = toAddr(value);
        Function function = getFunctionAt(address);
        if (function == null) {
            disassemble(address);
            function = createFunction(address, name);
        } else if (function.getName().startsWith("FUN_") || function.getName().startsWith("LAB_")) {
            function.setName(name, SourceType.USER_DEFINED);
        }
        return function;
    }

    @Override
    public void run() throws Exception {
        long[][] targets = {
            {0x01400c54L, 0}, {0x01400c7cL, 1}, {0x0140525cL, 2},
            {0x01400c00L, 3}, {0x01400b58L, 4}, {0x01400bacL, 5},
            {0x019ab9f8L, 6}, {0x019abaa8L, 7}, {0x019a63b8L, 8},
            {0x0140a700L, 9}, {0x01409368L, 10}
        };
        String[] names = {
            "fuseVtablePreBatch", "fuseVtableGetBatchRecords", "fuseVtablePostBatch",
            "fuseVtableAux0", "fuseVtableAux1", "fuseVtableAux2",
            "fuseVtableStub0", "fuseVtableStub1", "fuseVtableStub2",
            "fuseVtableVariant0", "fuseVtableVariant1"
        };
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        for (long[] target : targets) {
            Function function = ensure(target[0], names[(int)target[1]]);
            println("\n===== " + function.getName() + " @ " + function.getEntryPoint() + " =====");
            for (Reference reference : getReferencesTo(function.getEntryPoint())) {
                Function caller = getFunctionContaining(reference.getFromAddress());
                println("XREF " + reference.getFromAddress() + " " + reference.getReferenceType() +
                        " caller=" + (caller == null ? "<none>" : caller.getName()+"@"+caller.getEntryPoint()));
            }
            DecompileResults result = decompiler.decompileFunction(function, 180, monitor);
            println(result.decompileCompleted() ? result.getDecompiledFunction().getC() :
                    "FAILED: " + result.getErrorMessage());
        }
        decompiler.dispose();
    }
}
