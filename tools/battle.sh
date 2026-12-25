#!/bin/bash
# Films a whole piece of the real game on the finished map in evening light: server, phone side, screens and sounds together.
#   tools/battle.sh seconds=40 lead=3 step=3 ultimate=12        out/battle.mp4, with the game's own sounds if they are in sounds/upload
#   tools/battle.sh stills="2 5 8 12"                            only these moments, in out/battle.jpg       settings: tools/lune/loop.luau
#   tools/battle.sh play=first seconds=58.5                      the first minute of a new player
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world
AREA=chimewick; KIND=mp4
for a in "$@"; do case "$a" in area=*) AREA="${a#area=}";; stills=?*) KIND=jpg;; esac; done
if [ -z "$KEEP" ]; then
  rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/bake dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/look "$AREA" "out/world/$AREA.json" 100 4 sunset 20 0.1 >/dev/null || exit 1
fi
S="${OUT:-out/battle}"
play() { lune run tools/lune/loop -- "$1.json" play=battle beast=overlord book=looseLeaf element=fire clan=lanternMoths "${@:2}"; }
if [ "$KIND" = mp4 ]; then # three machines play the same game side by side, and each records a third of it
  for k in 1 2 3; do play "$S.$k" "$@" "part=$k/3" > "$S.$k.log" 2>&1 & done
  wait
  cat "$S.3.log"
  python3 tools/view/glue.py "$S" 3 || exit 1
else
  play "$S" "$@" || exit 1
fi
bash tools/duel/film.sh "$S.json" "$S-world.$KIND" || exit 1
node tools/view/screens.js "$S.json" "$S-world.$KIND" "$S-silent.$KIND" || exit 1
if [ "$KIND" = mp4 ] && [ -d sounds/upload ]; then
  python3 tools/view/sound.py "$S.sounds" "$S.wav" || exit 1
  ffmpeg -y -loglevel error -i "$S-silent.mp4" -i "$S.wav" -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart "$S.mp4"
else
  mv "$S-silent.$KIND" "$S.$KIND"
fi
