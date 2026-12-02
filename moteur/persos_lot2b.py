"""Personnages et accessoires génériques (lot 2, épisodes 12-15)."""
import math
import cairo
from lib import *


def person(ctx, x, y, s=1.0, t=0.0, skin='#f2c4a0', top='#3d6fb6', legs='#4b4f66', hair='#5b3a26',
           hairstyle='short', mood='normal', talk=False, look=(0, 0), walk=0.0, arms='down',
           moustache=False, glasses=False, hat=None, skirt=False, seed=0, face=1, cry=False):
    """Personnage générique. (x,y) = pieds. arms: down / up / wave / point / hold."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = abs(math.sin(walk * math.pi)) * 10 if walk else 0
    ctx.translate(0, -bob)
    for sx, ph in ((-1, 0), (1, math.pi)):
        sw = math.sin(walk * math.pi + ph) * 18 if walk else 0
        ctx.save(); ctx.translate(sx * 28 + sw, 0)
        rrect(ctx, -18, -120, 36, 110, 12); shape(ctx, legs if not skirt else skin)
        ellipse(ctx, 10, -8, 34, 16); shape(ctx, '#3a2a22')
        ctx.restore()
    if skirt:
        ctx.move_to(-80, -230); ctx.line_to(80, -230); ctx.line_to(115, -90); ctx.line_to(-115, -90); ctx.close_path()
        shape(ctx, top)
    rrect(ctx, -82, -330, 164, 230 if not skirt else 140, 70); shape(ctx, top)
    sway = math.sin(t * 2.2 + seed) * 6
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 76, -300)
        if arms == 'up':
            ang = sx * 2.6 + math.sin(t * 8 + sx) * 0.15
        elif arms == 'wave' and sx == 1:
            ang = 2.5 + math.sin(t * 9) * 0.35
        elif arms == 'point' and sx == 1:
            ang = 1.75
        elif arms == 'hold':
            ang = sx * 0.9
        else:
            ang = sx * 0.15 + math.radians(sway) * sx
        ctx.rotate(-ang if sx == 1 else -ang)
        rrect(ctx, -18, 0, 36, 140, 18); shape(ctx, top)
        ctx.arc(0, 150, 22, 0, 2 * math.pi); shape(ctx, skin)
        ctx.restore()
    # tête
    ctx.save(); ctx.translate(0, -420); ctx.rotate(math.sin(t * 1.7 + seed) * 0.03)
    if hairstyle == 'long':
        rrect(ctx, -115, -90, 230, 200, 80); shape(ctx, hair)
    if hairstyle == 'bun':
        ctx.arc(0, -105, 50, 0, 2 * math.pi); shape(ctx, hair)
    ellipse(ctx, 0, 0, 100, 98); shape(ctx, skin)
    if hairstyle in ('short', 'long', 'bun'):
        ctx.move_to(-102, -5); ctx.curve_to(-100, -115, 100, -115, 102, -5)
        ctx.curve_to(60, -55, -60, -55, -102, -5); shape(ctx, hair, lw=5)
    elif hairstyle == 'bald':
        for sx in (-1, 1):
            ellipse(ctx, sx * 92, -10, 22, 40); shape(ctx, hair, lw=4)
    elif hairstyle == 'curly':
        for a in range(200, 345, 25):
            r = math.radians(a)
            ctx.arc(math.cos(r) * 92, math.sin(r) * 85, 34, 0, 2 * math.pi); shape(ctx, hair, lw=4)
    for sx in (-1, 1):
        ellipse(ctx, sx * 60, 28, 19, 12); fill(ctx, '#e98b7a', 0.6); ctx.fill()
    ellipse(ctx, 0, 14, 18, 15); shape(ctx, skin, lw=4)
    eyes(ctx, 0, -14, 36, 17, look=look, blink=blink_at(t, seed), mood=mood)
    if glasses:
        fill(ctx, OUT); ctx.set_line_width(5)
        for sx in (-1, 1):
            ctx.arc(sx * 36, -14, 27, 0, 2 * math.pi); ctx.stroke()
        ctx.move_to(-9, -14); ctx.line_to(9, -14); ctx.stroke()
    fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    tilt = {'sad': 0.35, 'shock': -0.1, 'angry': -0.35}.get(mood, 0)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 36, -48 - (12 if mood == 'shock' else 0)); ctx.rotate(sx * tilt)
        ctx.move_to(-18, 0); ctx.line_to(18, 0); ctx.stroke(); ctx.restore()
    if moustache:
        ctx.save(); ctx.translate(0, 38); ctx.move_to(0, -6)
        ctx.curve_to(-30, -20, -65, -10, -72, 10); ctx.curve_to(-45, 4, -20, 10, 0, 4)
        ctx.curve_to(20, 10, 45, 4, 72, 10); ctx.curve_to(65, -10, 30, -20, 0, -6)
        shape(ctx, moustache if isinstance(moustache, str) else '#5b3a26', lw=4); ctx.restore()
    mouth(ctx, 0, 62, 44, talk_amt(t, talk), mood)
    if cry:
        for sx in (-1, 1):
            for k in range(2):
                ph = ((t * 1.5 + k * 0.5 + (sx + 1) * 0.2) % 1.0)
                ctx.save(); ctx.translate(sx * 40, 5 + ph * 90)
                ctx.move_to(0, -14); ctx.curve_to(10, 0, 10, 10, 0, 12); ctx.curve_to(-10, 10, -10, 0, 0, -14)
                fill(ctx, '#7cc7ff', 1 - ph); ctx.fill(); ctx.restore()
    if hat == 'cap':
        ellipse(ctx, 0, -78, 104, 36); shape(ctx, '#2f4f8a')
        rrect(ctx, 20, -80, 120, 22, 10); shape(ctx, '#2f4f8a')
    elif hat == 'postier':
        rrect(ctx, -90, -130, 180, 70, 20); shape(ctx, '#f2c230')
        rrect(ctx, -100, -72, 200, 22, 10); shape(ctx, '#2f4f8a')
    ctx.restore()
    ctx.restore()


def rain(ctx, x0, x1, y0, y1, t, n=40, col='#7cc7ff'):
    fill(ctx, col); ctx.set_line_width(5); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    for i in range(n):
        rx = x0 + ((i * 97) % 1000) / 1000 * (x1 - x0)
        ph = ((t * 1.6 + i * 0.137) % 1.0)
        ry = y0 + ph * (y1 - y0)
        ctx.move_to(rx, ry); ctx.line_to(rx - 6, ry + 30); ctx.stroke()


def pigeon(ctx, x, y, s=1.0, t=0.0, face=1):
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    ctx.translate(0, -abs(math.sin(t * 6)) * 4)
    ellipse(ctx, 0, 0, 55, 38); shape(ctx, '#9aa3b5')
    ctx.arc(45, -35, 26, 0, 2 * math.pi); shape(ctx, '#7f88a0')
    ctx.move_to(68, -38); ctx.line_to(88, -32); ctx.line_to(68, -27); ctx.close_path(); shape(ctx, '#f0b040', lw=3)
    ctx.arc(50, -40, 5, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ellipse(ctx, -10, -5, 30, 18); shape(ctx, '#7f88a0', lw=4)
    fill(ctx, '#f08a5d'); ctx.set_line_width(5)
    for dx in (-12, 12):
        ctx.move_to(dx, 35); ctx.line_to(dx, 50); ctx.stroke()
    ctx.restore()


def squirrel(ctx, x, y, s=1.0, t=0.0, face=1):
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    ctx.move_to(-20, 10); ctx.curve_to(-90, 0, -100, -110, -40, -100); ctx.curve_to(-60, -60, -40, -20, -20, 10)
    shape(ctx, '#c46a2b', lw=5)
    ellipse(ctx, 0, -10, 32, 40); shape(ctx, '#d9803a')
    ctx.arc(10, -60, 26, 0, 2 * math.pi); shape(ctx, '#d9803a')
    for ex in (-6, 26):
        ctx.move_to(ex - 6, -78); ctx.line_to(ex, -98); ctx.line_to(ex + 6, -78); ctx.close_path(); shape(ctx, '#d9803a', lw=4)
    ctx.arc(20, -62, 5, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ctx.restore()
