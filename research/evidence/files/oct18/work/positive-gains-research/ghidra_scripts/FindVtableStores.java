import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class FindVtableStores extends GhidraScript {
  @Override public void run()throws Exception{InstructionIterator it=currentProgram.getListing().getInstructions(true);while(it.hasNext()&&!monitor.isCancelled()){Instruction ins=it.next();String s=ins.toString();if(!(s.startsWith("sd ")&&(s.contains(",0x298(")||s.contains(",0x2a0("))))continue;Function f=getFunctionContaining(ins.getAddress());println("\nHIT "+ins.getAddress()+" "+ins+" function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()));Instruction p=ins;for(int i=0;i<8&&p.getPrevious()!=null;i++)p=p.getPrevious();for(int i=0;i<18&&p!=null;i++,p=p.getNext())println((p.equals(ins)?"> ":"  ")+p.getAddress()+" "+p);}}
}
