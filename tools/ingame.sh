#!/bin/bash
# What the game itself builds, part by part, from its own client code. The picture lands in out/ingame.jpg.
#   tools/ingame.sh models knights/ringer beasts/puddle books/tideAtlas
#   tools/ingame.sh fx water.skill1 '!dob.attack1'     effects through the game's own player. ! = by an enemy
#   tools/ingame.sh many          how long a frame takes with 24 knights
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out
rojo build default.project.json -o dist/look.rbxl >/dev/null || exit 1
MODE="$1"; shift
SCENE="$(mktemp --suffix .json)"
lune run tools/lune/ingame -- "$MODE" "$SCENE" "$@" || { rm -f "$SCENE"; exit 1; }
[ "$MODE" = many ] || node tools/view/shoot.js "$SCENE" "out/ingame.jpg"
rm -f "$SCENE"
