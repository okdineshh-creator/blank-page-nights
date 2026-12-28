#!/bin/bash
T=/home/claude/trailer; L=$(python3 - <<'P'
r=[]
for a,b,s in ((38,54,1),(128,144,1),(234,250,1),(284,300,1),(329,345,1),(381,400,1),(424,502,1.6),(534,644,1)):
    x=a
    while x<b: r.append(int(round(x))); x+=s
print(",".join(map(str,sorted(set(r)))))
P
)
node $T/tools/forge.cjs $T/shots/forge.clean.json $T/out/final/forge "$L" > $T/out/final/log/forge.log 2>&1; echo done >> $T/out/final/log/forge.log
