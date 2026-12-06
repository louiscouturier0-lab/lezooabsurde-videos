"""Épisode 17 : Françoise voulait juste baisser le chauffage."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot3a import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep017-francoise-radiateur'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def francoise(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#6a8f5a', legs='#4b4f66', hair='#b8b8c8',
           hairstyle='bun', glasses=True, skirt=True, seed=6, **kw)


def tag(ctx, x, y, txt, p, col='#111111', fg='#ffe066', size=56, rot=-0.06):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); k = ease_out_back(p); ctx.scale(k, k); ctx.rotate(rot)
    w = text_width(ctx, txt, size) + 60
    rrect(ctx, -w / 2, -size * 0.85, w, size * 1.5, 18); shape(ctx, col, lw=5)
    text(ctx, txt, 0, size * 0.25, size, fg, font='Inter Display Black')
    ctx.restore()


def thermometre(ctx, x, y, level, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -25, -300, 50, 300, 25); shape(ctx, '#ffffff')
    h = 40 + level * 230
    rrect(ctx, -12, -h, 24, h, 12); fill(ctx, '#e8402e'); ctx.fill()
    ctx.arc(0, 20, 45, 0, 2 * math.pi); shape(ctx, '#e8402e')
    ctx.restore()


def plage_salon(ctx, t, sand=1.0):
    salon(ctx, t, wall='#f6e2c4' if sand > 0.5 else '#f1e4cf')
    if sand > 0:
        ctx.rectangle(0, FLOOR_Y, W, 800); fill(ctx, '#f2d48a', sand); ctx.fill()
        for i in range(25):
            ctx.arc((i * 137) % W, FLOOR_Y + 30 + (i * 53) % 150, 4, 0, 2 * math.pi); fill(ctx, '#d9b25e', sand); ctx.fill()


# ============ s0 : 19 degrés, jamais plus ============
def s0(ctx, t, d):
    salon(ctx, t)
    canape(ctx, 760, FLOOR_Y, 0.75, col='#3d6fb6')
    rrect(ctx, 80, 750, 420, 320, 12); shape(ctx, '#ffffff')
    text(ctx, 'RÈGLE N°1', 290, 840, 52, '#d8343f', font='Inter Display Black')
    text(ctx, '19 °C', 290, 950, 90, OUT, font='Inter Display Black')
    text(ctx, 'JAMAIS PLUS', 290, 1030, 44, OUT, font='Inter Display Black')
    thermometre(ctx, 560, 650, 0.35)
    francoise(ctx, 760, FLOOR_Y + 40, s=0.9, t=t, mood='proud', arms='point' if t > 1.5 else 'down', look=(-1, 0), face=-1)
    tag(ctx, 760, 330, 'raisonnable', prog(t, 1.0, 0.3), col='#4f9a6b', fg='#ffffff')


# ============ s1 : le radiateur tousse ============
def s1(ctx, t, d):
    salon(ctx, t)
    cough = t > 2.6
    radiateur(ctx, 600, FLOOR_Y + 10, s=1.0, t=t, temp='19', mood='sad' if cough else 'normal',
              talk=cough and (t % 0.6) < 0.3, shake=1.0 if cough else 0)
    francoise(ctx, 200, FLOOR_Y + 40, s=0.85, t=t, mood='normal' if not cough else 'shock', arms='point', look=(1, 0))
    if cough:
        for k in range(3):
            ph = (t * 1.2 + k / 3) % 1
            ctx.arc(600 + 40 + k * 30, 720 - ph * 200, 30 + ph * 30, 0, 2 * math.pi); fill(ctx, '#bbbbbb', 0.8 * (1 - ph)); ctx.fill()
        bubble(ctx, 780, 420, 'KOF ! KOF !', size=64, tail=(-0.5, 1), pop=prog(t, 2.6, 0.3))


# ============ s2 : 25... 32... il boude ============
def s2(ctx, t, d):
    salon(ctx, t)
    if t < 1.6:
        temp, h, m = '25', 0.4, 'normal'
    elif t < 3.0:
        temp, h, m = '22', 0.3, 'angry'
    else:
        temp, h, m = '32', 0.7, 'angry'
    radiateur(ctx, 600, FLOOR_Y + 10, s=1.0, t=t, temp=temp, mood=m, heat=h)
    francoise(ctx, 200, FLOOR_Y + 40, s=0.85, t=t, mood='angry' if t > 1.4 else 'shock',
              arms='point' if 1.4 < t < 2.6 else 'down', look=(1, 0))
    if t > 3.4:
        bubble(ctx, 700, 380, 'Hmpf.', size=70, tail=(0, 1), pop=prog(t, 3.4, 0.3))
    # sueur
    if t > 3.0:
        for sx in (-1, 1):
            ph = (t * 1.3 + (sx + 1) * 0.3) % 1
            ctx.arc(200 + sx * 90, FLOOR_Y + 40 - 0.85 * 480 + ph * 60, 10, 0, 2 * math.pi); fill(ctx, '#7cc7ff', 1 - ph); ctx.fill()


# ============ s3 : 40 degrés, palmiers ============
def s3(ctx, t, d):
    sand = ease(prog(t, 1.5, 1.5))
    plage_salon(ctx, t, sand)
    g = ease(prog(t, 0.6, 2.0))
    for k, (px, sc) in enumerate(((180, 1.0), (900, 0.85), (560, 0.6))):
        gg = clamp(g * 1.3 - k * 0.15)
        if gg > 0:
            palmier(ctx, px, FLOOR_Y + 40, s=sc * gg, t=t)
    radiateur(ctx, 560, FLOOR_Y + 30, s=0.75, t=t, temp='40', mood='happy', heat=1.0)
    rays(ctx, 540, 300, t, col='#fff3b0', a=0.15 * sand)
    tag(ctx, 540, 330, '40 °C', prog(t, 0.2, 0.3), col='#e8402e', fg='#ffffff', size=80)


# ============ s4 : touristes et perroquet glacier ============
def s4(ctx, t, d):
    plage_salon(ctx, t)
    palmier(ctx, 1000, FLOOR_Y + 40, s=0.8, t=t)
    # porte
    rrect(ctx, 60, 520, 260, 660, 10); shape(ctx, '#7a4b2e')
    rrect(ctx, 80, 540, 220, 620, 8); fill(ctx, '#bfe6f5'); ctx.fill()
    cols = ('#ff9ec4', '#7cc7ff', '#ffe066')
    for k in range(3):
        a = prog(t, 0.3 + k * 0.6, 0.8)
        if a > 0:
            x = 120 + k * 150 + ease(a) * 60
            person(ctx, x, FLOOR_Y + 40, s=0.6, t=t + k, top=cols[k], legs='#f2c4a0', hair=['#5b3a26', '#e0a43a', '#222222'][k],
                   hairstyle=['short', 'long', 'curly'][k], mood='happy', walk=t * 1.5 if a < 1 else 0, seed=k)
            # serviette
            ctx.save(); ctx.translate(x + 50, FLOOR_Y + 40 - 0.6 * 300); ctx.rotate(0.3)
            rrect(ctx, -20, 0, 40, 130, 8); shape(ctx, cols[(k + 1) % 3], lw=5); ctx.restore()
    # stand du perroquet
    rrect(ctx, 650, 900, 300, 280, 14); shape(ctx, '#ffffff')
    for i in range(5):
        ctx.rectangle(650 + i * 60, 880, 30, 40); fill(ctx, '#e8402e'); ctx.fill()
    text(ctx, 'GLACES', 800, 1030, 50, '#e8402e', font='Inter Display Black')
    perroquet(ctx, 800, 820, s=0.9, t=t, face_dir=-1)
    for k, c in enumerate(('#ff9ec4', '#a6e3a1', '#fff3b0')):
        glace(ctx, 700 + k * 100, 1100, 0.8, c)
    if t > 2.5:
        bubble(ctx, 760, 480, 'Fraise ? Pistache ?', size=52, tail=(0.3, 1), pop=prog(t, 2.5, 0.3))


# ============ s5 : factures en carte postale ============
def s5(ctx, t, d):
    plage_salon(ctx, t)
    palmier(ctx, 120, FLOOR_Y + 40, s=0.9, t=t)
    # transat
    ctx.save(); ctx.translate(620, FLOOR_Y + 20)
    ctx.move_to(-220, 0); ctx.line_to(-120, -60); ctx.line_to(200, -60); ctx.line_to(260, -260)
    fill(ctx, OUT); ctx.set_line_width(14); ctx.stroke()
    ctx.restore()
    francoise(ctx, 600, FLOOR_Y - 30, s=0.75, t=t, mood='happy', arms='hold', look=(-1, -0.5))
    lunettes_soleil(ctx, 600, FLOOR_Y - 30 - 0.75 * 434, 1.1)
    # carte postale
    p = ease_out_back(prog(t, 1.4, 0.5))
    if p > 0:
        ctx.save(); ctx.translate(450, 520); ctx.rotate(-0.08); ctx.scale(p, p)
        rrect(ctx, -300, -180, 600, 360, 14); shape(ctx, '#ffffff')
        ctx.save(); rrect(ctx, -280, -160, 560, 230, 8); ctx.clip()
        g = cairo.LinearGradient(0, -160, 0, 70)
        g.add_color_stop_rgb(0, *hexc('#ff7a59')[:3]); g.add_color_stop_rgb(1, *hexc('#ffd27a')[:3])
        ctx.set_source(g); ctx.paint()
        ctx.arc(0, 60, 90, 0, 2 * math.pi); fill(ctx, '#ffe9a0'); ctx.fill()
        ctx.rectangle(-280, 40, 560, 40); fill(ctx, '#e8604a'); ctx.fill()
        ctx.restore()
        text(ctx, "FACTURE D'ÉLECTRICITÉ", 0, 130, 40, OUT, font='Inter Display Black')
        ctx.restore()
    radiateur(ctx, 800, FLOOR_Y + 30, s=0.5, t=t, temp='40', mood='happy', heat=0.8)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
