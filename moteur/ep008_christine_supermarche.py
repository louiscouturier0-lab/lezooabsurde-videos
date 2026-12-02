"""Épisode 8 : Christine et la carte de fidélité."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from episode_common import episode, build_scenes, end_card
from persos_ep08_11 import *

EP_ID = 'ep008-christine-supermarche'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def christine(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('coat', '#8e5cb5'); kw.setdefault('hair', '#c46b2e'); kw.setdefault('style', 'bob')
    person(ctx, x, y, s, t, glasses=True, seed=1, **kw)


def caissiere(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('coat', '#2f8f6b'); kw.setdefault('hair', '#2b2118'); kw.setdefault('style', 'bun')
    person(ctx, x, y, s, t, seed=3, skin='#c98e6b', **kw)


def caddie(ctx, x, y, s=1.0, items=0, col='#b9c0cc'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-130, -260); ctx.line_to(140, -260); ctx.line_to(110, -90); ctx.line_to(-110, -90); ctx.close_path()
    shape(ctx, col, lw=7)
    fill(ctx, '#8a93a3'); ctx.set_line_width(4)
    for k in range(1, 6):
        xx = -130 + k * 45
        ctx.move_to(xx, -258); ctx.line_to(xx - 4, -92); ctx.stroke()
    ctx.move_to(-130, -260); ctx.line_to(-190, -300); fill(ctx, OUT); ctx.set_line_width(9); ctx.stroke()
    ctx.move_to(-100, -90); ctx.line_to(-90, -40); ctx.line_to(110, -40); ctx.stroke()
    for wx in (-80, 90):
        ctx.arc(wx, -20, 20, 0, 2 * math.pi); shape(ctx, '#333333', lw=5)
    # articles
    if items >= 1:
        rrect(ctx, -110, -340, 60, 100, 10); shape(ctx, '#ffffff'); text(ctx, 'LAIT', -80, -280, 20, '#3d6fb6', font='Inter Display Black')
    if items >= 2:
        rrect(ctx, -40, -320, 80, 80, 8); shape(ctx, '#f5c542'); text(ctx, 'PÂTES', 0, -272, 20, OUT, font='Inter Display Black')
    if items >= 3:
        for k in range(3):
            rrect(ctx, 50 + k * 28, -300, 26, 60, 6); shape(ctx, '#f07aa8', lw=4)
    ctx.restore()


def aisle(ctx, t, lights=1.0):
    sky(ctx, '#eef3f7', '#d9e3ea')
    for k in range(6):  # néons
        rrect(ctx, 80 + k * 170, 60, 120, 22, 10); fill(ctx, '#ffffff', lights); ctx.fill()
    floor(ctx, FLOOR_Y, '#cfd6dd', '#b8c1ca')
    for xx in range(0, W, 140):
        ctx.move_to(xx, FLOOR_Y); ctx.line_to(xx + (xx - W / 2) * 0.5, H); fill(ctx, '#b8c1ca'); ctx.set_line_width(3); ctx.stroke()
    # rayons
    for row, yy in enumerate((380, 620, 860)):
        rrect(ctx, 40, yy, W - 80, 22, 8); shape(ctx, '#9aa5b1', lw=5)
        for k in range(11):
            cols = ['#d8343f', '#3d6fb6', '#f5c542', '#4fa34a', '#f07aa8']
            c = cols[(k + row * 2) % 5]
            h = 90 + (k * 37 + row * 13) % 50
            rrect(ctx, 70 + k * 88, yy - h, 66, h, 8); shape(ctx, c, lw=4)


def caisse(ctx, t):
    rrect(ctx, 520, 860, 600, 340, 16); shape(ctx, '#3d4a5c')
    rrect(ctx, 500, 840, 640, 50, 14); shape(ctx, '#5e6e84')
    # tapis
    rrect(ctx, 520, 845, 330, 40, 12); fill(ctx, '#222222'); ctx.fill()
    # écran caisse
    rrect(ctx, 880, 640, 170, 120, 12); shape(ctx, '#20262f')
    text(ctx, '12,40 €', 965, 715, 36, '#6fe38b', font='Inter Display Black')
    ctx.move_to(965, 760); ctx.line_to(965, 845); fill(ctx, OUT); ctx.set_line_width(10); ctx.stroke()
    text(ctx, 'CAISSE 3', 820, 330, 44, '#ffffff', stroke=OUT, sw=8, font='Inter Display Black')


# ===== S0 : les courses, toujours dans le même ordre =====
def s0(ctx, t, d):
    aisle(ctx, t)
    x = -100 + ease(prog(t, 0, d * 0.9)) * 760
    n = 0
    for k, tt in enumerate((2.3, 3.0, 3.7)):
        if t > tt:
            n = k + 1
    caddie(ctx, x + 230, FLOOR_Y + 20, s=1.0, items=n)
    christine(ctx, x, FLOOR_Y + 20, s=0.95, t=t, walk=t * 1.6, arms='hold', mood='happy', look=(1, 0))
    for k, (lab, tt) in enumerate((('1. LAIT', 2.3), ('2. PÂTES', 3.0), ('3. YAOURTS', 3.7))):
        stamp_label(ctx, 300 + k * 240, 520 - k * 30, lab, prog(t, tt, 0.3), col='#ffe066', fg=OUT, size=44, rot=-0.08 + k * 0.06)


# ===== S1 : la carte de fidélité ? =====
def s1(ctx, t, d):
    aisle(ctx, t)
    caissiere(ctx, 860, 860, s=0.85, t=t, talk=(0.3 < t < 3.8), look=(-1, 0))
    caisse(ctx, t)
    caddie(ctx, 470, FLOOR_Y + 20, s=0.8, items=3)
    christine(ctx, 230, FLOOR_Y + 30, s=1.0, t=t, look=(1, -0.3), mood='normal')
    bubble(ctx, 600, 400, "Vous avez la carte de fidélité ?", size=54, tail=(0.4, 1), pop=prog(t, 0.3, 0.3), maxw=700)
    # carte qui tourne
    p = prog(t, 2.0, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(540, 660); ctx.scale(math.cos(t * 3), 1)
        rrect(ctx, -110, -70, 220, 140, 18); shape(ctx, '#f5c542')
        text(ctx, 'FIDÉLITÉ', 0, 12, 34, OUT, font='Inter Display Black')
        ctx.restore()


# ===== S2 : non -> blackout, jeu télé =====
def s2(ctx, t, d):
    aisle(ctx, t, lights=1.0 - ease(prog(t, 1.0, 0.2)))
    caissiere(ctx, 860, 860, s=0.85, t=t, mood='shock' if t > 1.0 else 'normal', look=(-1, 0))
    caisse(ctx, t)
    caddie(ctx, 470, FLOOR_Y + 20, s=0.8, items=3)
    christine(ctx, 230, FLOOR_Y + 30, s=1.0, t=t, talk=(t < 0.9), mood='shock' if t > 1.2 else 'normal', look=(1, -0.5))
    a = 0.82 * ease(prog(t, 1.0, 0.2))
    dark(ctx, a)
    if t > 1.6:
        # projecteurs colorés qui balaient
        for k, c in enumerate(((1, .3, .5), (.3, .7, 1), (1, .9, .3))):
            ang = math.sin(t * 2 + k * 2) * 0.5
            ctx.save(); ctx.translate(200 + k * 340, -200); ctx.rotate(ang)
            ctx.move_to(0, 0); ctx.line_to(-170, 1500); ctx.line_to(170, 1500); ctx.close_path()
            ctx.set_source_rgba(c[0], c[1], c[2], 0.28); ctx.fill(); ctx.restore()
        notes(ctx, t, 540, 700, n=7)
    if t < 1.0:
        bubble(ctx, 330, 420, "Non.", size=70, tail=(-0.2, 1), pop=prog(t, 0.1, 0.25))
    else:
        stamp_label(ctx, W / 2, 380, '♪ TA-DAM ♪', prog(t, 2.0, 0.3), col='#f07aa8', size=72)


# ===== S3 : présentateur sort des surgelés =====
def s3(ctx, t, d):
    sky(ctx, '#1d1440', '#5b2a7a')
    rays(ctx, W / 2, 600, t, col='#ffe066', a=0.18)
    floor(ctx, FLOOR_Y, '#2b2350', '#3d3270')
    # bac surgelés
    rrect(ctx, 560, 760, 480, 420, 20); shape(ctx, '#bfe6f5')
    rrect(ctx, 580, 780, 440, 120, 14); fill(ctx, '#e8f7ff'); ctx.fill()
    text(ctx, 'SURGELÉS', 800, 1080, 54, '#3d6fb6', font='Inter Display Black')
    # brume froide
    for i in range(8):
        ph = (t * 0.5 + i / 8) % 1
        ctx.arc(600 + i * 60, 780 - ph * 120, 40 + ph * 30, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.35 * (1 - ph)); ctx.fill()
    rise = ease_out_back(prog(t, 0.2, 0.8))
    py = 1300 - rise * 420
    ctx.save()
    ctx.rectangle(0, -400, W, 1200); ctx.clip()
    person(ctx, 800, py, s=0.95, t=t, coat='#d8343f', hair='#f5c542', style='short', tie='#222244', mustache='#f5c542',
           talk=(1.0 < t < 5.0), arms='wave', mood='happy', look=(-1, 0), seed=6)
    ctx.restore()
    rrect(ctx, 560, 800, 480, 380, 20); shape(ctx, '#bfe6f5')
    text(ctx, 'SURGELÉS', 800, 1080, 54, '#3d6fb6', font='Inter Display Black')
    # micro
    if rise > 0.3:
        ctx.save(); ctx.translate(690, py - 230); ctx.rotate(-0.4)
        rrect(ctx, -10, 0, 20, 90, 8); shape(ctx, '#333333'); ctx.arc(0, -10, 22, 0, 2 * math.pi); shape(ctx, '#888888')
        ctx.restore()
    christine(ctx, 230, FLOOR_Y + 30, s=0.95, t=t, mood='shock', look=(1, -0.6))
    stamp_label(ctx, W / 2, 190, '100 000 000e', prog(t, 2.0, 0.35), col='#ffe066', fg=OUT, size=96, rot=-0.05)
    stamp_label(ctx, W / 2, 320, 'CLIENTE SANS CARTE', prog(t, 2.6, 0.35), col='#d8343f', size=58, rot=0.04)
    confetti(ctx, t, start=2.0)


# ===== S4 : elle gagne le supermarché =====
def s4(ctx, t, d):
    sky(ctx, '#8fd3ff', '#ffe7b8')
    sun(ctx, 880, 260, 80)
    floor(ctx, FLOOR_Y, '#7d7f8c', '#5f616c')
    for k in range(6):
        ctx.rectangle(60 + k * 170, FLOOR_Y + 60, 12, 100); fill(ctx, '#ffffff'); ctx.fill()
    # bâtiment
    rrect(ctx, 100, 480, 880, 560, 14); shape(ctx, '#f3f0ea')
    rrect(ctx, 80, 440, 920, 130, 14); shape(ctx, '#3d6fb6')
    text(ctx, 'SUPER CHRISTINE', 540, 530, 72, '#ffe066', font='Inter Display Black')
    rrect(ctx, 400, 780, 280, 260, 10); shape(ctx, '#bfe6f5')
    for k in range(2):
        rrect(ctx, 160 + k * 580, 640, 180, 140, 10); shape(ctx, '#bfe6f5')
    # gros nœud cadeau
    p = ease_out_back(prog(t, 0.3, 0.6))
    ctx.save(); ctx.translate(540, 460); ctx.scale(p, p)
    ctx.rectangle(-460, -14, 920, 28); fill(ctx, '#d8343f'); ctx.fill()
    for sx in (-1, 1):
        ellipse(ctx, sx * 70, -30, 80, 45); shape(ctx, '#d8343f')
    ctx.arc(0, -20, 30, 0, 2 * math.pi); shape(ctx, '#b02530')
    ctx.restore()
    # caddies qui défilent
    for k in range(4):
        cx = (t * 120 + k * 300) % (W + 400) - 200
        caddie(ctx, cx, FLOOR_Y + 120, s=0.45)
    christine(ctx, 540, FLOOR_Y + 40, s=0.9, t=t, arms='up', mood='happy', look=(0, -0.5))
    # clé géante
    q = ease_out_back(prog(t, 1.2, 0.4))
    if q > 0:
        ctx.save(); ctx.translate(780, 830); ctx.rotate(-0.5 + math.sin(t * 3) * 0.1); ctx.scale(q, q)
        ctx.arc(0, -80, 60, 0, 2 * math.pi); shape(ctx, '#f5c542'); ctx.arc(0, -80, 24, 0, 2 * math.pi); shape(ctx, '#bfe6f5', lw=5)
        rrect(ctx, -14, -24, 28, 200, 10); shape(ctx, '#f5c542')
        rrect(ctx, 10, 120, 50, 22, 6); shape(ctx, '#f5c542'); rrect(ctx, 10, 160, 40, 22, 6); shape(ctx, '#f5c542')
        ctx.restore()
    stamp_label(ctx, 270, 330, '+ LE PARKING', prog(t, 3.0, 0.3), col='#ffe066', fg=OUT, size=46, rot=-0.12)
    confetti(ctx, t, n=40, seed=3)


# ===== S5 : à sa propre caisse =====
def s5(ctx, t, d):
    aisle(ctx, t)
    # Christine caissière derrière la caisse
    christine(ctx, 860, 860, s=0.85, t=t, coat='#2f8f6b', mood='shock' if t > 2.5 else 'normal', look=(-1, 0.2))
    caisse(ctx, t)
    # brique de lait qui passe au scanner
    lx = 560 + ease(prog(t, 0.5, 1.5)) * 220
    rrect(ctx, lx - 30, 740, 60, 100, 10); shape(ctx, '#ffffff'); text(ctx, 'LAIT', lx, 800, 20, '#3d6fb6', font='Inter Display Black')
    if 1.8 < t < 2.4:
        ctx.move_to(800, 760); ctx.line_to(860, 840); fill(ctx, '#ff3b3b', 0.8); ctx.set_line_width(8); ctx.stroke()
        text(ctx, 'BIP', 760, 720, 48, '#ff3b3b', font='Inter Display Black')
    # Christine cliente (la même !)
    christine(ctx, 240, FLOOR_Y + 30, s=1.0, t=t, look=(1, 0), mood='shock' if t > 2.5 else 'normal')
    bubble(ctx, 560, 360, "La carte… je l'ai ?", size=60, tail=(0.4, 1), pop=prog(t, 2.6, 0.3))
    if t > 3.0:
        p = prog(t, 3.0, 1.2)
        for sx in (240, 860):
            ctx.save(); ctx.translate(sx + 80, (FLOOR_Y - 420 if sx == 240 else 440) + p * 50)
            ctx.move_to(0, -30); ctx.curve_to(18, 0, 18, 18, 0, 22); ctx.curve_to(-18, 18, -18, 0, 0, -30)
            shape(ctx, '#8fd3ff', lw=4); ctx.restore()
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
