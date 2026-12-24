#!/bin/bash
# try.sh W H samples threads name... : pose, render and grade each picture; several side by side
W=$1; H=$2; N=$3; T=$4; shift 4; J=${J:-$((4 / T))}
export W H N T
one() {
  n=$1; ~/gp/pose.sh $n > /tmp/bl/$n.pose.log 2>&1 || { echo "POSE FAILED $n"; tail -5 /tmp/bl/$n.pose.log; exit 1; }
  grep -iE "error|^fx" /tmp/bl/$n.pose.log | head -5
  /tmp/bl/venv/bin/python ~/gp/cyc.py $n /tmp/bl/$n.$W.exr $W $H $N noise=${NOISE:-.03} threads=$T > /tmp/bl/$n.cyc.log 2>&1 || { echo "RENDER FAILED $n"; tail -5 /tmp/bl/$n.cyc.log; exit 1; }
  /tmp/bl/venv/bin/python ~/gp/grade.py $n /tmp/bl/$n.$W.exr /tmp/bl/$n.$W.png > /tmp/bl/$n.grade.log 2>&1 || { echo "GRADE FAILED $n"; tail -5 /tmp/bl/$n.grade.log; exit 1; }
  echo "$n $(grep -oE '(built|rendered) in [0-9.]+s' /tmp/bl/$n.cyc.log | tr '\n' ' ')"
}
export -f one
printf '%s\n' "$@" | xargs -P $J -I{} bash -c 'one {}'
