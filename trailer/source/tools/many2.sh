#!/bin/bash
# many2.sh jobs "name:0,8,16" ...  stages (when STAGE=1) and draws the pictures of every shot, some at a time
T=/home/claude/trailer; J=$1; shift
one() { n=${1%%:*}; at=${1#*:}; [ "${STAGE:-0}" = 1 ] && $T/tools/run.sh $n 2>&1 | grep "rror"; rm -rf $T/out/$n; node $T/tools/film.cjs $n $T/out/$n ${W:-480} ${H:-270} --at $at --q .88 2>&1 | grep -v pieces | head -4; }
export -f one; export T W H STAGE
printf "%s\n" "$@" | xargs -P $J -I{} bash -c "one {}"
L=(); for x in "$@"; do L+=("$T/out/${x%%:*}"); done
python3 $T/tools/sheet.py $T/out/many.jpg ${COLS:-5} ${CW:-384} "${L[@]}"
