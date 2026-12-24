#!/bin/bash
# Models standing in a finished area: pictures of a new design. See tools/duel/portrait.luau for WHO, MAN and CAM.
#   WHO="overlord" CAM="6,5,-16>0,5.5,0>50;-6,5,16>0,5.5,0>50" TAG=ov tools/duel/portrait.sh        -> out/ov.jpg
#   FILM=4 WHO="overlord:::0::walk" CAM="..." TAG=ov tools/duel/portrait.sh                        -> out/ov.mp4 (4 seconds)
cd "$(dirname "$0")/../.." || exit 1
export PATH="$PWD/tools/bin:$PATH" TAG="${TAG:-portrait}"
AREA="${AREA:-chimewick}"
mkdir -p dist out/world
rojo build default.project.json -o "dist/$TAG.rbxl" >/dev/null || exit 1
cp "tools/duel/arena/$AREA.json" "out/world/$TAG.json"
{ awk '/^if mode == "models" then/{exit} {print}' tools/lune/ingame.luau | sed "s#dist/look.rbxl#dist/$TAG.rbxl#"; cat tools/duel/portrait.luau; sed -n '/^for _, e in sim.errors do/,$p' tools/lune/ingame.luau; } > "tools/lune/portrait-$TAG.luau"
SCENE="$(mktemp --suffix .json)"
lune run "tools/lune/portrait-$TAG" -- portrait "$SCENE" "$AREA" || { rm -f "$SCENE"; exit 1; }
KIND=jpg; [ -n "$FILM" ] && KIND=mp4
bash tools/duel/film.sh "$SCENE" "out/$TAG.$KIND"
rm -f "$SCENE" "tools/lune/portrait-$TAG.luau"
