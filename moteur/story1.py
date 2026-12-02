"""Épisode 1 : Gérard et la baguette Martine."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *

LINES = [
    "Tous les matins à sept heures, Gérard achète une baguette. Même boulangerie. Même baguette. Depuis vingt-trois ans.",
    "Mais ce matin-là, la boulangère lui annonce qu'il n'y a plus de baguette. Ni de tradition.",
    "Gérard demande quand il y en aura. La boulangère regarde le four, très sérieuse. Quand le pain l'aura décidé.",
    "Le four s'ouvre. Une baguette en sort. Elle porte une couronne. Elle s'appelle Martine. Et à partir d'aujourd'hui, c'est elle qui dirige le quartier.",
    "Martine nomme Gérard Premier ministre. Sa première mission : interdire les biscottes.",
    "Le soir, sa femme lui demande s'il a pris le pain. Gérard répond : non. Mais j'ai un ministère.",
]
VDUR = [6.609, 4.911, 6.609, 8.751, 5.068, 6.348]
HOOK = "Gérard voulait juste acheter une baguette…"

FLOOR_Y = 1180

# ---------- décor boulangerie (intérieur) ----------
def bakery_inside(ctx, t, shelves_empty=True, oven_glow=0.0, oven_open=0.0):
    sky(ctx, '#f7e3c4', '#efcf9f')
    # carrelage mur
    fill(ctx, '#e8c48f', 0.5); ctx.set_line_width(3)
    for yy in range(300, FLOOR_Y, 90):
        ctx.move_to(0, yy); ctx.line_to(W, yy); ctx.stroke()
    floor(ctx, FLOOR_Y, '#8a5a3c', '#6d4430')
    for xx in range(-200, W + 200, 160):
        ctx.move_to(xx, FLOOR_Y); ctx.line_to(xx + (xx - W / 2) * 0.6, H)
        fill(ctx, '#6d4430', 0.6); ctx.set_line_width(4); ctx.stroke()
    # four à gauche
    ox, oy = 90, 470
    rrect(ctx, ox, oy, 360, 460, 30); shape(ctx, '#7d7f8c')
    rrect(ctx, ox + 40, oy + 120, 280, 220, 110); shape(ctx, '#3b3540')
    if oven_glow > 0:
        g = cairo.RadialGradient(ox + 180, oy + 230, 10, ox + 180, oy + 230, 160)
        g.add_color_stop_rgba(0, 1, 0.75, 0.3, oven_glow); g.add_color_stop_rgba(1, 1, 0.4, 0.1, 0)
        rrect(ctx, ox + 44, oy + 124, 272, 212, 106); ctx.set_source(g); ctx.fill()
    if oven_open > 0:
        ctx.save(); ctx.translate(ox + 40, oy + 340)
        ctx.scale(1, 1 - oven_open * 0.9)
        rrect(ctx, 0, -220, 280, 220, 30); shape(ctx, '#9a9caa')
        ctx.restore()
    else:
        rrect(ctx, ox + 60, oy + 140, 240, 180, 90); fill(ctx, '#ffffff', 0.12); ctx.fill()
    rrect(ctx, ox + 120, oy + 360, 120, 24, 12); shape(ctx, '#c9cbd6', lw=5)
    text(ctx, 'FOUR', ox + 180, oy + 80, 50, '#ffffff', font='Inter Display Black')
    # étagères à droite
    for k, yy in enumerate((520, 700)):
        rrect(ctx, 560, yy, 450, 26, 8); shape(ctx, '#8a5a3c', lw=5)
        if shelves_empty:
            rrect(ctx, 640 + k * 90, yy - 70, 200, 60, 10); shape(ctx, '#fffaf0', lw=4)
            text(ctx, 'VIDE', 740 + k * 90, yy - 28, 34, '#d8343f', font='Inter Display Black')
    # comptoir
    rrect(ctx, 480, 900, 620, 320, 20); shape(ctx, '#c98b55')
    rrect(ctx, 460, 880, 660, 50, 16); shape(ctx, '#e3b07a')

# ================= SCÈNE 0 : la rue, routine =================
def s0(ctx, t, d):
    sky(ctx, '#8fd3ff', '#ffe7b8')
    sun(ctx, 860, 330, 90)
    cloud(ctx, 200 + t * 15, 340, 1.0); cloud(ctx, 700 - t * 10, 470, 0.7)
    floor(ctx, FLOOR_Y, '#b8b0a6', '#8f877d')
    # trottoir pavés
    fill(ctx, '#9f978d'); ctx.set_line_width(4)
    for xx in range(0, W, 120):
        ctx.move_to(xx, FLOOR_Y + 10); ctx.line_to(xx - 60, H); ctx.stroke()
    # façade boulangerie
    bx = 380
    rrect(ctx, bx, 420, 680, 770, 10); shape(ctx, '#f3e0c0')
    rrect(ctx, bx - 20, 420, 720, 130, 14); shape(ctx, '#2f5d8a')
    text(ctx, 'BOULANGERIE', bx + 340, 510, 66, '#ffe9b0', font='Inter Display Black')
    # store rayé
    for k in range(8):
        ctx.move_to(bx - 20 + k * 90, 550); ctx.line_to(bx + 70 + k * 90, 550)
        ctx.line_to(bx + 60 + k * 90, 640); ctx.line_to(bx - 10 + k * 90, 640); ctx.close_path()
        shape(ctx, '#d8343f' if k % 2 == 0 else '#ffffff', lw=4)
    # vitrine avec baguettes
    rrect(ctx, bx + 40, 700, 330, 330, 16); shape(ctx, '#bfe6f5')
    for k in range(4):
        baguette(ctx, bx + 110 + k * 65, 900, s=0.3, rot=0.2, face=False)
    # porte
    rrect(ctx, bx + 430, 700, 200, 490, 16); shape(ctx, '#7a4b2e')
    ctx.arc(bx + 600, 960, 12, 0, 2 * math.pi); shape(ctx, '#f0d36b', lw=4)
    # horloge 7:00
    cx, cy = bx + 530, 300
    ctx.arc(cx, cy, 80, 0, 2 * math.pi); shape(ctx, '#ffffff')
    fill(ctx, OUT); ctx.set_line_width(9); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.move_to(cx, cy); ctx.line_to(cx, cy - 58); ctx.stroke()
    ang = math.radians(210)
    ctx.move_to(cx, cy); ctx.line_to(cx + math.sin(ang) * -40, cy + math.cos(ang) * 40); ctx.stroke()
    ctx.move_to(cx, cy + 80); ctx.line_to(cx, 420); ctx.set_line_width(10); ctx.stroke()
    # compteur 23 ans
    p = prog(t, 4.6, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(250, 760); ctx.rotate(-0.12); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -190, -80, 380, 160, 30); shape(ctx, '#ffe066')
        text(ctx, '23 ANS', 0, 10, 80, OUT, font='Inter Display Black')
        text(ctx, 'sans exception', 0, 58, 34, OUT)
        ctx.restore()
    # Gérard marche vers la porte
    x = -150 + ease(prog(t, 0, 4.2)) * 820
    walking = t < 4.2
    gerard(ctx, x, FLOOR_Y + 20, s=0.95, t=t, walk=t * 1.8 if walking else 0, mood='happy')

# ================= SCÈNE 1 : plus de baguette =================
def s1(ctx, t, d):
    bakery_inside(ctx, t)
    boulangere(ctx, 800, 960, s=0.9, t=t, talk=(0.3 < t < 3.6), mood='normal', look=(-1, 0))
    rrect(ctx, 480, 900, 620, 320, 20); shape(ctx, '#c98b55')
    rrect(ctx, 460, 880, 660, 50, 16); shape(ctx, '#e3b07a')
    shocked = t > 2.0
    gerard(ctx, 300, FLOOR_Y + 30, s=1.0, t=t, mood='shock' if shocked else 'normal', look=(1, 0))
    # goutte de sueur
    if t > 3.2:
        p = prog(t, 3.2, 1.5)
        ctx.save(); ctx.translate(400, 640 + p * 60)
        ctx.move_to(0, -30); ctx.curve_to(18, 0, 18, 18, 0, 22); ctx.curve_to(-18, 18, -18, 0, 0, -30)
        shape(ctx, '#8fd3ff', lw=4); ctx.restore()
    bubble(ctx, 760, 400, "Plus de baguette." if t < 2.9 else "Ni de tradition.", size=60,
           tail=(0.2, 1), pop=prog(t, 0.3, 0.3))

# ================= SCÈNE 2 : quand le pain l'aura décidé =================
def s2(ctx, t, d):
    z = 1 + 0.25 * ease(prog(t, 2.5, 4.0))
    ctx.save(); ctx.translate(270, 700); ctx.scale(z, z); ctx.translate(-270, -700)
    bakery_inside(ctx, t, oven_glow=0.25 + 0.5 * ease(prog(t, 3, 3)) + 0.1 * math.sin(t * 6))
    turn = 1.0 if t > 2.4 else 0.0
    boulangere(ctx, 800, 960, s=0.9, t=t, turn=turn, mood='normal', talk=False)
    rrect(ctx, 480, 900, 620, 320, 20); shape(ctx, '#c98b55')
    rrect(ctx, 460, 880, 660, 50, 16); shape(ctx, '#e3b07a')
    gerard(ctx, 300, FLOOR_Y + 30, s=1.0, t=t, mood='normal', talk=(t < 2.2), look=(1, -0.5))
    ctx.restore()
    if t < 2.4:
        bubble(ctx, 360, 380, "Il y en aura quand ?", size=56, tail=(-0.3, 1), pop=prog(t, 0.2, 0.3))
    else:
        bubble(ctx, 640, 380, "Quand le pain l'aura décidé.", size=56, tail=(0.4, 1), pop=prog(t, 4.3, 0.3))
    # vignette dramatique
    a = 0.45 * ease(prog(t, 2.5, 2))
    g = cairo.RadialGradient(W / 2, H / 2, 300, W / 2, H / 2, 1200)
    g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, a)
    ctx.set_source(g); ctx.paint()

# ================= SCÈNE 3 : Martine =================
def s3(ctx, t, d):
    sky(ctx, '#3b1d4a', '#d9822b')
    rays(ctx, W / 2, 760, t, col='#ffe08a', a=0.25 + 0.15 * ease(prog(t, 0, 1)))
    floor(ctx, FLOOR_Y, '#6d4430', '#4f3022')
    # four ouvert au fond
    ox, oy = W / 2 - 230, 520
    rrect(ctx, ox, oy, 460, 560, 30); shape(ctx, '#7d7f8c')
    rrect(ctx, ox + 50, oy + 140, 360, 280, 140); shape(ctx, '#ffb347')
    # baguette qui sort
    rise = ease_out_back(prog(t, 0.6, 1.4))
    y = 1000 - rise * 300 + math.sin(t * 2) * 12
    s = 0.6 + 0.35 * ease(prog(t, 0.6, 1.4))
    spin = (1 - ease(prog(t, 0.6, 1.4))) * math.pi * 2
    baguette(ctx, W / 2, y, s=s, t=t, rot=spin, crown=t > 2.1, talk=(5.0 < t < 8.5), look=(0, 0.3))
    # couronne qui tombe dessus
    if 1.5 < t < 2.1:
        p = prog(t, 1.5, 0.6)
        ctx.save(); ctx.translate(W / 2, y - 330 * s - 300 * (1 - p)); ctx.scale(s, s)
        ctx.move_to(-70, 10); ctx.line_to(-75, -70); ctx.line_to(-38, -30); ctx.line_to(0, -90)
        ctx.line_to(38, -30); ctx.line_to(75, -70); ctx.line_to(70, 10); ctx.close_path()
        shape(ctx, '#f5c542', lw=6); ctx.restore()
    for i in range(10):
        a = t * 1.3 + i * 0.63
        r = 330 + 40 * math.sin(t * 3 + i)
        sparkle(ctx, W / 2 + math.cos(a) * r, 760 + math.sin(a) * r * 0.9, 18 + 8 * math.sin(t * 5 + i))
    # plaque MARTINE
    p = prog(t, 3.3, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(W / 2, 1110); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -250, -60, 500, 120, 24); shape(ctx, '#f5c542')
        text(ctx, 'MARTINE Ière', 0, 28, 74, OUT, font='Inter Display Black')
        ctx.restore()
    # Gérard et la boulangère s'agenouillent
    kn = ease(prog(t, 5.0, 1.0))
    gerard(ctx, 160, FLOOR_Y + 120, s=0.75, t=t, mood='shock', kneel=kn, look=(1, -1))
    boulangere(ctx, 930, FLOOR_Y + 120, s=0.7, t=t, mood='shock', kneel=kn, look=(-1, -1))

# ================= SCÈNE 4 : Premier ministre =================
def s4(ctx, t, d):
    sky(ctx, '#7b2d3b', '#c8574a')
    # rideaux / salle du trône
    for k in range(9):
        ctx.rectangle(k * 130, 0, 70, FLOOR_Y); fill(ctx, '#6a2330', 0.6); ctx.fill()
    floor(ctx, FLOOR_Y, '#d8343f', '#a52630')
    rrect(ctx, 600, 520, 380, 700, 40); shape(ctx, '#f5c542')
    rrect(ctx, 640, 560, 300, 640, 30); shape(ctx, '#7b2d3b')
    baguette(ctx, 790, 820, s=0.75, t=t, crown=True, talk=(0.2 < t < 1.8), look=(-1, 0.3))
    # écharpe qui arrive sur Gérard
    sash = 'MINISTRE' if t > 1.2 else None
    gerard(ctx, 290, FLOOR_Y + 30, s=0.95, t=t, mood='proud' if t > 1.2 else 'shock', sash=sash, look=(1, -0.5))
    if 0.6 < t < 1.2:
        p = prog(t, 0.6, 0.6)
        ctx.save(); ctx.translate(290, 450 + p * 250); ctx.rotate(p * 3)
        rrect(ctx, -60, -15, 120, 30, 10); shape(ctx, '#d8343f', lw=4); ctx.restore()
    # décret biscottes interdites
    p = prog(t, 2.4, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(W / 2, 470); ctx.rotate(-0.06); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -330, -160, 660, 320, 20); shape(ctx, '#fff3d6')
        text(ctx, 'DÉCRET N°1', 0, -95, 52, OUT, font='Inter Display Black')
        # biscotte
        rrect(ctx, -110, -50, 220, 150, 18); shape(ctx, '#e7b46a')
        for yy in range(-20, 90, 35):
            for xx in range(-80, 100, 45):
                ctx.arc(xx, yy, 6, 0, 2 * math.pi); fill(ctx, '#b9853f'); ctx.fill()
        q = ease(prog(t, 3.0, 0.4))
        if q > 0:
            fill(ctx, '#d8343f'); ctx.set_line_width(26); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
            ctx.move_to(-140, -70); ctx.line_to(-140 + 280 * q, -70 + 190 * q); ctx.stroke()
            if q >= 1:
                ctx.move_to(140, -70); ctx.line_to(-140, 120); ctx.stroke()
        ctx.restore()
        stamp = ease_out_back(prog(t, 3.6, 0.3))
        if stamp > 0:
            ctx.save(); ctx.translate(W / 2 + 200, 600); ctx.rotate(0.25); ctx.scale(stamp, stamp)
            rrect(ctx, -170, -50, 340, 100, 14); fill(ctx, '#d8343f', 0.9); ctx.fill()
            text(ctx, 'INTERDIT', 0, 22, 64, '#ffffff', font='Inter Display Black')
            ctx.restore()

# ================= SCÈNE 5 : le soir =================
def s5(ctx, t, d):
    sky(ctx, '#2b2a5c', '#f08a5d')
    ctx.arc(830, 330, 70, 0, 2 * math.pi); fill(ctx, '#fff3c4'); ctx.fill()
    ctx.arc(860, 310, 62, 0, 2 * math.pi); fill(ctx, '#3a3670'); ctx.fill()
    for i in range(14):
        sparkle(ctx, (i * 173) % W, 220 + (i * 97) % 300, 8 + 4 * math.sin(t * 3 + i), '#fff6c2')
    floor(ctx, FLOOR_Y, '#5b4a6b', '#46385a')
    # maison
    rrect(ctx, 80, 560, 920, 640, 10); shape(ctx, '#e8d2b0')
    ctx.move_to(40, 580); ctx.line_to(540, 380); ctx.line_to(1040, 580); ctx.close_path(); shape(ctx, '#b5523b')
    rrect(ctx, 160, 700, 220, 200, 12); shape(ctx, '#ffd86b')
    rrect(ctx, 440, 720, 240, 480, 14); shape(ctx, '#ffcf6b')  # porte ouverte éclairée
    femme(ctx, 790, FLOOR_Y + 20, s=0.9, t=t, talk=(0.2 < t < 2.2), mood='normal', look=(-1, 0))
    gerard(ctx, 330, FLOOR_Y + 20, s=0.95, t=t, sash='MINISTRE', mood='proud',
           talk=(3.0 < t < 6.0), look=(1, 0))
    if t < 2.8:
        bubble(ctx, 720, 330, "T'as pris le pain ?", size=56, tail=(0.3, 1), pop=prog(t, 0.2, 0.3))
    else:
        bubble(ctx, 380, 330, "Non. Mais j'ai un ministère.", size=56, tail=(-0.3, 1), pop=prog(t, 3.0, 0.3))
    # carte de fin
    p = prog(t, d - 1.3, 0.35)
    if p > 0:
        ctx.set_source_rgba(0.05, 0.05, 0.08, 0.75 * p); ctx.paint()
        ctx.save(); ctx.translate(W / 2, 820); k = ease_out_back(p); ctx.scale(k, k)
        text(ctx, 'Le Clos des Abonnés', 0, 0, 80, '#ffe066', font='Inter Display Black')
        text(ctx, 'Abonne-toi pour la suite', 0, 90, 52, '#ffffff')
        ctx.restore()

PAD = 0.6
SCENES = []
for i, (fn, vd) in enumerate(zip([s0, s1, s2, s3, s4, s5], VDUR)):
    extra = 1.6 if i == 5 else 0
    SCENES.append(dict(draw=fn, dur=round(vd + PAD + extra, 3), line=LINES[i], vdur=vd, vstart=0.25,
                       fade_in=0.25 if i == 0 else 0, fade_out=0.6 if i == 5 else 0))
