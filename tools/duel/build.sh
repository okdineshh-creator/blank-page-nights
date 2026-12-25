#!/bin/bash
# Makes tools/duel/stage.js from the world's viewer and stage.add.js (npm fetches three and esbuild into tools/node_modules the first time)
cd "$(dirname "$0")/.." || exit 1
[ -d node_modules/three ] || npm install --no-audit --no-fund --silent || exit 1
cat world/view.src.js duel/stage.add.js > node_modules/stage.src.js
npx esbuild node_modules/stage.src.js --bundle --minify --format=iife --outfile=duel/stage.js 2>&1 | tail -4
