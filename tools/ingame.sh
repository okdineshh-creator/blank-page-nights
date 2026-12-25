#!/bin/bash
# What the game itself builds, part by part, from its own client code. The picture lands in out/ingame.jpg.
#   tools/ingame.sh models knights/ringer beasts/puddle books/tideAtlas
#   tools/ingame.sh fx water.skill1 '!dob.attack1'     effects through the game's own player. ! = by an enemy, @bossEnter = a shared moment
#   tools/ingame.sh stage puddle.ultimate [film]       the ultimate through the player's camera, film = out/ingame.mp4
#   tools/ingame.sh crowd film            everybody standing around in Chimewick: are they alive?
#   tools/ingame.sh many          how long a frame takes with 24 knights
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out
rojo build default.project.json -o dist/look.rbxl >/dev/null || exit 1
MODE="$1"; shift
SCENE="$(mktemp --suffix .json)"
lune run tools/lune/ingame -- "$MODE" "$SCENE" "$@" || { rm -f "$SCENE"; exit 1; }
KIND=jpg; [ "${*: -1}" = film ] && KIND=mp4
[ "$MODE" = many ] || bash tools/view/film.sh "$SCENE" "out/ingame.$KIND"
[ "$KIND" = mp4 ] && mv "$SCENE" out/ingame.json || rm -f "$SCENE"
