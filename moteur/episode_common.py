"""Aides communes aux épisodes du lot 2."""
import os, json
from scripts_lot2 import EPISODES as _E2
from scripts_lot3 import EPISODES as _E3
EPISODES = _E2 + _E3
_VD = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'vdur.json')))

def episode(eid):
    e = next(x for x in EPISODES if x['id'] == eid)
    return e['lines'], _VD[eid], e['hook']

def build_scenes(fns, lines, vdur, pad=0.6, end_extra=1.6):
    sc = []
    for i, (fn, vd) in enumerate(zip(fns, vdur)):
        last = i == len(fns) - 1
        sc.append(dict(draw=fn, dur=round(vd + pad + (end_extra if last else 0), 3), line=lines[i], vdur=vd,
                       vstart=0.25, fade_in=0.25 if i == 0 else 0, fade_out=0.6 if last else 0))
    return sc

def end_card(ctx, t, d):
    """Carte de fin (à appeler à la fin du draw de la dernière scène)."""
    from lib import prog, ease_out_back, text, W
    p = prog(t, d - 1.3, 0.35)
    if p > 0:
        ctx.set_source_rgba(0.05, 0.05, 0.08, 0.75 * p); ctx.paint()
        ctx.save(); ctx.translate(W / 2, 820); k = ease_out_back(p); ctx.scale(k, k)
        text(ctx, 'Le Clos des Abonnés', 0, 0, 80, '#ffe066', font='Inter Display Black')
        text(ctx, 'Abonne-toi pour la suite', 0, 90, 52, '#ffffff')
        ctx.restore()
