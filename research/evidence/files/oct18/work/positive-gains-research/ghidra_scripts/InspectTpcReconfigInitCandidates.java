import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;
import ghidra.program.model.symbol.Reference;
import java.util.LinkedHashMap;
import java.util.Map;

public class InspectTpcReconfigInitCandidates extends GhidraScript {
    public void run() throws Exception {
        long[] hits = {0x014a843cL, 0x014e5128L, 0x014e529eL};
        Map<String, Function> fs = new LinkedHashMap<>();
        for (long h : hits) {
            Address a = toAddr(h);
            println("\n===== HIT " + a + " =====");
            Function f = getFunctionContaining(a);
            println("containing=" + (f == null ? "<none>" : f.getName()+"@"+f.getEntryPoint()));
            FunctionIterator prev = currentProgram.getFunctionManager().getFunctions(a, false);
            for (int i=0; i<4 && prev.hasNext(); i++) {
                Function p=prev.next(); println("prev="+p.getName()+"@"+p.getEntryPoint()+" end="+p.getBody().getMaxAddress()); fs.put(p.getEntryPoint().toString(),p);
            }
            FunctionIterator next = currentProgram.getFunctionManager().getFunctions(a, true);
            for (int i=0; i<4 && next.hasNext(); i++) {
                Function n=next.next(); println("next="+n.getName()+"@"+n.getEntryPoint()+" end="+n.getBody().getMaxAddress());
            }
        }
        DecompInterface d=new DecompInterface(); d.openProgram(currentProgram);
        for(Function f:fs.values()) {
            if (f.getEntryPoint().getOffset() < 0x014e0000L || f.getEntryPoint().getOffset()>0x014e6000L) continue;
            println("\n===== DECOMP "+f.getName()+"@"+f.getEntryPoint()+" =====");
            for(Reference r:getReferencesTo(f.getEntryPoint())) println("XREF "+r.getFromAddress()+" "+r.getReferenceType());
            DecompileResults r=d.decompileFunction(f,300,monitor);
            println(r.decompileCompleted()?r.getDecompiledFunction().getC():"FAILED "+r.getErrorMessage());
        }
        d.dispose();
    }
}
