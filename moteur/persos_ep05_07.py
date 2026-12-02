"""Personnages et objets génériques (épisodes 005-007)."""
import math
import cairo
from lib import *


def personne(ctx, x, y, s=1.0, t=0.0, walk=0.0, mood='normal', talk=False, look=(0, 0),
             skin='#f2c4a0', top='#3d6fb6', pants='#4b4f66', hair='short', hair_col='#5b3a26',
             glasses=False, mustache=False, dress=False, arm_up=0.0, arm_up_l=0.0, seed=0, face=1,
             apron=None, cap=None, white_hair=False):
    """Personnage générique, (x,y) = pieds. arm_up = bras droit levé (0..1)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = abs(math.sin(walk * math.pi)) * 10 if walk else 0
    ctx.translate(0, -bob)
    for sx, ph in ((-1, 0), (1, math.pi)):
        sw = math.sin(walk * math.pi + ph) * 18 if walk else 0
        ctx.save(); ctx.translate(sx * 28 + sw, 0)
        rrect(ctx, -18, -120, 36, 110, 12); shape(ctx, skin if dress else pants)
        ellipse(ctx, 10, -8, 34, 16); shape(ctx, '#3a2a22')
        ctx.restore()
    if dress:
        ctx.move_to(-65, -330); ctx.line_to(65, -330); ctx.line_to(105, -100); ctx.line_to(-105, -100)
        ctx.close_path(); shape(ctx, top)
    else:
        rrect(ctx, -85, -330, 170, 230, 70); shape(ctx, top)
    if apron:
        rrect(ctx, -55, -290, 110, 190, 25); shape(ctx, apron)
    arm = math.sin(t * 2.2 + seed) * 6
    for sx in (-1, 1):
        up = arm_up if sx == 1 else arm_up_l
        ctx.save(); ctx.translate(sx * 78, -300)
        ctx.rotate(sx * 0.15 + math.radians(arm) * sx - sx * up * 2.6)
        rrect(ctx, -18, 0, 36, 140, 18); shape(ctx, top)
        ctx.arc(0, 150, 22, 0, 2 * math.pi); shape(ctx, skin)
        ctx.restore()
    ctx.save(); ctx.translate(0, -420)
    ctx.rotate(math.sin(t * 1.7 + seed) * 0.03)
    hc = '#e8e8ee' if white_hair else hair_col
    if hair == 'long':
        rrect(ctx, -115, -80, 230, 230, 80); shape(ctx, hc)
    if hair == 'bun':
        ctx.arc(0, -110, 50, 0, 2 * math.pi); shape(ctx, hc)
    if hair == 'curly':
        for a in range(0, 360, 40):
            r = math.radians(a)
            ctx.arc(math.cos(r) * 92, math.sin(r) * 80 - 20, 42, 0, 2 * math.pi); shape(ctx, hc, lw=5)
    ellipse(ctx, 0, 0, 100, 98); shape(ctx, skin)
    for sx in (-1, 1):
        ellipse(ctx, sx * 60, 25, 19, 12); fill(ctx, '#e98b7a', 0.6); ctx.fill()
    ellipse(ctx, 0, 12, 18, 15); shape(ctx, skin, lw=5)
    eyes(ctx, 0, -18, 36, 17, look=look, blink=blink_at(t, seed), mood=mood)
    if glasses:
        fill(ctx, OUT); ctx.set_line_width(6)
        for sx in (-1, 1):
            ctx.new_sub_path(); ctx.arc(sx * 36, -18 + glasses_dy(glasses), 30, 0, 2 * math.pi); ctx.stroke()
        ctx.move_to(-6, -18 + glasses_dy(glasses)); ctx.line_to(6, -18 + glasses_dy(glasses)); ctx.stroke()
    fill(ctx, OUT); ctx.set_line_width(7); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    tilt = {'sad': 0.35, 'shock': -0.1, 'angry': -0.35}.get(mood, 0)
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 36, -55 - (12 if mood == 'shock' else 0)); ctx.rotate(sx * tilt)
        ctx.move_to(-18, 0); ctx.line_to(18, 0); ctx.stroke(); ctx.restore()
    if mustache:
        ctx.save(); ctx.translate(0, 36)
        ctx.move_to(0, -6)
        ctx.curve_to(-30, -20, -60, -10, -66, 10); ctx.curve_to(-40, 4, -20, 10, 0, 4)
        ctx.curve_to(20, 10, 40, 4, 66, 10); ctx.curve_to(60, -10, 30, -20, 0, -6)
        shape(ctx, hc, lw=4); ctx.restore()
    mouth(ctx, 0, 62, 44, talk_amt(t, talk), mood)
    if hair in ('short', 'long', 'bun'):
        ctx.move_to(-100, -10); ctx.curve_to(-105, -115, 105, -115, 100, -10)
        ctx.curve_to(60, -65, -60, -65, -100, -10); shape(ctx, hc, lw=5)
    elif hair == 'bald':
        ctx.move_to(-98, 0); ctx.curve_to(-110, -30, -95, -50, -80, -45); shape(ctx, hc, lw=4)
        ctx.move_to(98, 0); ctx.curve_to(110, -30, 95, -50, 80, -45); shape(ctx, hc, lw=4)
    if cap:
        ctx.move_to(-95, -40); ctx.curve_to(-95, -120, 95, -120, 95, -40); ctx.close_path(); shape(ctx, cap)
        rrect(ctx, 20, -55, 120, 24, 12); shape(ctx, cap)
    ctx.restore()
    ctx.restore()


def glasses_dy(g):
    """glasses=True -> 0 ; glasses=nombre -> décalage vers le bas (lunettes qui glissent)."""
    return 0 if g is True else float(g)


def _windows(ctx):
    ctx.move_to(-115, -190); ctx.curve_to(-95, -280, -10, -285, -10, -285); ctx.line_to(-10, -190); ctx.close_path()
    ctx.move_to(10, -190); ctx.line_to(10, -285); ctx.curve_to(90, -280, 120, -230, 128, -190); ctx.close_path()


def voiture(ctx, x, y, s=1.0, col='#d8343f', t=0.0, wheel_spin=0.0, shine=0.0, inside=None):
    """Petite voiture vue de côté, (x,y) = bas des roues, vers la droite. inside(ctx) dessine l'intérieur."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -230, -190, 460, 120, 50); shape(ctx, col)
    ctx.move_to(-140, -185); ctx.curve_to(-110, -310, 110, -310, 150, -185); ctx.close_path(); shape(ctx, col)
    _windows(ctx); fill(ctx, '#bfe6f5'); ctx.fill_preserve(); fill(ctx, OUT); ctx.set_line_width(5); ctx.stroke()
    if inside:
        ctx.save(); _windows(ctx); ctx.clip(); inside(ctx); ctx.restore()
        _windows(ctx); fill(ctx, '#bfe6f5', 0.2); ctx.fill_preserve(); fill(ctx, OUT); ctx.set_line_width(5); ctx.stroke()
    ellipse(ctx, 215, -150, 18, 14); shape(ctx, '#fff3b0', lw=4)
    for wx in (-140, 140):
        ctx.save(); ctx.translate(wx, -60); ctx.rotate(wheel_spin)
        ctx.arc(0, 0, 58, 0, 2 * math.pi); shape(ctx, '#2f2f3a')
        ctx.arc(0, 0, 26, 0, 2 * math.pi); shape(ctx, '#c9cbd6', lw=4)
        ctx.move_to(-20, 0); ctx.line_to(20, 0); fill(ctx, OUT); ctx.set_line_width(5); ctx.stroke()
        ctx.restore()
    if shine:
        for i in range(4):
            sparkle(ctx, -180 + i * 120, -230 + (i % 2) * 60, 18 + 6 * math.sin(t * 6 + i))
    ctx.restore()


def mouton(ctx, x, y, s=1.0, t=0.0, shine=0.0, mirrors=False, mood='normal', look=(0, 0), seat=False):
    """Mouton tout rond, (x,y) = pieds, tête à droite."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if not seat:
        for lx in (-90, -40, 40, 90):
            rrect(ctx, lx - 14, -90, 28, 90, 10); shape(ctx, '#3a3240')
    for a in range(0, 360, 30):
        r = math.radians(a)
        ctx.arc(math.cos(r) * 130, -190 + math.sin(r) * 90, 55, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=6)
    ellipse(ctx, 0, -190, 140, 100); fill(ctx, '#ffffff'); ctx.fill()
    if mirrors:
        for sx in (-1, 1):
            ctx.move_to(sx * 120, -260); ctx.line_to(sx * 170, -310); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
            ellipse(ctx, sx * 185, -320, 32, 24); shape(ctx, '#bfe6f5', lw=5)
    ctx.save(); ctx.translate(150, -230)
    ellipse(ctx, 0, 0, 62, 75); shape(ctx, '#3a3240')
    for sx in (-1, 1):
        ellipse(ctx, sx * 60, -25, 30, 14); shape(ctx, '#3a3240', lw=4)
    eyes(ctx, 0, -10, 24, 14, look=look, blink=blink_at(t, 3), mood=mood)
    for i in range(3):
        ctx.arc(-30 + i * 30, -75, 26, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=5)
    ctx.restore()
    if shine:
        for i in range(6):
            a = t * 1.5 + i
            sparkle(ctx, math.cos(a) * 220, -200 + math.sin(a) * 150, (22 + 8 * math.sin(t * 7 + i)) * shine, '#fffbe0')
    ctx.restore()


def canard(ctx, x, y, s=1.0, t=0.0, quack=False):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    ellipse(ctx, 0, 0, 70, 48); shape(ctx, '#ffd23f')
    ctx.arc(45, -55, 38, 0, 2 * math.pi); shape(ctx, '#ffd23f')
    op = 0.25 if quack else 0.05
    ctx.move_to(78, -60); ctx.line_to(120, -60 - op * 60); ctx.line_to(80, -48); ctx.close_path(); shape(ctx, '#ff8c2a', lw=4)
    ctx.move_to(78, -48); ctx.line_to(120, -40 + op * 60); ctx.line_to(80, -42); ctx.close_path(); shape(ctx, '#ff8c2a', lw=4)
    ctx.arc(52, -65, 6, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
    ctx.restore()


def pop_label(ctx, s, x, y, size, p, col='#ffe066', bg='#111111', rot=-0.06):
    """Petit panneau qui apparaît en pop."""
    if p <= 0:
        return
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); k = ease_out_back(p); ctx.scale(k, k)
    ctx.select_font_face('Inter Display Black', cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(size)
    w = ctx.text_extents(s).x_advance + 70
    rrect(ctx, -w / 2, -size * 0.9, w, size * 1.6, 24); shape(ctx, bg)
    text(ctx, s, 0, size * 0.32, size, col, font='Inter Display Black')
    ctx.restore()


def pigeon(ctx, x, y, s=1.0, t=0.0, mood='normal', look=(0, 0), face=1, seed=0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    bob = math.sin(t * 5 + seed) * 4
    ctx.translate(0, bob)
    for lx in (-15, 15):
        ctx.move_to(lx, -10); ctx.line_to(lx, 0); fill(ctx, '#e07a5f'); ctx.set_line_width(6); ctx.stroke()
    ellipse(ctx, 0, -60, 60, 50); shape(ctx, '#8d96a8')
    ellipse(ctx, -20, -60, 35, 25); shape(ctx, '#717a8c', lw=4)
    ctx.arc(35, -115, 30, 0, 2 * math.pi); shape(ctx, '#8d96a8')
    ctx.move_to(60, -118); ctx.line_to(85, -110); ctx.line_to(60, -104); ctx.close_path(); shape(ctx, '#f0c23b', lw=3)
    eyes(ctx, 35, -120, 10, 8, look=look, blink=blink_at(t, seed), mood=mood)
    ctx.restore()
