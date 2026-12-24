#!/bin/bash
# Makes tools/duel/stage.js from the world's viewer and stage.add.js (needs the npm packages three and esbuild in $FILM_NPM)
cd "$(dirname "$0")" || exit 1
N="${FILM_NPM:-/tmp/npmw}"
cat ../world/view.src.js stage.add.js > "$N/stage.src.js"
OUT="$PWD/stage.js"
(cd "$N" && npx esbuild stage.src.js --bundle --minify --format=iife --outfile="$OUT" 2>&1 | tail -4)
