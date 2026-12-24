#!/bin/bash
# tools/world/clip.sh area light out.mp4 shot:seconds...     several shots of an area as one clip. "run" follows somebody who runs
set -e
cd "$(dirname "$0")/../.."
export PATH=$PWD/tools/bin:$PATH
area=$1 light=$2 out=$3 when=20
shift 3
list=$(mktemp)
for shot in "$@"; do
	name=${shot%%:*} seconds=${shot##*:}
	lune run tools/world/look "$area" "out/world/film-$name.json" "${PERCENT:-100}" "${CRACK:-0}" "$light" $when "$seconds" 15 "$name" >/dev/null
	node tools/world/film.js "out/world/film-$name.json" "out/world/film-$name.mp4" 1280 720 | tail -1
	rm "out/world/film-$name.json"
	echo "file '$PWD/out/world/film-$name.mp4'" >>"$list"
	when=$((when + 7))
done
ffmpeg -y -loglevel error -f concat -safe 0 -i "$list" -c copy "$out"
echo "$out"
