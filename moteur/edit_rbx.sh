#!/bin/bash
# usage: edit.sh rbx_004_puree rbx004_puree.mov
EID=$1; MOV=/mnt/user-data/uploads/Downloads/$2; N=${EID:4:3}
cd /home/claude/repo/moteur
VP_CX=${VP_CX:-0.497} python3 post_roblox.py $MOV /home/claude/work/out/$EID.mp4 $EID /home/claude/work/voix/$EID /home/claude/work/music/m$N.mp3 > /home/claude/work/out/$EID.log 2>&1
cd /home/claude/work/out
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $EID.mp4)
python3 - "$EID" "$D" <<'P'
import sys,subprocess
from PIL import Image
e,d=sys.argv[1],float(sys.argv[2])
ts=[0.8+i*(d-2)/11 for i in range(12)]
W=Image.new('RGB',(270*6,480*2))
for i,t in enumerate(ts):
    subprocess.run(['ffmpeg','-v','error','-y','-ss',f'{t:.2f}','-i',f'{e}.mp4','-frames:v','1','-vf','scale=270:480',f'/tmp/{e}_{i}.png'])
    W.paste(Image.open(f'/tmp/{e}_{i}.png'),((i%6)*270,(i//6)*480))
W.save(f'contact_{e}.png')
P
echo done $EID $D >> /home/claude/work/out/$EID.log
