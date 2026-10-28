import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

import java.util.HashSet;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FindPcRelativeRegistryStrings extends GhidraScript {
    private static final long[] TARGETS={
        0x01e5f0a8L,0x01e723a0L,
        0x01e479d8L,0x01e562b0L
    };
    private static final Pattern AUIPC=Pattern.compile("auipc ([^,]+),0x([0-9a-f]+)");
    private static final Pattern ADDI=Pattern.compile("(?:c\\.)?addi ([^,]+),([^,]+),(-?0x[0-9a-f]+)");
    private long number(String s) {
        boolean neg=s.startsWith("-");
        if(neg)s=s.substring(1);
        long v=Long.parseLong(s.substring(2),16);
        return neg?-v:v;
    }
    @Override public void run() throws Exception {
        DecompInterface d=new DecompInterface(); d.openProgram(currentProgram);
        Set<Address> emitted=new HashSet<>();
        InstructionIterator it=currentProgram.getListing().getInstructions(true);
        while(it.hasNext()&&!monitor.isCancelled()) {
            Instruction ins=it.next(); Matcher m=AUIPC.matcher(ins.toString());
            if(!m.matches())continue;
            String reg=m.group(1); long hi=Long.parseLong(m.group(2),16);
            if((hi&0x80000)!=0)hi-=0x100000;
            Instruction n=ins.getNext();
            for(int i=0;i<4&&n!=null;i++,n=n.getNext()) {
                Matcher a=ADDI.matcher(n.toString());
                if(!a.matches()||!a.group(1).equals(reg)||!a.group(2).equals(reg))continue;
                long target=ins.getAddress().getOffset()+(hi<<12)+number(a.group(3));
                for(long wanted:TARGETS) if(target==wanted) {
                    Function f=getFunctionContaining(ins.getAddress());
                    println("MATCH target="+toAddr(target)+" auipc="+ins.getAddress()+" "+ins+" addi="+n.getAddress()+" "+n+" function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()));
                    if(f!=null&&emitted.add(f.getEntryPoint())) {
                        DecompileResults r=d.decompileFunction(f,240,monitor);
                        println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());
                    }
                }
            }
        }
        d.dispose();
    }
}
