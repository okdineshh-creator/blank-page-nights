#!/bin/bash
# save.sh : keeps everything of the trailer that is needed to go on in the shared folder (tools, plans, words, finished pictures as one tar for each shot)
T=/home/claude/trailer; S=/mnt/project-files/trailer; mkdir -p $S/source/{tools,specs,matte,walls,words} $S/pictures
cp -u $T/tools/*.{py,mjs,cjs,sh,luau,html,js,woff2} $S/source/tools/ 2>/dev/null; cp -u $T/specs/*.json $S/source/specs/; cp -u $T/matte/*.py $T/matte/all.sh $S/source/matte/ 2>/dev/null; cp -u $T/walls/*.json $S/source/walls/; cp -u $T/words/list.json $S/source/words/; cp -u $T/out/queue.txt $S/source/queue.txt
for d in $T/out/final/*/; do n=$(basename $d); case $n in lock|log) continue;; esac; k=$(ls $d | wc -l); f=$S/pictures/$n.tar; [ "$(cat $T/out/saved/$n 2>/dev/null)" = "$k" ] && [ -f $f ] && continue; [ $k = 0 ] && continue; tar cf /tmp/$n.tar -C $T/out/final $n && cp /tmp/$n.tar $f && rm /tmp/$n.tar && mkdir -p $T/out/saved && echo $k > $T/out/saved/$n; done
echo "$(ls $S/pictures | wc -l) shots, $(du -sh $S | cut -f1)"
