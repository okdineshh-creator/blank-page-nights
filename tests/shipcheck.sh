#!/bin/bash
# tests/shipcheck.sh name name   plays tests in the shipped file itself (dist/ship.rbxl). Studio's camera in it has no screen
# size on this machine, so only the camera is taken out of the copy.
set -eu
cd "$(dirname "$0")/.."
[ "$#" -gt 0 ] || { echo "Give at least one test name"; exit 1; }
for t in "$@"; do
  [[ "$t" =~ ^[a-zA-Z0-9_-]+$ && -f "tests/$t.luau" ]] || { echo "Unknown test: $t"; exit 1; }
done
LUNE="$PWD/tools/bin/lune"
mkdir -p out
BOX="$(mktemp -d out/shipcheck.XXXXXXXX)"
echo "Logs in $BOX"
mkdir -p "$BOX/dist" "$BOX/tools"
cp -R src tests default.project.json .luaurc "$BOX/"
cp -R tools/lune tools/world "$BOX/tools/"
cp "${PLACE_FILE:-dist/ship.rbxl}" "$BOX/dist/game.rbxl"
cd "$BOX"
cat > nocam.luau <<'X'
--!nocheck
local fs, roblox = require("@lune/fs"), require("@lune/roblox")
local place = roblox.deserializePlace(fs.readFile("dist/game.rbxl"))
local n = 0
for _, d in place:GetService("Workspace"):GetDescendants() do
	if d.ClassName == "Camera" then
		d:Destroy()
		n += 1
	end
end
fs.writeFile("dist/game.rbxl", roblox.serializePlace(place))
print("cameras taken out", n)
X
"$LUNE" run nocam
for t in "$@"; do
  (
    result=0
    timeout "${TEST_TIMEOUT:-170}" "$LUNE" run "tests/$t" >"$t.log" 2>&1 || result=$?
    echo "$result" >"$t.code"
    echo "$t: $(grep -vE '^  OK|^$' "$t.log" | tail -1 | cut -c1-160)"
  ) &
  if [ "$(jobs -rp | wc -l)" -ge 4 ]; then
    if (( BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 3) )); then
      wait -n
    else
      wait
    fi
  fi
done
wait
bad=""
for t in "$@"; do
  [ "$(cat "$t.code")" = 0 ] || bad="$bad $t"
done
[ -z "$bad" ] || { echo "FAILED:$bad (see $BOX)"; exit 1; }
echo "all passed"
