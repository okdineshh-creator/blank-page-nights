#!/bin/bash
# glues the world's viewer, the film viewer and the trailer's lens together: tools/lens.js
cd "$(dirname "$0")" || exit 1
B=/home/claude/bpn16; N=/home/claude/trailer/npm
cat $B/tools/world/view.src.js $B/tools/duel/stage.add.js trailer.add.js > $N/lens.src.js
(cd $N && npx esbuild lens.src.js --bundle --minify --format=iife --outfile=/home/claude/trailer/tools/lens.js 2>&1 | tail -4)
cp $B/tools/ui/fonts/grenze.woff2 $B/tools/ui/fonts/oswald.woff2 . 2>/dev/null
cat > lens.html <<'H'
<!doctype html><html><head><style>
@font-face { font-family: "Grenze Gotisch"; src: url(grenze.woff2); font-weight: 100 900; }
@font-face { font-family: "Oswald"; src: url(oswald.woff2); font-weight: 200 700; }
</style></head><body style="margin:0;background:#000;overflow:hidden"><script src="lens.js"></script></body></html>
H
