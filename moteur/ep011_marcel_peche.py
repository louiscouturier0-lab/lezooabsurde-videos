"""Épisode 11 : Marcel et les poissons en costume."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from episode_common import episode, build_scenes, end_card
from persos_ep08_11 import *

EP_ID = 'ep011-marcel-peche'
LINES, VDUR, HOOK = episode(EP_ID)
WATER_Y = 900
BANK_X = 430


def marcel(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('coat', '#4f7a3a'); kw.setdefault('hair', '#8a8a8a'); kw.setdefault('style', 'short')
    person(ctx, x, y, s, t, mustache='#8a8a8a', seed=8, cap='#3b5a2a', legs='#5b4a3a', **kw)


def pond(ctx, t, dawn=1.0, agency=0.0):
    sky(ctx, '#f5b58a' if dawn else '#8fd3ff', '#fde8c8')
    ctx.arc(820, 620, 110, 0, 2 * math.pi); fill(ctx, '#ffd25e', 0.85); ctx.fill()
    # collines
    ctx.arc(250, 980, 420, math.pi, 2 * math.pi); fill(ctx, '#9cc08a'); ctx.fill()
    ctx.arc(850, 1000, 380, math.pi, 2 * math.pi); fill(ctx, '#8ab576'); ctx.fill()
    # eau
    ctx.rectangle(0, WATER_Y - 40, W, H); fill(ctx, '#4f8fb8'); ctx.fill()
    for i in range(8):
        yy = WATER_Y + 20 + i * 50
        xx = (i * 173 + t * 30) % W
        ctx.move_to(xx, yy); ctx.line_to(xx + 90, yy); fill(ctx, '#ffffff', 0.35); ctx.set_line_width(5); ctx.stroke()
    # brume
    for i in range(5):
        ellipse(ctx, (i * 260 + t * 15) % (W + 300) - 150, WATER_Y - 40, 220, 30); fill(ctx, '#ffffff', 0.25 * dawn); ctx.fill()
    # berge gauche
    ctx.move_to(0, WATER_Y - 60); ctx.curve_to(200, WATER_Y - 70, BANK_X, WATER_Y - 20, BANK_X + 40, H)
    ctx.line_to(0, H); ctx.close_path(); shape(ctx, '#7aa85a')
    for i in range(6):  # roseaux
        rx = BANK_X - 20 + i * 18
        ctx.move_to(rx, WATER_Y + 20); ctx.line_to(rx + math.sin(t + i) * 6, WATER_Y - 110 - (i % 3) * 30)
        fill(ctx, '#3d6b2e'); ctx.set_line_width(6); ctx.stroke()
        ellipse(ctx, rx + math.sin(t + i) * 6, WATER_Y - 120 - (i % 3) * 30, 8, 24); fill(ctx, '#7a4b2e'); ctx.fill()


def stool_and_marcel(ctx, t, x=270, y=1180, **kw):
    rrect(ctx, x - 70, y - 160, 140, 26, 8); shape(ctx, '#a0632d')
    for sx in (-1, 1):
        ctx.move_to(x + sx * 50, y - 140); ctx.line_to(x - sx * 50, y); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    marcel(ctx, x, y - 60, s=0.9, t=t, **kw)


def rod(ctx, hx, hy, tx, ty, lx, ly, bob=True):
    ctx.move_to(hx, hy); ctx.line_to(tx, ty); fill(ctx, '#5b3a26'); ctx.set_line_width(10); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke()
    ctx.move_to(tx, ty); ctx.curve_to(tx + 40, ty + 80, lx, ly - 150, lx, ly)
    fill(ctx, '#ffffff', 0.8); ctx.set_line_width(3); ctx.stroke()
    if bob:
        ctx.arc(lx, ly, 18, math.pi, 2 * math.pi); fill(ctx, '#d8343f'); ctx.fill()
        ctx.arc(lx, ly, 18, 0, math.pi); fill(ctx, '#ffffff'); ctx.fill()
        ctx.arc(lx, ly, 18, 0, 2 * math.pi); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()


# ===== S0 : à l'aube, seul =====
def s0(ctx, t, d):
    pond(ctx, t)
    stool_and_marcel(ctx, t, look=(1, 0.3), mood='happy')
    bx = 760; by = WATER_Y + 60 + math.sin(t * 2) * 6
    rod(ctx, 300, 900, 560, 560, bx, by)
    rrect(ctx, 60, 1060, 100, 110, 12); shape(ctx, '#9aa0ad')
    stamp_label(ctx, 820, 380, 'CHUT.', prog(t, 3.5, 0.3), col='#ffffff', fg=OUT, size=56, rot=0.08)


# ===== S1 : deux heures, rien =====
def s1(ctx, t, d):
    pond(ctx, t)
    stool_and_marcel(ctx, t, look=(1, 0.3), mood='happy')
    bx = 760; by = WATER_Y + 60 + math.sin(t * 1.5) * 4
    rod(ctx, 300, 900, 560, 560, bx, by)
    # libellule
    lx = 700 + math.sin(t * 1.3) * 200; ly = 620 + math.sin(t * 2.7) * 60
    ctx.save(); ctx.translate(lx, ly)
    ellipse(ctx, 0, 0, 40, 8); shape(ctx, '#3d6fb6', lw=3)
    for sx in (-1, 1):
        ellipse(ctx, -5, sx * 18, 18, 10 + 4 * math.sin(t * 40)); fill(ctx, '#ffffff', 0.7); ctx.fill()
    ctx.restore()
    stamp_label(ctx, 760, 420, '2 HEURES PLUS TARD', prog(t, 1.6, 0.3), col='#ffe066', fg=OUT, size=46, rot=-0.06)
    if t > 3.5:
        stamp_label(ctx, 300, 600, '♥ PARFAIT', prog(t, 3.5, 0.3), col='#f07aa8', size=44, rot=0.08)


# ===== S2 : ça mord ! poisson en costume =====
def s2(ctx, t, d):
    pull = t > 1.2
    shake = math.sin(t * 30) * 6 if 1.2 < t < 3.0 else 0
    ctx.save(); ctx.translate(shake, 0)
    pond(ctx, t)
    stool_and_marcel(ctx, t, look=(1, -0.5), mood='shock' if pull else 'normal', arms='pull' if pull else 'down')
    ctx.restore()
    fp = ease_out_back(prog(t, 2.9, 0.9))
    if t < 2.9:
        by = WATER_Y + 60 + (math.sin(t * 25) * 20 if t > 0.6 else 0) + (30 if t > 1.2 else 0)
        rod(ctx, 300, 900, 560, 540 + (60 if pull else 0), 760, by)
        if t > 0.6:
            for k in range(3):
                r = 30 + ((t * 80 + k * 30) % 90)
                ellipse(ctx, 760, WATER_Y + 70, r * 1.6, r * 0.4); fill(ctx, '#ffffff', max(0, 1 - r / 120)); ctx.set_line_width(4); ctx.stroke()
    else:
        fx = 760 - fp * 100; fy = WATER_Y + 60 - fp * 420
        rod(ctx, 300, 900, 560, 600, fx + 90, fy - 30, bob=False)
        # gouttes
        for i in range(8):
            a = i * 0.8
            ctx.arc(fx + math.cos(a) * (60 + fp * 150), fy + math.sin(a) * (40 + fp * 120), 10, 0, 2 * math.pi)
            fill(ctx, '#bfe6f5', 1 - prog(t, 3.2, 1.0)); ctx.fill()
        poisson(ctx, fx, fy, s=0.9, t=t, look=(-1, 0), face=-1)
        stamp_label(ctx, 720, 330, 'COSTUME-CRAVATE', prog(t, 3.6, 0.3), col='#2f3b5c', size=46, rot=0.05)
    text(ctx, '!!', 380, 500, 120, '#d8343f', stroke=OUT, sw=6, font='Inter Display Black') if 1.2 < t < 2.9 else None


# ===== S3 : conseiller bancaire =====
def s3(ctx, t, d):
    pond(ctx, t, dawn=0)
    stool_and_marcel(ctx, t, look=(1, -0.2), mood='shock')
    poisson(ctx, 720, 760 + math.sin(t * 2) * 10, s=1.0, t=t, look=(-1, 0), face=-1, talk=(0.3 < t < 4.5),
            prop='briefcase', hat='bowler')
    bubble(ctx, 640, 380, "Parlons de votre épargne.", size=58, tail=(0.3, 1), pop=prog(t, 0.4, 0.3))
    # petit graphique
    p = prog(t, 2.2, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(820, 1030); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -130, -90, 260, 180, 14); shape(ctx, '#ffffff')
        for i, h in enumerate((40, 70, 55, 110)):
            ctx.rectangle(-95 + i * 50, 70 - h, 36, h); fill(ctx, '#4fa34a'); ctx.fill()
        ctx.restore()


# ===== S4 : notaire, assureur =====
def s4(ctx, t, d):
    pond(ctx, t, dawn=0)
    stool_and_marcel(ctx, t, look=(1, -0.2), mood='angry', arms='pull' if (t % 2.4) < 0.8 else 'down')
    poisson(ctx, 700, 470, s=0.6, t=t, face=-1, prop='briefcase', hat='bowler')
    p1 = ease_out_back(prog(t, 1.2, 0.6))
    if p1 > 0:
        poisson(ctx, 900, WATER_Y + 80 - p1 * 300, s=0.6, t=t, face=-1, suit='#4a2f5c', tie='#f5c542', body='#e8a05a', prop='stamp')
        stamp_label(ctx, 900, 560, 'NOTAIRE', prog(t, 1.6, 0.3), col='#4a2f5c', size=38, rot=-0.08)
    p2 = ease_out_back(prog(t, 3.0, 0.6))
    if p2 > 0:
        poisson(ctx, 640, WATER_Y + 200 - p2 * 260, s=0.6, t=t + 1, face=-1, suit='#2f5c4a', tie='#3d6fb6', body='#c4d86a', prop='umbrella')
        stamp_label(ctx, 640, 990, 'ASSUREUR', prog(t, 3.4, 0.3), col='#2f5c4a', size=38, rot=0.06)
    stamp_label(ctx, 700, 370, 'BANQUIER', 1.0, col='#2f3b5c', size=38, rot=0.05)


# ===== S5 : l'étang est devenu une agence =====
def s5(ctx, t, d):
    sky(ctx, '#8fd3ff', '#dff3ff')
    ctx.rectangle(0, WATER_Y - 40, W, H); fill(ctx, '#4f8fb8'); ctx.fill()
    # agence flottante
    rrect(ctx, 420, 470, 600, 470, 12); shape(ctx, '#f3f0ea')
    rrect(ctx, 400, 420, 640, 110, 12); shape(ctx, '#2f3b5c')
    text(ctx, "AGENCE DE L'ÉTANG", 720, 495, 52, '#ffe066', font='Inter Display Black')
    for k in range(3):
        rrect(ctx, 460 + k * 190, 580, 150, 130, 10); shape(ctx, '#bfe6f5', lw=5)
    poisson(ctx, 540, 660, s=0.35, t=t, face=-1, hat='bowler')
    poisson(ctx, 730, 660, s=0.35, t=t + 1, face=-1, suit='#4a2f5c', body='#e8a05a')
    poisson(ctx, 920, 660, s=0.35, t=t + 2, face=-1, suit='#2f5c4a', body='#c4d86a')
    rrect(ctx, 650, 780, 140, 160, 8); shape(ctx, '#7a4b2e')
    # berge
    ctx.move_to(0, WATER_Y - 60); ctx.curve_to(200, WATER_Y - 70, BANK_X, WATER_Y - 20, BANK_X + 40, H)
    ctx.line_to(0, H); ctx.close_path(); shape(ctx, '#7aa85a')
    stool_and_marcel(ctx, t, look=(1, -0.3), mood='sad', arms='hold')
    # contrat signé
    p = ease_out_back(prog(t, 1.4, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(470, 1010); ctx.rotate(-0.12); ctx.scale(p * 0.75, p * 0.75)
        rrect(ctx, -110, -140, 220, 280, 10); shape(ctx, '#ffffff')
        text(ctx, 'CRÉDIT', 0, -80, 44, '#d8343f', font='Inter Display Black')
        for k in range(5):
            ctx.rectangle(-80, -40 + k * 28, 160, 6); fill(ctx, '#bbbbbb'); ctx.fill()
        ctx.move_to(-60, 110); ctx.curve_to(-30, 80, 0, 130, 60, 95); fill(ctx, '#3d6fb6'); ctx.set_line_width(5); ctx.stroke()
        ctx.restore()
    # seau vide + mouche
    rrect(ctx, 50, 1060, 110, 120, 12); shape(ctx, '#9aa0ad')
    ellipse(ctx, 105, 1062, 55, 14); fill(ctx, '#55576a'); ctx.fill()
    mx = 105 + math.sin(t * 5) * 50; my = 980 + math.cos(t * 7) * 30
    ctx.arc(mx, my, 8, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    stamp_label(ctx, 200, 1000, 'VIDE', prog(t, 3.5, 0.3), col='#d8343f', size=40, rot=-0.1)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
