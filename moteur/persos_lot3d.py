"""Personnages et accessoires du lot 3 (épisodes 27-29) : girafe, chats, GPS, boussole, phare."""
import math
import cairo
from lib import *
from persos_lot2b import person


def claudine(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#8e5bb5', legs='#3f3a5a', hair='#b5562f',
           hairstyle='bun', glasses=True, skirt=True, seed=3, **kw)


def denis(ctx, x, y, s=1.0, t=0.0, toque=False, **kw):
    person(ctx, x, y, s=s, t=t, skin='#e8b48e', top='#ffffff' if toque else '#4f7a5b', legs='#34404f',
           hair='#3b2a20', hairstyle='bald', moustache='#3b2a20', seed=5, **kw)
    if toque:
        f = kw.get('face', 1)
        ctx.save(); ctx.translate(x, y); ctx.scale(s * f, s); ctx.translate(0, -420)
        rrect(ctx, -75, -150, 150, 80, 10); shape(ctx, '#ffffff')
        for dx in (-50, 0, 50):
            ctx.arc(dx, -165, 45, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=5)
        rrect(ctx, -75, -110, 150, 40, 8); fill(ctx, '#ffffff'); ctx.fill()
        ctx.restore()


def odile(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f0c8a8', top='#d8577a', legs='#3d4a6b', hair='#d9d9d9',
           hairstyle='curly', seed=7, **kw)


# ---------------- girafe ----------------
def giraffe(ctx, x, y, s=1.0, t=0.0, parts=6, mood='normal', look=(0, 0), chew=False, neck_ang=0.0, wobble=0.0):
    """Girafe (x,y = sol entre les pattes). parts = nb de pièces montées (0..6)."""
    Y = '#f2c14e'; SP = '#b8742a'
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.rotate(math.sin(t * 9) * 0.04 * wobble)
    if parts >= 1:  # pattes
        for lx in (-110, -60, 60, 110):
            rrect(ctx, lx - 16, -330, 32, 330, 14); shape(ctx, Y)
            rrect(ctx, lx - 18, -30, 36, 30, 8); shape(ctx, '#5b3a26')
    if parts >= 2:  # corps
        ellipse(ctx, 0, -380, 175, 95); shape(ctx, Y)
        for sx, sy, r in ((-90, -390, 30), (-10, -420, 34), (70, -380, 28), (-50, -340, 22), (110, -420, 20), (20, -345, 22)):
            ellipse(ctx, sx, sy, r, r * 0.8); fill(ctx, SP); ctx.fill()
        ctx.move_to(-170, -390); ctx.curve_to(-220, -360, -220, -300, -210, -280)
        fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    if parts >= 3:  # cou
        ctx.save(); ctx.translate(120, -430); ctx.rotate(0.25 + neck_ang)
        rrect(ctx, -40, -520, 80, 540, 36); shape(ctx, Y)
        for k in range(5):
            ellipse(ctx, (k % 2) * 16 - 8, -90 - k * 95, 22, 18); fill(ctx, SP); ctx.fill()
        for k in range(6):
            rrect(ctx, -56, -500 + k * 85, 18, 50, 8); shape(ctx, '#b8742a', lw=4)
        if parts >= 4:  # tête
            ctx.translate(0, -540)
            for sx in (-1, 1):
                rrect(ctx, sx * 30 - 7, -110, 14, 60, 6); shape(ctx, Y, lw=5)
                ctx.arc(sx * 30, -112, 13, 0, 2 * math.pi); shape(ctx, SP, lw=5)
                ellipse(ctx, sx * 75, -55, 38, 16); shape(ctx, Y, lw=5)
            ellipse(ctx, 25, 0, 95, 70); shape(ctx, Y)
            ellipse(ctx, 75, 25, 55, 42); shape(ctx, '#f7d98a')
            for nx in (60, 95):
                ctx.arc(nx, 15, 6, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
            if parts >= 5:
                eyes(ctx, 5, -20, 32, 15, look=look, blink=blink_at(t, 9), mood=mood)
                mouth(ctx, 80, 52, 36, talk_amt(t, chew) * 0.6, 'happy' if mood == 'happy' else 'normal')
            else:
                for sx in (-1, 1):
                    ctx.move_to(5 + sx * 32 - 14, -20); ctx.line_to(5 + sx * 32 + 14, -20)
                    fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
        ctx.restore()
    ctx.restore()


def screw(ctx, x, y, s=1.0, rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -10, -10, 20, 70, 4); shape(ctx, '#b9bec9', lw=4)
    for k in range(5):
        ctx.move_to(-10, k * 12); ctx.line_to(10, k * 12 + 6); fill(ctx, OUT); ctx.set_line_width(3); ctx.stroke()
    ellipse(ctx, 0, -14, 22, 10); shape(ctx, '#d3d7df', lw=4)
    ctx.restore()


def box(ctx, x, y, w, h, open_=0.0, label=None, lsize=44):
    """Carton (x,y = bas centre)."""
    rrect(ctx, x - w / 2, y - h, w, h, 8); shape(ctx, '#c98b55')
    rrect(ctx, x - 50, y - h, 100, h, 0); fill(ctx, '#e8d29a', 0.6); ctx.fill()
    if open_ > 0:
        for sx in (-1, 1):
            ctx.save(); ctx.translate(x + sx * w / 2, y - h); ctx.rotate(-sx * open_ * 2.2)
            rrect(ctx, -w / 2 if sx > 0 else 0, -14, w / 2, 28, 6); shape(ctx, '#b9773f'); ctx.restore()
    if label:
        text(ctx, label, x, y - h * 0.45, lsize, OUT, font='Inter Display Black')


# ---------------- chats ----------------
def cat(ctx, x, y, s=1.0, t=0.0, col='#e08a3c', mood='happy', look=(0, 0), face=1, seed=0,
        suit=False, monocle=False, notepad=False, bib=False, talk=False):
    """Chat assis (x,y = sol)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    sw = math.sin(t * 3 + seed) * 0.4
    ctx.move_to(60, -20); ctx.curve_to(150, -30, 140 + sw * 40, -140, 110 + sw * 60, -180)
    fill(ctx, OUT); ctx.set_line_width(30); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke_preserve()
    fill(ctx, col); ctx.set_line_width(18); ctx.stroke()
    ellipse(ctx, 0, -80, 85, 85); shape(ctx, '#2b2f3a' if suit else col)
    if suit:
        ctx.move_to(-25, -160); ctx.line_to(0, -60); ctx.line_to(25, -160); ctx.close_path(); shape(ctx, '#ffffff', lw=4)
        ctx.move_to(-22, -150); ctx.line_to(22, -150); ctx.line_to(0, -135); ctx.close_path(); shape(ctx, '#d8343f', lw=3)
    if bib:
        ctx.move_to(-50, -150); ctx.line_to(50, -150); ctx.line_to(0, -70); ctx.close_path(); shape(ctx, '#ffffff', lw=4)
    for px in (-35, 35):
        ellipse(ctx, px, -8, 30, 16); shape(ctx, col)
    ctx.save(); ctx.translate(0, -210)
    for sx in (-1, 1):
        ctx.move_to(sx * 30, -60); ctx.line_to(sx * 75, -105); ctx.line_to(sx * 80, -35); ctx.close_path(); shape(ctx, col)
        ctx.move_to(sx * 45, -62); ctx.line_to(sx * 70, -88); ctx.line_to(sx * 70, -50); ctx.close_path(); fill(ctx, '#f4a6a6'); ctx.fill()
    ellipse(ctx, 0, 0, 90, 75); shape(ctx, col)
    eyes(ctx, 0, -10, 32, 15, look=look, blink=blink_at(t, seed), mood=mood if mood != 'angry' else 'normal')
    ctx.move_to(-10, 15); ctx.line_to(10, 15); ctx.line_to(0, 26); ctx.close_path(); shape(ctx, '#f07a8a', lw=3)
    fill(ctx, OUT); ctx.set_line_width(4)
    for sx in (-1, 1):
        for k in (-1, 0, 1):
            ctx.move_to(sx * 30, 25 + k * 8); ctx.line_to(sx * 95, 18 + k * 16); ctx.stroke()
    mouth(ctx, 0, 40, 26, talk_amt(t, talk) * 0.7, 'happy' if mood == 'happy' else mood)
    if monocle:
        ctx.arc(32, -10, 26, 0, 2 * math.pi); fill(ctx, '#e8c547'); ctx.set_line_width(5); ctx.stroke()
        ctx.move_to(56, 0); ctx.curve_to(70, 40, 60, 80, 50, 110); ctx.set_line_width(3); ctx.stroke()
    ctx.restore()
    if notepad:
        ctx.save(); ctx.translate(-70, -110); ctx.rotate(-0.15)
        rrect(ctx, -40, -50, 80, 100, 6); shape(ctx, '#ffffff', lw=4)
        for k in range(4):
            ctx.move_to(-25, -25 + k * 18); ctx.line_to(25 - (k % 2) * 15, -25 + k * 18)
            fill(ctx, '#6b8cc7'); ctx.set_line_width(4); ctx.stroke()
        ctx.restore()
    ctx.restore()


def bowl(ctx, x, y, s=1.0, full=1.0, col='#d8343f'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if full > 0:
        for i in range(int(8 * full)):
            ctx.arc(-40 + (i * 23) % 80, -40 - (i // 4) * 12, 12, 0, 2 * math.pi); shape(ctx, '#a0632f', lw=3)
    ctx.move_to(-80, -40); ctx.line_to(80, -40); ctx.line_to(60, 0); ctx.line_to(-60, 0); ctx.close_path(); shape(ctx, col)
    text(ctx, 'POMPON', 0, -12, 22, '#ffffff', font='Inter Display Black')
    ctx.restore()


def star(ctx, x, y, r, col='#ffd23f', rot=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot)
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        (ctx.move_to if i == 0 else ctx.line_to)(math.cos(a) * rr, math.sin(a) * rr)
    ctx.close_path(); shape(ctx, col)
    ctx.restore()


def table(ctx, x, y, w=420, cloth='#ffffff'):
    """Table de restaurant (y = sol)."""
    for sx in (-1, 1):
        rrect(ctx, x + sx * (w / 2 - 40) - 12, y - 220, 24, 220, 6); shape(ctx, '#7a4b2e')
    rrect(ctx, x - w / 2, y - 250, w, 40, 10); shape(ctx, cloth)
    ctx.move_to(x - w / 2, y - 215); ctx.line_to(x - w / 2 + 20, y - 150); ctx.line_to(x + w / 2 - 20, y - 150)
    ctx.line_to(x + w / 2, y - 215); ctx.close_path(); shape(ctx, cloth)


def plate(ctx, x, y, food='fish', s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ellipse(ctx, 0, 0, 70, 22); shape(ctx, '#ffffff', lw=5)
    if food == 'fish':
        ellipse(ctx, 0, -14, 40, 16); shape(ctx, '#f39a7a', lw=4)
        ctx.move_to(36, -14); ctx.line_to(56, -28); ctx.line_to(56, 0); ctx.close_path(); shape(ctx, '#f39a7a', lw=4)
    elif food == 'terrine':
        rrect(ctx, -35, -38, 70, 32, 6); shape(ctx, '#b7704a', lw=4)
    else:
        for dx in (-25, 0, 25):
            ctx.arc(dx, -16, 13, 0, 2 * math.pi); shape(ctx, '#f2c14e', lw=4)
    ctx.restore()


# ---------------- GPS / voiture / boussole ----------------
def gps(ctx, x, y, s=1.0, t=0.0, mood='normal', talk=False, on=True, look=(0, 0), arrow=None, screen_txt=None):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -170, -115, 340, 230, 30); shape(ctx, '#2b2f3a')
    rrect(ctx, -145, -92, 290, 184, 18)
    if on:
        g = cairo.LinearGradient(0, -92, 0, 92)
        g.add_color_stop_rgb(0, *hexc('#8fd3ff')[:3]); g.add_color_stop_rgb(1, *hexc('#bdf0c2')[:3])
        ctx.set_source(g); ctx.fill()
        if arrow is not None:
            ctx.save(); ctx.translate(80, 30); ctx.scale(arrow, 1)
            ctx.move_to(-30, 40); ctx.line_to(-30, -10); ctx.line_to(10, -10); ctx.line_to(10, -30); ctx.line_to(45, 0)
            ctx.line_to(10, 30); ctx.line_to(10, 10); ctx.line_to(-10, 10); ctx.line_to(-10, 40); ctx.close_path()
            shape(ctx, '#3d6fb6', lw=4); ctx.restore()
        eyes(ctx, -40, -20, 38, 15, look=look, blink=blink_at(t, 2), mood=mood)
        fill(ctx, OUT); ctx.set_line_width(6)
        tilt = {'angry': -0.4, 'sad': 0.35}.get(mood, 0)
        for sx in (-1, 1):
            ctx.save(); ctx.translate(-40 + sx * 38, -52); ctx.rotate(sx * tilt)
            ctx.move_to(-16, 0); ctx.line_to(16, 0); ctx.stroke(); ctx.restore()
        mouth(ctx, -40, 45, 40, talk_amt(t, talk), mood)
        if screen_txt:
            text(ctx, screen_txt, 0, 80, 26, OUT, font='Inter Display Black')
    else:
        fill(ctx, '#0d0f14'); ctx.fill()
    ctx.restore()


def car_side(ctx, x, y, s=1.0, col='#4f9a6b', t=0.0, spin=0.0, driver=None):
    """Petite voiture vue de côté (y = sol)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ctx.move_to(-150, -150); ctx.curve_to(-120, -260, 120, -260, 150, -150); ctx.close_path(); shape(ctx, col)
    rrect(ctx, -110, -235, 95, 80, 18); shape(ctx, '#bfe6f5', lw=5)
    rrect(ctx, 5, -235, 95, 80, 18); shape(ctx, '#bfe6f5', lw=5)
    if driver:
        ctx.save(); ctx.rectangle(5, -235, 95, 80); ctx.clip(); driver(ctx); ctx.restore()
    rrect(ctx, -240, -160, 480, 120, 40); shape(ctx, col)
    ellipse(ctx, 225, -110, 16, 20); shape(ctx, '#ffe08a', lw=4)
    for wx in (-140, 140):
        ctx.save(); ctx.translate(wx, -40); ctx.rotate(spin)
        ctx.arc(0, 0, 50, 0, 2 * math.pi); shape(ctx, '#2b2f3a')
        ctx.arc(0, 0, 20, 0, 2 * math.pi); shape(ctx, '#c9ccd6', lw=4)
        ctx.move_to(0, -20); ctx.line_to(0, 20); fill(ctx, OUT); ctx.set_line_width(4); ctx.stroke()
        ctx.restore()
    ctx.restore()


def compass(ctx, x, y, s=1.0, t=0.0, mood='happy', talk=False, look=(0, 0), shawl=True):
    """Vieille boussole-mamie."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if shawl:
        ctx.move_to(-170, 40); ctx.curve_to(-120, 200, 120, 200, 170, 40); ctx.line_to(0, 120); ctx.close_path()
        shape(ctx, '#9b5bb5')
    ctx.arc(0, 0, 160, 0, 2 * math.pi); shape(ctx, '#c9973a')
    ctx.arc(0, 0, 130, 0, 2 * math.pi); shape(ctx, '#fbf3df', lw=5)
    for i, l in enumerate('NESO'):
        a = -math.pi / 2 + i * math.pi / 2
        text(ctx, l, math.cos(a) * 105, math.sin(a) * 105 + 14, 36, '#8a3b3b', font='Inter Display Black')
    ctx.arc(0, -168, 22, 0, 2 * math.pi); shape(ctx, '#c9973a', lw=5)
    ctx.save(); ctx.rotate(math.sin(t * 2) * 0.3)
    ctx.move_to(0, -70); ctx.line_to(12, 0); ctx.line_to(-12, 0); ctx.close_path(); shape(ctx, '#d8343f', lw=3)
    ctx.restore()
    eyes(ctx, 0, -25, 42, 13, look=look, blink=blink_at(t, 6), mood=mood)
    fill(ctx, OUT); ctx.set_line_width(5)
    for sx in (-1, 1):
        ctx.arc(sx * 42, -25, 26, 0, 2 * math.pi); ctx.stroke()
    ctx.move_to(-16, -25); ctx.line_to(16, -25); ctx.stroke()
    mouth(ctx, 0, 50, 40, talk_amt(t, talk), mood)
    ctx.restore()


def lighthouse(ctx, x, y, s=1.0, t=0.0, beam=True):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if beam:
        a = math.sin(t * 1.2) * 0.5
        ctx.save(); ctx.translate(0, -600); ctx.rotate(a)
        ctx.move_to(0, 0); ctx.line_to(700, -120); ctx.line_to(700, 120); ctx.close_path(); fill(ctx, '#fff6b0', 0.35); ctx.fill()
        ctx.move_to(0, 0); ctx.line_to(-700, -120); ctx.line_to(-700, 120); ctx.close_path(); fill(ctx, '#fff6b0', 0.35); ctx.fill()
        ctx.restore()
    ctx.move_to(-120, 0); ctx.line_to(-75, -540); ctx.line_to(75, -540); ctx.line_to(120, 0); ctx.close_path(); shape(ctx, '#ffffff')
    for k in range(3):
        yy = -90 - k * 170
        w0 = 120 - (90 + k * 170) / 540 * 45
        w1 = 120 - (150 + k * 170) / 540 * 45
        ctx.move_to(-w0, yy); ctx.line_to(w0, yy); ctx.line_to(w1, yy - 60); ctx.line_to(-w1, yy - 60); ctx.close_path()
        fill(ctx, '#d8343f'); ctx.fill()
    ctx.move_to(-120, 0); ctx.line_to(-75, -540); ctx.line_to(75, -540); ctx.line_to(120, 0); ctx.close_path()
    fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    rrect(ctx, -70, -640, 140, 100, 10); shape(ctx, '#ffe08a')
    ctx.move_to(-90, -640); ctx.line_to(0, -720); ctx.line_to(90, -640); ctx.close_path(); shape(ctx, '#d8343f')
    rrect(ctx, -30, -110, 60, 110, 26); shape(ctx, '#7a4b2e')
    ctx.restore()


def road(ctx, y, t, speed=300):
    ctx.rectangle(0, y, W, 1400); fill(ctx, '#5c5f68'); ctx.fill()
    ctx.rectangle(0, y, W, 10); fill(ctx, '#3e4048'); ctx.fill()
    off = (t * speed) % 200
    for k in range(-1, 7):
        rrect(ctx, k * 200 - off, y + 110, 110, 18, 9); fill(ctx, '#ffffff'); ctx.fill()


def arrow_sign(ctx, x, y, txt, col='#3d6fb6', flip=False, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -10, 0, 20, 260, 6); shape(ctx, '#8a8f99')
    ctx.save()
    if flip:
        ctx.scale(-1, 1)
    ctx.move_to(-170, -60); ctx.line_to(120, -60); ctx.line_to(180, 0); ctx.line_to(120, 60); ctx.line_to(-170, 60); ctx.close_path()
    shape(ctx, col)
    ctx.restore()
    text(ctx, txt, 0, 16, 40, '#ffffff', font='Inter Display Black')
    ctx.restore()
