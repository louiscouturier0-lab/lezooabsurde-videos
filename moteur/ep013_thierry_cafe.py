"""Épisode 13 : Thierry voulait juste un café."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep013-thierry-cafe'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def thierry(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#8a9bb0', legs='#3b3f52', hair='#7a5a40',
           hairstyle='bald', glasses=True, seed=2, **kw)
    # cravate
    ctx.save(); ctx.translate(x, y); ctx.scale(s * kw.get('face', 1), s)
    ctx.move_to(-14, -320); ctx.line_to(14, -320); ctx.line_to(20, -220); ctx.line_to(0, -195); ctx.line_to(-20, -220)
    ctx.close_path(); shape(ctx, '#d8343f', lw=4)
    ctx.restore()


def office(ctx, t, clock=True):
    sky(ctx, '#e6eef5', '#cdd9e4')
    for xx in range(-40, W, 260):
        rrect(ctx, xx, 120, 200, 260, 10); shape(ctx, '#bfe6f5', lw=5)
        ctx.move_to(xx + 100, 120); ctx.line_to(xx + 100, 380); fill(ctx, OUT); ctx.set_line_width(5); ctx.stroke()
    floor(ctx, FLOOR_Y, '#9aa0ad', '#7d8391')
    if clock:
        cx, cy = 880, 520
        ctx.arc(cx, cy, 70, 0, 2 * math.pi); shape(ctx, '#ffffff')
        fill(ctx, OUT); ctx.set_line_width(8); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        ctx.move_to(cx, cy); ctx.line_to(cx, cy - 50); ctx.stroke()
        ctx.move_to(cx, cy); ctx.line_to(cx - 34, cy - 20); ctx.stroke()
        text(ctx, '10:00', cx, cy + 115, 40, OUT, font='Inter Display Black')
    # plante
    rrect(ctx, 960, 1040, 90, 140, 14); shape(ctx, '#c9824f')
    for a in (-0.6, -0.2, 0.2, 0.6):
        ctx.save(); ctx.translate(1005, 1040); ctx.rotate(a)
        ellipse(ctx, 0, -70, 22, 70); shape(ctx, '#4f9a6b', lw=4); ctx.restore()


def machine(ctx, x, y, s=1.0, t=0.0, screen=0.0, face=0.0, talk=False, cry=False, glasses=False, mood='normal'):
    """Machine à café. (x,y) = bas centre. screen 0..1 = écran allumé ; face 0..1 = yeux visibles."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -150, -620, 300, 620, 30); shape(ctx, '#5a4036')
    rrect(ctx, -120, -590, 240, 150, 20)
    if screen > 0:
        g = cairo.LinearGradient(0, -590, 0, -440)
        g.add_color_stop_rgba(0, 0.6, 0.95, 1, screen); g.add_color_stop_rgba(1, 0.3, 0.75, 0.95, screen)
        ctx.set_source(g); ctx.fill_preserve(); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
    else:
        shape(ctx, '#1f2630', lw=6)
    if face > 0:
        ctx.save(); ctx.translate(0, -515); ctx.scale(face, face)
        eyes(ctx, 0, -15, 45, 18, look=(0, 0), blink=blink_at(t, 9), mood=mood)
        mouth(ctx, 0, 35, 50, talk_amt(t, talk), 'happy')
        if glasses:
            fill(ctx, OUT); ctx.set_line_width(5)
            for sx in (-1, 1):
                ctx.arc(sx * 45, -15, 28, 0, 2 * math.pi); ctx.stroke()
        if cry:
            for sx in (-1, 1):
                ph = (t * 1.4 + (sx + 1) * 0.3) % 1
                ctx.arc(sx * 45, 10 + ph * 70, 8, 0, 2 * math.pi); fill(ctx, '#7cc7ff', 1 - ph); ctx.fill()
        ctx.restore()
    # boutons
    for k, c in enumerate(('#d8343f', '#f5c542', '#4f9a6b')):
        ctx.arc(-70 + k * 70, -390, 24, 0, 2 * math.pi); shape(ctx, c, lw=5)
    text(ctx, 'EXPRESSO', 0, -330, 30, '#ffe9b0', font='Inter Display Black')
    # fente pièce
    rrect(ctx, 95, -300, 14, 50, 6); shape(ctx, '#222222', lw=3)
    # niche gobelet
    rrect(ctx, -90, -260, 180, 200, 16); shape(ctx, '#2b1f1a')
    ctx.restore()


def cup(ctx, x, y, s=1.0, steam=0.0, t=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-40, -100); ctx.line_to(40, -100); ctx.line_to(30, 0); ctx.line_to(-30, 0); ctx.close_path()
    shape(ctx, '#ffffff', lw=5)
    if steam > 0:
        fill(ctx, '#ffffff', 0.7 * steam); ctx.set_line_width(8)
        for k in (-15, 15):
            ctx.move_to(k, -110)
            for j in range(4):
                ctx.line_to(k + math.sin(t * 4 + j + k) * 10, -110 - j * 25)
            ctx.stroke()
    ctx.restore()


def copier(ctx, x, y, s=1.0, t=0.0, cry=False):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -170, -300, 340, 300, 24); shape(ctx, '#dfe3ea')
    rrect(ctx, -190, -340, 380, 60, 18); shape(ctx, '#b8bfcb')
    rrect(ctx, 60, -250, 150, 30, 8); shape(ctx, '#ffffff', lw=4)
    eyes(ctx, -30, -180, 45, 16, mood='sad' if cry else 'normal', blink=blink_at(t, 11))
    fill(ctx, OUT); ctx.set_line_width(6)
    ctx.arc(-30, -90, 30, 1.2 * math.pi, 1.8 * math.pi); ctx.stroke()
    if cry:
        for sx in (-1, 1):
            for k in range(2):
                ph = (t * 1.5 + k * 0.5 + sx * 0.2) % 1
                ctx.arc(-30 + sx * 45, -165 + ph * 120, 9, 0, 2 * math.pi); fill(ctx, '#7cc7ff', 1 - ph); ctx.fill()
        # flaque
        ellipse(ctx, -30, 5, 160, 18); fill(ctx, '#7cc7ff', 0.6); ctx.fill()
    ctx.restore()


def icon_pop(ctx, x, y, label, p, draw):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); k = ease_out_back(p); ctx.scale(k, k)
    ctx.arc(0, 0, 80, 0, 2 * math.pi); shape(ctx, '#fff3d6')
    draw(ctx)
    text(ctx, label, 0, 130, 38, OUT, font='Inter Display Black')
    ctx.restore()


# ============ s0 : la routine ============
def s0(ctx, t, d):
    office(ctx, t)
    machine(ctx, 760, FLOOR_Y, s=0.85, t=t)
    x = -150 + ease(prog(t, 0, 2.5)) * 520
    thierry(ctx, x, FLOOR_Y + 20, s=0.9, t=t, walk=t * 1.8 if t < 2.5 else 0, mood='happy', look=(1, 0))

    def gob(c):
        ctx.move_to(-25, -40); ctx.line_to(25, -40); ctx.line_to(18, 35); ctx.line_to(-18, 35); ctx.close_path()
        shape(c, '#ffffff', lw=5)

    def sucre(c):
        rrect(c, -30, -30, 60, 60, 8); shape(c, '#ffffff', lw=5)

    def touil(c):
        rrect(c, -8, -50, 16, 100, 8); shape(c, '#c98b55', lw=4)
    for i, (lab, fn) in enumerate((('Gobelet', gob), ('Sucre', sucre), ('Touillette', touil))):
        icon_pop(ctx, 180 + i * 260, 270, lab, prog(t, 2.6 + i * 0.8, 0.35), fn)


# ============ s1 : la machine ne bouge pas ============
def s1(ctx, t, d):
    office(ctx, t)
    machine(ctx, 700, FLOOR_Y, s=0.95, t=t)
    thierry(ctx, 330, FLOOR_Y + 20, s=0.95, t=t, look=(1, 0), arms='point' if t < 2.5 else 'down',
            mood='normal' if t < 2.8 else 'shock')
    # pièce qui vole vers la fente
    if t < 1.2:
        p = prog(t, 0.1, 1.0)
        cx = 420 + p * (790 - 420); cy = 720 - math.sin(p * math.pi) * 200 + p * 80
        ellipse(ctx, cx, cy, 26 * (1 - 0.6 * abs(math.sin(t * 12))), 26); shape(ctx, '#f5c542', lw=5)
    if 1.6 < t < 2.2:
        ctx.arc(700 - 0.95 * 0, FLOOR_Y - 0.95 * 390, 40, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.6); ctx.fill()
    if t > 2.6:
        n = int((t - 2.6) * 2.5) % 4
        bubble(ctx, 720, 330, '.' * max(1, n) if n else '...', size=80, tail=(0, 1), pop=prog(t, 2.6, 0.3))


# ============ s2 : l'écran parle ============
def s2(ctx, t, d):
    office(ctx, t, clock=False)
    a = 0.4 * ease(prog(t, 0, 0.6))
    ctx.set_source_rgba(0.05, 0.05, 0.15, a); ctx.paint()
    rays(ctx, 640, 760, t, col='#9fe6ff', a=0.12 * ease(prog(t, 0, 0.8)))
    machine(ctx, 680, FLOOR_Y, s=1.0, t=t, screen=ease(prog(t, 0.1, 0.4)), face=ease_out_back(prog(t, 0.4, 0.4)),
            talk=(0.4 < t < d - 0.6))
    thierry(ctx, 280, FLOOR_Y + 20, s=0.95, t=t, look=(1, -0.5), mood='shock')
    if t < 3.0:
        bubble(ctx, 640, 260, "Pourquoi veux-tu un café, Thierry ?", size=50, tail=(0.1, 1),
               pop=prog(t, 0.5, 0.3), maxw=640)
    else:
        bubble(ctx, 640, 260, "Qu'est-ce qui te manque vraiment ?", size=50, tail=(0.1, 1),
               pop=prog(t, 3.0, 0.3), maxw=640)


# ============ s3 : séance ============
def s3(ctx, t, d):
    sky(ctx, '#f3e2d2', '#e6c9ae')
    floor(ctx, FLOOR_Y, '#8a5a3c', '#6d4430')
    # tapis
    ellipse(ctx, 420, FLOOR_Y + 80, 380, 60); fill(ctx, '#b5523b', 0.8); ctx.fill()
    # divan
    rrect(ctx, 80, 900, 640, 130, 50); shape(ctx, '#7b2d3b')
    rrect(ctx, 80, 1000, 640, 90, 30); shape(ctx, '#6a2330')
    rrect(ctx, 60, 840, 120, 220, 50); shape(ctx, '#7b2d3b')
    # Thierry allongé
    ctx.save(); ctx.translate(470, 960); ctx.rotate(-math.pi / 2 + 0.08)
    thierry(ctx, 0, 0, s=0.75, t=t, mood='sad', talk=(t < 2.5), cry=t > 2.0, look=(0, 0))
    ctx.restore()
    machine(ctx, 760, FLOOR_Y, s=0.75, t=t, screen=1, face=1, talk=(t < 2.5), glasses=True)
    # carnet de la machine
    rrect(ctx, 560, 840, 80, 110, 8); shape(ctx, '#ffffff', lw=4)
    if t > 0.5:
        bubble(ctx, 640, 330, "Parle-moi de ton enfance.", size=46, tail=(0.3, 1), pop=prog(t, 0.3, 0.3), maxw=460)
    # photocopieuse qui pleure
    p = ease(prog(t, 2.8, 0.6))
    if p > 0:
        copier(ctx, 960 + 400 * (1 - p), FLOOR_Y + 40, s=0.55, t=t, cry=True)
        if t > 3.6:
            bubble(ctx, 900, 640, "Snif…", size=56, tail=(0.3, 1), pop=prog(t, 3.6, 0.3))


# ============ s4 : la file, 50 € ============
def s4(ctx, t, d):
    office(ctx, t, clock=False)
    machine(ctx, 210, FLOOR_Y, s=0.8, t=t, screen=1, face=1, glasses=True, talk=(t % 2 < 1))
    # panneau tarif
    p = ease_out_back(prog(t, 0.6, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(640, 360); ctx.rotate(-0.05); ctx.scale(p, p)
        rrect(ctx, -240, -100, 480, 200, 20); shape(ctx, '#fff3d6')
        text(ctx, 'CONSULTATION', 0, -25, 52, OUT, font='Inter Display Black')
        text(ctx, '50 € la séance', 0, 50, 50, '#d8343f', font='Inter Display Black')
        ctx.restore()
    cols = ['#4f9a6b', '#e0a43a', '#7b5cc4', '#2f9fb0', '#c0516b', '#5a6b8a']
    hairs = ['#333333', '#a0522d', '#e0c060', '#1d1d1d', '#777777', '#5b3a26']
    styles = ['short', 'long', 'curly', 'bald', 'bun', 'short']
    for i in range(6):
        x = 400 + i * 120 + max(0, 2.0 - t) * 80 * (i + 1)
        person(ctx, x, FLOOR_Y + 30 + (i % 2) * 15, s=0.55, t=t + i, top=cols[i], hair=hairs[i],
               hairstyle=styles[i], look=(-1, 0), seed=i, face=-1, mood='sad' if i % 3 == 0 else 'normal',
               cry=(i % 3 == 0), skirt=(i in (1, 4)))
    # ticket
    ctx.save(); ctx.translate(330, 880); ctx.rotate(0.1)
    rrect(ctx, -60, -30, 120, 60, 8); shape(ctx, '#ffe066', lw=4)
    text(ctx, 'N° 47', 0, 14, 34, OUT, font='Inter Display Black')
    ctx.restore()


# ============ s5 : pas de café, mais le pardon ============
def s5(ctx, t, d):
    office(ctx, t, clock=False)
    machine(ctx, 820, FLOOR_Y, s=0.8, t=t, screen=1, face=1, glasses=True)
    thierry(ctx, 380, FLOOR_Y + 20, s=0.95, t=t, mood='happy', look=(0, -0.5), arms='hold')
    cup(ctx, 380 + 0.95 * 70, FLOOR_Y + 20 - 0.95 * 160, s=0.7)
    text(ctx, 'vide', 380 + 0.95 * 70, FLOOR_Y - 120, 30, OUT, font='Inter Display Black')
    # bulle pensée : le vélo + le frère
    p = ease_out_back(prog(t, 1.5, 0.4))
    if p > 0:
        for k, (bx, by, r) in enumerate(((470, 560, 18), (520, 500, 26))):
            ctx.arc(bx, by, r * p, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=5)
        ctx.save(); ctx.translate(620, 340); ctx.scale(p, p)
        ellipse(ctx, 0, 0, 300, 150); shape(ctx, '#ffffff')
        # vélo
        fill(ctx, OUT); ctx.set_line_width(8)
        for wx in (-90, 90):
            ctx.arc(wx, 40, 50, 0, 2 * math.pi); ctx.stroke()
        ctx.move_to(-90, 40); ctx.line_to(-20, -40); ctx.line_to(60, -40); ctx.line_to(90, 40); ctx.stroke()
        ctx.move_to(-20, -40); ctx.line_to(0, 40); ctx.line_to(60, -40); ctx.stroke()
        # coeur
        ctx.save(); ctx.translate(200, -60); ctx.scale(0.9 + 0.1 * math.sin(t * 6), 0.9 + 0.1 * math.sin(t * 6))
        ctx.move_to(0, 20); ctx.curve_to(-50, -20, -20, -55, 0, -25); ctx.curve_to(20, -55, 50, -20, 0, 20)
        shape(ctx, '#d8343f', lw=4); ctx.restore()
        ctx.restore()
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
