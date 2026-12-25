#!/bin/bash
# build.sh : builds dist/look.rbxl for the picture studio from the newest game files. Glowing parts keep the colour they
# are given: the game paints them darker because Studio shows them brighter, and Blender does not.
rm -rf /tmp/bl/tree; mkdir -p /tmp/bl/tree; cd ~/bpn || exit 1
cp -r src default.project.json /tmp/bl/tree/; for d in $(python3 -c "
import json,re
print(' '.join(sorted({m.split('/')[0] for m in re.findall(r'\"\\\$path\": \"([^\"]+)\"', open('default.project.json').read())} - {'src'})))"); do cp -r $d /tmp/bl/tree/; done
cd /tmp/bl/tree && python3 - <<'P'
p='src/shared/Looks/Areas/Paint.luau'; s=open(p).read(); a='function Paint.glow(color: Color3): Color3\n'; assert a in s; s=s.replace(a, a+'\tif true then return color end\n',1)
# the same for what Studio's cloth, stone and metal swallow (Paint.body, since 25 Dec 04:45 IST): Blender loses nothing
a='function Paint.body(color: Color3, mat: string): Color3\n'; assert a in s; open(p,'w').write(s.replace(a, a+'\tif true then return color end\n',1))
# Old Kilnjaw: two round lumps side by side over the belt look like breasts from the front left, so the lower pair is broken slag here (told the bosses thread, 25 Dec 05:20 IST)
p='src/shared/Looks/Bosses/kilnjaw.luau'; s=open(p).read(); a='s:ball("Chest", { 2.7, 2.7, 2.4 }, { side * 1.4, 1.0, -1.1 }, "slagTop", { mat = "stone", rot = { -8, side * -14, side * -8 } })'
if a in s: open(p,'w').write(s.replace(a,'s:box("Chest", { 2.3, 1.5, 2.0 }, { side * 1.5, 1.5, -0.9 }, "slagTop", { mat = "stone", rot = { -14, side * -26, side * -16 } }); s:box("Chest", { 1.7, 1.2, 1.7 }, { side * 1.25, 0.4, -0.8 }, "slag", { mat = "stone", rot = { 10, side * -40, side * 12 } })'))
# The Duskwyrm: from the front the thorn under its chest is seen from its tip, as a round knob between the front legs (told the beasts thread, 25 Dec 06:05 IST)
p='src/shared/Looks/Beasts/duskwyrm.luau'; s=open(p).read(); a='\tGrim.thorn(s, "Chest", { 0, -0.6, 0.6 }, { 0, -1.5, -1.5 }, 1.0, "scale", nil, 0.6, { 1, 0, 0 })\n'
if a in s: open(p,'w').write(s.replace(a,''))
P
~/bpn/tools/bin/rojo build default.project.json -o ~/bpn/dist/look.rbxl && ls -la ~/bpn/dist/look.rbxl
