#!/bin/bash
# Films the training yard in the lobby. Usage: tools/yard/film.sh out/yard.jpg still 1.2 2.4 [ring near row high]   or   tools/yard/film.sh out/yard.mp4 film 6 [camera]
cd "$(dirname "$0")/../.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
OUT="$1"; shift
mkdir -p dist out/world
if [ -z "$KEEP" ]; then
  rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/bake dist/game.rbxl >/dev/null || exit 1
  lune run tools/world/look chimewick out/world/chimewick.json 100 0 "${LIGHT:-evening}" 20 0.1 >/dev/null || exit 1
fi
lune run tools/yard/film "${OUT%.*}.json" "$@" || exit 1
case "$OUT" in *.mp4) bash tools/view/film.sh "${OUT%.*}.json" "$OUT";; *) node tools/view/shoot.js "${OUT%.*}.json" "$OUT";; esac
