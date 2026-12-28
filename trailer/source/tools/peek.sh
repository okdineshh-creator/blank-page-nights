#!/bin/bash
# peek.sh name "0,10,20" [w h cols width]: two browsers, one sheet out/name.jpg (the shot has to be staged already)
T=/home/claude/trailer; n=$1; rm -rf $T/out/$n; IFS=, read -ra A <<< "$2"; k=${#A[@]}; J=${JOBS:-2}; h=$(( (k+J-1)/J )); pids=()
for ((i=0;i<J;i++)); do part=$(IFS=,; echo "${A[*]:$((i*h)):$h}"); [ -n "$part" ] && { node $T/tools/film.cjs $n $T/out/$n ${3:-480} ${4:-270} --at "$part" --q .9 > $T/out/$n.$i.log 2>&1 & pids+=($!); }; done
wait "${pids[@]}"; grep -h "error\|page" $T/out/$n.*.log | head -3
python3 $T/tools/sheet.py $T/out/$n.jpg ${5:-5} ${6:-384} $T/out/$n
