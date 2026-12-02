"""Épisode 2 : Josiane et la tomate indépendante."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2a import person, tomato, flag, notes, stamp
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep002-josiane-tomate'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180

def josiane(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('hat', 'straw')
    person(ctx, x, y, s, t, skin='#f0c09c', body='#c96fa0', hair='#b8b8c4', style='bun', dress=True,
           apron='#f7e9a8', seed=1, **kw)

def robert(ctx, x, y, s=1.0, t=0.0, **kw):
    kw.setdefault('hat', 'cap')
    person(ctx, x, y, s, t, skin='#e7b08c', body='#6a7f3a', legs='#3a4a5c', hair='#8a8a8a', style='bald',
           mustache=True, seed=3, **kw)

def maire(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s, t, skin='#f2c4a0', body='#26283a', legs='#26283a', hair='#4a3a2a', style='short',
           glasses=True, seed=5, **kw)
    # écharpe tricolore
    ctx.save(); ctx.translate(x, y); ctx.scale(s * kw.get('face', 1), s)
    for k, c in enumerate(('#2f5d8a', '#ffffff', '#d8343f')):
        ctx.move_to(-80 + k * 14, -325); ctx.line_to(-66 + k * 14, -330); ctx.line_to(85 + k * 0, -150 + k * 16)
        ctx.line_to(85, -136 + k * 16); ctx.close_path(); shape(ctx, c, lw=3)
    ctx.restore()

def garden_bg(ctx, t, sky_top='#8fd3ff', sky_bot='#fff0c4'):
    sky(ctx, sky_top, sky_bot)
    sun(ctx, 870, 300, 85)
    cloud(ctx, 220 + t * 12, 320, 0.9); cloud(ctx, 760 - t * 8, 450, 0.6)
    # haie et maison
    rrect(ctx, 640, 520, 440, 420, 8); shape(ctx, '#f3e0c0')
    ctx.move_to(610, 540); ctx.line_to(860, 400); ctx.line_to(1110, 540); ctx.close_path(); shape(ctx, '#b5523b')
    rrect(ctx, 720, 640, 120, 120, 10); shape(ctx, '#bfe6f5')
    for xx in range(-40, W + 80, 110):
        ctx.arc(xx, 900, 80, 0, 2 * math.pi); shape(ctx, '#4f9a4a', lw=5)
    floor(ctx, 920, '#8a5a3c', '#6d4430')
    # sillons
    fill(ctx, '#6d4430'); ctx.set_line_width(6)
    for yy in range(980, 1300, 70):
        ctx.move_to(0, yy); ctx.line_to(W, yy); ctx.stroke()

def plant(ctx, x, y, t, s=1.0, fruits=3, big=0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -5, -250, 10, 250, 4); shape(ctx, '#c9a36b', lw=3)  # tuteur
    fill(ctx, '#3f9a3a'); ctx.set_line_width(10); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.move_to(0, 0); ctx.curve_to(15, -80, -15, -150, 5, -220); ctx.stroke()
    for k in range(4):
        sx = -1 if k % 2 else 1
        ctx.save(); ctx.translate(0, -50 - k * 45); ctx.rotate(sx * 0.9 + math.sin(t * 2 + k) * 0.08)
        ellipse(ctx, 0, -35, 18, 38); shape(ctx, '#4fb04a', lw=4); ctx.restore()
    for k in range(fruits):
        tomato(ctx, (-30 if k % 2 else 30), -70 - k * 55, 22, t)
    ctx.restore()

def watering_can(ctx, x, y, rot=0.0, pour=False, t=0.0):
    ctx.save(); ctx.translate(x, y); ctx.rotate(rot)
    rrect(ctx, -60, -50, 120, 100, 20); shape(ctx, '#5aa0c8')
    ctx.move_to(55, 0); ctx.line_to(150, -70); ctx.line_to(160, -58); ctx.line_to(60, 25); ctx.close_path(); shape(ctx, '#5aa0c8', lw=5)
    ctx.arc(-20, -60, 40, math.pi, 2 * math.pi); fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    if pour:
        for i in range(6):
            ph = (t * 2 + i / 6) % 1
            ctx.arc(160 + ph * 40, -60 + ph * 160, 6, 0, 2 * math.pi); fill(ctx, '#8fd3ff'); ctx.fill()
    ctx.restore()

def washing_machine(ctx, x, y, s=1.0, t=0.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -110, -130, 220, 260, 18); shape(ctx, '#f4f6fa')
    rrect(ctx, -110, -130, 220, 50, 18); shape(ctx, '#dfe3ea')
    ctx.arc(0, 30, 70, 0, 2 * math.pi); shape(ctx, '#9fb3c8')
    ctx.arc(0, 30, 50, 0, 2 * math.pi); shape(ctx, '#bfe6f5', lw=4)
    ctx.arc(60, -105, 10, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=3)
    ctx.restore()

# ================= SCÈNE 0 : arrosage du dimanche =================
def s0(ctx, t, d):
    garden_bg(ctx, t)
    xs = [90 + k * 150 for k in range(6)]
    for k, xx in enumerate(xs):
        plant(ctx, xx + 40, 1060, t + k, s=0.75)
    for k, xx in enumerate(xs):
        plant(ctx, xx + 100, 1220, t + k * 0.7, s=0.85)
    jx = 150 + ease(prog(t, 0.2, 3.5)) * 520
    josiane(ctx, jx, 1180, s=0.85, t=t, walk=t * 1.6 if t < 3.7 else 0, mood='happy', look=(1, 0.3))
    watering_can(ctx, jx + 120, 980, rot=0.35 if t > 1 else 0, pour=t > 1, t=t)
    p = prog(t, 2.6, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(270, 560); ctx.rotate(-0.1); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -180, -75, 360, 150, 28); shape(ctx, '#ffe066')
        text(ctx, '12 PIEDS', 0, 10, 72, OUT, font='Inter Display Black')
        text(ctx, 'au cordeau', 0, 55, 34, OUT)
        ctx.restore()
    if t > 4.3:
        for i in range(6):
            a = t * 2 + i
            sparkle(ctx, jx + math.cos(a) * 160, 650 + math.sin(a) * 60, 14)

# ================= SCÈNE 1 : la tomate énorme =================
def s1(ctx, t, d):
    garden_bg(ctx, t)
    grow = ease_out_back(prog(t, 0.4, 1.8))
    r = 30 + grow * 230
    for k in range(4):
        plant(ctx, 110 + k * 260, 1080, t + k, s=0.6)
    tomato(ctx, 600, 1180 - r * 0.9, r, t)
    josiane(ctx, 180, 1220, s=0.85, t=t, mood='shock' if t > 1.2 else 'normal', look=(1, -0.6))
    watering_can(ctx, 300, 1180, rot=1.3)
    p = prog(t, 2.6, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(860, 470); k = ease_out_back(p); ctx.scale(k, k)
        washing_machine(ctx, 0, 0, s=0.75)
        text(ctx, '=', -170, 20, 110, OUT, font='Inter Display Black')
        ctx.restore()
    bubble(ctx, 330, 420, "Oh !", size=70, tail=(-0.3, 1), pop=prog(t, 1.3, 0.3))

# ================= SCÈNE 2 : Robert, grave =================
def s2(ctx, t, d):
    garden_bg(ctx, t, '#a7d8f0', '#ffe9c4')
    tomato(ctx, 560, 950, 250, t)
    josiane(ctx, 170, 1220, s=0.85, t=t, mood='normal', look=(1, 0), talk=t < 1.6)
    hat_off = t > 2.2
    rx = 1150 - ease(prog(t, 0.2, 1.6)) * 270
    robert(ctx, rx, 1220, s=0.9, t=t, walk=t * 1.6 if t < 1.8 else 0, face=-1, hat=None if hat_off else 'cap',
           mood='sad' if hat_off else 'normal', talk=4.0 < t < 6.0, look=(-1, -0.3))
    if hat_off:
        # casquette tenue contre la poitrine
        ctx.save(); ctx.translate(rx - 10, 1220 - 0.9 * 250)
        ctx.move_to(-60, 0); ctx.curve_to(-60, -70, 60, -70, 60, 0); ctx.close_path(); shape(ctx, '#3e7d4a')
        ctx.restore()
    if t < 1.8:
        bubble(ctx, 300, 430, "Robert ! Viens voir !", size=54, tail=(-0.3, 1), pop=prog(t, 0.2, 0.3))
    elif t > 3.8:
        bubble(ctx, 680, 430, "Faut prévenir la mairie.", size=54, tail=(0.4, 1), pop=prog(t, 3.8, 0.3))
    a = 0.4 * ease(prog(t, 2.2, 1.5))
    g = cairo.RadialGradient(W / 2, H / 2, 300, W / 2, H / 2, 1200)
    g.add_color_stop_rgba(0, 0, 0, 0, 0); g.add_color_stop_rgba(1, 0, 0, 0, a)
    ctx.set_source(g); ctx.paint()

# ================= SCÈNE 3 : le maire déclare l'indépendance =================
def s3(ctx, t, d):
    garden_bg(ctx, t)
    tomato(ctx, 600, 950, 250, t)
    maire(ctx, 210, 1230, s=0.9, t=t, mood='normal', look=(1, -0.3), talk=2.5 < t < 4.8)
    # mètre ruban
    p = ease(prog(t, 0.3, 1.4))
    if p > 0:
        x0, x1 = 300, 300 + p * 560
        rrect(ctx, x0, 680, x1 - x0, 34, 6); shape(ctx, '#f5d442', lw=4)
        fill(ctx, OUT); ctx.set_line_width(3)
        for xx in range(int(x0) + 20, int(x1), 40):
            ctx.move_to(xx, 680); ctx.line_to(xx, 700); ctx.stroke()
    if 1.5 < t < 3.0:
        bubble(ctx, 600, 470, "Hmm. 2 m 40.", size=56, tail=(-0.4, 1), pop=prog(t, 1.5, 0.3))
    stamp(ctx, W / 2, 470, 'COMMUNE INDÉPENDANTE', prog(t, 3.2, 0.35), col='#2f5d8a', rot=-0.08, size=56)
    if t > 3.3:
        for i in range(12):
            a = t * 1.4 + i * 0.52
            sparkle(ctx, 600 + math.cos(a) * 330, 950 + math.sin(a) * 300, 16 + 6 * math.sin(t * 5 + i))
    josiane(ctx, 960, 1240, s=0.7, t=t, face=-1, mood='shock' if t > 3.3 else 'normal', look=(-1, -0.5))

# ================= SCÈNE 4 : drapeau, hymne, taxe =================
def s4(ctx, t, d):
    sky(ctx, '#7fc8f8', '#fff2cf')
    rays(ctx, 560, 900, t, col='#fff3b0', a=0.3)
    floor(ctx, 1080, '#8a5a3c', '#6d4430')
    flag(ctx, 790, 1080, t)
    tomato(ctx, 520, 840, 240, t, face=True, crown=True, talk=t < 2.6, mood='proud', look=(0.3, 0))
    notes(ctx, 300, 600, t)
    notes(ctx, 720, 560, t + 0.4)
    p = prog(t, 2.8, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(800, 470); ctx.rotate(0.06); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -200, -130, 400, 260, 16); shape(ctx, '#fffaf0')
        text(ctx, 'TAXE', 0, -60, 54, OUT, font='Inter Display Black')
        text(ctx, 'FONCIÈRE', 0, -5, 54, OUT, font='Inter Display Black')
        text(ctx, '1 240 €', 0, 70, 48, '#555555')
        ctx.restore()
    stamp(ctx, 800, 600, 'REFUSÉ', prog(t, 3.6, 0.3), rot=0.25, size=70)
    bubble(ctx, 300, 360, "Vive la Tomatie !", size=56, tail=(0.4, 1), pop=prog(t, 0.3, 0.3)) if t < 2.7 else None

# ================= SCÈNE 5 : la salade du soir =================
def s5(ctx, t, d):
    sky(ctx, '#2b2a5c', '#f08a5d')
    # cuisine
    rrect(ctx, 0, 150, W, 1100, 0); fill(ctx, '#f3dfc2'); ctx.fill()
    # fenêtre avec la tomate et son drapeau
    rrect(ctx, 600, 280, 400, 330, 16); shape(ctx, '#e8d2b0')
    ctx.save(); rrect(ctx, 620, 300, 360, 290, 10); ctx.clip()
    sky(ctx, '#2b2a5c', '#f08a5d')
    tomato(ctx, 800, 560, 110, t)
    flag(ctx, 900, 590, t, h=230)
    ctx.restore()
    fill(ctx, '#e8d2b0'); ctx.rectangle(795, 300, 10, 290); ctx.fill()
    floor(ctx, FLOOR_Y, '#b98a5c', '#8a5a3c')
    josiane(ctx, 230, 1210, s=0.9, t=t, hat=None, mood='normal', look=(1, 0), talk=2.8 < t < 7.0)
    robert(ctx, 860, 1210, s=0.9, t=t, face=-1, hat=None, mood='normal' if t < 5 else 'shock', look=(-1, 0), talk=t < 2.6)
    # table + saladier
    rrect(ctx, 300, 960, 480, 40, 12); shape(ctx, '#a0663c')
    rrect(ctx, 340, 1000, 30, 200, 8); shape(ctx, '#8a5a3c'); rrect(ctx, 710, 1000, 30, 200, 8); shape(ctx, '#8a5a3c')
    ctx.move_to(420, 900); ctx.curve_to(430, 990, 650, 990, 660, 900); ctx.close_path(); shape(ctx, '#ffffff')
    for k in range(6):
        ctx.arc(450 + k * 38, 895 + (k % 2) * 6, 22, 0, 2 * math.pi); shape(ctx, '#9fd36a', lw=4)
        ctx.arc(450 + k * 38, 895 + (k % 2) * 6, 10, 0, 2 * math.pi); fill(ctx, '#e8f5c8'); ctx.fill()
    if t < 2.7:
        bubble(ctx, 700, 420 + 200, "Y a quoi dans la salade ?", size=52, tail=(0.4, 1), pop=prog(t, 0.2, 0.3), maxw=560)
    elif t < 5.0:
        bubble(ctx, 330, 600, "Du concombre.", size=56, tail=(-0.3, 1), pop=prog(t, 2.8, 0.3))
    else:
        bubble(ctx, 400, 600, "On n'attaque pas un pays voisin.", size=50, tail=(-0.3, 1), pop=prog(t, 5.0, 0.3), maxw=600)
    end_card(ctx, t, d)

SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
