#!/bin/bash
# lab.sh out.jpg W H cols "id clip attack t1,t2" ... [k=v]     BUILD=1 builds the place first
cd ~/bpn || exit 1
export PATH="$PWD/tools/bin:$PATH"
[ -f dist/lab.rbxl ] && [ -z "$BUILD" ] || rojo build default.project.json -o dist/lab.rbxl >/dev/null || exit 1
cp ~/foes/lab.luau tools/lune/lab_mine.luau
J=/tmp/lab/s_$$.json; OUT="$1"; shift
timeout ${T:-110} lune run tools/lune/lab_mine -- "$J" "$@" 2>&1 | cut -c1-300 | head -20
bash tools/view/film.sh "$J" "$OUT" 2>&1 | grep -v "^/tmp" | head -5; rm -f "$J"
