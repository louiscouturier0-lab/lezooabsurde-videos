"""Épisode 22 : Jacques voulait juste un pull de Noël."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3b import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep022-jacques-pull'
LINES, VDUR, HOOK = episode(EP_ID)


def jacques(ctx, x, y, s=1.0, t=0.0, pull=True, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#d8343f' if pull else '#3d6fb6', legs='#3b3f52',
           hair='#8a8a8a', hairstyle='short', moustache='#8a8a8a', seed=4, **kw)
    if pull:
        f = kw.get('face', 1)
        ctx.save(); ctx.translate(x, y); ctx.scale(s * f, s)
        fill(ctx, '#ffffff'); ctx.set_line_width(6)
        for k in range(4):
            xx = -70 + k * 35
            ctx.move_to(xx, -150); ctx.line_to(xx + 17, -170); ctx.line_to(xx + 35, -150)
        ctx.stroke()
        # petit renne sur le ventre
        ctx.arc(0, -240, 26, 0, 2 * math.pi); shape(ctx, '#a0663a', lw=4)
        ctx.arc(0, -225, 8, 0, 2 * math.pi); fill(ctx, '#ff3b3b'); ctx.fill()
        fill(ctx, '#a0663a'); ctx.set_line_width(6)
        for sx in (-1, 1):
            ctx.move_to(sx * 12, -262); ctx.line_to(sx * 26, -295); ctx.stroke()
        ctx.restore()


def mamie(ctx, x, y, s=1.0, t=0.0, **kw):
    person(ctx, x, y, s=s, t=t, skin='#f2c4a0', top='#4f9a6b', legs='#4b4f66', hair='#e0e0e0',
           hairstyle='bun', glasses=True, skirt=True, seed=6, **kw)


def armchair(ctx, x, y, s=1.0):
    ctx.save(); ctx.translate(x, y); ctx.scale(s, s)
    rrect(ctx, -150, -380, 300, 280, 60); shape(ctx, '#7a4b8a')
    rrect(ctx, -190, -180, 380, 150, 40); shape(ctx, '#7a4b8a')
    for sx in (-1, 1):
        rrect(ctx, sx * 175 - 45, -260, 90, 230, 40); shape(ctx, '#6a3b7a')
    ctx.restore()


def knitting_scene(ctx, t, fast=0.0, grow=0.0):
    room(ctx, wall='#f6e3d0')
    # sapin décoratif
    ctx.move_to(940, 1170); ctx.line_to(820, 1170); ctx.line_to(880, 760); ctx.close_path(); shape(ctx, '#2f8a4f')
    for k, (bx, by) in enumerate(((860, 1050), (905, 950), (870, 880), (900, 1120))):
        ctx.arc(bx, by, 14, 0, 2 * math.pi); shape(ctx, ('#d8343f', '#f2c230')[k % 2], lw=4)
    sofa(ctx, 560, FLOOR_Y + 10, s=0.75, col='#c98b55')
    armchair(ctx, 220, FLOOR_Y + 10, s=0.9)
    mamie(ctx, 220, FLOOR_Y - 60, s=0.75, t=t, mood='happy', arms='hold', look=(1, 0.5))
    aiguilles(ctx, 290, 900 + 40, s=0.8, t=t, fast=fast)
    # tricot qui pend des aiguilles
    h = 80 + grow * 520
    w = 150 + grow * 700
    ctx.save()
    ctx.rectangle(260, 950, w, h)
    ctx.clip()
    knit_rect(ctx, 260, 950, w, h, t)
    ctx.restore()
    ctx.rectangle(260, 950, w, h); fill(ctx, OUT); ctx.set_line_width(6); ctx.stroke()


# ============ s0 : le pull de Noël ============
def s0(ctx, t, d):
    knitting_scene(ctx, t, fast=0.0, grow=0.0)
    jacques(ctx, 780, FLOOR_Y + 30, s=0.9, t=t, mood='happy', face=-1, look=(-1, 0))
    label(ctx, 'PULL DE NOËL', 540, 380, 60, prog(t, 1.5, 0.4), col='#ffffff', bg='#d8343f')


# ============ s1 : elle tricote plus vite ============
def s1(ctx, t, d):
    fast = ease(prog(t, 0.3, 1.5))
    shake = math.sin(t * 60) * 4 * fast
    ctx.save(); ctx.translate(shake, 0)
    knitting_scene(ctx, t, fast=fast, grow=ease(prog(t, 0.8, d - 1.2)))
    ctx.restore()
    jacques(ctx, 900, FLOOR_Y + 30, s=0.85, t=t, mood='shock' if t > 2 else 'normal', face=-1, look=(-1, 0))
    label(ctx, 'VITESSE MAX', 540, 380, 60, prog(t, 1.0, 0.4), col='#111111', bg='#ffe066', rot=0.05)


# ============ s2 : il sort et recouvre le village ============
def s2(ctx, t, d):
    sky(ctx, '#bfe3ff', '#f2f8ff')
    for k in range(30):
        x = (k * 173) % W; y = (k * 311 + t * 60) % 1300
        ctx.arc(x, y, 6, 0, 2 * math.pi); fill(ctx, '#ffffff', 0.9); ctx.fill()
    floor(ctx, FLOOR_Y, '#eef4f8', '#cfdbe3')
    maison(ctx, 180, FLOOR_Y, s=1.0, col='#f3e0c0', roof='#b5523b')
    eglise(ctx, 820, FLOOR_Y, s=0.9)
    maison(ctx, 520, FLOOR_Y + 10, s=0.7, col='#e5e0d0', roof='#5e6b80')
    # bande tricotée qui sort de la fenêtre de la maison et serpente
    p = ease(prog(t, 0.2, d - 0.6))
    pts = []
    for i in range(60):
        u = i / 59
        if u > p:
            break
        x = 90 + u * 950
        y = 1000 - math.sin(u * math.pi * 1.4) * 520 + math.sin(u * 20 + t * 2) * 15
        pts.append((x, y))
    if len(pts) > 1:
        for lw, col in ((96, OUT), (82, '#d8343f'), (40, '#ffffff'), (20, '#2f8a4f')):
            ctx.move_to(*pts[0])
            for q in pts[1:]:
                ctx.line_to(*q)
            fill(ctx, col); ctx.set_line_width(lw); ctx.set_line_cap(cairo.LINE_CAP_ROUND)
            ctx.set_line_join(cairo.LINE_JOIN_ROUND); ctx.stroke()
    # étiquettes
    for k, (txt, x, y, t0) in enumerate((('LE JARDIN', 220, 520, 0.6), ('LA RUE', 540, 380, 2.0), ("L'ÉGLISE", 840, 220, 3.4))):
        label(ctx, txt, x, y, 44, prog(t, t0, 0.35), rot=(-0.05, 0.04, -0.03)[k])


# ============ s3 : tout le village sous le pull ============
def s3(ctx, t, d):
    sky(ctx, '#8fd3ff', '#fff1c9')
    sun(ctx, 860, 200, 80)
    knit_blanket(ctx, 760, t)
    # bosses (maisons, église) sous la couverture
    for bx, bw, bh in ((180, 170, 140), (520, 120, 110), (840, 90, 330)):
        ctx.save()
        ctx.move_to(bx - bw - 40, 790); ctx.curve_to(bx - bw, 790 - bh, bx + bw, 790 - bh, bx + bw + 40, 790)
        ctx.close_path(); ctx.clip_preserve(); ctx.new_path()
        knit_rect(ctx, bx - bw - 40, 790 - bh - 10, 2 * bw + 80, bh + 20, t)
        ctx.restore()
        ctx.move_to(bx - bw - 40, 790); ctx.curve_to(bx - bw, 790 - bh, bx + bw, 790 - bh, bx + bw + 40, 790)
        fill(ctx, OUT); ctx.set_line_width(8); ctx.stroke()
    # habitants qui sortent la tête et enlèvent leurs manteaux
    for k, (x, col) in enumerate(((300, '#3d6fb6'), (660, '#8a5bb5'))):
        up = ease(prog(t, 0.6 + k * 0.6, 0.6))
        ctx.save()
        ctx.rectangle(0, -400, W, 1180); ctx.clip()
        person(ctx, x, 1260 - up * 280, s=0.8, t=t, top=col, hair=('#5b3a26', '#c46a2b')[k],
               hairstyle=('short', 'long')[k], mood='happy', arms='up', seed=k)
        ctx.restore()
        # manteau lancé
        p = prog(t, 2.4 + k * 0.4, 1.4)
        if 0 < p < 1:
            mx = x + (1 if k else -1) * p * 260
            my = 560 - math.sin(p * math.pi) * 260
            ctx.save(); ctx.translate(mx, my); ctx.rotate(p * 7)
            rrect(ctx, -60, -80, 120, 160, 20); shape(ctx, col)
            ctx.restore()
    label(ctx, '+ 24 °C', 540, 380, 70, prog(t, 1.0, 0.4), col='#ffffff', bg='#d8343f', rot=-0.05)


# ============ s4 : le renne se met à bouger ============
def s4(ctx, t, d):
    sky(ctx, '#8fd3ff', '#fff1c9')
    knit_blanket(ctx, 860, t, amp=10)
    alive = ease(prog(t, 0.5, 1.0))
    jump = abs(math.sin(t * 4)) * 40 * alive
    renne(ctx, 420, 880 - jump, s=1.05, t=t, talk=t > 2.2, mood='happy', walk=t * 1.5 * alive)
    if alive < 1:
        # avant de bouger : motif plat sur le pull
        pass
    if t > 2.0:
        bubble(ctx, 700, 260, 'Je rentre en Laponie !', size=56, tail=(-0.6, 1), pop=prog(t, 2.0, 0.3), maxw=600)
    # panneau Laponie
    ctx.save(); ctx.translate(900, 880)
    rrect(ctx, -12, -260, 24, 260, 6); shape(ctx, '#7a4b2e')
    ctx.move_to(-110, -250); ctx.line_to(120, -250); ctx.line_to(160, -205); ctx.line_to(120, -160); ctx.line_to(-110, -160)
    ctx.close_path(); shape(ctx, '#ffffff')
    text(ctx, 'LAPONIE', 10, -190, 44, '#2f5d8a', font='Inter Display Black')
    ctx.restore()


# ============ s5 : en Laponie, le bonnet à manches ============
def s5(ctx, t, d):
    sky(ctx, '#1f2a55', '#5a6fa8')
    # aurore boréale
    for k in range(3):
        ctx.move_to(0, 300 + k * 60)
        for x in range(0, W + 40, 40):
            ctx.line_to(x, 300 + k * 60 + math.sin(x / 140 + t + k) * 50)
        fill(ctx, ('#5cf2b0', '#7cd0ff', '#b58cff')[k], 0.25); ctx.set_line_width(40); ctx.stroke()
    for k in range(25):
        ctx.arc((k * 197) % W, (k * 89) % 300 + 40, 3, 0, 2 * math.pi); fill(ctx, '#ffffff'); ctx.fill()
    floor(ctx, FLOOR_Y - 60, '#f2f6fa', '#d4dde6')
    renne(ctx, 780, FLOOR_Y - 20, s=0.85, t=t, mood='happy', face=-1)
    jacques(ctx, 330, FLOOR_Y, s=0.95, t=t, mood='happy', look=(1, 0), arms='wave')
    bonnet_oreilles(ctx, 330, FLOOR_Y, s=0.95, t=t)
    label(ctx, 'ENFIN À SA TAILLE', 540, 520, 56, prog(t, 2.0, 0.4), col='#111111', bg='#ffe066', rot=0.04)
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
