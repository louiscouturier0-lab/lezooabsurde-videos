"""Personnages et accessoires partagés, lot 3 épisodes 16-19."""
import math
import cairo
from lib import *
from persos_lot2b import person, squirrel


def face(ctx, x, y, s=1.0, t=0.0, mood='normal', talk=False, look=(0, 0), seed=0, brows=True):
    """Visage simple à poser sur un objet."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    eyes(ctx, 0, 0, 30, 15, look=look, blink=blink_at(t, seed), mood=mood)
    if brows:
        fill(ctx, OUT); ctx.set_line_width(6); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        tilt = {'sad': 0.35, 'shock': -0.1, 'angry': -0.4}.get(mood, 0)
        for sx in (-1, 1):
            ctx.save(); ctx.translate(sx * 30, -32 - (10 if mood == 'shock' else 0)); ctx.rotate(sx * tilt)
            ctx.move_to(-14, 0); ctx.line_to(14, 0); ctx.stroke(); ctx.restore()
    mouth(ctx, 0, 40, 36, talk_amt(t, talk), mood)
    ctx.restore()


# ---------------- sapin ----------------
def sapin(ctx, x, y, s=1.0, t=0.0, balls='#d8343f', mood='normal', talk=False, look=(0, 0), faced=True,
          guirlande=True, col='#2f8a4e', star=True, n_balls=9, sway=0.0):
    """(x,y) = base du pot. Hauteur ~ 700*s."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s); ctx.rotate(sway)
    rrect(ctx, -90, -120, 180, 120, 14); shape(ctx, '#b5523b')
    rrect(ctx, -105, -135, 210, 34, 10); shape(ctx, '#c9684f')
    rrect(ctx, -22, -190, 44, 80, 6); shape(ctx, '#7a4b2e')
    tiers = [(-180, 300, 230), (-330, 240, 210), (-470, 175, 190), (-590, 110, 160)]
    for yb, hw, hh in tiers:
        ctx.move_to(-hw, yb); ctx.line_to(0, yb - hh); ctx.line_to(hw, yb); ctx.close_path(); shape(ctx, col)
    if guirlande:
        for k, (yb, hw, hh) in enumerate(tiers[:3]):
            ctx.move_to(-hw * 0.8, yb - 20); ctx.curve_to(-hw * 0.3, yb + 10, hw * 0.3, yb - 60, hw * 0.75, yb - 70)
            fill(ctx, '#f2c230'); ctx.set_line_width(9); ctx.stroke()
            for j in range(5):
                lx = -hw * 0.7 + j * hw * 0.35
                on = (int(t * 4) + j + k) % 2
                ctx.arc(lx, yb - 30 - j * 10, 9, 0, 2 * math.pi); fill(ctx, '#fff6c2' if on else '#ffb347'); ctx.fill()
    if balls and n_balls:
        pos = [(-200, -200), (180, -210), (-120, -360), (140, -370), (-60, -250), (70, -500), (-90, -520), (20, -400), (230, -195)]
        for i, (bx, by) in enumerate(pos[:n_balls]):
            c = balls if isinstance(balls, str) else balls[i % len(balls)]
            ctx.arc(bx, by, 26, 0, 2 * math.pi); shape(ctx, c, lw=5)
            ctx.arc(bx - 8, by - 8, 7, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.7); ctx.fill()
    if star:
        ctx.save(); ctx.translate(0, -720); ctx.rotate(math.sin(t * 2) * 0.1)
        for i in range(10):
            r = 70 if i % 2 == 0 else 30
            a = -math.pi / 2 + i * math.pi / 5
            (ctx.move_to if i == 0 else ctx.line_to)(math.cos(a) * r, math.sin(a) * r)
        ctx.close_path(); shape(ctx, '#ffd25e', lw=5); ctx.restore()
    if faced:
        face(ctx, 0, -300, 1.5, t, mood=mood, talk=talk, look=look, seed=3)
    ctx.restore()


# ---------------- salon ----------------
def salon(ctx, t, wall='#f1e4cf', floor_col='#b98b5e', floor_y=1180, window=True, night=False):
    sky(ctx, wall, wall)
    ctx.rectangle(0, 0, W, 90); fill(ctx, '#e5d3b8'); ctx.fill()
    for i in range(0, W, 90):
        ctx.rectangle(i, 90, 6, floor_y - 90); fill(ctx, '#ffffff', 0.18); ctx.fill()
    floor(ctx, floor_y, floor_col, '#8a6440')
    for i in range(0, W, 160):
        ctx.rectangle(i, floor_y, 4, 800); fill(ctx, '#8a6440', 0.5); ctx.fill()
    if window:
        rrect(ctx, 640, 260, 330, 380, 10); shape(ctx, '#1b2a4a' if night else '#bfe6f5')
        if night:
            ctx.arc(870, 340, 30, 0, 2 * math.pi); fill(ctx, '#fff3b0'); ctx.fill()
        ctx.rectangle(800, 260, 8, 380); fill(ctx, OUT); ctx.fill()
        ctx.rectangle(640, 446, 330, 8); fill(ctx, OUT); ctx.fill()


def canape(ctx, x, y, s=1.0, col='#c0516b'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -260, -300, 520, 200, 50); shape(ctx, col)
    rrect(ctx, -280, -150, 560, 120, 40); shape(ctx, col)
    for sx in (-1, 1):
        rrect(ctx, sx * 260 - 50, -230, 100, 200, 40); shape(ctx, col)
        rrect(ctx, sx * 220 - 12, -30, 24, 30, 6); shape(ctx, '#7a4b2e')
    ctx.restore()


def snowfall(ctx, t, x0=0, x1=W, y0=-50, y1=1400, n=60, seed=1, r=8, a=0.95):
    for i in range(n):
        sx = x0 + ((i * 137 + seed * 31) % 997) / 997 * (x1 - x0)
        ph = ((t * 0.18 + i * 0.0731 + seed * 0.11) % 1.0)
        yy = y0 + ph * (y1 - y0)
        xx = sx + math.sin(t * 1.5 + i) * 18
        ctx.arc(xx, yy, r * (0.6 + (i % 3) * 0.25), 0, 2 * math.pi); fill(ctx, '#ffffff', a); ctx.fill()


# ---------------- radiateur ----------------
def radiateur(ctx, x, y, s=1.0, t=0.0, temp='19', mood='normal', talk=False, heat=0.0, shake=0.0):
    ctx.save(); ctx.translate(x + math.sin(t * 40) * shake * 6, y); ctx.scale(s, s)
    col = '#f2f2f2' if heat < 0.5 else ('#ffd2b8' if heat < 0.8 else '#ff9e7a')
    for i in range(7):
        rrect(ctx, -280 + i * 80, -330, 70, 330, 30); shape(ctx, col)
    rrect(ctx, -300, -60, 600, 30, 10); shape(ctx, '#d0d0d0')
    for sx in (-1, 1):
        rrect(ctx, sx * 250 - 15, -30, 30, 30, 4); shape(ctx, '#999999')
    # écran
    rrect(ctx, 150, -470, 200, 120, 18); shape(ctx, '#222a33')
    text(ctx, temp + '°', 250, -385, 70, '#ff6b4a' if heat > 0.5 else '#7cf0a0', font='Inter Display Black')
    ctx.arc(-200, -400, 40, 0, 2 * math.pi); shape(ctx, '#bbbbbb', lw=6)
    face(ctx, -40, -210, 1.3, t, mood=mood, talk=talk, seed=5)
    if heat > 0.2:
        for k in range(4):
            ph = (t * 0.8 + k / 4) % 1
            ctx.move_to(-200 + k * 130, -350 - ph * 200)
            ctx.curve_to(-180 + k * 130, -390 - ph * 200, -220 + k * 130, -420 - ph * 200, -200 + k * 130, -460 - ph * 200)
            fill(ctx, '#ff8a5c', heat * (1 - ph)); ctx.set_line_width(10); ctx.stroke()
    ctx.restore()


def palmier(ctx, x, y, s=1.0, t=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-25, 0); ctx.curve_to(-30, -200, 10, -400, 30, -560); ctx.line_to(60, -560)
    ctx.curve_to(40, -400, 20, -200, 25, 0); ctx.close_path(); shape(ctx, '#a8743f')
    ctx.translate(45, -560)
    for i in range(6):
        a = -math.pi + i * math.pi / 5 + math.sin(t * 2 + i) * 0.06
        ctx.save(); ctx.rotate(a)
        ctx.move_to(0, 0); ctx.curve_to(80, -60, 180, -40, 240, 30); ctx.curve_to(170, 0, 90, 10, 0, 0)
        shape(ctx, '#3e9a4e', lw=5); ctx.restore()
    for dx in (-20, 20):
        ctx.arc(dx, 25, 24, 0, 2 * math.pi); shape(ctx, '#7a4b2e', lw=5)
    ctx.restore()


def perroquet(ctx, x, y, s=1.0, t=0.0, talk=False, face_dir=1):
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face_dir, s)
    ellipse(ctx, 0, 0, 60, 90); shape(ctx, '#e8402e')
    ctx.move_to(-30, 70); ctx.line_to(-50, 200); ctx.line_to(10, 80); shape(ctx, '#2f6fd6')
    ellipse(ctx, -20, 10, 35, 60); shape(ctx, '#2fb35a', lw=5)
    ctx.arc(10, -100, 50, 0, 2 * math.pi); shape(ctx, '#e8402e')
    ctx.move_to(45, -110); ctx.curve_to(95, -110, 95, -60, 60, -55); ctx.line_to(45, -80); ctx.close_path()
    shape(ctx, '#f2e6c8', lw=5)
    ellipse(ctx, 20, -115, 16, 18); shape(ctx, '#ffffff', lw=4)
    ctx.arc(24, -113, 7, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ctx.restore()


def glace(ctx, x, y, s=1.0, col='#ff9ec4'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-30, 0); ctx.line_to(0, 90); ctx.line_to(30, 0); ctx.close_path(); shape(ctx, '#e0a85a', lw=5)
    ctx.arc(0, -15, 34, 0, 2 * math.pi); shape(ctx, col, lw=5)
    ctx.restore()


# ---------------- clés ----------------
def cle(ctx, x, y, s=1.0, t=0.0, col='#e6c04a', rot=0.0, mood='happy', talk=False, faced=True, tan=False,
        tattoo=False, look=(0, 0), seed=0):
    """Clé debout : anneau en haut (visage), tige vers le bas."""
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    c = '#c98a3a' if tan else col
    rrect(ctx, -16, 30, 32, 200, 10); shape(ctx, c)
    for k, w in enumerate((50, 34, 50)):
        rrect(ctx, 10, 120 + k * 35, w, 24, 6); shape(ctx, c)
    ctx.arc(0, -40, 80, 0, 2 * math.pi); shape(ctx, c)
    ctx.arc(0, -40, 16, 0, 2 * math.pi)
    if tattoo:
        ctx.save(); ctx.translate(-5, 150)
        ctx.move_to(0, 15); ctx.curve_to(-30, -5, -15, -30, 0, -12); ctx.curve_to(15, -30, 30, -5, 0, 15)
        fill(ctx, '#d8343f'); ctx.fill(); ctx.restore()
    if faced:
        face(ctx, 0, -50, 0.9, t, mood=mood, talk=talk, look=look, seed=seed, brows=False)
    ctx.restore()


def lunettes_soleil(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for sx in (-1, 1):
        rrect(ctx, sx * 30 - 25, -15, 50, 30, 10); shape(ctx, '#111111', lw=4)
    ctx.move_to(-5, -5); ctx.line_to(5, -5); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
    ctx.restore()


def chat(ctx, x, y, s=1.0, t=0.0, col='#e08a3a', mood='normal', talk=False, look=(0, 0), face_dir=1, cap=False):
    """Chat assis, (x,y)= pieds."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face_dir, s)
    wag = math.sin(t * 3) * 0.3
    ctx.save(); ctx.translate(-60, -30); ctx.rotate(-0.4 + wag)
    ctx.move_to(0, 0); ctx.curve_to(-80, -20, -100, -120, -60, -160)
    fill(ctx, OUT); ctx.set_line_width(30); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke_preserve()
    fill(ctx, col); ctx.set_line_width(18); ctx.stroke(); ctx.restore()
    ellipse(ctx, 0, -90, 80, 95); shape(ctx, col)
    ellipse(ctx, 0, -70, 45, 55); fill(ctx, '#f7e3c8'); ctx.fill()
    for sx in (-1, 1):
        ellipse(ctx, sx * 35, -8, 30, 16); shape(ctx, col, lw=5)
    ctx.save(); ctx.translate(0, -230)
    for sx in (-1, 1):
        ctx.move_to(sx * 25, -40); ctx.line_to(sx * 70, -100); ctx.line_to(sx * 80, -20); ctx.close_path(); shape(ctx, col)
    ellipse(ctx, 0, 0, 85, 72); shape(ctx, col)
    eyes(ctx, 0, -8, 30, 15, look=look, blink=blink_at(t, 9), mood=mood)
    ctx.move_to(-8, 18); ctx.line_to(8, 18); ctx.line_to(0, 28); ctx.close_path(); fill(ctx, '#e98b9a'); ctx.fill()
    fill(ctx, OUT); ctx.set_line_width(3)
    for sx in (-1, 1):
        for k in (-1, 0, 1):
            ctx.move_to(sx * 30, 28 + k * 8); ctx.line_to(sx * 90, 22 + k * 16); ctx.stroke()
    mouth(ctx, 0, 42, 26, talk_amt(t, talk), mood)
    if cap:
        ellipse(ctx, 0, -60, 70, 26); shape(ctx, '#2f4f8a')
        rrect(ctx, -40, -100, 80, 50, 14); shape(ctx, '#2f4f8a')
        rrect(ctx, 0, -66, 90, 16, 8); shape(ctx, '#2f4f8a')
    ctx.restore()
    ctx.restore()


# ---------------- boules à neige ----------------
def boule_neige(ctx, x, y, r=120, t=0.0, inner=None, snow=0.0, base='#7a4b2e', shake=0.0):
    """(x,y) = centre de la sphère. inner(ctx, t) dessine dans un repère centré, rayon r."""
    ctx.save(); ctx.translate(x + math.sin(t * 30) * shake * 12, y)
    rrect(ctx, -r * 0.8, r * 0.75, r * 1.6, r * 0.45, r * 0.12); shape(ctx, base)
    ctx.arc(0, 0, r, 0, 2 * math.pi); fill(ctx, '#d9f1ff'); ctx.fill()
    ctx.save(); ctx.arc(0, 0, r, 0, 2 * math.pi); ctx.clip()
    ctx.rectangle(-r, r * 0.45, 2 * r, r); fill(ctx, '#ffffff'); ctx.fill()
    if inner:
        inner(ctx, t, r)
    if snow > 0:
        for i in range(int(25 * snow) + 3):
            ph = ((t * 0.25 + i * 0.137) % 1.0)
            sx = -r + ((i * 97) % 100) / 100 * 2 * r + math.sin(t * 2 + i) * 6
            ctx.arc(sx, -r + ph * 2 * r, max(2, r * 0.035), 0, 2 * math.pi); fill(ctx, '#ffffff'); ctx.fill()
    ctx.restore()
    ctx.arc(0, 0, r, 0, 2 * math.pi); fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    ctx.arc(-r * 0.4, -r * 0.4, r * 0.18, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.6); ctx.fill()
    ctx.restore()


def maisonnette(ctx, x, y, s=1.0, wall='#f3e0c0', roof='#b5523b'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -60, -90, 120, 90, 6); shape(ctx, wall, lw=5)
    ctx.move_to(-75, -85); ctx.line_to(0, -150); ctx.line_to(75, -85); ctx.close_path(); shape(ctx, roof, lw=5)
    rrect(ctx, -15, -50, 30, 50, 4); shape(ctx, '#7a4b2e', lw=4)
    rrect(ctx, 25, -70, 25, 25, 4); shape(ctx, '#ffe08a', lw=4)
    ctx.restore()


def mini_sapin(ctx, x, y, s=1.0, col='#2f8a4e'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for yb, hw in ((0, 60), (-50, 45), (-95, 30)):
        ctx.move_to(-hw, yb); ctx.line_to(0, yb - 70); ctx.line_to(hw, yb); ctx.close_path(); shape(ctx, col, lw=5)
    ctx.restore()


def eglise(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -90, -220, 180, 220, 6); shape(ctx, '#e8dcc6')
    rrect(ctx, -40, -380, 80, 170, 4); shape(ctx, '#e8dcc6')
    ctx.move_to(-55, -375); ctx.line_to(0, -470); ctx.line_to(55, -375); ctx.close_path(); shape(ctx, '#6d4430')
    ctx.rectangle(-4, -520, 8, 50); fill(ctx, OUT); ctx.fill(); ctx.rectangle(-18, -505, 36, 8); ctx.fill()
    ctx.arc(0, -300, 22, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=4)
    rrect(ctx, -30, -90, 60, 90, 30); shape(ctx, '#7a4b2e')
    ctx.restore()
