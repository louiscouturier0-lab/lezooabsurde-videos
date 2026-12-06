"""Épisode 16 : Gilbert voulait juste un sapin de Noël."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot3a import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep016-gilbert-sapin'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def gilbert(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f0c29e', top='#8a3b3b', legs='#3c4a5e', hair='#cfcfcf',
           hairstyle='bald', moustache='#cfcfcf', glasses=True, seed=2, **kw)


def bonnet(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-95, 0); ctx.curve_to(-90, -120, 60, -150, 120, -60); ctx.line_to(95, 0); ctx.close_path()
    shape(ctx, '#d8343f')
    rrect(ctx, -105, -20, 210, 40, 20); shape(ctx, '#ffffff')
    ctx.arc(125, -60, 25, 0, 2 * math.pi); shape(ctx, '#ffffff')
    ctx.restore()


# ============ s0 : marché, 1m80 ============
def s0(ctx, t, d):
    sky(ctx, '#a9c8e8', '#e8eef5')
    snowfall(ctx, t, n=30, seed=2, r=6)
    floor(ctx, FLOOR_Y, '#e8eef5', '#c8d4e0')
    # étal
    rrect(ctx, 40, 280, 1000, 90, 14); shape(ctx, '#d8343f')
    for i in range(6):
        ctx.rectangle(40 + i * 170, 280, 85, 90); fill(ctx, '#ffffff'); ctx.fill()
    rrect(ctx, 40, 280, 1000, 90, 14); fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    text(ctx, 'SAPINS', 540, 345, 64, OUT, font='Inter Display Black')
    for i, (sx, sc) in enumerate(((150, 0.75), (920, 0.85))):
        sapin(ctx, sx, FLOOR_Y + 20, s=sc, t=t, faced=False, balls=None, guirlande=False, star=False)
    sapin(ctx, 600, FLOOR_Y + 20, s=0.95, t=t, faced=False, balls=None, guirlande=False, star=False)
    # mètre
    p = ease(prog(t, 1.2, 1.0))
    if p > 0:
        top = FLOOR_Y + 20 - 0.95 * 720
        rrect(ctx, 830, FLOOR_Y + 20 - (FLOOR_Y + 20 - top) * p, 30, (FLOOR_Y + 20 - top) * p, 4); shape(ctx, '#f2c230', lw=4)
        if p >= 1:
            stamp_like(ctx, 900, top - 40, '1,80 m', prog(t, 2.2, 0.3))
    gilbert(ctx, 330, FLOOR_Y + 40, s=0.85, t=t, mood='happy', look=(1, -0.5), arms='point' if t > 2 else 'down')
    bonnet(ctx, 330, FLOOR_Y + 40 - 0.85 * 480, 0.85)


def stamp_like(ctx, x, y, txt, p, col='#111111', fg='#ffe066', size=60):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); k = ease_out_back(p); ctx.scale(k, k); ctx.rotate(-0.06)
    w = text_width(ctx, txt, size) + 60
    rrect(ctx, -w / 2, -size * 0.85, w, size * 1.5, 18); shape(ctx, col, lw=5)
    text(ctx, txt, 0, size * 0.25, size, fg, font='Inter Display Black')
    ctx.restore()


# ============ s1 : décoration parfaite ============
def s1(ctx, t, d):
    salon(ctx, t)
    canape(ctx, 200, FLOOR_Y, 0.8)
    n = int(ease(prog(t, 0.3, 2.2)) * 9)
    sapin(ctx, 680, FLOOR_Y + 10, s=0.9, t=t, faced=False, balls='#d8343f', n_balls=n, guirlande=t > 2.5, star=t > 3.0)
    gilbert(ctx, 300, FLOOR_Y + 40, s=0.85, t=t, mood='happy', look=(1, -0.3), arms='hold' if t < 2.8 else 'up')
    if t > 3.3:
        stamp_like(ctx, 330, 300, 'PARFAIT !', prog(t, 3.3, 0.3), col='#4f9a6b', fg='#ffffff')


# ============ s2 : le sapin préfère les dorées ============
def s2(ctx, t, d):
    salon(ctx, t)
    canape(ctx, 200, FLOOR_Y, 0.8)
    mv = ease(prog(t, 0, 1.0))
    tx = 680 - mv * 120
    gold = t > 2.6
    nb = 9 if gold else max(0, 9 - int(prog(t, 1.0, 1.5) * 9))
    sapin(ctx, tx, FLOOR_Y + 10, s=0.9, t=t, faced=True, balls='#f2c230' if gold else '#d8343f', n_balls=nb,
          mood='proud' if gold else 'angry', look=(0.5, 0), talk=(1.0 < t < 2.4))
    # boules rouges qui tombent
    for i in range(6):
        st = 1.0 + i * 0.22
        p = prog(t, st, 0.5)
        if p > 0:
            bx = tx - 220 + i * 90
            by = 700 + p * (FLOOR_Y - 700) if p < 1 else FLOOR_Y - 10
            ctx.arc(bx + (p >= 1) * i * 8, by, 24, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=5)
    if gold:
        bubble(ctx, 680, 300, 'Les dorées, merci.', size=56, tail=(0, 1), pop=prog(t, 2.8, 0.3))
    gilbert(ctx, 950, FLOOR_Y + 40, s=0.8, t=t, mood='shock', look=(-1, 0), face=-1)


# ============ s3 : la forêt s'installe ============
def s3(ctx, t, d):
    salon(ctx, t, night=True)
    n = int(1 + ease(prog(t, 0.3, d - 1.5)) * 7)
    spots = [(540, 1.0, '#2f8a4e', 'happy'), (190, 0.75, '#3a9d5d', 'happy'), (880, 0.8, '#256e3f', 'happy'),
             (360, 0.55, '#4caf6b', 'happy'), (720, 0.6, '#2f7a4a', 'happy'), (60, 0.5, '#3a9d5d', 'happy'),
             (1020, 0.55, '#256e3f', 'happy'), (540, 0.45, '#4caf6b', 'happy')]
    order = [1, 2, 3, 4, 5, 6, 7]
    for k in order[:n - 1]:
        x, sc, c, m = spots[k]
        sapin(ctx, x, FLOOR_Y + 30 + (k % 2) * 40, s=sc, t=t + k, col=c, faced=True, mood=m, balls=None,
              guirlande=False, star=False, talk=(int(t * 2) + k) % 3 == 0, sway=math.sin(t * 3 + k) * 0.03)
    sapin(ctx, 540, FLOOR_Y + 60, s=0.8, t=t, faced=True, balls='#f2c230', mood='happy', talk=t < 1.5)
    if n >= 3:
        stamp_like(ctx, 250, 330, 'tante Épicéa', prog(t, 2.4, 0.3), size=46)
    if n >= 5:
        stamp_like(ctx, 830, 420, 'cousins Pins', prog(t, 3.6, 0.3), size=46)


# ============ s4 : balcon, écureuil locataire ============
def s4(ctx, t, d):
    sky(ctx, '#1b2a4a', '#3a4f7a')
    snowfall(ctx, t, n=50, seed=4)
    # façade
    ctx.rectangle(0, 250, W, 950); fill(ctx, '#d9c7a8'); ctx.fill()
    rrect(ctx, 560, 330, 380, 420, 10); shape(ctx, '#ffd88a')
    ctx.rectangle(745, 330, 8, 420); fill(ctx, OUT); ctx.fill()
    squirrel(ctx, 700, 700, s=1.3, t=t)
    # noisettes
    for i in range(min(5, int(prog(t, 1.5, 2.5) * 6))):
        ellipse(ctx, 820 + (i % 3) * 40, 720 - (i // 3) * 35, 20, 16); shape(ctx, '#a8692c', lw=4)
    stamp_like(ctx, 750, 285, 'LOYER : 5 noisettes', prog(t, 2.0, 0.3), size=42)
    # balcon
    ctx.rectangle(0, 1000, W, 30); fill(ctx, '#555555'); ctx.fill()
    for i in range(0, W, 60):
        ctx.rectangle(i, 1030, 10, 170); fill(ctx, '#555555'); ctx.fill()
    ctx.rectangle(0, 1190, W, 20); fill(ctx, '#555555'); ctx.fill()
    # Gilbert dans un sac de couchage
    ctx.save(); ctx.translate(300, 960)
    rrect(ctx, -230, -90, 460, 140, 70); shape(ctx, '#3d6fb6')
    ctx.restore()
    gilbert_head(ctx, 120, 900, t)
    for k in range(3):
        ph = (t * 0.6 + k / 3) % 1
        text(ctx, 'z', 200 + k * 40 + ph * 30, 780 - ph * 120, 50 + k * 10, '#ffffff')


def gilbert_head(ctx, x, y, t):
    ctx.save(); ctx.translate(x, y)
    ellipse(ctx, 0, 0, 90, 88); shape(ctx, '#f0c29e')
    eyes(ctx, 0, -10, 32, 15, blink=1.0)
    fill(ctx, OUT); ctx.set_line_width(5)
    for sx in (-1, 1):
        ctx.arc(sx * 32, -10, 24, 0, 2 * math.pi); ctx.stroke()
    ctx.move_to(-60, 35); ctx.curve_to(-30, 20, 30, 20, 60, 35); fill(ctx, '#cfcfcf'); ctx.set_line_width(14); ctx.stroke()
    ctx.restore()
    bonnet(ctx, x, y - 50, 0.85)


# ============ s5 : Gilbert en pot ============
def s5(ctx, t, d):
    salon(ctx, t)
    snowfall(ctx, t, x0=640, x1=970, y0=260, y1=640, n=12, r=5)
    for k, (x, sc) in enumerate(((140, 0.6), (950, 0.65))):
        sapin(ctx, x, FLOOR_Y + 40, s=sc, t=t + k, faced=True, mood='happy', balls=None, guirlande=False, star=False)
    sapin(ctx, 540, FLOOR_Y - 80, s=0.75, t=t, faced=True, balls='#f2c230', mood='happy', talk=1.5 < t < 3)
    # cadeau = Gilbert en pot
    up = ease(prog(t, 1.5, 1.2))
    px, py = 540, FLOOR_Y + 60
    ctx.save(); ctx.translate(px, py)
    rrect(ctx, -150, -170, 300, 170, 18); shape(ctx, '#b5523b')
    ctx.restore()
    if up > 0:
        ctx.save(); ctx.rectangle(0, 0, W, py - 160); ctx.clip()
        gilbert(ctx, px, py - 160 + (1 - up) * 300 + 200, s=0.6, t=t, mood='shock', look=(0, -1))
        ctx.restore()
    # ruban
    ctx.save(); ctx.translate(px, py - 85)
    ctx.rectangle(-150, -15, 300, 30); fill(ctx, '#f2c230'); ctx.fill()
    for sx in (-1, 1):
        ellipse(ctx, sx * 50, -10, 50, 30); shape(ctx, '#f2c230', lw=5)
    ctx.arc(0, -10, 18, 0, 2 * math.pi); shape(ctx, '#e0a020', lw=5)
    ctx.restore()
    stamp_like(ctx, 830, 900, 'Pour : la forêt', prog(t, 2.6, 0.3), col='#ffffff', fg='#d8343f', size=50)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
