import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class PrintAddressRange extends GhidraScript {
    @Override
    public void run() throws Exception {
        Address start = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(0x014e4f00L);
        Address end = currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(0x014e53f4L);
        InstructionIterator it = currentProgram.getListing().getInstructions(start, true);
        while (it.hasNext()) {
            Instruction ins = it.next();
            if (ins.getAddress().compareTo(end) >= 0) break;
            println(ins.getAddress() + "  " + ins);
        }
    }
}
