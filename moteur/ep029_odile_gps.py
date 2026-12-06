"""Épisode 29 : Odile voulait juste aller chez sa sœur."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3d import odile, gps, car_side, compass, lighthouse, road, arrow_sign
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep029-odile-gps'
LINES, VDUR, HOOK = episode(EP_ID)
ROAD_Y = 1080


def head_in_window(hair='#d9d9d9', skin='#f0c8a8'):
    def draw(ctx):
        for a in range(180, 361, 30):
            r = math.radians(a)
            ctx.arc(52 + math.cos(r) * 30, -175 + math.sin(r) * 28, 16, 0, 2 * math.pi); shape(ctx, hair, lw=3)
        ctx.arc(52, -175, 30, 0, 2 * math.pi); shape(ctx, skin, lw=4)
        ctx.arc(64, -180, 4, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    return draw


def soeur(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f0c8a8', top='#3d8a8a', legs='#3d4a6b', hair='#d9d9d9',
           hairstyle='bun', glasses=True, skirt=True, seed=9, **kw)


def countryside(ctx, t, speed=300, dusk=False):
    sky(ctx, '#f7a76b' if dusk else '#8fd3ff', '#ffe7b8')
    off = (t * speed * 0.3) % W
    for k in range(-1, 3):
        hx = k * W - off
        ctx.move_to(hx, ROAD_Y); ctx.curve_to(hx + 200, 700, hx + 500, 720, hx + 700, ROAD_Y)
        ctx.close_path(); shape(ctx, '#7cbf6b', lw=0)
        ctx.move_to(hx + 500, ROAD_Y); ctx.curve_to(hx + 750, 760, hx + 950, 760, hx + 1200, ROAD_Y)
        ctx.close_path(); shape(ctx, '#5fa857', lw=0)
    cloud(ctx, 250 - (t * 20) % 400, 420, 0.8)
    road(ctx, ROAD_Y, t, speed)


def gps_panel(ctx, t, **kw):
    gps(ctx, 540, 470, s=1.35, t=t, **kw)


# ============ s0 : départ ============
def s0(ctx, t, d):
    countryside(ctx, t)
    car_side(ctx, 540, ROAD_Y + 150, 1.0, '#4f9a6b', t, spin=t * 8, driver=head_in_window())
    gps_panel(ctx, t, mood='happy', talk=(0.3 < t < 1.5), screen_txt='Chez ma sœur')
    q = ease_out_back(prog(t, 3.0, 0.4))
    if q > 0:
        ctx.save(); ctx.translate(820, 650); ctx.scale(q, q)
        rrect(ctx, -120, -50, 240, 100, 20); shape(ctx, '#ffe066')
        text(ctx, '40 min', 0, 20, 54, OUT, font='Inter Display Black')
        ctx.restore()


# ============ s1 : à gauche ! non, à droite ============
def s1(ctx, t, d):
    countryside(ctx, t, speed=200)
    arrow_sign(ctx, 180, 760, 'GAUCHE', '#3d6fb6', flip=True, s=0.9)
    turn = t > d * 0.55
    x = 540 + (ease(prog(t, d * 0.55, 1.6)) * 700 if turn else 0)
    car_side(ctx, x, ROAD_Y + 150, 1.0, '#4f9a6b', t, spin=t * 8, driver=head_in_window())
    gps_panel(ctx, t, mood='angry' if turn else 'normal', talk=(t < d * 0.5), arrow=-1)
    if not turn:
        bubble(ctx, 300, 260, '200 m : à gauche', size=46, tail=(0.6, 1), pop=prog(t, 0.2, 0.3), maxw=500)
    if turn:
        bubble(ctx, 760, 820, 'Je connais la route.', size=44, tail=(0, 1), pop=prog(t, d * 0.55 + 0.2, 0.3), maxw=520)


# ============ s2 : le GPS boude ============
def s2(ctx, t, d):
    ctx.rectangle(0, -300, W, H + 300); fill(ctx, '#3a3f4b'); ctx.fill()
    # tableau de bord
    rrect(ctx, -50, 900, W + 100, 600, 60); shape(ctx, '#2b2f3a')
    ctx.arc(540, 1250, 230, math.pi, 2 * math.pi); fill(ctx, OUT); ctx.set_line_width(40); ctx.stroke()
    off = t > d * 0.72
    sigh = t < 1.3
    gps(ctx, 540, 600, s=1.9, t=t, mood='sad' if sigh else 'angry', talk=(1.3 < t < d * 0.7), on=not off)
    if sigh:
        text(ctx, '*soupir*', 540, 290, 56, '#ffe066', font='Inter Display Black')
    elif not off:
        bubble(ctx, 540, 230, 'Très bien. Débrouille-toi.', size=50, tail=(0, 1), pop=prog(t, 1.4, 0.3), maxw=800)
    else:
        text(ctx, '…', 540, 300, 90, '#ffffff', font='Inter Display Black')


# ============ s3 : il veut voir sa mère ============
def s3(ctx, t, d):
    countryside(ctx, t, speed=420)
    arrow_sign(ctx, 200, 760, 'SŒUR', '#3d6fb6', flip=True, s=0.85)
    if t > 1.0:
        a = prog(t, 1.0, 0.3)
        fill(ctx, '#d8343f', a); ctx.set_line_width(16)
        ctx.move_to(60, 660); ctx.line_to(340, 780); ctx.stroke()
        ctx.move_to(60, 780); ctx.line_to(340, 660); ctx.stroke()
    car_side(ctx, 600, ROAD_Y + 150, 1.0, '#4f9a6b', t, spin=t * 12, driver=head_in_window())
    gps_panel(ctx, t, mood='happy', talk=(0.6 < t < d - 0.5), screen_txt='Chez MAMAN')
    if t > 2.6:
        bubble(ctx, 800, 820, 'Hein ?', size=54, tail=(-0.5, 1), pop=prog(t, 2.6, 0.3))


# ============ s4 : la boussole du phare ============
def s4(ctx, t, d):
    sky(ctx, '#f7a76b', '#ffd9a0')
    sun(ctx, 820, 720, 90, '#ffb347')
    ctx.rectangle(0, 800, W, 400); fill(ctx, '#3d8fbf'); ctx.fill()
    for k in range(6):
        ctx.move_to(k * 200 - (t * 40) % 200, 860 + k % 2 * 60); ctx.line_to(k * 200 + 90 - (t * 40) % 200, 860 + k % 2 * 60)
        fill(ctx, '#ffffff', 0.6); ctx.set_line_width(6); ctx.stroke()
    floor(ctx, 1150, '#e8d29a', '#c9b48f')
    lighthouse(ctx, 870, 1150, 0.95, t)
    # table + thé
    rrect(ctx, 250, 1000, 360, 30, 8); shape(ctx, '#7a4b2e')
    for lx in (280, 560):
        rrect(ctx, lx, 1030, 20, 120, 4); shape(ctx, '#7a4b2e')
    ellipse(ctx, 430, 965, 55, 40); shape(ctx, '#ffffff')
    ctx.move_to(480, 960); ctx.line_to(530, 930); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    for k in range(3):
        ph = (t * 0.7 + k / 3) % 1
        ctx.arc(430 + math.sin(ph * 6 + k) * 10, 900 - ph * 100, 10 + ph * 10, 0, 2 * math.pi)
        fill(ctx, '#ffffff', 0.6 * (1 - ph)); ctx.fill()
    compass(ctx, 610, 760, s=0.9, t=t, mood='happy', talk=(0.4 < t < d - 0.8), look=(-1, 0))
    odile(ctx, 170, 1180, s=0.7, t=t, look=(1, -1), mood='happy' if t > d * 0.6 else 'shock')
    if t > d * 0.6:
        bubble(ctx, 600, 400, 'Charmante !', size=56, tail=(0, 1), pop=prog(t, d * 0.6, 0.3))


# ============ s5 : chacune chez l'autre ============
def s5(ctx, t, d):
    # gauche : Odile au phare
    ctx.save(); ctx.rectangle(0, -300, W / 2, H + 300); ctx.clip()
    sky(ctx, '#8fd3ff', '#ffe7b8')
    ctx.rectangle(0, 900, W, 300); fill(ctx, '#3d8fbf'); ctx.fill()
    floor(ctx, 1150, '#e8d29a', '#c9b48f')
    lighthouse(ctx, 320, 1150, 0.7, t, beam=False)
    compass(ctx, 190, 1040, s=0.45, t=t, mood='happy', look=(1, 0))
    odile(ctx, 430, 1180, s=0.55, t=t, mood='happy', look=(-1, 0))
    ctx.restore()
    # droite : la sœur devant chez Odile
    ctx.save(); ctx.rectangle(W / 2, -300, W / 2, H + 300); ctx.clip()
    sky(ctx, '#8fd3ff', '#ffe7b8')
    floor(ctx, 1150, '#7cbf6b', '#5fa857')
    rrect(ctx, 600, 640, 380, 510, 8); shape(ctx, '#f0d9c4')
    ctx.move_to(580, 650); ctx.line_to(790, 520); ctx.line_to(1000, 650); ctx.close_path(); shape(ctx, '#b5523b')
    rrect(ctx, 740, 900, 100, 250, 8); shape(ctx, '#7a4b2e')
    rrect(ctx, 650, 700, 260, 70, 10); shape(ctx, '#ffffff', lw=5)
    text(ctx, 'ODILE', 780, 752, 46, OUT, font='Inter Display Black')
    soeur(ctx, 960, 1180, s=0.55, t=t, mood='shock', look=(-1, 0))
    gps(ctx, 810, 400, s=0.75, t=t, mood='happy', talk=(t < 2.5), screen_txt='Chez Odile')
    ctx.restore()
    ctx.move_to(W / 2, -300); ctx.line_to(W / 2, H); fill(ctx, OUT); ctx.set_line_width(12); ctx.stroke()
    rrect(ctx, 340, 150, 400, 100, 20); shape(ctx, '#ffe066')
    text(ctx, 'DIMANCHE', 540, 222, 64, OUT, font='Inter Display Black')
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
