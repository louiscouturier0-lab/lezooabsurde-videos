#!/bin/bash
# usage: edit_rbx.sh rbx_013_feurouge /chemin/capture.mov [dossier_voix] [musique.mp3]
# Tournage vertical (depuis le 17/12) : le viewport 9:16 est détecté seul grâce au clap magenta, rien n'est rogné
# (sauf 4,5 % en haut pour les icônes Roblox). VP_CX ne sert plus qu'aux anciennes captures horizontales.
EID=$1; MOV=$2; N=${EID:4:3}
R=$(cd "$(dirname "$0")/.." && pwd)
VOIX=${3:-$(ls -d $R/lot_rbx*/voix/$EID | tail -1)}
MUS=${4:-$(ls $R/lot_rbx*/musique/m$N.mp3 | tail -1)}
OUT=${OUT:-/tmp/rbx_out}; mkdir -p $OUT
cd $R/moteur
python3 post_roblox.py "$MOV" $OUT/$EID.mp4 $EID $VOIX $MUS > $OUT/$EID.log 2>&1
cd $OUT
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $EID.mp4)
python3 - "$EID" "$D" <<'PY'
import sys,subprocess
from PIL import Image
e,d=sys.argv[1],float(sys.argv[2])
n=int(d//2)
W=Image.new('RGB',(180*12,320*((n+11)//12)))
for i in range(n):
    subprocess.run(['ffmpeg','-v','error','-y','-ss',f'{1+i*2:.2f}','-i',f'{e}.mp4','-frames:v','1','-vf','scale=180:320',f'/tmp/{e}_{i}.png'])
    W.paste(Image.open(f'/tmp/{e}_{i}.png'),((i%12)*180,(i//12)*320))
W.save(f'planche2s_{e}.png')
PY
echo done $EID $D >> $OUT/$EID.log
