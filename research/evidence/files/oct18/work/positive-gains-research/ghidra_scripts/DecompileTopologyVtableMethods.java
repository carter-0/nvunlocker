import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;

public class DecompileTopologyVtableMethods extends GhidraScript {
  private static final long[] A={0x0179be64L,0x017a5a7cL,0x0179b9c0L,0x0179b9e4L,0x017a404cL};
  @Override public void run()throws Exception{DecompInterface d=new DecompInterface();d.openProgram(currentProgram);for(long x:A){Address a=toAddr(x);Function f=getFunctionAt(a);if(f==null){disassemble(a);f=createFunction(a,null);}println("\n===== "+f.getName()+"@"+f.getEntryPoint()+" =====");Instruction p=getInstructionAt(a);for(int i=0;i<100&&p!=null;i++,p=p.getNext()){println(p.getAddress()+" "+p);if(i>0&&p.getFlowType().isTerminal())break;}DecompileResults r=d.decompileFunction(f,240,monitor);println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());}d.dispose();}
}
