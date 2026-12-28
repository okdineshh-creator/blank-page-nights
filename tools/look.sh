#!/bin/bash
# See a model or an effect without Studio. The picture lands in out/.
#   tools/look.sh knight ringer              four sides, drained, key moments of every clip
#   tools/look.sh knight ringer attack       eight frames of one clip
#   tools/look.sh knight ringer attack!      eight frames of the blow itself, with the weapon's trail
#   tools/look.sh knight ringer attack.mp4   that clip as a film (.gif works too)
#   tools/look.sh beast puddle turn.mp4      a slow turn
#   tools/look.sh book tideAtlas sheet 3     a book at cover tier 3 (0 to 4)
#   tools/look.sh knight ringer reel.mp4     every clip in one film, drained first
#   tools/look.sh fx water.skill1            eight frames of an effect
#   tools/look.sh fx water.skill1 film.mp4   the effect as a film
cd "$(dirname "$0")/.." || exit 1
export PATH="$PWD/tools/bin:$PATH"
mkdir -p dist out
rojo build default.project.json -o dist/look.rbxl >/dev/null || exit 1
WHAT="${3:-sheet}"; NAME="$2"; EXT=jpg
case "$WHAT" in
  turn.*) EXT="${WHAT##*.}"; CLIP=turn; NAME="$2-turn";;
  reel.*) EXT="${WHAT##*.}"; CLIP=reel; NAME="$2-reel";;
  *.mp4|*.gif) EXT="${WHAT##*.}"; CLIP="film:${WHAT%.*}"; NAME="$2-${WHAT%.*}";;
  sheet) CLIP=sheet;;
  *!) CLIP="$WHAT"; NAME="$2-${WHAT%!}-blow";;
  *) CLIP="$WHAT"; NAME="$2-$WHAT";;
esac
TIER="${4:-0}"; [ "$TIER" != 0 ] && NAME="$NAME-t$TIER"
SCENE="$(mktemp "${TMPDIR:-/tmp}/bpn-look.XXXXXXXX")" || exit 1
trap 'rm -f "$SCENE"' EXIT
lune run tools/lune/look -- "$1" "$2" "$CLIP" "$SCENE" "$TIER" || exit 1
node tools/view/shoot.js "$SCENE" "out/$NAME.$EXT"
