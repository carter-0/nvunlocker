import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;

public class DumpTopologyRegistryWindows extends GhidraScript {
    private static final long[] HITS = {
        0x147d65cL, 0x147d7e8L, 0x147da2eL, 0x147da7cL,
        0x147dfe4L, 0x147e010L, 0x147e1a2L,
        0x14f6030L, 0x14f6052L, 0x1aac334L, 0x1aae042L
    };

    @Override public void run() throws Exception {
        for (long raw : HITS) {
            Address a = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            Function f = getFunctionContaining(a);
            println("\n===== " + a + " function=" +
                (f == null ? "<none>" : f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress()) + " =====");
            Instruction at = currentProgram.getListing().getInstructionAt(a);
            Instruction cur = at;
            for (int n=0; n<45 && cur!=null; n++) cur=cur.getPrevious();
            for (int n=0; n<105 && cur!=null; n++,cur=cur.getNext())
                println((cur.getAddress().equals(a) ? ">> " : "   ") + cur.getAddress()+"  "+cur);
        }
    }
}
