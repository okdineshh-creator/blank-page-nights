#!/bin/bash
# tests/shipcheck.sh name name   plays tests in the shipped file itself (dist/ship.rbxl). Studio's camera in it has no screen
# size on this machine, so only the camera is taken out of the copy.
cd "$(dirname "$0")/.." || exit 1
rm -rf /tmp/shipcheck && mkdir -p /tmp/shipcheck/dist && cp -r src tests tools default.project.json .luaurc /tmp/shipcheck/ 2>/dev/null
cp dist/ship.rbxl /tmp/shipcheck/dist/game.rbxl
cd /tmp/shipcheck || exit 1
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
tools/bin/lune run nocam
for t in "$@"; do (timeout 170 tools/bin/lune run "tests/$t" >"$t.log" 2>&1; echo "$t: $(grep -v "^  OK\|^$" "$t.log" | tail -1 | cut -c1-160)") & done; wait
