import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;

public class MapAd102TopologyRegisterHits extends GhidraScript {
    private static final long[] HITS = {
        0x149fd86L, 0x149fe64L, 0x14ae7eeL, 0x14b1338L,
        0x14b2446L, 0x14bcda0L, 0x14d2c8cL, 0x14d311cL,
        0x14d92dcL, 0x1536b78L, 0x154ea20L, 0x154ea6cL
    };

    @Override
    public void run() throws Exception {
        for (long raw : HITS) {
            Address a = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            Function f = currentProgram.getFunctionManager().getFunctionContaining(a);
            Instruction i = currentProgram.getListing().getInstructionAt(a);
            println(a + " instruction=" + (i == null ? "<none>" : i.toString()) +
                " function=" + (f == null ? "<none>" : f.getName() + "@" + f.getEntryPoint() + ".." + f.getBody().getMaxAddress()));
        }
    }
}
