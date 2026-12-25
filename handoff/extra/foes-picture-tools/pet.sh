#!/bin/bash
# pet.sh out.jpg W H cols "id clip t1,t2 turn go" ... [k=v]   BUILD=1 builds the place first (needed after every change)
cd ~/bpn || exit 1
export PATH="$PWD/tools/bin:$PATH"
P=$HOME/bpn/dist/pet_$$.rbxl
rojo build default.project.json -o "$P" >/dev/null || exit 1
cp ~/foes/pet.luau tools/lune/lab_pet.luau; cp ~/foes/lab_rows.luau tools/lune/lab_rows.luau
mkdir -p /tmp/lab
J=/tmp/lab/p_$$.json; OUT="$1"; shift
timeout ${T:-110} lune run tools/lune/lab_pet -- "$J" "$@" "place=dist/pet_$$.rbxl" 2>&1 | cut -c1-300 | head -20
bash tools/view/film.sh "$J" "$OUT" 2>&1 | grep -v "^/tmp" | head -5
rm -f "$J" "$P"
