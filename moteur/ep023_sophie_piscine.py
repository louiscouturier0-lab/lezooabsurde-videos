"""Épisode 23 : Sophie voulait juste nager à la piscine."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3b import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep023-sophie-piscine'
LINES, VDUR, HOOK = episode(EP_ID)
WY = 900  # niveau de l'eau


def sophie(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#e8b48f', top='#1f9ad6', legs='#e8b48f', hair='#3a2a22',
           hairstyle='short', skirt=True, seed=1, **kw)
    # bonnet + lunettes de piscine
    f = kw.get('face', 1)
    ctx.save(); ctx.translate(x, y - 420 * s); ctx.scale(s * f, s)
    ctx.move_to(-104, -10); ctx.curve_to(-104, -135, 104, -135, 104, -10); ctx.close_path(); shape(ctx, '#ff6b8a')
    fill(ctx, '#2b2f38'); ctx.set_line_width(8)
    ctx.move_to(-100, -14); ctx.line_to(100, -14); ctx.stroke()
    for sx in (-1, 1):
        ellipse(ctx, sx * 36, -14, 30, 24); fill(ctx, '#7cd0ff', 0.4); ctx.fill_preserve()
        fill(ctx, '#2b2f38'); ctx.set_line_width(7); ctx.stroke()
    ctx.restore()


def sophie_swim(ctx, x, y, s=1.0, t=0.0):
    """Sophie qui nage (tête + bras)."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    a = t * 6
    for sx, ph in ((-1, 0), (1, math.pi)):
        ctx.save(); ctx.translate(sx * 60, 0); ctx.rotate(math.sin(a + ph) * 1.2)
        rrect(ctx, -16, -150, 32, 150, 16); shape(ctx, '#e8b48f'); ctx.restore()
    ctx.arc(0, -10, 70, 0, 2 * math.pi); shape(ctx, '#e8b48f')
    ctx.move_to(-72, -10); ctx.curve_to(-72, -100, 72, -100, 72, -10); ctx.close_path(); shape(ctx, '#ff6b8a')
    eyes(ctx, 0, -5, 26, 11, blink=0, mood='normal')
    ctx.restore()


def maitre_nageur(ctx, x, y, s=1.0, t=0.0, whistle=False, **kw):
    person(ctx, x, y, s=s, t=t, skin='#d9a27a', top='#d8343f', legs='#f2c230', hair='#f2d27a',
           hairstyle='short', seed=9, **kw)
    if whistle:
        f = kw.get('face', 1)
        ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
        sifflet(ctx, 70 * f, -360, t)
        ctx.restore()


def lane_sign(ctx, x, y, n, p=1.0):
    label(ctx, f'LIGNE {n}', x, y, 52, p, col='#ffffff', bg='#1f7fbf', rot=0.0)


def splash(ctx, x, y, t, k=1.0):
    for i in range(8):
        ph = (t * 1.5 + i / 8) % 1
        a = -math.pi / 2 + (i - 3.5) * 0.3
        r = ph * 160 * k
        ctx.arc(x + math.cos(a) * r, y + math.sin(a) * r * 1.4 + ph * ph * 120, 12 * (1 - ph) + 3, 0, 2 * math.pi)
        fill(ctx, '#ffffff', 0.8); ctx.fill()


# ============ s0 : Sophie, bonnet, lunettes, 20 longueurs ============
def s0(ctx, t, d):
    pool(ctx, t, WY)
    label(ctx, 'PISCINE MUNICIPALE', 540, 330, 58, prog(t, 0.1, 0.4), col='#ffffff', bg='#1f7fbf', rot=-0.03)
    sophie(ctx, 400, WY - 40, s=0.95, t=t, mood='happy', arms='up' if t > 2.5 else 'down', look=(1, 0))
    # tableau des longueurs
    ctx.save(); ctx.translate(820, 620)
    rrect(ctx, -150, -110, 300, 220, 20); shape(ctx, '#2b2f38')
    text(ctx, 'LONGUEURS', 0, -55, 36, '#ffe066', font='Inter Display Black')
    n = int(ease(prog(t, 1.2, d - 1.6)) * 20)
    text(ctx, f'{n:02d} / 20', 0, 55, 70, '#7cf0a0', font='Inter Display Black')
    ctx.restore()


# ============ s1 : un dauphin ligne 3 ============
def s1(ctx, t, d):
    pool(ctx, t, WY - 200)
    lane_sign(ctx, 540, 340, 3, prog(t, 0.2, 0.4))
    sophie(ctx, 180, WY - 240, s=0.75, t=t, mood='shock' if t > 2.4 else 'normal', look=(1, 1))
    # dauphin qui sort la tête
    up = ease(prog(t, 2.2, 0.8))
    ctx.save(); ctx.rectangle(0, -400, W, WY - 140 + 400 + 600); ctx.clip()
    dauphin(ctx, 640, WY + 220 - up * 160, s=1.1, t=t, rot=-0.35 * up, bonnet=False, goggles=False)
    ctx.restore()
    if t > 2.8:
        bubble(ctx, 260, 430, '!!', size=90, tail=(0, 1), pop=prog(t, 2.8, 0.25))


# ============ s2 : bonnet, lunettes, carte d'abonnement ============
def s2(ctx, t, d):
    pool(ctx, t, WY + 150, lanes=False)
    dauphin(ctx, 540, WY + 120 + math.sin(t * 2) * 10, s=1.6, t=t, rot=-0.15, bonnet=t > 0.4, goggles=t > 1.5)
    p = prog(t, 2.6, 0.5)
    if p > 0:
        carte_abo(ctx, 540, 420, s=ease_out_back(p) * 1.15, rot=-0.06 + math.sin(t * 2) * 0.03)
        if t > 3.2:
            sparkle(ctx, 330, 330, 30 + math.sin(t * 8) * 8)
            sparkle(ctx, 760, 520, 24 + math.cos(t * 8) * 6)


# ============ s3 : longueurs en papillon, applaudissements, poisson ============
def s3(ctx, t, d):
    pool(ctx, t, WY)
    # dauphin qui saute en arc
    ph = (t / 1.6) % 1
    x = 120 + ph * 840
    y = WY + 140 - math.sin(ph * math.pi) * 420
    dauphin(ctx, x, y, s=0.75, t=t, rot=-math.cos(ph * math.pi) * 0.8)
    splash(ctx, 130, WY + 60, t, 0.8)
    maitre_nageur(ctx, 880, WY - 40, s=0.8, t=t, mood='happy', arms='up', face=-1)
    p = prog(t, d - 2.2, 1.0)
    if 0 < p:
        fx = 820 - ease(p) * 300
        fy = 560 - math.sin(clamp(p) * math.pi) * 200
        poisson_simple(ctx, fx, fy, s=1.0, rot=p * 6)
    label(ctx, 'CLAP CLAP', 840, 300, 50, prog(t, 1.0, 0.4), col='#111111', bg='#ffe066', rot=0.06)


# ============ s4 : réservé aux dauphins ============
def s4(ctx, t, d):
    pool(ctx, t, WY)
    # panneau
    ctx.save(); ctx.translate(540, 300); ctx.rotate(-0.03)
    rrect(ctx, -380, -120, 760, 240, 20); shape(ctx, '#ffffff')
    text(ctx, 'LE MARDI :', 0, -35, 56, '#1f7fbf', font='Inter Display Black')
    text(ctx, 'RÉSERVÉ AUX DAUPHINS', 0, 55, 54, '#d8343f', font='Inter Display Black')
    ctx.restore()
    sophie(ctx, 300, WY - 40, s=0.75, t=t, mood='sad' if t > 2.4 else 'normal', look=(1, 0), arms='point' if t < 1.6 else 'down')
    maitre_nageur(ctx, 760, WY - 40, s=0.75, t=t, whistle=t > 1.6, mood='angry', arms='point' if t > 1.6 else 'down', face=-1)
    ctx.save(); ctx.rectangle(0, WY - 30, W, 900); ctx.clip()
    dauphin(ctx, 540, WY + 160, s=0.7, t=t, rot=0.1)
    ctx.restore()


# ============ s5 : le mercredi, avec les phoques ============
def s5(ctx, t, d):
    pool(ctx, t, WY - 100)
    label(ctx, 'MERCREDI', 540, 330, 64, prog(t, 0.1, 0.4), col='#111111', bg='#ffe066', rot=-0.04)
    sophie_swim(ctx, 300 + ease(prog(t, 0, d)) * 200, WY + 80, s=0.9, t=t)
    for k in range(3):
        px = 200 + k * 300 + math.sin(t * 2 + k) * 30
        py = WY + 200 + (k % 2) * 140
        phoque(ctx, px, py, s=0.7, t=t + k, face=-1 if k == 1 else 1)
    # un phoque triche au virage : il saute par-dessus le bord
    p = prog(t, 2.2, 1.6)
    if 0 < p < 1:
        x = 880 + p * 260
        y = WY + 60 - math.sin(p * math.pi) * 260
        phoque(ctx, x, y, s=0.6, t=t, rot=-0.6 + p * 1.2)
    if t > 2.6:
        stamp(ctx, 'TRICHE !', 760, 620, 80, prog(t, 2.6, 0.35), col='#d8343f', rot=0.12)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
