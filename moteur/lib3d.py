"""Mini moteur 3D « bonshommes en cubes » (style blocs, personnages ORIGINAUX) — pycairo.

Tout est fait de boîtes : perspective, ombrage par face, contours, tri du peintre.
Repère : y vers le haut, la caméra regarde vers +z ; un perso de yaw=0 regarde la caméra (face avant en -z).
S'utilise avec lib.py : une scène = fonction draw(ctx, t, d) qui appelle World(...).render(ctx).
"""
import math
import numpy as np
import cairo
from lib import W, H, SCENE_DY, hexc, fill, OUT, text

# ---------- matrices ----------
def T(x, y, z):
    m = np.eye(4); m[:3, 3] = (x, y, z); return m

def RX(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0, 0], [0, c, -s, 0], [0, s, c, 0], [0, 0, 0, 1.0]])

def RY(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s, 0], [0, 1, 0, 0], [-s, 0, c, 0], [0, 0, 0, 1.0]])

def RZ(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0, 0], [s, c, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1.0]])

def S(k):
    m = np.eye(4); m[0, 0] = m[1, 1] = m[2, 2] = k; return m

LIGHT = np.array([0.45, 0.8, -0.4]); LIGHT /= np.linalg.norm(LIGHT)

def shade(col, f):
    r, g, b, a = hexc(col) if isinstance(col, str) else col
    return (min(1, r * f), min(1, g * f), min(1, b * f), a)

# faces : nom -> indices des 8 sommets (ordre x0/x1, y0/y1, z0/z1)
FACES = {
    'front': (0, 1, 3, 2),   # z0
    'back':  (5, 4, 6, 7),   # z1
    'left':  (4, 0, 2, 6),   # x0
    'right': (1, 5, 7, 3),   # x1
    'top':   (2, 3, 7, 6),   # y1
    'bottom': (4, 5, 1, 0),  # y0
}

class Camera:
    def __init__(self, pos=(0, 4, -14), yaw=0.0, pitch=0.12, f=1150, cx=W / 2, cy=None):
        self.pos = np.array(pos, float); self.yaw = yaw; self.pitch = pitch; self.f = f
        self.cx = cx; self.cy = (H / 2 - SCENE_DY - 60) if cy is None else cy

    def to_cam(self, p):
        d = p - self.pos
        c, s = math.cos(-self.yaw), math.sin(-self.yaw)
        x = d[..., 0] * c + d[..., 2] * s
        z = -d[..., 0] * s + d[..., 2] * c
        y = d[..., 1]
        cp, sp = math.cos(self.pitch), math.sin(self.pitch)
        y2 = y * cp + z * sp
        z2 = -y * sp + z * cp
        return np.stack([x, y2, z2], -1)

    def project(self, pc):
        return (self.cx + self.f * pc[..., 0] / pc[..., 2], self.cy - self.f * pc[..., 1] / pc[..., 2])

class Box:
    def __init__(self, M, lo, hi, col, decals=None, outline=True, lw=3.0, faces=None):
        self.M = M; self.lo = lo; self.hi = hi; self.col = col
        self.decals = decals or {}; self.outline = outline; self.lw = lw; self.faces = faces

    def verts(self):
        x0, y0, z0 = self.lo; x1, y1, z1 = self.hi
        v = np.array([[x, y, z, 1] for z in (z0, z1) for y in (y0, y1) for x in (x0, x1)], float)
        # ordre : i = x + 2*y + 4*z
        return (self.M @ v.T).T[:, :3]

class World:
    def __init__(self, cam):
        self.cam = cam; self.items = []; self.ground = []

    def add(self, *boxes):
        for b in boxes:
            if isinstance(b, (list, tuple)):
                self.items.extend(b)
            else:
                self.items.append(b)

    def render(self, ctx):
        cam = self.cam
        polys = []
        for layer, src in ((0, self.ground), (1, self.items)):
            for b in src:
                wv = b.verts()
                cv = cam.to_cam(wv)
                for name, idx in FACES.items():
                    if b.faces and name not in b.faces:
                        continue
                    pw = wv[list(idx)]
                    n = np.cross(pw[3] - pw[0], pw[1] - pw[0])
                    nn = np.linalg.norm(n)
                    if nn == 0:
                        continue
                    n /= nn
                    ctr = pw.mean(0)
                    if np.dot(n, cam.pos - ctr) <= 0:
                        continue
                    pc = cv[list(idx)]
                    if (pc[:, 2] < 0.3).any():
                        continue
                    depth = pc[:, 2].mean()
                    f = 0.62 + 0.45 * max(0.0, float(np.dot(n, LIGHT)))
                    if name == 'top':
                        f += 0.08
                    polys.append((layer, -depth, pc, b, name, f, pw))
        polys.sort(key=lambda p: (p[0], p[1]))
        for layer, nd, pc, b, name, f, pw in polys:
            xs, ys = cam.project(pc)
            ctx.move_to(xs[0], ys[0])
            for i in range(1, 4):
                ctx.line_to(xs[i], ys[i])
            ctx.close_path()
            ctx.set_source_rgba(*shade(b.col, f))
            if b.outline:
                ctx.fill_preserve()
                ctx.set_source_rgba(*shade(b.col, 0.45))
                ctx.set_line_width(b.lw * min(1.6, max(0.5, 14.0 / max(1.0, -nd))))
                ctx.set_line_join(cairo.LINE_JOIN_ROUND)
                ctx.stroke()
            else:
                ctx.fill()
            if name in b.decals:
                def proj(u, v, pw=pw):
                    # u,v dans [-1,1] ; repère de la face (0->1 = u, 0->3 = v)
                    a = (u + 1) / 2; c = (v + 1) / 2
                    p = pw[0] + (pw[1] - pw[0]) * a + (pw[3] - pw[0]) * c
                    q = cam.to_cam(p)
                    x, y = cam.project(q)
                    return float(x), float(y)
                for dfun in b.decals[name]:
                    dfun(ctx, proj)

# ---------- décalques (dessinés sur une face) ----------
def d_ellipse(u, v, ru, rv, col, n=18):
    def f(ctx, proj):
        pts = [proj(u + ru * math.cos(2 * math.pi * k / n), v + rv * math.sin(2 * math.pi * k / n)) for k in range(n)]
        ctx.move_to(*pts[0])
        for p in pts[1:]:
            ctx.line_to(*p)
        ctx.close_path(); fill(ctx, col); ctx.fill()
    return f

def d_poly(pts_uv, col):
    def f(ctx, proj):
        pts = [proj(u, v) for u, v in pts_uv]
        ctx.move_to(*pts[0])
        for p in pts[1:]:
            ctx.line_to(*p)
        ctx.close_path(); fill(ctx, col); ctx.fill()
    return f

def d_line(pts_uv, col, w=4):
    def f(ctx, proj):
        pts = [proj(u, v) for u, v in pts_uv]
        ctx.move_to(*pts[0])
        for p in pts[1:]:
            ctx.line_to(*p)
        fill(ctx, col); ctx.set_line_width(w); ctx.set_line_cap(cairo.LINE_CAP_ROUND); ctx.stroke()
    return f

def d_text(s, u, v, size, col='#ffffff'):
    def f(ctx, proj):
        x0, y0 = proj(u - 0.5, v); x1, y1 = proj(u + 0.5, v)
        sc = math.hypot(x1 - x0, y1 - y0) / 100.0
        ang = math.atan2(y1 - y0, x1 - x0)
        cx, cy = proj(u, v)
        ctx.save(); ctx.translate(cx, cy); ctx.rotate(ang); ctx.scale(sc, sc)
        text(ctx, s, 0, size * 0.35, size, col, font='Inter Display Black')
        ctx.restore()
    return f

def face_decals(mood='normal', talk=0.0, blink=0.0, look=(0, 0)):
    """Visage cartoon sur la face avant de la tête (u: -1 gauche écran, v: -1 bas)."""
    ds = []
    lx, ly = look[0] * 0.08, look[1] * 0.06
    eh = 0.2 * (1 - 0.9 * blink)
    for sx in (-1, 1):
        if mood == 'shock':
            ds.append(d_ellipse(sx * 0.38, 0.22, 0.24, 0.26, '#ffffff'))
            ds.append(d_ellipse(sx * 0.38 + lx, 0.22 + ly, 0.09, 0.1, OUT))
        else:
            ds.append(d_ellipse(sx * 0.38 + lx, 0.2 + ly, 0.11, max(eh, 0.02), OUT))
            if blink < 0.5:
                ds.append(d_ellipse(sx * 0.38 + lx - 0.03, 0.27 + ly, 0.04, 0.045, '#ffffff'))
    # sourcils
    tilt = {'angry': -0.12, 'sad': 0.12, 'shock': 0.0, 'proud': -0.05}.get(mood, 0.0)
    by = 0.55 if mood == 'shock' else 0.48
    for sx in (-1, 1):
        ds.append(d_line([(sx * 0.22, by + sx * tilt * -1), (sx * 0.55, by + sx * tilt)], OUT, 5))
    # bouche
    if talk > 0.05:
        ds.append(d_ellipse(0, -0.42, 0.2, 0.06 + 0.16 * talk, '#6b2230'))
    elif mood in ('happy', 'proud'):
        ds.append(d_line([(-0.32, -0.36), (-0.15, -0.5), (0.15, -0.5), (0.32, -0.36)], OUT, 6))
    elif mood in ('sad', 'shock', 'angry'):
        ds.append(d_line([(-0.28, -0.52), (0, -0.4), (0.28, -0.52)], OUT, 6))
    else:
        ds.append(d_line([(-0.25, -0.44), (0.25, -0.44)], OUT, 6))
    return ds

def blink_at(t, seed=0):
    return 1.0 if (t + seed * 1.37) % 3.3 < 0.12 else 0.0

def talk_amt(t, on):
    return (0.5 + 0.5 * math.sin(t * 21) * math.sin(t * 6.7)) if on else 0.0

# ---------- personnage en blocs (original) ----------
def bloc_perso(x, z, y=0.0, yaw=0.0, t=0.0, walk=None, skin='#f3c69b', shirt='#3d7bd9', pants='#3b3f58',
               hair='#5a3a22', hair_style='court', mood='normal', talk=False, look=(0, 0), arms=None,
               scale=1.0, sash=None, hat=None, seed=0, jump=0.0):
    """Renvoie la liste de Box. walk = phase (None = immobile). arms = (angle_g, angle_d) en radians (avant +)."""
    M = T(x, y + jump, z) @ RY(yaw) @ S(scale)
    sw = math.sin(walk * math.pi) * 0.6 if walk is not None else 0.0
    bob = abs(math.sin(walk * math.pi)) * 0.12 if walk is not None else 0.0
    M = M @ T(0, bob, 0)
    out = []
    # jambes
    for sx, ph in ((-1, 1), (1, -1)):
        L = M @ T(sx * 0.5, 2.0, 0) @ RX(sw * ph)
        out.append(Box(L, (-0.48, -2.0, -0.48), (0.48, 0, 0.48), pants))
        out.append(Box(L, (-0.5, -2.0, -0.55), (0.5, -1.7, 0.5), '#2a2a33'))
    # torse
    dec = {}
    if sash:
        dec['front'] = [d_poly([(-1, 0.75), (-0.75, 1), (1, -0.75), (0.75, -1)], '#d8343f'),
                        d_text(sash, 0.0, 0.0, 24)]
    else:
        dec['front'] = [d_ellipse(0, 0.55, 0.22, 0.12, shade(shirt, 0.8))]
    out.append(Box(M, (-1.0, 2.0, -0.5), (1.0, 4.0, 0.5), shirt, decals=dec))
    # bras
    a_g, a_d = arms if arms else ((-sw * 0.9), (sw * 0.9))
    for sx, a in ((-1, a_g), (1, a_d)):
        A = M @ T(sx * 1.5, 4.0, 0) @ RX(-a)
        out.append(Box(A, (-0.48, -2.0, -0.48), (0.48, 0, 0.48), shirt))
        out.append(Box(A, (-0.42, -2.25, -0.42), (0.42, -1.9, 0.42), skin))
    # tête
    Hm = M @ T(0, 4.0, 0) @ RY(look[0] * 0.25)
    blink = blink_at(t, seed)
    out.append(Box(Hm, (-0.75, 0.0, -0.75), (0.75, 1.5, 0.75), skin,
                   decals={'front': face_decals(mood, talk_amt(t, talk), blink, look)}))
    # cheveux
    if hair_style == 'court':
        out.append(Box(Hm, (-0.8, 1.25, -0.8), (0.8, 1.7, 0.8), hair))
        out.append(Box(Hm, (-0.8, 0.5, 0.45), (0.8, 1.6, 0.82), hair))
    elif hair_style == 'meche':
        out.append(Box(Hm, (-0.8, 1.25, -0.8), (0.8, 1.75, 0.8), hair))
        out.append(Box(Hm, (-0.85, 1.0, -0.85), (0.1, 1.45, -0.6), hair))
        out.append(Box(Hm, (-0.8, 0.4, 0.45), (0.8, 1.6, 0.82), hair))
    elif hair_style == 'casquette':
        out.append(Box(Hm, (-0.8, 1.3, -0.8), (0.8, 1.75, 0.8), hair))
        out.append(Box(Hm, (-0.7, 1.3, -1.35), (0.7, 1.42, -0.75), hair))
    if hat == 'couronne':
        for k in range(4):
            cx_ = -0.55 + k * 0.37
            out.append(Box(Hm, (cx_ - 0.13, 1.7, -0.6), (cx_ + 0.13, 2.15, -0.35), '#f5c542'))
        out.append(Box(Hm, (-0.75, 1.65, -0.75), (0.75, 1.9, 0.75), '#f5c542'))
    return out

# ---------- décor ----------
def ground_tiles(world, x0=-30, x1=30, z0=-12, z1=60, step=3, c1='#6cc24a', c2='#62b543'):
    for i, x in enumerate(range(x0, x1, step)):
        for j, z in enumerate(range(z0, z1, step)):
            world.ground.append(Box(T(0, 0, 0), (x, -0.2, z), (x + step, 0, z + step),
                                    c1 if (i + j) % 2 == 0 else c2, outline=False, faces=('top',)))

def cube(x, y, z, s=1.0, col='#c97b4a', bricks=True):
    dec = {}
    if bricks:
        lines = [d_line([(-1, 0), (1, 0)], (0, 0, 0, 0.22), 3), d_line([(0, 0), (0, 1)], (0, 0, 0, 0.22), 3),
                 d_line([(-0.5, -1), (-0.5, 0)], (0, 0, 0, 0.22), 3), d_line([(0.5, -1), (0.5, 0)], (0, 0, 0, 0.22), 3)]
        dec = {'front': lines, 'left': lines, 'right': lines}
    return Box(T(x, y, z), (-s / 2, 0, -s / 2), (s / 2, s, s / 2), col, decals=dec)

def hedge(x, z, w=8, h=2.2, d=1.2):
    return Box(T(x, 0, z), (-w / 2, 0, -d / 2), (w / 2, h, d / 2), '#3f8f3a')

def tree(x, z, s=1.0):
    return [Box(T(x, 0, z) @ S(s), (-0.4, 0, -0.4), (0.4, 3, 0.4), '#7a4b2e'),
            Box(T(x, 0, z) @ S(s), (-1.6, 2.6, -1.6), (1.6, 5.4, 1.6), '#4caf50')]

def house(x, z, w=5, h=4, d=5, wall='#f2e1c2', roof='#c0503b', yaw=0.0):
    M = T(x, 0, z) @ RY(yaw)
    dec = {'front': [d_poly([(-0.2, -1), (0.2, -1), (0.2, -0.1), (-0.2, -0.1)], '#7a4b2e'),
                     d_poly([(-0.75, 0.1), (-0.4, 0.1), (-0.4, 0.5), (-0.75, 0.5)], '#9fd8f0'),
                     d_poly([(0.4, 0.1), (0.75, 0.1), (0.75, 0.5), (0.4, 0.5)], '#9fd8f0')]}
    return [Box(M, (-w / 2, 0, -d / 2), (w / 2, h, d / 2), wall, decals=dec),
            Box(M, (-w / 2 - 0.3, h, -d / 2 - 0.3), (w / 2 + 0.3, h + 0.8, d / 2 + 0.3), roof),
            Box(M, (-w / 2 + 0.6, h + 0.8, -d / 2 + 0.6), (w / 2 - 0.6, h + 1.6, d / 2 - 0.6), roof)]
