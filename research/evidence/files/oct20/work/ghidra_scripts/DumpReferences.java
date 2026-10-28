import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.symbol.Reference;
import java.io.FileWriter;
import java.io.PrintWriter;

public class DumpReferences extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        try (PrintWriter out = new PrintWriter(new FileWriter(args[0]))) {
            for (int i = 1; i < args.length; i++) {
                Address address = toAddr(Long.decode(args[i]));
                out.println("===== " + address + " =====");
                int count = 0;
                for (Reference reference : getReferencesTo(address)) {
                    out.println(reference.getFromAddress() + " " + reference.getReferenceType());
                    count++;
                }
                out.println("count=" + count);
            }
        }
    }
}
