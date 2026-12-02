"""Mini moteur d'animation cartoon pour TikTok (1080x1920, 30 fps) - pycairo + ffmpeg.

Usage : une histoire = liste de scènes. Chaque scène a une durée et une fonction
draw(ctx, t, d) où t = temps local (s) et d = durée de la scène.
render_video(scenes, lines, audio_voice, music, out) fait tout le reste
(sous-titres, encodage par scène, concat, mixage son).
"""
import math, os, subprocess, random
import cairo

W, H, FPS = 1080, 1920, 30
FONT = "Inter Display"
SCENE_DY = 210   # descend toute l'action pour remplir l'écran vertical
CAPTION_Y = 1580

# ---------- utilitaires ----------
def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))

def ease(x):
    x = clamp(x)
    return x * x * (3 - 2 * x)

def ease_out_back(x, s=1.70158):
    x = clamp(x) - 1
    return x * x * ((s + 1) * x + s) + 1

def prog(t, start, dur):
    return clamp((t - start) / dur)

def hexc(h, a=1.0):
    h = h.lstrip('#')
    return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)

def fill(ctx, col, a=None):
    c = hexc(col) if isinstance(col, str) else col
    if a is not None:
        c = (c[0], c[1], c[2], a)
    ctx.set_source_rgba(*c)

OUT = '#2b2118'      # contour
LW = 7               # épaisseur contour

def shape(ctx, col, lw=LW, outline=OUT):
    fill(ctx, col)
    if lw:
        ctx.fill_preserve()
        fill(ctx, outline)
        ctx.set_line_width(lw)
        ctx.set_line_join(cairo.LINE_JOIN_ROUND)
        ctx.stroke()
    else:
        ctx.fill()

def rrect(ctx, x, y, w, h, r):
    r = min(r, w / 2, h / 2)
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    ctx.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()

def ellipse(ctx, cx, cy, rx, ry):
    ctx.save(); ctx.translate(cx, cy); ctx.scale(rx, ry)
    ctx.arc(0, 0, 1, 0, 2 * math.pi); ctx.restore()

def text(ctx, s, x, y, size, col='#ffffff', weight=cairo.FONT_WEIGHT_BOLD,
         align='center', stroke=None, sw=0, font=FONT):
    ctx.select_font_face(font, cairo.FONT_SLANT_NORMAL, weight)
    ctx.set_font_size(size)
    ext = ctx.text_extents(s)
    if align == 'center':
        x0 = x - (ext.width / 2 + ext.x_bearing)
    elif align == 'right':
        x0 = x - ext.x_advance
    else:
        x0 = x
    ctx.move_to(x0, y)
    ctx.text_path(s)
    if stroke:
        fill(ctx, stroke); ctx.set_line_width(sw)
        ctx.set_line_join(cairo.LINE_JOIN_ROUND); ctx.stroke_preserve()
    fill(ctx, col); ctx.fill()
    return ext

def text_width(ctx, s, size, weight=cairo.FONT_WEIGHT_BOLD):
    ctx.select_font_face(FONT, cairo.FONT_SLANT_NORMAL, weight)
    ctx.set_font_size(size)
    return ctx.text_extents(s).x_advance

# ---------- décors ----------
def sky(ctx, top, bottom):
    g = cairo.LinearGradient(0, 0, 0, H)
    g.add_color_stop_rgba(0, *hexc(top)); g.add_color_stop_rgba(1, *hexc(bottom))
    ctx.set_source(g); ctx.paint()

def floor(ctx, y, col, line=None):
    ctx.rectangle(0, y, W, H - y + 600); fill(ctx, col); ctx.fill()
    if line:
        ctx.rectangle(0, y, W, 10); fill(ctx, line); ctx.fill()

def rays(ctx, cx, cy, t, col='#fff3b0', a=0.35, n=14, r=2200, spin=0.25):
    ctx.save(); ctx.translate(cx, cy); ctx.rotate(t * spin)
    for i in range(n):
        ang = i * 2 * math.pi / n
        ctx.move_to(0, 0)
        ctx.arc(0, 0, r, ang, ang + math.pi / n)
        ctx.close_path()
    fill(ctx, col, a); ctx.fill(); ctx.restore()

def sun(ctx, x, y, r, col='#ffd25e'):
    for k in range(3):
        ctx.arc(x, y, r * (1.6 - k * 0.25), 0, 2 * math.pi)
        fill(ctx, col, 0.12); ctx.fill()
    ctx.arc(x, y, r, 0, 2 * math.pi); shape(ctx, col, lw=0)

def cloud(ctx, x, y, s=1.0, col='#ffffff', a=0.95):
    for dx, dy, r in [(-60, 10, 55), (0, -20, 75), (70, 5, 60), (20, 25, 60)]:
        ctx.arc(x + dx * s, y + dy * s, r * s, 0, 2 * math.pi)
        fill(ctx, col, a); ctx.fill()

def sparkle(ctx, x, y, r, col='#fff6c2'):
    ctx.save(); ctx.translate(x, y)
    ctx.move_to(0, -r); ctx.curve_to(0, 0, 0, 0, r, 0)
    ctx.curve_to(0, 0, 0, 0, 0, r); ctx.curve_to(0, 0, 0, 0, -r, 0)
    ctx.curve_to(0, 0, 0, 0, 0, -r); ctx.close_path()
    fill(ctx, col); ctx.fill(); ctx.restore()

# ---------- personnages ----------
def eyes(ctx, x, y, gap, r, look=(0, 0), blink=0.0, mood='normal'):
    for sx in (-1, 1):
        ex = x + sx * gap
        h = r * (1 - 0.92 * blink)
        if mood == 'shock':
            ellipse(ctx, ex, y, r * 1.25, r * 1.25); shape(ctx, '#ffffff', lw=5)
            ctx.arc(ex + look[0] * r * 0.3, y + look[1] * r * 0.3, r * 0.32, 0, 2 * math.pi)
            fill(ctx, OUT); ctx.fill()
        else:
            ellipse(ctx, ex, y, r * 0.55, max(h * 0.75, 2)); fill(ctx, OUT); ctx.fill()
            if blink < 0.5:
                ctx.arc(ex - r * 0.15 + look[0] * 4, y - r * 0.25 + look[1] * 4, r * 0.16, 0, 2 * math.pi)
                fill(ctx, '#ffffff'); ctx.fill()

def blink_at(t, seed=0):
    """clignement automatique ~ toutes les 3 s"""
    ph = (t + seed * 1.37) % 3.1
    return 1.0 if ph < 0.12 else 0.0

def mouth(ctx, x, y, w, talk=0.0, mood='normal'):
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    if talk > 0.05:
        ellipse(ctx, x, y + 4, w * 0.35, w * 0.12 + talk * w * 0.25)
        shape(ctx, '#7a2a2a', lw=5)
        return
    fill(ctx, OUT); ctx.set_line_width(6)
    if mood == 'happy' or mood == 'proud':
        ctx.arc(x, y - w * 0.25, w * 0.5, 0.25 * math.pi, 0.75 * math.pi); ctx.stroke()
    elif mood in ('sad', 'shock'):
        ctx.arc(x, y + w * 0.35, w * 0.4, 1.2 * math.pi, 1.8 * math.pi); ctx.stroke()
    else:
        ctx.move_to(x - w * 0.3, y); ctx.line_to(x + w * 0.3, y); ctx.stroke()

def talk_amt(t, on=True):
    if not on:
        return 0.0
    return 0.5 + 0.5 * math.sin(t * 22) * math.sin(t * 7.3)

def gerard(ctx, x, y, s=1.0, t=0.0, walk=0.0, mood='normal', talk=False, look=(0, 0),
           sash=None, kneel=0.0, face=1):
    """Gérard : petit monsieur moustachu, béret, veste bleue. (x,y) = pieds."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = abs(math.sin(walk * math.pi)) * 10 if walk else 0
    ctx.translate(0, -bob)
    kn = kneel
    # jambes
    for sx, ph in ((-1, 0), (1, math.pi)):
        sw = math.sin(walk * math.pi + ph) * 18 if walk else 0
        ctx.save(); ctx.translate(sx * 28 + sw, 0)
        if kn > 0:
            ctx.translate(0, -40 * kn)
        rrect(ctx, -18, -120 + 40 * kn, 36, 110 - 40 * kn, 12); shape(ctx, '#4b4f66')
        ellipse(ctx, 10, -8, 34, 16); shape(ctx, '#3a2a22')
        ctx.restore()
    ctx.translate(0, 40 * kn)
    # corps
    rrect(ctx, -85, -330, 170, 230, 70); shape(ctx, '#3d6fb6')
    # bras
    arm = math.sin(t * 2.2) * 6
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 78, -300); ctx.rotate(sx * 0.15 + math.radians(arm) * sx)
        rrect(ctx, -18, 0, 36, 140, 18); shape(ctx, '#3d6fb6')
        ctx.arc(0, 150, 22, 0, 2 * math.pi); shape(ctx, '#f2c4a0')
        ctx.restore()
    # boutons
    for by in (-280, -230, -180):
        ctx.arc(0, by, 7, 0, 2 * math.pi); fill(ctx, '#f0d36b'); ctx.fill()
    # écharpe ministre
    if sash:
        ctx.save()
        ctx.move_to(-80, -320); ctx.line_to(-40, -330); ctx.line_to(85, -150); ctx.line_to(45, -130); ctx.close_path()
        shape(ctx, '#d8343f', lw=5)
        ctx.translate(15, -225); ctx.rotate(0.9)
        text(ctx, sash, 0, 9, 26, '#ffffff')
        ctx.restore()
    # tête
    ctx.save(); ctx.translate(0, -420)
    ctx.rotate(math.sin(t * 1.7) * 0.03)
    ellipse(ctx, 0, 0, 105, 100); shape(ctx, '#f2c4a0')
    # joues
    for sx in (-1, 1):
        ellipse(ctx, sx * 62, 25, 20, 13); fill(ctx, '#e98b7a', 0.6); ctx.fill()
    # nez
    ellipse(ctx, 0, 12, 22, 18); shape(ctx, '#e8a888', lw=5)
    eyes(ctx, 0, -18, 38, 18, look=look, blink=blink_at(t), mood=mood)
    # sourcils
    fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    tilt = {'sad': 0.35, 'shock': -0.1, 'angry': -0.35}.get(mood, 0)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 38, -52 - (12 if mood == 'shock' else 0)); ctx.rotate(sx * tilt)
        ctx.move_to(-20, 0); ctx.line_to(20, 0); ctx.stroke(); ctx.restore()
    # moustache
    ctx.save(); ctx.translate(0, 38)
    ctx.move_to(0, -6)
    ctx.curve_to(-30, -20, -70, -10, -78, 12); ctx.curve_to(-50, 5, -20, 12, 0, 4)
    ctx.curve_to(20, 12, 50, 5, 78, 12); ctx.curve_to(70, -10, 30, -20, 0, -6)
    shape(ctx, '#5b3a26', lw=4); ctx.restore()
    mouth(ctx, 0, 66, 46, talk_amt(t, talk), mood)
    # béret
    ellipse(ctx, 0, -78, 108, 40); shape(ctx, '#2f2f3a')
    ctx.move_to(0, -116); ctx.line_to(6, -138); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    ctx.restore()
    ctx.restore()

def boulangere(ctx, x, y, s=1.0, t=0.0, mood='normal', talk=False, look=(0, 0), turn=0.0, kneel=0.0):
    """Boulangère : chignon, tablier blanc. (x,y) = pieds. turn 0..1 = se tourne de dos (vers le four)"""
    ctx.save(); ctx.translate(x, y + 40 * kneel); ctx.scale(s, s)
    rrect(ctx, -90, -340, 180, 250, 80); shape(ctx, '#c0516b')
    rrect(ctx, -60, -300, 120, 210, 30); shape(ctx, '#fbf7ef')
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 82, -310); ctx.rotate(sx * 0.18)
        rrect(ctx, -18, 0, 36, 130, 18); shape(ctx, '#c0516b')
        ctx.arc(0, 140, 21, 0, 2 * math.pi); shape(ctx, '#e7b08c')
        ctx.restore()
    ctx.save(); ctx.translate(0, -430)
    # chignon
    ctx.arc(0, -105, 55, 0, 2 * math.pi); shape(ctx, '#a0522d')
    ellipse(ctx, 0, 0, 100, 102); shape(ctx, '#e7b08c')
    ctx.move_to(-102, -5); ctx.curve_to(-100, -110, 100, -110, 102, -5)
    ctx.curve_to(60, -60, -60, -60, -102, -5); shape(ctx, '#a0522d', lw=5)
    if turn < 0.5:
        for sx in (-1, 1):
            ellipse(ctx, sx * 58, 30, 18, 12); fill(ctx, '#e98b7a', 0.6); ctx.fill()
        eyes(ctx, -8 * turn * 2, -5, 36, 17, look=look, blink=blink_at(t, 2), mood=mood)
        mouth(ctx, 0, 52, 42, talk_amt(t, talk), mood)
    else:
        ellipse(ctx, 0, 0, 100, 102); shape(ctx, '#a0522d', lw=5)
    ctx.restore(); ctx.restore()

def femme(ctx, x, y, s=1.0, t=0.0, mood='normal', talk=False, look=(0, 0), face=1):
    """Femme de Gérard : cheveux bouclés, robe verte, bigoudis."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    ctx.move_to(-70, -330); ctx.line_to(70, -330); ctx.line_to(110, -60); ctx.line_to(-110, -60); ctx.close_path()
    shape(ctx, '#4f9a6b')
    for sx in (-1, 1):
        rrect(ctx, sx * 35 - 15, -70, 30, 60, 10); shape(ctx, '#e3b08f')
        ellipse(ctx, sx * 35 + 8, -8, 30, 14); shape(ctx, '#6b3b4b')
    ctx.save(); ctx.translate(-80, -310); ctx.rotate(0.6)
    rrect(ctx, -16, 0, 32, 120, 16); shape(ctx, '#4f9a6b'); ctx.restore()
    ctx.save(); ctx.translate(80, -310); ctx.rotate(-0.6)
    rrect(ctx, -16, 0, 32, 120, 16); shape(ctx, '#4f9a6b'); ctx.restore()
    ctx.save(); ctx.translate(0, -420)
    for a in range(0, 360, 40):
        r = math.radians(a)
        ctx.arc(math.cos(r) * 95, math.sin(r) * 85 - 20, 45, 0, 2 * math.pi); shape(ctx, '#e0a43a', lw=5)
    ellipse(ctx, 0, 10, 92, 92); shape(ctx, '#e3b08f')
    for sx in (-1, 1):
        rrect(ctx, sx * 70 - 22, -95, 44, 30, 12); shape(ctx, '#f07aa8', lw=4)
    eyes(ctx, 0, 0, 34, 16, look=look, blink=blink_at(t, 4), mood=mood)
    ctx.set_line_width(5); fill(ctx, OUT)
    mouth(ctx, 0, 55, 40, talk_amt(t, talk), mood)
    ctx.restore(); ctx.restore()

def baguette(ctx, x, y, s=1.0, t=0.0, rot=0.0, face=True, crown=False, mood='proud',
             talk=False, look=(0, 0)):
    """Baguette debout (x,y = centre)."""
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -60, -330, 120, 660, 60)
    g = cairo.LinearGradient(-60, 0, 60, 0)
    g.add_color_stop_rgb(0, *hexc('#c9822f')[:3]); g.add_color_stop_rgb(0.5, *hexc('#e9a94e')[:3])
    g.add_color_stop_rgb(1, *hexc('#b86f22')[:3])
    ctx.set_source(g); ctx.fill_preserve(); fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    for k in range(5):
        yy = -260 + k * 120
        ctx.move_to(-35, yy + 25); ctx.curve_to(-10, yy - 5, 10, yy - 5, 35, yy - 30)
        fill(ctx, '#f6d79a'); ctx.set_line_width(10); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke()
    if face:
        ctx.save(); ctx.translate(0, -120)
        ctx.rectangle(-60, -90, 120, 150); fill(ctx, '#e9a94e'); ctx.fill()
        eyes(ctx, 0, -20, 26, 15, look=look, blink=blink_at(t, 7), mood='normal')
        fill(ctx, OUT); ctx.set_line_width(6); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        for sx in (-1, 1):  # sourcils hautains
            ctx.move_to(sx * 12, -50); ctx.line_to(sx * 40, -58 + (6 if mood == 'proud' else 0)); ctx.stroke()
        mouth(ctx, 0, 30, 36, talk_amt(t, talk), 'happy' if mood == 'proud' else mood)
        ctx.restore()
    if crown:
        ctx.save(); ctx.translate(0, -330)
        ctx.move_to(-70, 10); ctx.line_to(-75, -70); ctx.line_to(-38, -30); ctx.line_to(0, -90)
        ctx.line_to(38, -30); ctx.line_to(75, -70); ctx.line_to(70, 10); ctx.close_path()
        shape(ctx, '#f5c542', lw=6)
        for cx_, cy_, c in ((-40, -10, '#d8343f'), (0, -20, '#3d6fb6'), (40, -10, '#d8343f')):
            ctx.arc(cx_, cy_, 10, 0, 2 * math.pi); shape(ctx, c, lw=3)
        ctx.restore()
    ctx.restore()

def bubble(ctx, x, y, s, size=54, tail=(0, 1), col='#ffffff', pop=1.0, maxw=760):
    """Bulle de dialogue centrée en (x,y) ; tail = direction de la queue."""
    if pop <= 0:
        return
    lines = wrap(ctx, s, size, maxw)
    lh = size * 1.18
    w = max(text_width(ctx, l, size) for l in lines) + 80
    h = lh * len(lines) + 60
    ctx.save(); ctx.translate(x, y); k = ease_out_back(pop); ctx.scale(k, k)
    rrect(ctx, -w / 2, -h / 2, w, h, 40)
    tx, ty = tail
    ctx.move_to(tx * w * 0.2 - 30, h / 2 * ty - 5); ctx.line_to(tx * w * 0.3, h / 2 * ty + 70 * ty)
    ctx.line_to(tx * w * 0.2 + 30, h / 2 * ty - 5)
    shape(ctx, col, lw=6)
    rrect(ctx, -w / 2 + 4, -h / 2 + 4, w - 8, h - 8, 36); fill(ctx, col); ctx.fill()
    for i, l in enumerate(lines):
        text(ctx, l, 0, -h / 2 + 30 + size * 0.95 + i * lh, size, OUT)
    ctx.restore()

def wrap(ctx, s, size, maxw):
    words, lines, cur = s.split(), [], ''
    for wd in words:
        trial = (cur + ' ' + wd).strip()
        if text_width(ctx, trial, size) <= maxw or not cur:
            cur = trial
        else:
            lines.append(cur); cur = wd
    if cur:
        lines.append(cur)
    return lines

# ---------- sous-titres ----------
def make_chunks(line, start, dur, max_words=5):
    """Découpe une phrase de voix off en morceaux timés proportionnellement aux caractères."""
    import re
    parts = re.split(r'(?<=[\.\!\?:,])\s+', line.strip())
    chunks = []
    for p in parts:
        ws = p.split()
        while ws:
            n = len(ws) if len(ws) <= max_words + 1 else max_words
            chunks.append(' '.join(ws[:n])); ws = ws[n:]
    total = sum(len(c) + 3 for c in chunks)
    out, t0 = [], start
    for c in chunks:
        d = dur * (len(c) + 3) / total
        out.append((t0, t0 + d, c)); t0 += d
    return out

def draw_caption(ctx, chunks, t, y=None):
    y = CAPTION_Y if y is None else y
    for a, b, c in chunks:
        if a <= t < b:
            p = prog(t, a, 0.12)
            size = 78
            lines = [l.replace(' ', '\u2002') for l in wrap(ctx, c.upper(), size, 900)]
            ctx.save(); ctx.translate(W / 2, y); k = 0.85 + 0.15 * ease_out_back(p); ctx.scale(k, k)
            for i, l in enumerate(lines):
                text(ctx, l, 0, i * size * 1.1 - (len(lines) - 1) * size * 0.55, size, '#ffffff',
                     weight=cairo.FONT_WEIGHT_BOLD, stroke='#111111', sw=13, font='Inter Display Black')
            ctx.restore()
            return

def draw_hook(ctx, s, t, total):
    """Bandeau titre en haut, présent toute la vidéo."""
    a = 1.0
    size = 52
    lines = wrap(ctx, s, size, 880)
    h = len(lines) * size * 1.2 + 40
    y0 = 170
    rrect(ctx, 60, y0, W - 120, h, 30); fill(ctx, '#111111', 0.78 * a); ctx.fill()
    for i, l in enumerate(lines):
        text(ctx, l, W / 2, y0 + 20 + size * 0.95 + i * size * 1.2, size, '#ffe066')

# ---------- rendu ----------
def render_scene(draw, dur, path, global_start, chunks, hook=None, total=0, fade_in=0.0, fade_out=0.0):
    n = int(round(dur * FPS))
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    tmp = path[:-4] + '.tmp.mp4'
    p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'bgra',
                          '-s', f'{W}x{H}', '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast',
                          '-crf', '20', '-pix_fmt', 'yuv420p', '-r', str(FPS), tmp], stdin=subprocess.PIPE)
    for i in range(n):
        t = i / FPS
        ctx = cairo.Context(surf)
        ctx.set_antialias(cairo.ANTIALIAS_BEST)
        ctx.save(); ctx.translate(0, SCENE_DY); draw(ctx, t, dur); ctx.restore()
        if hook:
            draw_hook(ctx, hook, global_start + t, total)
        draw_caption(ctx, chunks, global_start + t)
        f = 1.0
        if fade_in:
            f = min(f, prog(t, 0, fade_in))
        if fade_out:
            f = min(f, 1 - prog(t, dur - fade_out, fade_out))
        if f < 1:
            ctx.set_source_rgba(0, 0, 0, 1 - f); ctx.paint()
        surf.flush()
        p.stdin.write(bytes(surf.get_data()))
    p.stdin.close(); p.wait()
    if p.returncode != 0:
        raise RuntimeError('ffmpeg failed ' + path)
    os.replace(tmp, path)

def frame_png(draw, t, dur, path, chunks=(), hook=None, global_start=0):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    ctx = cairo.Context(surf)
    ctx.save(); ctx.translate(0, SCENE_DY); draw(ctx, t, dur); ctx.restore()
    if hook:
        draw_hook(ctx, hook, global_start + t, 0)
    draw_caption(ctx, chunks, global_start + t)
    surf.write_to_png(path)

def mix_audio(voice_files, starts, music, total, out_audio, music_vol=0.16):
    """Place chaque ligne de voix à son départ, ajoute la musique en fond (ducking simple)."""
    inputs, filt = [], []
    for i, (f, s) in enumerate(zip(voice_files, starts)):
        inputs += ['-i', f]
        ms = int(s * 1000)
        filt.append(f'[{i}:a]aresample=44100,adelay={ms}|{ms},apad[v{i}]')
    n = len(voice_files)
    vmix = ''.join(f'[v{i}]' for i in range(n)) + f'amix=inputs={n}:normalize=0:duration=longest,atrim=0:{total}[voice]'
    filt.append(vmix)
    if music:
        inputs += ['-stream_loop', '-1', '-i', music]
        filt.append(f'[{n}:a]aresample=44100,volume={music_vol},atrim=0:{total},afade=t=out:st={total-1.5}:d=1.5[mus]')
        filt.append('[voice]asplit[vo][sc]')
        filt.append('[mus][sc]sidechaincompress=threshold=0.05:ratio=4:attack=20:release=300[duck]')
        filt.append('[vo][duck]amix=inputs=2:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11[out]')
    else:
        filt.append('[voice]loudnorm=I=-14:TP=-1.5:LRA=11[out]')
    cmd = ['ffmpeg', '-y', '-loglevel', 'error'] + inputs + ['-filter_complex', ';'.join(filt),
           '-map', '[out]', '-t', str(total), '-c:a', 'aac', '-b:a', '192k', '-ar', '44100', out_audio]
    subprocess.run(cmd, check=True)

def render_video(scenes, voice_files, music, out, hook=None, workdir='build', jobs=2):
    """scenes = [dict(draw=fn, dur=secs, line=str|None, vstart=offset_in_scene)]"""
    os.makedirs(workdir, exist_ok=True)
    starts, chunks, t0 = [], [], 0.0
    vstarts = []
    for sc in scenes:
        if sc.get('line'):
            vs = t0 + sc.get('vstart', 0.25)
            vstarts.append(vs)
            chunks += make_chunks(sc['line'], vs, sc['vdur'])
        sc['gstart'] = t0
        t0 += sc['dur']
    total = t0
    from concurrent.futures import ProcessPoolExecutor
    files = []
    args = []
    for i, sc in enumerate(scenes):
        fp = os.path.join(workdir, f'scene{i:02d}.mp4'); files.append(fp)
        args.append((sc['draw'], sc['dur'], fp, sc['gstart'], chunks, hook, total,
                     sc.get('fade_in', 0), sc.get('fade_out', 0)))
    with ProcessPoolExecutor(jobs) as ex:
        list(ex.map(_render_args, args))
    lst = os.path.join(workdir, 'list.txt')
    with open(lst, 'w') as f:
        for fp in files:
            f.write(f"file '{os.path.abspath(fp)}'\n")
    silent = os.path.join(workdir, 'silent.mp4')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', lst, '-c', 'copy', silent], check=True)
    audio = os.path.join(workdir, 'audio.m4a')
    mix_audio(voice_files, vstarts, music, total, audio)
    tmp = out[:-4] + '.tmp.mp4'
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', silent, '-i', audio, '-map', '0:v', '-map', '1:a',
                    '-c:v', 'copy', '-c:a', 'copy', '-shortest', '-movflags', '+faststart', tmp], check=True)
    os.replace(tmp, out)
    return total, chunks

def _render_args(a):
    render_scene(*a)
