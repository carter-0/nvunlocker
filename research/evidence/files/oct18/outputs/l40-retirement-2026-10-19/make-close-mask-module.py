from pathlib import Path
import sys
source=Path(sys.argv[1]); target=Path(sys.argv[2])
data=source.read_bytes()
old=bytes.fromhex('c78748f90000ffffffff')
new=bytes.fromhex('c78748f900008fffffff')
assert data.count(old)==1, data.count(old)
target.write_bytes(data.replace(old,new))
print('Changed bootstrap payload value only: 0xffffffff -> original 0xffffff8f')
