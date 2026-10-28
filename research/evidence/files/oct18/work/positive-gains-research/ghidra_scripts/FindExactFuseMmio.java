import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;

import java.util.LinkedHashSet;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FindExactFuseMmio extends GhidraScript {
    private static final Pattern MEM=Pattern.compile("(?:lbu|lhu|lw|lwu|ld|sb|sh|sw|sd) [^,]+,(-?0x[0-9a-f]+)\\(([^)]+)\\)");
    private static final Pattern LUI=Pattern.compile("(?:c\\.)?lui ([^,]+),0x([0-9a-f]+)");
    private boolean target(long a){return a==0x820350L||a==0x8205c4L||a==0x82081cL||a==0x820838L||a==0x820a24L||a==0x820a40L||a==0x820c1cL||a==0x820c38L||a==0x820c3cL||a==0x820c48L;}
    private long num(String s){boolean n=s.startsWith("-");if(n)s=s.substring(1);long v=Long.parseLong(s.substring(2),16);return n?-v:v;}
    @Override public void run()throws Exception{
        Set<Function> fs=new LinkedHashSet<>();InstructionIterator it=currentProgram.getListing().getInstructions(true);
        while(it.hasNext()&&!monitor.isCancelled()){
            Instruction ins=it.next();Matcher m=MEM.matcher(ins.toString());if(!m.matches())continue;String base=m.group(2);long off=num(m.group(1));
            Instruction p=ins.getPrevious();for(int i=0;i<16&&p!=null;i++,p=p.getPrevious()){
                Matcher l=LUI.matcher(p.toString());if(l.matches()&&l.group(1).equals(base)){
                    long hi=Long.parseLong(l.group(2),16);if((hi&0x80000)!=0)hi-=0x100000;long addr=(hi<<12)+off;
                    if(target(addr)){Function f=getFunctionContaining(ins.getAddress());println("HIT addr=0x"+Long.toHexString(addr)+" "+ins.getAddress()+" "+ins+" base="+p.getAddress()+" "+p+" function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()));if(f!=null)fs.add(f);}break;
                }
            }
        }
        DecompInterface d=new DecompInterface();d.openProgram(currentProgram);
        for(Function f:fs){println("\n===== "+f.getName()+"@"+f.getEntryPoint()+" =====");DecompileResults r=d.decompileFunction(f,180,monitor);println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());}
        d.dispose();
    }
}
