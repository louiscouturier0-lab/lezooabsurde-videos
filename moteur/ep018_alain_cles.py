"""Épisode 18 : Alain voulait juste retrouver ses clés."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot3a import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep018-alain-cles'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180
KCOLS = ('#e6c04a', '#c0c6cf', '#d98b4a')


def alain(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#e9b68f', top='#3d6fb6', legs='#3a3a46', hair='#3a2a22',
           hairstyle='short', moustache='#3a2a22', seed=11, **kw)


def tag(ctx, x, y, txt, p, col='#111111', fg='#ffe066', size=56, rot=-0.06):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); k = ease_out_back(p); ctx.scale(k, k); ctx.rotate(rot)
    w = text_width(ctx, txt, size) + 60
    rrect(ctx, -w / 2, -size * 0.85, w, size * 1.5, 18); shape(ctx, col, lw=5)
    text(ctx, txt, 0, size * 0.25, size, fg, font='Inter Display Black')
    ctx.restore()


def entree(ctx, t):
    salon(ctx, t, wall='#dfe8e1', window=False)
    rrect(ctx, 680, 430, 300, 750, 10); shape(ctx, '#8a5a3a')
    ctx.arc(930, 820, 16, 0, 2 * math.pi); shape(ctx, '#f2c230', lw=4)
    # meuble + bol
    rrect(ctx, 120, 860, 420, 40, 8); shape(ctx, '#b07a4a')
    for sx in (150, 480):
        rrect(ctx, sx, 900, 30, 280, 6); shape(ctx, '#b07a4a')


def bol(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-110, -60); ctx.curve_to(-100, 20, 100, 20, 110, -60); ctx.close_path(); shape(ctx, '#4f9ad8')
    ellipse(ctx, 0, -60, 110, 22); shape(ctx, '#3a7ab8')
    ctx.restore()


def frigo(ctx, x, y, s=1.0, open_=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -150, -620, 300, 620, 20); shape(ctx, '#f4f6f8')
    if open_ > 0:
        rrect(ctx, -130, -600, 260, 580, 10); fill(ctx, '#dff3ff'); ctx.fill()
        for k in range(3):
            ctx.rectangle(-130, -440 + k * 150, 260, 8); fill(ctx, '#9fb8c8'); ctx.fill()
        ellipse(ctx, -50, -470, 40, 30); shape(ctx, '#f2c230', lw=4)
        rrect(ctx, 20, -340, 60, 90, 10); shape(ctx, '#ffffff', lw=4)
        ctx.arc(-40, -170, 35, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=4)
        ctx.save(); ctx.translate(150, 0); ctx.scale(open_, 1)
        rrect(ctx, 0, -620, 200, 620, 20); shape(ctx, '#e4e8ec'); ctx.restore()
    else:
        ctx.rectangle(-150, -400, 300, 6); fill(ctx, OUT); ctx.fill()
        rrect(ctx, 110, -560, 16, 120, 8); shape(ctx, '#bbbbbb', lw=4)
    ctx.restore()


# ============ s0 : le petit bol ============
def s0(ctx, t, d):
    entree(ctx, t)
    bol(ctx, 330, 860)
    drop = ease(prog(t, 1.0, 0.7))
    if drop < 1:
        for k in range(3):
            cle(ctx, 300 + k * 50, 500 + drop * 260, 0.35, t, col=KCOLS[k], rot=0.4 - k * 0.3, faced=False)
    else:
        for k in range(3):
            cle(ctx, 290 + k * 50, 760, 0.35, t, col=KCOLS[k], rot=0.4 - k * 0.3, faced=False)
        bol(ctx, 330, 860)  # devant
    alain(ctx, 560, FLOOR_Y + 40, s=0.85, t=t, mood='happy', arms='point' if t < 1.8 else 'down', look=(-1, 0), face=-1)
    tag(ctx, 330, 360, 'depuis 20 ans', prog(t, 2.2, 0.3))


# ============ s1 : bol vide, il cherche partout ============
def s1(ctx, t, d):
    salon(ctx, t, wall='#dfe8e1')
    canape(ctx, 260, FLOOR_Y, 0.75, col='#c0516b')
    frigo(ctx, 830, FLOOR_Y, 0.9, open_=ease(prog(t, 3.8, 0.4)))
    # coussins qui volent
    for k in range(3):
        p = prog(t, 2.7 + k * 0.3, 1.2)
        if 0 < p < 1:
            ctx.save(); ctx.translate(260 + (k - 1) * 150 + p * 120, 920 - math.sin(p * math.pi) * 400); ctx.rotate(p * 6)
            rrect(ctx, -60, -40, 120, 80, 25); shape(ctx, ['#ffe066', '#7cc7ff', '#a6e3a1'][k]); ctx.restore()
    alain(ctx, 560, FLOOR_Y + 40, s=0.85, t=t, mood='shock', arms='up' if t > 2.6 else 'hold',
          look=((math.sin(t * 4) > 0) * 2 - 1, 0))
    if t < 2.6:
        bol(ctx, 560, 560, 0.9)
        tag(ctx, 560, 380, 'VIDE', prog(t, 0.3, 0.3), col='#d8343f', fg='#ffffff', size=70)


# ============ s2 : le petit mot ============
def s2(ctx, t, d):
    entree(ctx, t)
    bol(ctx, 330, 860)
    p = ease(prog(t, 0.8, 0.8))
    ctx.save(); ctx.translate(330 + p * 210, 800 - p * 330); ctx.rotate(-0.15 + p * 0.1); k = 0.3 + p * 0.7; ctx.scale(k, k)
    rrect(ctx, -330, -230, 660, 460, 10); shape(ctx, '#fffbe8')
    for i in range(6):
        ctx.rectangle(-300, -150 + i * 70, 600, 3); fill(ctx, '#bcd4ea'); ctx.fill()
    if p > 0.8:
        text(ctx, 'On part.', 0, -120, 54, OUT, font='Inter Display Black')
        text(ctx, 'On a besoin', 0, -40, 50, OUT)
        text(ctx, 'de vacances.', 0, 25, 50, OUT)
        text(ctx, '— les clés', 60, 140, 52, '#d8343f', font='Inter Display Black')
    ctx.restore()
    alain(ctx, 930, FLOOR_Y + 40, s=0.75, t=t, mood='shock' if t > 2.5 else 'normal', look=(-1, -0.5), face=-1)


# ============ s3 : carte postale de Biarritz, surf ============
def s3(ctx, t, d):
    sky(ctx, '#ffd9a0', '#ff9e7a')
    p = ease_out_back(prog(t, 0.2, 0.5))
    ctx.save(); ctx.translate(540, 650); ctx.rotate(0.04); ctx.scale(p, p)
    rrect(ctx, -460, -430, 920, 860, 18); shape(ctx, '#ffffff')
    ctx.save(); rrect(ctx, -430, -400, 860, 680, 10); ctx.clip()
    sky(ctx, '#7cc7ff', '#d9f1ff')
    sun(ctx, 300, -250, 60)
    for k in range(3):
        yy = 80 + k * 90
        ctx.move_to(-450, yy)
        for i in range(10):
            ctx.curve_to(-430 + i * 95, yy - 40 - 20 * math.sin(t * 3 + i + k), -400 + i * 95, yy - 40, -360 + i * 95, yy)
        ctx.line_to(450, 400); ctx.line_to(-450, 400); ctx.close_path(); fill(ctx, ['#4fb3e8', '#2f8fd0', '#1f6fb0'][k]); ctx.fill()
    for k in range(3):
        bx = -260 + k * 250
        by = 20 + math.sin(t * 2.5 + k) * 25
        ctx.save(); ctx.translate(bx, by + 60); ctx.rotate(math.sin(t * 2 + k) * 0.1)
        ellipse(ctx, 0, 0, 110, 20); shape(ctx, ['#ff6b8b', '#ffe066', '#7cf0a0'][k], lw=5); ctx.restore()
        cle(ctx, bx, by - 70, 0.42, t, col=KCOLS[k], rot=math.sin(t * 2 + k) * 0.15, mood='happy', seed=k)
    ctx.restore()
    text(ctx, 'BIARRITZ', 0, 380, 90, '#e8402e', font='Inter Display Black')
    ctx.restore()


# ============ s4 : la photo : bronzées, tatouage ============
def s4(ctx, t, d):
    sky(ctx, '#ffe7b8', '#ffd28a')
    ctx.save(); ctx.translate(540, 650); ctx.rotate(-0.04)
    rrect(ctx, -440, -440, 880, 880, 10); shape(ctx, '#ffffff')
    ctx.save(); rrect(ctx, -400, -400, 800, 700, 6); ctx.clip()
    sky(ctx, '#7cc7ff', '#f2d48a')
    ctx.rectangle(-400, 150, 800, 200); fill(ctx, '#f2d48a'); ctx.fill()
    palmier(ctx, -330, 330, 0.6, t)
    for k in range(3):
        bx = -180 + k * 180
        cle(ctx, bx, 40, 0.65, t, col=KCOLS[k], tan=True, tattoo=(k == 2), mood='happy', seed=k + 2,
            rot=(k - 1) * 0.12)
        ctx.save(); ctx.translate(bx, 40); ctx.rotate((k - 1) * 0.12)
        lunettes_soleil(ctx, 0, -32, 0.9); ctx.restore()
    ctx.restore()
    ctx.restore()
    if t > 2.6:
        # zoom tatouage
        tag(ctx, 760, 990, 'clé de la cave ♥', prog(t, 2.6, 0.3), col='#d8343f', fg='#ffffff', size=46)


# ============ s5 : par la fenêtre, le chat demande le badge ============
def s5(ctx, t, d):
    sky(ctx, '#1b2a4a', '#3a4f7a')
    ctx.rectangle(0, 300, W, 900); fill(ctx, '#d9c7a8'); ctx.fill()
    floor(ctx, FLOOR_Y, '#5a6a50', '#4a5a40')
    # fenêtre
    rrect(ctx, 520, 420, 420, 460, 10); shape(ctx, '#ffd88a')
    ctx.rectangle(500, 870, 460, 30); fill(ctx, '#bbbbbb'); ctx.fill()
    chat(ctx, 820, 870, s=0.9, t=t, mood='normal', cap=True, talk=(2.2 < t < 3.2), face_dir=-1)
    # échelle
    for sx in (300, 420):
        ctx.move_to(sx, FLOOR_Y + 20); ctx.line_to(sx + 140, 880); fill(ctx, '#a8743f'); ctx.set_line_width(16); ctx.stroke()
    for k in range(6):
        f = (k + 0.5) / 6
        ctx.move_to(300 + 140 * f, FLOOR_Y + 20 - (FLOOR_Y - 860) * f); ctx.line_to(420 + 140 * f, FLOOR_Y + 20 - (FLOOR_Y - 860) * f)
        ctx.set_line_width(10); ctx.stroke()
    cl = ease(prog(t, 0, 1.8))
    alain(ctx, 330 + cl * 80, FLOOR_Y + 40 - cl * 220, s=0.7, t=t, mood='shock' if t > 2.4 else 'normal',
          arms='up', look=(1, -0.5))
    if t > 2.2:
        bubble(ctx, 760, 260, 'Badge, svp.', size=60, tail=(0.3, 1), pop=prog(t, 2.2, 0.3))
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
