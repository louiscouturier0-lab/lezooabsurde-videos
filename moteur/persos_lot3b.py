"""Personnages / décors du lot 3 (épisodes 20-23 : parcmètre, aspirateur, pull, piscine)."""
import math
import cairo
from lib import *
from persos_lot2b import person, pigeon

FLOOR_Y = 1180


def label(ctx, txt, x, y, size, p=1.0, col='#ffe066', bg='#111111', rot=-0.05, pad=26):
    """Panneau texte qui « pop »."""
    if p <= 0:
        return
    w = text_width(ctx, txt, size) + pad * 2
    h = size * 1.5
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); k = ease_out_back(clamp(p)); ctx.scale(k, k)
    rrect(ctx, -w / 2, -h / 2, w, h, 18); shape(ctx, bg, lw=5)
    text(ctx, txt, 0, size * 0.36, size, col, font='Inter Display Black')
    ctx.restore()


def stamp(ctx, txt, x, y, size, p, col='#d8343f', rot=-0.15):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot)
    k = 1 + 1.5 * (1 - ease(clamp(p))); ctx.scale(k, k)
    w = text_width(ctx, txt, size) + 50
    h = size * 1.5
    a = clamp(p * 2)
    rrect(ctx, -w / 2, -h / 2, w, h, 12); fill(ctx, col, a); ctx.set_line_width(10); ctx.stroke()
    ctx.move_to(0, 0)
    text(ctx, txt, 0, size * 0.36, size, hexc_str(col), font='Inter Display Black')
    ctx.restore()


def hexc_str(c):
    return c


# ---------------- décors ----------------
def street(ctx, t, night=False):
    sky(ctx, '#8fd3ff', '#e6f4ff')
    cloud(ctx, 200 + t * 10, 230, 0.8); cloud(ctx, 820 - t * 6, 380, 0.6)
    cols = (('#f0dcc0', '#9c4a36'), ('#e5e0d0', '#5e6b80'), ('#f3d7c8', '#7a4b2e'))
    for i, (c, r) in enumerate(cols):
        hx = -30 + i * 380
        rrect(ctx, hx, 560, 360, 560, 6); shape(ctx, c)
        ctx.rectangle(hx - 15, 540, 390, 40); shape(ctx, r)
        for wx in (40, 210):
            for wy in (630, 830):
                rrect(ctx, hx + wx, wy, 100, 130, 8); shape(ctx, '#bfe6f5', lw=5)
                ctx.rectangle(hx + wx - 12, wy, 12, 130); fill(ctx, '#4f7a5a'); ctx.fill()
                ctx.rectangle(hx + wx + 100, wy, 12, 130); fill(ctx, '#4f7a5a'); ctx.fill()
    floor(ctx, 1100, '#b9b4ab', '#8f8a82')   # trottoir
    ctx.rectangle(0, 1180, W, 800); fill(ctx, '#55585f'); ctx.fill()  # route
    for k in range(6):
        ctx.rectangle(k * 220 - 40, 1300, 120, 14); fill(ctx, '#ffffff', 0.8); ctx.fill()


def parking_lines(ctx, x0, x1):
    for x in (x0, x1):
        ctx.rectangle(x - 6, 1180, 12, 170); fill(ctx, '#ffffff'); ctx.fill()


def car(ctx, x, y, s=1.0, col='#3d6fb6', tag=None):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -260, -170, 520, 130, 40); shape(ctx, col)
    ctx.move_to(-160, -165); ctx.curve_to(-130, -270, 120, -270, 160, -165); ctx.close_path(); shape(ctx, col)
    ctx.move_to(-130, -170); ctx.curve_to(-105, -245, -10, -245, -10, -245); ctx.line_to(-10, -170); ctx.close_path()
    shape(ctx, '#bfe6f5', lw=5)
    ctx.move_to(10, -170); ctx.line_to(10, -245); ctx.curve_to(100, -245, 125, -200, 130, -170); ctx.close_path()
    shape(ctx, '#bfe6f5', lw=5)
    for wx in (-160, 160):
        ctx.arc(wx, -40, 55, 0, 2 * math.pi); shape(ctx, '#2b2b30')
        ctx.arc(wx, -40, 22, 0, 2 * math.pi); shape(ctx, '#c9ccd6', lw=4)
    ellipse(ctx, 245, -120, 18, 14); shape(ctx, '#fff3b0', lw=4)
    if tag:
        ctx.save(); ctx.translate(0, -300); ctx.rotate(0.06)
        fill(ctx, OUT); ctx.set_line_width(4); ctx.move_to(0, 80); ctx.line_to(0, 40); ctx.stroke()
        rrect(ctx, -150, -40, 300, 80, 14); shape(ctx, '#ffe066')
        text(ctx, tag, 0, 16, 44, '#d8343f', font='Inter Display Black')
        ctx.restore()
    ctx.restore()


def parcmetre(ctx, x, y, s=1.0, t=0.0, screen='', mood='normal', talk=False, arm=None, hammer=0.0, screen_col='#9fe0a0'):
    """Parcmètre avec visage. (x,y)=pied."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -22, -330, 44, 330, 10); shape(ctx, '#6c7380')
    rrect(ctx, -120, -640, 240, 330, 40); shape(ctx, '#5a8fd0')
    rrect(ctx, -95, -610, 190, 95, 14); shape(ctx, '#1d2b22', lw=5)
    if screen:
        sz = 44
        while text_width(ctx, screen, sz) > 165 and sz > 14:
            sz -= 2
        text(ctx, screen, 0, -548, sz, screen_col, font='Inter Display Black')
    # visage
    eyes(ctx, 0, -460, 42, 18, blink=blink_at(t, 5), mood=mood)
    fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    tilt = {'angry': -0.4, 'sad': 0.35}.get(mood, 0.1)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 42, -495); ctx.rotate(sx * tilt)
        ctx.move_to(-18, 0); ctx.line_to(18, 0); ctx.stroke(); ctx.restore()
    mouth(ctx, 0, -395, 50, talk_amt(t, talk), 'happy' if mood == 'proud' else mood)
    rrect(ctx, 60, -380, 40, 12, 6); fill(ctx, OUT); ctx.fill()  # fente
    if arm == 'hammer':
        ctx.save(); ctx.translate(120, -470); ctx.rotate(-0.6 - hammer * 1.1)
        rrect(ctx, -10, -10, 150, 20, 10); shape(ctx, '#6c7380')
        rrect(ctx, 120, -12, 18, 24, 6)
        rrect(ctx, 130, -30, 16, 150, 6); shape(ctx, '#7a4b2e', lw=4)
        rrect(ctx, 100, -60, 80, 50, 10); shape(ctx, '#a0663a', lw=5)
        ctx.restore()
    elif arm == 'hand':
        ctx.save(); ctx.translate(120, -470); ctx.rotate(-0.3 + math.sin(t * 6) * 0.15)
        rrect(ctx, -10, -10, 150, 20, 10); shape(ctx, '#6c7380')
        ctx.arc(150, 0, 28, 0, 2 * math.pi); shape(ctx, '#c9ccd6', lw=5)
        ctx.restore()
    ctx.restore()


def coin(ctx, x, y, r=26):
    ctx.arc(x, y, r, 0, 2 * math.pi); shape(ctx, '#f2c230', lw=5)
    text(ctx, '€', x, y + r * 0.4, r * 1.1, '#9a6b10', font='Inter Display Black')


def room(ctx, wall='#f3e3c8', floorc='#c79a6b', window=True, t=0.0):
    ctx.rectangle(0, -400, W, FLOOR_Y + 400); fill(ctx, wall); ctx.fill()
    for k in range(9):
        ctx.rectangle(k * 130 + 20, -400, 40, FLOOR_Y + 400); fill(ctx, '#000000', 0.03); ctx.fill()
    floor(ctx, FLOOR_Y, floorc, '#a57a50')
    for k in range(8):
        ctx.rectangle(0, FLOOR_Y + 40 + k * 90, W, 4); fill(ctx, '#000000', 0.08); ctx.fill()
    if window:
        rrect(ctx, 640, 330, 300, 330, 10); shape(ctx, '#bfe6f5')
        ctx.rectangle(785, 330, 10, 330); fill(ctx, OUT); ctx.fill()
        ctx.rectangle(640, 490, 300, 10); fill(ctx, OUT); ctx.fill()


def sofa(ctx, x, y, s=1.0, col='#c0516b'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -260, -330, 520, 220, 50); shape(ctx, col)
    rrect(ctx, -300, -190, 600, 150, 40); shape(ctx, col)
    for sx in (-1, 1):
        rrect(ctx, sx * 290 - 50, -250, 100, 220, 40); shape(ctx, col)
        rrect(ctx, sx * 230 - 15, -40, 30, 40, 6); shape(ctx, '#7a4b2e', lw=4)
    ctx.restore()


def chat(ctx, x, y, s=1.0, t=0.0, col='#e8a04a', mood='normal', rot=0.0, face=1):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s * face, s)
    ctx.move_to(-70, -20); ctx.curve_to(-150, -40, -150, -140, -110, -150 + math.sin(t * 4) * 10)
    fill(ctx, OUT); ctx.set_line_width(26); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke_preserve()
    fill(ctx, col); ctx.set_line_width(14); ctx.stroke()
    ellipse(ctx, -10, -60, 90, 60); shape(ctx, col)
    ctx.arc(60, -120, 55, 0, 2 * math.pi); shape(ctx, col)
    for ex in (25, 95):
        ctx.move_to(ex - 22, -155); ctx.line_to(ex, -200); ctx.line_to(ex + 22, -155); ctx.close_path(); shape(ctx, col, lw=5)
    eyes(ctx, 60, -128, 22, 11, blink=blink_at(t, 3), mood=mood)
    ctx.move_to(60, -105); ctx.line_to(52, -112); ctx.line_to(68, -112); ctx.close_path(); fill(ctx, '#e98b7a'); ctx.fill()
    fill(ctx, OUT); ctx.set_line_width(3)
    for sy in (-1, 1):
        ctx.move_to(90, -102); ctx.line_to(140, -102 + sy * 12); ctx.stroke()
        ctx.move_to(30, -102); ctx.line_to(-20, -102 + sy * 12); ctx.stroke()
    if mood == 'happy':
        ctx.arc(60, -100, 16, 0.2 * math.pi, 0.8 * math.pi); ctx.set_line_width(5); ctx.stroke()
    ctx.restore()


def robot(ctx, x, y, s=1.0, t=0.0, mood='happy', suck=0.0, name=True):
    """Aspirateur robot (vu de 3/4). suck: intensité de l'aspiration (tourbillon)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ellipse(ctx, 0, 0, 170, 60); fill(ctx, '#000000', 0.15); ctx.fill()
    rrect(ctx, -160, -95, 320, 80, 40); shape(ctx, '#3a3f4a')
    ellipse(ctx, 0, -95, 160, 55); shape(ctx, '#5a6070')
    ellipse(ctx, 0, -100, 110, 34); shape(ctx, '#2b2f38', lw=4)
    eyes(ctx, 0, -102, 38, 13, blink=blink_at(t, 2), mood=mood if mood != 'happy' else 'normal')
    if mood == 'happy':
        fill(ctx, '#7cf0ff'); ctx.set_line_width(5)
        ctx.arc(0, -98, 22, 0.2 * math.pi, 0.8 * math.pi); ctx.stroke()
    ctx.arc(120, -60, 9, 0, 2 * math.pi); fill(ctx, '#7cf0a0' if suck < 0.5 else '#ff5a5a'); ctx.fill()
    if name:
        text(ctx, 'BERNARD', 0, -30, 30, '#ffe066', font='Inter Display Black')
    ctx.restore()
    if suck > 0:
        for k in range(10):
            ph = (t * 1.8 + k / 10) % 1
            ang = k * 2.4 + ph * 4
            r = (1 - ph) * 320 * s
            ctx.arc(x + math.cos(ang) * r, y - 60 * s + math.sin(ang) * r * 0.5, 8 * s * (1 - ph) + 2, 0, 2 * math.pi)
            fill(ctx, '#ffffff', 0.6 * suck); ctx.fill()


def suck_pos(x0, y0, tx, ty, p):
    """Trajectoire en spirale vers la bouche de l'aspirateur."""
    e = ease(p)
    ang = e * 6
    r = (1 - e) * 60
    return x0 + (tx - x0) * e + math.cos(ang) * r, y0 + (ty - y0) * e + math.sin(ang) * r


def chaussette(ctx, x, y, s=1.0, rot=0.0, col='#d8343f'):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    ctx.move_to(-25, -80); ctx.line_to(25, -80); ctx.line_to(25, 10); ctx.curve_to(25, 40, 80, 30, 80, 55)
    ctx.curve_to(80, 80, -25, 80, -25, 40); ctx.close_path(); shape(ctx, col, lw=5)
    ctx.rectangle(-25, -80, 50, 22); fill(ctx, '#ffffff'); ctx.fill()
    ctx.restore()


def maison(ctx, x, y, s=1.0, rot=0.0, col='#f0dcc0', roof='#9c4a36', sign=None):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -150, -260, 300, 260, 6); shape(ctx, col)
    ctx.move_to(-175, -250); ctx.line_to(0, -400); ctx.line_to(175, -250); ctx.close_path(); shape(ctx, roof)
    rrect(ctx, -110, -200, 80, 80, 6); shape(ctx, '#bfe6f5', lw=4)
    rrect(ctx, 30, -150, 80, 150, 6); shape(ctx, '#7a4b2e', lw=4)
    if sign:
        rrect(ctx, -140, -300, 280, 60, 10); shape(ctx, '#ffffff', lw=4)
        text(ctx, sign, 0, -258, 36, '#7a4b2e', font='Inter Display Black')
    ctx.restore()


def sash(ctx, x, y, s=1.0, face=1):
    """Écharpe tricolore à dessiner par-dessus un person() (x,y = pieds)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    for i, c in enumerate(('#2f5dbf', '#ffffff', '#d8343f')):
        o = i * 16
        ctx.move_to(-75 + o, -325); ctx.line_to(-59 + o, -325); ctx.line_to(82, -170 + o); ctx.line_to(82, -154 + o)
        ctx.close_path(); fill(ctx, c); ctx.fill()
    ctx.restore()


def remote(ctx, x, y, s=1.0, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -32, -110, 64, 220, 22); shape(ctx, '#2b2f38')
    ctx.arc(0, -75, 13, 0, 2 * math.pi); fill(ctx, '#d8343f'); ctx.fill()
    for r in range(3):
        for c in (-1, 1):
            ctx.arc(c * 14, -30 + r * 34, 9, 0, 2 * math.pi); fill(ctx, '#c9ccd6'); ctx.fill()
    ctx.restore()


# ---------------- tricot ----------------
KNIT = ('#d8343f', '#ffffff', '#2f8a4f')


def knit_rect(ctx, x, y, w, h, t=0.0, wave=0.0, rows=None):
    """Grand morceau de tricot rayé avec motif de zigzags."""
    ctx.save()
    rh = 44
    n = int(h // rh) + 1
    for i in range(n):
        c = KNIT[i % 3] if i % 3 != 1 else '#f2e6d0'
        yy = y + i * rh
        ctx.rectangle(x, yy, w, rh + 1); fill(ctx, c); ctx.fill()
        if i % 3 == 1:
            fill(ctx, '#d8343f'); ctx.set_line_width(6)
            for k in range(int(w // 44) + 1):
                xx = x + k * 44
                ctx.move_to(xx, yy + 34); ctx.line_to(xx + 22, yy + 10); ctx.line_to(xx + 44, yy + 34)
            ctx.stroke()
        # mailles en V
        fill(ctx, '#000000', 0.12); ctx.set_line_width(3)
        for k in range(int(w // 22) + 1):
            xx = x + k * 22
            ctx.move_to(xx, yy + 8); ctx.line_to(xx + 11, yy + 22); ctx.line_to(xx + 22, yy + 8)
        ctx.stroke()
    ctx.restore()


def knit_blanket(ctx, top, t, amp=18):
    """Couverture tricotée ondulée qui couvre tout sous 'top'."""
    ctx.save()
    ctx.move_to(0, H + 400)
    for k in range(0, W + 41, 40):
        ctx.line_to(k, top + math.sin(k / 120 + t * 1.5) * amp)
    ctx.line_to(W, H + 400); ctx.close_path()
    ctx.clip_preserve()
    ctx.new_path()
    knit_rect(ctx, 0, top - amp - 10, W, H + 400 - top + amp, t)
    ctx.restore()
    fill(ctx, OUT); ctx.set_line_width(8)
    ctx.move_to(0, top + math.sin(t * 1.5) * amp)
    for k in range(0, W + 41, 40):
        ctx.line_to(k, top + math.sin(k / 120 + t * 1.5) * amp)
    ctx.stroke()


def renne(ctx, x, y, s=1.0, t=0.0, mood='happy', talk=False, walk=0.0, knit=True, face=1):
    """Renne façon motif tricoté (blanc, contours rouges)."""
    body = '#f6efe2' if knit else '#a0663a'
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    for i, lx in enumerate((-110, -60, 60, 110)):
        sw = math.sin(walk * math.pi + i * math.pi / 2) * 14 if walk else 0
        rrect(ctx, lx - 14 + sw, -170, 28, 170, 10); shape(ctx, body, outline='#b02a35')
    rrect(ctx, -160, -280, 320, 140, 60); shape(ctx, body, outline='#b02a35')
    if knit:
        fill(ctx, '#d8343f'); ctx.set_line_width(5)
        for k in range(6):
            xx = -120 + k * 45
            ctx.move_to(xx, -200); ctx.line_to(xx + 22, -225); ctx.line_to(xx + 45, -200)
        ctx.stroke()
    rrect(ctx, 100, -400, 60, 160, 25); shape(ctx, body, outline='#b02a35')
    ellipse(ctx, 160, -420, 80, 55); shape(ctx, body, outline='#b02a35')
    ctx.arc(232, -410, 20, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=4)
    fill(ctx, '#7a4b2e' if not knit else '#d8343f'); ctx.set_line_width(12); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    for sx in (-1, 1):
        bx = 140 + sx * 30
        ctx.move_to(bx, -465); ctx.line_to(bx + sx * 20, -560); ctx.stroke()
        ctx.move_to(bx + sx * 10, -515); ctx.line_to(bx + sx * 55, -540); ctx.stroke()
        ctx.move_to(bx + sx * 18, -545); ctx.line_to(bx - sx * 10, -585); ctx.stroke()
    eyes(ctx, 165, -440, 26, 12, blink=blink_at(t, 9), mood='normal')
    mouth(ctx, 190, -385, 30, talk_amt(t, talk), mood)
    ctx.restore()


def bonnet_oreilles(ctx, x, y, s=1.0, t=0.0):
    """Bonnet tricoté avec une manche de pull pour chaque oreille (sur la tête d'un person à (x,y) pieds)."""
    ctx.save(); ctx.translate(x, y - 480 * s); ctx.scale(s, s)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 100, 10); ctx.rotate(sx * (0.25 + math.sin(t * 3 + sx) * 0.06))
        rrect(ctx, -32, 0, 64, 230, 26); shape(ctx, '#d8343f')
        for k in range(4):
            ctx.rectangle(-32, 40 + k * 50, 64, 12); fill(ctx, '#ffffff'); ctx.fill()
        rrect(ctx, -36, 205, 72, 40, 14); shape(ctx, '#2f8a4f')
        ctx.restore()
    ctx.move_to(-110, -5); ctx.curve_to(-110, -150, 110, -150, 110, -5); ctx.close_path(); shape(ctx, '#d8343f')
    rrect(ctx, -118, -30, 236, 50, 20); shape(ctx, '#ffffff')
    ctx.arc(0, -125, 34, 0, 2 * math.pi); shape(ctx, '#ffffff')
    ctx.restore()


def eglise(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -170, -330, 340, 330, 6); shape(ctx, '#e8dfcf')
    ctx.move_to(-190, -320); ctx.line_to(0, -450); ctx.line_to(190, -320); ctx.close_path(); shape(ctx, '#6d5a4a')
    rrect(ctx, -60, -700, 120, 300, 6); shape(ctx, '#e8dfcf')
    ctx.move_to(-75, -690); ctx.line_to(0, -860); ctx.line_to(75, -690); ctx.close_path(); shape(ctx, '#6d5a4a')
    ctx.arc(0, -600, 34, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=5)
    fill(ctx, OUT); ctx.set_line_width(8); ctx.move_to(0, -910); ctx.line_to(0, -860); ctx.move_to(-20, -893); ctx.line_to(20, -893); ctx.stroke()
    ctx.move_to(-50, 0); ctx.line_to(-50, -120); ctx.arc(0, -120, 50, math.pi, 0); ctx.line_to(50, 0); ctx.close_path(); shape(ctx, '#7a4b2e')
    ctx.restore()


def aiguilles(ctx, x, y, s=1.0, t=0.0, fast=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for sx in (-1, 1):
        ctx.save(); ctx.rotate(sx * (0.5 + math.sin(t * (4 + 30 * fast) + sx) * (0.15 + 0.2 * fast)))
        rrect(ctx, -6, -170, 12, 200, 6); shape(ctx, '#c9ccd6', lw=4)
        ctx.arc(0, -175, 14, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=4)
        ctx.restore()
    ctx.restore()
    if fast > 0.3:
        for k in range(4):
            ph = (t * 1.2 + k / 4) % 1
            ctx.arc(x + math.sin(k * 3 + t) * 30, y - 200 - ph * 220, 25 + ph * 35, 0, 2 * math.pi)
            fill(ctx, '#9a9aa0', 0.55 * (1 - ph)); ctx.fill()


# ---------------- piscine ----------------
def pool(ctx, t, water_y=900, lanes=True, nums=True):
    ctx.rectangle(0, -400, W, water_y + 400); fill(ctx, '#e8f1f4'); ctx.fill()
    for i in range(14):
        for j in range(12):
            ctx.rectangle(i * 80, -400 + j * 80, 78, 78); fill(ctx, '#d6e6ec' if (i + j) % 2 else '#e8f1f4'); ctx.fill()
    g = cairo.LinearGradient(0, water_y, 0, H)
    g.add_color_stop_rgb(0, *hexc('#4fc3e8')[:3]); g.add_color_stop_rgb(1, *hexc('#1f7fbf')[:3])
    ctx.rectangle(0, water_y, W, H); ctx.set_source(g); ctx.fill()
    ctx.rectangle(0, water_y - 30, W, 30); shape(ctx, '#ffffff', lw=4)
    fill(ctx, '#ffffff', 0.35); ctx.set_line_width(5)
    for k in range(6):
        yy = water_y + 60 + k * 70
        ctx.move_to(0, yy)
        for xx in range(0, W + 30, 30):
            ctx.line_to(xx, yy + math.sin(xx / 50 + t * 3 + k) * 6)
        ctx.stroke()
    if lanes:
        for k, ly in enumerate((water_y + 140, water_y + 300)):
            for xx in range(0, W + 40, 40):
                ctx.arc(xx + (t * 10) % 40, ly + math.sin(xx / 60 + t * 2) * 4, 14, 0, 2 * math.pi)
                fill(ctx, '#d8343f' if (xx // 40) % 2 else '#ffffff'); ctx.fill()


def dauphin(ctx, x, y, s=1.0, t=0.0, rot=0.0, bonnet=True, goggles=True, talk=False, mood='happy', face=1):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s * face, s)
    ctx.move_to(-260, 10); ctx.curve_to(-200, -90, 80, -120, 200, -40)
    ctx.curve_to(260, -20, 300, 0, 300, 15); ctx.curve_to(240, 30, 200, 50, 150, 60)
    ctx.curve_to(0, 90, -180, 70, -260, 10); ctx.close_path(); shape(ctx, '#7f9fc0')
    ctx.move_to(-120, 60); ctx.curve_to(0, 85, 120, 70, 180, 50); ctx.curve_to(80, 40, -40, 40, -120, 60)
    fill(ctx, '#dfe8f0'); ctx.fill()
    ctx.move_to(-20, -95); ctx.curve_to(-10, -170, 30, -180, 60, -170); ctx.curve_to(40, -140, 40, -110, 50, -100)
    shape(ctx, '#7f9fc0')
    ctx.save(); ctx.translate(-260, 10); ctx.rotate(math.sin(t * 5) * 0.25)
    ctx.move_to(0, 0); ctx.line_to(-90, -60); ctx.curve_to(-60, -10, -60, 10, -90, 60); ctx.close_path(); shape(ctx, '#7f9fc0')
    ctx.restore()
    ctx.move_to(40, 50); ctx.curve_to(60, 100, 20, 130, -10, 120); ctx.curve_to(10, 100, 10, 70, 0, 55); shape(ctx, '#7f9fc0')
    if bonnet:
        ctx.move_to(40, -78); ctx.curve_to(70, -150, 230, -140, 240, -40); ctx.curve_to(180, -70, 100, -70, 40, -78)
        shape(ctx, '#ffd23f')
    eyes(ctx, 170, -40, 0, 14, blink=blink_at(t, 6), mood='normal')
    if goggles:
        ctx.arc(170, -40, 26, 0, 2 * math.pi); fill(ctx, '#7cd0ff', 0.45); ctx.fill_preserve()
        fill(ctx, '#2b2f38'); ctx.set_line_width(8); ctx.stroke()
        ctx.move_to(144, -40); ctx.line_to(60, -55); ctx.stroke()
    mouth(ctx, 255, 22, 40, talk_amt(t, talk), mood)
    ctx.restore()


def phoque(ctx, x, y, s=1.0, t=0.0, rot=0.0, face=1, mood='happy'):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s * face, s)
    ctx.move_to(-170, 30); ctx.curve_to(-160, -60, 60, -110, 120, -50); ctx.curve_to(170, 0, 150, 60, 80, 60)
    ctx.curve_to(-20, 70, -120, 70, -170, 30); ctx.close_path(); shape(ctx, '#8a8f99')
    ctx.move_to(-170, 30); ctx.line_to(-230, -10); ctx.line_to(-220, 50); ctx.close_path(); shape(ctx, '#7a7f89')
    ctx.arc(110, -60, 60, 0, 2 * math.pi); shape(ctx, '#8a8f99')
    eyes(ctx, 110, -75, 24, 12, blink=blink_at(t, 11), mood='normal')
    ellipse(ctx, 125, -40, 22, 14); fill(ctx, '#3a3a40'); ctx.fill()
    if mood == 'happy':
        fill(ctx, OUT); ctx.set_line_width(5); ctx.arc(120, -30, 18, 0.2 * math.pi, 0.8 * math.pi); ctx.stroke()
    ctx.move_to(60, -95); ctx.curve_to(80, -140, 150, -140, 170, -90); ctx.close_path(); shape(ctx, '#3d6fb6', lw=5)
    ctx.restore()


def poisson_simple(ctx, x, y, s=1.0, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    ellipse(ctx, 0, 0, 60, 30); shape(ctx, '#f2a33a', lw=5)
    ctx.move_to(-55, 0); ctx.line_to(-95, -28); ctx.line_to(-95, 28); ctx.close_path(); shape(ctx, '#f2a33a', lw=5)
    ctx.arc(30, -6, 6, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ctx.restore()


def sifflet(ctx, x, y, t, on=True):
    rrect(ctx, x - 30, y - 18, 60, 36, 14); shape(ctx, '#d8343f', lw=5)
    if on:
        fill(ctx, OUT); ctx.set_line_width(6); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        for k in range(3):
            a = -0.5 + k * 0.5
            r0 = 50 + (t * 120) % 30
            ctx.move_to(x + 30 + math.cos(a) * r0, y + math.sin(a) * r0)
            ctx.line_to(x + 30 + math.cos(a) * (r0 + 35), y + math.sin(a) * (r0 + 35)); ctx.stroke()


def carte_abo(ctx, x, y, s=1.0, rot=0.0, who='DAUPHIN'):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -200, -125, 400, 250, 22); shape(ctx, '#ffffff')
    rrect(ctx, -200, -125, 400, 70, 22); fill(ctx, '#1f7fbf'); ctx.fill()
    text(ctx, 'PISCINE MUNICIPALE', 0, -78, 30, '#ffffff', font='Inter Display Black')
    rrect(ctx, -175, -40, 120, 140, 10); shape(ctx, '#bfe6f5', lw=4)
    ellipse(ctx, -115, 30, 45, 25); shape(ctx, '#7f9fc0', lw=4)
    text(ctx, 'ABONNÉ', 70, 0, 40, '#1f7fbf', font='Inter Display Black')
    text(ctx, who, 70, 60, 40, OUT, font='Inter Display Black')
    # reflet plastifié
    ctx.move_to(-200, 80); ctx.line_to(-60, -125); ctx.line_to(0, -125); ctx.line_to(-140, 125); ctx.line_to(-200, 125)
    ctx.close_path(); fill(ctx, '#ffffff', 0.35); ctx.fill()
    rrect(ctx, -205, -130, 410, 260, 26); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
    ctx.restore()
