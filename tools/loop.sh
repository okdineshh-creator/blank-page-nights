#!/bin/bash
# Films one part of the loop in the real game: server, phone side, screens and sounds run together. Lands in out/loop.mp4.
#   tools/loop.sh play=loot level=7 step=3 times=7 seconds=25      every setting is explained at the top of tools/lune/loop.luau
#   tools/loop.sh play=home level=7 stills="9 12 15"               only these moments, in out/loop.jpg
#   KEEP=1 tools/loop.sh ...    uses the game and the map as they were built last       OUT=out/name ...    another name
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world
KIND=mp4; LEVEL=1
for a in "$@"; do case "$a" in stills=?*) KIND=jpg;; level=*) LEVEL="${a#level=}";; esac; done
if [ -z "$KEEP" ]; then
  rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/bake dist/game.rbxl >/dev/null || exit 1
  # the open areas come one after another, then start again
  AREA=$(grep -h 'order = .*open = true' src/shared/Content/Areas/*.luau | sed -E 's/.*id = "([^"]+)", order = ([0-9]+).*/\2 \1/' | sort -n | awk -v level="$LEVEL" '{ name[NR] = $2 } END { print name[(level - 1) % NR + 1] }')
  lune run tools/world/look "$AREA" "out/world/$AREA.json" 100 4 sunset 20 0.1 >/dev/null || exit 1
fi
S="${OUT:-out/loop}"
lune run tools/lune/loop -- "$S.json" "$@" || exit 1
bash tools/view/film.sh "$S.json" "$S-world.$KIND" || exit 1
node tools/view/screens.js "$S.json" "$S-world.$KIND" "$S-silent.$KIND" || exit 1
if [ "$KIND" = mp4 ] && [ -d sounds/upload ]; then
  python3 tools/view/sound.py "$S.sounds" "$S.wav" || exit 1
  ffmpeg -y -loglevel error -i "$S-silent.mp4" -i "$S.wav" -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart "$S.mp4"
else
  mv "$S-silent.$KIND" "$S.$KIND"
fi
