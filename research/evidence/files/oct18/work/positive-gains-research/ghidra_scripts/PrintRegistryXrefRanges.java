import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class PrintRegistryXrefRanges extends GhidraScript {
    @Override public void run() throws Exception {
        long[][] ranges = {{0x01aac220L,0x01aac290L},{0x01000000L,0x02000000L}};
        for (int r=0;r<ranges.length;r++) {
            Address start=toAddr(ranges[r][0]), end=toAddr(ranges[r][1]);
            InstructionIterator it=getInstructionAt(start)!=null
                ? currentProgram.getListing().getInstructions(start,true)
                : currentProgram.getListing().getInstructions(true);
            while(it.hasNext()&&!monitor.isCancelled()) {
                Instruction ins=it.next(); long pc=ins.getAddress().getOffset();
                if(pc<ranges[r][0]) continue; if(pc>=ranges[r][1]) break;
                if(r==0 || ins.toString().contains("0xe5f") || ins.toString().contains("0x723") ||
                   ins.toString().contains("e5f") || ins.toString().contains("723"))
                    println(ins.getAddress()+"  "+ins);
            }
        }
    }
}
