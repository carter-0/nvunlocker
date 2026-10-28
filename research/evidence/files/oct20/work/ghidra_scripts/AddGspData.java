import ghidra.app.script.GhidraScript;
import ghidra.program.model.mem.MemoryBlock;
import java.io.File;
import java.io.FileInputStream;

public class AddGspData extends GhidraScript {
    @Override
    public void run() throws Exception {
        String path = getScriptArgs()[0];
        File file = new File(path);
        try (FileInputStream input = new FileInputStream(file)) {
            MemoryBlock block = currentProgram.getMemory().createInitializedBlock(
                "GSP_RM_RODATA_DATA", toAddr(0x0401e000L), input,
                file.length(), monitor, false);
            block.setRead(true);
            block.setWrite(false);
            block.setExecute(false);
        }
        println("Added GSP RM rodata/data: " + file.length() + " bytes");
    }
}
