"""Rend un épisode : python3 run_episode.py ep002_josiane_tomate [--frames]
Le module de l'épisode définit SCENES (liste de dict draw/dur/line/vdur/vstart/fade_*) et HOOK.
Audio attendu dans AUDIO_DIR : <id>_v0..5.mp3 et music_epNNN.mp3"""
import sys, os, importlib, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *

AUDIO_DIR = os.environ.get('AUDIO_DIR', '/home/claude/work/audio')
OUT_DIR = os.environ.get('OUT_DIR', '/home/claude/work/out')

def main():
    mod = importlib.import_module(sys.argv[1])
    eid = mod.EP_ID
    scenes, hook = mod.SCENES, mod.HOOK
    if '--frames' in sys.argv:
        d = os.path.join(OUT_DIR, 'frames', eid); os.makedirs(d, exist_ok=True)
        # images-clés : milieu et fin de chaque scène
        t0, chunks = 0, []
        for sc in scenes:
            chunks += make_chunks(sc['line'], t0 + sc.get('vstart', .25), sc['vdur']); sc['gstart'] = t0; t0 += sc['dur']
        for i, sc in enumerate(scenes):
            for frac in (0.35, 0.85):
                t = sc['dur'] * frac
                frame_png(sc['draw'], t, sc['dur'], os.path.join(d, f's{i}_{int(frac*100)}.png'), chunks, hook, sc['gstart'])
        print('frames in', d); return
    voice = [os.path.join(AUDIO_DIR, f'{eid}_v{i}.mp3') for i in range(len(scenes))]
    music = os.path.join(AUDIO_DIR, f'music_{eid[:5]}.mp3')
    os.makedirs(OUT_DIR, exist_ok=True)
    out = os.path.join(OUT_DIR, eid + '.mp4')
    total, _ = render_video(scenes, voice, music, out, hook=hook, workdir=os.path.join(OUT_DIR, 'build_' + eid), jobs=1)
    print('OK', out, round(total, 1), 's')

if __name__ == '__main__':
    main()
