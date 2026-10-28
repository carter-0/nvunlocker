import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;

public class DumpFuseBatchRecords extends GhidraScript {
    private long u32(Memory memory, Address address) throws Exception {
        long value = 0;
        for (int i = 0; i < 4; i++) value |= (long)(memory.getByte(address.add(i)) & 0xff) << (8*i);
        return value;
    }

    @Override
    public void run() throws Exception {
        Memory memory = currentProgram.getMemory();
        Address base = toAddr(0x01c5de60L);
        for (int i = 0; i < 0x56; i++) {
            Address record = base.add(i * 24L);
            println(String.format("%02x %s: %08x %08x %08x %08x %08x %08x",
                    i, record, u32(memory, record), u32(memory, record.add(4)),
                    u32(memory, record.add(8)), u32(memory, record.add(12)),
                    u32(memory, record.add(16)), u32(memory, record.add(20))));
        }
    }
}
