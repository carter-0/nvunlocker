import ghidra.app.decompiler.*;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.*;

public class DecompileGspFaultPc extends GhidraScript {
 public void run() throws Exception {
   long[] starts={0x01438c2cL};
   for (long x: starts) {
     Address a=toAddr(x);
     if (getFunctionAt(a)==null) createFunction(a,null);
   }
   long[] pcs={0x0142e594L,0x01b88ff4L,0x01b89248L,0x01b89398L};
   DecompInterface d=new DecompInterface();d.openProgram(currentProgram);
   for(long x:pcs){
     Address a=toAddr(x);Function f=getFunctionContaining(a);
     println("PC "+a+" containing="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()+" end="+f.getBody().getMaxAddress()));
     if(f==null){FunctionIterator it=currentProgram.getFunctionManager().getFunctions(a,false);if(it.hasNext())f=it.next();}
     if(f!=null){DecompileResults r=d.decompileFunction(f,300,monitor);println(r.decompileCompleted()?r.getDecompiledFunction().getC():"FAIL "+r.getErrorMessage());}
   }d.dispose();
 }
}
