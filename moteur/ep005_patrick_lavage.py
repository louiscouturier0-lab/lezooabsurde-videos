"""Épisode 5 : Patrick et la station de lavage."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_ep05_07 import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep005-patrick-lavage'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def patrick(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('top', '#f08a24'); kw.setdefault('pants', '#3b4a6b')
    personne(ctx, x, y, s, t, hair='bald', hair_col='#6b4a2e', mustache=True, skin='#f1c09a', seed=1, **kw)


def station_bg(ctx, t):
    sky(ctx, '#8fd3ff', '#e9f6ff')
    sun(ctx, 900, 300, 80)
    cloud(ctx, 180 + t * 12, 330, 0.9)
    floor(ctx, FLOOR_Y, '#9aa0a8', '#7d838c')
    for xx in range(-100, W + 100, 200):
        rrect(ctx, xx, FLOOR_Y + 70, 110, 18, 8); fill(ctx, '#ffffff', 0.7); ctx.fill()


def tunnel(ctx, x0=430, open_front=True):
    # bâtiment de lavage
    rrect(ctx, x0, 520, 650, 680, 20); shape(ctx, '#e8eef5')
    rrect(ctx, x0 - 10, 450, 670, 110, 18); shape(ctx, '#1f78c8')
    text(ctx, 'LAVAGE AUTO', x0 + 325, 530, 64, '#ffffff', font='Inter Display Black')
    rrect(ctx, x0 + 60, 640, 530, 560, 30); shape(ctx, '#2a3340')
    for k in range(6):
        ctx.rectangle(x0 + 60, 640 + k * 30, 530, 14); fill(ctx, '#3d8fd6' if k % 2 else '#ffffff', 0.85); ctx.fill()


def brush(ctx, x, y, h, t, col='#2f9de0'):
    ctx.save(); ctx.translate(x, y)
    rrect(ctx, -70, -h / 2, 140, h, 60); shape(ctx, col)
    ph = (t * 6) % 1
    for k in range(-4, 5):
        yy = (k + ph) * h / 9
        ctx.move_to(-70, yy); ctx.line_to(70, yy + 20)
        fill(ctx, '#ffffff', 0.5); ctx.set_line_width(8); ctx.stroke()
    ctx.restore()


def foam(ctx, t, n=26, cx=W / 2, cy=760, spread=420, seed=0):
    for i in range(n):
        a = i * 2.39 + seed
        r = (i * 37 % 100) / 100 * spread
        x = cx + math.cos(a) * r + math.sin(t * 2 + i) * 10
        y = cy + math.sin(a) * r * 0.7 - (t * 30 + i * 13) % 80
        ctx.arc(x, y, 22 + (i * 7) % 26, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=4, outline='#9cc8e8')


def token_machine(ctx, x, y, t, slot_glow=0.0):
    rrect(ctx, x - 110, y - 420, 220, 420, 24); shape(ctx, '#f5c542')
    rrect(ctx, x - 80, y - 390, 160, 90, 14); shape(ctx, '#2a3340')
    text(ctx, 'JETON', x, y - 330, 40, '#ffe066', font='Inter Display Black')
    rrect(ctx, x - 50, y - 270, 100, 20, 8); shape(ctx, '#2a3340')
    if slot_glow:
        rrect(ctx, x - 54, y - 274, 108, 28, 10); fill(ctx, '#fff3b0', slot_glow); ctx.fill()
    for k, c in enumerate(('#d8343f', '#3d8fd6', '#4fae5b')):
        ctx.arc(x - 50 + k * 50, y - 190, 20, 0, 2 * math.pi); shape(ctx, c, lw=5)
    text(ctx, '1  2  3', x, y - 135, 32, OUT)


def jeton_fly(ctx, x0, y0, x1, y1, p):
    if 0 < p < 1:
        x = x0 + (x1 - x0) * p; y = y0 + (y1 - y0) * p - math.sin(p * math.pi) * 160
        ctx.save(); ctx.translate(x, y); ctx.scale(math.cos(p * 12), 1)
        ctx.arc(0, 0, 26, 0, 2 * math.pi); shape(ctx, '#f0c23b', lw=5); ctx.restore()


def baignoire(ctx, x, y, s=1.0, t=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for fx in (-180, 180):
        rrect(ctx, fx - 20, -40, 40, 50, 12); shape(ctx, '#c9a227')
    ctx.move_to(-260, -260); ctx.line_to(260, -260); ctx.curve_to(260, -40, 200, -30, 0, -30)
    ctx.curve_to(-200, -30, -260, -40, -260, -260); ctx.close_path(); shape(ctx, '#ffffff')
    rrect(ctx, -280, -280, 560, 40, 20); shape(ctx, '#f4f4f8')
    for i in range(7):
        ctx.arc(-200 + i * 66, -285 - (i % 2) * 20, 32, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=4, outline='#9cc8e8')
    ctx.restore()


# ===== S0 : routine du samedi =====
def s0(ctx, t, d):
    station_bg(ctx, t)
    tunnel(ctx)
    # panneau programme
    rrect(ctx, 60, 520, 330, 300, 24); shape(ctx, '#ffffff')
    text(ctx, 'PROGRAMME', 225, 590, 40, OUT, font='Inter Display Black')
    text(ctx, '3', 225, 720, 130, '#1f78c8', font='Inter Display Black')
    text(ctx, '+ cire', 225, 790, 44, '#d8343f')
    rrect(ctx, 215, 820, 20, 360, 6); shape(ctx, '#7d838c')
    p = ease(prog(t, 0, 3.5))
    voiture(ctx, -260 + p * 560, FLOOR_Y + 20, 0.9, t=t, wheel_spin=p * 12)
    patrick(ctx, 960 - 0 * t, FLOOR_Y + 40, 0.85, t, mood='happy', look=(-1, 0), face=-1)
    pop_label(ctx, 'TOUS LES SAMEDIS', W / 2, 330, 58, prog(t, 3.6, 0.4))


# ===== S1 : les rouleaux =====
def s1(ctx, t, d):
    sky(ctx, '#21303f', '#3b5266')
    floor(ctx, FLOOR_Y, '#4a5866', '#394552')
    voiture(ctx, W / 2, FLOOR_Y + 10, 1.1, t=t)
    for i, bx in enumerate((150, 930)):
        brush(ctx, bx, 780, 760, t + i * 0.3)
    brush_top = 480 + math.sin(t * 2) * 30
    ctx.save(); ctx.translate(W / 2, brush_top); ctx.rotate(math.pi / 2); brush(ctx, 0, 0, 700, t, '#e0412f'); ctx.restore()
    # eau
    for i in range(40):
        x = (i * 97) % W; y = ((t * 900 + i * 131) % 1100) + 100
        ctx.move_to(x, y); ctx.line_to(x - 6, y + 40); fill(ctx, '#9fdcff', 0.7); ctx.set_line_width(6); ctx.stroke()
    foam(ctx, t, n=int(10 + 20 * prog(t, 0.5, 2.5)), cy=900, spread=380)
    labels = [('MOUSSE', 0.4), ('EAU', 1.8), ('BROSSES', 3.0)]
    for i, (s, st) in enumerate(labels):
        pop_label(ctx, s, 260 + i * 280, 300 + (i % 2) * 60, 48, prog(t, st, 0.35), rot=-0.08 + i * 0.08)
    if t > 4.3:
        pop_label(ctx, 'NORMAL ✓', W / 2, 1050, 56, prog(t, 4.3, 0.3), col='#7dff8a')


# ===== S2 : un mouton =====
def s2(ctx, t, d):
    station_bg(ctx, t)
    tunnel(ctx, x0=-200)
    p = ease(prog(t, 0.2, 1.6))
    mouton(ctx, 100 + p * 450, FLOOR_Y + 10, 1.25, t, shine=prog(t, 2.0, 1.0), mirrors=t > 1.0,
           mood='normal', look=(1, 0))
    patrick(ctx, 900, FLOOR_Y + 40, 0.85, t, mood='shock' if t > 1.6 else 'normal', look=(-1, 0), face=-1)
    rays(ctx, 560, 900, t, a=0.12 * prog(t, 2.0, 1.0))
    if t > 3.3:
        bubble(ctx, 680, 360, "Ma voiture ?!", size=60, tail=(0.5, 1), pop=prog(t, 3.3, 0.3))


# ===== S3 : jeton -> baignoire + canard =====
def s3(ctx, t, d):
    station_bg(ctx, t)
    tunnel(ctx, x0=-200)
    token_machine(ctx, 870, FLOOR_Y + 30, t, slot_glow=0.6 * prog(t, 0.9, 0.3) * (1 - prog(t, 1.4, 0.4)))
    patrick(ctx, 640, FLOOR_Y + 40, 0.8, t, arm_up=ease(prog(t, 0.2, 0.5)) * 0.6 * (1 - prog(t, 1.3, 0.3)),
            mood='normal' if t < 2.5 else 'shock', look=(1, -0.5) if t < 2 else (-1, 0))
    jeton_fly(ctx, 700, 760, 870, 880, prog(t, 0.4, 0.7))
    p = ease_out_back(prog(t, 1.8, 0.8))
    if p > 0:
        bx = 80 + p * 160
        baignoire(ctx, bx, FLOOR_Y + 20, 0.8, t)
        q = t > 3.2 and (t % 0.8) < 0.35
        canard(ctx, bx + 10, FLOOR_Y - 220 - (25 if q else 0), 0.9, t, quack=q)
        if q:
            pop_label(ctx, 'POUET !', bx + 120, 620, 60, 1.0, col='#ffffff', bg='#ff8c2a', rot=0.1)


# ===== S4 : le mouton au volant =====
def s4(ctx, t, d):
    station_bg(ctx, t)
    tunnel(ctx, x0=-200)
    p = ease(prog(t, 0.2, 1.4))
    cx = 0 + p * 430
    def ins(c):
        c.save(); c.translate(-20, -118); c.scale(0.45, 0.45)
        mouton(c, 0, 0, 1.0, t, seat=True, look=(1, 0)); c.restore()
    voiture(ctx, cx, FLOOR_Y + 15, 1.45, t=t, wheel_spin=p * 10, shine=1.0, inside=ins)
    # ceinture : bande sur la vitre
    ctx.save(); ctx.translate(cx, FLOOR_Y + 15); ctx.scale(1.45, 1.45)
    ctx.move_to(-5, -265); ctx.line_to(75, -192)
    fill(ctx, '#d8343f'); ctx.set_line_width(12); ctx.stroke()
    ctx.restore()
    patrick(ctx, 920, FLOOR_Y + 40, 0.8, t, mood='shock', look=(-1, 0), face=-1)
    pop_label(ctx, 'CEINTURE ✓', cx + 40, 560, 52, prog(t, 3.4, 0.35), col='#7dff8a')


# ===== S5 : le trajet =====
def s5(ctx, t, d):
    sky(ctx, '#9fd8ff', '#fff2cf')
    sun(ctx, 860, 300, 70)
    # collines
    ctx.move_to(0, 900)
    for x in range(0, W + 60, 60):
        ctx.line_to(x, 880 - 60 * math.sin(x / 180 + t * 0.2))
    ctx.line_to(W, FLOOR_Y); ctx.line_to(0, FLOOR_Y); ctx.close_path(); shape(ctx, '#8fcf6e', lw=0)
    floor(ctx, FLOOR_Y - 60, '#55595f', None)
    for k in range(7):
        xx = (k * 220 - t * 400) % (W + 220) - 110
        rrect(ctx, xx, FLOOR_Y + 40, 120, 18, 6); fill(ctx, '#ffffff'); ctx.fill()
    # panneau 50
    sx = (900 - t * 120) % (W + 300) - 150
    rrect(ctx, sx - 8, 700, 16, 420, 6); shape(ctx, '#7d838c')
    ctx.arc(sx, 680, 80, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=16, outline='#d8343f')
    text(ctx, '50', sx, 708, 72, OUT, font='Inter Display Black')
    # voiture conduite par le mouton, Patrick passager
    if t > 1.5:
        ox = -300 + (t - 1.5) * 520
        voiture(ctx, ox, FLOOR_Y - 70, 0.6, col='#4f9a6b', wheel_spin=t * 10)
    cx = W / 2; cy = FLOOR_Y + 60 + math.sin(t * 9) * 3
    def ins(c):
        c.save(); c.translate(-20, -118); c.scale(0.45, 0.45)
        mouton(c, 0, 0, 1.0, t, seat=True, look=(1, 0)); c.restore()
        c.save(); c.translate(-60, -100); c.scale(0.3, 0.3)
        patrick(c, 0, 0, 1.0, t, mood='sad' if t < 3 else 'normal', look=(1, 0)); c.restore()
    voiture(ctx, cx, cy, 1.7, t=t, wheel_spin=t * 10, inside=ins)
    if 1.0 < t < 3.6:
        bubble(ctx, 620, 330, "Clignotant. Prudence.", size=54, tail=(0.2, 1), pop=prog(t, 1.0, 0.3))
    elif t >= 3.6:
        pop_label(ctx, 'NE DOUBLE JAMAIS', W / 2, 360, 58, prog(t, 3.6, 0.35))
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
