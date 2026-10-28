import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class InspectFunctionOffsets extends GhidraScript {
 @Override public void run()throws Exception{for(String s:getScriptArgs()){Address a=toAddr(Long.decode(s));Function f=getFunctionAt(a);println("FUNCTION "+f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress());InstructionIterator it=currentProgram.getListing().getInstructions(f.getBody(),true);while(it.hasNext()){Instruction i=it.next();String x=i.toString();if(!(x.contains("0x298(")||x.contains("0x2a0(")))continue;println("\nHIT "+i.getAddress()+" "+i);Instruction p=i;for(int n=0;n<12&&p.getPrevious()!=null;n++)p=p.getPrevious();for(int n=0;n<30&&p!=null;n++,p=p.getNext())println((p.equals(i)?"> ":"  ")+p.getAddress()+" "+p);}}}
}
