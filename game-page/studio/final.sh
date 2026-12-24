#!/bin/bash
# final.sh W H samples threads name... : full-size pictures one after another, into out/final
mkdir -p ~/gp/out/final; W=$1; H=$2; N=$3; T=$4; shift 4
for n in "$@"; do
  ~/gp/pose.sh $n > /tmp/bl/$n.pose.log 2>&1 || { echo "POSE FAILED $n"; continue; }
  /tmp/bl/venv/bin/python ~/gp/cyc.py $n /tmp/bl/$n.$W.exr $W $H $N noise=${NOISE:-.035} threads=$T > /tmp/bl/$n.cyc.log 2>&1 || { echo "RENDER FAILED $n"; tail -3 /tmp/bl/$n.cyc.log; continue; }
  /tmp/bl/venv/bin/python ~/gp/grade.py $n /tmp/bl/$n.$W.exr ~/gp/out/final/$n.png > /tmp/bl/$n.grade.log 2>&1 && echo "$(date +%T) $n $(grep -oE 'rendered in [0-9.]+s' /tmp/bl/$n.cyc.log)"
done
