#!/bin/bash
# Draws every page on four screens (about 2 minutes) and looks for words that run into other words and for square corners on
# round lines. Usage: tools/ui/allpages.sh [scene ...]   answers in out/all: clash-<screen>.txt, a picture's data in <scene>-<screen>.json
cd "$(dirname "$0")/../.." || exit 1
export PATH="$PWD/tools/bin:$PATH" OUT="$PWD/out/all"
SCREENS="phone small tablet desktop"
mkdir -p dist "$OUT"
rojo build default.project.json -o dist/ui.rbxl > /dev/null || exit 1
SCENES="$*"
[ -z "$SCENES" ] && SCENES=$(grep -o "^Scenes\.[A-Za-z0-9_]*" tools/ui/scenes.luau | sed 's/Scenes\.//' | sort -u)
for scene in $SCENES; do
  for screen in $SCREENS; do echo "$scene $screen"; done
done > "$OUT/pages.txt"
xargs -P"$(nproc)" -L1 sh -c 'lune run tools/ui/stage $0 $1 "$OUT/$0-$1.json" > "$OUT/$0-$1.log" 2>&1 || echo "problem in $0 on $1"' < "$OUT/pages.txt"
for screen in $SCREENS; do
  node tools/ui/clash.js $(awk -v s="$screen" -v o="$OUT" '$2 == s { print o "/" $1 "-" s ".json" }' "$OUT/pages.txt") > "$OUT/clash-$screen.txt" 2>&1 &
done
wait
python3 -I tools/ui/joints.py "$OUT"
for screen in $SCREENS; do
  echo "== $screen"
  # words that are only small are fine, so only what overlaps is shown
  grep -v "is small" "$OUT/clash-$screen.txt" | awk '/^[^ ]/ { name = $0; next } NF { print name ": " $0 }'
done
