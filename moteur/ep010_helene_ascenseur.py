"""Épisode 10 : Hélène et l'ascenseur qui ne voulait pas descendre."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from episode_common import episode, build_scenes, end_card
from persos_ep08_11 import *

EP_ID = 'ep010-helene-ascenseur'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def helene(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('coat', '#e0703a'); kw.setdefault('hair', '#2b2118'); kw.setdefault('style', 'long')
    person(ctx, x, y, s, t, seed=4, skin='#e7b08c', skirt=True, **kw)


def cabin(ctx, t, doors=0.0, inside_bg=None, shake=0.0, floor_txt='4', arrow=0):
    """Intérieur d'ascenseur vu de face. doors : 0 fermées, 1 ouvertes. inside_bg(ctx,t) dessine ce qu'on voit par les portes."""
    ctx.save()
    if shake:
        ctx.translate(math.sin(t * 40) * 8 * shake, math.cos(t * 33) * 5 * shake)
    sky(ctx, '#c9cdd6', '#a9aebb')
    # parois métal
    for k in range(5):
        ctx.rectangle(k * 230, 0, 6, FLOOR_Y); fill(ctx, '#ffffff', 0.25); ctx.fill()
    floor(ctx, FLOOR_Y, '#6d6f7c', '#55576a')
    # encadrement portes
    dx0, dw, dy0, dh = 300, 480, 330, 860
    rrect(ctx, dx0 - 30, dy0 - 30, dw + 60, dh + 30, 10); shape(ctx, '#7d808e')
    ctx.save(); ctx.rectangle(dx0, dy0, dw, dh); ctx.clip()
    if inside_bg:
        ctx.translate(0, 0); inside_bg(ctx, t)
    else:
        ctx.rectangle(dx0, dy0, dw, dh); fill(ctx, '#3b3540'); ctx.fill()
    ctx.restore()
    o = ease(doors) * dw / 2
    for sx in (0, 1):
        x = dx0 - o if sx == 0 else dx0 + dw / 2 + o
        ctx.rectangle(x, dy0, dw / 2, dh); shape(ctx, '#b9bdc8', lw=5)
        ctx.rectangle(x + 30, dy0 + 40, dw / 2 - 60, dh - 80); fill(ctx, '#ffffff', 0.18); ctx.fill()
    # afficheur étage
    rrect(ctx, 440, 200, 200, 100, 14); shape(ctx, '#20262f')
    text(ctx, floor_txt, 540, 275 - (8 if len(floor_txt) > 2 else 0), 66 if len(floor_txt) < 3 else 48, '#ff6a3d', font='Inter Display Black')
    if arrow:
        ctx.move_to(610, 250 + 20 * arrow); ctx.line_to(630, 250 - 20 * arrow); ctx.line_to(590, 250 - 20 * arrow)
        ctx.close_path(); fill(ctx, '#ff6a3d'); ctx.fill()
    # panneau boutons
    rrect(ctx, 850, 560, 150, 380, 14); shape(ctx, '#9aa0ad')
    labels = ['4', '3', '2', '1', '0']
    for i, lb in enumerate(labels):
        ctx.arc(925, 610 + i * 70, 26, 0, 2 * math.pi); shape(ctx, '#f0f0f0', lw=5)
        text(ctx, lb, 925, 622 + i * 70, 30, OUT, font='Inter Display Black')
    # haut-parleur
    for k in range(4):
        rrect(ctx, 870, 980 + k * 18, 110, 8, 4); fill(ctx, '#55576a'); ctx.fill()
    ctx.restore()


def press(ctx, t, t0, idx=4):
    p = prog(t, t0, 0.3)
    if 0 < p < 1 or t > t0:
        ctx.arc(925, 610 + idx * 70, 30, 0, 2 * math.pi); fill(ctx, '#ffe066', 0.7 if t > t0 + 0.2 else p); ctx.fill()
        text(ctx, '0', 925, 622 + idx * 70, 30, OUT, font='Inter Display Black')


def building(ctx, t, y_cab):
    sky(ctx, '#8fd3ff', '#dff3ff')
    cloud(ctx, 160, 260, 0.9); cloud(ctx, 900, 380, 0.7)
    floor(ctx, FLOOR_Y, '#9f978d', '#8f877d')
    rrect(ctx, 220, 160, 640, 1030, 10); shape(ctx, '#e8d2b0')
    for k in range(5):
        yy = 1180 - (k + 1) * 200
        ctx.move_to(220, yy); ctx.line_to(860, yy); fill(ctx, '#c9b08a'); ctx.set_line_width(5); ctx.stroke()
        text(ctx, str(k), 290, yy + 120, 54, '#a0815a', font='Inter Display Black')
        for wx in (620, 740):
            rrect(ctx, wx, yy + 50, 80, 100, 8); shape(ctx, '#bfe6f5', lw=5)
    # gaine
    rrect(ctx, 380, 170, 200, 1010, 6); fill(ctx, '#7d808e', 0.5); ctx.fill()
    rrect(ctx, 390, y_cab - 180, 180, 180, 12); shape(ctx, '#b9bdc8')
    ctx.move_to(480, 170); ctx.line_to(480, y_cab - 180); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
    return


# ===== S0 : routine, 4e étage, 30 secondes =====
def s0(ctx, t, d):
    p = ease(prog(t, 0.8, d - 1.6))
    y_cab = 380 + p * 800
    building(ctx, t, y_cab)
    helene(ctx, 480, y_cab - 10, s=0.36, t=t, look=(0, 0), mood='happy')
    stamp_label(ctx, 860, 560 - 0, '30 s', prog(t, 2.2, 0.3), col='#ffe066', fg=OUT, size=64, rot=0.1)
    stamp_label(ctx, 860, 720, 'CHAQUE MATIN', prog(t, 3.4, 0.3), col='#3d6fb6', size=40, rot=-0.06)


# ===== S1 : appuie sur 0, portes se ferment, hésite =====
def s1(ctx, t, d):
    shake = 0.6 if t > 3.2 else 0
    cabin(ctx, t, doors=1 - prog(t, 1.2, 1.0), shake=shake, floor_txt='4',
          inside_bg=lambda c, tt: (c.rectangle(0, 0, W, H), fill(c, '#e8d2b0'), c.fill()))
    helene(ctx, 600, FLOOR_Y + 40, s=1.0, t=t, look=(1, -0.2), arms='hold' if 0.3 < t < 1.0 else 'down',
           mood='normal' if t < 3.2 else 'shock')
    press(ctx, t, 0.6)
    if t > 3.3:
        for i, q in enumerate(('?', '?', '?')):
            text(ctx, q, 360 + i * 120, 470 - i * 30 + math.sin(t * 5 + i) * 10, 110, '#d8343f', stroke=OUT, sw=6, font='Inter Display Black')


# ===== S2 : la voix du haut-parleur =====
def s2(ctx, t, d):
    cabin(ctx, t, floor_txt='4')
    press(ctx, t, -1)
    talking = 0.2 < t < d - 0.5
    if talking:
        for k in range(3):
            r = 60 + ((t * 120 + k * 50) % 150)
            ctx.arc(925, 1010, r, -2.4, -0.7); fill(ctx, '#3d6fb6', max(0, 1 - r / 210)); ctx.set_line_width(8); ctx.stroke()
    helene(ctx, 480, FLOOR_Y + 40, s=1.0, t=t, look=(1, 0.2), mood='shock' if t > 2.0 else 'normal')
    bubble(ctx, 560, 380, "Désolé… aujourd'hui, j'ai pas envie de descendre.", size=52, tail=(0.9, 1), pop=prog(t, 0.3, 0.3), maxw=760)


# ===== S3 : ça monte, avion, Lune =====
def s3(ctx, t, d):
    p = prog(t, 0, d)
    # ciel qui s'assombrit
    top = (0.55 - 0.5 * p, 0.8 - 0.75 * p, 1 - 0.85 * p)
    g = cairo.LinearGradient(0, 0, 0, H)
    g.add_color_stop_rgb(0, *top); g.add_color_stop_rgb(1, min(1, top[0] + .3), min(1, top[1] + .2), min(1, top[2] + .1))
    ctx.set_source(g); ctx.paint()
    # étoiles quand haut
    for i in range(30):
        sparkle(ctx, (i * 211) % W, (i * 137) % 1100 + 50, 6 + 3 * math.sin(t * 4 + i), (1, 1, 0.8, clamp(p * 2 - 0.6)))
    # nuages qui défilent vers le bas
    for i in range(6):
        yy = ((t * 600 + i * 330) % 1900) - 200
        cloud(ctx, (i * 257) % W, yy, 1.1, a=0.9 * (1 - p))
    # avion
    ap = prog(t, 1.4, 1.6)
    if 0 < ap < 1:
        ax = -200 + ap * 1500; ay = 700 + ap * 300
        ctx.save(); ctx.translate(ax, ay)
        ellipse(ctx, 0, 0, 150, 34); shape(ctx, '#ffffff')
        ctx.move_to(-20, 0); ctx.line_to(-80, 90); ctx.line_to(20, 0); shape(ctx, '#d8343f')
        ctx.move_to(-130, -10); ctx.line_to(-160, -70); ctx.line_to(-110, -20); shape(ctx, '#d8343f')
        for k in range(4):
            ctx.arc(-50 + k * 40, -6, 9, 0, 2 * math.pi); fill(ctx, '#3d6fb6'); ctx.fill()
        ctx.restore()
    # Lune
    mp = prog(t, 3.4, 1.5)
    if mp > 0:
        my = -150 + mp * 700
        ctx.arc(260, my, 150, 0, 2 * math.pi); shape(ctx, '#f3f0e0')
        for cx_, cy_, r in ((-50, -30, 30), (50, 40, 22), (10, 80, 14)):
            ctx.arc(260 + cx_, my + cy_, r, 0, 2 * math.pi); fill(ctx, '#d6d1b8'); ctx.fill()
    # la cabine (boîte vitrée vue de l'extérieur) qui grimpe
    cy = 1000 + math.sin(t * 20) * 4
    ctx.move_to(W / 2, -200); ctx.line_to(W / 2, cy - 360); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
    rrect(ctx, W / 2 - 170, cy - 360, 340, 360, 16); shape(ctx, '#b9bdc8')
    rrect(ctx, W / 2 - 140, cy - 330, 280, 300, 10); fill(ctx, '#fff6d9'); ctx.fill()
    helene(ctx, W / 2, cy - 40, s=0.55, t=t, mood='shock', look=(-1 if t < 3 else -1, -1))
    for k in range(5):
        yy = cy + 60 + k * 70
        ctx.move_to(W / 2 - 60 + k * 25, yy); ctx.line_to(W / 2 - 60 + k * 25, yy + 50)
        fill(ctx, '#ffffff', 0.6); ctx.set_line_width(6); ctx.stroke()
    # compteur d'étages
    n = int(4 + (p ** 2) * 400)
    lbl = '10e' if n < 30 else ('100e' if n < 300 else '384 000 km')
    rrect(ctx, 650, 250, 360, 120, 18); shape(ctx, '#20262f')
    text(ctx, lbl, 830, 335, 64, '#ff6a3d', font='Inter Display Black')


# ===== S4 : Mars et le martien =====
def mars(ctx, t):
    sky(ctx, '#3a1430', '#d2693a')
    for i in range(20):
        sparkle(ctx, (i * 173) % W, (i * 89) % 500 + 40, 6, '#fff3c4')
    ctx.arc(820, 250, 60, 0, 2 * math.pi); fill(ctx, '#3d6fb6'); ctx.fill()
    floor(ctx, 900, '#c4502e', '#a3401f')
    for cx_, cy_, r in ((200, 1000, 60), (700, 1050, 40), (500, 960, 30)):
        ellipse(ctx, cx_, cy_, r * 1.6, r * 0.5); fill(ctx, '#9a3a1c'); ctx.fill()


def s4(ctx, t, d):
    cabin(ctx, t, doors=prog(t, 0.6, 1.4), floor_txt='MARS', inside_bg=mars_with_martien)
    helene(ctx, 160, FLOOR_Y + 40, s=0.85, t=t, mood='shock', look=(1, -0.2))


def mars_with_martien(ctx, t):
    mars(ctx, t)
    martien(ctx, 560, 1170, s=0.95, t=t, bag=True, look=(-0.6, 0))


# ===== S5 : le martien entre, appuie sur zéro =====
def s5(ctx, t, d):
    cabin(ctx, t, doors=1 - prog(t, 3.0, 1.0), floor_txt='MARS', arrow=-1 if t > 3.8 else 0, inside_bg=lambda c, tt: mars(c, tt))
    martien(ctx, 700, FLOOR_Y + 40, s=1.0, t=t, bag=True, talk=(1.0 < t < 5.2), look=(-1, 0),
            arms='point' if 0.3 < t < 1.0 else 'down')
    press(ctx, t, 0.6)
    helene(ctx, 220, FLOOR_Y + 40, s=1.0, t=t, mood='shock', look=(1, -0.2))
    bubble(ctx, 600, 330, "Le mien aussi. Tous les lundis.", size=56, tail=(0.3, 1), pop=prog(t, 1.0, 0.3), maxw=700)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
