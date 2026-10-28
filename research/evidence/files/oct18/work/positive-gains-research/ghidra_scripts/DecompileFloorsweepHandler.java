import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;
import java.util.HashSet;
import java.util.Set;

public class DecompileFloorsweepHandler extends GhidraScript {
    private static final long[] TARGETS={0x01475b84L,0x014700bcL,0x01475b84L};
    private void out(DecompInterface d,Function f,Set<Address>s)throws Exception{if(f==null||!s.add(f.getEntryPoint()))return;println("\n===== "+f.getName()+"@"+f.getEntryPoint()+" =====");DecompileResults r=d.decompileFunction(f,240,monitor);println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());}
    @Override public void run()throws Exception{DecompInterface d=new DecompInterface();d.openProgram(currentProgram);Set<Address>s=new HashSet<>();for(long x:TARGETS){Address a=toAddr(x);Function f=getFunctionAt(a);if(f==null){disassemble(a);f=createFunction(a,null);}out(d,f,s);ReferenceIterator rs=currentProgram.getReferenceManager().getReferencesTo(a);while(rs.hasNext()){Reference r=rs.next();println("REF "+r);out(d,getFunctionContaining(r.getFromAddress()),s);}}d.dispose();}
}
