#!/bin/bash
# See a beast fight without Studio: model, clip and effect together. The picture lands in out/.
#   tools/play.sh amberhorn.special          twelve frames
#   tools/play.sh amberhorn.ultimate film    a film, through the cutscene's own camera
#   tools/play.sh amberhorn fight            a film of everything it does, ending with the cutscene
#   tools/play.sh amberhorn big              large stills from six sides
#   tools/play.sh amberhorn clip:walk [40]   twelve frames of one clip, seen from an angle
#   tools/play.sh amberhorn moves           every clip in one picture
#   tools/play.sh all lineup                 every finished beast side by side
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out
rojo build default.project.json -o dist/look.rbxl >/dev/null || exit 1
WHAT="${2:-stills}"; NAME="$1"; EXT=jpg
[ "$WHAT" = film ] || [ "$WHAT" = fight ] && EXT=mp4
[ "$WHAT" != stills ] && [ "$WHAT" != film ] && NAME="$1-${WHAT/clip:/}"
SCENE="$(mktemp --suffix .json)"
lune run tools/lune/play -- "$1" "$WHAT" "$SCENE" "$3" || { rm -f "$SCENE"; exit 1; }
node tools/view/shootdim.js "$SCENE" "out/$NAME.$EXT"
rm -f "$SCENE"
