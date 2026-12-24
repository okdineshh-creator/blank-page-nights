--!strict
-- Area 3. A canyon of black rock where glass is made: rivers of solid molten glass, domed workshops, trees of blown glass,
-- and a kiln as big as a mountain with a crucible that never stops pouring.
local Kit = require(script.Parent.Kit)
local Props = require(script.Parent.Props)
local Stage = require(script.Parent.Stage)
type W = Kit.Kit

local sin, cos = math.sin, math.cos

local function colours(w: W)
	w:palette(Props.palette)
	w:palette(Stage.palette)
	w:palette({
		basalt = "5D5575 ground", basaltDeep = "463F5C ground", rockA = "6A6284 rock", rockB = "544C6C rock", rockC = "7C7396 rock",
		tile = "7D7192 path", tileLight = "9C8FAE path", tileDark = "544A68 path", obsidian = "322B42 path",
		brass = "E0A648 trim metal", copper = "C9704A roof", copperDark = "9C4E38 roof", verdigris = "4FA79A roof", roofPlum = "7B4A74 roof", roofTeal = "3E8C92 roof",
		wall = "D9C6BE wall", wallWarm = "E8C9AE wall", wallCool = "BDB0C8 wall", brick = "A45C4C wall", brickDark = "6E3E40 wall",
		molten = "FF8A2E light neon", moltenHot = "FFC74E light neon", moltenDeep = "F2542A light neon", white = "FFF1C4 light neon", ember = "FF6A2E light neon",
		glassTeal = "56D6CE leaf", glassRose = "FF8FA6 leaf", glassAmber = "FFBE55 leaf", glassBlue = "7FA6FF leaf", glassMint = "A5F0C0 leaf", bark = "8A6A52 wood",
		clothOrange = "E8703A cloth", clothViolet = "7A56B8 cloth", smoke = "8E7C9E sky2",
		cutNear = "54476C sky2", cutMid = "7A5F88 sky2", cutFar = "B0819A sky2", snow = "FFB27C sky2", cloudNear = "C795A8 sky2", cloudFar = "B585A2 sky2", cloudEdge = "7C5F8C trim", moon = "FFD27E light neon",
		ribbon = "C2453C cloth",
	})
end

local GLASS = { "glassTeal", "glassRose", "glassAmber", "glassBlue", "glassMint" }
local DOMES = { "copper", "verdigris", "roofPlum", "roofTeal" }

-- ───────────── rock and glass ─────────────
-- broken columns of black rock, some with a glowing seam
local function columns(w: W, wide: number, h: number, n: number, seam: boolean?)
	for i = 1, n do
		local a = i * 2.4
		local r = wide * 0.5 * math.sqrt((i - 0.5) / n)
		local tall = h * (1 - r / wide * 1.3) * w:rand(0.75, 1.1)
		local d = wide * w:rand(0.24, 0.34)
		local x, z = sin(a) * r, cos(a) * r
		w:on(d, tall, d * 0.88, x, -1, z, w:pick({ "rockA", "rockB", "rockC" }), { r = { w:rand(-3, 3), w:rand(90), w:rand(-3, 3) } })
		if i % 2 == 0 then
			w:fine(function()
				w:on(d * 0.62, 1, d * 0.6, x, tall - 1.4, z, "rockC", { r = { 0, 30, 0 }, tint = 0.14 })
			end)
		end
	end
	if seam then
		w:on(wide * 0.09, h * 0.7, wide * 0.7, 0, -1, 0, "molten", { r = { 0, 28, 0 } })
	end
end

-- a tree somebody blew from glass
local function glassTree(w: W, h: number)
	local a, b = w:pick(GLASS), w:pick(GLASS)
	w:post(h * 0.07, h * 0.6, 0, 0, 0, "brass")
	w:ball(h * 0.44, h * 0.44, h * 0.44, 0, h * 0.72, 0, a)
	for i = 0, 2 do
		local t = i * 2.1 + 0.4
		w:bar(0, h * 0.36, 0, cos(t) * h * 0.24, h * (0.44 + i * 0.05), sin(t) * h * 0.24, h * 0.035, "brass", nil, true)
		w:ball(h * 0.24, h * 0.24, h * 0.24, cos(t) * h * 0.28, h * (0.52 + i * 0.05), sin(t) * h * 0.28, if i == 1 then a else b)
	end
	w:fine(function()
		w:ball(h * 0.1, h * 0.1, h * 0.1, -h * 0.12, h * 0.82, -h * 0.15, "white", { shade = false })
		w:cyl(h * 0.14, h * 0.05, 0, h * 0.95, 0, "brass")
	end)
end

-- a flat river of glass from a to b. People can walk on it
local function river(w: W, ax: number, az: number, bx: number, bz: number, wide: number)
	local x, z = (ax + bx) / 2, (az + bz) / 2
	local long = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
	w:object(x, 0, z, math.deg(math.atan2(bx - ax, bz - az)), function()
		w:box(wide + 3, 0.5, long + 2, 0, -0.36, 0, "obsidian", { shade = false })
		w:box(wide, 0.5, long + 1, 0, -0.3, 0, "moltenDeep", { shade = false })
		w:box(wide * 0.62, 0.5, long + 0.6, 0, -0.26, 0, "molten", { shade = false })
		w:box(wide * 0.2, 0.5, long * 0.7, wide * 0.08, -0.22, w:rand(-4, 4), "moltenHot", { shade = false })
		-- bright skin that slides along with the glass
		Stage.flow(w, { { 0, 0, -long / 2 }, { 0, 0, long / 2 } }, 5, math.max(3, long // 18), function(i)
			w:box(wide * (0.16 + i % 3 * 0.07), 0.5, 3 + i % 2 * 3, (i % 3 - 1) * wide * 0.2, -0.17, 0, if i % 2 == 0 then "white" else "moltenHot", { shade = false })
		end)
	end)
end

-- ───────────── ground ─────────────
local function ground(w: W)
	Stage.ground(w, "basalt", "basaltDeep", function(i)
		-- glowing cracks
		local turn = i * 67 % 180
		w:box(0.8, 0.4, w:rand(20, 40), w:rand(-12, 12), -0.42, w:rand(-12, 12), if i % 3 == 0 then "molten" else "ember", { r = { 0, turn, 0 }, shade = false })
		w:box(0.5, 0.4, w:rand(9, 17), w:rand(-16, 16), -0.43, w:rand(-16, 16), "ember", { r = { 0, turn + 50, 0 }, shade = false })
	end)
	Stage.road(w, "tile")
	Stage.circles(w, { line = "obsidian", rim = "tileDark", floor = "tile", inner = "tileLight", disc = "obsidian", discEdge = "brass", spokes = 12 }, function(i)
		w:post(1.6, 2.2, 0, 0, 0, "rockB")
		w:post(1.9, 0.4, 0, 2.2, 0, "brass")
		w:ball(1.6, 1.6, 1.6, 0, 3.2, 0, if i % 2 == 0 then "molten" else "moltenHot")
	end, function()
		-- a drop of glass
		w:cyl(11, 0.5, 0, -0.1, 1.6, "molten", { shade = false })
		w:box(7.8, 0.5, 7.8, 0, -0.1, -2.6, "molten", { r = { 0, 45, 0 }, shade = false })
		w:cyl(6, 0.5, 0, -0.06, 2.4, "moltenHot", { shade = false })
	end)
	w:alwaysColour(function()
		w:object(0, 0, 62, 0, function()
			w:cyl(74, 0.5, 0, -0.38, 0, "obsidian", { shade = false })
			w:cyl(72, 0.5, 0, -0.33, 0, "tile", { shade = false })
			w:cyl(48, 0.5, 0, -0.29, 0, "brass", { shade = false })
			w:cyl(46.8, 0.5, 0, -0.25, 0, "tileLight", { shade = false })
			w:around(12, 30, function(i)
				w:cyl(3, 0.4, 0, -0.2, 0, if i % 2 == 0 then "molten" else "brass", { shade = false })
			end)
			w:cyl(23, 0.4, 0, -0.07, 0, "brass", { shade = false })
			w:cyl(21.4, 0.4, 0, -0.03, 0, "obsidian", { shade = false })
			w:cyl(9, 0.4, 0, 0.02, 1.4, "molten", { shade = false })
			w:box(6.4, 0.4, 6.4, 0, 0.02, -2.2, "molten", { r = { 0, 45, 0 }, shade = false })
			w:cyl(5, 0.4, 0, 0.06, 2, "moltenHot", { shade = false })
		end)
	end)
end

-- ───────────── workshops ─────────────
local function workshop(w: W, h: number, i: number)
	local wall, dome = w:pick({ "wall", "wallWarm", "wallCool", "brick" }), w:pick(DOMES)
	local d = w:rand(11, 13)
	w:on(d + 2, 1.2, d + 2, 0, 0, 0, "rockB")
	w:on(d, h, d, 0, 1.2, 0, wall)
	for a = -1, 1, 2 do
		w:on(1.2, h, 1.2, a * (d / 2 - 0.2), 1.2, -d / 2 + 0.2, "rockC")
	end
	w:on(d + 1, 0.8, d + 1, 0, 0.6 + h * 0.55, 0, "brass")
	w:on(d + 1.4, 1, d + 1.4, 0, 1 + h, 0, "brass")
	-- a glass dome in a metal ring
	w:cyl(d * 0.86, 1.6, 0, h + 2.4, 0, "rockC")
	w:ball(d * 0.84, d * 0.84, d * 0.84, 0, h + 2.8, 0, dome)
	w:post(0.6, 3.2, 0, h + 2.8 + d * 0.4, 0, "brass")
	-- the arched mouth of an oven, or a door
	local mouth = if i % 2 == 0 then "molten" else "roofPlum"
	w:on(4.6, 4.4, 0.5, 0, 1.2, -d / 2, "brass")
	w:cyl(4.6, 0.5, 0, 5.6, -d / 2, "brass", { r = { 90, 0, 0 } })
	w:on(3.5, 4.3, 0.6, 0, 1.2, -d / 2 - 0.05, mouth)
	w:cyl(3.5, 0.6, 0, 5.5, -d / 2 - 0.05, mouth, { r = { 90, 0, 0 } })
	if h > 12 then
		for a = -1, 1, 2 do
			w:cyl(2.9, 0.4, a * d * 0.24, h * 0.8, -d / 2, "brass", { r = { 90, 0, 0 } })
			w:cyl(2.1, 0.5, a * d * 0.24, h * 0.8, -d / 2 - 0.05, "glow", { r = { 90, 0, 0 } })
		end
	end
	-- a chimney with a hot rim
	local cx = d * 0.32 * (if i % 2 == 0 then 1 else -1)
	w:post(2.6, h * 0.7 + 7, cx, h * 0.6, d * 0.28, "brickDark")
	w:post(3.2, 0.9, cx, h * 1.3 + 7, d * 0.28, "brass")
	w:post(2, 0.5, cx, h * 1.3 + 7.6, d * 0.28, "molten")
	w:smoke(cx, h * 1.3 + 8.4, d * 0.28, 3)
end

local function town(w: W)
	Stage.houses(w, function(h, i)
		workshop(w, h, i)
	end)
	-- pipes that carry glass over the road, on iron legs
	for _, z in { -7, -117 } do
		w:object(0, 5, z, 0, function()
			for side = -1, 1, 2 do
				w:post(1.6, 24, side * 25, -5, 0, "iron")
				w:post(2.6, 1, side * 25, 18.6, 0, "brass")
			end
			w:cyl(1.9, 54, 0, 20.4, 0, "copper", { r = { 0, 0, 90 } })
			for x = -20, 20, 10 do
				w:cyl(2.5, 1, x, 20.4, 0, "brass", { r = { 0, 0, 90 } })
				w:put(x, 19.6, 0, 0, function()
					w:moving("sway", 5, 3.6, function()
						w:post(0.2, 1.2, 0, -1.2, 0, "iron")
						w:ball(2.1, 2.1, 2.1, 0, -2.2, 0, GLASS[(x + 20) // 10 % #GLASS + 1])
					end)
				end)
			end
		end)
	end
	-- lamps with a drop of hot glass
	for _, l in { { 60, -6 }, { -60, -6 }, { 57, -114 }, { -57, -114 }, { 60, -188 }, { -60, -168 } } do
		w:object(l[1], 0, l[2], 0, function()
			w:post(2.2, 1, 0, 0, 0, "rockB")
			w:post(0.5, 10, 0, 1, 0, "iron")
			w:ball(2.4, 2.4, 2.4, 0, 12, 0, "lamp")
			w:cyl(2, 0.5, 0, 13.1, 0, "brass")
			w:light(0, 11, 0, "lamp", 30, 1.1)
		end)
	end
end

local function wild(w: W)
	Stage.trees(w, function(h, i)
		if i % 5 < 2 then
			columns(w, h * 0.6, h * 0.62, 6)
		else
			glassTree(w, h * 0.85)
		end
	end)
	Stage.giants(w, function(h, i)
		columns(w, h * 0.95, h * 1.25, 11, i % 2 == 0)
	end)
	Stage.yard(w, function(h, i)
		if i % 3 == 0 then
			glassTree(w, h * 0.8)
		else
			columns(w, h * 0.6, h * 0.9, 7, i % 4 == 0)
		end
	end)
	-- rivers from the great kiln, round the last circle and on to the sides
	for side = -1, 1, 2 do
		river(w, side * 16, -262, side * 58, -236, 11)
		river(w, side * 58, -236, side * 74, -150, 11)
		river(w, side * 74, -150, side * 60, -117, 11)
		river(w, side * 60, -117, side * 190, -112, 11)
		w:object(side * 108, 0, -114, 0, function()
			Props.bridge(w, 18, 10, 2.4, "tileLight", "iron", true)
		end)
	end
	river(w, 0, -290, 0, -250, 30)
end

-- ───────────── the Great Kiln ─────────────
local function greatKiln(w: W)
	w:object(0, 0, -352, 180, function()
		w:colourLast()
		-- a hive of black brick, ring on ring
		local rings = { { 176, 30 }, { 166, 26 }, { 150, 24 }, { 128, 20 }, { 98, 16 }, { 62, 12 } }
		local y = -2
		for i, r in rings do
			w:post(r[1], r[2], 0, y, 0, if i % 2 == 0 then "brickDark" else "brick", { shade = false })
			w:post(r[1] + 3, 2.4, 0, y + r[2] - 1.2, 0, "brass", { shade = false })
			y += r[2]
		end
		w:post(40, 34, 0, y, 0, "brickDark", { shade = false })
		w:post(46, 5, 0, y + 34, 0, "brass", { shade = false })
		w:post(34, 2, 0, y + 39, 0, "moltenHot")
		-- the mouth
		w:put(0, 0, -84, 0, function()
			w:on(66, 46, 12, 0, -2, 0, "rockB", { shade = false })
			w:cyl(66, 12, 0, 44, 0, "rockB", { r = { 90, 0, 0 }, shade = false })
			w:on(52, 46, 13, 0, -2, 0, "brass", { shade = false })
			w:cyl(52, 13, 0, 44, 0, "brass", { r = { 90, 0, 0 }, shade = false })
			w:on(46, 46, 14, 0, -2, 0, "molten")
			w:cyl(46, 14, 0, 44, 0, "molten", { r = { 90, 0, 0 } })
			w:on(26, 38, 15, 0, -2, 0, "moltenHot")
			w:cyl(26, 15, 0, 36, 0, "moltenHot", { r = { 90, 0, 0 } })
			w:light(0, 20, -24, "molten", 60, 2)
			w:motes(60, 60, 30, 0, 40, -20, 7)
		end)
		-- round windows, like eyes half closed
		for side = -1, 1, 2 do
			w:put(0, 74, 0, side * 28, function()
				w:cyl(20, 8, 0, 0, -72, "brass", { r = { 90, 0, 0 }, shade = false })
				w:cyl(16, 9, 0, 0, -72, "molten", { r = { 90, 0, 0 } })
			end)
		end
		-- the crucible, on its own crane, pouring into the river
		w:put(74, 0, -86, 0, function()
			for side = -1, 1, 2 do
				w:on(6, 92, 6, side * 24, 0, 0, "iron", { shade = false })
			end
			w:on(62, 6, 8, 0, 90, 0, "iron", { shade = false })
			w:on(64, 1.4, 9, 0, 96, 0, "brass", { shade = false })
			w:put(0, 66, 0, 0, function()
				w:moving("swing", 5, 8, function()
					w:put(0, 0, 0, 0, function()
						w:post(32, 26, 0, -16, 0, "copperDark", { shade = false })
						w:post(35, 4, 0, 8, 0, "brass", { shade = false })
						w:post(29, 1, 0, 11.6, 0, "moltenHot")
						w:box(9, 5, 12, -19, 9, 0, "brass", { shade = false })
						w:box(8, 2, 11, -19, 12, 0, "molten")
					end, 0, 18)
					w:post(1.4, 26, 0, 4, 0, "iron")
				end, 0, 0)
			end)
			w:post(5, 72, -25, -1, 0, "molten")
			w:post(2.6, 72, -25, -1, -1.6, "moltenHot")
			w:post(26, 2, -25, -1.4, 0, "moltenDeep")
		end)
		-- smoke
		for k = 0, 3 do
			w:put(k * 7, y + 58 + k * 22, 0, 0, function()
				w:moving("drift", 5, 16 + k * 3, function()
					w:ball(30 + k * 10, 30 + k * 10, 30 + k * 10, 0, 0, 0, "smoke", { shade = false, tint = k * 0.06 })
				end, 2)
			end)
		end
	end)
	-- the joke: a guest who should not be here
	w:object(27, 0, -118, 200, function()
		w:cyl(7.4, 0.5, 0, 0.1, 0, "snowman", { shade = false })
		w:moving("hop", 1.2, 1, function()
			w:ball(4.4, 4.4, 4.4, 0, 1.7, 0, "snowman")
			w:ball(3, 3, 3, 0.2, 4.7, 0, "snowman")
			w:ball(2.2, 2.2, 2.2, 0.5, 6.8, 0, "snowman")
			w:cyl(2.6, 0.7, 0.4, 5.8, 0, "clothOrange")
			w:box(2, 0.6, 0.3, 0.5, 7.1, -1, "ink")
			w:bar(0.5, 6.7, -1, 0.7, 6.4, -2.1, 0.3, "clothOrange")
		end, 13, 0)
		w:box(5.4, 1.7, 0.3, 4.6, 2.2, 0, "wall")
		w:post(0.4, 1.6, 4.6, 0, 0, "bark")
		w:sign(5, 1.4, 4.6, 2.2, -0.2, "Just visiting", "ink", "label")
	end)
end

-- ───────────── the barrier ─────────────
local function gate(w: W)
	Stage.gate(w, "Kiln Deep", function(side)
		w:post(11, 2, 0, 0, 0, "rockB")
		for i = 0, 2 do
			w:post(9.4 - i * 0.9, 11, 0, 2 + i * 11, 0, if i % 2 == 0 then "brick" else "brickDark")
			w:post(10.2 - i * 0.9, 1, 0, 12.4 + i * 11, 0, "brass")
			for face = 0, 1 do
				w:put(0, 6 + i * 11, 0, face * 180, function()
					w:on(2.4, 3.4, 0.6, 0, -1, -4.5 + i * 0.45, if i == 1 then "moltenHot" else "molten")
				end)
			end
		end
		w:ball(8.6, 8.6, 8.6, 0, 36, 0, if side < 0 then "copper" else "verdigris")
		w:post(1.6, 5, 0, 39.6, 0, "brass")
		w:ball(2.6, 2.6, 2.6, 0, 45.4, 0, "moltenHot")
		for face = 0, 1 do
			w:put(0, 0, 0, face * 180, function()
				w:put(0, 24, -5.3, 0, function()
					Props.banner(w, 3.8, 10, if side < 0 then "clothOrange" else "clothViolet", "brass", function()
						w:ball(1.9, 1.9, 1.9, 0, 0, 0, "molten")
					end)
				end)
			end)
		end
		w:light(0, 10, 8, "molten", 30, 1.2)
	end, "copperDark", "brass", "ink")
	Stage.barrier(w, 5, 3, "molten", function(pw, ph, i)
		-- slabs of rock, each with a vein of glass
		w:box(pw - 0.5, ph - 0.5, 2, 0, 0, w:rand(-0.4, 0.4), if i % 2 == 0 then "rockA" else "rockB", { r = { 0, 0, w:rand(-1.5, 1.5) }, solid = true })
		w:box(pw * 0.6, ph * 0.55, 1, w:rand(-1.4, 1.4), w:rand(-1, 1), -1, "rockC", { r = { 0, 0, w:rand(-8, 8) } })
		local lean = w:rand(20, 60) * (if i % 2 == 0 then 1 else -1)
		w:box(0.7, ph * 0.8, 0.4, 0, 0, -1.5, "molten", { r = { 0, 0, lean } })
		w:box(0.5, ph * 0.42, 0.4, w:rand(-2, 2), w:rand(-2, 2), -1.5, "moltenHot", { r = { 0, 0, lean - 50 } })
	end, function()
		-- a window into the fire
		w:cyl(20, 1.2, 0, 0, 0, "brass", { r = { 90, 0, 0 } })
		w:cyl(17, 1.4, 0, 0, -0.1, "copperDark", { r = { 90, 0, 0 } })
		w:cyl(15, 1.4, 0, 0, -0.3, "moltenDeep", { r = { 90, 0, 0 } })
		w:cyl(11.4, 1.4, 0, 0, -0.45, "molten", { r = { 90, 0, 0 } })
		w:cyl(5.4, 1.4, 0, -1, -0.6, "white", { r = { 90, 0, 0 } })
		w:box(3.8, 3.8, 1.4, 0, 1.2, -0.6, "white", { r = { 0, 0, 45 } })
		for i = 0, 7 do
			local a = i * math.pi / 4
			w:cyl(1.7, 1, cos(a) * 9.2, sin(a) * 9.2, -0.5, "gold", { r = { 90, 0, 0 } })
		end
	end)
end

-- ───────────── things that move and answer ─────────────
-- a cart of hot glass
local function cart(w: W)
	w:on(3.4, 1.9, 4.6, 0, 1.1, 0, "copperDark")
	w:on(3.8, 0.4, 5, 0, 2.9, 0, "brass")
	w:on(2.8, 0.5, 4, 0, 3, 0, "molten")
	w:ball(1.8, 1.8, 1.8, 0.3, 3.4, 0.7, "moltenHot")
	for a = -1, 1, 2 do
		for b = -1, 1, 2 do
			w:cyl(1.5, 0.5, a * 1.7, 0.8, b * 1.4, "iron", { r = { 0, 0, 90 } })
		end
	end
end

local function anvil(w: W)
	w:on(2, 1.6, 2, 0, 0, 0, "bark")
	w:on(2.6, 0.7, 1.2, 0, 1.6, 0, "iron")
	w:on(1, 0.24, 0.8, 0.3, 2.3, 0, "molten")
	w:motes(2, 2, 2, 0, 3.4, 0, 4)
end

local function work(w: W)
	-- a round of rails on each side, a cart always on its way
	for side = -1, 1, 2 do
		w:object(0, 0, 0, 0, function()
			local lap = { { side * 24, 0, -5 }, { side * 57, 0, -9 }, { side * 57, 0, -108 }, { side * 28, 0, -112 }, { side * 57, 0, -108 }, { side * 57, 0, -9 } }
			for i = 1, 3 do
				local a, b = lap[i], lap[i + 1]
				for rail = -1, 1, 2 do
					local along = math.atan2(b[1] - a[1], b[3] - a[3])
					w:bar(a[1] + cos(along) * rail * 1.5, 0.06, a[3] - sin(along) * rail * 1.5, b[1] + cos(along) * rail * 1.5, 0.06, b[3] - sin(along) * rail * 1.5, 0.3, "iron", { shade = false })
				end
			end
			w:path(lap, 9, function()
				cart(w)
			end, 0, if side < 0 then 0.2 else 0.7)
		end)
	end
	-- bubbles rise in the glass and pop
	for i, b in { { 58, -190 }, { 66, -200 }, { -66, -176 }, { -60, -214 }, { 110, -119 }, { 140, -115 }, { -120, -118 }, { -150, -114 }, { 6, -262 }, { -8, -270 } } do
		w:object(b[1], -0.6, b[2], 0, function()
			w:moving("bob", 0.9, 1.6 + i % 4 * 0.5, function()
				w:ball(1.6 + i % 3 * 0.5, 1.6 + i % 3 * 0.5, 1.6 + i % 3 * 0.5, 0, 0, 0, if i % 2 == 0 then "moltenHot" else "molten", { shade = false })
			end)
		end)
	end
	for i, p in { { 34, -6, 22 }, { -34, -6, 22 }, { 84, -118, 26 }, { -84, -118, 26 }, { 57, -160, 26 }, { -57, -140, 26 } } do
		w:object(p[1], 0, p[2], 0, function()
			Props.pennant(w, p[3], 12, if i % 2 == 0 then "clothOrange" else "clothViolet", "brass")
		end)
	end
	for _, a in { { 31, -3, 150 }, { -31, -3, 210 }, { 64, -122, 60 } } do
		w:object(a[1], 0, a[2], a[3], function()
			anvil(w)
		end)
	end
	w:alwaysColour(function()
		w:object(-26, 0, 46, Kit.facing(-26, 46, 0, 62), function()
			anvil(w)
		end)
		w:object(29, 0, 60, Kit.facing(29, 60, 0, 62), function()
			Props.stall(w, "clothOrange", "clothViolet", { "glassTeal", "glassRose", "glassAmber" })
		end)
		for i, p in { { -30, 28 }, { 31, 27 } } do
			w:object(p[1], 0, p[2], 0, function()
				Props.pennant(w, 22, 11, if i == 1 then "clothOrange" else "clothViolet", "brass")
			end)
		end
	end)
end

return function(w: W)
	colours(w)
	w:palette({ snowman = "F4F8FF wall" })
	ground(w)
	work(w)
	town(w)
	wild(w)
	greatKiln(w)
	gate(w)
	Stage.home(w, 30, 84)
	Stage.sky(w, { base = "basaltDeep" })
	Stage.marks(w)
end
