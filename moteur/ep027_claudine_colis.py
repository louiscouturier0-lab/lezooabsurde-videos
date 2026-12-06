"""Épisode 27 : Claudine voulait juste une chaise."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot3d import claudine, giraffe, screw, box, star
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep027-claudine-colis'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def room(ctx, t, curtains=1.0):
    ctx.rectangle(0, -SCENE_DY, W, FLOOR_Y + SCENE_DY); fill(ctx, '#f3e6cf'); ctx.fill()
    for k in range(0, W, 90):
        ctx.rectangle(k, 0, 40, FLOOR_Y); fill(ctx, '#ecdcc0'); ctx.fill()
    floor(ctx, FLOOR_Y, '#c99a6b', '#a77d52')
    for k in range(0, W, 160):
        ctx.move_to(k, FLOOR_Y); ctx.line_to(k - 120, H); fill(ctx, '#b58a5e'); ctx.set_line_width(4); ctx.stroke()
    # fenêtre
    rrect(ctx, 640, 300, 320, 380, 10); shape(ctx, '#bfe6f5')
    ctx.move_to(800, 300); ctx.line_to(800, 680); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
    rrect(ctx, 610, 270, 380, 26, 10); shape(ctx, '#7a4b2e')
    if curtains > 0:
        for sx in (0, 1):
            cx = 620 + sx * 260
            ctx.move_to(cx, 296); ctx.line_to(cx + 100, 296)
            ctx.line_to(cx + 100 + (10 if sx else -10), 296 + 460 * curtains); ctx.line_to(cx, 296 + 460 * curtains); ctx.close_path()
            shape(ctx, '#d8577a')
            for k in range(1, 4):
                ctx.move_to(cx + k * 25, 300); ctx.line_to(cx + k * 25, 296 + 460 * curtains)
                fill(ctx, '#b8405f'); ctx.set_line_width(4); ctx.stroke()


def laptop(ctx, x, y, s, t, clicked):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -260, -360, 520, 340, 20); shape(ctx, '#3a3f4b')
    rrect(ctx, -235, -335, 470, 290, 10); shape(ctx, '#ffffff', lw=4)
    rrect(ctx, -235, -335, 470, 50, 10); fill(ctx, '#ffd23f'); ctx.fill()
    text(ctx, 'MEUBLES-EN-KIT.FR', 0, -300, 28, OUT, font='Inter Display Black')
    # chaise dessinée
    ctx.save(); ctx.translate(-130, -110)
    rrect(ctx, -50, -140, 20, 160, 4); shape(ctx, '#b9773f', lw=4)
    rrect(ctx, -50, -20, 110, 20, 4); shape(ctx, '#b9773f', lw=4)
    rrect(ctx, 40, -10, 20, 100, 4); shape(ctx, '#b9773f', lw=4)
    rrect(ctx, -50, -10, 20, 100, 4); shape(ctx, '#b9773f', lw=4)
    ctx.restore()
    text(ctx, 'Chaise en bois', 90, -210, 34, OUT, font='Inter Display Black')
    text(ctx, '39 €', 90, -160, 44, '#d8343f', font='Inter Display Black')
    text(ctx, 'livrée en kit', 90, -120, 28, '#555555')
    rrect(ctx, -10, -105, 200, 56, 16); shape(ctx, '#4f9a6b' if not clicked else '#2f6b45', lw=4)
    text(ctx, 'COMMANDER', 90, -66, 28, '#ffffff', font='Inter Display Black')
    ctx.move_to(-300, -20); ctx.line_to(300, -20); ctx.line_to(330, 20); ctx.line_to(-330, 20); ctx.close_path()
    shape(ctx, '#8a8f99')
    ctx.restore()


# ============ s0 : commande ============
def s0(ctx, t, d):
    room(ctx, t)
    rrect(ctx, 80, 900, 900, 40, 8); shape(ctx, '#7a4b2e')
    for x in (120, 920):
        rrect(ctx, x, 940, 30, 240, 6); shape(ctx, '#7a4b2e')
    clicked = t > 3.0
    laptop(ctx, 600, 900, 0.95, t, clicked)
    claudine(ctx, 210, FLOOR_Y + 30, s=0.9, t=t, look=(1, 0), mood='happy', arms='point' if t > 2.6 else 'down')
    if clicked:
        p = prog(t, 3.0, 0.3)
        sparkle(ctx, 690, 560, 40 * ease_out_back(p))
        bubble(ctx, 260, 330, 'Une simple chaise.', size=56, tail=(0, 1), pop=prog(t, 3.2, 0.3))


# ============ s1 : le carton géant ============
def s1(ctx, t, d):
    room(ctx, t)
    # porte d'entrée à gauche
    rrect(ctx, 60, 560, 260, 620, 10); shape(ctx, '#7a4b2e')
    ctx.arc(280, 880, 12, 0, 2 * math.pi); shape(ctx, '#f2c230', lw=3)
    p = ease(prog(t, 0.3, 1.6))
    bx = -400 + p * 1000
    box(ctx, bx, FLOOR_Y + 10, 560, 880, label='1 CHAISE', lsize=70)
    # flèche hauteur
    if t > 2.2:
        a = prog(t, 2.2, 0.3)
        fill(ctx, '#d8343f', a); ctx.set_line_width(8)
        ctx.move_to(920, FLOOR_Y); ctx.line_to(920, FLOOR_Y - 880); ctx.stroke()
        text(ctx, '3 m', 990, FLOOR_Y - 440, 44, '#d8343f', font='Inter Display Black')
    claudine(ctx, 190, FLOOR_Y + 30, s=0.6, t=t, look=(1, -1), mood='shock' if t > 1.8 else 'normal')


# ============ s2 : les pièces ============
def s2(ctx, t, d):
    room(ctx, t)
    box(ctx, 860, FLOOR_Y + 10, 340, 520, open_=1.0)
    p = ease(prog(t, 0.2, 1.2))
    # pièces au sol
    Y, SP = '#f2c14e', '#b8742a'
    pieces = [(120, 1150, 300, 50, 0.1), (200, 1080, 260, 46, -0.2), (440, 1140, 380, 60, 0.05), (300, 1010, 120, 120, 0)]
    for i, (x, y, w, h, r) in enumerate(pieces):
        ctx.save(); ctx.translate(x + w / 2, y - (1 - p) * 400); ctx.rotate(r)
        rrect(ctx, -w / 2, -h / 2, w, h, 20); shape(ctx, Y)
        for k in range(int(w / 70)):
            ellipse(ctx, -w / 2 + 35 + k * 70, 0, 16, 12); fill(ctx, SP); ctx.fill()
        ctx.restore()
    for k in range(6):
        screw(ctx, 560 + k * 40, 1100 + (k % 2) * 30, 0.8, rot=k * 0.7)
    # notice
    q = ease_out_back(prog(t, 2.2, 0.4))
    if q > 0:
        ctx.save(); ctx.translate(540, 480); ctx.rotate(-0.05); ctx.scale(q, q)
        rrect(ctx, -320, -230, 640, 460, 12); shape(ctx, '#ffffff')
        text(ctx, 'NOTICE', 0, -160, 50, OUT, font='Inter Display Black')
        text(ctx, 'GIRAFE', 0, -70, 96, '#e0a020', font='Inter Display Black')
        text(ctx, 'modèle GUNNAR', 0, 0, 56, OUT, font='Inter Display Black')
        giraffe(ctx, 0, 220, s=0.17, t=t)
        ctx.restore()
    claudine(ctx, 160, FLOOR_Y + 30, s=0.7, t=t, look=(1, -1), mood='shock', arms='up' if t > 2.6 else 'down')


# ============ s3 : montage ============
def s3(ctx, t, d):
    room(ctx, t)
    parts = min(6, 1 + int(t / (d * 0.7) * 5))
    giraffe(ctx, 560, FLOOR_Y, s=0.72, t=t, parts=parts, mood='normal', look=(-1, 0))
    claudine(ctx, 200, FLOOR_Y + 30, s=0.75, t=t, look=(1, -1), mood='normal', arms='hold')
    # petite clé allen qui tourne
    ctx.save(); ctx.translate(320, 850); ctx.rotate(math.sin(t * 10) * 0.6)
    ctx.move_to(0, 0); ctx.line_to(70, 0); ctx.line_to(70, -30)
    fill(ctx, OUT); ctx.set_line_width(14); ctx.stroke_preserve(); fill(ctx, '#b9bec9'); ctx.set_line_width(7); ctx.stroke()
    ctx.restore()
    rrect(ctx, 760, 760, 260, 110, 18); shape(ctx, '#ffffff')
    text(ctx, f'Étape {parts}/6', 890, 832, 46, OUT, font='Inter Display Black')
    if parts >= 6:
        bubble(ctx, 860, 400, '*clignement*', size=48, tail=(-1, 1), pop=prog(t, d * 0.72, 0.3), maxw=500)


# ============ s4 : une vis en trop, les rideaux ============
def s4(ctx, t, d):
    eaten = ease(prog(t, 1.5, d - 2.0))
    room(ctx, t, curtains=1.0 - 0.85 * eaten)
    giraffe(ctx, 480, FLOOR_Y, s=0.72, t=t, parts=6, mood='happy', chew=True, neck_ang=0.15)
    claudine(ctx, 180, FLOOR_Y + 30, s=0.75, t=t, look=(1, -1), mood='sad', arms='hold')
    # vis brandie
    screw(ctx, 300, 820, 1.6, rot=0.3)
    q = ease_out_back(prog(t, 0.4, 0.4))
    if q > 0:
        ctx.save(); ctx.translate(250, 560); ctx.scale(q, q)
        rrect(ctx, -170, -60, 340, 120, 20); shape(ctx, '#ffe066')
        text(ctx, '1 vis en trop', 0, 18, 46, OUT, font='Inter Display Black')
        ctx.restore()
    # morceaux de rideau
    for k in range(int(eaten * 6)):
        ph = (t * 0.8 + k * 0.3) % 1
        rrect(ctx, 780 + k * 22, 600 + ph * 500, 30, 20, 4); fill(ctx, '#d8577a', 1 - ph); ctx.fill()


# ============ s5 : l'avis cinq étoiles ============
def s5(ctx, t, d):
    room(ctx, t, curtains=0.15)
    giraffe(ctx, 820, FLOOR_Y, s=0.65, t=t, parts=6, mood='happy', look=(-1, 0))
    # téléphone géant
    p = ease_out_back(prog(t, 0.2, 0.5))
    ctx.save(); ctx.translate(540, 720); ctx.scale(p, p)
    rrect(ctx, -320, -480, 640, 900, 60); shape(ctx, '#2b2f3a')
    rrect(ctx, -290, -440, 580, 820, 30); shape(ctx, '#ffffff', lw=4)
    text(ctx, 'Nouvel avis client', 0, -360, 46, OUT, font='Inter Display Black')
    for i in range(5):
        k = ease_out_back(prog(t, 1.0 + i * 0.25, 0.3))
        if k > 0:
            star(ctx, -200 + i * 100, -250, 42 * k)
    text(ctx, '« Cliente très gentille. »', 0, -120, 40, OUT)
    text(ctx, '« Rideaux délicieux. »', 0, -60, 40, OUT)
    text(ctx, '— Gunnar, girafe', 0, 20, 40, '#e0a020', font='Inter Display Black')
    ctx.restore()
    claudine(ctx, 150, FLOOR_Y + 30, s=0.6, t=t, look=(1, -1), mood='happy')
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
