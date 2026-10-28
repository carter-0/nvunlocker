import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Data;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;
import java.util.HashSet;
import java.util.Set;

public class DecompileOverrideGpuInit extends GhidraScript {
    private static final String[] TARGETS = {
        "OverrideGpuInit", "RmGrRegInitOverride", "RMDisableFeatureDisablement",
        "RMDebugSMCDynamicTpcFs", "RMDebugOverrideSMCHwGpcReorder",
        "RMGpcTileMap", "RmVirtualTpcEnumerationType"
    };
    private boolean wanted(String v) {
        for (String t: TARGETS) if (v.equals(t)) return true;
        return false;
    }
    public void run() throws Exception {
        DecompInterface d = new DecompInterface(); d.openProgram(currentProgram);
        Set<Address> emitted = new HashSet<>();
        for (Data data: currentProgram.getListing().getDefinedData(true)) {
            Object vo=data.getValue(); if (vo==null || !wanted(vo.toString())) continue;
            println("\n===== STRING "+vo+" @ "+data.getAddress()+" =====");
            ReferenceIterator it=currentProgram.getReferenceManager().getReferencesTo(data.getAddress());
            while(it.hasNext()) {
                Reference r=it.next(); Function f=currentProgram.getFunctionManager().getFunctionContaining(r.getFromAddress());
                println("XREF "+r.getFromAddress()+" function="+(f==null?"<none>":f.getName()+"@"+f.getEntryPoint()));
                if(f==null || !emitted.add(f.getEntryPoint())) continue;
                DecompileResults z=d.decompileFunction(f,300,monitor);
                println(z.decompileCompleted()?z.getDecompiledFunction().getC():"FAIL "+z.getErrorMessage());
            }
        }
        d.dispose();
    }
}
