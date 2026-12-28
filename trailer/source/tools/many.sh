#!/bin/bash
# many.sh "0,8,16" cols shot shot ...   stages the shots and draws the same pictures of each, three at a time, then one sheet out/many.jpg
T=/home/claude/trailer; at=$1; cols=$2; shift 2
one() { $T/tools/run.sh $1 2>&1 | grep "pictures\|rror" ; rm -rf $T/out/$1; node $T/tools/film.cjs $1 $T/out/$1 ${W:-480} ${H:-270} --at $2 --q .88 2>&1 | grep -v pieces | head -4; }
export -f one; export T W H
printf "%s\n" "$@" | xargs -P 3 -I{} bash -c "one {} $at"
python3 $T/tools/sheet.py $T/out/many.jpg $cols ${CW:-400} $(printf "$T/out/%s " "$@")
