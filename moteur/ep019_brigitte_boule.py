"""Épisode 19 : Brigitte voulait juste secouer une boule à neige."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot3a import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep019-brigitte-boule'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180
GCOLS = ('#d8343f', '#f2a03a', '#f2c230', '#4f9a6b', '#3d6fb6', '#8a5ab6')


def brigitte(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#c0516b', legs='#4b4f66', hair='#d9a05b',
           hairstyle='curly', skirt=True, seed=4, **kw)


def tag(ctx, x, y, txt, p, col='#111111', fg='#ffe066', size=56, rot=-0.06):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); k = ease_out_back(p); ctx.scale(k, k); ctx.rotate(rot)
    w = text_width(ctx, txt, size) + 60
    rrect(ctx, -w / 2, -size * 0.85, w, size * 1.5, 18); shape(ctx, col, lw=5)
    text(ctx, txt, 0, size * 0.25, size, fg, font='Inter Display Black')
    ctx.restore()


def mini_village(ctx, t, r):
    """Village dans une boule (repère centré, rayon r)."""
    k = r / 300
    ctx.save(); ctx.scale(k, k)
    ctx.rectangle(-300, 120, 600, 200); fill(ctx, '#ffffff'); ctx.fill()
    eglise(ctx, 0, 130, 0.55)
    maisonnette(ctx, -170, 140, 0.9)
    maisonnette(ctx, 170, 140, 0.9, wall='#e8d2b0', roof='#6d4430')
    mini_sapin(ctx, -80, 150, 0.6); mini_sapin(ctx, 250, 120, 0.5); mini_sapin(ctx, -250, 120, 0.5)
    ctx.restore()


def etagere(ctx, t, glow=-1):
    for row in range(3):
        y = 470 + row * 230
        rrect(ctx, 50, y, 980, 26, 6); shape(ctx, '#b07a4a', lw=5)
        for i in range(7):
            c = GCOLS[(i + row * 2) % 6] if row < 2 else GCOLS[i % 6]
            boule_neige(ctx, 110 + i * 143, y - 70, r=55, t=t, base=c, inner=mini_village, snow=0.3)


# ============ s0 : 112 boules ============
def s0(ctx, t, d):
    salon(ctx, t, wall='#f6e6e9', window=False)
    etagere(ctx, t)
    brigitte(ctx, 540, FLOOR_Y + 40, s=0.75, t=t, mood='proud', arms='wave' if t > 1.5 else 'down')
    tag(ctx, 540, 300, '112 boules', prog(t, 1.2, 0.3), col='#3d6fb6', fg='#ffffff', size=64)
    tag(ctx, 840, 1080, 'rangées par couleur', prog(t, 3.0, 0.3), size=40)


# ============ s1 : elle secoue, il neige dans la boule ============
def s1(ctx, t, d):
    sky(ctx, '#f6e6e9', '#efd6dc')
    sh = 1.0 if 0.3 < t < 1.6 else 0.0
    snow = clamp(prog(t, 0.6, 1.0))
    boule_neige(ctx, 540, 620, r=330, t=t, base='#3d6fb6', inner=mini_village, snow=snow, shake=sh)
    # mains
    for sx in (-1, 1):
        ox = math.sin(t * 30) * 12 * sh
        ellipse(ctx, 540 + sx * 330 + ox, 900, 70, 55); shape(ctx, '#f2c4a0')
    if t > 2.8:
        tag(ctx, 540, 1130, "C'est joli.", prog(t, 2.8, 0.3), col='#ffffff', fg=OUT, size=60, rot=0.03)


# ============ s2 : il neige dans la cuisine ============
def s2(ctx, t, d):
    salon(ctx, t, wall='#e6f0e6', floor_col='#d8d0c4', window=False)
    # placards
    for i in range(3):
        rrect(ctx, 80 + i * 320, 140, 280, 260, 10); shape(ctx, '#a6c8a0')
    # table
    rrect(ctx, 160, 880, 760, 40, 10); shape(ctx, '#b07a4a')
    for sx in (200, 840):
        rrect(ctx, sx, 920, 30, 260, 6); shape(ctx, '#b07a4a')
    # tasse
    ctx.save(); ctx.translate(700, 880)
    rrect(ctx, -60, -110, 120, 110, 18); shape(ctx, '#ffffff')
    ctx.arc(72, -55, 28, -1.5, 1.5); fill(ctx, OUT); ctx.set_line_width(10); ctx.stroke()
    pile = prog(t, 1.5, 2.5)
    ellipse(ctx, 0, -110 - pile * 30, 55, 14 + pile * 25); shape(ctx, '#ffffff', lw=4)
    ctx.restore()
    # neige sur la table
    acc = prog(t, 0.5, 3.5)
    ctx.move_to(160, 885); ctx.curve_to(400, 885 - acc * 50, 650, 885 - acc * 40, 920, 885); fill(ctx, '#ffffff'); ctx.fill()
    snowfall(ctx, t, n=70, seed=7, y0=-200, y1=1200, r=9)
    brigitte(ctx, 380, FLOOR_Y + 40, s=0.8, t=t, mood='shock', look=(0, -1), arms='hold')


# ============ s3 : le village sous une bulle ============
def s3(ctx, t, d):
    sky(ctx, '#8fb8e0', '#e6f0fa')
    floor(ctx, 1050, '#ffffff', '#dde6ee')
    snowfall(ctx, t, n=30, seed=3, r=6)
    eglise(ctx, 540, 1060, 1.1)
    for x, c, r in ((150, '#f3e0c0', '#b5523b'), (900, '#e8d2b0', '#6d4430')):
        maisonnette(ctx, x, 1060, 2.0, wall=c, roof=r)
    mini_sapin(ctx, 330, 1060, 1.2); mini_sapin(ctx, 730, 1060, 1.0)
    # dôme
    p = ease(prog(t, 0.5, 1.5))
    ctx.save()
    ctx.arc(540, 1060, 760, math.pi, math.pi + math.pi * p)
    fill(ctx, '#ffffff', 0.9); ctx.set_line_width(14); ctx.stroke()
    ctx.restore()
    if p > 0.99:
        ctx.arc(540, 1060, 760, math.pi, 2 * math.pi); fill(ctx, '#d9f1ff', 0.18); ctx.fill()
        ctx.arc(300, 600, 80, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.35); ctx.fill()
    # volets ouverts au premier plan
    o = ease(prog(t, 0, 0.6))
    if o < 1:
        ctx.rectangle(0, -300, 540 * (1 - o), 1900); shape(ctx, '#4f7a9a')
        ctx.rectangle(540 + 540 * o, -300, 540 * (1 - o) + 20, 1900); shape(ctx, '#4f7a9a')
    brigitte(ctx, 900, 1130, s=0.55, t=t, mood='shock', look=(-1, -1), face=-1)


# ============ s4 : tremblement, l'œil géant ============
def s4(ctx, t, d):
    sh = 1.0 if t > 0.8 else 0.0
    ctx.save(); ctx.translate(math.sin(t * 37) * 18 * sh, math.cos(t * 29) * 12 * sh)
    sky(ctx, '#8fb8e0', '#e6f0fa')
    # œil géant derrière la vitre
    p = ease(prog(t, 1.8, 1.2))
    if p > 0:
        ctx.save(); ctx.translate(540, 520)
        ellipse(ctx, 0, 0, 380, 240 * p); shape(ctx, '#ffffff', lw=12)
        ctx.save(); ellipse(ctx, 0, 0, 380, 240 * p); ctx.clip()
        lx = math.sin(t * 1.3) * 60
        ctx.arc(lx, 0, 160, 0, 2 * math.pi); shape(ctx, '#5a9ad8', lw=10)
        ctx.arc(lx, 0, 75, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
        ctx.arc(lx - 40, -50, 30, 0, 2 * math.pi); fill(ctx, '#ffffff'); ctx.fill()
        ctx.restore()
        ctx.restore()
    floor(ctx, 1050, '#ffffff', '#dde6ee')
    eglise(ctx, 540, 1060, 1.1)
    for x, c, r in ((150, '#f3e0c0', '#b5523b'), (900, '#e8d2b0', '#6d4430')):
        maisonnette(ctx, x, 1060, 2.0, wall=c, roof=r)
    ctx.arc(540, 1060, 760, math.pi, 2 * math.pi); fill(ctx, '#ffffff', 0.9); ctx.set_line_width(14); ctx.stroke()
    ctx.arc(540, 1060, 760, math.pi, 2 * math.pi); fill(ctx, '#d9f1ff', 0.15); ctx.fill()
    snowfall(ctx, t * 3, n=50, seed=5, r=7)
    brigitte(ctx, 880, 1130, s=0.55, t=t, mood='shock', look=(-1, -1), face=-1, arms='up')
    ctx.restore()


# ============ s5 : Théo, 3 ans : encore ! ============
def s5(ctx, t, d):
    sky(ctx, '#fff1c9', '#ffd9a0')
    sh = 1.0 if (t % 1.6) < 0.9 else 0.2
    # Théo
    ctx.save(); ctx.translate(540, 1250)
    rrect(ctx, -300, -120, 600, 400, 120); shape(ctx, '#4fb3e8')
    ellipse(ctx, 0, -330, 250, 230); shape(ctx, '#f7d0b0')
    for a in range(200, 345, 22):
        r = math.radians(a)
        ctx.arc(math.cos(r) * 230, -340 + math.sin(r) * 200, 50, 0, 2 * math.pi); shape(ctx, '#e8b04a', lw=5)
    eyes(ctx, 0, -360, 90, 32, mood='happy', blink=blink_at(t, 2))
    for sx in (-1, 1):
        ellipse(ctx, sx * 150, -280, 40, 24); fill(ctx, '#f08a8a', 0.7); ctx.fill()
    mouth(ctx, 0, -240, 110, talk_amt(t, t > 2.0), 'happy')
    ctx.restore()
    # boule tenue au-dessus
    ox = math.sin(t * 28) * 25 * sh
    boule_neige(ctx, 540 + ox, 500, r=240, t=t, base='#d8343f', inner=mini_village, snow=1.0)
    # mini Brigitte dedans
    brigitte(ctx, 600 + ox, 640, s=0.12, t=t, mood='shock', arms='up')
    for sx in (-1, 1):
        ellipse(ctx, 540 + ox + sx * 240, 680, 75, 60); shape(ctx, '#f7d0b0')
    if t > 2.0:
        bubble(ctx, 830, 260, 'ENCORE !', size=80, tail=(-0.6, 1), pop=prog(t, 2.0, 0.3))
    tag(ctx, 860, 830, 'Théo, 3 ans', prog(t, 0.6, 0.3), size=44)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
