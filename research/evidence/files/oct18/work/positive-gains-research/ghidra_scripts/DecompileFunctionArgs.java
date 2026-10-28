import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;

public class DecompileFunctionArgs extends GhidraScript {
  @Override public void run()throws Exception{DecompInterface d=new DecompInterface();d.openProgram(currentProgram);for(String s:getScriptArgs()){Address a=toAddr(Long.decode(s));Function f=getFunctionAt(a);if(f==null){disassemble(a);f=createFunction(a,null);}println("\n===== "+f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress()+" =====");Instruction p=getInstructionAt(a);for(int i=0;i<160&&p!=null;i++,p=p.getNext()){println(p.getAddress()+" "+p);if(i>0&&p.getFlowType().isTerminal())break;}DecompileResults r=d.decompileFunction(f,60,monitor);println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());}d.dispose();}
}
