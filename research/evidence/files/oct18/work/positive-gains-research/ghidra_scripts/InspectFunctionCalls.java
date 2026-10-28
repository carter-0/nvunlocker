import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

public class InspectFunctionCalls extends GhidraScript {
 @Override public void run()throws Exception{for(String s:getScriptArgs()){Address a=toAddr(Long.decode(s));Function f=getFunctionAt(a);println("FUNCTION "+(f==null?a:f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress()));if(f==null)continue;InstructionIterator it=currentProgram.getListing().getInstructions(f.getBody(),true);while(it.hasNext()){Instruction i=it.next();if(!i.getFlowType().isCall())continue;Address[] x=i.getFlows();println(i.getAddress()+" "+i+" -> "+(x.length==0?"<indirect>":x[0].toString()));}}}
}
