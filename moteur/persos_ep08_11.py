"""Personnages et accessoires partagés par les épisodes 008-011 (lot 2)."""
import math
from lib import *


def person(ctx, x, y, s=1.0, t=0.0, coat='#c0516b', skin='#f2c4a0', hair='#6b4226', style='bob',
           mood='normal', talk=False, look=(0, 0), glasses=False, walk=0.0, arms='down', face=1,
           mustache=None, legs='#4b4f66', seed=0, skirt=False, tie=None, cap=None, collar=False):
    """Personnage générique (x,y = pieds). style: bob, bald, curly, bun, short, long."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = abs(math.sin(walk * math.pi)) * 10 if walk else 0
    ctx.translate(0, -bob)
    for sx, ph in ((-1, 0), (1, math.pi)):
        sw = math.sin(walk * math.pi + ph) * 18 if walk else 0
        ctx.save(); ctx.translate(sx * 28 + sw, 0)
        rrect(ctx, -17, -120, 34, 110, 12); shape(ctx, skin if skirt else legs)
        ellipse(ctx, 10, -8, 34, 16); shape(ctx, '#3a2a22')
        ctx.restore()
    if skirt:
        ctx.move_to(-80, -230); ctx.line_to(80, -230); ctx.line_to(105, -95); ctx.line_to(-105, -95); ctx.close_path()
        shape(ctx, coat)
    rrect(ctx, -82, -330, 164, 230, 66); shape(ctx, coat)
    if tie:
        ctx.move_to(-30, -330); ctx.line_to(0, -290); ctx.line_to(30, -330); ctx.close_path(); shape(ctx, '#ffffff', lw=4)
        ctx.move_to(0, -300); ctx.line_to(-14, -280); ctx.line_to(0, -200); ctx.line_to(14, -280); ctx.close_path()
        shape(ctx, tie, lw=4)
    sw_ = math.sin(t * 2.2 + seed) * 0.08
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 75, -300)
        if arms == 'up':
            ctx.rotate(sx * 2.6 + sw_)
        elif arms == 'hold':
            ctx.rotate(-sx * 0.9 if sx == 1 else 0.2)
        elif arms == 'wave' and sx == 1:
            ctx.rotate(2.4 + math.sin(t * 8) * 0.3)
        elif arms == 'pull':
            ctx.rotate(-sx * 1.2)
        else:
            ctx.rotate(sx * 0.15 + sw_ * sx)
        rrect(ctx, -17, 0, 34, 135, 17); shape(ctx, coat)
        ctx.arc(0, 145, 21, 0, 2 * math.pi); shape(ctx, skin)
        ctx.restore()
    if collar:
        rrect(ctx, -70, -345, 140, 34, 14); shape(ctx, '#d8343f', lw=5)
        ctx.arc(0, -300, 14, 0, 2 * math.pi); shape(ctx, '#f5c542', lw=4)
    # tête
    ctx.save(); ctx.translate(0, -420); ctx.rotate(math.sin(t * 1.7 + seed) * 0.03)
    if style == 'long':
        rrect(ctx, -112, -60, 224, 200, 60); shape(ctx, hair)
    if style == 'bun':
        ctx.arc(0, -108, 50, 0, 2 * math.pi); shape(ctx, hair)
    if style == 'curly':
        for a in range(0, 360, 36):
            r = math.radians(a)
            ctx.arc(math.cos(r) * 92, math.sin(r) * 80 - 22, 42, 0, 2 * math.pi); shape(ctx, hair, lw=5)
    ellipse(ctx, 0, 0, 100, 98); shape(ctx, skin)
    if style in ('bob', 'long', 'bun'):
        ctx.move_to(-104, 20); ctx.curve_to(-110, -120, 110, -120, 104, 20)
        ctx.curve_to(70, -50, -40, -70, -104, 20); shape(ctx, hair, lw=5)
    elif style == 'short':
        ctx.move_to(-98, -20); ctx.curve_to(-95, -115, 95, -115, 98, -20)
        ctx.curve_to(50, -70, -50, -70, -98, -20); shape(ctx, hair, lw=5)
    elif style == 'bald':
        for sx in (-1, 1):
            ellipse(ctx, sx * 92, -10, 18, 34); shape(ctx, hair, lw=4)
    for sx in (-1, 1):
        ellipse(ctx, sx * 60, 28, 19, 12); fill(ctx, '#e98b7a', 0.6); ctx.fill()
    ellipse(ctx, 0, 14, 18, 15); shape(ctx, skin, lw=4)
    eyes(ctx, 0, -14, 36, 17, look=look, blink=blink_at(t, seed), mood=mood)
    if glasses:
        fill(ctx, OUT); ctx.set_line_width(5)
        for sx in (-1, 1):
            ctx.arc(sx * 36, -14, 28, 0, 2 * math.pi); ctx.stroke()
        ctx.move_to(-8, -14); ctx.line_to(8, -14); ctx.stroke()
    fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    tilt = {'sad': 0.35, 'shock': -0.1, 'angry': -0.35}.get(mood, 0)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 36, -48 - (12 if mood == 'shock' else 0)); ctx.rotate(sx * tilt)
        ctx.move_to(-18, 0); ctx.line_to(18, 0); ctx.stroke(); ctx.restore()
    if mustache:
        ctx.save(); ctx.translate(0, 36)
        ctx.move_to(0, -6); ctx.curve_to(-30, -20, -60, -10, -66, 10); ctx.curve_to(-40, 4, -20, 10, 0, 4)
        ctx.curve_to(20, 10, 40, 4, 66, 10); ctx.curve_to(60, -10, 30, -20, 0, -6)
        shape(ctx, mustache, lw=4); ctx.restore()
    mouth(ctx, 0, 60, 42, talk_amt(t + seed, talk), mood)
    if cap:
        ctx.move_to(-100, -40); ctx.curve_to(-100, -130, 100, -130, 100, -40); ctx.close_path(); shape(ctx, cap)
        rrect(ctx, -20 if face > 0 else -140, -52, 160, 22, 10); shape(ctx, cap)
    ctx.restore(); ctx.restore()


def chien(ctx, x, y, s=1.0, t=0.0, stand=0.0, talk=False, mood='normal', look=(0, 0), face=1,
          glasses=False, tail=True):
    """Caramel : vieux chien caramel aux oreilles tombantes. stand 0 = 4 pattes, 1 = debout."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    col, dark = '#d49a52', '#a8692c'
    st = ease(stand)
    # pattes arrière
    for dx in (-70, -30):
        rrect(ctx, dx - 14, -90, 28, 90, 12); shape(ctx, col)
    ctx.save(); ctx.translate(-50, -90); ctx.rotate(-st * math.pi / 2 * 0.95)
    # corps (pivote autour des hanches)
    ellipse(ctx, 75, 0, 105, 55); shape(ctx, col)
    ellipse(ctx, 75, 20, 60, 28); fill(ctx, '#f0d2a4'); ctx.fill()
    if tail:
        wag = math.sin(t * 9) * 0.4
        ctx.save(); ctx.translate(-25, -10); ctx.rotate(-2.4 + wag)
        rrect(ctx, -10, 0, 20, 70, 10); shape(ctx, col); ctx.restore()
    # pattes avant
    for dx in (120, 160):
        ctx.save(); ctx.translate(dx, 20); ctx.rotate(st * 0.9)
        rrect(ctx, -14, 0, 28, 70 - st * 10, 12); shape(ctx, col); ctx.restore()
    # tête
    ctx.save(); ctx.translate(185, -40); ctx.rotate(st * math.pi / 2 * 0.95)
    ellipse(ctx, 0, 0, 62, 56); shape(ctx, col)
    ellipse(ctx, 42, 18, 40, 28); shape(ctx, '#f0d2a4', lw=5)
    ellipse(ctx, 74, 8, 14, 11); fill(ctx, OUT); ctx.fill()
    for sx in (-1, 1):
        pass
    ctx.save(); ctx.translate(-30, -30); ctx.rotate(0.3 + math.sin(t * 3) * 0.05)
    ellipse(ctx, 0, 40, 22, 50); shape(ctx, dark); ctx.restore()
    eyes(ctx, 14, -14, 14, 11, look=look, blink=blink_at(t, 5), mood=mood)
    if glasses:
        fill(ctx, OUT); ctx.set_line_width(4)
        for sx in (-1, 1):
            ctx.arc(14 + sx * 14, -14, 15, 0, 2 * math.pi); ctx.stroke()
    fill(ctx, OUT); ctx.set_line_width(5)
    for sx in (-1, 1):  # sourcils gris (vieux chien)
        ctx.move_to(14 + sx * 14 - 9, -34); ctx.line_to(14 + sx * 14 + 9, -36 + (4 if mood == 'sad' else 0))
        fill(ctx, '#ffffff'); ctx.set_line_width(7); ctx.stroke()
    mouth(ctx, 46, 36, 30, talk_amt(t, talk), mood)
    ctx.restore()
    ctx.restore()
    ctx.restore()


def poisson(ctx, x, y, s=1.0, t=0.0, suit='#2f3b5c', tie='#d8343f', body='#7cc4d8', talk=False,
            mood='normal', look=(0, 0), hat=None, prop=None, face=1, wiggle=1.0):
    """Poisson en costume. prop: 'briefcase', 'stamp', 'umbrella'."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    ctx.rotate(math.sin(t * 4) * 0.06 * wiggle)
    # queue
    ctx.move_to(-120, 0); ctx.line_to(-200, -70 + math.sin(t * 8) * 10 * wiggle)
    ctx.line_to(-185, 0); ctx.line_to(-200, 70 + math.sin(t * 8) * 10 * wiggle); ctx.close_path(); shape(ctx, body)
    ellipse(ctx, 0, 0, 140, 95); shape(ctx, body)
    # veste
    ctx.save(); ellipse(ctx, 0, 0, 140, 95); ctx.clip()
    ctx.rectangle(-60, -100, 110, 220); fill(ctx, suit); ctx.fill()
    ctx.move_to(-20, -100); ctx.line_to(30, -100); ctx.line_to(5, 20); ctx.close_path(); fill(ctx, '#ffffff'); ctx.fill()
    ctx.restore()
    ellipse(ctx, 0, 0, 140, 95); fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    ctx.move_to(5, -60); ctx.line_to(-8, -40); ctx.line_to(5, 15); ctx.line_to(18, -40); ctx.close_path(); shape(ctx, tie, lw=4)
    # nageoire
    ellipse(ctx, -10, 45, 30, 16); shape(ctx, suit, lw=4)
    eyes(ctx, 88, -30, 0.01, 18, look=look, blink=blink_at(t, 3), mood=mood)
    ctx.save(); ctx.translate(118, 28)
    if talk:
        ellipse(ctx, 0, 0, 14, 6 + 10 * talk_amt(t, True)); shape(ctx, '#7a2a2a', lw=4)
    else:
        ellipse(ctx, 0, 0, 12, 7); shape(ctx, '#e98b7a', lw=4)
    ctx.restore()
    if hat == 'bowler':
        ellipse(ctx, 70, -88, 70, 16); shape(ctx, '#222222')
        ctx.arc(70, -92, 46, math.pi, 2 * math.pi); shape(ctx, '#222222')
    if prop == 'briefcase':
        rrect(ctx, -60, 80, 120, 80, 12); shape(ctx, '#7a4b2e')
        rrect(ctx, -20, 62, 40, 24, 8); shape(ctx, '#7a4b2e', lw=5)
    elif prop == 'stamp':
        rrect(ctx, 40, 60, 40, 60, 10); shape(ctx, '#7a4b2e'); rrect(ctx, 20, 115, 80, 26, 8); shape(ctx, '#d8343f')
    elif prop == 'umbrella':
        ctx.move_to(-40, 60); ctx.line_to(-40, 200); fill(ctx, OUT); ctx.set_line_width(7); ctx.stroke()
        ctx.arc(-40, 60, 80, math.pi, 2 * math.pi); ctx.close_path(); shape(ctx, '#f5c542')
    ctx.restore()


def martien(ctx, x, y, s=1.0, t=0.0, talk=False, mood='normal', look=(0, 0), bag=False, arms='down'):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for sx in (-1, 1):
        rrect(ctx, sx * 30 - 15, -110, 30, 110, 12); shape(ctx, '#6fcf6b')
        ellipse(ctx, sx * 30 + 6, -6, 30, 14); shape(ctx, '#3d7a3a')
    rrect(ctx, -75, -300, 150, 210, 60); shape(ctx, '#8a5cc4')
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 70, -280)
        ctx.rotate(-1.3 * sx if (arms == 'point' and sx == -1) else sx * 0.2)
        rrect(ctx, -15, 0, 30, 130, 15); shape(ctx, '#6fcf6b')
        ctx.arc(0, 138, 20, 0, 2 * math.pi); shape(ctx, '#6fcf6b'); ctx.restore()
    if bag:
        ctx.save(); ctx.translate(95, -170)
        ctx.move_to(-50, 0); ctx.line_to(50, 0); ctx.line_to(42, 120); ctx.line_to(-42, 120); ctx.close_path(); shape(ctx, '#e8d2b0')
        for k in range(3):  # poireaux
            ctx.save(); ctx.translate(-25 + k * 25, 0); ctx.rotate(-0.15 + k * 0.15)
            rrect(ctx, -9, -90, 18, 95, 8); shape(ctx, '#f5f5e8', lw=4)
            ctx.move_to(-9, -90); ctx.line_to(-20, -150); ctx.line_to(9, -95); shape(ctx, '#4fa34a', lw=4)
            ctx.restore()
        ctx.restore()
    ctx.save(); ctx.translate(0, -400)
    for sx in (-1, 1):
        ctx.move_to(sx * 40, -70); ctx.line_to(sx * 70, -150 + math.sin(t * 4 + sx) * 8)
        fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()
        ctx.arc(sx * 70, -150 + math.sin(t * 4 + sx) * 8, 14, 0, 2 * math.pi); shape(ctx, '#f5c542', lw=4)
    ellipse(ctx, 0, 0, 105, 90); shape(ctx, '#6fcf6b')
    ellipse(ctx, 0, -12, 46, 40); shape(ctx, '#ffffff', lw=5)
    ctx.arc(look[0] * 14, -12 + look[1] * 10, 18, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    if blink_at(t, 9):
        ellipse(ctx, 0, -12, 46, 40); shape(ctx, '#6fcf6b', lw=5)
    mouth(ctx, 0, 50, 46, talk_amt(t, talk), mood)
    ctx.restore(); ctx.restore()


def notes(ctx, t, x, y, n=5, col='#ffe066'):
    for i in range(n):
        ph = (t * 0.6 + i / n) % 1
        xx = x + math.sin(i * 2.1 + t * 2) * 140
        yy = y - ph * 300
        ctx.save(); ctx.translate(xx, yy); ctx.rotate(-0.2)
        ellipse(ctx, 0, 0, 20, 15); fill(ctx, col, 1 - ph); ctx.fill()
        ctx.rectangle(16, -70, 7, 70); ctx.fill()
        ctx.restore()


def confetti(ctx, t, n=60, seed=1, start=0.0):
    cols = ['#d8343f', '#ffe066', '#3d6fb6', '#4fa34a', '#f07aa8', '#ffffff']
    tt = t - start
    if tt < 0:
        return
    for i in range(n):
        r = (i * 7919 + seed * 104729) % 1000 / 1000
        r2 = (i * 3571 + seed * 7) % 1000 / 1000
        x = r * W + math.sin(tt * 2 + i) * 40
        y = -250 + ((tt * (250 + r2 * 300) + r2 * 1800) % 2000)
        ctx.save(); ctx.translate(x, y); ctx.rotate(tt * 3 + i)
        ctx.rectangle(-12, -6, 24, 12); fill(ctx, cols[i % len(cols)]); ctx.fill(); ctx.restore()


def stamp_label(ctx, x, y, txt, p, col='#d8343f', size=60, rot=-0.1, w=None, fg='#ffffff'):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); k = ease_out_back(p); ctx.scale(k, k)
    ww = w or (text_width(ctx, txt, size) + 70)
    rrect(ctx, -ww / 2, -size * 0.85, ww, size * 1.5, 22); shape(ctx, col)
    text(ctx, txt, 0, size * 0.32, size, fg, font='Inter Display Black')
    ctx.restore()


def dark(ctx, a):
    if a > 0:
        ctx.set_source_rgba(0.03, 0.03, 0.08, a); ctx.paint()
