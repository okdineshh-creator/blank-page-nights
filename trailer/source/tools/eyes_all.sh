#!/bin/bash
T=/home/claude/trailer; while read -r id n; do node $T/tools/forge.cjs $T/shots/eyes/$id.eye.json $T/out/final/eye_$id 57-$((57+n)) > $T/out/final/log/eye_$id.log 2>&1; done <<'L'
deadweight 30
halfpast 22
strikethrough 20
quillflock 20
bottomwell 20
rimejaw 20
snuffwick 20
blockquote 20
proofglare 20
lastword 20
L
