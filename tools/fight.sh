#!/bin/bash
# Films the real game with a pretend player: server, phone side and screens together. The film lands in out/fight.mp4.
#   tools/fight.sh                               20 seconds of round 4 in Chimewick, with Tide Atlas and Puddle
#   tools/fight.sh round=3 seconds=30 ultimate=20      see tools/lune/fight.luau for every setting
#   tools/fight.sh stills="2 5 8 12"             only these moments, in out/fight.jpg
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world
AREA=chimewick; KIND=mp4; ROUND=4
for a in "$@"; do case "$a" in area=*) AREA="${a#area=}";; stills=?*) KIND=jpg;; round=*) ROUND="${a#round=}";; esac; done
if [ -z "$KEEP" ] || [ ! -f dist/game.rbxl ]; then
  rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/bake dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/look "$AREA" "out/world/$AREA.json" "${PAINT:-100}" 4 day 20 0.1 >/dev/null || exit 1
fi
S="${OUT:-out/fight}.json"
lune run tools/lune/fight -- "$S" "$@" || exit 1
bash tools/view/film.sh "$S" "${S%.json}-world.$KIND" || exit 1
node tools/view/screens.js "$S" "${S%.json}-world.$KIND" "${S%.json}.$KIND"
