"""Personnages et objets génériques pour les épisodes 2-4 (lot 2)."""
import math
import cairo
from lib import *

def person(ctx, x, y, s=1.0, t=0.0, skin='#f2c4a0', body='#3d6fb6', legs='#4b4f66', hair='#5b3a26',
           style='short', hat=None, mood='normal', talk=False, look=(0, 0), walk=0.0, face=1,
           mustache=False, glasses=False, arms_up=0.0, dress=False, seed=0, apron=None):
    """Personnage générique. (x,y) = pieds. style: short/bun/curly/bald/long"""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = abs(math.sin(walk * math.pi)) * 10 if walk else 0
    ctx.translate(0, -bob)
    for sx, ph in ((-1, 0), (1, math.pi)):
        sw = math.sin(walk * math.pi + ph) * 18 if walk else 0
        ctx.save(); ctx.translate(sx * 28 + sw, 0)
        rrect(ctx, -18, -120, 36, 110, 12); shape(ctx, skin if dress else legs)
        ellipse(ctx, 10, -8, 34, 16); shape(ctx, '#3a2a22')
        ctx.restore()
    if dress:
        ctx.move_to(-70, -330); ctx.line_to(70, -330); ctx.line_to(110, -90); ctx.line_to(-110, -90); ctx.close_path()
        shape(ctx, body)
    else:
        rrect(ctx, -85, -330, 170, 230, 70); shape(ctx, body)
    if apron:
        rrect(ctx, -55, -290, 110, 190, 24); shape(ctx, apron)
    arm = math.sin(t * 2.2 + seed) * 6
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 78, -300)
        ctx.rotate(sx * 0.15 + math.radians(arm) * sx + sx * arms_up * 2.4)
        rrect(ctx, -18, 0, 36, 140, 18); shape(ctx, body)
        ctx.arc(0, 150, 22, 0, 2 * math.pi); shape(ctx, skin)
        ctx.restore()
    ctx.save(); ctx.translate(0, -420)
    ctx.rotate(math.sin(t * 1.7 + seed) * 0.03)
    if style == 'bun':
        ctx.arc(0, -105, 50, 0, 2 * math.pi); shape(ctx, hair)
    if style == 'long':
        rrect(ctx, -110, -60, 220, 190, 70); shape(ctx, hair)
    if style == 'curly':
        for a in range(0, 360, 40):
            r = math.radians(a)
            ctx.arc(math.cos(r) * 92, math.sin(r) * 82 - 20, 42, 0, 2 * math.pi); shape(ctx, hair, lw=5)
    ellipse(ctx, 0, 0, 100, 98); shape(ctx, skin)
    if style in ('short', 'bun', 'long'):
        ctx.move_to(-102, -5); ctx.curve_to(-100, -115, 100, -115, 102, -5)
        ctx.curve_to(60, -55, -60, -55, -102, -5); shape(ctx, hair, lw=5)
    if style == 'bald':
        for sx in (-1, 1):
            ellipse(ctx, sx * 95, -10, 22, 34); shape(ctx, hair, lw=4)
    for sx in (-1, 1):
        ellipse(ctx, sx * 60, 28, 19, 12); fill(ctx, '#e98b7a', 0.55); ctx.fill()
    ellipse(ctx, 0, 14, 18, 15); shape(ctx, skin, lw=4)
    eyes(ctx, 0, -12, 36, 16, look=look, blink=blink_at(t, seed), mood=mood)
    if glasses:
        fill(ctx, OUT); ctx.set_line_width(5)
        for sx in (-1, 1):
            ctx.arc(sx * 36, -12, 27, 0, 2 * math.pi); ctx.stroke()
        ctx.move_to(-9, -12); ctx.line_to(9, -12); ctx.stroke()
    fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    tilt = {'sad': 0.35, 'shock': -0.1, 'angry': -0.35}.get(mood, 0)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 36, -46 - (12 if mood == 'shock' else 0)); ctx.rotate(sx * tilt)
        ctx.move_to(-18, 0); ctx.line_to(18, 0); ctx.stroke(); ctx.restore()
    if mustache:
        ctx.save(); ctx.translate(0, 38)
        ctx.move_to(0, -6); ctx.curve_to(-30, -20, -70, -10, -70, 12); ctx.curve_to(-50, 5, -20, 12, 0, 4)
        ctx.curve_to(20, 12, 50, 5, 70, 12); ctx.curve_to(70, -10, 30, -20, 0, -6)
        shape(ctx, hair, lw=4); ctx.restore()
    mouth(ctx, 0, 62, 44, talk_amt(t + seed, talk), mood)
    if hat == 'cap':
        ctx.move_to(-95, -40); ctx.curve_to(-95, -130, 95, -130, 95, -40); ctx.close_path(); shape(ctx, '#3e7d4a')
        ellipse(ctx, 70, -42, 70, 16); shape(ctx, '#3e7d4a')
    elif hat == 'straw':
        ellipse(ctx, 0, -60, 150, 30); shape(ctx, '#e8c66a')
        rrect(ctx, -75, -130, 150, 75, 30); shape(ctx, '#e8c66a')
        rrect(ctx, -75, -80, 150, 18, 6); shape(ctx, '#d8343f', lw=4)
    elif hat == 'mayor':
        rrect(ctx, -70, -190, 140, 120, 10); shape(ctx, '#222230')
        ellipse(ctx, 0, -72, 120, 22); shape(ctx, '#222230')
    elif hat == 'driver':
        rrect(ctx, -80, -120, 160, 60, 20); shape(ctx, '#2f4f8a')
        ellipse(ctx, 0, -60, 100, 18); shape(ctx, '#1d2f55')
    ctx.restore()
    ctx.restore()

def tomato(ctx, x, y, r, t=0.0, face=False, mood='proud', talk=False, crown=False, look=(0, 0)):
    """Tomate. (x,y) = centre."""
    ctx.save(); ctx.translate(x, y)
    sq = 1 + 0.02 * math.sin(t * 3)
    ctx.save(); ctx.scale(1.08 * sq, 0.92 / sq)
    ctx.arc(0, 0, r, 0, 2 * math.pi); ctx.restore()
    g = cairo.RadialGradient(-r * 0.35, -r * 0.35, r * 0.1, 0, 0, r * 1.1)
    g.add_color_stop_rgb(0, 1, 0.45, 0.4); g.add_color_stop_rgb(1, 0.78, 0.1, 0.1)
    ctx.set_source(g); ctx.fill_preserve(); fill(ctx, OUT); ctx.set_line_width(LW); ctx.stroke()
    ellipse(ctx, -r * 0.4, -r * 0.45, r * 0.18, r * 0.1); fill(ctx, '#ffffff', 0.5); ctx.fill()
    # feuilles
    ctx.save(); ctx.translate(0, -r * 0.88)
    for k in range(5):
        ctx.save(); ctx.rotate(-1.2 + k * 0.6)
        ellipse(ctx, 0, -r * 0.12, r * 0.08, r * 0.2); shape(ctx, '#3f9a3a', lw=4)
        ctx.restore()
    rrect(ctx, -r * 0.03, -r * 0.25, r * 0.06, r * 0.2, 4); shape(ctx, '#3f9a3a', lw=3)
    ctx.restore()
    if face:
        k = r / 200
        ctx.save(); ctx.scale(k, k)
        eyes(ctx, 0, -10, 60, 26, look=look, blink=blink_at(t, 5), mood='normal')
        mouth(ctx, 0, 70, 70, talk_amt(t, talk), mood)
        ctx.restore()
    if crown:
        ctx.save(); ctx.translate(0, -r * 1.05); k = r / 160; ctx.scale(k, k)
        ctx.move_to(-70, 10); ctx.line_to(-75, -70); ctx.line_to(-38, -30); ctx.line_to(0, -90)
        ctx.line_to(38, -30); ctx.line_to(75, -70); ctx.line_to(70, 10); ctx.close_path()
        shape(ctx, '#f5c542', lw=6)
        ctx.restore()
    ctx.restore()

def flag(ctx, x, y, t, cols=('#d8343f', '#ffffff', '#d8343f'), emblem=True, h=420):
    """Drapeau sur mât, (x,y) = pied du mât."""
    rrect(ctx, x - 8, y - h, 16, h, 6); shape(ctx, '#8a8f99', lw=4)
    ctx.save(); ctx.translate(x + 8, y - h + 10)
    wv = lambda u: math.sin(t * 5 + u * 0.03) * 10 * (u / 240)
    ctx.move_to(0, 0)
    for u in range(0, 241, 20):
        ctx.line_to(u, wv(u))
    for u in range(240, -1, -20):
        ctx.line_to(u, 150 + wv(u))
    ctx.close_path(); shape(ctx, cols[1])
    for k, c in ((0, cols[0]), (2, cols[2])):
        u0 = k * 80
        ctx.move_to(u0, wv(u0)); ctx.line_to(u0 + 80, wv(u0 + 80)); ctx.line_to(u0 + 80, 150 + wv(u0 + 80)); ctx.line_to(u0, 150 + wv(u0)); ctx.close_path()
        fill(ctx, c); ctx.fill()
    if emblem:
        ctx.arc(120, 75 + wv(120), 34, 0, 2 * math.pi); shape(ctx, '#e8402f', lw=4)
        ctx.arc(108, 64 + wv(120), 8, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.6); ctx.fill()
    ctx.restore()

def notes(ctx, x, y, t, col='#2b2118'):
    """Notes de musique qui flottent."""
    for i in range(4):
        ph = (t * 0.6 + i * 0.25) % 1
        nx = x + math.sin(ph * 6 + i) * 40 + i * 30
        ny = y - ph * 260
        a = 1 - ph
        ctx.save(); ctx.translate(nx, ny)
        ellipse(ctx, 0, 0, 16, 12); fill(ctx, col, a); ctx.fill()
        ctx.rectangle(12, -60, 6, 60); ctx.fill()
        if i % 2:
            ctx.rectangle(12, -60, 30, 8); ctx.fill()
        ctx.restore()

def stamp(ctx, x, y, txt, p, col='#d8343f', rot=0.2, size=60):
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); k = ease_out_back(p); ctx.scale(k, k)
    w = text_width(ctx, txt, size) + 60
    rrect(ctx, -w / 2, -size * 0.85, w, size * 1.6, 14); fill(ctx, col, 0.92); ctx.fill()
    text(ctx, txt, 0, size * 0.35, size, '#ffffff', font='Inter Display Black')
    ctx.restore()

def pigeon(ctx, x, y, s=1.0, t=0.0, cap=False, flap=0.0, face=1, look=(0, 0), talk=False, mood='proud'):
    """Pigeon (x,y) = pieds."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    for sx in (-1, 1):
        fill(ctx, '#e07a3a'); ctx.set_line_width(8); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        ctx.move_to(sx * 25, -60); ctx.line_to(sx * 25, 0); ctx.stroke()
        ctx.move_to(sx * 25 - 20, 0); ctx.line_to(sx * 25 + 20, 0); ctx.stroke()
    ellipse(ctx, 0, -140, 110, 90); shape(ctx, '#8d93a8')
    ctx.move_to(-100, -150); ctx.line_to(-170, -110); ctx.line_to(-100, -110); ctx.close_path(); shape(ctx, '#6e7488')
    ctx.save(); ctx.translate(-20, -150); ctx.rotate(-flap * 1.2)
    ellipse(ctx, -30, 0, 80, 45); shape(ctx, '#737a90'); ctx.restore()
    ellipse(ctx, 50, -230, 70, 60); shape(ctx, '#7f6aa8')
    ellipse(ctx, 70, -290, 60, 55); shape(ctx, '#8d93a8')
    ctx.move_to(118, -295); ctx.line_to(165, -280); ctx.line_to(118, -268); ctx.close_path(); shape(ctx, '#e8b04a', lw=4)
    ctx.save(); ctx.translate(80, -305); k = 0.6; ctx.scale(k, k)
    eyes(ctx, 0, 0, 0.1, 20, look=look, blink=blink_at(t, 3), mood='normal')
    ctx.restore()
    if cap:
        ctx.save(); ctx.translate(70, -335)
        rrect(ctx, -60, -40, 120, 50, 18); shape(ctx, '#2f4f8a')
        ellipse(ctx, 50, 8, 55, 12); shape(ctx, '#1d2f55')
        ctx.arc(0, -15, 10, 0, 2 * math.pi); shape(ctx, '#f5c542', lw=3)
        ctx.restore()
    ctx.restore()
