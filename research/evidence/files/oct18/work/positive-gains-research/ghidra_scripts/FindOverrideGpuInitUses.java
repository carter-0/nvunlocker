import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class FindOverrideGpuInitUses extends GhidraScript {
    @Override public void run() throws Exception {
        InstructionIterator it=currentProgram.getListing().getInstructions(true);
        while(it.hasNext()&&!monitor.isCancelled()) {
            Instruction ins=it.next();
            long a=ins.getAddress().getOffset();
            if(a<0x1400000L || a>=0x1600000L) continue;
            String s=ins.toString();
            if(!(s.matches("^(ld|lw|lwu|sd|sw) .*0x5(40|48|4c)\\(.*\\)$"))) continue;
            println("\n===== CANDIDATE "+ins.getAddress()+" "+ins+" =====");
            Function f=getFunctionContaining(ins.getAddress());
            println("function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress()));
            Instruction p=ins;
            for(int n=0;n<14&&p!=null;n++)p=p.getPrevious();
            for(int n=0;n<30&&p!=null;n++,p=p.getNext())
                println((p.getAddress().equals(ins.getAddress())?">> ":"   ")+p.getAddress()+"  "+p);
        }
    }
}
