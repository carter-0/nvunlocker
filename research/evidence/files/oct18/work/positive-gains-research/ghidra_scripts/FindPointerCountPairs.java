import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FindPointerCountPairs extends GhidraScript {
    private static final Pattern PTR=Pattern.compile("^ld [^,]+,0x540\\(([^)]+)\\)$");
    @Override public void run() throws Exception {
        InstructionIterator it=currentProgram.getListing().getInstructions(true);
        while(it.hasNext()&&!monitor.isCancelled()) {
            Instruction ins=it.next();
            Matcher m=PTR.matcher(ins.toString());
            if(!m.matches()) continue;
            String base=m.group(1);
            boolean count=false;
            Instruction q=ins;
            for(int n=0;n<14&&q!=null;n++,q=q.getNext())
                if(q.toString().matches("^lw [^,]+,0x548\\("+Pattern.quote(base)+"\\)$")) count=true;
            if(!count) continue;
            println("\n===== PAIR "+ins.getAddress()+" base="+base+" =====");
            Function f=getFunctionContaining(ins.getAddress());
            println("function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress()));
            Instruction p=ins;
            for(int n=0;n<20&&p!=null;n++)p=p.getPrevious();
            for(int n=0;n<50&&p!=null;n++,p=p.getNext())
                println((p.getAddress().equals(ins.getAddress())?">> ":"   ")+p.getAddress()+"  "+p);
        }
    }
}
