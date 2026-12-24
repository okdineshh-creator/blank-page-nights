--!strict
-- Area 4. A harbour on a sea so salty that it holds you up: tall merchant houses, moored boats, a white stair of salt with a
-- lighthouse on top, and a fleet that hangs from the sky on chains.
local Kit = require(script.Parent.Kit)
local Props = require(script.Parent.Props)
local Stage = require(script.Parent.Stage)
type W = Kit.Kit

local sin, cos = math.sin, math.cos

local function colours(w: W)
	w:palette(Props.palette)
	w:palette(Stage.palette)
	w:palette({
		sea = "2FA0B4 ground", seaDeep = "1F7C98 ground", wave = "8FE0DE path", foam = "F2FFFB path", waveLine = "1D6F8C water",
		deckA = "D8AE78 path", deckB = "B98856 path", deckLight = "EBCB98 path", deckLine = "7A4E34 path", bark = "7A4E34 wood", rope = "E9D6A6 cloth",
		salt = "FBF8F4 rock", saltWarm = "F6E4DA rock", saltShade = "D6DCEB rock", quay = "D3C3A4 rock", quayTop = "EADFC4 rock",
		panA = "5FD0C8 path", panB = "F2A9A0 path", panC = "8FDCE8 path", fall = "9FE6EC path",
		wallCream = "FFF1D8 wall", wallApricot = "F7BE96 wall", wallFoam = "BFE3DC wall", wallSun = "F6D27A wall", wallRose = "F2A79C wall",
		roofSea = "2A6C92 roof", roofCoral = "D7553F roof", roofTeal = "1E8C86 roof", roofGold = "E2A33C roof",
		hullRed = "A84B38 roof", hullBlue = "2B5C84 roof", hullTeal = "207A78 roof", hullCream = "EADBB8 roof",
		sail = "FFF6E2 cloth", sailRed = "E4573F cloth", sailBlue = "2D7FA6 cloth", sailGold = "F4B942 cloth",
		chain = "5B5670 trim", pine = "4E9A62 leaf", pineLight = "76BD72 leaf", fishA = "FF8A5C leaf", fishB = "FFD25C leaf", gull = "FFFFFF leaf", gullWing = "D9E4F0 leaf",
		beam = "FFF0B8 light neon",
		cutMid = "9CCBD8 sky2", cutFar = "C6E2EA sky2", snow = "FFFFFF sky2", cloudEdge = "A9CFDD trim", ribbon = "D2453F cloth",
	})
end

local WALLS = { "wallCream", "wallApricot", "wallFoam", "wallSun", "wallRose" }
local ROOFS = { "roofSea", "roofCoral", "roofTeal", "roofGold" }
local HULLS = { "hullRed", "hullBlue", "hullTeal", "hullCream" }
local SAILS = { "sail", "sailRed", "sailGold", "sailBlue" }

-- ───────────── ships ─────────────
-- a fat merchant ship, long studs from end to end, bow toward -z. masts 1 or 2
local function ship(w: W, long: number, hull: string, sail: string, masts: number)
	local s = long / 20
	w:box(6 * s, 3.4 * s, 10 * s, 0, 1.7 * s, 0, hull)
	w:wedge(6 * s, 3.4 * s, 5 * s, 0, 0, -7.5 * s, hull, { r = { 0, 0, 180 } })
	w:box(6 * s, 5.6 * s, 4.4 * s, 0, 2.8 * s, 7 * s, hull)
	w:box(6.4 * s, 0.6 * s, 19.6 * s, 0, 3.4 * s, -0.4 * s, "gold")
	w:box(5.2 * s, 0.4 * s, 14 * s, 0, 3.6 * s, -2.6 * s, "deckA", { shade = false })
	w:box(6.3 * s, 0.9 * s, 10.4 * s, 0, 1.9 * s, 0, "hullCream", { shade = false })
	w:box(6.6 * s, 0.6 * s, 4.8 * s, 0, 5.8 * s, 7 * s, "gold")
	w:box(4.4 * s, 1.3 * s, 0.4 * s, 0, 4.2 * s, 9.2 * s, "glow")
	w:bar(0, 3.6 * s, -9 * s, 0, 6.4 * s, -14 * s, 0.5 * s, "bark", nil, true)
	for i = 1, masts do
		local z, high = if masts == 1 then -1 * s else (i * 6.4 - 10.4) * s, (15 - i * 1.6) * s
		w:post(0.6 * s, high, 0, 3.4 * s, z, "bark")
		w:ball(0.9 * s, 0.9 * s, 0.9 * s, 0, 3.4 * s + high, z, "gold")
		w:put(0, 2.4 * s + high, z - 0.5 * s, 0, function()
			w:box(8.4 * s, 0.4 * s, 0.4 * s, 0, 0, 0, "bark")
			for k = 1, 2 do
				w:moving("cloth", k, 3.6, function()
					w:box((7 + k * 0.7) * s, 4.4 * s, 0.24 * s, 0, (2 - k * 4.4) * s, 0, sail)
					if k == 1 then
						w:box(2.6 * s, 2.6 * s, 0.3 * s, 0, -3.8 * s, -0.04 * s, "gold", { r = { 0, 0, 45 }, shade = false })
					end
				end, 4.4 * s, w:tempo())
			end
		end)
	end
end

-- a small boat at its mooring
local function moored(w: W, long: number, i: number)
	w:moving("bob", 0.35, 3.4, function()
		local s = long / 10
		local hull = HULLS[i % 4 + 1]
		w:box(3.4 * s, 1.5 * s, 5.4 * s, 0, 0.4 * s, 0, hull)
		w:wedge(3.4 * s, 1.5 * s, 2.6 * s, 0, -0.35 * s, -4 * s, hull, { r = { 0, 0, 180 } })
		w:box(3.7 * s, 0.4 * s, 8.2 * s, 0, 1.2 * s, -1.2 * s, "gold")
		w:box(2.8 * s, 0.3 * s, 7 * s, 0, 1.4 * s, -0.8 * s, "deckLight", { shade = false })
		w:post(0.4 * s, 9 * s, 0, 1 * s, -0.8 * s, "bark")
		-- a three cornered sail
		w:wedge(0.2 * s, 7 * s, 3.8 * s, 0, 2.2 * s, -2.8 * s, SAILS[i % 4 + 1])
		w:wedge(0.2 * s, 5.6 * s, 2.8 * s, 0, 2.2 * s, 0.8 * s, "sail", { r = { 0, 180, 0 } })
		w:box(1.8 * s, 0.6 * s, 0.1 * s, 0.9 * s, 9.6 * s, -0.8 * s, "sailRed", { shade = false })
	end)
end

-- ───────────── small things of the harbour ─────────────
-- a gull that sits until somebody comes near
local function gull(w: W, x: number, y: number, z: number, s: number)
	w:object(x, y, z, w:rand(360), function()
		w:moving("flee", 15, 8, function()
			w:box(0.9 * s, 0.9 * s, 1.9 * s, 0, 0.8 * s, 0, "gull")
			w:ball(0.9 * s, 0.9 * s, 0.9 * s, 0, 1.6 * s, -0.9 * s, "gull")
			w:box(0.24 * s, 0.24 * s, 0.7 * s, 0, 1.5 * s, -1.5 * s, "roofGold")
		end, 0, 0)
		for i = 1, 2 do
			w:moving("flee", 15, 8, function()
				local side = if i == 1 then -1 else 1
				w:box(2.1 * s, 0.16 * s, 1.1 * s, side * 1.3 * s, 1.1 * s, 0.1 * s, "gullWing", { r = { 0, 0, side * -14 } })
			end, i, 0)
		end
	end)
end

-- a fish that leaps out of the water, dives, and comes round again
local function leaper(w: W, x: number, z: number, turn: number, s: number, color: string)
	w:object(x, 0, z, turn, function()
		local lap: { { number } } = {}
		for i = 0, 6 do
			local a = math.pi * i / 6
			lap[i + 1] = { 0, sin(a) * 6 * s - 1.4, cos(a) * 5 * s }
		end
		lap[8], lap[9] = { 0, -8, -9 * s }, { 0, -8, 9 * s }
		w:path(lap, 15, function()
			w:box(0.9 * s, 1.2 * s, 2.2 * s, 0, 0, 0, color)
			w:wedge(0.88 * s, 1.18 * s, 1 * s, 0, -0.59 * s, -1.6 * s, color)
			w:wedge(0.3 * s, 1.5 * s, 1.2 * s, 0, -0.75 * s, 1.6 * s, "gold")
			w:box(1 * s, 0.4 * s, 1.6 * s, 0, -0.45 * s, 0, "sail", { shade = false })
		end, 0)
	end)
end

local function barrel(w: W, x: number, z: number, h: number)
	w:post(h * 0.78, h, x, 0, z, "deckB")
	w:post(h * 0.84, h * 0.14, x, h * 0.2, z, "chain")
	w:post(h * 0.84, h * 0.14, x, h * 0.66, z, "chain")
end

-- white and red poles to tie boats to, with a lantern
local function poles(w: W, h: number)
	for i = 0, 2 do
		local x, z, tall = sin(i * 2.1) * h * 0.12, cos(i * 2.1) * h * 0.12, h * (0.62 - i * 0.09)
		w:post(h * 0.045, tall, x, -1, z, "salt")
		w:fine(function()
			for k = 1, 3 do
				w:post(h * 0.05, tall * 0.13, x, tall * (k * 0.26 - 0.1), z, if i == 1 then "sailBlue" else "sailRed", { shade = false })
			end
		end)
		w:ball(h * 0.075, h * 0.075, h * 0.075, x, tall - 1, z, "gold")
	end
	w:put(0, h * 0.5, h * 0.12, 0, function()
		w:bar(0, 0, 0, 0, 0, h * 0.13, 0.24, "bark")
		w:put(0, 0, h * 0.13, 0, function()
			w:moving("sway", 8, 2.8, function()
				Props.lantern(w, 1.8)
			end)
		end)
	end)
end

local function rocks(w: W, h: number)
	w:on(h * 0.34, h * 0.5, h * 0.3, 0, -1, 0, "salt", { r = { 4, 20, -5 } })
	w:on(h * 0.26, h * 0.34, h * 0.28, h * 0.2, -1, h * 0.05, "saltWarm", { r = { -6, 50, 4 } })
	w:on(h * 0.24, h * 0.22, h * 0.22, -h * 0.19, -1, -h * 0.08, "saltShade", { r = { 5, 75, 6 } })
	w:post(h * 0.8, 0.4, 0, -0.62, 0, "foam", { shade = false })
end

-- a pine as wide as an umbrella
local function pine(w: W, h: number)
	w:post(h * 0.5, 1.6, 0, -1, 0, "quay")
	w:bar(0, 0, 0, h * 0.07, h * 0.64, 0, h * 0.055, "bark", nil, true)
	w:put(h * 0.07, h * 0.56, 0, 0, function()
		w:moving("leaf", 2.8, 4.2, function()
			w:cyl(h * 0.68, h * 0.13, 0, h * 0.12, 0, "pine")
			w:cyl(h * 0.48, h * 0.12, h * 0.03, h * 0.23, 0, "pineLight")
			w:cyl(h * 0.32, h * 0.1, -h * 0.24, h * 0.02, h * 0.08, "pine", { tint = -0.08 })
		end, 0, w:tempo())
	end)
end

local function lighthouse(w: W, h: number, beam: number?)
	w:post(h * 0.36, h * 0.07, 0, 0, 0, "quay")
	for i = 0, 5 do
		w:post(h * (0.26 - i * 0.022), h * 0.115, 0, h * (0.07 + i * 0.115), 0, if i % 2 == 0 then "salt" else "roofCoral")
	end
	w:post(h * 0.22, h * 0.025, 0, h * 0.76, 0, "gold")
	w:post(h * 0.1, h * 0.1, 0, h * 0.785, 0, "beam")
	w:post(h * 0.17, h * 0.02, 0, h * 0.885, 0, "gold")
	w:spire(h * 0.17, h * 0.11, h * 0.17, 0, h * 0.9, 0, "roofCoral")
	if beam then
		w:put(0, h * 0.835, 0, 0, function()
			w:moving("spin", 1, 11, function()
				for side = -1, 1, 2 do
					w:box(beam, h * 0.03, h * 0.05, side * (beam / 2 + h * 0.05), 0, 0, "beam", { a = 0.42, shade = false })
				end
			end, 0, 0)
		end)
	end
end

-- ───────────── ground ─────────────
-- an eight pointed star, one half of every point light and one dark
local function compass(w: W, r: number, y: number)
	for k = 0, 7 do
		w:put(0, y + (if k % 2 == 0 then 0.03 else 0), 0, k * 45, function()
			local long, half = if k % 2 == 0 then r else r * 0.66, r * 0.17
			for side = -1, 1, 2 do
				w:wedge(0.3, half, long, side * half / 2, -half / 2, -long / 2, if side < 0 then "ribbonEdge" else (if k % 2 == 0 then "roofCoral" else "roofSea"), { r = { 0, 0, -90 * side }, shade = false })
			end
		end)
	end
	w:cyl(r * 0.3, 0.3, 0, y + 0.06, 0, "gold", { shade = false })
end

local function ground(w: W)
	Stage.ground(w, "sea", "seaDeep", function(i)
		w:box(w:rand(12, 22), 0.4, 0.5, w:rand(-14, 14), -0.73, w:rand(-22, 22), "waveLine", { r = { 0, w:rand(-8, 8), 0 }, shade = false })
		w:fine(function()
			for k = 1, 3 do
				local x, z = w:rand(-20, 20), w:rand(-20, 20)
				w:box(w:rand(7, 14), 0.4, 0.7, x, -0.72, z, if k == 1 then "foam" else "wave", { r = { 0, w:rand(-10, 10), 0 }, shade = false })
			end
		end)
	end, 0.24)
	Stage.road(w, "deckB")
	Stage.circles(w, { line = "deckLine", rim = "deckB", floor = "deckA", inner = "deckLight", disc = "roofTeal", discEdge = "ribbonEdge", spokes = 18 }, function(i)
		w:post(1.6, 3.4, 0, -0.4, 0, "bark")
		w:post(2, 0.5, 0, 1.5, 0, "rope")
		if i % 2 == 0 then
			w:ball(1.7, 1.7, 1.7, 0, 3.7, 0, "lamp")
		else
			w:post(2, 0.5, 0, 3, 0, "gold")
		end
	end, function()
		compass(w, 10.4, 0.02)
	end)
	-- the arrival deck
	w:alwaysColour(function()
		w:object(0, 0, 62, 0, function()
			w:cyl(76, 0.6, 0, -0.42, 0, "deckLine", { shade = false })
			w:cyl(74, 0.6, 0, -0.37, 0, "deckB", { shade = false })
			w:cyl(56, 0.6, 0, -0.33, 0, "deckLine", { shade = false })
			w:cyl(54.6, 0.6, 0, -0.29, 0, "deckA", { shade = false })
			w:around(24, 27, function()
				w:box(0.5, 0.5, 20, 0, -0.2, 0, "deckLine", { shade = false })
			end)
			w:cyl(31, 0.5, 0, -0.16, 0, "ribbonEdge", { shade = false })
			w:cyl(29.6, 0.5, 0, -0.12, 0, "roofTeal", { shade = false })
			compass(w, 14, 0.06)
			w:around(12, 36, function(i)
				w:post(1.4, 3, 0, -0.4, 0, "bark")
				w:post(1.8, 0.5, 0, 1.4, 0, "rope")
				w:post(1.8, 0.4, 0, 2.6, 0, if i % 2 == 0 then "gold" else "roofCoral")
			end, 15, 375)
		end)
	end)
	-- foam that comes and goes
	for i, f in { { 62, -22 }, { -62, -40 }, { 58, -90 }, { -58, -92 }, { 84, -128 }, { -86, -126 }, { 62, -152 }, { -64, -200 }, { 150, -110 }, { -150, -112 }, { 172, -40 }, { -170, -30 }, { 30, 112 }, { -30, 108 }, { 52, 44 }, { -52, 60 } } do
		w:object(f[1], -0.32, f[2], w:rand(-12, 12), function()
			w:fine(function()
				w:moving("drift", 4, 9 + i % 5, function()
					w:box(9, 0.3, 1, 0, 0, 0, "foam", { shade = false })
					w:box(5, 0.3, 0.8, 3, 0, 2, "foam", { shade = false })
				end, 0.05)
			end)
		end)
	end
end

-- ───────────── houses ─────────────
-- a tall house with steps on its gable, a striped awning and a crate that goes up and down
local function merchant(w: W, h: number, i: number)
	local wall, roof = WALLS[i % #WALLS + 1], w:pick(ROOFS)
	local sx, sz, tall = w:rand(9.6, 11.6), 10, h + 5
	w:on(sx + 5, 1.8, sz + 7, 0, -1.2, -0.6, "quay")
	w:on(sx + 5.6, 0.5, sz + 7.6, 0, 0.4, -0.6, "quayTop")
	w:put(0, 0.9, 0, 0, function()
		w:on(sx, tall, sz, 0, 0, 0, wall)
		w:put(0, tall, 0, 90, function()
			w:gable(sz - 0.4, sx * 0.7, sx + 1.2, 0, 0, 0, roof)
		end)
		for k = 0, 3 do
			w:on((sx + 1.6) * (1 - k * 0.24), sx * 0.21, 1.2, 0, tall - 0.2 + k * sx * 0.21, -sz / 2 + 0.3, if k % 2 == 0 then "quayTop" else wall)
		end
		w:ball(1.4, 1.4, 1.4, 0, tall + sx * 0.84 + 0.4, -sz / 2 + 0.3, "gold")
		local rows = if h > 13 then 3 else 2
		for r = 1, rows do
			Props.window(w, 0, 6.4 + (r - 0.5) * (tall - 6.4) / rows, -sz / 2, 1.9, math.min(3.2, (tall - 6.4) / rows * 0.55), if r == rows then 2 else 3)
			w:on(sx + 0.5, 0.5, sz + 0.5, 0, 6 + (r - 1) * (tall - 6.4) / rows, 0, "quayTop")
		end
		-- the first four are seen from behind when somebody arrives
		if i <= 4 then
			w:put(0, 0, 0, 180, function()
				for r = 1, 2 do
					Props.window(w, 0, 5 + r * tall * 0.27, -sz / 2, 1.9, 2.8, 3)
				end
			end)
		end
		w:on(3, 4.6, 0.4, -sx * 0.22, 0, -sz / 2, "timber")
		w:on(2.2, 4.1, 0.5, -sx * 0.22, 0, -sz / 2 - 0.05, roof)
		-- the awning
		w:put(sx * 0.2, 5.4, -sz / 2, 0, function()
			w:box(4.8, 0.2, 3.4, 0, -0.6, -1.5, "sailRed", { r = { 20, 0, 0 } })
			w:fine(function()
				w:box(1.6, 0.24, 3.44, 0, -0.6, -1.5, "sail", { r = { 20, 0, 0 } })
				w:put(0, -1.2, -3.1, 0, function()
					w:moving("cloth", 1, 1.8, function()
						w:box(4.8, 0.8, 0.12, 0, -0.35, 0, "sailRed", { shade = false })
					end, 1, w:tempo())
				end)
			end)
		end)
		if i % 2 == 0 then
			-- the hoist
			w:bar(0, tall + 0.6, -sz / 2, 0, tall + 0.6, -sz / 2 - 4, 0.6, "timber")
			w:put(0, tall * 0.56, -sz / 2 - 3.6, 0, function()
				w:moving("bob", tall * 0.24, 9, function()
					w:post(0.16, tall * 0.42, 0, 1, 0, "rope", { shade = false })
					w:box(2, 1.8, 2, 0, 0, 0, "deckA")
					w:box(2.1, 0.3, 2.1, 0, 0, 0, "chain")
				end, 0, w:tempo())
			end)
		else
			w:put(sx * 0.5 - 0.4, tall * 0.8, -sz / 2 - 0.4, 0, function()
				Props.banner(w, 2.2, 6.4, w:pick(SAILS), "gold")
			end)
		end
	end)
	w:fine(function()
		barrel(w, sx * 0.5 + 1.2, -sz / 2 - 1.2, 2.2)
		w:on(2, 2, 2, sx * 0.5 + 1, 0.9, 1.6, "deckA", { r = { 0, 16, 0 } })
	end)
end

-- a crane worked by somebody who walks in a wheel
local function crane(w: W, side: number)
	w:object(side * 58, 0, -117, side * -90, function()
		w:post(9, 1.6, 0, -0.8, 0, "quay")
		w:on(5, 13, 5, 0, 0.6, 0, "deckB")
		w:on(6, 0.8, 6, 0, 13.4, 0, "gold")
		w:spire(6.4, 5, 6.4, 0, 14.2, 0, "roofSea")
		w:bar(0, 12, 0, 0, 24, -12, 1.1, "bark")
		w:bar(0, 15, 1, 0, 24, -12, 0.3, "rope")
		w:put(3.4, 6.6, 0, 0, function()
			w:put(0, 0, 0, 0, function()
				w:moving("spin", 1, 10, function()
					w:put(0, 0, 0, 0, function()
						w:ring(10, 4.4, 0.5, 2, -1, "bark", { shade = false })
						for k = 0, 2 do
							w:box(0.4, 0.5, 9, 0, 0, 0, "rope", { r = { 0, k * 60, 0 }, shade = false })
						end
					end)
				end, 0, 0.3)
			end, 0, 90)
		end)
		w:put(0, 13, -12, 0, function()
			w:moving("bob", 4.6, 11, function()
				w:post(0.2, 9, 0, 1, 0, "rope")
				w:box(3, 2.6, 3, 0, 0, 0, "deckA")
				w:box(3.1, 0.4, 3.1, 0, 0.5, 0, "chain")
				w:box(3.1, 0.4, 3.1, 0, -0.6, 0, "chain")
			end, 0, 0.1)
		end)
	end)
end

local function town(w: W)
	Stage.houses(w, function(h, i)
		merchant(w, h, i)
	end)
	crane(w, 1)
	crane(w, -1)
	for i, p in { { 34, -7, 20 }, { -34, -7, 20 }, { 62, -160, 24 }, { -58, -150, 24 }, { 106, -120, 26 }, { -106, -120, 26 } } do
		w:object(p[1], 0, p[2], 0, function()
			w:post(3, 1.4, 0, -0.8, 0, "quay")
			Props.pennant(w, p[3], 11, SAILS[i % 4 + 1], if i % 4 == 0 then "sailRed" else "sail")
		end)
	end
	-- flags of all colours over the road
	for _, z in { -7, -118 } do
		w:object(0, 0, z, 0, function()
			for side = -1, 1, 2 do
				w:post(1, 24, side * 25, -1, 0, "bark")
				w:ball(1.8, 1.8, 1.8, side * 25, 23.4, 0, "gold")
			end
			Props.flags(w, -25, 22.5, 0, 25, 22.5, 0, 3.4, 13, { "sailRed", "sail", "sailGold", "sailBlue", "roofTeal" })
		end)
	end
end

-- ───────────── the sea around ─────────────
-- a cliff of salt with water that never stops falling
local function cliff(w: W, h: number, i: number)
	local wide = h * 0.62
	for k = 0, 4 do
		w:on(wide * (1 - k * 0.15), h * 0.24, wide * (0.8 - k * 0.12), (k % 2 - 0.5) * wide * 0.1, k * h * 0.2 - 2, k * wide * 0.05, ({ "salt", "saltWarm", "saltShade" })[(k + i) % 3 + 1], { r = { 0, (k * 37 + i * 11) % 9 - 4, 0 }, shade = k < 3 })
	end
	if i % 2 == 1 then
		local z = -wide * 0.42
		w:box(h * 0.11, h * 0.92, 0.8, h * 0.06, h * 0.45, z, "fall", { r = { -4, 0, 0 } })
		w:path({ { h * 0.06, h * 0.9, z + 2.2 }, { h * 0.06, 0, z - 1 }, { h * 0.06, -2, z + 12 }, { h * 0.06, h * 0.9, z + 12 } }, 22, function()
			w:box(h * 0.07, 0.8, h * 0.09, 0, 0, 0, "foam", { shade = false })
			w:box(h * 0.04, 0.8, h * 0.07, h * 0.02, 0, h * 0.16, "foam", { shade = false })
		end, 0)
		w:post(h * 0.26, 0.8, h * 0.06, -0.7, z - 2, "foam", { shade = false })
	else
		for k = 1, 2 do
			w:put((k - 1.5) * wide * 0.5, h * (0.2 * k + 0.02), -wide * 0.3, 0, function()
				Props.farHouse(w, h * 0.1, h * 0.11, h * 0.1, w:pick(WALLS), w:pick(ROOFS))
			end)
		end
	end
end

local function sea(w: W)
	Stage.trees(w, function(h, i)
		local kind = i % 5
		if kind == 0 or kind == 3 then
			moored(w, h * 0.55, i)
		elseif kind == 1 then
			poles(w, h * 0.9)
		elseif kind == 2 then
			rocks(w, h * 0.6)
		else
			pine(w, h)
		end
	end)
	Stage.giants(w, function(h, i)
		cliff(w, h, i)
	end)
	Stage.yard(w, function(h, i)
		if i % 3 == 0 then
			pine(w, h * 0.8)
		elseif i % 3 == 1 then
			moored(w, h * 0.5, i)
		else
			rocks(w, h * 0.8)
		end
	end)
	for i, g in { { 26, 3.4, -12 }, { -40, 2, -112 }, { 62, 3, -36 }, { -61, 2.6, -74 }, { 88, 2.5, -112 }, { 57, 2.6, -190 }, { -57, 2.6, -190 }, { 170, 2.5, -70 }, { -160, 2.5, -110 } } do
		w:object(g[1], 0, g[3], 0, function()
			w:post(1.8, g[2], 0, -0.4, 0, "bark")
			w:post(2.1, 0.4, 0, g[2] - 0.7, 0, "rope")
		end)
		gull(w, g[1], g[2] - 0.4, g[3], 1 + i % 3 * 0.12)
	end
	for i, f in { { 60, -28, 20 }, { -60, -56, 200 }, { 70, -140, 110 }, { -74, -152, 60 }, { 150, -118, 90 }, { -140, -114, 270 }, { 60, -214, 10 }, { 172, -20, 170 } } do
		leaper(w, f[1], f[2], f[3], 0.9 + i % 3 * 0.25, if i % 2 == 0 then "fishA" else "fishB")
	end
	w:alwaysColour(function()
		leaper(w, 47, 64, 0, 1.1, "fishA")
		leaper(w, -46, 74, 180, 0.9, "fishB")
		gull(w, 24, 2.4, 35, 1)
		gull(w, -33, 2.4, 47, 1.1)
		w:object(27, 0, 62, Kit.facing(27, 62, 0, 62), function()
			Props.stall(w, "roofSea", "sail", { "fishA", "fishB", "saltShade" })
		end)
		for _, b in { { -29, 80 }, { -31.4, 78 }, { 20, 90 } } do
			w:object(b[1], 0, b[2], 0, function()
				barrel(w, 0, 0, 2.4)
			end)
		end
		for i, p in { { -30, 28 }, { 31, 27 } } do
			w:object(p[1], 0, p[2], 0, function()
				w:post(3, 1.4, 0, -0.8, 0, "quay")
				Props.pennant(w, 22, 11, if i == 1 then "sailRed" else "sailBlue", "sail")
			end)
		end
	end)
	-- the joke: the one ship that is not on its chain
	w:object(-30, 0, -118, 24, function()
		w:post(6, 1.2, 0, -0.6, 0, "quay")
		w:put(0, 90, 0, 0, function()
			w:moving("swing", 0.9, 5, function()
				for k = 0, 9 do
					w:box(if k % 2 == 0 then 1.5 else 0.6, 6, if k % 2 == 0 then 0.6 else 1.5, 0, -4 - k * 8, 0, "chain")
				end
				w:box(2.6, 0.7, 0.9, 0, -82.6, 0, "gold")
				w:box(0.7, 2.4, 0.9, 1.2, -81.6, 0, "gold")
			end)
		end)
		w:post(0.5, 4.4, 4.4, 0, 0, "bark")
		w:box(6.4, 2.2, 0.4, 4.4, 4.2, 0, "deckLight")
		w:sign(6, 1.9, 4.4, 4.2, -0.3, "Gone fishing", "ink", "label")
	end)
end

-- ───────────── the Salt Stair and the Hanging Fleet ─────────────
local function saltStair(w: W)
	w:object(0, 0, -300, 180, function()
		w:colourLast()
		local steps = 9
		for k = 1, steps do
			local wide, front = 262 - k * 20, -58 + k * 13
			local deep = 150 - k * 13
			local y = (k - 1) * 10 - 2
			w:on(wide, 10, deep, 0, y, front + deep / 2, ({ "salt", "saltWarm", "saltShade" })[k % 3 + 1], { shade = false })
			w:on(wide + 2, 1.2, 3, 0, y + 9, front, "salt", { shade = false })
			-- the ribbon climbs too
			w:on(20, 10.2, 2, 0, y, front - 0.8, "ribbonEdge", { shade = false })
			w:on(16, 10.4, 2, 0, y, front - 1.2, "ribbon", { shade = false })
			w:on(16, 0.5, 13, 0, y + 10, front + 6.5, "ribbon", { shade = false })
			for side = -1, 1, 2 do
				-- pools of drying salt, each its own colour, one spills into the next
				local x = side * (wide * 0.2 + k % 3 * 7)
				w:on(wide * 0.17, 0.6, 9, x, y + 10, front + 6.4, ({ "panA", "panB", "panC" })[(k + (side + 1) // 2) % 3 + 1], { shade = false })
				if k % 2 == 1 then
					w:box(5, 11, 0.8, x, y + 5, front - 0.9, "fall", { shade = false })
				end
				w:put(side * (wide * 0.4 - k % 2 * 6), y + 10, front + 7, side * 6, function()
					Props.farHouse(w, 9 + k % 3, 8 + k % 4 * 2, 9, WALLS[(k + side) % #WALLS + 1], ROOFS[(k * 2 + side) % #ROOFS + 1])
				end)
			end
		end
		w:put(0, 88, 62, 0, function()
			lighthouse(w, 84, 120)
		end)
	end)
end

local FLEET = { { -128, 74, -206, 46, 38 }, { 134, 88, -232, 52, -30 }, { -66, 118, -330, 60, 60 }, { 84, 134, -372, 64, -52 }, { 226, 82, -120, 50, 20 }, { -232, 96, -96, 56, -16 } }
local function fleet(w: W)
	for i, f in FLEET do
		w:object(f[1], f[2], f[3], f[5], function()
			w:colourLast()
			-- it hangs from far above, so it swings very slowly
			w:put(0, 170, 0, 0, function()
				w:moving("swing", 0.9 + i % 3 * 0.3, 9 + i, function()
					w:put(0, -170, 0, 0, function()
						ship(w, f[4], HULLS[i % 4 + 1], SAILS[i % 4 + 1], 2)
						for side = -1, 1, 2 do
							w:bar(0, f[4] * 0.2, side * f[4] * 0.34, 0, f[4] * 0.95, 0, 1.2, "chain")
						end
						for k = 0, 8 do
							w:box(if k % 2 == 0 then 3.4 else 1.4, 13, if k % 2 == 0 then 1.4 else 3.4, 0, f[4] * 0.95 + 6 + k * 15, 0, "chain")
						end
						w:box(1.4, 220, 1.4, 0, f[4] * 0.95 + 240, 0, "chain")
					end)
				end)
			end)
		end)
	end
end

-- ───────────── the barrier ─────────────
local function gate(w: W)
	Stage.gate(w, "Saltstair Harbor", function(side)
		lighthouse(w, 44)
		for face = 0, 1 do
			w:put(0, 28, 0, face * 180, function()
				w:put(0, 0, -5.4, 0, function()
					Props.banner(w, 3.6, 11, if side < 0 then "sailRed" else "sailBlue", "gold", function()
						w:cyl(1.9, 0.4, 0, 0, -0.1, "gold", { r = { 90, 0, 0 } })
						w:box(0.5, 3.4, 0.5, 0, -1, -0.1, "gold")
					end)
				end)
			end)
		end
		w:light(0, 10, 8, "lamp", 30, 1)
	end, "bark", "gold", "ink")
	Stage.barrier(w, 4, 5, "beam", function(pw, ph, i)
		-- planks from old ships
		w:box(pw - 0.2, ph - 0.4, 1.8, 0, 0, w:rand(-0.3, 0.3), HULLS[(i * 3) % 4 + 1], { r = { 0, 0, w:rand(-1.2, 1.2) }, solid = true })
		w:box(pw - 1, ph * 0.3, 0.5, 0, ph * 0.16, -1, "deckB", { r = { 0, 0, w:rand(-1.5, 1.5) } })
		for side = -1, 1, 2 do
			w:box(0.9, ph - 0.7, 0.6, side * (pw / 2 - 1.2), 0, -1.1, "bark")
			w:cyl(0.8, 0.5, side * (pw / 2 - 1.2), 0, -1.5, "gold", { r = { 90, 0, 0 } })
		end
	end, function()
		-- a ship's wheel, chained
		for _, a in { 32, 148 } do
			for k = -5, 5 do
				w:box(if k % 2 == 0 then 1.9 else 0.8, 4.4, 0.8, cos(math.rad(a)) * k * 3.8, sin(math.rad(a)) * k * 3.8, 0.4, "chain", { r = { 0, 0, a - 90 } })
			end
		end
		w:put(0, 0, -0.6, 0, function()
			w:put(0, 0, 0, 0, function()
				w:ring(12, 7.4, 1.7, 1.4, -0.7, "deckA")
				w:ring(12, 6.6, 0.5, 1.7, -0.85, "gold")
			end, 90)
			for k = 0, 3 do
				w:box(0.9, 21, 0.9, 0, 0, 0, "bark", { r = { 0, 0, k * 45 } })
			end
			w:cyl(5, 1.8, 0, 0, -0.2, "gold", { r = { 90, 0, 0 } })
			w:cyl(3, 1.9, 0, 0, -0.4, "roofCoral", { r = { 90, 0, 0 } })
		end)
	end)
end

return function(w: W)
	colours(w)
	ground(w)
	town(w)
	sea(w)
	saltStair(w)
	gate(w)
	Stage.home(w, 30, 84)
	Stage.sky(w, {
		base = "seaDeep", hills = false, extra = function()
			fleet(w)
		end,
	})
	Stage.birds(w, "gull")
	Stage.marks(w)
end
