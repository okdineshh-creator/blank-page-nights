#!/bin/bash
# queue.sh file: draws the lines "name from to W H" of the file one after another with one browser, several of these run side by side and share the file by locks
T=/home/claude/trailer; Q=$1; mkdir -p $T/out/final/lock
while true; do
  done_any=0
  while read -r n a b W H; do [ -z "$n" ] && continue; case $n in \#*) continue;; esac
    key="$n.$a.$b"; mkdir $T/out/final/lock/$key 2>/dev/null || continue
    done_any=1; $T/tools/final.sh $n $a $b $W $H 1; echo "done $key $(date +%H:%M:%S)"
  done < $Q
  [ -f $T/out/final/stop ] && break
  [ $done_any = 0 ] && sleep 5
done
