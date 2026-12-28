#!/bin/bash
# face.sh Kind id out.jpg dist topCrop : close look at the head from the front and the side (cropped from a big render)
K=$1; I=$2; O=$3; D=$4; Y=${5:-60}; X=${6:-450}
( ~/foes/p.sh $K $I one /tmp/_f1$I.jpg fig=0 face=open env=dusk outline=0 yaw=-14 pitch=3 dist=$D w=1500 h=1700 t=0.2 clip=idle aura=0 >/dev/null 2>&1 ) &
( ~/foes/p.sh $K $I one /tmp/_f2$I.jpg fig=0 face=angry env=dusk outline=0 yaw=-55 pitch=3 dist=$D w=1500 h=1700 t=0.2 clip=idle aura=0 >/dev/null 2>&1 ) &
wait
ffmpeg -y -loglevel error -i /tmp/_f1$I.jpg -i /tmp/_f2$I.jpg -filter_complex "[0]crop=600:560:$X:$Y[a];[1]crop=600:560:$X:$Y[b];[a][b]hstack=inputs=2" -q:v 3 $O
