#!/bin/bash
# pose.sh name : specs/name.json -> out/name.scene.json
cd ~/bpn || exit 1
export PATH="$PWD/tools/bin:$PATH"
[ -f tools/lune/poster.luau -a tools/lune/poster.luau -nt tools/lune/poster_part.luau ] || { awk '/^if mode == "models" then/{exit} {print}' tools/lune/ingame.luau; cat tools/lune/poster_part.luau; } > tools/lune/poster.luau
SPEC=~/gp/specs/$1.json lune run tools/lune/poster -- poster ~/gp/out/$1.scene.json
