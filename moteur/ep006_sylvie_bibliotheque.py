"""Épisode 6 : Sylvie et le livre en retard."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_ep05_07 import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep006-sylvie-bibliotheque'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180
BOOK_COLS = ['#d8343f', '#3d6fb6', '#4f9a6b', '#f5c542', '#8a4fb6', '#e07a5f', '#2f9de0']


def sylvie(ctx, x, y, s=1.0, t=0.0, old=False, **kw):
    personne(ctx, x, y, s, t, hair='long', hair_col='#7a4a2a', top='#8a4fb6', dress=True,
             skin='#f3c9a6', seed=2, white_hair=old, **kw)


def biblio(ctx, x, y, s=1.0, t=0.0, glasses=True, **kw):
    personne(ctx, x, y, s, t, hair='bun', hair_col='#9a9aa6', top='#4f9a6b', skin='#e9b994',
             glasses=glasses, seed=5, **kw)


def shelf(ctx, x, y, w, h, seed=0):
    rrect(ctx, x, y, w, h, 12); shape(ctx, '#8a5a3c')
    rows = 4
    for r in range(rows):
        yy = y + 20 + r * (h - 30) / rows
        bx = x + 20
        k = seed + r * 3
        while bx < x + w - 40:
            bw = 26 + (k * 13) % 22; bh = (h - 30) / rows - 22 - (k * 7) % 25
            rrect(ctx, bx, yy + ((h - 30) / rows - 10 - bh), bw, bh, 4)
            shape(ctx, BOOK_COLS[k % len(BOOK_COLS)], lw=4)
            bx += bw + 4; k += 1
        ctx.rectangle(x + 10, yy + (h - 30) / rows - 10, w - 20, 10); fill(ctx, '#5e3b26'); ctx.fill()


def library_bg(ctx, t):
    sky(ctx, '#f3e6cf', '#e6cfa8')
    shelf(ctx, 30, 300, 480, 820, 0)
    shelf(ctx, 570, 300, 480, 820, 5)
    floor(ctx, FLOOR_Y, '#a8744f', '#8a5a3c')


def desk(ctx, x=540, y=950, w=700):
    rrect(ctx, x - w / 2, y, w, 260, 18); shape(ctx, '#7a4b2e')
    rrect(ctx, x - w / 2 - 20, y - 30, w + 40, 50, 14); shape(ctx, '#a0663e')


def book(ctx, x, y, s=1.0, col='#d8343f', title='', rot=0.0, size=38):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -110, -150, 220, 300, 14); shape(ctx, col)
    rrect(ctx, -110, -150, 30, 300, 8); fill(ctx, '#000000', 0.15); ctx.fill()
    if title:
        text(ctx, title, 15, 10, size, '#ffffff', font='Inter Display Black')
    ctx.restore()


def calendar(ctx, x, y, s, label, sub, col='#d8343f'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -140, -150, 280, 300, 24); shape(ctx, '#ffffff')
    rrect(ctx, -140, -150, 280, 80, 24); shape(ctx, col)
    text(ctx, sub, 0, -95, 34, '#ffffff', font='Inter Display Black')
    text(ctx, label, 0, 70, 110, OUT, font='Inter Display Black')
    ctx.restore()


def chevalier(ctx, x, y, s=1.0, t=0.0, walk=0.0, seed=0, face=1):
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = abs(math.sin(walk * math.pi)) * 10
    ctx.translate(0, -bob)
    for sx, ph in ((-1, 0), (1, math.pi)):
        sw = math.sin(walk * math.pi + ph) * 18
        rrect(ctx, sx * 30 + sw - 20, -130, 40, 125, 12); shape(ctx, '#b8bec9')
        ellipse(ctx, sx * 30 + sw + 8, -8, 34, 16); shape(ctx, '#8d939e')
    rrect(ctx, -90, -350, 180, 240, 60); shape(ctx, '#c9cfd9')
    ctx.move_to(-90, -240); ctx.line_to(90, -240); fill(ctx, OUT); ctx.set_line_width(5); ctx.stroke()
    # marque-page géant
    ctx.save(); ctx.translate(95, -260); ctx.rotate(0.15 + math.sin(t * 3 + seed) * 0.05)
    rrect(ctx, -35, -420, 70, 420, 8); shape(ctx, BOOK_COLS[seed % 7])
    ctx.move_to(-35, -420); ctx.line_to(0, -380); ctx.line_to(35, -420); fill(ctx, '#ffffff'); ctx.fill()
    ctx.move_to(0, 0); ctx.curve_to(10, 40, -10, 70, 5, 110); fill(ctx, '#f5c542'); ctx.set_line_width(8); ctx.stroke()
    ctx.arc(5, 115, 12, 0, 2 * math.pi); shape(ctx, '#f5c542', lw=4)
    ctx.restore()
    ctx.arc(95, -250, 24, 0, 2 * math.pi); shape(ctx, '#b8bec9')
    # casque
    ctx.save(); ctx.translate(0, -440)
    rrect(ctx, -85, -95, 170, 190, 70); shape(ctx, '#c9cfd9')
    rrect(ctx, -60, -20, 120, 26, 10); shape(ctx, '#2a2a33', lw=4)
    for k in range(3):
        ctx.rectangle(-45 + k * 35, 20, 14, 50); fill(ctx, '#2a2a33'); ctx.fill()
    ctx.move_to(0, -95); ctx.curve_to(40, -170, 90, -150, 110, -110)
    ctx.curve_to(70, -130, 30, -120, 0, -95); shape(ctx, '#d8343f', lw=5)
    ctx.restore()
    ctx.restore()


# ===== S0 : à l'heure =====
def s0(ctx, t, d):
    library_bg(ctx, t)
    biblio(ctx, 760, 1000, 0.85, t, mood='happy', look=(-1, 0), face=-1)
    desk(ctx)
    p = ease(prog(t, 0.3, 1.5))
    sylvie(ctx, 180, FLOOR_Y + 40, 0.9, t, mood='happy', look=(1, 0), arm_up=0.35 * p)
    book(ctx, 330 + p * 180, 880 - p * 20, 0.45, '#3d6fb6', 'ROMAN', rot=-0.1, size=44)
    calendar(ctx, 790, 330, 0.8, "✓", "À L'HEURE", '#4f9a6b')
    pop_label(ctx, '0 PAGE CORNÉE', 330, 360, 50, prog(t, 4.0, 0.35), rot=-0.08)


# ===== S1 : un jour de retard =====
def s1(ctx, t, d):
    sky(ctx, '#fbe9d0', '#f6d7b0')
    # salon
    rrect(ctx, 650, 330, 320, 260, 16); shape(ctx, '#bfe6f5')
    ctx.move_to(810, 330); ctx.line_to(810, 590); ctx.move_to(650, 460); ctx.line_to(970, 460)
    fill(ctx, OUT); ctx.set_line_width(7); ctx.stroke()
    floor(ctx, FLOOR_Y, '#c7a27a', '#a8845d')
    flip = prog(t, 1.4, 0.5)
    lab = 'J+1' if flip > 0.5 else 'J'
    calendar(ctx, 300, 470, 0.95 * (1 + 0.15 * math.sin(flip * math.pi)), lab, 'RETOUR', '#d8343f')
    # table + livre de cuisine
    rrect(ctx, 520, 940, 480, 34, 10); shape(ctx, '#8a5a3c')
    for lx in (560, 950):
        rrect(ctx, lx - 14, 970, 28, 230, 8); shape(ctx, '#8a5a3c')
    book(ctx, 760, 860, 0.45, '#e07a5f', 'CUISINE', rot=0.05, size=40)
    sylvie(ctx, 280, FLOOR_Y + 40, 0.95, t, mood='shock' if t > 1.8 else 'normal', look=(1, 0))
    if t > 2.0:
        pop_label(ctx, '1 JOUR DE RETARD', W / 2, 200, 60, prog(t, 2.0, 0.3), col='#ffffff', bg='#d8343f')


# ===== S2 : lunettes + bouton rouge =====
def s2(ctx, t, d):
    library_bg(ctx, t)
    alarm = t > 3.6
    z = 1 + 0.35 * ease(prog(t, 0, 3.0))
    ctx.save(); ctx.translate(540, 700); ctx.scale(z, z); ctx.translate(-540, -700)
    slide = 40 * ease(prog(t, 0.3, 3.0))
    biblio(ctx, 540, 1150, 1.0, t, glasses=slide if slide > 0 else True, mood='angry' if t > 2 else 'normal',
           arm_up=0.0, look=(0, 0.3))
    ctx.restore()
    desk(ctx, 540, 1000, 820)
    press = ease(prog(t, 3.2, 0.3))
    bx, by = 820, 960
    rrect(ctx, bx - 90, by - 20, 180, 50, 12); shape(ctx, '#3a3a44')
    ellipse(ctx, bx, by - 30 + press * 20, 75, 40); shape(ctx, '#e02424')
    # doigt
    if t > 2.8:
        fy = by - 300 + ease(prog(t, 2.8, 0.4)) * 230
        rrect(ctx, bx - 22, fy - 160, 44, 160, 20); shape(ctx, '#e9b994')
    if alarm:
        a = 0.25 * (0.5 + 0.5 * math.sin(t * 14))
        ctx.set_source_rgba(1, 0, 0, a); ctx.paint()
        pop_label(ctx, 'ALERTE RETARD', W / 2, 160, 64, prog(t, 3.6, 0.3), col='#ffffff', bg='#d8343f')


# ===== S3 : chevaliers =====
def s3(ctx, t, d):
    sky(ctx, '#e6cfa8', '#c9a77c')
    floor(ctx, FLOOR_Y, '#a8744f', '#8a5a3c')
    op = ease(prog(t, 0.2, 1.4))
    # passage secret lumineux
    rrect(ctx, 250, 300, 580, 880, 20); fill(ctx, '#2a1f33'); ctx.fill()
    rays(ctx, W / 2, 700, t, col='#ffe08a', a=0.2 * op)
    for i in range(min(3, int((t - 0.8) / 0.5) + 1) if t > 0.8 else 0):
        st = 0.8 + i * 0.5
        p = prog(t, st, 2.0)
        x = 540 + (i - 1) * 250 * ease(p)
        y = FLOOR_Y + 40 + 0 * p
        s = 0.55 + 0.25 * ease(p)
        chevalier(ctx, x, y - 120 * (1 - ease(p)), s, t, walk=t * 1.6, seed=i)
    shelf(ctx, 250 - op * 260, 300, 290, 880, 2)
    shelf(ctx, 540 + op * 260, 300, 290, 880, 6)
    if t > 3.6:
        pop_label(ctx, 'HALTE !', W / 2, 220, 80, prog(t, 3.6, 0.3), col='#ffffff', bg='#d8343f')


# ===== S4 : tribunal des livres =====
def s4(ctx, t, d):
    sky(ctx, '#5a2f2f', '#8a4a3a')
    floor(ctx, FLOOR_Y, '#5e3b26', '#4a2e1e')
    # tribune du juge
    rrect(ctx, 600, 560, 440, 400, 20); shape(ctx, '#7a4b2e')
    # juge : un gros livre avec perruque
    jy = 420 + math.sin(t * 2) * 6
    ctx.save(); ctx.translate(820, jy)
    for k in range(5):
        ctx.arc(-110 + k * 55, -170, 45, 0, 2 * math.pi); shape(ctx, '#f4f4f8', lw=5)
    rrect(ctx, -140, -170, 280, 330, 20); shape(ctx, '#2f5d8a')
    rrect(ctx, -140, -170, 40, 330, 10); fill(ctx, '#000000', 0.2); ctx.fill()
    eyes(ctx, 10, -60, 40, 18, mood='angry', blink=blink_at(t, 9))
    fill(ctx, OUT); ctx.set_line_width(8)
    ctx.move_to(-40, -110); ctx.line_to(0, -95); ctx.move_to(60, -95); ctx.line_to(100, -110); ctx.stroke()
    mouth(ctx, 10, 20, 50, talk_amt(t, 0.3 < t < 2.0), 'sad')
    text(ctx, 'JUGE', 15, 120, 40, '#ffe066', font='Inter Display Black')
    ctx.restore()
    # marteau
    hit = abs(math.sin(min(t, 1.6) * 6)) if t < 1.6 else 0
    ctx.save(); ctx.translate(640, 560); ctx.rotate(-0.6 + hit * 0.7)
    rrect(ctx, -8, -120, 16, 120, 6); shape(ctx, '#a0663e')
    rrect(ctx, -45, -150, 90, 50, 12); shape(ctx, '#7a4b2e')
    ctx.restore()
    # Sylvie au pupitre avec le dictionnaire
    sylvie(ctx, 250, FLOOR_Y + 30, 0.85, t, mood='sad', talk=t > 2.2, look=(0, 0.6))
    rrect(ctx, 130, 1010, 260, 200, 10); shape(ctx, '#a0663e')
    book(ctx, 260, 1000, 0.5, '#d8343f', 'DICO', rot=-0.2, size=60)
    pop_label(ctx, 'DICTIONNAIRE : 2 400 PAGES', W / 2, 120, 46, prog(t, 1.2, 0.35), rot=-0.03)
    # public de pigeons
    if t > 3.5:
        for i in range(5):
            p = ease_out_back(prog(t, 3.5 + i * 0.15, 0.4))
            if p > 0:
                pigeon(ctx, 470 + i * 120, FLOOR_Y + 30, 1.0 * p, t, face=-1, seed=i, look=(-1, 0))


# ===== S5 : trois ans plus tard =====
def s5(ctx, t, d):
    library_bg(ctx, t)
    smile = t > 3.4
    biblio(ctx, 760, 1000, 0.85, t, mood='happy' if smile else 'normal', talk=4.0 < t < 6.0, look=(-1, 0), face=-1)
    desk(ctx)
    p = ease(prog(t, 1.2, 1.5))
    sylvie(ctx, 200, FLOOR_Y + 40, 0.9, t, old=True, mood='normal', look=(1, 0), arm_up=0.35 * p, walk=0)
    # toiles d'araignée
    fill(ctx, '#ffffff', 0.7); ctx.set_line_width(3)
    for k in range(5):
        ctx.move_to(90, 520); ctx.line_to(90 + math.cos(k * 0.4) * 120, 520 + math.sin(k * 0.4) * 120)
    ctx.stroke()
    book(ctx, 340 + p * 160, 880, 0.55, '#d8343f', 'DICO', rot=-0.1, size=56)
    # carton 3 ans plus tard
    q = 1 - prog(t, 1.0, 0.4)
    if q > 0:
        ctx.set_source_rgba(0, 0, 0, 0.85 * q); ctx.paint()
        text(ctx, 'TROIS ANS', W / 2, 780, 110, '#ffe066', font='Inter Display Black')
        text(ctx, 'PLUS TARD…', W / 2, 900, 80, '#ffffff', font='Inter Display Black')
    if t > 3.4:
        bubble(ctx, 650, 330, "Très bien. Deux euros d'amende.", size=54, tail=(0.3, 1), pop=prog(t, 3.4, 0.3), maxw=700)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
