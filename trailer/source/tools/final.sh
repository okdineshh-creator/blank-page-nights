#!/bin/bash
# final.sh name from to [W H] [jobs]: draws a shot in full size into out/final/name, skipping pictures that exist
T=/home/claude/trailer; n=$1; a=$2; b=$3; W=${4:-1920}; H=${5:-1080}; J=${6:-1}; k=$(( (b-a+J-1)/J )); pids=()
for ((i=0;i<J;i++)); do f=$((a+i*k)); t=$((f+k)); [ $t -gt $b ] && t=$b; [ $f -lt $t ] && { node $T/tools/film.cjs $n $T/out/final/$n $W $H --from $f --to $t --q .95 --skip 1 > $T/out/final/log/$n.$i.log 2>&1 & pids+=($!); }; done
wait "${pids[@]}"; echo "$n $a-$b: $(ls $T/out/final/$n | wc -l) pictures"; grep -h "error\|page:" $T/out/final/log/$n.*.log | head -3
