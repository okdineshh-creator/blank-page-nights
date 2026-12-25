#!/bin/bash
# tools/duel/film.sh scene.json out.jpg        a contact sheet of a scene on the finished map, made by tools/lune/loop.luau or part.luau
# tools/duel/film.sh scene.json out.mp4        a film, made by three browsers at once
# The page they draw with is stage.js. After a change of stage.add.js or of tools/world/view.src.js: tools/duel/build.sh
cd "$(dirname "$0")/../.." || exit 1
case "$2" in *.mp4) ;; *) exec node tools/duel/shoot.js "$1" "$2";; esac
W="$(mktemp -d)"
# the frames go into a file of their own, one line each, so that a browser never holds more than one of them
node --max-old-space-size=7000 -e 'const fs=require("fs"),p=require("path"),f=process.argv[1],s=JSON.parse(fs.readFileSync(f));if(Array.isArray(s.frames)){const o=fs.openSync(f+".l","w");for(const x of s.frames)fs.writeSync(o,JSON.stringify(x)+"\n");s.count=s.frames.length;s.frames=p.basename(f)+".l";fs.writeFileSync(f,JSON.stringify(s))}' "$1"
N=$(node -e 'const s=JSON.parse(require("fs").readFileSync(process.argv[1]));console.log(s.count||s.frames.length)' "$1")
STEP=$(( (N + 2) / 3 ))
part() { FROM=$(($1 * STEP)) TO=$((($1 + 1) * STEP)) node tools/duel/shoot.js "$SRC" "$W/$1.mp4" >/dev/null 2>"$W/$1.log"; }
SRC="$1"
for i in 0 1 2; do part $i & done
wait
for i in 0 1 2; do
  [ -s "$W/$i.mp4" ] || part $i # one that ran out of memory gets a second go on its own
  [ -s "$W/$i.mp4" ] || { cat "$W/$i.log"; exit 1; }
  echo "file '$W/$i.mp4'"
done > "$W/list"
ffmpeg -y -loglevel error -f concat -safe 0 -i "$W/list" -c copy -movflags +faststart "$2" && echo "$2: $N frames"
rm -rf "$W"
rm -f "$1.l"
