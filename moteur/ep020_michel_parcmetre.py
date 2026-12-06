"""Épisode 20 : Michel voulait juste se garer."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person, pigeon
from persos_lot3b import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep020-michel-parcmetre'
LINES, VDUR, HOOK = episode(EP_ID)


def michel(ctx, x, y, s=1.0, t=0.0, scarf=True, watch=True, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f0c39e', top='#7a5a3a', legs='#3b3f52', hair='#4a4a4a',
           hairstyle='bald', glasses=True, moustache='#4a4a4a', seed=3, **kw)
    f = kw.get('face', 1)
    if scarf:
        ctx.save(); ctx.translate(x, y); ctx.scale(s * f, s)
        rrect(ctx, -75, -345, 150, 40, 18); shape(ctx, '#d8343f')
        rrect(ctx, 20, -330, 36, 130, 14); shape(ctx, '#d8343f')
        ctx.restore()


# ============ s0 : il se gare bien droit ============
def s0(ctx, t, d):
    street(ctx, t)
    parking_lines(ctx, 120, 760)
    cx = 1400 - ease(prog(t, 0, 2.2)) * 960
    car(ctx, cx, 1290, s=1.0, col='#3d6fb6')
    parcmetre(ctx, 900, 1120, s=0.75, t=t, screen='P  2€/h')
    if t > 2.4:
        michel(ctx, 640 + ease(prog(t, 2.4, 2.0)) * 120, 1150, s=0.75, t=t,
               walk=t * 1.6 if t < 4.4 else 0, mood='happy', look=(1, 0))
    p = prog(t, 2.0, 0.4)
    if p > 0:
        label(ctx, 'PILE ENTRE LES LIGNES', 540, 470, 48, p, rot=0.04)
    for k in range(2):
        if t > 2.2:
            sparkle(ctx, 300 + k * 330, 1020 - k * 40, 26 + math.sin(t * 6 + k) * 8)


# ============ s1 : insuffisant ============
def s1(ctx, t, d):
    street(ctx, t)
    half = d / 2
    scr = 'INSUFFISANT' if (1.2 < t < half or t > half + 1.2) else ''
    parcmetre(ctx, 650, 1180, s=1.25, t=t, screen=scr, screen_col='#ff6b6b',
              mood='normal' if t < 1.2 else 'proud')
    michel(ctx, 260, 1180, s=0.95, t=t, arms='point' if (t % half) < 1.2 else 'down',
           mood='normal' if t < half else 'angry', look=(1, -0.5))
    for k, t0 in enumerate((0.3, half - 0.4 + 0.7)):
        p = prog(t, t0, 0.9)
        if 0 < p < 1:
            coin(ctx, 430 + p * 330, 640 - math.sin(p * math.pi) * 120, 28)
    if t > half + 1.4:
        bubble(ctx, 300, 430, '…', size=90, tail=(0, 1), pop=prog(t, half + 1.4, 0.3))


# ============ s2 : il demande la montre, l'écharpe, la recette ============
def s2(ctx, t, d):
    street(ctx, t)
    step = int(clamp(t / (d / 3), 0, 0.999) * 3)
    screens = ['+ MONTRE ?', '+ ÉCHARPE ?', '+ RECETTE ?']
    parcmetre(ctx, 680, 1180, s=1.25, t=t, screen=screens[step], screen_col='#ffe066',
              mood='proud', talk=True, arm='hand')
    michel(ctx, 250, 1180, s=0.95, t=t, scarf=step < 1 or t < d / 3 * 2 - 0.3, mood='shock', look=(1, -0.5))
    # objets qui défilent
    items = [('MONTRE', '⌚'), ('ÉCHARPE', ''), ('RECETTE SECRÈTE DE MAMIE', '')]
    p = ease_out_back(prog(t, step * d / 3 + 0.2, 0.4))
    if step == 2:
        ctx.save(); ctx.translate(320, 470); ctx.rotate(-0.08); ctx.scale(p, p)
        rrect(ctx, -230, -150, 460, 300, 12); shape(ctx, '#fff6dc')
        text(ctx, 'RECETTE SECRÈTE', 0, -80, 42, '#d8343f', font='Inter Display Black')
        text(ctx, 'de Mamie', 0, -25, 40, '#7a4b2e')
        for k in range(3):
            ctx.rectangle(-180, 20 + k * 36, 360 - k * 60, 10); fill(ctx, '#7a4b2e', 0.5); ctx.fill()
        text(ctx, 'TOP SECRET', 0, 140, 34, '#d8343f', font='Inter Display Black')
        ctx.restore()
    elif step == 0:
        ctx.save(); ctx.translate(320, 470); ctx.scale(p, p)
        rrect(ctx, -30, -150, 60, 300, 20); shape(ctx, '#7a4b2e')
        ctx.arc(0, 0, 95, 0, 2 * math.pi); shape(ctx, '#f2c230')
        ctx.arc(0, 0, 75, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=5)
        fill(ctx, OUT); ctx.set_line_width(8); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        ctx.move_to(0, 0); ctx.line_to(0, -55); ctx.move_to(0, 0); ctx.line_to(40, 10); ctx.stroke()
        ctx.restore()
    else:
        ctx.save(); ctx.translate(320, 470); ctx.rotate(math.sin(t * 3) * 0.1); ctx.scale(p, p)
        rrect(ctx, -200, -40, 400, 80, 30); shape(ctx, '#d8343f')
        for k in range(5):
            ctx.rectangle(-150 + k * 70, -40, 20, 80); fill(ctx, '#ffffff', 0.5); ctx.fill()
        ctx.restore()


# ============ s3 : vente aux enchères ============
def s3(ctx, t, d):
    street(ctx, t)
    hit = (t * 1.6) % 1
    car(ctx, 330, 1300, s=0.85, col='#3d6fb6', tag='À VENDRE')
    parcmetre(ctx, 850, 1180, s=1.0, t=t, screen='ENCHÈRES', screen_col='#ffe066', mood='proud',
              talk=True, arm='hammer', hammer=math.sin(hit * math.pi) if t > 1.0 else 0)
    label(ctx, 'VENTE AUX ENCHÈRES', 540, 380, 56, prog(t, 0.3, 0.4), col='#ffffff', bg='#d8343f')
    # foule de pigeons et passants
    michel_placeholder = None
    for i, px in enumerate((90, 230, 480, 700)):
        pigeon(ctx, px, 1270 + (i % 2) * 20, s=0.9, t=t + i, face=1 if px < 540 else -1)
    michel(ctx, 600, 1170, s=0.6, t=t, mood='shock', look=(-1, 0), face=-1, arms='up')


# ============ s4 : le pigeon gagne ============
def s4(ctx, t, d):
    street(ctx, t)
    car(ctx, 300, 1300, s=0.8, col='#3d6fb6', tag='À VENDRE')
    pigeon(ctx, 620, 1220, s=2.0, t=t, face=-1)
    # offre
    p = ease_out_back(prog(t, 0.6, 0.4))
    if p > 0:
        ctx.save(); ctx.translate(420, 560); ctx.scale(p, p)
        rrect(ctx, -260, -170, 520, 340, 30); shape(ctx, '#ffffff')
        text(ctx, 'MON OFFRE :', 0, -100, 46, OUT, font='Inter Display Black')
        for k in range(3):
            ellipse(ctx, -150 + k * 70, -10, 22, 16); shape(ctx, '#e0b070', lw=4)
        ctx.arc(130, -10, 40, 0, 2 * math.pi); shape(ctx, '#7a4b2e', lw=5)
        for dx in (-12, 12):
            for dy in (-12, 12):
                ctx.arc(130 + dx, -10 + dy, 6, 0, 2 * math.pi); fill(ctx, OUT); ctx.fill()
        text(ctx, '3 miettes + 1 bouton', 0, 110, 40, '#2f5d8a', font='Inter Display Black')
        ctx.restore()
    parcmetre(ctx, 950, 1180, s=0.75, t=t, screen='', mood='proud', arm='hammer',
              hammer=1.0 if t > d * 0.62 else 0.0)
    stamp(ctx, 'ADJUGÉ !', 540, 1020, 100, prog(t, d * 0.62, 0.35))


# ============ s5 : il rentre à pied, amende ============
def s5(ctx, t, d):
    split = d * 0.42
    if t < split:
        street(ctx, t)
        michel(ctx, 1100 - ease(prog(t, 0, split)) * 800, 1180, s=0.85, t=t, walk=t * 1.8, face=-1,
               mood='sad', look=(-1, 0), scarf=False)
        # le pigeon part avec la voiture
        x = -200 + ease(prog(t, 0, split)) * 900
        car(ctx, x, 1360, s=0.7, col='#3d6fb6')
        pigeon(ctx, x - 20, 1160, s=0.7, t=t)
    else:
        tt = t - split
        room(ctx)
        michel(ctx, 260, 1180, s=1.0, t=t, mood='shock' if tt > 1.2 else 'normal', look=(1, -0.3),
               arms='hold', scarf=False)
        p = ease_out_back(prog(tt, 0.3, 0.45))
        ctx.save(); ctx.translate(680, 640); ctx.rotate(0.05); ctx.scale(p, p)
        rrect(ctx, -280, -330, 560, 660, 14); shape(ctx, '#ffffff')
        rrect(ctx, -280, -330, 560, 110, 14); fill(ctx, '#d8343f'); ctx.fill()
        text(ctx, 'AMENDE', 0, -250, 72, '#ffffff', font='Inter Display Black')
        text(ctx, 'Motif :', 0, -140, 44, OUT)
        text(ctx, 'stationnement', 0, -60, 54, '#2f5d8a', font='Inter Display Black')
        text(ctx, 'TROP BIEN', 0, 20, 64, '#d8343f', font='Inter Display Black')
        text(ctx, 'FAIT', 0, 95, 64, '#d8343f', font='Inter Display Black')
        text(ctx, '135 €', 0, 240, 80, OUT, font='Inter Display Black')
        ctx.restore()
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
