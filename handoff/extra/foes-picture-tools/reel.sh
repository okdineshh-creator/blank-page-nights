#!/bin/bash
# reel.sh out.mp4 "Kind id clip attack|- opts" ... films joined in order
OUT=$1; shift; i=0; L=/tmp/_reel$$.txt; : > $L
for spec in "$@"; do
  set -- $spec; K=$1; I=$2; C=$3; A=$4; shift 4
  AT=""; [ "$A" != "-" ] && AT="attack=$A"
  ~/foes/p.sh $K $I film /tmp/_reel$$_$i.mp4 clip=$C $AT w=960 h=540 "$@" >/tmp/_reel$$_$i.log 2>&1
  [ -s /tmp/_reel$$_$i.mp4 ] && echo "file /tmp/_reel$$_$i.mp4" >> $L
  i=$((i+1))
done
ffmpeg -y -loglevel error -f concat -safe 0 -i $L -c:v libx264 -crf 24 -pix_fmt yuv420p -movflags +faststart $OUT
rm -f /tmp/_reel$$*
