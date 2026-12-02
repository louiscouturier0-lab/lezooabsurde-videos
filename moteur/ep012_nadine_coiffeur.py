"""Épisode 12 : Nadine voulait juste couper ses pointes."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person, pigeon, squirrel
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep012-nadine-coiffeur'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180
HAIR = '#8a4b2a'


def nadine(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('hairstyle', 'long')
    person(ctx, x, y, s=s, t=t, skin='#f0c3a2', top='#c0516b', legs='#5a3a5a', hair=HAIR, skirt=True, seed=3, **kw)


def coiffeur(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#e2b48f', top='#222233', legs='#222233', hair='#1d1d1d',
           hairstyle='short', moustache='#1d1d1d', seed=5, **kw)


def scissors(ctx, x, y, s=1.0, open_=0.5, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    for sg in (-1, 1):
        ctx.save(); ctx.rotate(sg * open_ * 0.5)
        ctx.move_to(0, -8); ctx.line_to(170, -4 * sg); ctx.line_to(0, 8); ctx.close_path(); shape(ctx, '#d8dbe6', lw=5)
        ctx.arc(-45, sg * 22, 26, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=5)
        ctx.arc(-45, sg * 22, 12, 0, 2 * math.pi); fill(ctx, '#f6e6d6'); ctx.fill()
        ctx.restore()
    ctx.arc(0, 0, 8, 0, 2 * math.pi); shape(ctx, '#888888', lw=3)
    ctx.restore()


def salon(ctx, t):
    sky(ctx, '#fde2ea', '#f6c7d6')
    for xx in range(0, W, 120):
        ctx.rectangle(xx, 0, 60, FLOOR_Y); fill(ctx, '#ffffff', 0.25); ctx.fill()
    floor(ctx, FLOOR_Y, '#e9e3dc', '#bdb3a8')
    for xx in range(0, W, 140):
        for k, yy in enumerate(range(FLOOR_Y + 10, H, 140)):
            if (xx // 140 + k) % 2 == 0:
                ctx.rectangle(xx, yy, 140, 140); fill(ctx, '#2b2a33'); ctx.fill()


def mirror(ctx, x, y, w=320, h=420):
    rrect(ctx, x - w / 2 - 20, y - 20, w + 40, h + 40, 40); shape(ctx, '#f5c542')
    rrect(ctx, x - w / 2, y, w, h, 30); shape(ctx, '#bfe6f5', lw=4)
    ctx.move_to(x - w / 2 + 40, y + 60); ctx.line_to(x - w / 2 + 120, y + 20)
    fill(ctx, '#ffffff', 0.7); ctx.set_line_width(14); ctx.stroke()


def chair(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -20, -200, 40, 200, 10); shape(ctx, '#888a99')
    ellipse(ctx, 0, 0, 120, 25); shape(ctx, '#666877')
    rrect(ctx, -130, -330, 260, 120, 40); shape(ctx, '#3b3b4f')
    rrect(ctx, -120, -560, 240, 260, 50); shape(ctx, '#3b3b4f')
    ctx.restore()


def cape(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-60, -330); ctx.line_to(60, -330); ctx.line_to(150, -120); ctx.line_to(-150, -120); ctx.close_path()
    shape(ctx, '#ffffff')
    ctx.restore()


def hair_tower(ctx, cx, base_y, h, t, floors_lit=True):
    """Tour de cheveux posée sur une tête : base_y = sommet de la tête ; h = hauteur."""
    if h <= 0:
        return
    w0, w1 = 230, 170
    top = base_y - h
    ctx.move_to(cx - w0 / 2, base_y + 40)
    n = 10
    for i in range(n + 1):  # bord gauche ondulé
        yy = base_y - h * i / n
        ww = w0 + (w1 - w0) * i / n
        ctx.line_to(cx - ww / 2 - 12 * math.sin(i * 1.7 + t * 2), yy)
    ctx.line_to(cx + w1 / 2, top)
    for i in range(n, -1, -1):
        yy = base_y - h * i / n
        ww = w0 + (w1 - w0) * i / n
        ctx.line_to(cx + ww / 2 + 12 * math.sin(i * 1.3 + t * 2), yy)
    ctx.line_to(cx + w0 / 2, base_y + 40); ctx.close_path()
    shape(ctx, HAIR)
    # mèches
    fill(ctx, '#6d3a20'); ctx.set_line_width(6)
    for k in range(-2, 3):
        ctx.move_to(cx + k * 35, base_y); ctx.curve_to(cx + k * 35 + 20, base_y - h * 0.3, cx + k * 30 - 20,
                                                      base_y - h * 0.6, cx + k * 28, top + 20)
        ctx.stroke()
    # créneaux
    for k in range(-2, 3):
        rrect(ctx, cx + k * 34 - 14, top - 30, 28, 34, 6); shape(ctx, HAIR, lw=5)
    # fenêtres par étage
    if floors_lit:
        fl = int(h // 150)
        for f in range(fl):
            yy = base_y - 110 - f * 150
            for sx in (-1, 1):
                rrect(ctx, cx + sx * 45 - 22, yy - 30, 44, 60, 10)
                shape(ctx, '#ffe08a' if (f + (sx > 0)) % 2 == 0 else '#bfe6f5', lw=4)
    return top


# ============ s0 : une fois par mois, juste les pointes ============
def s0(ctx, t, d):
    salon(ctx, t)
    mirror(ctx, 540, 380)
    text(ctx, 'SALON', 540, 300, 70, '#c0516b', font='Inter Display Black')
    # calendrier
    rrect(ctx, 80, 380, 200, 220, 16); shape(ctx, '#ffffff')
    rrect(ctx, 80, 380, 200, 60, 16); shape(ctx, '#d8343f')
    text(ctx, '1x / MOIS', 180, 530, 34, OUT, font='Inter Display Black')
    chair(ctx, 540, FLOOR_Y)
    nadine(ctx, 540, FLOOR_Y - 140, s=0.8, t=t, talk=(1.0 < t < d - 0.5), look=(0, 0))
    cape(ctx, 540, FLOOR_Y - 140, s=0.8)
    coiffeur(ctx, 870, FLOOR_Y + 10, s=0.85, t=t, look=(-1, 0), mood='happy')
    if t > 3.2:
        bubble(ctx, 360, 470, "Juste les pointes.", size=56, tail=(0.4, 1), pop=prog(t, 3.2, 0.3))


# ============ s1 : le coiffeur, trop concentré ============
def s1(ctx, t, d):
    z = 1 + 0.15 * ease(prog(t, 0, d))
    ctx.save(); ctx.translate(800, 700); ctx.scale(z, z); ctx.translate(-800, -700)
    salon(ctx, t)
    mirror(ctx, 540, 380)
    chair(ctx, 420, FLOOR_Y)
    nadine(ctx, 420, FLOOR_Y - 140, s=0.8, t=t, look=(1, 0), mood='happy')
    cape(ctx, 420, FLOOR_Y - 140, s=0.8)
    nod = math.sin(t * 6) * 0.08 if t < 1.5 else 0
    ctx.save(); ctx.translate(820, FLOOR_Y + 10); ctx.rotate(nod); ctx.translate(-820, -FLOOR_Y - 10)
    coiffeur(ctx, 820, FLOOR_Y + 10, s=0.85, t=t, look=(-1, 0), mood='angry' if t > 2.0 else 'normal', arms='hold')
    ctx.restore()
    # ciseaux
    p = ease_out_back(prog(t, 1.2, 0.5))
    if p > 0:
        scissors(ctx, 700, 830 - 30 * p, s=0.9 * p, open_=0.3 + 0.3 * abs(math.sin(t * 10)), rot=math.pi + 0.3)
    # goutte de sueur + lunette de concentration
    if t > 3.0:
        q = prog(t, 3.0, 1.2)
        ctx.save(); ctx.translate(900, 560 + q * 50)
        ctx.move_to(0, -30); ctx.curve_to(18, 0, 18, 18, 0, 22); ctx.curve_to(-18, 18, -18, 0, 0, -30)
        shape(ctx, '#8fd3ff', lw=4); ctx.restore()
    ctx.restore()
    if t > 2.6:
        a = 0.35 * ease(prog(t, 2.6, 1))
        g = cairo.RadialGradient(W / 2, H / 2, 300, W / 2, H / 2, 1100)
        g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, a)
        ctx.set_source(g); ctx.paint()
        bubble(ctx, 760, 330, "Très concentré.", size=50, tail=(0.2, 1), pop=prog(t, 2.6, 0.3))


# ============ s2 : la tour ============
def s2(ctx, t, d):
    salon(ctx, t)
    # le coiffeur fier sur le côté
    coiffeur(ctx, 880, FLOOR_Y + 10, s=0.8, t=t, look=(-1, -1), mood='proud', arms='up' if t > 2 else 'down')
    chair(ctx, 450, FLOOR_Y)
    hx, head_top = 450, FLOOR_Y - 140 - 0.8 * 520
    h = 540 * ease(prog(t, 0.3, 2.2))
    hair_tower(ctx, hx, head_top + 20, h, t)
    nadine(ctx, 450, FLOOR_Y - 140, s=0.8, t=t, hairstyle='none', mood='shock' if t > 1.0 else 'normal', look=(0, -1))
    cape(ctx, 450, FLOOR_Y - 140, s=0.8)
    if t > 2.5:
        for i in range(6):
            sparkle(ctx, 450 + math.cos(t * 2 + i) * 200, 400 + math.sin(t * 2 + i) * 250, 16 + 6 * math.sin(t * 5 + i))
        bubble(ctx, 830, 360, "Avec fenêtres !", size=52, tail=(-0.3, 1), pop=prog(t, 2.5, 0.3))


# ============ s3 : les locataires ============
def s3(ctx, t, d):
    sky(ctx, '#9fd8ff', '#ffe9c4')
    cloud(ctx, 200 + t * 10, 250, 0.9); cloud(ctx, 900 - t * 8, 420, 0.7)
    floor(ctx, FLOOR_Y, '#e9e3dc', '#bdb3a8')
    hx = 540
    head_top = FLOOR_Y - 0.8 * 520
    hair_tower(ctx, hx, head_top + 20, 580, t)
    nadine(ctx, hx, FLOOR_Y, s=0.8, t=t, hairstyle='none', mood='normal', look=(0, -1))
    # balcon au 2e étage avec écureuils
    by = head_top + 20 - 110 - 150 * 1 + 50
    rrect(ctx, hx + 80, by, 170, 20, 6); shape(ctx, '#8a5a3c', lw=5)
    for k in range(5):
        ctx.rectangle(hx + 90 + k * 36, by - 50, 8, 50); fill(ctx, '#8a5a3c'); ctx.fill()
    p = ease_out_back(prog(t, 2.6, 0.5))
    if p > 0:
        squirrel(ctx, hx + 140, by - 2, s=0.8 * p, t=t)
        squirrel(ctx, hx + 210, by - 2, s=0.55 * p, t=t, face=-1)
        # pancarte
        ctx.save(); ctx.translate(hx + 310, by - 160); ctx.rotate(0.08); ctx.scale(p, p)
        rrect(ctx, -110, -40, 220, 80, 12); shape(ctx, '#fff3d6')
        text(ctx, 'T2 + balcon', 0, 12, 34, OUT, font='Inter Display Black')
        ctx.restore()
    # pigeons au 3e étage (arrivent en volant)
    fy = head_top + 20 - 110 - 150 * 2
    for i in range(3):
        q = ease(prog(t, 0.3 + i * 0.4, 1.0))
        x = hx - 90 + i * 70 - (1 - q) * (600 + i * 100)
        y = fy + 10 - (1 - q) * 200
        pigeon(ctx, x, y, s=0.6, t=t + i)
    rrect(ctx, hx - 150, fy + 40, 170, 18, 6); shape(ctx, '#8a5a3c', lw=4)
    text(ctx, '3e', hx - 190, fy + 20, 44, OUT, font='Inter Display Black')
    text(ctx, '2e', hx + 270, by - 20 + 120, 44, OUT, font='Inter Display Black')


# ============ s4 : monument historique ============
def s4(ctx, t, d):
    sky(ctx, '#ffd9a0', '#ffb88a')
    sun(ctx, 900, 200, 80)
    floor(ctx, FLOOR_Y, '#cbb89a', '#a8977c')
    hx = 380
    head_top = FLOOR_Y - 0.75 * 520
    hair_tower(ctx, hx, head_top + 20, 600, t)
    pigeon(ctx, hx - 50, head_top - 400, s=0.5, t=t)
    nadine(ctx, hx, FLOOR_Y, s=0.75, t=t, hairstyle='none', mood='proud', look=(1, 0))
    # plaque
    p = ease_out_back(prog(t, 0.8, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(780, 330); ctx.rotate(-0.05); ctx.scale(p, p)
        rrect(ctx, -230, -110, 460, 220, 20); shape(ctx, '#3d6fb6')
        rrect(ctx, -210, -90, 420, 180, 14); shape(ctx, '#3d6fb6', lw=4, outline='#ffffff')
        text(ctx, 'MONUMENT', 0, -15, 62, '#ffffff', font='Inter Display Black')
        text(ctx, 'HISTORIQUE', 0, 55, 62, '#ffffff', font='Inter Display Black')
        ctx.restore()
    # file de touristes
    cols = ['#4f9a6b', '#e0a43a', '#7b5cc4', '#d8343f', '#2f9fb0']
    for i in range(5):
        x = 600 + i * 100 + max(0, 3 - t) * 60
        person(ctx, x, FLOOR_Y + 40 + i * 6, s=0.5, t=t + i, top=cols[i], hair=['#333333', '#a0522d', '#e0c060', '#333333', '#777777'][i],
               hairstyle=['short', 'long', 'curly', 'bald', 'short'][i], look=(-1, -1), seed=i, face=-1,
               arms='hold' if i % 2 == 0 else 'down', hat='cap' if i == 3 else None)
        if i % 2 == 0:
            rrect(ctx, x - 75, FLOOR_Y + 40 - 290 * 0.5 - 60, 50, 36, 6); shape(ctx, '#333333', lw=4)
            if math.sin(t * 3 + i * 2) > 0.95:
                ctx.arc(x - 50, FLOOR_Y + 40 - 290 * 0.5 - 42, 60, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.7); ctx.fill()


# ============ s5 : juste les pointes (bis) ============
def s5(ctx, t, d):
    salon(ctx, t)
    rrect(ctx, 60, 300, 230, 150, 16); shape(ctx, '#ffffff')
    text(ctx, '1 MOIS', 175, 360, 40, '#d8343f', font='Inter Display Black')
    text(ctx, 'PLUS TARD', 175, 410, 34, OUT, font='Inter Display Black')
    hx = 430
    head_top = FLOOR_Y - 0.75 * 520
    hair_tower(ctx, hx, head_top + 20, 600, t)
    squirrel(ctx, hx + 150, head_top - 330, s=0.6, t=t)
    rrect(ctx, hx + 80, head_top - 328, 150, 16, 6); shape(ctx, '#8a5a3c', lw=4)
    nadine(ctx, hx, FLOOR_Y, s=0.75, t=t, hairstyle='none', talk=(0.3 < t < d - 1.6), look=(1, 0))
    coiffeur(ctx, 870, FLOOR_Y + 10, s=0.8, t=t, look=(-1, -1), mood='shock' if t > 2.5 else 'normal')
    if t < 2.4:
        bubble(ctx, 780, 330, "Juste les pointes.", size=54, tail=(0.3, 1), pop=prog(t, 0.3, 0.3))
    else:
        bubble(ctx, 720, 300, "Attention au 2e : il y a des locataires.", size=50, tail=(-0.5, 1),
               pop=prog(t, 2.4, 0.3), maxw=560)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
