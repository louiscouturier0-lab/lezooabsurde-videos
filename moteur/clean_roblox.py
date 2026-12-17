"""Prépare une vidéo 9:16 propre à partir d'une ou plusieurs captures Studio (chacune synchronisée par son clap magenta).
Usage : python3 clean_roblox.py <out.mp4> <capture1.mov>:<t_debut>:<duree> [<capture2.mov>:<t_debut>:<duree> ...]
t_debut = instant de l'épisode au moment du clap (StartAt), duree = secondes à garder."""
import sys, os, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import post_roblox as P
from lib import W, H, FPS

def segment(cap, dur, out):
    sw, sh, _ = P.probe(cap)
    P.detect_vp(cap, sw, sh)
    t0 = P.find_clap(cap, sw, sh)
    print(cap, 'fin du clap', t0)
    y0, y1 = int(sh * P.VP_Y0) + 4, int(sh * P.VP_Y1) - 4
    if P.VERT:
        y0 += int((y1 - y0) * P.TOP_CUT)
    ch = (y1 - y0) // 2 * 2
    cw = int(ch * 9 / 16) // 2 * 2
    cx = int(sw * P.VP_CX) - cw // 2
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-ss', f'{t0 + 0.02:.3f}', '-i', cap, '-t', f'{dur:.3f}', '-an',
                    '-vf', f'crop={cw}:{ch}:{cx}:{y0},scale={W}:{H}:flags=lanczos,fps={FPS}',
                    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '14', '-pix_fmt', 'yuv420p', out], check=True)

def main(out, specs):
    parts = []
    for i, sp in enumerate(specs):
        cap, _, dur = sp.rsplit(':', 2)
        p = out[:-4] + f'.part{i}.mp4'
        segment(cap, float(dur), p)
        parts.append(p)
    lst = out[:-4] + '.txt'
    open(lst, 'w').write(''.join(f"file '{os.path.abspath(p)}'\n" for p in parts))
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'concat', '-safe', '0', '-i', lst, '-c', 'copy', out], check=True)
    print('ok', out)

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
