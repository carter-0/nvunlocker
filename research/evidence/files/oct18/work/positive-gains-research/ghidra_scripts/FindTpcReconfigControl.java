import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.address.AddressSet;
import ghidra.program.model.listing.Function;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.mem.MemoryBlock;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;
import java.util.HashSet;
import java.util.Set;

public class FindTpcReconfigControl extends GhidraScript {
    private long u32(Memory memory, Address address) throws Exception {
        long value = 0;
        for (int i=0;i<4;i++) value |= (long)(memory.getByte(address.add(i)) & 0xff) << (8*i);
        return value;
    }
    private long u64(Memory memory, Address address) throws Exception {
        return u32(memory,address) | (u32(memory,address.add(4)) << 32);
    }
    @Override public void run() throws Exception {
        Memory memory=currentProgram.getMemory();
        byte[] needle={(byte)0x3b,0x12,(byte)0x80,0x20};
        byte[] mask={(byte)0xff,(byte)0xff,(byte)0xff,(byte)0xff};
        DecompInterface decompiler=new DecompInterface();decompiler.openProgram(currentProgram);
        Set<Address> done=new HashSet<>();
        for (MemoryBlock block:memory.getBlocks()) {
            if (!block.isInitialized()) continue;
            Address cursor=block.getStart();
            while (cursor!=null && cursor.compareTo(block.getEnd())<=0) {
                Address hit=memory.findBytes(cursor,block.getEnd(),needle,mask,true,monitor);
                if (hit==null) break;
                println("\n===== CMD HIT "+hit+" block="+block.getName()+" =====");
                Address start=hit.subtract(Math.min(64,hit.subtract(block.getStart())));
                for(Address a=start;a.compareTo(hit.add(96))<0 && a.compareTo(block.getEnd())<=0;a=a.add(8))
                    println(String.format("%s  %016x",a,u64(memory,a)));
                ReferenceIterator refs=currentProgram.getReferenceManager().getReferencesTo(hit);
                while(refs.hasNext()) {
                    Reference ref=refs.next();Function fn=getFunctionContaining(ref.getFromAddress());
                    println("XREF "+ref.getFromAddress()+" "+ref.getReferenceType()+" caller="+
                            (fn==null?"<none>":fn.getName()+"@"+fn.getEntryPoint()));
                    if(fn!=null && done.add(fn.getEntryPoint())) {
                        DecompileResults result=decompiler.decompileFunction(fn,180,monitor);
                        println(result.decompileCompleted()?result.getDecompiledFunction().getC():result.getErrorMessage());
                    }
                }
                Function containing=getFunctionContaining(hit);
                if(containing!=null && done.add(containing.getEntryPoint())) {
                    DecompileResults result=decompiler.decompileFunction(containing,180,monitor);
                    println(result.decompileCompleted()?result.getDecompiledFunction().getC():result.getErrorMessage());
                }
                cursor=hit.add(1);
            }
        }
        decompiler.dispose();
    }
}
