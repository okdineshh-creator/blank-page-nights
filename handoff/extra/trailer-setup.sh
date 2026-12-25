#!/bin/bash
# Makes the trailer's tools ready in a copy of this repository. From its top folder: bash handoff/extra/trailer-setup.sh
# The tools expect fixed places. This links them here, so whatever you change in them is changed in trailer/source.
#   /home/claude/trailer = trailer/source        /home/claude/bpn16 and bpn17 = this copy of the game
# Finished pictures from the download (one .tar for each shot) are unpacked when you name their folder:
#   bash handoff/extra/trailer-setup.sh path/to/pictures
set -e
PICTURES=${1:+$(cd "$1" && pwd)}
cd "$(dirname "$0")/../.."
GAME=$PWD
export PATH="$GAME/tools/bin:$PATH"

mkdir -p /home/claude 2>/dev/null || sudo mkdir -p -m 777 /home/claude
for pair in "trailer:$GAME/trailer/source" "bpn16:$GAME" "bpn17:$GAME"; do
  link=/home/claude/${pair%%:*}
  if [ -e "$link" ] && [ ! -L "$link" ]; then echo "$link is there already and is not a link: move it away first"; exit 1; fi
  ln -sfn "${pair#*:}" "$link"
done

# What is only made here stays out of git.
for path in trailer/source/{out,shots,npm}/ tools/lune/director.luau; do
  grep -qxF "$path" .git/info/exclude 2>/dev/null || echo "$path" >> .git/info/exclude
done
mkdir -p trailer/source/{shots/eyes,npm,out/final/log,out/final/lock,out/saved} dist out/world
cp trailer/source/tools/director.luau tools/lune/
[ ! -f trailer/source/bpn17/director.luau ] || cp trailer/source/bpn17/director.luau tools/lune/ # the newer one, it can do all the older one can
[ -f trailer/source/out/queue.txt ] || cp trailer/source/queue.txt trailer/source/out/

echo "building the game and its six lands"
rojo build default.project.json -o dist/game.rbxl >/dev/null
lune run tools/world/bake dist/game.rbxl | tail -1
for land in chimewick paperwood kilnDeep saltstair kiteReach mirrorwinter; do
  lune run tools/world/look $land out/world/$land.json 100 4 sunset 20 0.1 >/dev/null
done

if [ -n "$PICTURES" ]; then
  for shot in "$PICTURES"/*.tar; do tar xf "$shot" -C trailer/source/out/final; done
  echo "$(ls trailer/source/out/final | grep -vcx 'log\|lock') shots unpacked"
fi
echo "ready. Try it: cd /home/claude/trailer && tools/run.sh hook && tools/peek.sh hook 0,40,80 (the sheet is out/hook.jpg)"
echo "tools/fresh.sh and tools/save.sh belong to the old shared folder: this script and git take their place."
