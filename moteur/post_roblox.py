"""Monte un enregistrement d'écran Roblox Studio : synchro (clap magenta), recadrage 9:16,
sous-titres + bandeau + bulles + carte de fin, voix + musique.
Usage : python3 post_roblox.py <capture.mov> <out.mp4> <module_histoire> <voix_dir> <musique.mp3>
Le module d'histoire fournit LINES, VDUR, HOOK, BUBBLES=[(t0,t1,texte,x,y)], et les durées de scène.
"""
import sys, os, subprocess, importlib, json
import numpy as np
import cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import W, H, FPS, make_chunks, draw_caption, draw_hook, bubble, prog, ease_out_back, text, mix_audio

# zone du viewport Studio dans la capture (fractions de l'écran, panneaux Output/Explorer fermés)
VP_Y0, VP_Y1 = 118 / 868, 800 / 868
VP_CX = 694 / 1389
VERT = False  # True quand on filme directement en 9:16 (Studio > Test > Device Simulator)
TOP_CUT = 0.045  # vertical : on retire le haut (boutons du menu Roblox) en gardant le 9:16

def probe(path):
    out = subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'v:0', '-show_entries',
                          'stream=width,height,r_frame_rate', '-of', 'json', path], capture_output=True, text=True).stdout
    s = json.loads(out)['streams'][0]
    num, den = s['r_frame_rate'].split('/')
    return s['width'], s['height'], float(num) / float(den)

def find_clap(path, sw, sh):
    """Renvoie l'instant (s) où le clap magenta se termine."""
    cy = int(sh * (VP_Y0 + VP_Y1) / 2); cx = int(sw * VP_CX)
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-i', path, '-vf', f'crop=8:8:{cx}:{cy},fps=60', '-f', 'rawvideo',
                          '-pix_fmt', 'rgb24', '-'], stdout=subprocess.PIPE)
    i, seen, end = 0, False, None
    while True:
        b = p.stdout.read(8 * 8 * 3)
        if len(b) < 192:
            break
        a = np.frombuffer(b, np.uint8).reshape(-1, 3).mean(0)
        mag = a[0] > 200 and a[1] < 80 and a[2] > 200
        if mag:
            seen = True
        elif seen:
            end = i / 60.0
            break
        i += 1
    p.kill()
    return end

def detect_vp(path, sw, sh):
    """Repère le viewport Studio grâce à l'écran magenta du clap (bbox des pixels magenta)."""
    global VP_Y0, VP_Y1, VP_CX
    w, h = sw // 4, sh // 4
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-i', path, '-vf', f'fps=5,scale={w}:{h}', '-f', 'rawvideo',
                          '-pix_fmt', 'rgb24', '-'], stdout=subprocess.PIPE)
    while True:
        b = p.stdout.read(w * h * 3)
        if len(b) < w * h * 3:
            break
        a = np.frombuffer(b, np.uint8).reshape(h, w, 3).astype(int)
        m = (a[:, :, 0] > 200) & (a[:, :, 1] < 80) & (a[:, :, 2] > 200)
        if m.sum() > w * h * 0.15:
            ys, xs = np.where(m)
            VP_Y0, VP_Y1 = ys.min() / h, (ys.max() + 1) / h
            VP_CX = float(os.environ.get('VP_CX', (xs.min() + xs.max() + 1) / 2 / w))  # VP_CX si un panneau masque le bord droit
            global VERT
            VERT = (xs.max() + 1 - xs.min()) / max(1, ys.max() + 1 - ys.min()) * (sw / sh) < 0.75  # tournage vertical (simulateur 9:16)
            print('viewport :', VP_Y0, VP_Y1, VP_CX, 'vertical' if VERT else 'horizontal')
            break
    p.kill()

def main(cap, out, modname, vdir, music):
    st = importlib.import_module(modname)
    sw, sh, _ = probe(cap)
    if cap.endswith('.clean.mp4'):  # vidéo déjà synchronisée et recadrée (clean_roblox.py)
        t0, vf = -0.02, f'scale={W}:{H},fps={FPS}'
    else:
        detect_vp(cap, sw, sh)
        t0 = find_clap(cap, sw, sh)
        print('fin du clap :', t0)
        y0, y1 = int(sh * VP_Y0) + 4, int(sh * VP_Y1) - 4
        if VERT:  # on garde toute l'image filmée, moins une fine bande en haut (icônes Roblox)
            y0 += int((y1 - y0) * TOP_CUT)
        ch = (y1 - y0) // 2 * 2
        cw = int(ch * 9 / 16) // 2 * 2
        cx = int(sw * VP_CX) - cw // 2
        vf = f'crop={cw}:{ch}:{cx}:{y0},scale={W}:{H}:flags=lanczos,fps={FPS}'
    total = sum(st.SCENE_DUR)
    chunks, starts, g = [], [], 0.0
    for d, line, vd in zip(st.SCENE_DUR, st.LINES, st.VDUR):
        starts.append(g + 0.25); chunks += make_chunks(line, g + 0.25, vd); g += d
    dec = subprocess.Popen(['ffmpeg', '-v', 'error', '-ss', f'{max(0, t0 + 0.02):.3f}', '-i', cap, '-t', f'{total:.3f}',
                            '-vf', vf,
                            '-f', 'rawvideo', '-pix_fmt', 'bgra', '-'], stdout=subprocess.PIPE)
    silent = out[:-4] + '.silent.mp4'
    enc = subprocess.Popen(['ffmpeg', '-y', '-v', 'error', '-f', 'rawvideo', '-pix_fmt', 'bgra', '-s', f'{W}x{H}', '-r', str(FPS),
                            '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '19', '-pix_fmt', 'yuv420p', silent],
                           stdin=subprocess.PIPE)
    n = int(round(total * FPS)); fs = W * H * 4
    last = None
    for i in range(n):
        b = dec.stdout.read(fs)
        if len(b) < fs:
            b = last
        last = b
        t = i / FPS
        arr = np.frombuffer(b, np.uint8).copy().reshape(H, W, 4)
        arr[:, :, 3] = 255
        surf = cairo.ImageSurface.create_for_data(arr, cairo.FORMAT_ARGB32, W, H)
        ctx = cairo.Context(surf)
        draw_hook(ctx, st.HOOK, t, total)
        for (b0, b1, s, x, y) in st.BUBBLES:
            if b0 <= t < b1:
                bubble(ctx, x, y, s, size=54, tail=(0.1, 1), pop=prog(t, b0, 0.3))
        draw_caption(ctx, chunks, t)
        pe = prog(t, total - 1.3, 0.35)
        if pe > 0:
            ctx.set_source_rgba(0.05, 0.05, 0.08, 0.75 * pe); ctx.paint()
            ctx.save(); ctx.translate(W / 2, 850); k = ease_out_back(pe); ctx.scale(k, k)
            text(ctx, 'Le Clos des Abonnés', 0, 0, 80, '#ffe066', font='Inter Display Black')
            text(ctx, 'Abonne-toi pour la suite', 0, 90, 52, '#ffffff')
            ctx.restore()
        surf.flush()
        enc.stdin.write(arr.tobytes())
    enc.stdin.close(); enc.wait(); dec.kill()
    audio = out[:-4] + '.m4a'
    vf = [os.path.join(vdir, f'v{i}.mp3') for i in range(len(st.LINES))]
    mix_audio(vf, starts, music, total, audio)
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-i', silent, '-i', audio, '-map', '0:v', '-map', '1:a', '-c:v', 'copy',
                    '-c:a', 'copy', '-shortest', '-movflags', '+faststart', out], check=True)
    print('ok', out)

if __name__ == '__main__':
    main(*sys.argv[1:6])
