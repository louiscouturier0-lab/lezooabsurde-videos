"""Épisode 3D n°1 (bonshommes en cubes) : Lucas voulait juste une cabane."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from lib3d import *

LINES = [
    "Lucas voulait juste construire une petite cabane dans son jardin. Quatre murs, un toit. Rien de compliqué.",
    "Il pose le premier bloc. Puis le deuxième. Parfait.",
    "Mais au troisième bloc, son voisin Kévin passe la tête par-dessus la haie. Lui, il va construire plus grand.",
    "Lucas ajoute un étage. Kévin en ajoute deux. Lucas construit une tour. Kévin construit un château.",
    "À dix-neuf heures, la cabane de Lucas touche les nuages. Celle de Kévin touche la Lune.",
    "Le lendemain, la mairie leur écrit. Ils ont construit une ville entière. Et Lucas en est le maire. Il voulait juste une cabane.",
]
VDUR = [6.191, 3.788, 6.531, 7.001, 5.486, 8.438]
HOOK = "Lucas voulait juste construire une cabane…"

LUCAS = dict(shirt='#3d7bd9', pants='#3b3f58', hair='#5a3a22', hair_style='court', skin='#f3c69b')
KEVIN = dict(shirt='#e0533d', pants='#2f4f3a', hair='#1f1f24', hair_style='casquette', skin='#d9a27a', seed=3)
BRICK = '#c97b4a'

def garden(w, hedge_z=7.0):
    ground_tiles(w)
    w.add(hedge(0, hedge_z, w=22))
    w.add(tree(-9, 12)); w.add(tree(10, 13, 1.2))
    w.add(house(-12, 18, wall='#f2e1c2'))
    w.add(house(12, 20, wall='#e6d3f0', roof='#5b6bbf'))

def drop(t, t0, h=6.0):
    """hauteur d'un bloc qui tombe à t0 avec petit rebond"""
    if t < t0:
        return None
    p = clamp((t - t0) / 0.35)
    y = h * (1 - p) ** 2
    if p >= 1:
        q = clamp((t - t0 - 0.35) / 0.25)
        y = 0.35 * math.sin(q * math.pi) * (1 - q)
    return y

def sky_day(ctx):
    sky(ctx, '#6fc3ff', '#d6f0ff')

# ---------- S0 : Lucas arrive avec un bloc ----------
def s0(ctx, t, d):
    sky_day(ctx)
    cloud(ctx, 220 + t * 12, 120, 1.1); cloud(ctx, 800 - t * 8, 260, 0.8)
    cam = Camera(pos=(0, 5.5 - 0.3 * ease(t / d), -15 + 2.5 * ease(t / d)), pitch=0.16)
    w = World(cam); garden(w)
    # tas de blocs
    for i, (x, z) in enumerate([(4.5, 1), (5.7, 1), (5.1, 2.1), (4.5, 2.1)]):
        w.add(cube(x, 0, z, 1.1, BRICK))
    w.add(cube(5.1, 1.1, 1.5, 1.1, BRICK))
    x = -9 + 8 * ease(prog(t, 0, 3.6))
    walking = t < 3.6
    w.add(bloc_perso(x, 0, yaw=-0.5 if walking else 0.0, t=t, walk=t * 1.6 if walking else None,
                     mood='happy', arms=(1.2, 1.2), **LUCAS))
    # bloc porté
    M = T(x, 0, 0) @ RY(-0.5 if walking else 0.0)
    p = M @ np.array([0, 3.0, -1.9, 1])
    w.add(cube(p[0], p[1], p[2], 1.0, BRICK))
    w.render(ctx)

# ---------- S1 : premier et deuxième bloc ----------
def s1(ctx, t, d):
    sky_day(ctx)
    cloud(ctx, 300, 140, 1.0)
    cam = Camera(pos=(-1.5, 4.2, -10.5), pitch=0.2, yaw=0.08)
    w = World(cam); garden(w)
    w.add(bloc_perso(-2.6, 0.5, yaw=0.5, t=t, mood='happy' if t > 2.4 else 'normal',
                     arms=(0.9, 0.9) if t < 2.4 else (2.6, 2.6), **LUCAS))
    for k, t0 in enumerate((0.3, 1.6)):
        y = drop(t, t0)
        if y is not None:
            w.add(cube(0.2 + k * 1.15, y, 1.0, 1.1, BRICK))
    w.render(ctx)
    if t > 2.5:
        sparkle(ctx, 640, 610, 26); sparkle(ctx, 740, 560, 18)

# ---------- S2 : Kévin derrière la haie ----------
def s2(ctx, t, d):
    sky_day(ctx)
    cloud(ctx, 300, 140, 1.0)
    cam = Camera(pos=(0.5, 4.6, -11), pitch=0.17)
    w = World(cam); garden(w, hedge_z=6.0)
    for k in range(3):
        y = drop(t, -1) if k < 2 else drop(t, 0.2)
        w.add(cube(-0.6 + k * 1.15, y or 0, 1.0, 1.1, BRICK))
    turn = ease(prog(t, 1.6, 0.6))
    w.add(bloc_perso(-3.6, 0.3, yaw=0.4 + turn * 2.4, t=t, mood='shock' if t > 3.4 else 'normal',
                     look=(0.6 * turn, 0.4), **LUCAS))
    rise = ease_out_back(prog(t, 0.9, 0.7))
    w.add(bloc_perso(2.6, 7.2, y=-4.4 + 3.9 * rise, yaw=-0.25, t=t, mood='proud', talk=(3.4 < t < 5.4),
                     look=(-1, -0.3), arms=(0.2, 0.2), **KEVIN))
    w.render(ctx)
    if t > 3.4:
        bubble(ctx, 720, 230, "Moi, j'fais plus grand.", size=52, tail=(0.2, 1), pop=prog(t, 3.4, 0.3))

# ---------- tours ----------
def tower(w, x, z, floors, size=2.4, col=BRICK, crenel=False, top_col='#a65c33'):
    fh = 1.6
    for f in range(floors):
        dec = {'front': [d_poly([(-0.25, -0.2), (0.25, -0.2), (0.25, 0.4), (-0.25, 0.4)], '#ffe38a')]} if f % 2 else {}
        w.add(Box(T(x, f * fh, z), (-size / 2, 0, -size / 2), (size / 2, fh, size / 2),
                  col if f % 2 == 0 else shade(col, 0.92), decals=dec))
    top = floors * fh
    if crenel:
        for cx in (-1, 1):
            for cz in (-1, 1):
                w.add(Box(T(x + cx * size / 2.6, top, z + cz * size / 2.6), (-0.45, 0, -0.45), (0.45, 1.0, 0.45), top_col))
    else:
        w.add(Box(T(x, top, z), (-size / 2 - 0.3, 0, -size / 2 - 0.3), (size / 2 + 0.3, 0.5, size / 2 + 0.3), top_col))
    return top

# ---------- S3 : la course aux étages ----------
def s3(ctx, t, d):
    sky(ctx, '#7cc8ff', '#e8f6ff')
    cloud(ctx, 200, 150, 1.0); cloud(ctx, 860, 300, 0.7)
    p = ease(t / d)
    nl = 1 + int(min(t, d - 0.5) * 1.1)
    nk = 1 + int(min(t, d - 0.5) * 2.2)
    cam = Camera(pos=(0.5, 6 + 16 * p, -22 - 18 * p), pitch=0.12 - 0.05 * p, f=1150)
    w = World(cam); ground_tiles(w, x0=-45, x1=45, z0=-60, z1=40, step=5); w.add(hedge(0, 0.0, w=22)); w.add(tree(-9, 12)); w.add(tree(10, 13, 1.2))
    tl = tower(w, -4.2, 0, nl, 2.6)
    tk = tower(w, 5.0, 0, nk, 3.4, col='#9aa3b5', crenel=True, top_col='#7d8597')
    w.add(bloc_perso(-4.2, 0, y=tl + 0.5, yaw=0.3, t=t, mood='angry', arms=(2.4, 0.6), scale=0.55, **LUCAS))
    w.add(bloc_perso(5.0, 0, y=tk, yaw=-0.3, t=t, mood='proud', arms=(0.4, 2.8), scale=0.55, **KEVIN))
    w.render(ctx)

# ---------- S4 : nuages et Lune ----------
def s4(ctx, t, d):
    sky(ctx, '#2c2a66', '#f29a63')
    for i in range(18):
        sparkle(ctx, (i * 211) % W, 60 + (i * 89) % 380, 7 + 3 * math.sin(t * 3 + i), '#fff6c2')
    p = ease(t / d)
    cam = Camera(pos=(0, 3, -34), pitch=-0.42 - 0.1 * p, f=900)
    w = World(cam); ground_tiles(w, x0=-45, x1=45, z0=-40, z1=40, step=5, c1='#4c8f3a', c2='#468536')
    tl = tower(w, -5, 0, 22, 2.6)
    tk = tower(w, 5.5, 2, 34, 3.4, col='#9aa3b5', crenel=True, top_col='#7d8597')
    w.render(ctx)
    # Lune au sommet de la tour de Kévin
    q = cam.to_cam(np.array([5.5, tk + 2.5, 2.0]))
    mx, my = cam.project(q)
    mx, my = float(mx), float(my)
    my = max(my, 250)
    ctx.arc(mx, my, 95, 0, 2 * math.pi); fill(ctx, '#fff3c4'); ctx.fill()
    for dx, dy, r in ((-30, -20, 18), (25, 30, 13), (35, -35, 10)):
        ctx.arc(mx + dx, my + dy, r, 0, 2 * math.pi); fill(ctx, '#e8d9a0'); ctx.fill()
    # nuages qui traversent la tour de Lucas
    q2 = cam.to_cam(np.array([-5, tl, 0.0]))
    lx, ly = cam.project(q2)
    for k in range(3):
        cloud(ctx, float(lx) - 80 + k * 90 + math.sin(t + k) * 20, float(ly) + 40 + k * 18, 0.9, a=0.92)

# ---------- S5 : la ville, Lucas maire ----------
def s5(ctx, t, d):
    sky_day(ctx)
    cloud(ctx, 200, 120, 1.0); cloud(ctx, 850, 220, 0.8)
    cam = Camera(pos=(0, 5.2, -12.5 + 1.5 * ease(t / d)), pitch=0.14)
    w = World(cam); ground_tiles(w, c1='#9a9a9a', c2='#8f8f8f')
    cols = ['#f2e1c2', '#e6d3f0', '#cfe8d0', '#f5d0c0', '#d0dff5']
    roofs = ['#c0503b', '#5b6bbf', '#3f8f3a', '#b5523b', '#7a4b9b']
    k = 0
    for row, z in enumerate((14, 22, 30)):
        for x in range(-24, 26, 8):
            if row == 0 and abs(x) < 6:
                continue
            w.add(house(x + (row % 2) * 4, z, wall=cols[k % 5], roof=roofs[k % 5])); k += 1
    tower(w, -9, 40, 24, 3.0); tower(w, 10, 46, 40, 3.6, col='#9aa3b5', crenel=True, top_col='#7d8597')
    w.add(bloc_perso(-1.8, 0, yaw=0.2, t=t, sash='MAIRE', mood='proud' if t < 6.5 else 'sad',
                     talk=(6.6 < t < 8.6), arms=(1.3, 0.2), **LUCAS))
    # la lettre
    M = T(-1.8, 0, 0) @ RY(0.2)
    pl = M @ np.array([-1.5, 2.1, -1.95, 1])
    w.add(Box(T(pl[0], pl[1], pl[2]) @ RY(0.2), (-0.7, 0, -0.05), (0.7, 1.0, 0.05), '#ffffff',
              decals={'front': [d_text('MAIRIE', 0, 0.45, 26, '#d8343f')]}))
    w.add(bloc_perso(3.2, 1.5, yaw=-0.35, t=t, mood='angry', look=(-1, 0), arms=(0.3, 0.3), **KEVIN))
    w.render(ctx)
    if t > 6.5:
        bubble(ctx, 380, 230, "Je voulais juste une cabane.", size=52, tail=(-0.2, 1), pop=prog(t, 6.5, 0.3))
    pe = prog(t, d - 1.3, 0.35)
    if pe > 0:
        ctx.set_source_rgba(0.05, 0.05, 0.08, 0.75 * pe); ctx.paint()
        ctx.save(); ctx.translate(W / 2, 640); kk = ease_out_back(pe); ctx.scale(kk, kk)
        text(ctx, 'Le Clos des Abonnés', 0, 0, 80, '#ffe066', font='Inter Display Black')
        text(ctx, 'Abonne-toi pour la suite', 0, 90, 52, '#ffffff')
        ctx.restore()

PAD = 0.6
SCENES = []
for i, (fn, vd) in enumerate(zip([s0, s1, s2, s3, s4, s5], VDUR)):
    extra = 1.6 if i == 5 else 0
    SCENES.append(dict(draw=fn, dur=round(vd + PAD + extra, 3), line=LINES[i], vdur=vd, vstart=0.25,
                       fade_in=0.25 if i == 0 else 0, fade_out=0.6 if i == 5 else 0))

if __name__ == '__main__':
    import sys as _s
    out = _s.argv[1] if len(_s.argv) > 1 else 'frames'
    t0 = 0; ch = []
    for sc in SCENES:
        sc['gstart'] = t0; ch += make_chunks(sc['line'], t0 + 0.25, sc['vdur']); t0 += sc['dur']
    os.makedirs(out, exist_ok=True)
    for i, frac in enumerate([0.75, 0.75, 0.75, 0.9, 0.6, 0.8]):
        sc = SCENES[i]
        frame_png(sc['draw'], sc['dur'] * frac, sc['dur'], f'{out}/f{i}.png', ch, HOOK, sc['gstart'])
