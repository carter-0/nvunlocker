import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;

public class DecompileOverrideGpuInitConsumers extends GhidraScript {
  private static final long[] ADDRS={0x142e594L};
  @Override public void run() throws Exception {
    DecompInterface d=new DecompInterface(); d.openProgram(currentProgram);
    for(long x:ADDRS){
      Address a=currentProgram.getAddressFactory().getDefaultAddressSpace().getAddress(x);
      Function f=getFunctionAt(a);
      println("\n===== "+f.getName()+"@"+a+" =====");
      DecompileResults r=d.decompileFunction(f,180,monitor);
      println(r.decompileCompleted()?r.getDecompiledFunction().getC():r.getErrorMessage());
    }
    d.dispose();
  }
}
