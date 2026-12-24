#!/bin/bash
# Several short fights of the newest game at once, stills only. Usage: batch.sh "<beast>:<area>[:more settings]" ...
cd /root/bpn || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world out/batch
rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
lune run tools/world/bake dist/game.rbxl >/dev/null || exit 1
for r in "$@"; do echo "$r" | cut -d: -f2; done | sort -u | xargs -P 3 -I{} lune run tools/world/look {} out/world/{}.json 100 4 ${LIGHT:-sunset} 20 0.1 >/dev/null
one() {
  IFS=: read -r beast area more <<< "$1"
  S="out/batch/$beast.json"; rm -f out/batch/$beast.*jpg out/batch/$beast.part*
  lune run tools/lune/fightfx -- "$S" area=$area beast=$beast hard=${HARD:-0.9} start=${START:-fight} ultimate=${ULT:-7} seconds=${SECONDS_:-17} stills="${STILLS:-2 3.5 5 6.5 9 11 12.5 14 15.5}" $more > out/batch/$beast.txt 2>&1 || { echo "$beast FAILED"; tail -3 out/batch/$beast.txt; return; }
  node tools/duel/shoot.js "$S" "out/batch/$beast-world.jpg" >> out/batch/$beast.txt 2>&1
  node tools/view/screens.js "$S" "out/batch/$beast-world.jpg" "out/batch/$beast.jpg" >> out/batch/$beast.txt 2>&1
  grep -h "problems" out/batch/$beast.txt | sed "s/^/$beast: /"
}
export -f one
printf '%s\n' "$@" | xargs -P 3 -I{} bash -c 'one "$1"' _ {}
