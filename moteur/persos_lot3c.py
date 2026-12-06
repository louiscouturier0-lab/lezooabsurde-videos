"""Personnages et accessoires du lot 3 (épisodes 24-26 : réveil, loto, bonhomme de neige)."""
import math
import cairo
from lib import *
from persos_lot2b import person


# ---------------- décors ----------------
def room(ctx, wall='#f3e3c8', stripe='#ead3ad', floor_col='#b98a5e', floor_y=1180, night=False):
    ctx.rectangle(0, -300, W, floor_y + 300); fill(ctx, wall); ctx.fill()
    for i in range(0, W, 90):
        ctx.rectangle(i, -300, 40, floor_y + 300); fill(ctx, stripe); ctx.fill()
    floor(ctx, floor_y, floor_col, '#8c6440')
    if night:
        dark(ctx, 0.35)


def dark(ctx, a):
    if a > 0:
        ctx.set_source_rgba(0.03, 0.03, 0.12, a); ctx.paint()


def window(ctx, x, y, w=260, h=300, sky_top='#8fd3ff', sky_bot='#ffe7b8', snow=False, t=0.0):
    rrect(ctx, x, y, w, h, 12); shape(ctx, '#ffffff')
    ctx.save(); rrect(ctx, x + 18, y + 18, w - 36, h - 36, 6); ctx.clip()
    g = cairo.LinearGradient(0, y, 0, y + h)
    g.add_color_stop_rgba(0, *hexc(sky_top)); g.add_color_stop_rgba(1, *hexc(sky_bot))
    ctx.set_source(g); ctx.paint()
    if snow:
        snowflakes(ctx, t, x, x + w, y, y + h, n=18)
    ctx.restore()
    fill(ctx, OUT); ctx.set_line_width(8)
    ctx.move_to(x + w / 2, y + 18); ctx.line_to(x + w / 2, y + h - 18); ctx.stroke()
    ctx.move_to(x + 18, y + h / 2); ctx.line_to(x + w - 18, y + h / 2); ctx.stroke()


def door(ctx, x, y, w=240, h=480, open_=0.0, col='#8a5a3a'):
    """(x,y) = coin bas-gauche du chambranle. open_ 0..1"""
    rrect(ctx, x - 14, y - h - 14, w + 28, h + 14, 8); shape(ctx, '#e8d8bc')
    ctx.rectangle(x, y - h, w, h); fill(ctx, '#2b2118'); ctx.fill()
    dw = w * (1 - 0.8 * ease(open_))
    rrect(ctx, x, y - h, dw, h, 6); shape(ctx, col)
    if dw > 60:
        ctx.arc(x + dw - 30, y - h / 2, 12, 0, 2 * math.pi); shape(ctx, '#f2c230', lw=4)


def snowflakes(ctx, t, x0=0, x1=W, y0=-200, y1=1300, n=50, col='#ffffff'):
    for i in range(n):
        r = (i * 7919) % 1000 / 1000
        r2 = (i * 3571) % 1000 / 1000
        x = x0 + r * (x1 - x0) + math.sin(t * 1.5 + i) * 20
        y = y0 + ((t * (60 + r2 * 60) + r2 * (y1 - y0)) % (y1 - y0))
        ctx.arc(x, y, 5 + r2 * 6, 0, 2 * math.pi); fill(ctx, col, 0.9); ctx.fill()


def snow_ground(ctx, y=1180):
    ctx.move_to(0, y)
    for i in range(0, W + 120, 120):
        ctx.curve_to(i + 30, y - 25, i + 90, y - 25, i + 120, y)
    ctx.line_to(W, H); ctx.line_to(0, H); ctx.close_path()
    fill(ctx, '#f4f8ff'); ctx.fill_preserve(); fill(ctx, '#c9d6ea'); ctx.set_line_width(6); ctx.stroke()


def pop(ctx, s, x, y, size, p, col='#ffe066', bg='#111111', rot=-0.06):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); k = ease_out_back(p); ctx.scale(k, k)
    w = text_width(ctx, s, size) + 60
    rrect(ctx, -w / 2, -size * 0.85, w, size * 1.4, 18); shape(ctx, bg, lw=5)
    text(ctx, s, 0, size * 0.3, size, col, font='Inter Display Black')
    ctx.restore()


# ---------------- réveil ----------------
def alarm(ctx, x, y, s=1.0, t=0.0, ring=False, mood='normal', sleep=False, label='07:00', phone=False):
    """Réveil rond à deux cloches. (x,y) = pieds."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if ring:
        ctx.rotate(math.sin(t * 50) * 0.08)
    for sx in (-1, 1):
        rrect(ctx, sx * 70 - 8, -40, 16, 40, 6); shape(ctx, '#4a4a55')
    for sx in (-1, 1):
        ctx.arc(sx * 85, -270, 50, math.pi, 2 * math.pi); ctx.close_path(); shape(ctx, '#d8343f')
    ctx.arc(0, -150, 140, 0, 2 * math.pi); shape(ctx, '#d8343f')
    ctx.arc(0, -150, 110, 0, 2 * math.pi); shape(ctx, '#fffaf0', lw=5)
    # écran
    rrect(ctx, -70, -100, 140, 50, 10); shape(ctx, '#222222', lw=4)
    text(ctx, label, 0, -62, 36, '#ff5a5a', font='Inter Display Black')
    # visage
    if sleep:
        fill(ctx, OUT); ctx.set_line_width(6)
        for sx in (-1, 1):
            ctx.arc(sx * 38, -185, 18, 0.1 * math.pi, 0.9 * math.pi); ctx.stroke()
    else:
        eyes(ctx, 0, -185, 38, 18, blink=blink_at(t, 3), mood='shock' if mood == 'shock' else 'normal')
    if mood == 'angry':
        fill(ctx, OUT); ctx.set_line_width(8); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        for sx in (-1, 1):
            ctx.save(); ctx.translate(sx * 38, -222); ctx.rotate(sx * -0.45)
            ctx.move_to(-22, 0); ctx.line_to(22, 0); ctx.stroke(); ctx.restore()
    mouth(ctx, 0, -130, 40, talk_amt(t, ring and not sleep) * 0.6 if mood != 'angry' else 0,
          'sad' if mood == 'angry' else ('happy' if sleep else mood))
    if ring:
        fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        for sx in (-1, 1):
            for k in range(3):
                r = 190 + k * 35
                ctx.arc(0, -200, r, (-0.5 + sx * 0.28) * math.pi - 0.12, (-0.5 + sx * 0.28) * math.pi + 0.12); ctx.stroke()
    if phone:
        ctx.save(); ctx.translate(130, -170); ctx.rotate(0.3)
        rrect(ctx, -30, -60, 60, 120, 12); shape(ctx, '#333333')
        rrect(ctx, -22, -48, 44, 85, 6); fill(ctx, '#8fd3ff'); ctx.fill()
        ctx.restore()
    if sleep:
        for k in range(3):
            ph = (t * 0.6 + k / 3) % 1
            text(ctx, 'z', 150 + ph * 80, -280 - ph * 160, 40 + k * 10, '#3d6fb6', font='Inter Display Black')
    ctx.restore()


def nightstand(ctx, x, y):
    rrect(ctx, x - 120, y - 200, 240, 200, 10); shape(ctx, '#a0714a')
    rrect(ctx, x - 100, y - 170, 200, 60, 8); shape(ctx, '#b98a5e', lw=5)
    ctx.arc(x, y - 140, 8, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()


def bed_with_sleeper(ctx, x, y, t, mood='normal', look=(0, 0), arm_out=0.0, blanket='#5b8fd6'):
    """Lit vu de côté, tête à droite. (x,y) = bas du lit côté pieds (gauche)."""
    L = 640
    rrect(ctx, x - 20, y - 260, 40, 260, 10); shape(ctx, '#7a4b2e')
    rrect(ctx, x + L - 20, y - 380, 50, 380, 12); shape(ctx, '#7a4b2e')
    rrect(ctx, x, y - 170, L, 90, 10); shape(ctx, '#ffffff')
    ellipse(ctx, x + L - 110, y - 200, 110, 50); shape(ctx, '#ffffff')
    # tête (allongée)
    ctx.save(); ctx.translate(x + L - 130, y - 250); ctx.rotate(-0.25)
    ellipse(ctx, 0, 0, 82, 80); shape(ctx, '#f2c4a0')
    ctx.move_to(70, 40); ctx.curve_to(110, -20, 60, -90, 0, -82); ctx.curve_to(40, -40, 50, 0, 70, 40)
    shape(ctx, '#5b3a26', lw=5)
    eyes(ctx, -18, -5, 28, 13, look=look, blink=0 if mood in ('shock', 'angry') else 1, mood=mood if mood == 'shock' else 'normal')
    mouth(ctx, -15, 40, 34, 0, 'sad' if mood == 'normal' else mood)
    ctx.restore()
    # bras qui sort vers le réveil
    if arm_out > 0:
        ctx.save(); ctx.translate(x + L - 60, y - 210); ctx.rotate(-1.6 + 0.6 * (1 - arm_out))
        rrect(ctx, -18, 0, 36, 80 + 140 * arm_out, 18); shape(ctx, '#f6f0e0')
        ctx.arc(0, 90 + 140 * arm_out, 24, 0, 2 * math.pi); shape(ctx, '#f2c4a0')
        ctx.restore()
    # couverture
    ctx.move_to(x + 10, y - 90)
    ctx.curve_to(x + 40, y - 260, x + 350, y - 300, x + L - 190, y - 230)
    ctx.line_to(x + L - 150, y - 90); ctx.close_path(); shape(ctx, blanket)
    for k in range(4):
        ctx.arc(x + 120 + k * 120, y - 150 - (k % 2) * 30, 14, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.6); ctx.fill()


# ---------------- fanfare ----------------
def trumpet(ctx, x, y, s=1.0, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, 0, -10, 150, 20, 8); shape(ctx, '#f2c230', lw=5)
    ctx.move_to(140, -12); ctx.line_to(210, -45); ctx.line_to(210, 45); ctx.line_to(140, 12); ctx.close_path()
    shape(ctx, '#f2c230', lw=5)
    ctx.restore()


def drum(ctx, x, y, s=1.0, t=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -90, -70, 180, 140, 20); shape(ctx, '#d8343f')
    ellipse(ctx, 0, -70, 90, 25); shape(ctx, '#fffaf0')
    fill(ctx, '#f2c230'); ctx.set_line_width(6)
    for k in range(4):
        ctx.move_to(-90 + k * 60, -60); ctx.line_to(-60 + k * 60, 60); ctx.stroke()
    for sx in (-1, 1):
        a = math.sin(t * 12 + sx) * 0.4
        ctx.save(); ctx.translate(sx * 40, -110); ctx.rotate(a)
        rrect(ctx, -5, -60, 10, 70, 4); shape(ctx, '#e8d29a', lw=3)
        ctx.restore()
    ctx.restore()


def musician(ctx, x, y, s, t, inst='trumpet', col='#d8343f', seed=0, walk=0.0, face=1):
    person(ctx, x, y, s=s, t=t, top=col, legs='#2b2b44', hair='#5b3a26', mood='happy', seed=seed,
           walk=walk, face=face, arms='hold')
    # shako
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    rrect(ctx, -70, -560, 140, 110, 14); shape(ctx, '#2b2b44')
    ctx.arc(0, -570, 18, 0, 2 * math.pi); shape(ctx, '#f2c230', lw=4)
    if inst == 'trumpet':
        trumpet(ctx, 30, -340, 1.0, -0.25 + math.sin(t * 6 + seed) * 0.05)
    else:
        drum(ctx, 0, -200, 0.9, t)
    ctx.restore()
    if inst == 'trumpet':
        notes_fx(ctx, t + seed, x + 250 * s * face, y - 420 * s, n=3)


def notes_fx(ctx, t, x, y, n=4, col='#2b2118'):
    for i in range(n):
        ph = (t * 0.7 + i / n) % 1
        xx = x + math.sin(i * 2.1 + t * 2) * 60
        yy = y - ph * 220
        ctx.save(); ctx.translate(xx, yy); ctx.rotate(-0.2)
        ellipse(ctx, 0, 0, 16, 12); fill(ctx, col, 1 - ph); ctx.fill()
        ctx.rectangle(12, -55, 6, 55); ctx.fill()
        ctx.restore()


def tuba(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.arc(0, 0, 150, 0, 2 * math.pi); shape(ctx, '#f2c230')
    ctx.arc(0, 0, 105, 0, 2 * math.pi); shape(ctx, '#2b2118', lw=4)
    ctx.arc(-20, -30, 40, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.25); ctx.fill()
    ctx.restore()


def elephant(ctx, x, y, s=1.0, t=0.0, face=1, walk=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    for k, dx in enumerate((-150, -70, 70, 150)):
        sw = math.sin(walk * math.pi + k * math.pi) * 15 if walk else 0
        rrect(ctx, dx - 35 + sw, -200, 70, 200, 20); shape(ctx, '#9aa3b5')
    ellipse(ctx, 0, -280, 230, 150); shape(ctx, '#9aa3b5')
    ctx.save(); ctx.translate(230, -350)
    ellipse(ctx, -30, 0, 90, 120); shape(ctx, '#8a92a6')  # oreille
    ctx.arc(40, 0, 95, 0, 2 * math.pi); shape(ctx, '#9aa3b5')
    a = math.sin(t * 3) * 0.3
    ctx.save(); ctx.translate(110, 40); ctx.rotate(a)
    ctx.move_to(-20, 0); ctx.curve_to(10, 80, 60, 120, 90, 60); ctx.line_to(110, 70)
    ctx.curve_to(80, 160, -10, 120, -50, 20); ctx.close_path(); shape(ctx, '#9aa3b5')
    ctx.restore()
    eyes(ctx, 50, -20, 28, 14, blink=blink_at(t, 9), mood='happy')
    ctx.restore()
    ctx.restore()


# ---------------- loto ----------------
def cow(ctx, x, y, s=1.0, t=0.0, sit=False, talk=False, mood='happy', sash=None, face=1, ribbon=False, look=(0, 0)):
    """Josette. (x,y) = pieds. sit=True : assise à table (on ne voit que le haut)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    if not sit:
        for dx in (-140, -80, 80, 140):
            rrect(ctx, dx - 25, -180, 50, 180, 16); shape(ctx, '#ffffff')
            rrect(ctx, dx - 25, -30, 50, 30, 8); shape(ctx, '#3a2a22')
        ellipse(ctx, 0, -270, 210, 130); shape(ctx, '#ffffff')
        for cx_, cy_, r in ((-90, -300, 50), (40, -230, 40), (120, -310, 35)):
            ellipse(ctx, cx_, cy_, r, r * 0.8); fill(ctx, '#2b2118'); ctx.fill()
        ellipse(ctx, 110, -180, 40, 25); shape(ctx, '#f5a8b8', lw=5)
        hx, hy = 210, -360
    else:
        rrect(ctx, -110, -330, 220, 330, 90); shape(ctx, '#ffffff')
        ellipse(ctx, -40, -230, 45, 38); fill(ctx, '#2b2118'); ctx.fill()
        ellipse(ctx, 50, -120, 35, 30); fill(ctx, '#2b2118'); ctx.fill()
        hx, hy = 0, -430
    if sash:
        ctx.save(); ctx.translate(0 if sit else 0, -230 if sit else -280); ctx.rotate(-0.6)
        ctx.rectangle(-170, -25, 340, 50); shape(ctx, '#3d6fb6', lw=4)
        ctx.rectangle(-170, -8, 340, 16); fill(ctx, '#ffffff'); ctx.fill()
        ctx.restore()
    ctx.save(); ctx.translate(hx, hy)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 70, -80); ctx.rotate(sx * 0.5)
        ellipse(ctx, 0, 0, 22, 45); shape(ctx, '#f2e6c8', lw=5); ctx.restore()
        ellipse(ctx, sx * 105, -30, 45, 22); shape(ctx, '#ffffff', lw=5)
    ellipse(ctx, 0, 0, 100, 110); shape(ctx, '#ffffff')
    ellipse(ctx, -40, -40, 35, 28); fill(ctx, '#2b2118'); ctx.fill()
    ellipse(ctx, 0, 70, 85, 55); shape(ctx, '#f5a8b8')
    for sx in (-1, 1):
        ellipse(ctx, sx * 30, 70, 10, 14); fill(ctx, '#b0566a'); ctx.fill()
    ctx.rectangle(-60, -20, 120, 30); fill(ctx, '#ffffff'); ctx.fill()
    eyes(ctx, 0, -10, 38, 17, look=look, blink=blink_at(t, 5), mood=mood)
    if talk:
        ellipse(ctx, 0, 110, 30, 8 + 14 * talk_amt(t, True)); shape(ctx, '#7a2a2a', lw=4)
    ctx.restore()
    if ribbon:
        ctx.save(); ctx.translate(hx - 20, hy + 120)
        for sx in (-1, 1):
            ctx.move_to(0, 0); ctx.line_to(sx * 60, -35); ctx.line_to(sx * 60, 35); ctx.close_path(); shape(ctx, '#d8343f', lw=5)
        ctx.arc(0, 0, 18, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=5)
        ctx.restore()
    ctx.restore()


def loto_card(ctx, x, y, s=1.0, rot=0.0, marks=(), col='#ffe8a8'):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -150, -60, 300, 120, 8); shape(ctx, col, lw=5)
    nums = [3, 17, 25, 42, 58, 61, 79, 84, 90]
    for i in range(9):
        cx = -120 + (i % 5) * 60; cy = -25 + (i // 5) * 55
        text(ctx, str(nums[i]), cx, cy + 12, 30, OUT, font='Inter Display Black')
        if i in marks:
            ctx.arc(cx, cy, 22, 0, 2 * math.pi); fill(ctx, '#d8343f', 0.75); ctx.fill()
    ctx.restore()


def salle(ctx, t, floor_y=1180):
    room(ctx, '#f6e7c4', '#efd9ae', '#c99a62', floor_y)
    # guirlande de fanions
    for i in range(12):
        x = 40 + i * 90
        yy = 140 + math.sin(i * 0.6) * 10
        ctx.move_to(x, yy); ctx.line_to(x + 80, yy); ctx.line_to(x + 40, yy + 70); ctx.close_path()
        shape(ctx, ['#d8343f', '#3d6fb6', '#f2c230', '#4fa34a'][i % 4], lw=4)
    rrect(ctx, 140, 230, 800, 120, 20); shape(ctx, '#3d6fb6')
    text(ctx, 'GRAND LOTO DU VENDREDI', 540, 310, 52, '#ffe066', font='Inter Display Black')


def table(ctx, x, y, w=700):
    rrect(ctx, x - w / 2, y, w, 40, 10); shape(ctx, '#e8e2d6')
    ctx.rectangle(x - w / 2 + 6, y + 30, w - 12, 190); fill(ctx, '#d8343f'); ctx.fill()
    for i in range(int(w / 60)):
        ctx.rectangle(x - w / 2 + 6 + i * 60, y + 30, 30, 190); fill(ctx, '#ffffff', 0.85); ctx.fill()


# ---------------- neige ----------------
def snowman(ctx, x, y, s=1.0, t=0.0, mood='happy', talk=False, arms='down', scarf=True, built=1.0,
            look=(0, 0), hat=False, glasses=False, walk=0.0, face=1):
    """Bonhomme de neige. built 0..1 = construction progressive."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    ctx.translate(0, -abs(math.sin(walk * math.pi)) * 12 if walk else 0)
    if walk:
        ctx.rotate(math.sin(walk * math.pi) * 0.06)
    b1, b2, b3 = clamp(built * 3), clamp(built * 3 - 1), clamp(built * 3 - 2)
    if b1 > 0:
        r = 160 * b1
        ctx.arc(0, -r, r, 0, 2 * math.pi); shape(ctx, '#ffffff')
    if b2 > 0:
        r = 115 * b2
        ctx.arc(0, -300 - r + 20, r, 0, 2 * math.pi); shape(ctx, '#ffffff')
        for k in range(3 if b2 >= 1 else 0):
            ctx.arc(0, -340 + k * 50 - 60, 12, 0, 2 * math.pi); fill(ctx, '#2b2118'); ctx.fill()
    if b3 > 0:
        r = 85 * b3
        hy = -510 - 60
        ctx.arc(0, hy + (85 - r), r, 0, 2 * math.pi); shape(ctx, '#ffffff')
        if b3 >= 1:
            for sx in (-1, 1):
                ctx.arc(sx * 30 + look[0] * 6, hy - 15 + look[1] * 6, 12, 0, 2 * math.pi); fill(ctx, '#2b2118'); ctx.fill()
            if mood == 'shock':
                pass
            ctx.move_to(0, hy + 5); ctx.line_to(95, hy + 20); ctx.line_to(0, hy + 30); ctx.close_path()
            shape(ctx, '#f08a2b', lw=5)
            if talk:
                ellipse(ctx, 0, hy + 50, 22, 6 + 12 * talk_amt(t, True)); shape(ctx, '#2b2118', lw=3)
            else:
                for k in range(5):
                    a = math.pi * (0.25 + k * 0.125)
                    ctx.arc(math.cos(a) * 45, hy + 10 + math.sin(a) * 45, 6, 0, 2 * math.pi); fill(ctx, '#2b2118'); ctx.fill()
            if glasses:
                rrect(ctx, -70, hy - 40, 60, 40, 10); shape(ctx, '#2b2118', lw=3)
                rrect(ctx, 10, hy - 40, 60, 40, 10); shape(ctx, '#2b2118', lw=3)
                ctx.move_to(-10, hy - 25); ctx.line_to(10, hy - 25); fill(ctx, '#2b2118'); ctx.set_line_width(5); ctx.stroke()
            if hat:
                rrect(ctx, -60, hy - 160, 120, 100, 8); shape(ctx, '#2b2118')
                rrect(ctx, -90, hy - 75, 180, 22, 8); shape(ctx, '#2b2118')
            if scarf:
                rrect(ctx, -90, hy + 60, 180, 40, 18); shape(ctx, '#d8343f')
                rrect(ctx, 30, hy + 80, 40, 120, 14); shape(ctx, '#d8343f')
    if b2 >= 1:
        fill(ctx, '#6b4226'); ctx.set_line_width(10); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        for sx in (-1, 1):
            if arms == 'up' or (arms == 'wave' and sx == 1):
                ang = -0.8 + (math.sin(t * 8) * 0.25 if arms == 'wave' else 0)
            elif arms == 'knock' and sx == 1:
                ang = -0.2 + math.sin(t * 10) * 0.25
            else:
                ang = 0.5
            ctx.save(); ctx.translate(sx * 100, -400); ctx.scale(sx, 1); ctx.rotate(ang)
            ctx.move_to(0, 0); ctx.line_to(150, 0); ctx.stroke()
            ctx.move_to(110, 0); ctx.line_to(140, -30); ctx.stroke()
            ctx.restore()
    ctx.restore()


def car(ctx, x, y, s=1.0, col='#3d6fb6', snow=0.0, clean_wind=False):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -260, -170, 520, 120, 40); shape(ctx, col)
    ctx.move_to(-160, -165); ctx.line_to(-110, -280); ctx.line_to(120, -280); ctx.line_to(190, -165); ctx.close_path()
    shape(ctx, col)
    ctx.move_to(-135, -170); ctx.line_to(-100, -255); ctx.line_to(0, -255); ctx.line_to(0, -170); ctx.close_path()
    shape(ctx, '#bfe6f5', lw=5)
    ctx.move_to(20, -170); ctx.line_to(20, -255); ctx.line_to(110, -255); ctx.line_to(160, -170); ctx.close_path()
    shape(ctx, '#bfe6f5', lw=5)
    for wx in (-150, 150):
        ctx.arc(wx, -50, 55, 0, 2 * math.pi); shape(ctx, '#2b2118')
        ctx.arc(wx, -50, 22, 0, 2 * math.pi); shape(ctx, '#bbbbbb', lw=4)
    if snow > 0:
        ctx.move_to(-130, -275)
        ctx.curve_to(-120, -275 - 80 * snow, 130, -275 - 90 * snow, 130, -275)
        ctx.close_path(); shape(ctx, '#ffffff', lw=5)
        ctx.move_to(-265, -160); ctx.curve_to(-250, -160 - 50 * snow, -150, -160 - 50 * snow, -150, -165)
        ctx.close_path(); shape(ctx, '#ffffff', lw=5)
        if not clean_wind:
            ctx.move_to(20, -170); ctx.line_to(20, -255); ctx.line_to(110, -255); ctx.line_to(160, -170); ctx.close_path()
            shape(ctx, '#ffffff', lw=5)
    ctx.restore()


def credit_card(ctx, x, y, s=1.0, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -90, -55, 180, 110, 12); shape(ctx, '#2f5d8a', lw=5)
    rrect(ctx, -70, -30, 40, 30, 5); shape(ctx, '#f2c230', lw=3)
    text(ctx, 'HERVÉ', 20, 35, 26, '#ffffff', font='Inter Display Black')
    ctx.restore()


def zoom(ctx, k, cx=540, cy=1000):
    ctx.translate(cx, cy); ctx.scale(k, k); ctx.translate(-cx, -cy)
