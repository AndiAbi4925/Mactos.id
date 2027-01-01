"""Linux reference only. Sequential CPU encode/decode, no display, network or user data."""
import subprocess as sp, time, resource, re

def run(*args, data=None):
    start = time.perf_counter()
    p = sp.run(["ffmpeg","-hide_banner","-loglevel","error",*args], input=data,
               check=True,stdout=sp.PIPE)
    return p.stdout, time.perf_counter()-start

for trial in range(1,4):
    before = resource.getrusage(resource.RUSAGE_CHILDREN)
    stream, enc = run("-f","lavfi","-i","testsrc2=size=1920x1080:rate=30",
        "-frames:v","300","-pix_fmt","yuv420p","-c:v","libx264","-threads","2",
        "-preset","ultrafast","-tune","zerolatency","-g","30","-b:v","6M","-f","h264","pipe:1")
    report, dec = run("-threads","2","-f","h264","-i","pipe:0","-progress","pipe:1",
                      "-f","null","-", data=stream)
    count = int(re.findall(rb"frame=(\d+)",report)[-1])
    after = resource.getrusage(resource.RUSAGE_CHILDREN)
    cpu = after.ru_utime+after.ru_stime-before.ru_utime-before.ru_stime
    print(f"{trial=} frames={count} enc={enc:.3f}s dec={dec:.3f}s "
          f"fps={count/(enc+dec):.2f} mean_ms={(enc+dec)*1000/count:.2f} "
          f"Mbps={len(stream)*8/1e7:.3f} CPU_s={cpu:.3f} child_peak_KiB={after.ru_maxrss}")
    if count != 300:
        raise RuntimeError("incomplete decode")
