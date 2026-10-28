"""Extract a named object from NVIDIA's distribution without running its installer."""
import io,re,shutil,tarfile
from pathlib import Path
import zstandard
root=Path(__file__).resolve().parent
archive=root/'NVIDIA-Linux-x86_64-580.126.09-no-compat32.run'
archive_data=archive.read_bytes()
archive.unlink()  # This task's installer download; retain only the selected object.
with io.BytesIO(archive_data) as f:
    header=f.read(16384)
    skip=int(re.search(rb'^skip=(\d+)$',header,re.M)[1])
    f.seek(0)
    for _ in range(skip-1):f.readline()
    print('payload_offset',hex(f.tell()),flush=True)
    with zstandard.ZstdDecompressor().stream_reader(f) as reader:
        with tarfile.open(fileobj=reader,mode='r|') as tf:
            found=False
            for member in tf:
                name='/'+member.name.lstrip('./')
                if 'nv-kernel.o_binary' in name or '/pmu' in name.lower():
                    print('member',member.name,member.size,flush=True)
                if member.isfile() and '/kernel/' in name and name.endswith('/nv-kernel.o_binary'):
                    with tf.extractfile(member) as src,(root/'stock-nv-kernel.o').open('wb') as dst:
                        shutil.copyfileobj(src,dst)
                    found=True
                    print('extracted',root/'stock-nv-kernel.o',member.size,flush=True)
                    break
            assert found,'proprietary kernel object not found'
