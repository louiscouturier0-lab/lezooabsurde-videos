"""Épisode 28 : Denis voulait juste nourrir le chat du voisin."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3d import denis, cat, bowl, star, table, plate
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep028-denis-chat'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180
CATS = ['#e08a3c', '#8a8f99', '#2b2f3a', '#f2e6d0', '#c46a2b', '#b9bec9', '#6b4a3a', '#f0c070']


def voisin(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#c98e6a', top='#3d6fb6', legs='#4b4f66', hair='#1f1a17',
           hairstyle='short', glasses=True, seed=2, **kw)


def suitcase(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -90, -170, 180, 170, 18); shape(ctx, '#d8343f')
    rrect(ctx, -35, -205, 70, 40, 12); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    ctx.restore()


def kitchen(ctx, t, night=False):
    ctx.rectangle(0, -SCENE_DY, W, FLOOR_Y + SCENE_DY); fill(ctx, '#e6f0e0'); ctx.fill()
    for yy in range(700, FLOOR_Y, 70):
        for xx in range(0, W, 70):
            ctx.rectangle(xx + 2, yy + 2, 66, 66); fill(ctx, '#d4e3cc'); ctx.fill()
    floor(ctx, FLOOR_Y, '#b8c9d6', '#9fb3c3')
    rrect(ctx, 720, 260, 260, 260, 10); shape(ctx, '#1f2a4a' if night else '#bfe6f5')
    if night:
        ctx.arc(900, 330, 30, 0, 2 * math.pi); fill(ctx, '#fff3b0'); ctx.fill()
    ctx.move_to(850, 260); ctx.line_to(850, 520); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()


def restaurant(ctx, t):
    ctx.rectangle(0, -SCENE_DY, W, FLOOR_Y + SCENE_DY); fill(ctx, '#7a2f3a'); ctx.fill()
    for k in range(0, W, 120):
        ctx.rectangle(k, 0, 60, FLOOR_Y); fill(ctx, '#6c2833'); ctx.fill()
    floor(ctx, FLOOR_Y, '#5b3a26', '#3f2818')
    for k, x in enumerate((180, 540, 900)):
        fill(ctx, '#ffe08a', 0.18); ctx.arc(x, 300, 140, 0, 2 * math.pi); ctx.fill()
        ctx.move_to(x, 0); ctx.line_to(x, 250); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
        ctx.arc(x, 280, 40, math.pi, 2 * math.pi); ctx.close_path(); shape(ctx, '#f2c230', lw=5)


# ============ s0 : le voisin confie Pompon ============
def s0(ctx, t, d):
    sky(ctx, '#8fd3ff', '#ffe7b8')
    floor(ctx, FLOOR_Y, '#c9b48f', '#a8977c')
    rrect(ctx, 300, 460, 480, 730, 8); shape(ctx, '#f0d9c4')
    rrect(ctx, 440, 760, 200, 430, 10); shape(ctx, '#4f9a6b')
    voisin(ctx, 760, FLOOR_Y + 30, s=0.8, t=t, look=(-1, 0), talk=(0.4 < t < 3.5), mood='happy', arms='hold')
    suitcase(ctx, 960, FLOOR_Y + 30, 0.9)
    denis(ctx, 240, FLOOR_Y + 30, s=0.8, t=t, look=(1, 0), mood='happy')
    cat(ctx, 540, FLOOR_Y + 10, s=0.75, t=t, look=(-1, 0), mood='happy')
    text(ctx, 'Pompon', 540, FLOOR_Y + 60, 40, OUT, font='Inter Display Black')
    q = ease_out_back(prog(t, 2.2, 0.4))
    if q > 0:
        ctx.save(); ctx.translate(540, 420); ctx.rotate(-0.06); ctx.scale(q, q)
        rrect(ctx, -250, -110, 500, 220, 10); shape(ctx, '#ffe066')
        text(ctx, '2 croquettes', 0, -10, 60, OUT, font='Inter Display Black')
        text(ctx, 'matin et soir', 0, 60, 46, OUT)
        ctx.restore()


# ============ s1 : soir 1, soir 2 ============
def s1(ctx, t, d):
    kitchen(ctx, t, night=True)
    split = d * 0.45
    second = t > split
    bowl(ctx, 540, FLOOR_Y + 20, 1.2, full=0.3 if not second else 0.8)
    cat(ctx, 400, FLOOR_Y + 20, s=0.75, t=t, face=1, mood='happy', look=(1, 1))
    if second:
        p = ease(prog(t, split, 0.8))
        cat(ctx, 1200 - p * 520, FLOOR_Y + 20, s=0.72, t=t, col='#8a8f99', face=-1, mood='happy', look=(-1, 0), seed=3)
    denis(ctx, 150, FLOOR_Y + 30, s=0.7, t=t, look=(1, 0), mood='shock' if second else 'normal')
    rrect(ctx, 360, 300, 360, 120, 20); shape(ctx, '#ffffff')
    text(ctx, 'SOIR 2' if second else 'SOIR 1', 540, 385, 76, '#d8343f', font='Inter Display Black')


# ============ s2 : douze chats, réservation ============
def s2(ctx, t, d):
    restaurant(ctx, t)
    rrect(ctx, 310, 380, 460, 110, 16); shape(ctx, '#111111')
    text(ctx, 'CHEZ DENIS', 540, 460, 72, '#ffe066', font='Inter Display Black')
    n = min(12, int(1 + ease(prog(t, 0, d * 0.6)) * 11))
    pos = [(120 + (i % 6) * 168, 1020 + (i // 6) * 150) for i in range(12)]
    for i in range(n - 1, -1, -1):
        x, y = pos[i]
        cat(ctx, x, y, s=0.42, t=t, col=CATS[i % 8], mood='happy', seed=i, face=1 if i % 2 else -1)
    # maître d'hôtel
    cat(ctx, 900, 820, s=0.62, t=t, col='#2b2f3a', suit=True, mood='normal', look=(-1, 0), seed=11)
    ctx.save(); ctx.translate(780, 660); ctx.rotate(0.08)
    rrect(ctx, -110, -60, 220, 120, 8); shape(ctx, '#ffffff')
    text(ctx, 'RÉSERVÉ', 0, 18, 44, '#d8343f', font='Inter Display Black')
    ctx.restore()
    rrect(ctx, 60, 560, 230, 110, 18); shape(ctx, '#ffffff')
    text(ctx, f'{n} chats', 175, 635, 54, OUT, font='Inter Display Black')


# ============ s3 : Denis cuisine ============
def s3(ctx, t, d):
    restaurant(ctx, t)
    denis(ctx, 540, FLOOR_Y + 30, s=0.95, t=t, toque=True, mood='happy', arms='hold', look=(0, 1))
    table(ctx, 540, FLOOR_Y, w=820)
    foods = ['fish', 'terrine', 'fours']
    for i, f in enumerate(foods):
        p = ease_out_back(prog(t, 0.4 + i * 0.9, 0.4))
        if p > 0:
            plate(ctx, (230, 380, 860)[i], FLOOR_Y - 255, f, s=1.2 * p)
    for i, (x, c) in enumerate(((140, '#e08a3c'), (940, '#8a8f99'))):
        cat(ctx, x, FLOOR_Y - 150, s=0.55, t=t, col=c, notepad=True, face=1 if i == 0 else -1, look=(1 if i == 0 else -1, 0), seed=i)
    for i, lab in enumerate(('Saumon', 'Terrine', 'Petits fours au thon')):
        if t > 0.6 + i * 0.9:
            text(ctx, lab, 540, 400 + i * 70, 50, '#ffe066', font='Inter Display Black')


# ============ s4 : le critique à monocle ============
def s4(ctx, t, d):
    restaurant(ctx, t)
    table(ctx, 540, FLOOR_Y, w=600)
    plate(ctx, 540, FLOOR_Y - 255, 'fish', s=1.4)
    cat(ctx, 540, FLOOR_Y - 250, s=0.85, t=t, col='#b9bec9', monocle=True, mood='normal', look=(0, 1), seed=4,
        talk=(1.5 < t < 3.5) and (int(t * 3) % 2 == 0))
    rrect(ctx, 330, 340, 420, 100, 16); shape(ctx, '#111111')
    text(ctx, 'GUIDE DES CHATS', 540, 408, 48, '#ffe066', font='Inter Display Black')
    denis(ctx, 140, FLOOR_Y + 30, s=0.7, t=t, toque=True, mood='shock', look=(1, 0))
    for i, c in enumerate(CATS[:3]):
        cat(ctx, 860 + i * 70, FLOOR_Y + 10, s=0.4, t=t, col=c, face=-1, look=(-1, 0), mood='shock', seed=i)
    if t > 3.6:
        bubble(ctx, 760, 560, '…', size=80, tail=(-1, 1), pop=prog(t, 3.6, 0.3))


# ============ s5 : l'étoile, complet jusqu'en mars ============
def s5(ctx, t, d):
    sky(ctx, '#1f2a4a', '#5a4a7a')
    floor(ctx, FLOOR_Y, '#8a8f99', '#6f7480')
    rrect(ctx, 200, 460, 680, 730, 8); shape(ctx, '#f0d9c4')
    rrect(ctx, 440, 760, 200, 430, 10); shape(ctx, '#4f9a6b')
    for wx in (260, 700):
        rrect(ctx, wx, 560, 120, 120, 8); shape(ctx, '#ffe08a', lw=5)
    star(ctx, 540, 620, 70 * ease_out_back(prog(t, 0.2, 0.5)), rot=math.sin(t * 2) * 0.1)
    q = ease_out_back(prog(t, 2.6, 0.4))
    if q > 0:
        ctx.save(); ctx.translate(540, 360); ctx.rotate(-0.08); ctx.scale(q, q)
        rrect(ctx, -230, -80, 460, 160, 14); shape(ctx, '#d8343f')
        text(ctx, 'COMPLET', 0, -5, 70, '#ffffff', font='Inter Display Black')
        text(ctx, "jusqu'en mars", 0, 55, 40, '#ffffff')
        ctx.restore()
    x = 1150 - ease(prog(t, 1.0, 1.4)) * 330
    voisin(ctx, x, FLOOR_Y + 30, s=0.75, t=t, look=(-1, 0), walk=t * 1.6 if t < 2.4 else 0,
           mood='shock' if t > 3.0 else 'happy')
    suitcase(ctx, x + 120, FLOOR_Y + 30, 0.75)
    cat(ctx, 220, FLOOR_Y + 10, s=0.6, t=t, col='#2b2f3a', suit=True, look=(1, 0), mood='normal')
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
