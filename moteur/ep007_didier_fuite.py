"""Épisode 7 : Didier et la fuite sous l'évier."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_ep05_07 import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep007-didier-fuite'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def didier(ctx, x, y, s=1.0, t=0.0, **kw):
    personne(ctx, x, y, s, t, hair='short', hair_col='#2b2b33', top='#2e8b7a', pants='#3b3f55',
             skin='#e8b48e', glasses=True, seed=3, **kw)


def plombier(ctx, x, y, s=1.0, t=0.0, **kw):
    personne(ctx, x, y, s, t, hair='short', hair_col='#6b4a2e', top='#2f5d8a', pants='#2f5d8a',
             skin='#f1c09a', mustache=True, cap='#d8343f', seed=8, apron='#3d6fb6', **kw)


def kitchen(ctx, t, door=False):
    sky(ctx, '#e9f3ea', '#d4e8d6')
    # carrelage
    fill(ctx, '#ffffff', 0.6); ctx.set_line_width(3)
    for yy in range(300, FLOOR_Y, 80):
        ctx.move_to(0, yy); ctx.line_to(W, yy); ctx.stroke()
    for xx in range(0, W, 80):
        ctx.move_to(xx, 300); ctx.line_to(xx, 800); ctx.stroke()
    # fenêtre
    rrect(ctx, 120, 330, 300, 260, 14); shape(ctx, '#bfe6f5')
    ctx.move_to(270, 330); ctx.line_to(270, 590); fill(ctx, OUT); ctx.set_line_width(7); ctx.stroke()
    floor(ctx, FLOOR_Y, '#d9c6a5', '#bfa983')
    if door:
        rrect(ctx, 820, 470, 230, 710, 12); shape(ctx, '#7a4b2e')
        rrect(ctx, 840, 490, 190, 690, 8); fill(ctx, '#2a1f1a'); ctx.fill()
        rrect(ctx, 830, 400, 210, 60, 12); shape(ctx, '#ffffff')
        text(ctx, 'COULOIR', 935, 445, 38, OUT, font='Inter Display Black')


def evier(ctx, x=560, y=FLOOR_Y, open_door=True, drop_t=None, t=0.0):
    # meuble
    rrect(ctx, x - 260, y - 460, 520, 460, 16); shape(ctx, '#f0e2c8')
    rrect(ctx, x - 280, y - 490, 560, 50, 14); shape(ctx, '#c9cbd6')
    # robinet
    rrect(ctx, x - 12, y - 600, 24, 120, 10); shape(ctx, '#c9cbd6')
    ctx.move_to(x, y - 590); ctx.curve_to(x + 10, y - 650, x + 90, y - 650, x + 95, y - 580)
    fill(ctx, OUT); ctx.set_line_width(30); ctx.stroke_preserve(); fill(ctx, '#c9cbd6'); ctx.set_line_width(18); ctx.stroke()
    if open_door:
        rrect(ctx, x - 230, y - 420, 460, 400, 10); fill(ctx, '#3a2f2a'); ctx.fill()
        # siphon
        ctx.move_to(x, y - 440); ctx.line_to(x, y - 300); ctx.curve_to(x, y - 200, x + 120, y - 200, x + 120, y - 300)
        ctx.line_to(x + 120, y - 330); ctx.line_to(x + 230, y - 330)
        fill(ctx, OUT); ctx.set_line_width(46); ctx.stroke_preserve(); fill(ctx, '#d9dbe4'); ctx.set_line_width(32); ctx.stroke()
        rrect(ctx, x - 28, y - 330, 56, 40, 8); shape(ctx, '#b8bec9')  # écrou
    else:
        for sx in (-1, 1):
            rrect(ctx, x + sx * 125 - 105, y - 420, 210, 400, 10); shape(ctx, '#e6d3b0')
    # seau
    rrect(ctx, x - 70, y - 120, 140, 120, 16); shape(ctx, '#3d8fd6')


def drop(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(0, -30); ctx.curve_to(18, 0, 18, 18, 0, 22); ctx.curve_to(-18, 18, -18, 0, 0, -30)
    shape(ctx, '#7fcaff', lw=4); ctx.restore()


def dauphin(ctx, x, y, s=1.0, rot=0.0, t=0.0, face=1):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s * face, s)
    ctx.move_to(-150, 0); ctx.curve_to(-100, -70, 80, -80, 150, -10)
    ctx.curve_to(175, -5, 200, 5, 200, 15); ctx.curve_to(170, 20, 150, 20, 130, 25)
    ctx.curve_to(60, 50, -90, 40, -150, 0); ctx.close_path(); shape(ctx, '#6fa8dc')
    ctx.move_to(0, -60); ctx.line_to(-30, -120); ctx.line_to(40, -65); ctx.close_path(); shape(ctx, '#5a92c6', lw=5)
    ctx.move_to(-150, 0); ctx.line_to(-210, -50); ctx.line_to(-190, 0); ctx.line_to(-210, 50); ctx.close_path(); shape(ctx, '#5a92c6', lw=5)
    ctx.arc(110, -25, 9, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ctx.arc(113, -28, 3, 0, 2 * math.pi); fill(ctx, '#ffffff'); ctx.fill()
    ctx.move_to(140, 12); ctx.curve_to(160, 20, 180, 18, 195, 12); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
    ctx.restore()


def baleine(ctx, x, y, s=1.0, t=0.0, spout=True):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if spout:
        h = 120 + 30 * math.sin(t * 6)
        for k in (-1, 0, 1):
            ctx.move_to(60, -140); ctx.curve_to(60 + k * 20, -140 - h * 0.6, 60 + k * 70, -140 - h, 60 + k * 90, -140 - h * 0.8)
            fill(ctx, '#bfe6ff'); ctx.set_line_width(14); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke()
    ctx.move_to(-260, 0); ctx.curve_to(-260, -200, 260, -200, 280, 0); ctx.close_path(); shape(ctx, '#3f5f8f')
    ctx.move_to(-250, -20); ctx.curve_to(-330, -120, -360, -60, -380, -140)
    ctx.curve_to(-330, -110, -300, -100, -250, -60); shape(ctx, '#3f5f8f', lw=6)
    ctx.arc(160, -70, 12, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ctx.move_to(170, -30); ctx.curve_to(210, -20, 240, -25, 265, -40); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
    ctx.restore()


def bateau(ctx, x, y, s=1.0, t=0.0, talk=False, point=False):
    ctx.save(); ctx.translate(x, y); ctx.rotate(math.sin(t * 2.5) * 0.05); ctx.scale(s, s)
    # mât + voile
    rrect(ctx, -8, -420, 16, 340, 6); shape(ctx, '#7a4b2e')
    ctx.move_to(12, -400); ctx.line_to(180, -150); ctx.line_to(12, -150); ctx.close_path(); shape(ctx, '#ffffff')
    # capitaine
    ctx.save(); ctx.translate(-90, -40); ctx.scale(0.55, 0.55)
    personne(ctx, 0, 0, 1.0, t, hair='short', hair_col='#e8e8ee', top='#1f3c6b', skin='#f1c09a',
             mustache=True, cap='#1f3c6b', seed=6, talk=talk, look=(1, 0), arm_up=0.5 if point else 0)
    # barbe
    ctx.arc(0, -370, 70, 0.1 * math.pi, 0.9 * math.pi); fill(ctx, '#e8e8ee'); ctx.fill()
    ctx.restore()
    # coque
    ctx.move_to(-230, -100); ctx.line_to(230, -100); ctx.line_to(170, 20); ctx.line_to(-170, 20); ctx.close_path()
    shape(ctx, '#d8343f')
    ctx.rectangle(-220, -80, 440, 18); fill(ctx, '#ffffff'); ctx.fill()
    text(ctx, 'LA MOULE', 0, -25, 40, '#ffffff', font='Inter Display Black')
    ctx.restore()


def water(ctx, level, t, col='#3b8fd9', a=0.75):
    ctx.move_to(0, level)
    for x in range(0, W + 41, 40):
        ctx.line_to(x, level + 14 * math.sin(x / 70 + t * 3))
    ctx.line_to(W, H); ctx.line_to(0, H); ctx.close_path()
    fill(ctx, col, a); ctx.fill_preserve()
    fill(ctx, '#ffffff', 0.8); ctx.set_line_width(6); ctx.stroke()


# ===== S0 : la petite fuite =====
def s0(ctx, t, d):
    kitchen(ctx, t)
    evier(ctx, 600)
    ph = t % 2.0
    if ph < 0.8:
        drop(ctx, 600, FLOOR_Y - 240 + ph * 130, 0.9)
    didier(ctx, 190, FLOOR_Y + 40, 0.9, t, mood='normal', look=(1, 0.5))
    pop_label(ctx, '1 GOUTTE / 10 S', 600, 360, 56, prog(t, 1.8, 0.35))
    pop_label(ctx, 'RIEN DE GRAVE', 330, 220, 48, prog(t, 4.6, 0.35), col='#7dff8a', rot=0.05)


# ===== S1 : la clé à molette =====
def s1(ctx, t, d):
    kitchen(ctx, t)
    rays(ctx, 420, 750, t, a=0.18 * ease(prog(t, 0.2, 0.8)))
    evier(ctx, 800)
    up = ease_out_back(prog(t, 0.3, 0.6))
    didier(ctx, 380, FLOOR_Y + 40, 1.05, t, mood='proud', look=(0, -0.4), arm_up=0.9 * up)
    # clé à molette tenue en l'air
    ctx.save(); ctx.translate(380 + 78 * 1.05 + 80 * up, FLOOR_Y + 40 - 1.05 * 300 - 120 * up - 60)
    ctx.rotate(-0.5)
    rrect(ctx, -16, 0, 32, 200, 12); shape(ctx, '#b8bec9')
    ctx.arc(0, 0, 45, math.pi * 0.15, math.pi * 1.85); shape(ctx, '#b8bec9')
    ctx.restore()
    p = prog(t, 2.6, 0.35)
    if p > 0:
        ctx.save(); ctx.translate(800, 380); ctx.rotate(0.08); k = ease_out_back(p); ctx.scale(k, k)
        ctx.arc(0, 0, 130, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=16, outline='#d8343f')
        ctx.save(); ctx.scale(0.28, 0.28); plombier(ctx, 0, 330, 1.0, t); ctx.restore()
        ctx.move_to(-92, -92); ctx.line_to(92, 92); fill(ctx, '#d8343f'); ctx.set_line_width(20); ctx.stroke()
        ctx.restore()
        pop_label(ctx, 'SANS PLOMBIER', 800, 590, 46, p)


# ===== S2 : l'écrou et le dauphin =====
def s2(ctx, t, d):
    kitchen(ctx, t)
    ex = 560
    evier(ctx, ex)
    turning = t < 1.6
    didier(ctx, 170, FLOOR_Y + 40, 0.9, t, mood='shock' if t > 2.4 else 'normal', look=(1, 0.3),
           arm_up=0.35 + (0.15 * math.sin(t * 14) if turning else 0))
    if turning:
        pop_label(ctx, 'CRIC CRIC', 360, 560, 50, prog(t, 0.1, 0.3), rot=-0.1 + 0.05 * math.sin(t * 10))
    if 1.6 < t < 2.6:
        pop_label(ctx, 'PLUS DE GOUTTE ✓', ex, 380, 54, prog(t, 1.6, 0.3), col='#7dff8a')
    p = prog(t, 2.4, 1.6)
    if p > 0:
        # le dauphin jaillit du siphon en arc
        x = ex + 120 + 220 * p
        y = FLOOR_Y - 330 - math.sin(p * math.pi) * 520
        dauphin(ctx, x, y, 0.9, rot=-1.1 + p * 2.0, t=t)
        for i in range(8):
            a = i * 0.8 + t * 4
            drop(ctx, ex + 120 + math.cos(a) * 80 * p, FLOOR_Y - 330 - abs(math.sin(a)) * 160 * p, 0.6)
    if t > 4.2:
        dauphin(ctx, 860, 520 + math.sin(t * 3) * 20, 0.8, rot=0.3, t=t)


# ===== S3 : dauphins, baleine, bateau =====
def s3(ctx, t, d):
    kitchen(ctx, t)
    evier(ctx, 560, open_door=False)
    level = FLOOR_Y - 120 - 420 * ease(prog(t, 0, 2.5))
    # baleine
    pw = ease_out_back(prog(t, 2.2, 0.8))
    if pw > 0:
        baleine(ctx, 360, level + 30, 1.05 * pw, t)
    water(ctx, level, t)
    for i in range(3):
        st = 0.3 + i * 0.5
        ph = ((t - st) % 2.2) / 2.2 if t > st else -1
        if ph >= 0:
            x = 150 + i * 330 + ph * 200
            y = level + 40 - math.sin(ph * math.pi) * 300
            dauphin(ctx, x, y, 0.6, rot=-1.0 + ph * 2.0, t=t)
    pb = ease(prog(t, 4.0, 1.5))
    if pb > 0:
        bateau(ctx, 1300 - pb * 520, level + 30, 0.75, t)
    labels = [('×3', 0.6, 230, 230), ('BALEINE', 2.4, 800, 230), ('BATEAU', 4.4, 540, 330)]
    for s_, st, x, y in labels:
        pop_label(ctx, s_, x, y, 54, prog(t, st, 0.3))


# ===== S4 : la direction de la Bretagne =====
def s4(ctx, t, d):
    kitchen(ctx, t, door=True)
    level = FLOOR_Y - 540
    # Didier perché sur le plan de travail (on ne voit que le haut)
    didier(ctx, 230, level + 230, 0.8, t, mood='normal', look=(1, 0), arm_up=0.9 if t > 2.6 else 0.0,
           talk=False)
    water(ctx, level, t)
    bx = 600 + ease(prog(t, 3.6, 2.5)) * 330
    bateau(ctx, bx, level + 40, 0.8, t, talk=t < 2.6)
    if t < 2.6:
        bubble(ctx, 640, 230, "La Bretagne, s'il vous plaît ?", size=50, tail=(0.1, 1), pop=prog(t, 0.2, 0.3), maxw=640)
    else:
        bubble(ctx, 330, 230, "Au fond du couloir.", size=54, tail=(-0.4, 1), pop=prog(t, 2.6, 0.3))
        # flèche vers la porte
        q = max(ease(prog(t, 2.8, 0.4)), 0.01)
        ctx.save(); ctx.translate(640, 470); ctx.scale(q, q)
        ctx.move_to(-90, -20); ctx.line_to(30, -20); ctx.line_to(30, -55); ctx.line_to(100, 0)
        ctx.line_to(30, 55); ctx.line_to(30, 20); ctx.line_to(-90, 20); ctx.close_path(); shape(ctx, '#f5c542')
        ctx.restore()


# ===== S5 : le plombier =====
def s5(ctx, t, d):
    kitchen(ctx, t, door=False)
    level = FLOOR_Y - 330
    # porte d'entrée à droite où se tient le plombier
    rrect(ctx, 760, 420, 280, 760, 12); shape(ctx, '#7a4b2e')
    rrect(ctx, 780, 440, 240, 740, 8); fill(ctx, '#fff3d6'); ctx.fill()
    plombier(ctx, 900, level - 10, 0.85, t, mood='normal', talk=2.6 < t < 6.5, look=(-1, 0.3), face=-1)
    # baleine qui souffle au loin
    ctx.save(); ctx.translate(260, level + 40)
    ctx.move_to(0, 0); ctx.curve_to(-40, -90, -100, -110, -130, -70); ctx.curve_to(-90, -60, -50, -40, -20, 0)
    shape(ctx, '#3f5f8f', lw=6)
    ctx.move_to(0, 0); ctx.curve_to(40, -90, 100, -110, 130, -70); ctx.curve_to(90, -60, 50, -40, 20, 0)
    shape(ctx, '#3f5f8f', lw=6)
    ctx.restore()
    water(ctx, level, t, col='#2f7fd0', a=0.85)
    dauphin(ctx, 500 + math.sin(t) * 40, level - 40 - abs(math.sin(t * 2)) * 120, 0.55, rot=math.sin(t * 2) * 0.5, t=t)
    if t > 2.6:
        bubble(ctx, 560, 260, "Ah oui. Ça, c'est le joint.", size=56, tail=(0.6, 1), pop=prog(t, 2.6, 0.3), maxw=700)
    else:
        pop_label(ctx, 'LE PLOMBIER', 900, 300, 50, prog(t, 0.3, 0.35))
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
