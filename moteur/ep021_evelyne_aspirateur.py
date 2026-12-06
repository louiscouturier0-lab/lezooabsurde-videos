"""Épisode 21 : Évelyne voulait juste passer l'aspirateur."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3b import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep021-evelyne-aspirateur'
LINES, VDUR, HOOK = episode(EP_ID)


def evelyne(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#8a5bb5', legs='#4b4f66', hair='#c46a2b',
           hairstyle='curly', glasses=False, skirt=True, seed=5, **kw)


def boulangere_mini(ctx, x, y, s=1.0, t=0.0, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.translate(-x, -y)
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#ffffff', legs='#4b4f66', hair='#3a2a22',
           hairstyle='bun', skirt=True, mood='shock', arms='up', seed=2)
    ctx.restore()


def maire(ctx, x, y, s=1.0, t=0.0, rot=0.0, **kw):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.translate(-x, -y)
    person(ctx, x, y, s=s, t=t, skin='#efc09a', top='#2b2f38', legs='#2b2f38', hair='#9a9a9a',
           hairstyle='bald', moustache='#9a9a9a', seed=7, **kw)
    sash(ctx, x, y, s=s, face=kw.get('face', 1))
    ctx.restore()


def day_label(ctx, n, t):
    label(ctx, f'JOUR {n}', 200, 260, 60, prog(t, 0.1, 0.4), col='#111111', bg='#ffe066', rot=-0.06)


# ============ s0 : le robot Bernard ============
def s0(ctx, t, d):
    room(ctx)
    sofa(ctx, 300, FLOOR_Y - 20, s=0.8)
    evelyne(ctx, 760, FLOOR_Y + 20, s=0.95, t=t, mood='happy', look=(-1, 0.5), face=-1)
    robot(ctx, 420, FLOOR_Y + 70, s=1.0, t=t, mood='happy')
    # petit coeur
    p = prog(t, 1.5, 0.5)
    if p > 0:
        ctx.save(); ctx.translate(560, 820 - p * 60); ctx.scale(ease_out_back(p), ease_out_back(p))
        ctx.move_to(0, 30); ctx.curve_to(-60, -10, -40, -60, 0, -30); ctx.curve_to(40, -60, 60, -10, 0, 30)
        shape(ctx, '#ff6b8a', lw=5); ctx.restore()
    label(ctx, 'BERNARD', 420, 1020, 46, prog(t, 2.2, 0.4), rot=0.05)


# ============ s1 : jour 1, les miettes ============
def s1(ctx, t, d):
    room(ctx)
    sofa(ctx, 300, FLOOR_Y - 20, s=0.8)
    rx = 200 + ease(prog(t, 0, d)) * 600
    robot(ctx, rx, FLOOR_Y + 70, s=0.9, t=t, mood='happy', suck=0.6)
    for k in range(18):
        x0 = 120 + (k * 137) % 860
        y0 = FLOOR_Y + 20 + (k * 53) % 90
        if x0 > rx + 40:
            ctx.arc(x0, y0, 7 + k % 3 * 3, 0, 2 * math.pi); fill(ctx, '#b58a5a' if k % 2 else '#7a6a5a'); ctx.fill()
    evelyne(ctx, 900, FLOOR_Y + 20, s=0.85, t=t, mood='happy', face=-1, look=(-1, 0.5))
    stamp(ctx, 'PARFAIT', 560, 650, 80, prog(t, d - 1.6, 0.35), col='#2f8a4f', rot=-0.1)
    day_label(ctx, 1, t)


# ============ s2 : jour 2, chaussettes, tapis, chat ============
def s2(ctx, t, d):
    room(ctx)
    tx, ty = 540, FLOOR_Y - 40
    robot(ctx, tx, FLOOR_Y + 80, s=1.2, t=t, mood='happy', suck=1.0)
    third = d / 3
    # chaussettes
    for k in range(3):
        p = prog(t, 0.2 + k * 0.3, 1.2)
        if p < 1:
            x, y = suck_pos(150 + k * 120, 700 + k * 60, tx, ty, p)
            chaussette(ctx, x, y, s=1 - 0.7 * p, rot=t * 4 + k, col=('#d8343f', '#3d6fb6', '#f2c230')[k])
    # tapis
    p = prog(t, third, 1.3)
    if p < 1:
        x, y = suck_pos(700, FLOOR_Y + 40, tx, ty, p)
        ctx.save(); ctx.translate(x, y); ctx.rotate(p * 5); ctx.scale(1 - 0.8 * p, 1 - 0.8 * p)
        rrect(ctx, -220, -50, 440, 100, 16); shape(ctx, '#c0516b')
        for k in range(5):
            ctx.rectangle(-180 + k * 80, -50, 20, 100); fill(ctx, '#f2c230', 0.7); ctx.fill()
        ctx.restore()
    # chat ravi
    p = prog(t, 2 * third, 1.4)
    if p < 1:
        x, y = suck_pos(850, 760, tx, ty - 40, p)
        chat(ctx, x, y, s=0.9 * (1 - 0.7 * p), t=t, mood='happy', rot=p * 6)
        if p < 0.6:
            bubble(ctx, x + 40, y - 280, 'Wiii !', size=56, tail=(0, 1), pop=prog(t, 2 * third, 0.3))
    day_label(ctx, 2, t)


# ============ s3 : jour 3, la maison, la rue, la boulangerie ============
def s3(ctx, t, d):
    sky(ctx, '#8fd3ff', '#e6f4ff')
    floor(ctx, FLOOR_Y, '#b9b4ab', '#8f8a82')
    tx, ty = 540, FLOOR_Y - 60
    for k, (x0, col, roof, sign) in enumerate(((180, '#f3e0c0', '#b5523b', None), (880, '#e5e0d0', '#5e6b80', None),
                                               (540, '#f6e2b8', '#c98b55', 'BOULANGERIE'))):
        p = prog(t, 0.4 + k * 1.3, 1.8)
        if p < 1:
            x, y = suck_pos(x0, FLOOR_Y - 20, tx, ty, p)
            maison(ctx, x, y, s=0.9 * (1 - 0.8 * p), rot=p * 4 * (1 if k % 2 else -1), col=col, roof=roof, sign=sign)
            if k == 2 and p > 0:
                boulangere_mini(ctx, x + 60 * (1 - p), y - 40, s=0.4 * (1 - 0.8 * p), t=t, rot=p * 5)
    robot(ctx, tx, FLOOR_Y + 80, s=1.6, t=t, mood='happy', suck=1.0)
    day_label(ctx, 3, t)


# ============ s4 : le maire ============
def s4(ctx, t, d):
    sky(ctx, '#8fd3ff', '#e6f4ff')
    floor(ctx, FLOOR_Y, '#b9b4ab', '#8f8a82')
    tx, ty = 330, FLOOR_Y - 60
    robot(ctx, tx, FLOOR_Y + 80, s=1.5, t=t, mood='happy', suck=1.0 if t > 2.0 else 0.0)
    p = prog(t, 2.2, 1.6)
    if p < 1:
        x, y = suck_pos(760, FLOOR_Y + 20, tx, ty, p)
        maire(ctx, x, y, s=0.95 * (1 - 0.75 * p), t=t, rot=-p * 6, mood='angry' if p == 0 else 'shock',
              talk=t < 2.0, arms='point' if p == 0 else 'up', face=-1)
        if t < 2.1:
            bubble(ctx, 760, 420, 'Je proteste !', size=60, tail=(0, 1), pop=prog(t, 0.3, 0.3))
    else:
        stamp(ctx, 'SLURP', 560, 640, 110, prog(t, 3.8, 0.3), col='#d8343f', rot=0.12)


# ============ s5 : on vide le sac ============
def s5(ctx, t, d):
    room(ctx)
    split = d * 0.5
    evelyne(ctx, 190, FLOOR_Y + 20, s=0.85, t=t, mood='shock' if t < split else 'normal', arms='hold', look=(1, 0))
    # sac
    ctx.save(); ctx.translate(430, FLOOR_Y - 60)
    ctx.move_to(-110, -200); ctx.curve_to(-160, 40, -120, 120, 0, 120); ctx.curve_to(120, 120, 160, 40, 110, -200)
    ctx.close_path(); shape(ctx, '#c9ccd6'); ctx.restore()
    pops = [(lambda x, y: maire(ctx, x, y, s=0.6, t=t, mood='shock', arms='up')),
            (lambda x, y: boulangere_mini(ctx, x, y, s=0.6, t=t)),
            (lambda x, y: chat(ctx, x, y, s=0.75, t=t, mood='happy')),
            (lambda x, y: maison(ctx, x, y, s=0.45))]
    dest = [(640, FLOOR_Y + 10), (830, FLOOR_Y + 10), (980, FLOOR_Y + 40), (900, 760)]
    for k, (fn, (dx, dy)) in enumerate(zip(pops, dest)):
        p = ease(prog(t, 0.3 + k * 0.35, 0.7))
        if p > 0:
            x = 430 + (dx - 430) * p
            y = (FLOOR_Y - 220) + (dy - FLOOR_Y + 220) * p - math.sin(p * math.pi) * 280
            fn(x, y)
    if t > split:
        tt = t - split
        robot(ctx, 640, FLOOR_Y + 70, s=0.8, t=t, mood='normal', name=False)
        # la télécommande cachée sous le robot, il fait mine de rien
        remote(ctx, 720, FLOOR_Y + 30, s=0.6, rot=1.3)
        label(ctx, 'TÉLÉCOMMANDE : INTROUVABLE', 540, 560, 46, prog(tt, 0.2, 0.4), col='#ffffff', bg='#d8343f')
        if tt > 1.0:
            sparkle(ctx, 760, FLOOR_Y + 30, 30 + math.sin(t * 8) * 8)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
