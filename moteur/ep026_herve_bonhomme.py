"""Épisode 26 : Hervé voulait juste faire un bonhomme de neige."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3c import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep026-herve-bonhomme'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def herve(ctx, x, y, s, t, mood='normal', arms='down', look=(0, 0), walk=0.0, face=1, talk=False):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#d8343f', legs='#2f4f8a', hair='#6b4226',
           hairstyle='short', moustache='#6b4226', mood=mood, arms=arms, look=look, walk=walk, face=face,
           talk=talk, seed=6)
    # bonnet
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    ctx.arc(0, -470, 100, math.pi, 2 * math.pi); ctx.close_path(); shape(ctx, '#3d6fb6')
    rrect(ctx, -105, -490, 210, 34, 14); shape(ctx, '#ffffff')
    ctx.arc(0, -580, 24, 0, 2 * math.pi); shape(ctx, '#ffffff')
    ctx.restore()


def house(ctx, x, y, w=520, h=520, door_open=0.0, lit=False):
    rrect(ctx, x, y - h, w, h, 8); shape(ctx, '#f0d9c4')
    ctx.move_to(x - 40, y - h + 10); ctx.line_to(x + w / 2, y - h - 200); ctx.line_to(x + w + 40, y - h + 10)
    ctx.close_path(); shape(ctx, '#8a3b3b')
    ctx.move_to(x - 30, y - h + 5); ctx.curve_to(x + w / 2 - 60, y - h - 170, x + w / 2 + 60, y - h - 170, x + w + 30, y - h + 5)
    ctx.line_to(x + w / 2, y - h - 150); ctx.close_path(); shape(ctx, '#ffffff', lw=5)
    rrect(ctx, x + 50, y - h + 80, 140, 140, 10); shape(ctx, '#ffe08a' if lit else '#bfe6f5', lw=5)
    door(ctx, x + w - 220, y, 170, 300, open_=door_open, col='#4f9a6b')


def garden(ctx, t, night=0.0, top='#9fc6ea', bot='#e6f0fb'):
    sky(ctx, top, bot)
    house(ctx, 560, FLOOR_Y - 40, lit=night > 0.2)
    snow_ground(ctx, FLOOR_Y - 40)
    snowflakes(ctx, t, n=40)
    dark(ctx, night)


# ============ s0 : il construit le bonhomme ============
def s0(ctx, t, d):
    garden(ctx, t, top='#bcd6f0', bot='#f2f6fb')
    b = ease(prog(t, 0.3, 4.5))
    snowman(ctx, 360, FLOOR_Y + 10, 0.95, t, built=b, scarf=b > 0.95, arms='down')
    herve(ctx, 760, FLOOR_Y + 20, 0.85, t, mood='happy', arms='hold' if b < 1 else 'up', look=(-1, 0), face=-1)
    for i, (lab, st) in enumerate((('CAROTTE', 4.0), ('ÉCHARPE', 4.6), ('2 CAILLOUX', 5.2))):
        pop(ctx, lab, 540 + (i - 1) * 290, 420 + (i % 2) * 90, 44, prog(t, st, 0.3), rot=0.05 * (i - 1))


# ============ s1 : il a déneigé le pare-brise ============
def s1(ctx, t, d):
    garden(ctx, t, top='#ffd9a0', bot='#fff3e0')
    car(ctx, 600, FLOOR_Y + 30, 1.05, snow=1.0, clean_wind=t > 1.5)
    # bonhomme qui frotte
    swipe = math.sin(t * 9) * 0.25 if t < 1.6 else 0
    ctx.save(); ctx.translate(900, FLOOR_Y + 30); ctx.rotate(swipe * 0.2); ctx.translate(-900, -FLOOR_Y - 30)
    snowman(ctx, 900, FLOOR_Y + 30, 0.7, t, arms='wave' if t < 1.6 else 'down', mood='happy')
    ctx.restore()
    if t > 2.0:
        herve(ctx, 140, FLOOR_Y + 30, 0.85, t, mood='shock', look=(1, 0))
    pop(ctx, 'PARE-BRISE NICKEL', 540, 450, 54, prog(t, 2.2, 0.3), col='#ffffff', bg='#4fa34a', rot=-0.04)


# ============ s2 : il frappe à la porte ============
def s2(ctx, t, d):
    garden(ctx, t, night=0.45, top='#2b3a66', bot='#6b7fb0')
    op = prog(t, 1.4, 0.5)
    house(ctx, 560, FLOOR_Y - 40, door_open=op, lit=True)
    if op > 0.3:
        herve(ctx, 830, FLOOR_Y - 40, 0.6, t, mood='shock', look=(-1, 0), face=-1)
    snowman(ctx, 380, FLOOR_Y + 20, 0.95, t, arms='knock' if t < 1.4 else 'down', mood='happy', talk=t > 1.9)
    if t < 1.4:
        pop(ctx, 'TOC TOC', 640, 480, 60, prog(t, 0.2, 0.3), rot=0.08)
    if t > 1.9:
        bubble(ctx, 470, 360, "Je peux dormir dans le congélateur ?", size=56, tail=(-0.3, 1),
               pop=prog(t, 1.9, 0.3), maxw=700)


# ============ s3 : installé dans le congélateur ============
def s3(ctx, t, d):
    room(ctx, '#e8eef5', '#dde6f0', '#9aa3b5', FLOOR_Y)
    # congélateur ouvert
    rrect(ctx, 140, 330, 800, 860, 30); shape(ctx, '#f7f9fc')
    rrect(ctx, 190, 380, 700, 760, 16); shape(ctx, '#cfe6f7', lw=6)
    for yy in (640, 900):
        rrect(ctx, 190, yy, 700, 14, 4); shape(ctx, '#ffffff', lw=4)
    # boîtes rangées
    boxes = [('GLACES', '#f07aa8', 230, 640), ('PETITS POIS', '#4fa34a', 560, 640), ('FRITES', '#f2c230', 230, 900)]
    for i, (lab, c, bx, by) in enumerate(boxes):
        p = ease_out_back(prog(t, 0.4 + i * 0.7, 0.4))
        if p > 0:
            ctx.save(); ctx.translate(bx + 140, by); ctx.scale(p, p)
            rrect(ctx, -140, -150, 280, 150, 10); shape(ctx, c)
            text(ctx, lab, 0, -60, 36, '#ffffff', font='Inter Display Black', stroke=OUT, sw=6)
            ctx.restore()
    # petite lampe
    lp = prog(t, 2.8, 0.3)
    if lp > 0:
        ctx.arc(580, 800, 160 * lp, 0, 2 * math.pi); fill(ctx, '#fff3b0', 0.45); ctx.fill()
        rrect(ctx, 565, 790, 30, 110, 6); shape(ctx, '#7a4b2e', lw=4)
        ctx.move_to(520, 800); ctx.line_to(640, 800); ctx.line_to(610, 730); ctx.line_to(550, 730); ctx.close_path()
        shape(ctx, '#f2c230', lw=5)
    snowman(ctx, 720, 1140, 0.52, t, mood='happy', arms='wave' if t > 3.2 else 'down')
    pop(ctx, 'CHEZ MOI', 540, 300, 50, prog(t, 3.4, 0.3), col='#ffffff', bg='#3d6fb6', rot=0.04)


# ============ s4 : parti avec la carte bleue ============
def s4(ctx, t, d):
    split = 2.8
    if t < split:
        room(ctx, '#e8eef5', '#dde6f0', '#9aa3b5', FLOOR_Y)
        rrect(ctx, 140, 330, 800, 860, 30); shape(ctx, '#f7f9fc')
        rrect(ctx, 190, 380, 700, 760, 16); shape(ctx, '#cfe6f7', lw=6)
        p = ease_out_back(prog(t, 0.3, 0.4))
        ctx.save(); ctx.translate(540, 720); ctx.rotate(-0.05); ctx.scale(p, p)
        rrect(ctx, -280, -190, 560, 380, 8); shape(ctx, '#fffbe8')
        text(ctx, 'Parti.', 0, -90, 64, OUT, font='Inter Display Black')
        text(ctx, "J'ai pris ta carte.", 0, 10, 50, '#d8343f', font='Inter Display Black')
        text(ctx, '— le bonhomme', 0, 110, 40, '#3d6fb6')
        ctx.restore()
    else:
        tt = t - split
        sky(ctx, '#7fc8f0', '#e6f6ff')
        snow_ground(ctx, FLOOR_Y - 40)
        # panneau
        rrect(ctx, 790, 620, 24, 520, 6); shape(ctx, '#7a4b2e')
        ctx.move_to(640, 600); ctx.line_to(960, 600); ctx.line_to(1010, 660); ctx.line_to(960, 720); ctx.line_to(640, 720)
        ctx.close_path(); shape(ctx, '#ffffff')
        text(ctx, 'PÔLE NORD', 815, 680, 48, '#d8343f', font='Inter Display Black')
        x = 120 + ease(prog(tt, 0, d - split)) * 450
        snowman(ctx, x, FLOOR_Y + 10, 0.8, t, walk=tt * 2, mood='happy', arms='up', hat=True)
        credit_card(ctx, x + 175, FLOOR_Y - 470, 0.9, rot=-0.3)


# ============ s5 : la carte postale ============
def s5(ctx, t, d):
    garden(ctx, t, top='#bcd6f0', bot='#f2f6fb')
    p = ease_out_back(prog(t, 0.3, 0.5))
    ctx.save(); ctx.translate(540, 560); ctx.rotate(-0.04); ctx.scale(0.92 * p, 0.92 * p)
    rrect(ctx, -440, -330, 880, 660, 16); shape(ctx, '#fffbe8')
    # photo
    ctx.save(); rrect(ctx, -410, -300, 480, 600, 8); ctx.clip()
    sky(ctx, '#6fbff5', '#ffe7b8')
    sun(ctx, -100, -180, 60)
    ctx.rectangle(-410, 140, 480, 200); fill(ctx, '#ffffff'); ctx.fill()
    ctx.restore()
    rrect(ctx, -410, -300, 480, 600, 8); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
    # transat
    ctx.move_to(-330, 200); ctx.line_to(-90, 120); fill(ctx, '#7a4b2e'); ctx.set_line_width(10); ctx.stroke()
    snowman(ctx, -190, 220, 0.45, t, mood='happy', glasses=True, arms='wave')
    text(ctx, 'Il fait bon ici !', 230, -170, 38, OUT, font='Inter Display Black')
    text(ctx, "Ne m'attends pas", 230, -80, 34, OUT)
    text(ctx, "avant l'hiver", 230, -30, 34, OUT)
    text(ctx, 'prochain.', 230, 20, 34, OUT)
    text(ctx, 'Bisous,', 230, 120, 36, '#d8343f', font='Inter Display Black')
    text(ctx, 'la carotte', 230, 170, 36, '#d8343f', font='Inter Display Black')
    ctx.restore()
    herve(ctx, 540, FLOOR_Y + 110, 0.55, t, mood='shock', arms='hold', look=(0, -1))
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
