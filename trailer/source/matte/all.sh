#!/bin/bash
cd /home/claude/trailer; for a in "wings 15.5 16.45" "clash 26.95 28.0" "fists 28.15 30.12" "face 13.85 15.45"; do set -- $a; [ -d matte/s/$1 ] && continue; LIGHT=30 nice -n 5 python3 matte/matte.py ref/src.mp4 matte/s/$1 $2 $3 > matte/s/$1.log 2>&1; done; echo done > matte/s/done
