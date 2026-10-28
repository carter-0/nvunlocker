import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class InspectFunctionStores extends GhidraScript {
  @Override public void run()throws Exception{
    String[] args=getScriptArgs();long raw=Long.decode(args[0]);Address a=toAddr(raw);Function f=getFunctionAt(a);if(f==null){disassemble(a);f=createFunction(a,null);}println("FUNCTION "+f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress());
    InstructionIterator it=currentProgram.getListing().getInstructions(f.getBody(),true);
    while(it.hasNext()&&!monitor.isCancelled()){Instruction ins=it.next();String s=ins.toString();if(!(s.contains("0x298(")||s.contains("0x2a0(")||s.contains("0x290(")||s.contains("0x2a8(")))continue;println("\nHIT "+ins.getAddress()+" "+ins);Instruction p=ins;for(int i=0;i<10&&p.getPrevious()!=null;i++)p=p.getPrevious();for(int i=0;i<24&&p!=null;i++,p=p.getNext())println((p.equals(ins)?"> ":"  ")+p.getAddress()+" "+p);}
  }
}
