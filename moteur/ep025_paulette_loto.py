"""Épisode 25 : Paulette voulait juste jouer au loto du village."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3c import *
from persos_ep08_11 import confetti
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep025-paulette-loto'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180
TABLE_Y = 930


def paulette(ctx, x, y, s, t, mood='normal', arms='down', talk=False, look=(0, 0), face=1):
    person(ctx, x, y, s=s, t=t, skin='#f0c8a8', top='#8e5bb5', legs='#8e5bb5', hair='#cfcfcf',
           hairstyle='bun', glasses=True, mood=mood, arms=arms, talk=talk, look=look, seed=2, face=face)


def tokens(ctx, x, y, n=8):
    for i in range(n):
        ctx.arc(x + (i % 4) * 34, y - (i // 4) * 20, 15, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=3)


def pen(ctx, x, y, rot=0.4):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot)
    rrect(ctx, -70, -10, 140, 20, 8); shape(ctx, '#3d6fb6', lw=4)
    ctx.move_to(70, -10); ctx.line_to(95, 0); ctx.line_to(70, 10); ctx.close_path(); shape(ctx, '#f2e6c8', lw=3)
    ctx.restore()


def ham(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ellipse(ctx, 0, 0, 110, 70); shape(ctx, '#e98b8b')
    ellipse(ctx, -60, 0, 50, 55); shape(ctx, '#f5b5b5', lw=5)
    rrect(ctx, 95, -15, 70, 30, 10); shape(ctx, '#fff3e0', lw=5)
    ctx.restore()


def basket(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for dx, c in ((-50, '#4fa34a'), (0, '#d8343f'), (50, '#f2c230')):
        rrect(ctx, dx - 22, -150, 44, 110, 12); shape(ctx, c, lw=5)
    ctx.move_to(-120, -60); ctx.line_to(120, -60); ctx.line_to(90, 60); ctx.line_to(-90, 60); ctx.close_path()
    shape(ctx, '#c98b55')
    ctx.arc(0, -60, 110, math.pi, 2 * math.pi); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    ctx.restore()


def robot(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -80, -40, 160, 50, 12); shape(ctx, '#f0f0f0')
    rrect(ctx, 30, -230, 60, 200, 16); shape(ctx, '#f0f0f0')
    rrect(ctx, -110, -260, 200, 70, 30); shape(ctx, '#f0f0f0')
    ctx.move_to(-70, -40); ctx.line_to(-90, -150); ctx.line_to(10, -150); ctx.line_to(-10, -40); ctx.close_path()
    shape(ctx, '#bfe6f5', lw=5)
    ctx.restore()


# ============ s0 : le vendredi au loto ============
def s0(ctx, t, d):
    salle(ctx, t)
    for k, x in enumerate((150, 930)):
        person(ctx, x, TABLE_Y + 60, s=0.55, t=t, top=['#4fa34a', '#f2c230'][k], hairstyle=['bald', 'short'][k],
               hair='#9a9a9a', seed=k + 5)
    paulette(ctx, 540, FLOOR_Y, 0.95, t, mood='happy', look=(0, 1))
    table(ctx, 540, TABLE_Y, 980)
    for i in range(3):
        p = ease_out_back(prog(t, 0.8 + i * 0.5, 0.4))
        if p > 0:
            loto_card(ctx, 290 + i * 250, TABLE_Y - 20, 0.75 * p, rot=(i - 1) * 0.05, marks=(1, 6) if i == 1 else ())
    if t > 2.8:
        tokens(ctx, 380, TABLE_Y - 90)
        pen(ctx, 760, TABLE_Y - 90)
    pop(ctx, 'VENDREDI 20H', 540, 470, 56, prog(t, 0.3, 0.3), rot=0.04)


# ============ s1 : quine ! le gros lot ============
def s1(ctx, t, d):
    split = 2.6
    salle(ctx, t)
    if t < split:
        paulette(ctx, 540, FLOOR_Y, 0.95, t, mood='happy', arms='up', talk=True)
        table(ctx, 540, TABLE_Y, 980)
        loto_card(ctx, 540, TABLE_Y - 20, 0.8, marks=(0, 1, 2, 3, 4))
        bubble(ctx, 540, 450, "QUINE !", size=110, tail=(0, 1), pop=prog(t, 0.2, 0.3))
    else:
        tt = t - split
        rays(ctx, 540, 800, t, '#fff3b0', 0.4)
        rrect(ctx, 0, 1000, W, 300, 0); fill(ctx, '#7a4b2e'); ctx.fill()
        rrect(ctx, 0, 990, W, 30, 0); shape(ctx, '#a0714a', lw=5)
        x = 1300 - ease(prog(tt, 0, 1.2)) * 750
        cow(ctx, x, 1010, 1.0, t, ribbon=True, face=-1, mood='happy')
        pop(ctx, 'GROS LOT', 540, 420, 80, prog(tt, 0.3, 0.3), col='#ffffff', bg='#d8343f', rot=-0.05)
        if tt > 2.4:
            stamp = ease_out_back(prog(tt, 2.4, 0.3))
            ctx.save(); ctx.translate(800, 560); ctx.rotate(0.08); ctx.scale(stamp, stamp)
            rrect(ctx, -170, -50, 340, 100, 50); shape(ctx, '#ffe066')
            text(ctx, 'JOSETTE', 0, 22, 56, OUT, font='Inter Display Black')
            ctx.restore()


# ============ s2 : Josette joue ============
def s2(ctx, t, d):
    salle(ctx, t)
    paulette(ctx, 320, FLOOR_Y, 0.9, t, mood='shock' if t > 3.4 else 'normal', look=(1, 0))
    cow(ctx, 760, TABLE_Y + 140, 0.85, t, sit=True, look=(-0.5, 1), talk=t > 3.4, mood='happy')
    table(ctx, 540, TABLE_Y, 1040)
    loto_card(ctx, 320, TABLE_Y - 20, 0.75, marks=(2,))
    p = ease_out_back(prog(t, 1.0, 0.4))
    if p > 0:
        loto_card(ctx, 760, TABLE_Y - 20, 0.75 * p, marks=(0, 1, 2, 3, 4) if t > 3.2 else (1, 3), col='#c8f0c8')
    if t > 3.4:
        bubble(ctx, 760, 400, "QUINE !", size=90, tail=(0, 1), pop=prog(t, 3.4, 0.3))


# ============ s3 : elle gagne tout ============
def s3(ctx, t, d):
    salle(ctx, t)
    cow(ctx, 380, TABLE_Y + 140, 0.85, t, sit=True, mood='happy', talk=(t % 1.2) < 0.5)
    table(ctx, 540, TABLE_Y, 1040)
    items = [(ham, 'JAMBON', 0.6), (basket, 'PANIER GARNI', 1.6), (robot, 'ROBOT PÂTISSIER', 2.6)]
    for i, (fn, lab, st) in enumerate(items):
        p = ease_out_back(prog(t, st, 0.4))
        if p > 0:
            [lambda: ham(ctx, 560, TABLE_Y - 70, 0.8 * p), lambda: basket(ctx, 760, TABLE_Y - 40, 0.8 * p),
             lambda: robot(ctx, 950, TABLE_Y - 20, 0.75 * p)][i]()
            pop(ctx, lab, 640, 430 + i * 130, 52, p, rot=0.03 * (i - 1))
    confetti(ctx, t, n=40, start=2.8)


# ============ s4 : présidente ============
def s4(ctx, t, d):
    salle(ctx, t)
    # tableau du vote
    p = ease_out_back(prog(t, 2.0, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(780, 560); ctx.scale(p, p)
        rrect(ctx, -220, -150, 440, 300, 16); shape(ctx, '#2f4f3a')
        text(ctx, 'ÉLECTION', 0, -80, 48, '#ffffff', font='Inter Display Black')
        text(ctx, 'POUR : 87', 0, 0, 56, '#8fe38f', font='Inter Display Black')
        text(ctx, 'CONTRE : 1', 0, 80, 56, '#ff8f8f', font='Inter Display Black')
        ctx.restore()
    cow(ctx, 320, FLOOR_Y + 10, 0.85, t, sash=True, mood='happy', face=1)
    paulette(ctx, 820, FLOOR_Y, 0.8, t, mood='angry', look=(-1, 0), face=-1)
    pop(ctx, 'PRÉSIDENTE', 330, 470, 64, prog(t, 0.4, 0.3), col='#ffffff', bg='#3d6fb6', rot=-0.05)
    if t > 4.6:
        bubble(ctx, 860, 830, "Pfff.", size=64, tail=(0, 1), pop=prog(t, 4.6, 0.3))
    confetti(ctx, t, n=50, start=0.2)


# ============ s5 : Paulette tire les numéros ============
def s5(ctx, t, d):
    salle(ctx, t)
    # boulier
    cx, cy = 300, 720
    ctx.save(); ctx.translate(cx, cy)
    ctx.arc(0, 0, 160, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.5); ctx.fill_preserve()
    fill(ctx, OUT); ctx.set_line_width(7); ctx.stroke()
    for i in range(10):
        a = t * 3 + i * 0.63
        r = 90 + (i % 3) * 20
        ctx.arc(math.cos(a) * r * 0.7, math.sin(a * 1.3) * r * 0.6 + 30, 26, 0, 2 * math.pi)
        shape(ctx, ['#d8343f', '#f2c230', '#3d6fb6', '#4fa34a'][i % 4], lw=4)
    ctx.restore()
    rrect(ctx, cx - 30, cy + 160, 60, 300, 10); shape(ctx, '#7a4b2e')
    paulette(ctx, 470, FLOOR_Y, 0.85, t, mood='sad', arms='hold', talk=t < 2.0, face=-1)
    p = ease_out_back(prog(t, 0.6, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(310, 440); ctx.scale(p, p)
        ctx.arc(0, 0, 70, 0, 2 * math.pi); shape(ctx, '#ffe066')
        text(ctx, '42', 0, 22, 64, OUT, font='Inter Display Black')
        ctx.restore()
    cow(ctx, 800, TABLE_Y + 140, 0.8, t, sit=True, mood='happy', talk=t > 2.4)
    table(ctx, 800, TABLE_Y, 560)
    loto_card(ctx, 800, TABLE_Y - 20, 0.7, marks=(0, 1, 2, 3, 4), col='#c8f0c8')
    if t > 2.4:
        bubble(ctx, 780, 480, "MEUH, QUINE !", size=66, tail=(0, 1), pop=prog(t, 2.4, 0.3), maxw=560)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
