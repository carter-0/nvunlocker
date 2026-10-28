import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Instruction;

public class PrintFuseHitInstructions extends GhidraScript {
    private static final long[] HITS = {
        0x0108e57cL, 0x013ff2d8L, 0x013ff2f8L, 0x014043a6L,
        0x0140a4aaL, 0x0140a50eL, 0x0140a5b4L, 0x0140a64cL,
        0x0144202eL, 0x01463514L, 0x014f9648L, 0x0151e85aL,
        0x01554d46L, 0x01861d26L, 0x018c6cbaL
    };
    @Override
    public void run() throws Exception {
        for (long raw : HITS) {
            Address address = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(raw);
            Instruction hit = currentProgram.getListing().getInstructionAt(address);
            println("\n===== " + address + " =====");
            if (hit == null) { println("<no instruction>"); continue; }
            Instruction first = hit;
            for (int i = 0; i < 8 && first.getPrevious() != null; i++) first = first.getPrevious();
            Instruction cur = first;
            for (int i = 0; i < 20 && cur != null; i++, cur = cur.getNext())
                println((cur.equals(hit) ? "> " : "  ") + cur.getAddress() + "  " + cur);
        }
    }
}
