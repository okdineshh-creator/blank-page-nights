#!/bin/bash
# A devil's change from Kid to Adult and back, run by the game's own client code, on the finished map in evening light.
#   tools/change.sh overlord film            out/change-overlord.mp4      ONLY="3.8 7" films just those seconds
#   tools/change.sh overlord 1 3 4.3 5.1     stills in out/change-overlord.jpg      OTHER=1 as another player sees it
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out/world
rojo build default.project.json -o dist/look.rbxl >/dev/null || exit 1
[ -f out/world/evening.json ] || lune run tools/world/look chimewick out/world/evening.json 100 0 sunset >/dev/null || exit 1
SCENE="$(mktemp --suffix .json)"
lune run tools/lune/ingame -- change "$SCENE" "$@" || { rm -f "$SCENE"; exit 1; }
KIND=jpg; [ "${*: -1}" = film ] && KIND=mp4
[ -n "$ONLY" ] && node -e 'const fs=require("fs"),[f,a,b]=process.argv.slice(1),s=JSON.parse(fs.readFileSync(f));s.frames=s.frames.slice(Math.round(a*24),Math.round(b*24));fs.writeFileSync(f,JSON.stringify(s))' "$SCENE" $ONLY
bash tools/duel/film.sh "$SCENE" "out/change-$1.$KIND"
rm -f "$SCENE"
