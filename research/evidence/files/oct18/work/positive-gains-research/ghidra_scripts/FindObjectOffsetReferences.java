import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import ghidra.program.model.scalar.Scalar;

public class FindObjectOffsetReferences extends GhidraScript {
    private static final long[] TARGETS = { 0x540L, 0x548L, 0x54cL };
    @Override public void run() throws Exception {
        InstructionIterator it = currentProgram.getListing().getInstructions(true);
        while (it.hasNext() && !monitor.isCancelled()) {
            Instruction ins = it.next();
            boolean hit = false;
            for (int op=0; op<ins.getNumOperands(); op++) for (Object o: ins.getOpObjects(op)) {
                if (o instanceof Scalar) {
                    long v=((Scalar)o).getSignedValue();
                    for (long t:TARGETS) if (v==t) hit=true;
                }
            }
            if (hit) {
                Function f=getFunctionContaining(ins.getAddress());
                println(ins.getAddress()+"  "+ins+" function="+
                    (f==null?"<none>":f.getName()+"@"+f.getEntryPoint()+".."+f.getBody().getMaxAddress()));
            }
        }
    }
}
