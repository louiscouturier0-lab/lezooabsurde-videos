"""Épisode 24 : Lucien voulait juste dormir cinq minutes."""
import math, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from persos_lot2b import person
from persos_lot3c import *
from episode_common import episode, build_scenes, end_card

EP_ID = 'ep024-lucien-reveil'
LINES, VDUR, HOOK = episode(EP_ID)
FLOOR_Y = 1180


def bedroom(ctx, t, night=0.0):
    zoom(ctx, 1.18, 540, 1050)
    room(ctx, '#dfe9f7', '#d0dcef', '#b98a5e', FLOOR_Y)
    window(ctx, 380, 330, 300, 300, '#ffd9a0', '#fff3d6')
    # poster
    rrect(ctx, 80, 380, 180, 240, 8); shape(ctx, '#ffe066')
    text(ctx, 'DODO', 170, 520, 52, '#3d6fb6', font='Inter Display Black')
    dark(ctx, night)


def mother(ctx, x, y, s, t, mood='angry', talk=False, walk=0.0, face=1):
    person(ctx, x, y, s=s, t=t, skin='#efc09a', top='#e07aa0', legs='#e07aa0', hair='#bcbcbc',
           hairstyle='curly', mood=mood, talk=talk, walk=walk, arms='hold', skirt=True, glasses=True,
           seed=3, face=face)
    # chaussons
    ctx.save(); ctx.translate(x, y); ctx.scale(s * face, s)
    for sx in (-1, 1):
        ellipse(ctx, sx * 28 + 12, -8, 42, 20); shape(ctx, '#ff9ec4')
        ctx.arc(sx * 28 + 30, -22, 12, 0, 2 * math.pi); shape(ctx, '#ffffff', lw=3)
    ctx.restore()


# ============ s0 : sept heures, snooze ============
def s0(ctx, t, d):
    bedroom(ctx, t)
    nightstand(ctx, 870, FLOOR_Y)
    press = prog(t, 2.6, 0.5)
    arm = ease(press) if t < 3.4 else 1 - ease(prog(t, 3.4, 0.4))
    bed_with_sleeper(ctx, 120, FLOOR_Y, t, mood='normal', arm_out=arm)
    ring = t < 3.0
    alarm(ctx, 870, FLOOR_Y - 200, s=0.65, t=t, ring=ring, label='07:00')
    pop(ctx, '+ 5 MIN', 760, 520, 64, prog(t, 3.2, 0.3), rot=0.06)


# ============ s1 : il resonne, sourcils froncés ============
def s1(ctx, t, d):
    bedroom(ctx, t)
    nightstand(ctx, 870, FLOOR_Y)
    arm = ease(prog(t, 1.4, 0.4)) if t < 2.2 else 1 - ease(prog(t, 2.2, 0.4))
    bed_with_sleeper(ctx, 120, FLOOR_Y, t, mood='normal', arm_out=arm)
    angry = t > 2.8
    ring = t < 1.8
    s = 0.65 + 0.35 * ease(prog(t, 2.8, 0.5))
    alarm(ctx, 870 - 120 * ease(prog(t, 2.8, 0.5)), FLOOR_Y - 200, s=s, t=t, ring=ring, label='07:05',
          mood='angry' if angry else 'normal')
    pop(ctx, '+ 5 MIN', 760, 520, 64, prog(t, 2.0, 0.3), rot=0.06) if t < 2.8 else None


# ============ s2 : il appelle sa mère ============
def s2(ctx, t, d):
    split = 2.6
    if t < split:
        sky(ctx, '#ffd9a0', '#ffb08a')
        rays(ctx, 540, 700, t, '#fff3b0', 0.3)
        alarm(ctx, 540, 1150, s=1.6, t=t, ring=False, label='07:10', mood='angry', phone=True)
        bubble(ctx, 540, 360, "Allô, maman ?", size=70, tail=(0, 1), pop=prog(t, 0.4, 0.3))
    else:
        tt = t - split
        bedroom(ctx, t)
        nightstand(ctx, 870, FLOOR_Y)
        bed_with_sleeper(ctx, 120, FLOOR_Y, t, mood='shock')
        alarm(ctx, 870, FLOOR_Y - 200, s=0.65, t=t, mood='angry', label='07:10')
        door_x = 0
        x = -150 + ease(prog(tt, 0, 1.0)) * 380
        mother(ctx, x, FLOOR_Y + 30, 0.95, t, mood='angry', talk=tt > 1.2, walk=tt * 2 if tt < 1 else 0)
        if tt > 1.2:
            bubble(ctx, 400, 420, "LUCIEN !!!", size=80, tail=(-0.6, 1), pop=prog(tt, 1.2, 0.3))


# ============ s3 : la fanfare (le tuba coince) ============
def s3(ctx, t, d):
    bedroom(ctx, t)
    door(ctx, 40, FLOOR_Y, 260, 520, open_=1.0)
    nightstand(ctx, 870, FLOOR_Y)
    alarm(ctx, 870, FLOOR_Y - 200, s=0.65, t=t, ring=True, mood='angry', label='07:15')
    # musiciens qui entrent
    for i, (inst, col) in enumerate((('trumpet', '#d8343f'), ('drum', '#3d6fb6'), ('trumpet', '#4fa34a'))):
        start = i * 0.9
        x = 170 + ease(prog(t, start, 1.4)) * (300 + i * 170)
        if t > start:
            musician(ctx, x, FLOOR_Y + 30, 0.62, t, inst=inst, col=col, seed=i, walk=t * 2 if t < start + 1.4 else 0)
    # tuba coincé dans la porte
    if t > 3.4:
        shake = math.sin(t * 30) * 6 if t < 5.2 else 0
        tuba(ctx, 170 + shake, FLOOR_Y - 330, 1.25)
        pop(ctx, 'COINCÉ !', 220, 470, 56, prog(t, 3.8, 0.3), col='#ffffff', bg='#d8343f', rot=-0.08)
    pop(ctx, 'FANFARE MUNICIPALE', 640, 470, 46, prog(t, 0.6, 0.3), rot=0.04) if t < 3.6 else None


# ============ s4 : tout le monde danse, un éléphant ============
def s4(ctx, t, d):
    bedroom(ctx, t)
    door(ctx, 40, FLOOR_Y, 260, 520, open_=1.0)
    for i, (x, col, hair, hs) in enumerate(((330, '#f2c230', '#2b2118', 'short'), (640, '#9b59b6', '#d9a520', 'long'))):
        jump = abs(math.sin(t * 5 + i)) * 50
        person(ctx, x, FLOOR_Y + 20 - jump, s=0.6, t=t, top=col, hair=hair, hairstyle=hs, mood='happy',
               arms='up', seed=i + 4)
    musician(ctx, 160, FLOOR_Y + 40, 0.62, t, inst='drum', col='#3d6fb6', seed=1)
    musician(ctx, 870, FLOOR_Y + 40, 0.62, t, inst='trumpet', col='#d8343f', seed=2, face=-1)
    if t > 2.4:
        x = 1500 - ease(prog(t, 2.4, 2.0)) * 850
        elephant(ctx, x, FLOOR_Y + 60, 0.85, t, face=-1, walk=t * 1.5)
        bubble(ctx, 560, 420, "?!", size=90, tail=(0.3, 1), pop=prog(t, 3.8, 0.3))
    notes_fx(ctx, t, 540, 700, n=6, col='#3d6fb6')


# ============ s5 : samedi ============
def s5(ctx, t, d):
    bedroom(ctx, t)
    nightstand(ctx, 870, FLOOR_Y)
    # calendrier
    p = ease_out_back(prog(t, 1.6, 0.5))
    ctx.save(); ctx.translate(560, 560); s = 1 + 0.25 * p; ctx.scale(s, s)
    rrect(ctx, -150, -160, 300, 320, 14); shape(ctx, '#ffffff')
    rrect(ctx, -150, -160, 300, 80, 14); shape(ctx, '#d8343f')
    text(ctx, 'DÉCEMBRE', 0, -105, 38, '#ffffff', font='Inter Display Black')
    text(ctx, '12', 0, 50, 120, OUT, font='Inter Display Black')
    text(ctx, 'SAMEDI', 0, 125, 46, '#d8343f', font='Inter Display Black')
    ctx.restore()
    person(ctx, 270, FLOOR_Y + 30, s=0.95, t=t, top='#8fc3e8', legs='#8fc3e8', hair='#5b3a26',
           mood='shock' if t > 2.2 else 'normal', look=(1, -1), seed=1)
    # rayures pyjama
    alarm(ctx, 870, FLOOR_Y - 200, s=0.65, t=t, sleep=t > 3.0, label='07:20',
          mood='shock' if 2.2 < t <= 3.0 else 'normal')
    if t > 3.4:
        bubble(ctx, 280, 330, "…", size=90, tail=(0, 1), pop=prog(t, 3.4, 0.3))
    end_card(ctx, t, d)


SCENES = build_scenes([s0, s1, s2, s3, s4, s5], LINES, VDUR)
