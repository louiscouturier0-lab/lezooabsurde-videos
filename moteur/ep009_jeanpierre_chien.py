"""Épisode 9 : Jean-Pierre et Caramel, le chien qui promène son maître."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from episode_common import episode, build_scenes, end_card
from persos_ep08_11 import *

EP_ID = 'ep009-jeanpierre-chien'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def jp(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('coat', '#7a5a3a'); kw.setdefault('hair', '#d9d9d9'); kw.setdefault('style', 'bald')
    person(ctx, x, y, s, t, mustache='#d9d9d9', seed=2, legs='#3b3f52', **kw)


def park(ctx, t, dusk=0.0):
    sky(ctx, '#f6a46b' if dusk else '#ffb98a', '#ffe0b0')
    ctx.arc(820, 300, 90, 0, 2 * math.pi); fill(ctx, '#ffd25e', 0.9); ctx.fill()
    for k, (x, r) in enumerate(((120, 230), (480, 200), (900, 260))):
        ctx.arc(x, 820, r, 0, 2 * math.pi); fill(ctx, '#7fb069', 0.7); ctx.fill()
    floor(ctx, FLOOR_Y - 120, '#8cc06b', '#76a85a')
    # allée
    ctx.move_to(0, FLOOR_Y - 40); ctx.line_to(W, FLOOR_Y - 60); ctx.line_to(W, FLOOR_Y + 120); ctx.line_to(0, FLOOR_Y + 140); ctx.close_path()
    fill(ctx, '#e6cf9a'); ctx.fill()
    # lampadaire
    rrect(ctx, 60, 520, 22, 560, 8); shape(ctx, '#3b3f52')
    ctx.arc(71, 510, 40, math.pi, 2 * math.pi); ctx.close_path(); shape(ctx, '#3b3f52')
    ctx.arc(71, 520, 22, 0, 2 * math.pi); fill(ctx, '#fff3b0'); ctx.fill()


def bench(ctx, x, y):
    rrect(ctx, x, y - 120, 300, 26, 8); shape(ctx, '#a0632d')
    rrect(ctx, x, y - 200, 300, 26, 8); shape(ctx, '#a0632d')
    for dx in (20, 260):
        rrect(ctx, dx + x, y - 110, 20, 110, 6); shape(ctx, '#3b3f52')


def tree(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -45, -420, 90, 420, 30); shape(ctx, '#8a5a3c')
    for dx, dy, r in ((-120, -480, 140), (100, -500, 150), (0, -620, 170), (-30, -430, 120)):
        ctx.arc(dx, dy, r, 0, 2 * math.pi); shape(ctx, '#4f9a4a')
    ctx.restore()


def leash(ctx, x1, y1, x2, y2, sag=60):
    ctx.move_to(x1, y1); ctx.curve_to(x1 + (x2 - x1) * 0.3, y1 + sag, x1 + (x2 - x1) * 0.7, y2 + sag, x2, y2)
    fill(ctx, '#d8343f'); ctx.set_line_width(7); ctx.stroke()


# ===== S0 : la promenade =====
def s0(ctx, t, d):
    park(ctx, t)
    bench(ctx, 640, FLOOR_Y + 40)
    x = 120 + ease(prog(t, 0, d)) * 380
    chien(ctx, x + 150, FLOOR_Y + 70, s=0.9, t=t, look=(1, 0))
    jp(ctx, x, FLOOR_Y + 80, s=0.95, t=t, walk=t * 1.4, arms='hold', mood='happy', look=(1, 0.3))
    leash(ctx, x + 70 * 0.95, FLOOR_Y + 80 - 300 * 0.95 + 80, x + 150 + 190 * 0.9, FLOOR_Y + 70 - 120)
    stamp_label(ctx, 820, 600, 'CHAQUE SOIR', prog(t, 2.5, 0.3), col='#ffe066', fg=OUT, size=44, rot=0.08)


# ===== S1 : Caramel fixe un arbre =====
def s1(ctx, t, d):
    z = 1 + 0.35 * ease(prog(t, 1.0, d - 1))
    ctx.save(); ctx.translate(560, 1000); ctx.scale(z, z); ctx.translate(-560, -1000)
    park(ctx, t)
    tree(ctx, 860, FLOOR_Y + 40, s=0.9)
    chien(ctx, 500, FLOOR_Y + 70, s=0.9, t=t, look=(1, -0.3), tail=False)
    jp(ctx, 220, FLOOR_Y + 80, s=0.95, t=t, look=(1, 0), mood='normal')
    leash(ctx, 290, FLOOR_Y - 140, 500 + 170, FLOOR_Y - 50)
    ctx.restore()
    # « ... » et horloge accélérée
    dots = int(t * 2) % 4
    text(ctx, '.' * dots, 640, 560, 120, OUT, font='Inter Display Black')
    cx, cy = 880, 420
    p = prog(t, 2.5, 0.3)
    if p > 0:
        ctx.save(); ctx.translate(cx, cy); k = ease_out_back(p); ctx.scale(k, k)
        ctx.arc(0, 0, 80, 0, 2 * math.pi); shape(ctx, '#ffffff')
        fill(ctx, OUT); ctx.set_line_width(8); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        a = t * 6
        ctx.move_to(0, 0); ctx.line_to(math.sin(a) * 60, -math.cos(a) * 60); ctx.stroke()
        ctx.move_to(0, 0); ctx.line_to(math.sin(a / 12) * 40, -math.cos(a / 12) * 40); ctx.stroke()
        ctx.restore()


# ===== S2 : Caramel se lève et parle =====
def s2(ctx, t, d):
    park(ctx, t, dusk=1)
    tree(ctx, 900, FLOOR_Y + 40, s=0.8)
    st = prog(t, 0.4, 1.4)
    chien(ctx, 560, FLOOR_Y + 70, s=1.0, t=t, stand=st, look=(-1, 0), talk=(t > 3.2), face=-1)
    jp(ctx, 200, FLOOR_Y + 80, s=0.95, t=t, look=(1, -0.3), mood='shock' if t > 1.2 else 'normal')
    if 2.2 < t < 3.1:
        text(ctx, 'kof kof', 640, 640, 52, OUT, font='Inter Display Black')
    bubble(ctx, 580, 420, "Jean-Pierre, il faut qu'on parle.", size=56, tail=(0.1, 1), pop=prog(t, 3.3, 0.3), maxw=700)


# ===== S3 : qui promène qui =====
def s3(ctx, t, d):
    sky(ctx, '#3b2d5c', '#c8574a')
    floor(ctx, FLOOR_Y, '#5b4a6b', '#46385a')
    # tableau
    rrect(ctx, 330, 330, 680, 520, 20); shape(ctx, '#2f4f3a')
    rrect(ctx, 330, 330, 680, 520, 20); fill(ctx, '#a0632d'); ctx.set_line_width(16); ctx.stroke()
    text(ctx, 'QUI PROMÈNE QUI ?', 670, 410, 52, '#ffffff', font='Inter Display Black')
    # bonhomme -> chien et inverse
    p = ease(prog(t, 1.0, 0.8))
    ctx.save(); ctx.translate(520, 600)
    ctx.arc(0, -60, 30, 0, 2 * math.pi); fill(ctx, '#ffffff'); ctx.set_line_width(6); ctx.stroke()
    ctx.move_to(0, -30); ctx.line_to(0, 50); ctx.move_to(0, 50); ctx.line_to(-30, 110); ctx.move_to(0, 50); ctx.line_to(30, 110)
    ctx.move_to(-40, 10); ctx.line_to(40, 10); ctx.stroke()
    ctx.restore()
    ctx.save(); ctx.translate(820, 640)
    ellipse(ctx, 0, 0, 70, 35); fill(ctx, '#ffffff'); ctx.set_line_width(6); ctx.stroke()
    ctx.arc(80, -40, 28, 0, 2 * math.pi); ctx.stroke()
    ctx.restore()
    if p > 0:
        fill(ctx, '#ffe066'); ctx.set_line_width(10); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        ctx.move_to(740, 720); ctx.curve_to(700, 800 + 0, 620, 800, 560 + (1 - p) * 180, 730); ctx.stroke()
        ctx.move_to(560, 730); ctx.line_to(590, 700); ctx.move_to(560, 730); ctx.line_to(600, 750); ctx.stroke()
    stamp_label(ctx, 670, 810, 'DEPUIS 12 ANS', prog(t, 2.4, 0.3), col='#d8343f', size=46, rot=-0.04)
    chien(ctx, 260, FLOOR_Y + 60, s=1.0, t=t, stand=1, talk=(t < 4.5), look=(1, -0.3))
    # baguette de prof
    ctx.save(); ctx.translate(320, FLOOR_Y - 330); ctx.rotate(-0.9 + math.sin(t * 3) * 0.15)
    rrect(ctx, 0, -6, 220, 12, 6); shape(ctx, '#a0632d', lw=4); ctx.restore()
    jp(ctx, 900, FLOOR_Y + 80, s=0.8, t=t, mood='shock', look=(-1, 0))
    stamp_label(ctx, 660, 950, 'POUR SA SANTÉ', prog(t, 3.8, 0.3), col='#4fa34a', size=40, rot=0.06)


# ===== S4 : le carnet de pas =====
def s4(ctx, t, d):
    park(ctx, t, dusk=1)
    chien(ctx, 260, FLOOR_Y + 70, s=1.0, t=t, stand=1, glasses=True, look=(1, -0.5), talk=(t > 3.0))
    # carnet géant
    p = ease_out_back(prog(t, 0.3, 0.5))
    ctx.save(); ctx.translate(680, 640); ctx.rotate(0.04); ctx.scale(p, p)
    rrect(ctx, -300, -260, 600, 520, 20); shape(ctx, '#fff8e6')
    for k in range(9):
        ctx.move_to(-280, -180 + k * 50); ctx.line_to(280, -180 + k * 50); fill(ctx, '#bcd3ee'); ctx.set_line_width(3); ctx.stroke()
    text(ctx, 'PAS DE JEAN-PIERRE', 0, -200, 40, OUT, font='Inter Display Black')
    # courbe en zig-zag
    q = prog(t, 0.9, 2.0)
    fill(ctx, '#d8343f'); ctx.set_line_width(8); ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    pts = [(-240 + i * 40, 60 + ((i * 53) % 7 - 3) * 40 + (-90 if i % 4 == 0 else 0)) for i in range(13)]
    n = max(2, int(q * len(pts)))
    ctx.move_to(*pts[0])
    for pt in pts[1:n]:
        ctx.line_to(*pt)
    ctx.stroke()
    ctx.restore()
    stamp_label(ctx, 640, 960, 'RÉGULARITÉ : 3/10', prog(t, 3.0, 0.3), col='#d8343f', size=46, rot=-0.06)
    jp(ctx, 960, FLOOR_Y + 90, s=0.6, t=t, mood='sad', look=(-1, -0.5))


# ===== S5 : Jean-Pierre en laisse, croquette =====
def s5(ctx, t, d):
    park(ctx, t, dusk=1)
    bench(ctx, 700, FLOOR_Y + 40)
    x = 120 + ease(prog(t, 0, 3.0)) * 160
    walking = t < 3.0
    jp(ctx, x + 330, FLOOR_Y + 80, s=0.95, t=t, walk=t * 1.4 if walking else 0, collar=True,
       mood='happy', look=(-1, 0), face=-1, arms='down')
    chien(ctx, x, FLOOR_Y + 70, s=1.0, t=t, stand=1, look=(1, -0.3), talk=(3.2 < t < 4.6))
    leash(ctx, x + 90, FLOOR_Y - 230, x + 330, FLOOR_Y - 220, sag=50)
    # croquette
    p = prog(t, 3.6, 0.8)
    if p > 0:
        cx = x + 120 + p * 180; cy = FLOOR_Y - 300 - math.sin(p * math.pi) * 160
        ctx.save(); ctx.translate(cx, cy); ctx.rotate(t * 5)
        ctx.move_to(0, -24); ctx.line_to(22, 12); ctx.line_to(-22, 12); ctx.close_path(); shape(ctx, '#8a5a3c', lw=4)
        ctx.restore()
    if t > 4.4:
        bubble(ctx, 640, 430, "Bon garçon.", size=60, tail=(-0.4, 1), pop=prog(t, 4.4, 0.3))
        for i in range(3):
            sparkle(ctx, x + 420 + i * 50, FLOOR_Y - 560 - i * 30, 16 + 6 * math.sin(t * 6 + i), '#ffe066')
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
