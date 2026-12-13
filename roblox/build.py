"""Assemble les scripts Studio d'un épisode : lib commune + code de l'épisode.
Usage : python3 roblox/build.py rbx_003_pigeon [...]   (lit moteur/vdur_rbx.json pour les durées de scène)"""
import sys, os, json
H = os.path.dirname(os.path.abspath(__file__))
VD = json.load(open(os.path.join(H, '..', 'moteur', 'vdur_rbx.json')))
GAP = 0.6

def rd(p): return open(os.path.join(H, p), encoding='utf-8').read()

def build(eid):
    os.makedirs(os.path.join(H, 'build'), exist_ok=True)
    durs = [round(d + GAP, 3) for d in VD[eid]]
    srv = rd('lib/server_head.lua') + rd(f'ep/{eid}_server.lua') + '\nW:SetAttribute("EpisodeReady", true)\nprint("EPISODE SERVER OK")\n'
    cli = rd('lib/client_head.lua') + f'local DUR = {{{", ".join(map(str, durs))}}}\n' + rd(f'ep/{eid}_client.lua') + rd('lib/client_tail.lua')
    open(os.path.join(H, 'build', f'{eid}_server.lua'), 'w', encoding='utf-8').write(srv)
    open(os.path.join(H, 'build', f'{eid}_client.lua'), 'w', encoding='utf-8').write(cli)
    print(eid, 'total', round(sum(durs), 2))

if __name__ == '__main__':
    for e in sys.argv[1:]:
        build(e)
