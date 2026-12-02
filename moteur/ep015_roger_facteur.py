"""Épisode 15 : Roger voulait juste livrer une lettre."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person, rain
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep015-roger-facteur'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def roger(ctx, x, y, s=1.0, t=0.0, bag=True, **kw):
    person(ctx, x, y, s=s, t=t, skin='#efc09a', top='#2f5d8a', legs='#24384f', hair='#9a9a9a',
           hairstyle='short', hat='postier', moustache='#9a9a9a', seed=8, **kw)
    if bag:
        f = kw.get('face', 1)
        ctx.save(); ctx.translate(x, y); ctx.scale(s * f, s)
        ctx.move_to(-70, -320); ctx.line_to(80, -150); fill(ctx, '#7a4b2e'); ctx.set_line_width(12); ctx.stroke()
        rrect(ctx, 40, -190, 120, 100, 16); shape(ctx, '#f2c230')
        rrect(ctx, 40, -190, 120, 40, 16); shape(ctx, '#d9a520')
        ctx.restore()


def letter(ctx, x, y, s=1.0, rot=0.0, label=None):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot); ctx.scale(s, s)
    rrect(ctx, -110, -70, 220, 140, 10); shape(ctx, '#ffffff')
    ctx.move_to(-110, -70); ctx.line_to(0, 10); ctx.line_to(110, -70)
    fill(ctx, OUT); ctx.set_line_width(5); ctx.stroke()
    rrect(ctx, 60, -55, 36, 44, 4); shape(ctx, '#d8343f', lw=3)
    ctx.restore()


def mailbox(ctx, x, y, s=1.0, col='#f2c230', post=True):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    if post:
        rrect(ctx, -12, -200, 24, 200, 6); shape(ctx, '#7a4b2e')
    rrect(ctx, -70, -300, 140, 110, 30); shape(ctx, col)
    rrect(ctx, -40, -265, 80, 14, 7); fill(ctx, OUT); ctx.fill()
    ctx.restore()


def puffy(ctx, x, y, s=1.0, col='#ffffff', lw=6):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for dx, dy, r in [(-110, 20, 70), (-40, -30, 95), (60, -20, 85), (130, 25, 65), (0, 40, 80)]:
        ctx.arc(dx, dy, r, 0, 2 * math.pi); ctx.close_path()
    fill(ctx, OUT); ctx.set_line_width(lw * 2); ctx.stroke_preserve(); fill(ctx, col); ctx.fill()
    ctx.restore()


def old_cloud(ctx, x, y, s=1.0, t=0.0, mood='normal', talk=False, col='#ffffff'):
    puffy(ctx, x, y, s, col)
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    eyes(ctx, 0, -10, 45, 18, mood=mood, blink=blink_at(t, 12))
    fill(ctx, OUT); ctx.set_line_width(7)
    tilt = -0.4 if mood == 'angry' else 0.15
    for sx in (-1, 1):
        ctx.save(); ctx.translate(sx * 45, -45); ctx.rotate(sx * tilt)
        ctx.move_to(-22, 0); ctx.line_to(22, 0); ctx.stroke(); ctx.restore()
    ctx.save(); ctx.translate(0, 35); ctx.move_to(0, -6)
    ctx.curve_to(-30, -20, -75, -10, -85, 15); ctx.curve_to(-50, 6, -20, 12, 0, 4)
    ctx.curve_to(20, 12, 50, 6, 85, 15); ctx.curve_to(75, -10, 30, -20, 0, -6)
    shape(ctx, '#c9ccd6', lw=4); ctx.restore()
    mouth(ctx, 0, 70, 44, talk_amt(t, talk), 'sad' if mood == 'angry' else mood)
    ctx.restore()


def village(ctx, t):
    sky(ctx, '#8fd3ff', '#ffe7b8')
    sun(ctx, 900, 220, 75)
    cloud(ctx, 220 + t * 12, 260, 0.9); cloud(ctx, 700 - t * 8, 420, 0.6)
    floor(ctx, FLOOR_Y, '#c9b48f', '#a8977c')
    for i, (hx, c, r) in enumerate(((-40, '#f3e0c0', '#b5523b'), (330, '#e8d2b0', '#8a3b3b'), (700, '#f0d9c4', '#6d4430'))):
        rrect(ctx, hx, 640, 340, 550, 8); shape(ctx, c)
        ctx.move_to(hx - 20, 650); ctx.line_to(hx + 170, 530); ctx.line_to(hx + 360, 650); ctx.close_path(); shape(ctx, r)
        rrect(ctx, hx + 40, 720, 100, 100, 10); shape(ctx, '#bfe6f5', lw=5)
        rrect(ctx, hx + 200, 900, 100, 290, 10); shape(ctx, '#7a4b2e')


# ============ s0 : trente ans de tournée ============
def s0(ctx, t, d):
    village(ctx, t)
    for i, x in enumerate((140, 500, 870)):
        mailbox(ctx, x, FLOOR_Y + 20, s=0.8, col=['#f2c230', '#4f9a6b', '#d8343f'][i])
    x = -150 + ease(prog(t, 0, 3.0)) * 600
    roger(ctx, x, FLOOR_Y + 40, s=0.85, t=t, walk=t * 1.8 if t < 3 else 0, mood='happy', look=(1, 0))
    p = prog(t, 3.0, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(780, 450); ctx.rotate(0.1); k = ease_out_back(p); ctx.scale(k, k)
        ctx.arc(0, 0, 120, 0, 2 * math.pi); shape(ctx, '#f2c230')
        text(ctx, '30', 0, 15, 90, OUT, font='Inter Display Black')
        text(ctx, 'ANS', 0, 70, 40, OUT, font='Inter Display Black')
        ctx.restore()


# ============ s1 : adresse inconnue ============
def s1(ctx, t, d):
    village(ctx, t)
    roger(ctx, 300, FLOOR_Y + 40, s=0.9, t=t, mood='normal' if t < 2.5 else 'shock', look=(1, -1), arms='hold')
    p = ease_out_back(prog(t, 0.4, 0.5))
    if p > 0:
        ctx.save(); ctx.translate(680, 440); ctx.rotate(-0.06); ctx.scale(p, p)
        rrect(ctx, -300, -170, 600, 340, 16); shape(ctx, '#ffffff')
        rrect(ctx, 180, -140, 90, 110, 6); shape(ctx, '#d8343f', lw=4)
        text(ctx, 'M. Nuage', -40, -30, 54, OUT, font='Inter Display Black')
        text(ctx, '12 bis, rue du Nuage', 0, 50, 48, '#2f5d8a', font='Inter Display Black')
        text(ctx, 'CIEL', 0, 120, 40, OUT)
        ctx.restore()
    letter(ctx, 300 + 0.9 * 100, FLOOR_Y + 40 - 0.9 * 170, s=0.45, rot=-0.2)
    if t > 2.6:
        bubble(ctx, 260, 360, "?", size=100, tail=(0, 1), pop=prog(t, 2.6, 0.25))


# ============ s2 : il lève la tête ============
def s2(ctx, t, d):
    up = ease(prog(t, 1.8, 1.4))
    village(ctx, t)
    # boîte aux lettres suspendue au nuage, en haut
    cy = -520 + up * 720 + math.sin(t * 1.5) * 15
    fill(ctx, OUT); ctx.set_line_width(5)
    ctx.move_to(560, cy + 60); ctx.line_to(560, cy + 190); ctx.stroke()
    mailbox(ctx, 560, cy + 490, s=1.0, col='#f2c230', post=False)
    puffy(ctx, 560, cy, 1.1)
    text(ctx, '12 bis', 560, cy + 260 + 30, 34, OUT, font='Inter Display Black')
    look = (-1, 0) if (t < 2.0 and math.sin(t * 2.5) < 0) else ((1, 0) if t < 2.0 else (0, -1))
    roger(ctx, 400, FLOOR_Y + 40, s=0.9, t=t, look=look, mood='shock' if t > 2.4 else 'normal')
    if t > 3.4:
        bubble(ctx, 220, 560, "Ah.", size=80, tail=(-0.5, 1), pop=prog(t, 3.4, 0.3))


# ============ s3 : la pile de colis, la ville de nuages ============
def s3(ctx, t, d):
    sky(ctx, '#6fbff5', '#cbe9ff')
    split = d * 0.45
    if t < split:
        floor(ctx, FLOOR_Y, '#c9b48f', '#a8977c')
        n = int(1 + ease(prog(t, 0, split - 0.3)) * 7)
        for i in range(n):
            w = 260 - (i % 3) * 30
            rrect(ctx, 540 - w / 2 + (i % 2) * 20 - 10, FLOOR_Y - (i + 1) * 110, w, 110, 8)
            shape(ctx, '#c98b55' if i % 2 else '#b9773f')
            ctx.move_to(540 - 40, FLOOR_Y - (i + 1) * 110 + 55); ctx.line_to(540 + 40, FLOOR_Y - (i + 1) * 110 + 55)
            fill(ctx, '#e8d29a'); ctx.set_line_width(14); ctx.stroke()
        roger(ctx, 540, FLOOR_Y - n * 110 + 5, s=0.6, t=t, arms='up', mood='angry', look=(0, -1))
    else:
        tt = t - split
        for i, (cx, cy, sc) in enumerate(((220, 520, 1.1), (820, 480, 1.0), (520, 900, 1.5), (180, 1050, 0.9), (900, 1060, 1.0))):
            puffy(ctx, cx, cy + math.sin(t + i) * 8, sc)
            # petites maisons
            rrect(ctx, cx - 50, cy - 110 * sc, 100, 90, 8); shape(ctx, '#e3eefc', lw=5)
            ctx.move_to(cx - 60, cy - 110 * sc); ctx.line_to(cx, cy - 160 * sc); ctx.line_to(cx + 60, cy - 110 * sc)
            ctx.close_path(); shape(ctx, '#9fb8e0', lw=5)
            rrect(ctx, cx - 15, cy - 80 * sc, 30, 40, 4); shape(ctx, '#ffe08a', lw=4)
        rrect(ctx, 380, 320, 320, 80, 14); shape(ctx, '#fff3d6')
        text(ctx, 'rue du Nuage', 540, 375, 46, OUT, font='Inter Display Black')
        roger(ctx, 520, 900 - 70, s=0.6, t=t, mood='shock', look=(0, -0.5), walk=tt * 1.5 if tt < 1.5 else 0)


# ============ s4 : facture d'eau ============
def s4(ctx, t, d):
    sky(ctx, '#6fbff5', '#cbe9ff')
    puffy(ctx, 540, 1150, 2.2)
    angry = t > 3.0
    old_cloud(ctx, 640, 600, s=1.4, t=t, mood='angry' if angry else 'normal', talk=(1.0 < t < 2.6),
              col='#ffffff' if not angry else '#c9ccd6')
    roger(ctx, 250, 1110, s=0.7, t=t, look=(1, -0.5), mood='shock' if angry else 'normal', bag=True)
    p = ease_out_back(prog(t, 1.6, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(640, 330); ctx.rotate(0.05); ctx.scale(p, p)
        rrect(ctx, -230, -110, 460, 220, 10); shape(ctx, '#ffffff')
        text(ctx, "FACTURE D'EAU", 0, -30, 50, '#2f5d8a', font='Inter Display Black')
        text(ctx, '9 999 999 €', 0, 50, 58, '#d8343f', font='Inter Display Black')
        ctx.restore()
    if angry:
        for k in range(3):
            ph = (t * 1.3 + k / 3) % 1
            ctx.arc(860 + k * 30, 560 - ph * 120, 20 + ph * 20, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.7 * (1 - ph)); ctx.fill()


# ============ s5 : il pleut sur Roger ============
def s5(ctx, t, d):
    sky(ctx, '#7d8aa0', '#b8c2d0')
    floor(ctx, FLOOR_Y, '#8a8f99', '#6f7480')
    for i, x in enumerate((130, 860)):
        mailbox(ctx, x, FLOOR_Y + 20, s=0.75, col=['#4f9a6b', '#d8343f'][i])
    x = 260 + ease(prog(t, 0, d - 1.4)) * 420
    roger(ctx, x, FLOOR_Y + 40, s=0.85, t=t, walk=t * 1.4, mood='sad', look=(1, 0))
    cx = x + 20
    rain(ctx, cx - 160, cx + 160, 520, FLOOR_Y + 40, t, n=26)
    old_cloud(ctx, cx, 420, s=0.95, t=t, mood='angry', col='#9aa1b0')
    if t > 2.2:
        bubble(ctx, cx + 60, 150 + 40, "GRRR !", size=60, tail=(0, 1), pop=prog(t, 2.2, 0.3), maxw=440)
    # flaques
    for fx in (200, 520, 840):
        ellipse(ctx, fx, FLOOR_Y + 90, 90, 14); fill(ctx, '#9fcbe8', 0.8); ctx.fill()
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
