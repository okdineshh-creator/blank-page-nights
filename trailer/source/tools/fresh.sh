#!/bin/bash
# a fresh copy of the game from the shared master, with the repaired film tools, built and with all six lands
set -e
G=/home/claude/bpn16
bash /mnt/project-files/blank-page-nights/tools/get.sh $G | tail -5
cd $G; export PATH="$PWD/tools/bin:$PATH"
for d in loop shots; do cp /mnt/project-files/world-look/film-tool/$d.diff /tmp/$d.diff; patch -p0 -N --dry-run < /tmp/$d.diff && patch -p0 -N < /tmp/$d.diff || echo "patch $d: already in or does not fit"; done
cp /home/claude/bpn/tools/lune/director.luau tools/lune/
mkdir -p dist out/world
rojo build default.project.json -o dist/game.rbxl | tail -1
lune run tools/world/bake dist/game.rbxl | tail -2
for a in chimewick paperwood kilnDeep saltstair kiteReach mirrorwinter; do lune run tools/world/look $a out/world/$a.json 100 4 sunset 20 0.1 | tail -1 & done; wait
ls -la out/world; grep -rn "VERSION\|version = " src/shared/Content/init.luau src/shared/*.luau 2>/dev/null | head -3
