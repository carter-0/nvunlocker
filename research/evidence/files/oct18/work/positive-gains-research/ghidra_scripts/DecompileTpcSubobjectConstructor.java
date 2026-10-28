import ghidra.app.decompiler.*;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.*;

public class DecompileTpcSubobjectConstructor extends GhidraScript {
 public void run() throws Exception {
   long[] as={0x014e50e4L,0x014e4fa4L};
   DecompInterface d=new DecompInterface(); d.openProgram(currentProgram);
   for(long a:as){
     Function f=getFunctionAt(toAddr(a));
     if(f==null){disassemble(toAddr(a));f=createFunction(toAddr(a),"tpcSubobjectInit_"+Long.toHexString(a));}
     println("\n===== "+f.getName()+"@"+f.getEntryPoint()+" end="+f.getBody().getMaxAddress()+" =====");
     for(Reference r:getReferencesTo(f.getEntryPoint())) println("XREF "+r.getFromAddress()+" "+r.getReferenceType()+" caller="+getFunctionContaining(r.getFromAddress()));
     DecompileResults x=d.decompileFunction(f,300,monitor); println(x.decompileCompleted()?x.getDecompiledFunction().getC():"FAIL "+x.getErrorMessage());
   }
   d.dispose();
 }
}
