#!/bin/bash
# maps.sh : after build.sh. Writes the maps the pictures need into ~/bpn/out/world, in the colours of the palette (the game
# paints stone brighter because Studio's materials swallow light, Blender's do not) and with the light in light.json.
# The walls between the circles are broken (4), as after a won wave: whole ones stand in the picture like a pane of glass.
cd /tmp/bl/tree || exit 1
mkdir -p ~/bpn/out/world tools; rm -rf tools/world tools/bin; cp -r ~/bpn/tools/world tools/world; export PATH="$HOME/bpn/tools/bin:$PATH"
python3 - <<'P'
p='src/shared/Looks/Areas/Paint.luau'; s=open(p).read(); a='	local k = (SHARE[mat or ""] or 1) ^ -BACK\n'; b='	local k = 1\n'
assert a in s or b in s; open(p,'w').write(s.replace(a,b))
P
one() { a=${1%%:*}; l=${1##*:}; f=$a; [ "$l" = own ] || f=$a.$l; lune run tools/world/look $a ~/bpn/out/world/$f.json 100 4 "$([ "$l" = own ] || echo $l)" > ~/bpn/out/world/$f.log 2>&1 || { echo "MAP FAILED $f"; tail -3 ~/bpn/out/world/$f.log; }; }
export -f one
printf '%s\n' ${@:-chimewick:own chimewick:sunset chimewick:night kilnDeep:own mirrorwinter:own mirrorwinter:night} | xargs -P 4 -I{} bash -c 'one {}'
python3 - <<'P'
import json,os
h=os.path.expanduser("~")
for n,e in json.load(open(h+"/gp/light.json")).items():
    p=f"{h}/bpn/out/world/{n}.json"; w=json.load(open(p)); w["env"]=e; json.dump(w,open(p,"w")); print(n,len(w["shapes"]),"pieces")
P
