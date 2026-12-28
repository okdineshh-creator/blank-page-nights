#!/bin/bash
# clips.sh kind id out "opts" "clip attack times" ...
K=$1; I=$2; OUT=$3; O=$4; shift 4
i=0; F=""
for spec in "$@"; do
  set -- $spec
  A=""; [ "$2" != "-" ] && A="attack=$2"
  T="at=$3"; [ "${3:--}" = "-" ] && T="n=8"
  ~/foes/p.sh $K $I clip /tmp/_$$c$i.jpg clip=$1 $A $T cols=8 $O >/tmp/_$$l$i.txt 2>&1 &
  F="$F -i /tmp/_$$c$i.jpg"; i=$((i+1))
  [ $((i % 4)) -eq 0 ] && wait
done
wait
grep -h -i -E "error|assert|fail|attempt|Line" /tmp/_$$l*.txt | head -5
if [ $i -gt 1 ]; then ffmpeg -y -loglevel error $F -filter_complex "vstack=inputs=$i,scale=2000:-2" $OUT; else cp /tmp/_$$c0.jpg $OUT; fi
rm -f /tmp/_$$c*.jpg /tmp/_$$l*.txt
