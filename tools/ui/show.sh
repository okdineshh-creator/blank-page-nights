#!/bin/bash
# Draws screens to pictures. Usage: tools/ui/show.sh "<scene> <scene>" [phone small tablet desktop | film phone]   pictures land in out/ui
cd "$(dirname "$0")/../.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/ui
rojo build default.project.json -o dist/ui.rbxl >/dev/null || exit 1
SCENES="$1"; shift
FILM=""; [ "$1" = film ] && { FILM=film; shift; }
JOBS=()
for scene in $SCENES; do
  for size in "${@:-phone}"; do
    { lune run tools/ui/stage "$scene" "$size" "out/ui/$scene-$size.json" $FILM > "out/ui/$scene-$size.log" 2>&1 || { echo "problems in $scene on $size"; head -30 "out/ui/$scene-$size.log"; }; } &
    [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ] && wait -n
    JOBS+=("out/ui/$scene-$size.json" "out/ui/$scene-$size.$([ -n "$FILM" ] && echo mp4 || echo jpg)")
  done
done
wait
node tools/ui/shoot.js "${JOBS[@]}"
