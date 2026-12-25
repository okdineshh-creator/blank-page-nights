#!/bin/bash
# Checks the summon show without Studio. Usage: tools/library/test.sh [names]   (default: all of them, side by side)
cd "$(dirname "$0")/../.." || exit 1
mkdir -p dist
tools/bin/rojo build default.project.json -o dist/game.rbxl >/dev/null || exit 1
OUT=$(mktemp -d); bad=0
NAMES=("$@"); [ ${#NAMES[@]} = 0 ] && NAMES=(whole alone skip skip2 early ten forge hands open first real devil 'ten devils' broken speed1 speed2 speed3 scene samples samples2 check anytime1 anytime2 anytime3 anytime4 leaving pocket notch finger row asleep)
for n in "${NAMES[@]}"; do tools/bin/lune run tools/library/test "$n" >"$OUT/$n" 2>&1 & done
for n in "${NAMES[@]}"; do wait -n || bad=1; done
for n in "${NAMES[@]}"; do grep -v "^  OK  \|^  LOOK\|^\[Blank\|^\[Endless Library\] Only" "$OUT/$n" | cut -c1-700; done
rm -rf "$OUT"
exit $bad
