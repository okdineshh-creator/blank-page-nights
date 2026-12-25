#!/bin/bash
# Gets a bare machine ready for everything in this repository: check, test, build, draw, film. Safe to run again at any time.
#   bash tools/setup.sh       looks at every part, fetches what is missing, tries each one. Seconds, if nothing is missing
# Made for Linux x86_64, such as a Claude cloud container. On a Mac it fetches the Mac programs instead, nobody has tried that yet.
# What to run next: docs/SETUP.md
cd "$(dirname "$0")/.." || exit 1
BIN="$PWD/tools/bin"
mkdir -p "$BIN" dist out
chmod +x tools/*.sh tools/*/*.sh tests/*.sh "$BIN"/* 2>/dev/null
export PATH="$BIN:$PATH"
MISSING=""
ok() { printf '  ok       %-13s %s\n' "$1" "$2"; }
no() { printf '  MISSING  %-13s %s\n' "$1" "$2"; MISSING="$MISSING $1"; }

# The five Luau programs lie in tools/bin. One that is not there, or does not run on this machine, comes from its makers.
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) KIND=macos-aarch64 SELENE=macos LSP=macos ;;
  Darwin-*) KIND=macos-x86_64 SELENE=macos LSP=macos ;;
  *) KIND=linux-x86_64 SELENE=linux LSP=linux-x86_64 ;;
esac
program() {
  local name="$1" from="https://github.com/$2" box says
  if ! "$BIN/$name" --version >/dev/null 2>&1; then
    box="$(mktemp -d)"
    curl -fsSL -m 180 -o "$box/it.zip" "$from" && python3 -m zipfile -e "$box/it.zip" "$box/it" \
      && mv -f "$(find "$box/it" -type f -name "$name" | head -1)" "$BIN/$name" && chmod +x "$BIN/$name"
    rm -rf "$box"
    # programs for a Mac stay on that Mac, the ones in the repository are for Linux
    [ "$(uname -s)" = Darwin ] && git update-index --skip-worktree "tools/bin/$name" 2>/dev/null
  fi
  says="$("$BIN/$name" --version 2>/dev/null | head -1)"
  if [ -n "$says" ]; then ok "$name" "$says"; else no "$name" "fetch $from and put the program into tools/bin"; fi
}
echo "Programs for the game itself"
program lune "lune-org/lune/releases/download/v0.11.2/lune-0.11.2-$KIND.zip"
program rojo "rojo-rbx/rojo/releases/download/v7.8.1/rojo-7.8.1-$KIND.zip"
program luau-lsp "JohnnyMorganz/luau-lsp/releases/download/1.71.0/luau-lsp-$LSP.zip"
program stylua "JohnnyMorganz/StyLua/releases/download/v2.7.0/stylua-$KIND.zip"
program selene "Kampfkarren/selene/releases/download/0.33.0/selene-0.33.0-$SELENE.zip"
TYPES="$BIN/roblox.d.luau"
[ -s "$TYPES" ] || curl -fsSL -m 60 -o "$TYPES" "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.71.0/scripts/globalTypes.d.luau"
if [ -s "$TYPES" ]; then ok "Roblox types" "$(wc -l < "$TYPES" | tr -d ' ') lines"; else no "Roblox types" "needed by tools/check.sh, see TYPES in this script"; fi

# Pictures, films and sounds need these. The game and its tests do not.
echo "Programs for pictures, films and sounds"
root() { if [ "$(id -u)" = 0 ]; then "$@"; elif command -v sudo >/dev/null; then sudo -n "$@"; else return 1; fi; }
if ! command -v ffmpeg >/dev/null; then
  { command -v brew >/dev/null && brew install ffmpeg; } >/dev/null 2>&1 || root apt-get install -y ffmpeg >/dev/null 2>&1 \
    || { root apt-get update && root apt-get install -y ffmpeg; } >/dev/null 2>&1
fi
if command -v ffmpeg >/dev/null; then ok ffmpeg "$(ffmpeg -version | head -1 | cut -d' ' -f3)"; else no ffmpeg "install it with the machine's own package manager"; fi
python3 -c "import numpy, PIL" 2>/dev/null || python3 -m pip install -q numpy pillow >/dev/null 2>&1 || python3 -m pip install -q --break-system-packages numpy pillow >/dev/null 2>&1
if python3 -c "import numpy, PIL" 2>/dev/null; then ok "Python parts" "numpy, Pillow"; else no "Python parts" "python3 -m pip install numpy pillow"; fi
if command -v node >/dev/null; then ok node "$(node --version)"; else no node "version 18 or newer, from nodejs.org"; fi
# A real page has to come out of the browser, with 3D in it. The same places are searched as in tools/view/shoot.js
page() {
  node -e '
    let pw
    for (const p of ["playwright", "/opt/node-tools/node_modules/playwright", "playwright-core", "/opt/node-tools/node_modules/playwright-core"]) { try { pw = require(p); break } catch {} }
    if (!pw) process.exit(1);
    (async () => {
      const b = await pw.chromium.launch({ args: ["--use-angle=swiftshader", "--use-gl=angle", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"] })
      const tab = await b.newPage()
      const gl = await tab.evaluate(() => !!document.createElement("canvas").getContext("webgl2"))
      console.log(`Chromium ${b.version()}${gl ? ", draws 3D" : ""}`)
      await b.close()
      process.exit(gl ? 0 : 1)
    })().catch(() => process.exit(1))' 2>/dev/null
}
SAYS="$(cd tools && page)" || {
  (cd tools && npm install --no-audit --no-fund --silent && PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD= npx playwright install chromium) >/dev/null 2>&1
  SAYS="$(cd tools && page)"
}
if [ -n "$SAYS" ]; then ok browser "$SAYS"; else no browser "cd tools && npm install && npx playwright install --with-deps chromium"; fi

echo
if [ -z "$MISSING" ]; then
  rojo build default.project.json -o dist/game.rbxl >/dev/null && echo "Everything is here, and the game builds. Next: tools/check.sh, tools/test.sh, and docs/SETUP.md for the rest."
else
  echo "Still missing:$MISSING. docs/SETUP.md says what each of them is for."
  exit 1
fi
