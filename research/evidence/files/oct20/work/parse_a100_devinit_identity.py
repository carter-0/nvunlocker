"""Parse GA100 PMU devinit's site map and the early-boot DEVICE_ID snapshot.

The result describes the firmware's controller selection, not physical HBM
presence for a site whose two controllers are disabled.
"""
import json
import re
from pathlib import Path

root = Path(__file__).parent
rom = (root / "a100-vbios-prom.bin").read_bytes()
log = (root / "a100-devinit-id-boot.log").read_text()

# Descriptor: abs 0xc754 + 0x30 header, 0x7780 IMEM, then devinit DMEM.
dmem_start = 0xC754 + 0x30 + 0x7780
site_table = rom[dmem_start + 0x5B8:dmem_start + 0x5B8 + 12]
assert len(site_table) == 12
assert sorted(site_table) == list(range(12)), site_table

records = {}
for site, word0, word1, word2 in re.findall(
    r"A100_DEVINIT_ID: site (\d) ([0-9a-f]{8}) ([0-9a-f]{8}) ([0-9a-f]{8})",
    log,
):
    index = int(site)
    records[index] = [int(word, 16) for word in (word0, word1, word2)]
assert set(records) == set(range(6)), records

fbp_disabled = 0x840
output = []
for site in range(6):
    fbp_pair = list(site_table[site * 2:site * 2 + 2])
    words = records[site]
    failed = words == [0xBADFB] * 3
    output.append({
        "site": site,
        "fbp_pair": fbp_pair,
        "disabled_fbp": [fbp for fbp in fbp_pair if fbp_disabled & (1 << fbp)],
        "device_id_words": [f"0x{word:08x}" for word in words],
        "firmware_query_failed": failed,
        "channel_available": None if failed else (words[0] >> 8) & 0xFF,
    })

assert output[4]["fbp_pair"] == [6, 11]
assert output[4]["firmware_query_failed"]
assert all(row["channel_available"] == 0xFF for row in output if row["site"] != 4)
print(json.dumps(output, indent=2))
