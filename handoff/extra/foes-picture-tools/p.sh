#!/bin/bash
# p.sh kind id mode out [k=v...]
OUT="$4"; J=/tmp/scene_$$.json
~/bpn/tools/bin/lune run ~/foes/prev.luau "$1" "$2" "$3" "$J" "${@:5}" || exit 1
node ~/bpn/tools/view/shoot.js "$J" "$OUT" && rm -f "$J"
