#!/bin/bash
# Films the real game with a pretend player: server, phone side and screens together. The film lands in out/fight.mp4.
#   tools/fight.sh                               20 seconds of round 4 in Chimewick, with Tide Atlas and Puddle
#   tools/fight.sh round=3 seconds=30 ultimate=20      see tools/lune/fight.luau for every setting
#   tools/fight.sh stills="2 5 8 12"             only these moments, in out/fight.jpg
cd /root/bpn || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world
AREA=chimewick; KIND=mp4; ROUND=4
for a in "$@"; do case "$a" in area=*) AREA="${a#area=}";; stills=?*) KIND=jpg;; round=*) ROUND="${a#round=}";; esac; done
if [ -z "$KEEP" ] || [ ! -f dist/game.rbxl ]; then
  rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/bake dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/look "$AREA" "out/world/$AREA.json" "${PAINT:-100}" 4 "${LIGHT:-sunset}" 20 0.1 >/dev/null || exit 1
fi
S="${OUT:-out/fight}.json"
lune run tools/lune/fightfx -- "$S" "$@" || exit 1
if [ $KIND = jpg ]; then
  node tools/duel/shoot.js "$S" "${S%.json}-world.jpg" || exit 1
else # three browsers at a time, each one part of the film
  P="${S%.json}"; rm -f "$P".part*.mp4
  ls "$P".part*.json | sort -V | xargs -P 3 -I{} sh -c 'node tools/duel/shoot.js "$1" "${1%.json}.mp4" >/dev/null 2>"${1%.json}.log" || node tools/duel/shoot.js "$1" "${1%.json}.mp4"' _ {}
  for f in $(ls "$P".part*.json | sort -V); do echo "file '$PWD/${f%.json}.mp4'"; done > "$P.list"
  ffmpeg -y -loglevel error -f concat -safe 0 -i "$P.list" -c copy -movflags +faststart "$P-world.mp4" || exit 1
fi
node tools/view/screens.js "$S" "${S%.json}-world.$KIND" "${S%.json}.$KIND"
