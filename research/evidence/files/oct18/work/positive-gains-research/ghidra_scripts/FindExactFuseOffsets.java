import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

import java.util.LinkedHashSet;
import java.util.Set;

public class FindExactFuseOffsets extends GhidraScript {
    private static final String[] OFFSETS={
        "0x350(","0x5c4(","-0x3e4(","-0x3c8(","-0x3c4(","-0x3b8(",
        "-0x7e4(","-0x7c8(","-0x5dc(","-0x5c0("
    };
    private boolean wanted(String s){for(String x:OFFSETS)if(s.contains(x))return true;return false;}
    @Override public void run() throws Exception {
        Set<Function> fs=new LinkedHashSet<>();
        InstructionIterator it=currentProgram.getListing().getInstructions(true);
        while(it.hasNext()&&!monitor.isCancelled()){
            Instruction ins=it.next(); if(!wanted(ins.toString()))continue;
            Function f=getFunctionContaining(ins.getAddress());
            println("\nHIT "+ins.getAddress()+" "+ins+" function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()));
            Instruction p=ins; for(int i=0;i<12&&p.getPrevious()!=null;i++)p=p.getPrevious();
            for(int i=0;i<25&&p!=null;i++,p=p.getNext()) println((p.equals(ins)?"> ":"  ")+p.getAddress()+" "+p);
            if(f!=null)fs.add(f);
        }
        DecompInterface d=new DecompInterface();d.openProgram(currentProgram);
        for(Function f:fs){println("\n===== "+f.getName()+"@"+f.getEntryPoint()+" =====");DecompileResults r=d.decompileFunction(f,240,monitor);println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());}
        d.dispose();
    }
}
