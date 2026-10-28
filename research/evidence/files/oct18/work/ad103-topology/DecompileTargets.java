import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Listing;

public class DecompileTargets extends GhidraScript {
    private static final long[] TARGETS = {
        0x014f0048L, // constructor containing RMDebugSMCDynamicTpcFs
        0x014dad04L, // NV2080_CTRL_CMD_GR_GET_TPC_RECONFIG_MASK handler
        0x014a3100L, // scalar registry read helper
        0x014777e4L, // constructor containing RmGrRegInitOverride/RMGpcTileMap
        0x01325f94L, // RmGrRegInitOverride field consumer
        0x0136cbccL, // second RmGrRegInitOverride field consumer
        0x014702f0L, // internal static GR floorsweeping masks handler
        0x0146ef6cL, // internal static GR global SM order handler
        0x014da1f0L, // GR mapping control near TPC partition commands
        0x014e75c4L  // GR set TPC partition mode handler
    };

    public void run() throws Exception {
        DecompInterface d = new DecompInterface();
        d.openProgram(currentProgram);
        for (long raw : TARGETS) {
            Address a = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            Function f = currentProgram.getFunctionManager().getFunctionContaining(a);
            if (f == null) {
                disassemble(a);
                f = createFunction(a, null);
            }
            println("\n===== TARGET " + a + " function=" +
                    (f == null ? "<none>" : f.getName() + "@" + f.getEntryPoint()) + " =====");
            if (f != null) {
                DecompileResults r = d.decompileFunction(f, 300, monitor);
                println(r.decompileCompleted() ? r.getDecompiledFunction().getC() :
                        "FAIL " + r.getErrorMessage());
            }
        }
        d.dispose();
    }
}
