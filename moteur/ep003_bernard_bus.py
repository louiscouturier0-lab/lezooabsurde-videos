"""Épisode 3 : Bernard et le bus qui migre."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2a import person, pigeon, stamp
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep003-bernard-bus'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180

def bernard(ctx, x, y, s=1.0, t=0.0, briefcase=True, **kw):
    person(ctx, x, y, s, t, skin='#f2c4a0', body='#7c8796', legs='#4b4f66', hair='#3a2a22', style='short',
           glasses=True, seed=2, **kw)
    if briefcase:
        f = kw.get('face', 1)
        ctx.save(); ctx.translate(x + f * 95 * s, y - 150 * s); ctx.scale(s, s)
        rrect(ctx, -45, 0, 90, 65, 10); shape(ctx, '#7a4b2e')
        rrect(ctx, -18, -16, 36, 20, 8); shape(ctx, '#7a4b2e', lw=5)
        ctx.restore()

def dame(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s, t, skin='#e7b08c', body='#8a4fa0', hair='#d9d9e6', style='curly', dress=True, seed=6, **kw)

def patron(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s, t, skin='#f0c09c', body='#2b3a55', legs='#2b3a55', hair='#777777', style='bald',
           mustache=True, seed=4, **kw)

def bus(ctx, x, y, s=1.0, t=0.0, door=0.0, wings=0.0, driver=None, passengers=True, flap=0.0):
    """Bus vu de côté, (x,y) = bas-centre (sous les roues). Avance vers la gauche."""
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -420, -400, 840, 330, 50); shape(ctx, '#f2b632')
    rrect(ctx, -420, -170, 840, 40, 0); fill(ctx, '#2f7d5a'); ctx.fill()
    # pare-brise et girouette
    rrect(ctx, -410, -380, 110, 170, 30); shape(ctx, '#bfe6f5')
    rrect(ctx, -280, -440, 200, 50, 12); shape(ctx, '#222230')
    text(ctx, '42', -180, -402, 40, '#ffb347', font='Inter Display Black')
    # fenêtres
    for k in range(4):
        wx = -270 + k * 160
        rrect(ctx, wx, -370, 130, 130, 18); shape(ctx, '#bfe6f5')
        if passengers and k > 0:
            ctx.arc(wx + 65, -280, 36, 0, 2 * math.pi); shape(ctx, ('#e7b08c', '#f2c4a0', '#c98b6b')[k % 3], lw=5)
    # porte
    ctx.save(); rrect(ctx, -290, -360, 0.1 + 0, 1, 1); ctx.restore()
    dw = 110 * (1 - door)
    rrect(ctx, -300 + 0, -230, 1, 1, 0)
    if wings > 0:
        for side, a in ((-1, 0.6), (1, 0.6)):
            ctx.save(); ctx.translate(60 * side, -380); ctx.rotate(-math.sin(flap) * 0.6 * side - 0.3)
            ctx.scale(wings, wings)
            ctx.move_to(0, 0); ctx.curve_to(80 * side, -260, 260 * side, -260, 340 * side, -200)
            ctx.curve_to(240 * side, -140, 120 * side, -60, 0, 0); shape(ctx, '#ffffff')
            for k in range(3):
                ctx.move_to(60 * side + k * 70 * side, -60 - k * 40); ctx.line_to(140 * side + k * 70 * side, -170 - k * 10)
                fill(ctx, '#c8ccd8'); ctx.set_line_width(5); ctx.stroke()
            ctx.restore()
    if driver:
        driver(ctx)
    ctx.restore()
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    for wx in (-260, 260):
        ctx.arc(wx, -70, 62, 0, 2 * math.pi); shape(ctx, '#2b2b33')
        ctx.arc(wx, -70, 26, 0, 2 * math.pi); shape(ctx, '#c9cbd6', lw=4)
    ctx.restore()

def street(ctx, t, dusk=False):
    sky(ctx, '#9fd8ff', '#ffe7c0')
    sun(ctx, 860, 320, 80)
    cloud(ctx, 200 + t * 10, 330, 0.9)
    for k, (bx, bw, bh, c) in enumerate(((0, 300, 620, '#e3c8a8'), (300, 260, 760, '#c9b3d9'), (560, 300, 560, '#b9d4c2'), (860, 260, 700, '#f0c8a0'))):
        rrect(ctx, bx, FLOOR_Y - bh, bw, bh, 6); shape(ctx, c)
        for yy in range(FLOOR_Y - bh + 60, FLOOR_Y - 150, 130):
            for xx in range(bx + 40, bx + bw - 60, 90):
                rrect(ctx, xx, yy, 55, 75, 8); shape(ctx, '#ffffff', lw=5)
    floor(ctx, FLOOR_Y, '#8f8f9a', '#6e6e7a')
    for xx in range(0, W, 200):
        rrect(ctx, xx + 40, FLOOR_Y + 120, 110, 16, 6); fill(ctx, '#ffffff', 0.8); ctx.fill()

def bus_stop(ctx, x):
    rrect(ctx, x - 8, FLOOR_Y - 470, 16, 470, 6); shape(ctx, '#55606e', lw=4)
    ctx.arc(x, FLOOR_Y - 500, 70, 0, 2 * math.pi); shape(ctx, '#d8343f')
    text(ctx, 'BUS', x, FLOOR_Y - 510, 36, '#ffffff', font='Inter Display Black')
    text(ctx, '42', x, FLOOR_Y - 470, 34, '#ffe066', font='Inter Display Black')

def clock(ctx, x, y, r, minutes, t=0.0):
    ctx.arc(x, y, r, 0, 2 * math.pi); shape(ctx, '#ffffff')
    fill(ctx, OUT); ctx.set_line_width(8); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    a = minutes / 60 * 2 * math.pi
    ctx.move_to(x, y); ctx.line_to(x + math.sin(a) * r * 0.75, y - math.cos(a) * r * 0.75); ctx.stroke()
    ctx.move_to(x, y); ctx.line_to(x + math.sin(math.radians(225)) * r * 0.5, y - math.cos(math.radians(225)) * r * 0.5); ctx.stroke()

# ================= SCÈNE 0 : la routine =================
def s0(ctx, t, d):
    street(ctx, t)
    bus_stop(ctx, 220)
    bx = -200 + ease(prog(t, 0, 2.5)) * 560
    bernard(ctx, bx, FLOOR_Y + 30, s=0.95, t=t, walk=t * 1.8 if t < 2.5 else 0, mood='normal', face=1 if t < 2.5 else -1)
    p = prog(t, 2.6, 0.4)
    if p > 0:
        ctx.save(); ctx.translate(730, 560); ctx.rotate(0.06); k = ease_out_back(p); ctx.scale(k, k)
        rrect(ctx, -230, -170, 460, 340, 26); shape(ctx, '#fffaf0')
        text(ctx, '3e RANG', 0, -105, 50, OUT, font='Inter Display Black')
        for r in range(4):
            for c in range(2):
                col = '#d8343f' if (r == 2 and c == 0) else '#9fb3c8'
                rrect(ctx, -150 + c * 170, -70 + r * 55, 130, 42, 10); shape(ctx, col, lw=4)
        text(ctx, 'fenêtre', -85, 160, 30, OUT)
        ctx.restore()

# ================= SCÈNE 1 : le bus en avance =================
def s1(ctx, t, d):
    street(ctx, t)
    bus_stop(ctx, 220)
    x = 1500 - ease(prog(t, 0.3, 1.8)) * 760
    bus(ctx, x, FLOOR_Y + 60, s=0.8, t=t)
    bernard(ctx, 260, FLOOR_Y + 40, s=0.85, t=t, mood='shock' if t > 1.8 else 'normal', look=(1, 0))
    dame(ctx, 90, FLOOR_Y + 40, s=0.75, t=t, mood='shock' if t > 2.2 else 'normal', look=(1, 0))
    p = prog(t, 2.2, 0.35)
    if p > 0:
        ctx.save(); ctx.translate(780, 420); k = ease_out_back(p); ctx.scale(k, k)
        clock(ctx, 0, 0, 110, 50, t)
        rrect(ctx, -130, 130, 260, 80, 20); shape(ctx, '#ffe066')
        text(ctx, '-10 MIN', 0, 188, 52, OUT, font='Inter Display Black')
        ctx.restore()

# ================= SCÈNE 2 : le pigeon chauffeur =================
def s2(ctx, t, d):
    street(ctx, t)
    # gros plan sur l'avant du bus
    z = 1.0 + 0.12 * ease(prog(t, 0.2, 1.5))
    ctx.save(); ctx.translate(540, 900); ctx.scale(z, z); ctx.translate(-540, -900)
    ctx.save(); ctx.translate(540, 0)
    rrect(ctx, -320, 300, 900, 900, 60); shape(ctx, '#f2b632')
    rrect(ctx, -280, 360, 420, 360, 30); shape(ctx, '#bfe6f5')
    rrect(ctx, 200, 400, 260, 780, 20); shape(ctx, '#555c6b')
    op = ease(prog(t, 0.5, 0.8))
    rrect(ctx, 200 + op * 230, 400, 130 * (1 - op) + 2, 780, 10); shape(ctx, '#bfe6f5')
    rrect(ctx, 330 + op * 110, 400, 130 * (1 - op) + 2, 780, 10); shape(ctx, '#bfe6f5')
    ctx.restore()
    pigeon(ctx, 400, 760, s=1.0, t=t, cap=True, look=(1, 0.2))
    # volant
    ctx.arc(560, 700, 70, 0, 2 * math.pi); fill(ctx, OUT); ctx.set_line_width(14); ctx.stroke()
    ctx.restore()
    bernard(ctx, 940, FLOOR_Y + 120, s=0.85, t=t, face=-1, mood='shock', look=(-1, -0.4))
    if t > 2.2:
        bubble(ctx, 720, 250, "Montez.", size=64, tail=(-0.6, 1), pop=prog(t, 2.2, 0.3))

# ================= SCÈNE 3 : le bus s'envole =================
def s3(ctx, t, d):
    sky(ctx, '#6fbff5', '#fff0c8')
    sun(ctx, 880, 280, 80)
    for i in range(5):
        cloud(ctx, (i * 300 - t * 120) % 1500 - 200, 300 + (i * 137) % 400, 0.8 + 0.2 * (i % 2))
    # toits qui défilent en bas
    off = (t * 220) % 240
    for k in range(-1, 7):
        rx = k * 240 - off
        rrect(ctx, rx, 1120, 220, 400, 4); shape(ctx, '#e8d2b0')
        ctx.move_to(rx - 15, 1130); ctx.line_to(rx + 110, 1030); ctx.line_to(rx + 235, 1130); ctx.close_path(); shape(ctx, '#b5523b')
        rrect(ctx, rx + 150, 1010, 34, 70, 4); shape(ctx, '#8a4a3a', lw=4)
    lift = ease(prog(t, 0, 2.0))
    y = 1250 - lift * 450 + math.sin(t * 3) * 20
    bus(ctx, 560, y, s=0.85, t=t, wings=ease_out_back(prog(t, 0.2, 0.8)), flap=t * 6)
    # panneau SUD
    p = prog(t, 2.0, 0.35)
    if p > 0:
        ctx.save(); ctx.translate(260, 360); k = ease_out_back(p); ctx.scale(k, k)
        ctx.move_to(-150, -55); ctx.line_to(90, -55); ctx.line_to(150, 0); ctx.line_to(90, 55); ctx.line_to(-150, 55); ctx.close_path()
        shape(ctx, '#2f7d5a')
        text(ctx, 'PLEIN SUD', -20, 18, 46, '#ffffff', font='Inter Display Black')
        ctx.restore()
    # oiseaux en V
    for i in range(5):
        bx = 760 + (i - 2) * 50 - t * 30; by = 420 + abs(i - 2) * 30
        fill(ctx, OUT); ctx.set_line_width(5)
        ctx.move_to(bx - 18, by); ctx.line_to(bx, by + 8 * math.sin(t * 8 + i)); ctx.line_to(bx + 18, by); ctx.stroke()

# ================= SCÈNE 4 : passagers polis =================
def s4(ctx, t, d):
    # intérieur du bus
    sky(ctx, '#f1e6cf', '#e6d6b8')
    for k in range(3):
        wx = 60 + k * 340
        rrect(ctx, wx, 260, 300, 260, 24); shape(ctx, '#7fc8f8')
        ctx.save(); rrect(ctx, wx, 260, 300, 260, 24); ctx.clip()
        cloud(ctx, wx + ((t * 140 + k * 90) % 500) - 100, 380, 0.8)
        ctx.restore()
    floor(ctx, FLOOR_Y, '#5b6170', '#454a57')
    # sièges
    for k in range(3):
        sx = 120 + k * 330
        rrect(ctx, sx, 860, 260, 220, 30); shape(ctx, '#2f5d8a')
    person(ctx, 250, 1120, s=0.7, t=t, body='#c0516b', hair='#3a2a22', style='long', seed=8, mood='normal')
    bernard(ctx, 580, 1120, s=0.7, t=t, briefcase=False, mood='normal', look=(-1, 0))
    # la dame composte
    dame(ctx, 900, FLOOR_Y + 30, s=0.8, t=t, face=-1, mood='happy', look=(1, 0))
    rrect(ctx, 990, 650, 70, 120, 12); shape(ctx, '#d8343f')
    rrect(ctx, 1000, 680, 50, 10, 3); fill(ctx, OUT); ctx.fill()
    tk = ease(prog(t, 1.8, 0.8))
    ctx.save(); ctx.translate(900 + tk * 100, 760 - tk * 70); ctx.rotate(-0.3)
    rrect(ctx, -45, -22, 90, 44, 6); shape(ctx, '#f4f0d8', lw=4)
    text(ctx, 'TICKET', 0, 8, 20, OUT, font='Inter Display Black')
    ctx.restore()
    if t > 2.7:
        stamp(ctx, 820, 520, 'CLAC !', prog(t, 2.7, 0.25), col='#2f7d5a', rot=-0.15, size=60)
    # silence
    p = prog(t, 0.5, 0.3)
    if p > 0 and t < 2.6:
        ctx.save(); ctx.translate(420, 640); k = ease_out_back(p); ctx.scale(k, k)
        text(ctx, '…', 0, 0, 120, OUT, font='Inter Display Black')
        ctx.restore()

# ================= SCÈNE 5 : au bureau =================
def s5(ctx, t, d):
    sky(ctx, '#e6edf5', '#d3dbe6')
    rrect(ctx, 640, 260, 360, 300, 16); shape(ctx, '#7fc8f8')
    # horloge 11h
    clock(ctx, 260, 380, 90, 0)
    floor(ctx, FLOOR_Y, '#9a8a7a', '#7a6a5a')
    # le bus perché sur le toit d'en face, par la fenêtre
    ctx.save(); rrect(ctx, 640, 260, 360, 300, 16); ctx.clip()
    bus(ctx, 830, 520, s=0.22, t=t, wings=1, flap=t * 6)
    ctx.restore()
    patron(ctx, 800, 1200, s=0.9, t=t, face=-1, mood='normal' if t < 4.3 else 'sad', talk=4.6 < t < 6.0, look=(-1, 0))
    rrect(ctx, 560, 900, 470, 300, 14); shape(ctx, '#7a4b2e')
    rrect(ctx, 600, 860, 140, 40, 8); shape(ctx, '#fffaf0', lw=4)
    bernard(ctx, 250, FLOOR_Y + 30, s=0.95, t=t, mood='normal', talk=2.0 < t < 4.2, look=(1, 0), face=1)
    p = prog(t, 0.2, 0.35)
    if p > 0 and t < 2.0:
        stamp(ctx, 260, 640, '+3 H', p, rot=-0.15, size=70)
    if 2.0 < t < 4.4:
        bubble(ctx, 330, 560, "Le bus a migré.", size=58, tail=(-0.2, 1), pop=prog(t, 2.0, 0.3))
    elif t >= 4.4:
        bubble(ctx, 760, 560, "Encore ?", size=64, tail=(0.1, 1), pop=prog(t, 4.4, 0.3))
    end_card(ctx, t, d)

SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
