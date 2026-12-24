#!/bin/bash
# build.sh : builds dist/look.rbxl for the picture studio from the newest game files. Glowing parts keep the colour they
# are given: the game paints them darker because Studio shows them brighter, and Blender does not.
rm -rf /tmp/bl/tree; mkdir -p /tmp/bl/tree; cd ~/bpn || exit 1
cp -r src default.project.json /tmp/bl/tree/; for d in $(python3 -c "
import json,re
print(' '.join(sorted({m.split('/')[0] for m in re.findall(r'\"\\\$path\": \"([^\"]+)\"', open('default.project.json').read())} - {'src'})))"); do cp -r $d /tmp/bl/tree/; done
cd /tmp/bl/tree && python3 - <<'P'
p='src/shared/Looks/Areas/Paint.luau'; s=open(p).read(); a='function Paint.glow(color: Color3): Color3\n'; assert a in s; open(p,'w').write(s.replace(a, a+'\tif true then return color end\n',1))
P
~/bpn/tools/bin/rojo build default.project.json -o ~/bpn/dist/look.rbxl && ls -la ~/bpn/dist/look.rbxl
