"""Génère les modules d'histoire (LINES, VDUR, SCENE_DUR, HOOK, BUBBLES) du lot Roblox 1 pour post_roblox.py."""
import json, os
import scripts_rbx_lot1 as S
H = os.path.dirname(os.path.abspath(__file__))
VD = json.load(open(os.path.join(H, 'vdur_rbx.json')))
# bulles : (scène, début dans la scène, durée, texte, x, y)
BUB = {
    'rbx_003_pigeon': [(0, 4.0, 2.4, 'Roucou !', 540, 520), (5, 3.0, 2.8, 'Zzz…', 600, 560), (7, 4.2, 1.5, 'ROUCOU.', 540, 500), (10, 1.0, 3.0, 'Vive le maire !', 540, 520)],
    'rbx_004_puree': [(1, 1.0, 3.0, 'Fermé à clé…', 540, 520), (4, 1.5, 3.0, 'Chut !', 540, 520), (6, 5.4, 1.8, 'Pari tenu !', 540, 520), (9, 0.2, 1.4, 'BOUM !', 540, 500)],
    'rbx_005_soleil': [(1, 3.5, 3.0, 'BONJOUR SOLEIL !', 540, 520), (3, 1.0, 2.5, 'Atchoum !', 540, 520), (6, 3.5, 3.2, 'BONJOUR SOLEIL !!!', 540, 500), (9, 4.0, 2.0, 'Chut…', 540, 520)],
    'rbx_006_noel': [(1, 3.0, 1.6, 'POUF !', 540, 520), (5, 3.8, 2.2, 'ATCHOUM !', 540, 500), (7, 2.0, 2.4, 'ATCHOUUUM !', 540, 500)],
    'rbx_007_horloge': [(6, 2.5, 1.5, 'TIC.', 540, 520), (10, 3.5, 2.6, "C'est l'heure du goûter ?", 540, 520)],
    'rbx_008_mots': [(5, 2.6, 3.4, 'CLING ! CLING !', 540, 520), (6, 0.6, 6.0, '+1 € +1 € +1 €', 540, 480), (7, 2.5, 2.0, '♪ La la la ♪', 540, 520), (9, 0.5, 6.5, '♪ ♫ ♪ ♫', 540, 480)],
    'rbx_009_escargot': [(5, 0.2, 1.4, 'PAN !', 540, 500), (7, 1.2, 3.0, 'BRAVO !', 540, 520), (10, 3.3, 2.0, 'Surprise !', 540, 520)],
    'rbx_010_fantome': [(1, 3.5, 3.0, 'Hou hou…', 540, 520), (5, 0.3, 3.0, 'AAAAAH !', 540, 500), (6, 3.0, 3.6, 'Pitié…', 540, 520)],
    'rbx_011_pluie': [(7, 1.5, 3.4, 'AAAAAH !', 540, 500), (9, 0.5, 3.0, 'Lapinou !', 540, 520)],
    'rbx_012_josette': [(2, 1.0, 4.5, 'EN DIRECT', 540, 480), (6, 2.0, 1.8, 'Ding dong !', 540, 520), (9, 2.0, 4.0, 'Mon préféré…', 540, 520)],
}

def make(eid):
    ep = next(e for e in S.EPISODES if e['id'] == eid)
    vd = VD[eid]
    sd = [round(d + 0.6, 3) for d in vd]
    st = [sum(sd[:i]) for i in range(len(sd))]
    bubbles = [(round(st[s] + a, 2), round(st[s] + a + d, 2), txt, x, y) for (s, a, d, txt, x, y) in BUB.get(eid, [])]
    src = f'''"""{eid} (lot Roblox 1) — généré par rbx_lot1_make.py"""
LINES = {ep['lines']!r}
VDUR = {vd!r}
SCENE_DUR = {sd!r}
HOOK = {ep['hook']!r}
BUBBLES = {bubbles!r}
'''
    open(os.path.join(H, f'{eid}.py'), 'w', encoding='utf-8').write(src)

if __name__ == '__main__':
    for e in S.EPISODES:
        make(e['id'])
    print('ok')
