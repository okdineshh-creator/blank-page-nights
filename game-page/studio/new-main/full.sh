#!/bin/bash
# full.sh name spp noise [scenes.json]: the first scene of new/main.json (or of the named file) in full size, without the logo -> new/out/name.png
set -e; cd ~/gp; mkdir -p new/out; N=$1
/tmp/bl/venv/bin/python - "$N" "${4:-/root/gp/new/main.json}" <<'P'
import json,sys
j=json.load(open(sys.argv[2]))[0]; j["size"]=[1920,1080]; j["area"]="chimewick"; j["turn"]=300; j["fx"]=[]; json.dump(j,open(f"/root/gp/specs/{sys.argv[1]}.json","w"))
P
./pose.sh $N | grep -iE "error|head" || true
time /tmp/bl/venv/bin/python cyc.py $N /tmp/bl/$N.exr 1920 1080 $2 noise=$3 threads=4
/tmp/bl/venv/bin/python new/finish.py $N /tmp/bl/$N.exr new/out/$N.png
ls -la new/out/$N.png
