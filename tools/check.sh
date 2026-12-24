#!/bin/bash
# Type-checks and lints every file. Usage: tools/check.sh [folder]
cd "$(dirname "$0")/.." || exit 1
BIN="$PWD/tools/bin"; [ -d "$BIN" ] && export PATH="$BIN:$PATH"
TYPES="$PWD/tools/bin/roblox.d.luau"; [ -f "$TYPES" ] || TYPES=/home/claude/johnnymorganz/luau-lsp/scripts/globalTypes.d.luau
rojo sourcemap default.project.json -o sourcemap.json >/dev/null || exit 1
luau-lsp analyze --definitions="$TYPES" --sourcemap=sourcemap.json --base-luaurc=.luaurc "${1:-src}" 2>&1 | grep -v -E '^\[(INFO|WARN)\]' | sed "s#$PWD/##; s# \[game[^]]*\]##"
if [ "${PIPESTATUS[0]}" -eq 0 ]; then echo "check passed"; else echo "check found problems"; exit 1; fi
