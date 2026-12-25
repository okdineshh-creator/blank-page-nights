--!nocheck
-- What a new player sees, picture by picture: tests/first plays the start of the real game (server, phone side, screens),
-- and every few seconds the screens are written down. Only the screens, the world behind them is a plain backdrop.
--   tools/bin/lune run tools/ui/start -- phone 2.5 out/ui/start       writes out/ui/start-01.json and so on, for tools/ui/shoot.js
local process = require("@lune/process")

local args = { table.unpack(process.args) }
if args[1] == "--" then
	table.remove(args, 1)
end
local every, output = tonumber(args[2]) or 2.5, args[3] or "out/ui/start"
local real = require("./real")(args[1] or "phone")
local shots, last = 0, nil
real.each = function()
	last = last or real.sim.now
	if real.sim.now - last >= every then
		last = real.sim.now
		shots += 1
		real.shoot(string.format("%s-%02d.json", output, shots))
	end
end
real.load("tests/first.luau")
