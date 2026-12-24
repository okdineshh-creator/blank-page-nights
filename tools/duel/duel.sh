#!/bin/bash
# A whole fight with one beast in a finished area, run by the game's own client code.
#   tools/duel/duel.sh emberhound chimewick "show:1.8,fight:1.4,basic,fight:0.6,special,fight:1,ultimate,rest:2"          -> out/duel-emberhound.mp4
#   tools/duel/duel.sh emberhound chimewick "..." 1.2 3.4 6                                                              -> stills in out/duel-emberhound.jpg
# LIGHT=day|sunset|night   BOOK=the player's grimoire   SHOW=angle of the first shot   TAG=name of the files
cd "$(dirname "$0")/../.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world
TAG="${TAG:-$1}"
rojo build default.project.json -o "dist/duel-$TAG.rbxl" >/dev/null || exit 1
# a finished area in its new look, if there is one, else the old way
if [ -f "tools/duel/arena/$2.json" ]; then cp "tools/duel/arena/$2.json" "out/world/$TAG.json"
else lune run tools/world/look "$2" "out/world/$TAG.json" 100 0 ${LIGHT:-} >/dev/null || exit 1; fi
{ awk '/^if mode == "models" then/{exit} {print}' tools/lune/ingame.luau | sed "s#dist/look.rbxl#dist/duel-$TAG.rbxl#"; cat tools/duel/part.luau; } > "tools/lune/duel-$TAG.luau"
SCENE="$(mktemp --suffix .json)"
lune run "tools/lune/duel-$TAG" -- duel "$SCENE" "$@" || { rm -f "$SCENE"; exit 1; }
KIND=mp4; [ -n "$4" ] && KIND=jpg
# ONLY="6.4 14" films just those seconds
[ -n "$ONLY" ] && node -e 'const fs=require("fs"),[f,a,b]=process.argv.slice(1),s=JSON.parse(fs.readFileSync(f));s.frames=s.frames.slice(Math.round(a*24),Math.round(b*24));fs.writeFileSync(f,JSON.stringify(s))' "$SCENE" $ONLY
bash tools/duel/film.sh "$SCENE" "out/duel-$TAG.$KIND"
rm -f "$SCENE" "tools/lune/duel-$TAG.luau"
