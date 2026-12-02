"""Épisode 4 : Monique et le gâteau qui monte jusqu'à l'espace."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2a import person, stamp
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep004-monique-gateau'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180

def monique(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s, t, skin='#f2c4a0', body='#5a7fc0', hair='#eeeef4', style='curly', dress=True,
           apron='#ffffff', glasses=True, seed=9, **kw)

def savant(ctx, x, y, s=1.0, t=0.0, hair='#c8c8c8', **kw):
    person(ctx, x, y, s, t, skin='#f0c09c', body='#ffffff', legs='#4b4f66', hair=hair, style='bald',
           glasses=True, seed=kw.pop('seed', 11), **kw)

def cake(ctx, x, y, w, h, t=0.0, candles=0, flames=True):
    """Gâteau au chocolat ; (x,y) = bas-centre ; h = hauteur."""
    ctx.save(); ctx.translate(x, y)
    rrect(ctx, -w / 2, -h, w, h, min(40, w * 0.15))
    g = cairo.LinearGradient(-w / 2, 0, w / 2, 0)
    g.add_color_stop_rgb(0, 0.33, 0.18, 0.1); g.add_color_stop_rgb(0.5, 0.48, 0.27, 0.15); g.add_color_stop_rgb(1, 0.3, 0.16, 0.09)
    ctx.set_source(g); ctx.fill_preserve(); fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    # couches de crème
    n = max(1, int(h / 160))
    for k in range(1, n + 1):
        yy = -k * h / (n + 1)
        rrect(ctx, -w / 2 + 6, yy - 8, w - 12, 16, 8); fill(ctx, '#f6e7d0'); ctx.fill()
    # glaçage qui coule
    ctx.move_to(-w / 2, -h + 30)
    steps = 6
    for k in range(steps + 1):
        xx = -w / 2 + k * w / steps
        ctx.line_to(xx, -h + 40 + (30 if k % 2 else 0))
    ctx.line_to(w / 2, -h + 20); ctx.line_to(w / 2, -h); ctx.line_to(-w / 2, -h); ctx.close_path()
    shape(ctx, '#3a1f12', lw=5)
    for k in range(candles):
        cx = -w * 0.35 + k * (w * 0.7 / max(1, candles - 1))
        rrect(ctx, cx - 10, -h - 80, 20, 80, 6); shape(ctx, ('#f07aa8', '#7fc8f8', '#ffe066')[k % 3], lw=4)
        if flames:
            fl = 1 + 0.15 * math.sin(t * 12 + k)
            ctx.save(); ctx.translate(cx, -h - 95); ctx.scale(1, fl)
            ctx.move_to(0, -26); ctx.curve_to(16, -6, 12, 12, 0, 14); ctx.curve_to(-12, 12, -16, -6, 0, -26)
            shape(ctx, '#ffb347', lw=3); ctx.restore()
    ctx.restore()

def kitchen(ctx, t):
    sky(ctx, '#fbe9d0', '#f3d6b0')
    for yy in range(300, FLOOR_Y, 90):
        ctx.move_to(0, yy); ctx.line_to(W, yy); fill(ctx, '#e8c9a0', 0.6); ctx.set_line_width(3); ctx.stroke()
    floor(ctx, FLOOR_Y, '#c9a27a', '#a8825c')
    for xx in range(0, W, 120):
        ctx.rectangle(xx, FLOOR_Y, 60, 60); fill(ctx, '#b48d66'); ctx.fill()
    # frigo avec photo
    rrect(ctx, 820, 400, 240, 790, 24); shape(ctx, '#f4f6fa')
    ctx.move_to(820, 640); ctx.line_to(1060, 640); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
    rrect(ctx, 860, 470, 130, 140, 6); shape(ctx, '#ffffff', lw=4)
    ctx.arc(925, 520, 28, 0, 2 * math.pi); shape(ctx, '#f2c4a0', lw=3)
    rrect(ctx, 900, 550, 50, 50, 10); shape(ctx, '#d8343f', lw=3)

def oven(ctx, x, y, t, open_=0.0, timer=None, glow=0.3):
    rrect(ctx, x, y, 360, 400, 20); shape(ctx, '#d9dce4')
    rrect(ctx, x + 20, y + 20, 320, 70, 14); shape(ctx, '#3b3540')
    if timer is not None:
        text(ctx, timer, x + 120, y + 72, 46, '#7dff9a', font='Inter Display Black')
        text(ctx, 'TH.6', x + 270, y + 70, 34, '#ffb347', font='Inter Display Black')
    rrect(ctx, x + 30, y + 120, 300, 240, 20); shape(ctx, '#3b3540')
    g = cairo.RadialGradient(x + 180, y + 240, 10, x + 180, y + 240, 160)
    g.add_color_stop_rgba(0, 1, 0.7, 0.3, glow); g.add_color_stop_rgba(1, 1, 0.4, 0.1, 0)
    rrect(ctx, x + 34, y + 124, 292, 232, 18); ctx.set_source(g); ctx.fill()

# ================= SCÈNE 0 : le gâteau de chaque année =================
def s0(ctx, t, d):
    kitchen(ctx, t)
    oven(ctx, 60, 780, t)
    monique(ctx, 440, FLOOR_Y + 20, s=0.95, t=t, mood='happy', look=(1, 0.6))
    # saladier + fouet
    rrect(ctx, 540, 1000, 270, 30, 10); shape(ctx, '#a0663c')
    ctx.move_to(570, 940); ctx.curve_to(580, 1020, 780, 1020, 790, 940); ctx.close_path(); shape(ctx, '#f4f6fa')
    ellipse(ctx, 680, 942, 108, 18); shape(ctx, '#5a321c', lw=4)
    ang = math.sin(t * 9) * 0.4
    ctx.save(); ctx.translate(680, 940); ctx.rotate(ang)
    rrect(ctx, -8, -170, 16, 130, 6); shape(ctx, '#7a4b2e', lw=4)
    ellipse(ctx, 0, -20, 26, 40); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
    ctx.restore()
    p = prog(t, 0.4, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(300, 480); ctx.rotate(-0.08); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -230, -70, 460, 140, 26); shape(ctx, '#ffe066')
        text(ctx, 'JOYEUX ANNIV', 0, 0, 52, OUT, font='Inter Display Black')
        text(ctx, 'Léo · 8 ans', 0, 48, 34, OUT)
        ctx.restore()
    stamp(ctx, 760, 330, 'COMME CHAQUE ANNÉE', prog(t, 3.4, 0.3), col='#5a7fc0', rot=0.08, size=40)

# ================= SCÈNE 1 : trente minutes, thermostat 6 =================
def s1(ctx, t, d):
    kitchen(ctx, t)
    secs = max(0, 30 * 60 - int(t / d * 30 * 60))
    oven(ctx, 330, 700, t, timer=f'{secs // 60:02d}:{secs % 60:02d}', glow=0.6 + 0.1 * math.sin(t * 5))
    # gâteau qui cuit sagement dans le four
    cake(ctx, 510, 1030, 140, 70)
    monique(ctx, 170, FLOOR_Y + 20, s=0.85, t=t, mood='normal', look=(1, 0))
    # chaise + tricot
    if t > 1.0:
        p = prog(t, 1.0, 0.3)
        ctx.save(); ctx.translate(250, 450); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -140, -60, 280, 120, 26); shape(ctx, '#ffffff')
        text(ctx, 'RAS.', 0, 20, 64, '#2f7d5a', font='Inter Display Black')
        ctx.restore()

# ================= SCÈNE 2 : ça touche le plafond =================
def s2(ctx, t, d):
    kitchen(ctx, t)
    oven(ctx, 330, 700, t, timer='00:00', glow=0.8)
    grow = ease_out_back(prog(t, 0.8, 2.2))
    h = 70 + grow * 750
    w = 140 + grow * 160
    cake(ctx, 510, 1030, w, h)
    if grow > 0.95:
        # plafond qui craque
        fill(ctx, OUT); ctx.set_line_width(6)
        ctx.move_to(360, 170); ctx.line_to(420, 210); ctx.line_to(470, 180); ctx.line_to(540, 230); ctx.line_to(600, 190); ctx.line_to(660, 220); ctx.stroke()
    rrect(ctx, 0, 140, W, 30, 0); fill(ctx, '#d9b98f'); ctx.fill()
    monique(ctx, 150, FLOOR_Y + 20, s=0.85, t=t, mood='shock' if t > 1.0 else 'normal', look=(1, -1))
    bubble(ctx, 190, 420, "Oh là là !", size=54, tail=(-0.1, 1), pop=prog(t, 1.3, 0.3)) if t > 1.3 else None

# ================= SCÈNE 3 : à travers le toit, jusqu'à l'espace =================
def s3(ctx, t, d):
    pan = ease(prog(t, 0.2, d - 1.2))
    off = pan * 2600   # la caméra monte
    # ciel → espace
    g = cairo.LinearGradient(0, -2600 + off, 0, H + off)
    g.add_color_stop_rgb(0, 0.04, 0.04, 0.12); g.add_color_stop_rgb(0.45, 0.2, 0.25, 0.55)
    g.add_color_stop_rgb(0.75, 0.56, 0.83, 1.0); g.add_color_stop_rgb(1, 1.0, 0.94, 0.8)
    ctx.set_source(g); ctx.paint()
    ctx.save(); ctx.translate(0, off)
    for i in range(40):
        sparkle(ctx, (i * 211) % W, -2600 + (i * 157) % 1500, 8 + 4 * math.sin(t * 3 + i), '#fff6c2')
    for i in range(4):
        cloud(ctx, (i * 290 + 80) % W, -900 + (i % 2) * 120, 1.2)
    # maison
    rrect(ctx, 180, 760, 720, 440, 10); shape(ctx, '#e8d2b0')
    ctx.move_to(140, 780); ctx.line_to(540, 520); ctx.line_to(940, 780); ctx.close_path(); shape(ctx, '#b5523b')
    rrect(ctx, 260, 860, 140, 130, 10); shape(ctx, '#bfe6f5'); rrect(ctx, 680, 860, 140, 130, 10); shape(ctx, '#bfe6f5')
    floor(ctx, 1200, '#6fb05a', '#4f9a4a')
    # colonne de gâteau
    cake(ctx, 540, 900, 300, 900 + 2500 * ease(prog(t, 0, d - 1)) + 1000)
    # astronaute
    ax, ay = 860, -2050 + math.sin(t * 2) * 20
    ctx.save(); ctx.translate(ax, ay); ctx.rotate(-0.2 + math.sin(t) * 0.1); ctx.scale(1.4, 1.4)
    rrect(ctx, -70, -60, 140, 170, 50); shape(ctx, '#f4f6fa')
    ctx.arc(0, -110, 85, 0, 2 * math.pi); shape(ctx, '#f4f6fa')
    ellipse(ctx, 0, -110, 60, 50); shape(ctx, '#3b4a7a', lw=5)
    ellipse(ctx, -20, -130, 18, 10); fill(ctx, '#ffffff', 0.6); ctx.fill()
    ctx.save(); ctx.translate(-70, -40); ctx.rotate(2.6 + math.sin(t * 6) * 0.3)
    rrect(ctx, -18, 0, 36, 120, 16); shape(ctx, '#f4f6fa'); ctx.restore()
    ctx.restore()
    ctx.restore()
    if t > d - 2.6:
        bubble(ctx, 850, 760, "Salut !", size=56, tail=(0.1, -1), pop=prog(t, d - 2.6, 0.3))

# ================= SCÈNE 4 : les scientifiques veulent la recette =================
def s4(ctx, t, d):
    sky(ctx, '#e6edf5', '#cfd9e6')
    floor(ctx, FLOOR_Y, '#8b93a3', '#6e7686')
    # tableau avec la fusée-gâteau
    rrect(ctx, 420, 300, 600, 420, 16); shape(ctx, '#2f4a3a')
    ctx.save(); ctx.translate(720, 680); ctx.scale(0.55, 0.55)
    cake(ctx, 0, 0, 200, 600, flames=False)
    ctx.move_to(-100, -600); ctx.line_to(0, -760); ctx.line_to(100, -600); ctx.close_path(); shape(ctx, '#d8343f')
    for sx in (-1, 1):
        ctx.move_to(sx * 100, -150); ctx.line_to(sx * 190, 0); ctx.line_to(sx * 100, 0); ctx.close_path(); shape(ctx, '#d8343f')
    ctx.restore()
    fill(ctx, '#ffffff', 0.85); ctx.set_line_width(4)
    for k in range(4):
        text(ctx, ('E = mc²', 'Th.6 × ∞', '30 min', 'beurre ?')[k], 520 if k % 2 == 0 else 900, 380 + k * 70, 34, '#ffffff', align='center')
    savant(ctx, 600, FLOOR_Y + 20, s=0.85, t=t, mood='happy', talk=0.4 < t < 3.0, look=(-1, 0), face=-1, seed=12)
    savant(ctx, 880, FLOOR_Y + 30, s=0.8, t=t, hair='#5b3a26', mood='normal', look=(-1, 0), face=-1, seed=13)
    # Monique au téléphone (médaillon)
    ctx.save(); ctx.translate(200, 820)
    ctx.arc(0, 0, 170, 0, 2 * math.pi); shape(ctx, '#fbe9d0')
    ctx.save(); ctx.arc(0, 0, 166, 0, 2 * math.pi); ctx.clip()
    monique(ctx, 0, 330, s=0.6, t=t, mood='shock' if t > 2.5 else 'normal')
    rrect(ctx, 40, -50, 36, 90, 12); shape(ctx, '#222230')
    ctx.restore(); ctx.restore()
    if t < 3.0:
        bubble(ctx, 600, 330 + 0, "La recette, madame ?", size=50, tail=(-0.2, 1), pop=prog(t, 0.3, 0.3), maxw=520) if False else None
    bubble(ctx, 560, 900 - 640, "On veut la recette !", size=52, tail=(0.1, 1), pop=prog(t, 0.4, 0.3)) if t < 3.2 else None
    stamp(ctx, 720, 790, 'PROJET FUSÉE', prog(t, 3.2, 0.3), rot=-0.1, size=50)

# ================= SCÈNE 5 : bougies dans l'espace =================
def s5(ctx, t, d):
    sky(ctx, '#05061a', '#1a1f4a')
    for i in range(45):
        sparkle(ctx, (i * 197) % W, (i * 263) % 1300, 6 + 3 * math.sin(t * 3 + i), '#fff6c2')
    # la Terre
    ctx.arc(540, 1650, 700, 0, 2 * math.pi); shape(ctx, '#3d7fd0')
    for cx, cy, r in ((300, 1050, 140), (700, 1010, 110), (520, 1150, 90)):
        ellipse(ctx, cx, cy, r, r * 0.5); fill(ctx, '#5bb55a'); ctx.fill()
    # sommet du gâteau qui dépasse
    cake(ctx, 540, 1100, 320, 520, t, candles=5, flames=t < 2.4)
    # Léo en scaphandre
    lx = 830
    person(ctx, lx, 600, s=0.55, t=t, body='#f4f6fa', legs='#f4f6fa', hair='#c97a3a', style='short', seed=15,
           mood='happy', face=-1, talk=1.6 < t < 2.6, look=(-1, 0))
    ctx.arc(lx, 600 - 0.55 * 420, 75, 0, 2 * math.pi); fill(ctx, '#bfe6f5', 0.35); ctx.fill_preserve()
    fill(ctx, '#ffffff'); ctx.set_line_width(6); ctx.stroke()
    if 1.6 < t < 2.8:
        for i in range(5):
            ctx.move_to(lx - 70 - i * 20, 360 + i * 6); ctx.line_to(lx - 150 - i * 30, 370 + i * 10)
            fill(ctx, '#ffffff', 0.7); ctx.set_line_width(5); ctx.stroke()
    # Monique sur Terre, petit médaillon
    ctx.save(); ctx.translate(200, 300)
    rrect(ctx, -150, -110, 300, 220, 30); shape(ctx, '#fbe9d0')
    ctx.save(); rrect(ctx, -146, -106, 292, 212, 28); ctx.clip()
    monique(ctx, 0, 290, s=0.6, t=t, mood='sad', talk=3.2 < t < 6.4)
    ctx.restore(); ctx.restore()
    if t > 3.4:
        bubble(ctx, 520, 450, "L'an prochain, des crêpes.", size=50, tail=(-0.6, -1), pop=prog(t, 3.4, 0.3), maxw=760)
    end_card(ctx, t, d)

SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
