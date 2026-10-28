"""Exercise concurrent, real NVENC encodes and decode every successful stream."""
import argparse
import concurrent.futures
import ctypes as C
import json
from pathlib import Path
import subprocess
import time

ap = argparse.ArgumentParser()
ap.add_argument('output', type=Path)
ap.add_argument('--sessions', type=int, default=16)
args = ap.parse_args()
assert 1 <= args.sessions <= 32
args.output.mkdir(parents=True, exist_ok=False)

nv = C.CDLL('libnvidia-ml.so.1')
assert nv.nvmlInit_v2() == 0
device = C.c_void_p()
assert nv.nvmlDeviceGetHandleByIndex_v2(0, C.byref(device)) == 0

def encoder_count():
    count, fps, latency = C.c_uint(), C.c_uint(), C.c_uint()
    code = nv.nvmlDeviceGetEncoderStats(device, C.byref(count), C.byref(fps), C.byref(latency))
    return count.value if code == 0 else None

assert encoder_count() == 0, 'Existing encoder session; refusing to mix workloads.'
children = []
files = []
peak_encoding = peak_nvml = 0

def frames(path):
    try:
        values = [int(line.split('=', 1)[1]) for line in path.read_text().splitlines()
                  if line.startswith('frame=')]
        return values[-1] if values else 0
    except (FileNotFoundError, ValueError):
        return 0

try:
    for i in range(args.sessions):
        stem = args.output / str(i)
        log = open(stem.with_suffix('.log'), 'w')
        files.append(log)
        cmd = ['ffmpeg', '-nostdin', '-hide_banner', '-loglevel', 'error',
               '-threads', '1', '-filter_threads', '1', '-re', '-f', 'lavfi',
               '-i', 'testsrc2=size=512x512:rate=5', '-frames:v', '60',
               '-c:v', 'h264_nvenc', '-preset', 'p1', '-rc', 'constqp', '-qp', '24',
               '-bf', '0', '-threads', '1', '-flush_packets', '1',
               '-progress', str(stem.with_suffix('.progress')), '-f', 'h264',
               str(stem.with_suffix('.h264'))]
        children.append(subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=log))
    deadline = time.monotonic() + 35
    while any(p.poll() is None for p in children):
        if time.monotonic() > deadline:
            raise TimeoutError('Encoder workload exceeded 35 seconds')
        active = sum(p.poll() is None and frames(args.output / f'{i}.progress') > 0
                     for i, p in enumerate(children))
        count = encoder_count()
        peak_encoding = max(peak_encoding, active)
        peak_nvml = max(peak_nvml, count or 0)
        time.sleep(.1)
finally:
    for p in children:
        if p.poll() is None:
            p.terminate()
    for p in children:
        try:
            p.wait(timeout=3)
        except subprocess.TimeoutExpired:
            p.kill()
            p.wait()
    for f in files:
        f.close()
    nv.nvmlShutdown()

def check(i):
    video = args.output / f'{i}.h264'
    result = {'session': i, 'exit': children[i].returncode,
              'encoded_frames': frames(args.output / f'{i}.progress')}
    if children[i].returncode == 0:
        p = subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0',
                            '-show_entries', 'stream=codec_name,width,height,nb_read_frames',
                            '-of', 'json', str(video)], text=True, capture_output=True, timeout=10)
        assert p.returncode == 0, p.stderr
        stream = json.loads(p.stdout)['streams'][0]
        assert stream['codec_name'] == 'h264' and stream['width'] == stream['height'] == 512
        assert int(stream['nb_read_frames']) == 60, stream
        p = subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-xerror', '-threads', '1',
                            '-i', str(video), '-f', 'null', '-'],
                           text=True, capture_output=True, timeout=10)
        assert p.returncode == 0, p.stderr
        result['decoded_frames'] = 60
    else:
        result['error'] = (args.output / f'{i}.log').read_text()[-1200:]
    return result

with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    checked = list(pool.map(check, range(len(children))))
result = {'requested': args.sessions, 'peak_nvml_sessions': peak_nvml,
          'peak_simultaneously_encoding': peak_encoding,
          'successful_streams': sum(r['exit'] == 0 for r in checked), 'streams': checked}
(args.output / 'result.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(result), flush=True)
