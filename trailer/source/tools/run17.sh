#!/bin/bash
# run.sh name          stages the shot (specs/name.json) and works out its camera, twice, because the game wants to know the camera too
# run.sh name sheet "0,12,24" [w h cols width]     and draws these pictures on one sheet: out/name.jpg
T=/home/claude/trailer; export PATH=/home/claude/bpn17/tools/bin:$PATH
n=$1
if [ -z "$NOSIM" ]; then (cd /home/claude/bpn17 && lune run tools/lune/director -- $T/specs/$n.json $T/shots/$n) | grep -v "^sounds: $" || exit 1; fi
node $T/tools/cams.mjs $T/specs/$n.json $T/shots/$n || exit 1
if [ "$2" = sheet ]; then
  rm -rf $T/out/$n; IFS=, read -ra A <<< "$3"; k=${#A[@]}; h=$(( (k+2)/3 )); pids=()
  for i in 0 1 2; do part=$(IFS=,; echo "${A[*]:$((i*h)):$h}"); [ -n "$part" ] && { node $T/tools/film.cjs $n $T/out/$n ${4:-640} ${5:-360} --at "$part" --q .9 > $T/out/$n.$i.log 2>&1 & pids+=($!); }; done
  wait "${pids[@]}"; grep -h "error\|page" $T/out/$n.*.log | head -5
  python3 $T/tools/sheet.py $T/out/$n.jpg ${6:-4} ${7:-500} $T/out/$n
fi
