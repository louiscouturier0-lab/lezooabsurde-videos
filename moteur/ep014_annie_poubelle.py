"""Épisode 14 : Annie voulait juste sortir la poubelle."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep014-annie-poubelle'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def annie(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c9a8', top='#7fb0d8', legs='#e6a0b8', hair='#d9d9e0',
           hairstyle='curly', glasses=True, skirt=True, seed=4, **kw)


def bin_(ctx, x, y, s=1.0, t=0.0, mood='normal', lid=0.0, hop=0.0, look=(0, 0), cry=False, sleep=False, face=1):
    """Poubelle jaune à roulettes avec visage. (x,y) = bas."""
    ctx.save(); ctx.translate(x, y - abs(math.sin(hop * math.pi)) * 40); ctx.scale(s * face, s)
    ctx.move_to(-120, -380); ctx.line_to(120, -380); ctx.line_to(100, -30); ctx.line_to(-100, -30); ctx.close_path()
    shape(ctx, '#f5c542')
    for k in range(3):
        ctx.move_to(-60 + k * 60, -320); ctx.line_to(-55 + k * 55, -80)
        fill(ctx, '#d9a520'); ctx.set_line_width(8); ctx.stroke()
    for wx in (-80, 80):
        ctx.arc(wx, -20, 28, 0, 2 * math.pi); shape(ctx, '#333344')
    # visage
    if sleep:
        fill(ctx, OUT); ctx.set_line_width(6)
        for sx in (-1, 1):
            ctx.arc(sx * 45, -240, 18, 0.1 * math.pi, 0.9 * math.pi); ctx.stroke()
    else:
        eyes(ctx, 0, -240, 45, 20, look=look, blink=blink_at(t, 6), mood=mood)
    if mood == 'sad':
        fill(ctx, OUT); ctx.set_line_width(6)
        for sx in (-1, 1):
            ctx.move_to(sx * 25, -280); ctx.line_to(sx * 65, -268); ctx.stroke()
    mouth(ctx, 0, -175, 50, 0, 'happy' if mood == 'happy' else ('sad' if mood == 'sad' else 'normal'))
    if cry:
        for sx in (-1, 1):
            for k in range(2):
                ph = (t * 1.4 + k * 0.5 + sx * 0.2) % 1
                ctx.arc(sx * 45, -220 + ph * 100, 9, 0, 2 * math.pi); fill(ctx, '#7cc7ff', 1 - ph); ctx.fill()
    # couvercle (charnière à l'arrière gauche)
    ctx.save(); ctx.translate(-130, -385); ctx.rotate(-lid)
    rrect(ctx, 0, -30, 260, 40, 14); shape(ctx, '#2f8a4a')
    rrect(ctx, 200, -45, 50, 20, 8); shape(ctx, '#2f8a4a', lw=4)
    ctx.restore()
    ctx.restore()


def night_street(ctx, t):
    sky(ctx, '#1d2350', '#3e3a78')
    ctx.arc(880, 220, 70, 0, 2 * math.pi); fill(ctx, '#fff3c4'); ctx.fill()
    for i in range(16):
        sparkle(ctx, (i * 211) % W, 120 + (i * 83) % 330, 7 + 3 * math.sin(t * 3 + i), '#fff6c2')
    floor(ctx, FLOOR_Y, '#5a5a6e', '#44445a')
    # trottoir / bordure
    rrect(ctx, -20, FLOOR_Y + 60, W + 40, 30, 8); shape(ctx, '#7a7a8e', lw=4)
    # maison
    rrect(ctx, 60, 520, 560, 670, 10); shape(ctx, '#d9b99b')
    ctx.move_to(20, 540); ctx.line_to(340, 360); ctx.line_to(660, 540); ctx.close_path(); shape(ctx, '#8a3b3b')
    rrect(ctx, 100, 650, 170, 160, 12); shape(ctx, '#ffd86b')
    rrect(ctx, 360, 800, 180, 390, 14); shape(ctx, '#ffcf6b')
    # réverbère
    rrect(ctx, 900, 560, 24, 620, 8); shape(ctx, '#333344')
    ellipse(ctx, 912, 560, 60, 30); shape(ctx, '#333344')
    g = cairo.RadialGradient(912, 600, 10, 912, 700, 360)
    g.add_color_stop_rgba(0, 1, 0.9, 0.5, 0.45); g.add_color_stop_rgba(1, 1, 0.9, 0.5, 0)
    ctx.set_source(g); ctx.arc(912, 800, 400, 0, 2 * math.pi); ctx.fill()


# ============ s0 : sortir la poubelle ============
def s0(ctx, t, d):
    night_street(ctx, t)
    text(ctx, 'MARDI', 830, 380, 70, '#ffe066', font='Inter Display Black')
    p = ease(prog(t, 0.2, 2.6))
    ax = 450 + p * 300
    if t < 3.2:
        bin_(ctx, ax + 150, FLOOR_Y + 60, s=0.65, t=t, hop=0)
        annie(ctx, ax, FLOOR_Y + 40, s=0.8, t=t, walk=t * 1.6 if t < 2.8 else 0, look=(1, 0), arms='point')
    else:
        q = ease(prog(t, 3.4, 2.4))
        bin_(ctx, 900, FLOOR_Y + 60, s=0.65, t=t)
        annie(ctx, 750 - q * 300, FLOOR_Y + 40, s=0.8, t=t, walk=t * 1.6 if q < 1 else 0, face=-1, mood='happy')


# ============ s1 : elle la suit ============
def s1(ctx, t, d):
    night_street(ctx, t)
    q = ease(prog(t, 0.2, 2.8))
    ax = 600 - q * 150
    annie(ctx, ax, FLOOR_Y + 40, s=0.8, t=t, walk=t * 1.6 if q < 1 else 0,
          face=-1 if t < 3.2 else 1, mood='shock' if t > 3.2 else 'happy', look=(1, 0))
    bx = 900 - ease(prog(t, 0.6, 2.8)) * 250
    bin_(ctx, bx, FLOOR_Y + 60, s=0.65, t=t, hop=t * 2.2 if t < 3.4 else 0, look=(-1, 0), mood='happy')
    if t > 3.4:
        bubble(ctx, 560, 400, "?!", size=90, tail=(-0.2, 1), pop=prog(t, 3.4, 0.25))


# ============ s2 : elle revient, triste ============
def s2(ctx, t, d):
    night_street(ctx, t)
    if t < 2.0:
        p = ease(prog(t, 0, 1.8))
        annie(ctx, 500 + p * 250, FLOOR_Y + 40, s=0.8, t=t, walk=t * 1.6, mood='angry', arms='point')
        bin_(ctx, 650 + p * 250, FLOOR_Y + 60, s=0.65, t=t, mood='sad')
    else:
        p = ease(prog(t, 2.0, 1.4))
        annie(ctx, 500, FLOOR_Y + 40, s=0.8, t=t, mood='sad', look=(1, 0))
        lid = 0.25 * abs(math.sin(t * 9)) if t > 3.4 else 0
        bin_(ctx, 900 - p * 220, FLOOR_Y + 60, s=0.65, t=t, mood='sad', hop=t * 2 if p < 1 else 0,
             look=(-1, -0.5), lid=lid)
        if t > 3.4:
            for k in range(2):
                ph = (t * 1.2 + k * 0.5) % 1
                text(ctx, 'clac', 800 + k * 80, 700 - ph * 80, 44, '#ffffff', font='Inter Display Black')


# ============ s3 : canapé + documentaire ============
def s3(ctx, t, d):
    sky(ctx, '#f6e7cf', '#e6cfae')
    floor(ctx, FLOOR_Y, '#a0704f', '#7f563b')
    # tableau
    rrect(ctx, 120, 300, 180, 140, 8); shape(ctx, '#bfe6f5')
    # télé
    rrect(ctx, 600, 520, 420, 300, 20); shape(ctx, '#2b2b33')
    rrect(ctx, 625, 545, 370, 250, 12); shape(ctx, '#6fd0a0', lw=4)
    ctx.save(); ctx.translate(810, 670); ctx.rotate(t * 0.8)
    for k in range(3):
        ctx.save(); ctx.rotate(k * 2 * math.pi / 3)
        ctx.arc(0, 0, 70, -0.3, 1.4); fill(ctx, '#ffffff'); ctx.set_line_width(18); ctx.stroke()
        ctx.move_to(70 * math.cos(1.4) - 18, 70 * math.sin(1.4)); ctx.line_to(70 * math.cos(1.4) + 22, 70 * math.sin(1.4) - 10)
        ctx.line_to(70 * math.cos(1.4) + 4, 70 * math.sin(1.4) + 24); ctx.close_path(); fill(ctx, '#ffffff'); ctx.fill()
        ctx.restore()
    ctx.restore()
    rrect(ctx, 790, 820, 40, 80, 6); shape(ctx, '#2b2b33', lw=4)
    rrect(ctx, 700, 890, 220, 30, 8); shape(ctx, '#2b2b33', lw=4)
    # canapé
    rrect(ctx, 30, 860, 560, 200, 60); shape(ctx, '#c0516b')
    bin_(ctx, 300, 1010, s=0.6, t=t, mood='sad' if t > 2.5 else 'happy', cry=t > 2.5, look=(1, 0))
    rrect(ctx, 20, 960, 580, 140, 50); shape(ctx, '#a8405a')
    rrect(ctx, 0, 880, 90, 220, 40); shape(ctx, '#c0516b')
    rrect(ctx, 530, 880, 90, 220, 40); shape(ctx, '#c0516b')
    # boîte de mouchoirs
    if t > 2.5:
        rrect(ctx, 440, 900, 90, 60, 8); shape(ctx, '#ffffff', lw=4)
        bubble(ctx, 300, 520, "C'est tellement beau…", size=46, tail=(0, 1), pop=prog(t, 2.8, 0.3), maxw=440)
    annie(ctx, 900 + 0, FLOOR_Y + 60, s=0.6, t=t, look=(-1, 0), mood='shock' if t > 2.5 else 'normal')


# ============ s4 : les éboueurs ============
def s4(ctx, t, d):
    sky(ctx, '#8fd3ff', '#ffe7b8')
    cloud(ctx, 180 + t * 10, 250, 0.9)
    floor(ctx, FLOOR_Y, '#b8b0a6', '#8f877d')
    rrect(ctx, 0, 380, 520, 810, 10); shape(ctx, '#d9b99b')
    rrect(ctx, 200, 700, 200, 490, 14); shape(ctx, '#ffcf6b')
    # fenêtre avec la poubelle qui espionne
    rrect(ctx, 40, 480, 140, 140, 10); shape(ctx, '#bfe6f5', lw=5)
    ctx.save(); ctx.rectangle(44, 484, 132, 132); ctx.clip()
    bin_(ctx, 110, 700 - 40 * ease(prog(t, 2.5, 0.6)), s=0.4, t=t, look=(1, 0))
    ctx.restore()
    annie(ctx, 300, FLOOR_Y + 10, s=0.75, t=t, talk=(2.0 < t < d - 0.4), look=(1, 0), mood='normal')
    for i, x in enumerate((700, 900)):
        person(ctx, x, FLOOR_Y + 30, s=0.75, t=t + i, top='#f08a2a', legs='#2f4f8a', hair='#3a2a22',
               hairstyle='short', hat='cap', moustache=(i == 0), look=(-1, 0), seed=7 + i, face=-1,
               talk=(i == 0 and t < 1.8))
        # bandes réfléchissantes
        ctx.save(); ctx.translate(x, FLOOR_Y + 30); ctx.scale(-0.75, 0.75)
        rrect(ctx, -82, -230, 164, 18, 4); fill(ctx, '#e8f0ff'); ctx.fill()
        ctx.restore()
    if t < 1.9:
        bubble(ctx, 780, 330, "Et votre poubelle ?", size=52, tail=(0.1, 1), pop=prog(t, 0.2, 0.3))
    else:
        bubble(ctx, 360, 300, "Elle est partie en vacances.", size=50, tail=(-0.2, 1), pop=prog(t, 2.0, 0.3), maxw=560)


# ============ s5 : au pied du lit / c'est elle qui sort Annie ============
def s5(ctx, t, d):
    split = 2.6
    if t < split:
        sky(ctx, '#2b2a5c', '#46407a')
        floor(ctx, FLOOR_Y, '#5b4a6b', '#46385a')
        # lit
        rrect(ctx, 100, 760, 700, 300, 30); shape(ctx, '#7fb0d8')
        rrect(ctx, 60, 620, 80, 580, 20); shape(ctx, '#8a5a3c')
        rrect(ctx, 760, 760, 70, 440, 20); shape(ctx, '#8a5a3c')
        ellipse(ctx, 230, 740, 100, 50); shape(ctx, '#ffffff')
        ctx.save(); ctx.translate(250, 700); ctx.rotate(-math.pi / 2)
        ctx.restore()
        ctx.arc(250, 690, 60, 0, 2 * math.pi); shape(ctx, '#f2c9a8')
        for a in range(180, 361, 30):
            r = math.radians(a)
            ctx.arc(250 + math.cos(r) * 55, 690 + math.sin(r) * 50, 22, 0, 2 * math.pi); shape(ctx, '#d9d9e0', lw=4)
        fill(ctx, OUT); ctx.set_line_width(5)
        for sx in (-1, 1):
            ctx.arc(250 + sx * 22, 700, 12, 0.1 * math.pi, 0.9 * math.pi); ctx.stroke()
        bin_(ctx, 920, FLOOR_Y + 20, s=0.55, t=t, sleep=True)
        for k in range(3):
            ph = (t * 0.6 + k / 3) % 1
            text(ctx, 'z', 960 + ph * 60, 820 - ph * 200, 40 + ph * 30, '#ffffff', font='Inter Display Black')
    else:
        tt = t - split
        night_street(ctx, t)
        text(ctx, 'MARDI', 830, 380, 70, '#ffe066', font='Inter Display Black')
        x = 250 + ease(prog(tt, 0, 3.0)) * 350
        bin_(ctx, x + 260, FLOOR_Y + 60, s=0.6, t=t, hop=tt * 2 if tt < 3 else 0, mood='happy')
        annie(ctx, x, FLOOR_Y + 40, s=0.75, t=t, walk=tt * 1.6 if tt < 3 else 0, mood='happy', look=(1, 0))
        # laisse
        fill(ctx, '#d8343f'); ctx.set_line_width(7)
        ctx.move_to(x + 260 - 70, FLOOR_Y + 60 - 0.6 * 250)
        ctx.curve_to(x + 140, FLOOR_Y - 120, x + 80, FLOOR_Y - 220, x + 30, FLOOR_Y + 40 - 0.75 * 330)
        ctx.stroke()
        ctx.arc(x + 30, FLOOR_Y + 40 - 0.75 * 330, 22, 0, 2 * math.pi); shape(ctx, '#d8343f', lw=4)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
