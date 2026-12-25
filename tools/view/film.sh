#!/bin/bash
# tools/view/film.sh build                     glues the world's viewer, cloud.add.js and film.add.js together (npm fetches three and esbuild into tools/node_modules the first time)
# tools/view/film.sh scene.json out.jpg        a contact sheet of a scene made by tools/lune/ingame.luau
# tools/view/film.sh scene.json out.mp4        a film, made by three browsers at once
cd "$(dirname "$0")/../.." || exit 1
if [ "$1" = build ]; then
  [ -d tools/node_modules/three ] || (cd tools && npm install --no-audit --no-fund --silent) || exit 1
  cat tools/world/view.src.js tools/view/cloud.add.js tools/view/film.add.js > tools/node_modules/film.src.js
  (cd tools && npx esbuild node_modules/film.src.js --bundle --minify --format=iife --outfile=view/film.js 2>&1 | tail -2)
  exit
fi
case "$2" in *.mp4) ;; *) exec node tools/view/shoot.js "$1" "$2";; esac
W="$(mktemp -d)"
N=$(node -e 'const s=JSON.parse(require("fs").readFileSync(process.argv[1]));console.log(s.count||s.frames.length)' "$1")
STEP=$(( (N + 2) / 3 ))
part() { FROM=$(($1 * STEP)) TO=$((($1 + 1) * STEP)) node tools/view/shoot.js "$SRC" "$W/$1.mp4" >/dev/null 2>"$W/$1.log"; }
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
