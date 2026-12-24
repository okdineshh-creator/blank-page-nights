--!strict
-- Area 2. A forest of folded paper in red, gold and teal: fan trees, pagoda towers, cranes that take off as you pass, and
-- one crane as big as a hill.
local Kit = require(script.Parent.Kit)
local Props = require(script.Parent.Props)
local Stage = require(script.Parent.Stage)
type W = Kit.Kit

local sin, cos, rad = math.sin, math.cos, math.rad

local function colours(w: W)
	w:palette(Props.palette)
	w:palette(Stage.palette)
	w:palette({
		sheet = "F0D29C ground", sheetEdge = "E3B871 ground", crease = "CF9A50 path", creaseLight = "FBE8BE path",
		red = "D8432F leaf", coral = "F47A5C leaf", amber = "F6BC3E leaf", honey = "FBD67E leaf", teal = "2B9C93 leaf", mint = "7FD3BE leaf",
		cream = "FFF7E6 leaf", rose = "FBC3B4 leaf", bark = "8A5636 wood",
		wall = "FFF3DD wall", wallRose = "FBE0CB wall", wallMint = "E4F2E2 wall",
		roofRed = "C93B2E roof", roofGold = "E9A52F roof", roofTeal = "26867F roof", roofPink = "EE7F74 roof",
		stepA = "F4DBA6 path", stepB = "E2B46C path", discTeal = "2B9C93 path", discRed = "D8432F path",
		clothRed = "D8432F cloth", clothTeal = "2B9C93 cloth", clothGold = "F6BC3E cloth", wax = "B3202C roof", waxDark = "8C1420 roof",
		screen = "FFF3DD roof", screenRed = "D8432F roof", glowPaper = "FF7A5A light neon", lampRose = "FF9C80 light neon", lampTeal = "8FF0DC light neon",
		cutNear = "F0B79A sky2", cutMid = "E8C9A6 sky2", cutFar = "BFD9DE sky2", rockWarm = "E2C9A2 rock",
	})
end

local BRIGHT = { "red", "amber", "teal" }
local SOFT = { red = "coral", amber = "honey", teal = "mint" }
local ROOFS = { "roofRed", "roofGold", "roofTeal", "roofPink" }
local WALLS = { "wall", "wallRose", "wallMint" }

-- ───────────── folded things ─────────────
-- a pleated fan standing in the x, y plane, its handle at the current place
local function fan(w: W, r: number, pleats: number, spread: number, a: string, b: string)
	for i = 1, pleats do
		local angle = (i - (pleats + 1) / 2) * spread / pleats
		local wide = 2 * r * math.tan(rad(spread / pleats / 2)) + 0.15
		w:box(wide, r * 0.72, r * 0.05, sin(rad(angle)) * r * 0.64, cos(rad(angle)) * r * 0.64, 0, if i % 2 == 0 then a else b, { r = { 0, if i % 2 == 0 then 14 else -14, -angle } })
	end
	w:cyl(r * 0.5, r * 0.09, 0, 0, 0, a, { r = { 90, 0, 0 } })
end

local function fanTree(w: W, h: number, a: string)
	w:post(h * 0.06, h * 0.52, 0, 0, 0, "bark")
	w:put(0, h * 0.46, 0, 0, function()
		w:moving("leaf", 3.2, 3.4, function()
			w:put(0, h * 0.04, 0, 0, function()
				fan(w, h * 0.46, 7, 210, a, SOFT[a])
			end)
			w:put(0, -h * 0.04, h * 0.03, 62, function()
				fan(w, h * 0.34, 5, 170, SOFT[a], a)
			end)
		end, 0, w:tempo())
	end)
end

-- folded cones, one on top of the other
local function coneTree(w: W, h: number, a: string)
	w:post(h * 0.07, h * 0.24, 0, 0, 0, "bark")
	w:put(0, h * 0.2, 0, 0, function()
		w:moving("leaf", 2.4, 4, function()
			w:spire(h * 0.52, h * 0.44, h * 0.52, 0, 0, 0, a)
			w:put(0, h * 0.26, 0, 45, function()
				w:spire(h * 0.4, h * 0.54, h * 0.4, 0, 0, 0, SOFT[a])
			end)
		end, 0, w:tempo())
	end)
end

-- paper boxes balanced on their corners
local function boxTree(w: W, h: number, a: string)
	w:post(h * 0.05, h * 0.5, 0, 0, 0, "bark")
	for i, s in { 0.36, 0.28, 0.19 } do
		-- every box rocks on the one below
		w:put(0, h * 0.4, 0, 0, function()
			w:moving("leaf", 1.6 * i, 3, function()
				w:box(h * s, h * s, h * s, 0, h * (i * 0.2 - 0.12), 0, if i == 2 then SOFT[a] else a, { r = { 45, i * 30, 35 } })
			end, 0, w:tempo())
		end)
	end
end

local TREES: { (W, number, string) -> () } = { fanTree, coneTree, boxTree }
local function tree(w: W, x: number, z: number, h: number, kind: number?)
	w:object(x, 0, z, w:rand(360), function()
		TREES[kind or 1](w, h, w:pick(BRIGHT))
	end)
end

-- half a wing: a flat triangle with a fold along the middle, pointing to side
local function wing(w: W, side: number, span: number, chord: number, t: number, a: string, b: string)
	w:wedge(t, span, chord / 2, side * span / 2, -span / 2, -chord / 4, a, { r = { 0, 0, -90 * side } })
	w:wedge(t, span, chord / 2, side * span / 2, -span / 2, chord / 4, b, { r = { 0, 180, 90 * side } })
end

-- a folded crane without its wings, facing -z. About 8 studs from wing to wing at size 1
local function craneBody(w: W, s: number, a: string, b: string)
	w:wedge(1.5 * s, 1.2 * s, 1.8 * s, 0, -0.2 * s, -0.9 * s, a)
	w:wedge(1.5 * s, 1.2 * s, 1.8 * s, 0, -0.2 * s, 0.9 * s, b, { r = { 0, 180, 0 } })
	w:bar(0, 0.3 * s, -1.2 * s, 0, 2.9 * s, -2.6 * s, 0.5 * s, a, nil, nil, 0.42 * s)
	w:bar(0, 3 * s, -2.55 * s, 0, 2.2 * s, -3.7 * s, 0.4 * s, "clothRed", nil, nil, 0.34 * s)
	w:bar(0, 0.3 * s, 1.2 * s, 0, 2.7 * s, 3 * s, 0.5 * s, b, nil, nil, 0.36 * s)
end

-- a crane that sits until somebody comes near, then flies three rounds and lands again
local function shyCrane(w: W, x: number, y: number, z: number, s: number, a: string, b: string)
	w:object(x, y, z, w:rand(360), function()
		w:moving("flee", 16, 9, function()
			craneBody(w, s, a, b)
		end, 0, 0)
		for i = 1, 2 do
			w:moving("flee", 16, 9, function()
				local side = if i == 1 then -1 else 1
				w:put(side * 0.4 * s, 0.7 * s, 0, 0, function()
					wing(w, side, 3.4 * s, 2.6 * s, 0.14 * s, a, b)
				end, 0, side * 24)
			end, i, 0)
		end
	end)
end

-- ───────────── ground ─────────────
local function ground(w: W)
	Stage.ground(w, "sheet", "sheetEdge", function(i)
		-- fold lines run corner to corner, every second tile the other way
		local turn = if i % 2 == 0 then 45 else -45
		w:box(0.7, 0.4, 76, 0, -0.42, 0, "crease", { r = { 0, turn, 0 }, shade = false })
		w:box(0.5, 0.4, 76, 0.7, -0.41, 0.7, "creaseLight", { r = { 0, turn, 0 }, shade = false })
	end)
	Stage.road(w, "stepB")
	Stage.circles(w, { line = "ink", rim = "stepB", floor = "stepA", inner = "creaseLight", disc = "discTeal", discEdge = "ribbonEdge", spokes = 16 }, function(i)
		-- folded lanterns on short posts
		w:post(0.8, 1.7, 0, 0, 0, "bark")
		w:box(1.5, 1.5, 1.5, 0, 2.7, 0, if i % 2 == 0 then "lamp" else "lampRose", { r = { 45, 0, 35 } })
	end, function()
		-- a crane seen from above
		for side = -1, 1, 2 do
			w:put(0, 0.02, 0, 0, function()
				wing(w, side, 9.4, 7, 0.3, "creaseLight", "ribbonEdge")
			end)
		end
		w:box(1.6, 0.3, 14, 0, 0.06, 0, "discRed", { shade = false })
	end)
	-- the arrival yard: a big folded star
	w:alwaysColour(function()
		w:object(0, 0, 62, 0, function()
			w:cyl(74, 0.5, 0, -0.38, 0, "crease", { shade = false })
			w:cyl(72, 0.5, 0, -0.33, 0, "stepA", { shade = false })
			w:cyl(46, 0.5, 0, -0.29, 0, "crease", { shade = false })
			w:cyl(44.6, 0.5, 0, -0.25, 0, "stepB", { shade = false })
			for i = 0, 3 do
				w:box(28, 0.4, 28, 0, -0.19 + i * 0.012, 0, if i % 2 == 0 then "discTeal" else "discRed", { r = { 0, i * 22.5, 0 }, shade = false })
			end
			w:cyl(22, 0.4, 0, -0.07, 0, "ribbonEdge", { shade = false })
			w:cyl(20.6, 0.4, 0, -0.03, 0, "creaseLight", { shade = false })
			wing(w, 1, 8, 6, 0.3, "discRed", "amber")
			wing(w, -1, 8, 6, 0.3, "discRed", "amber")
		end)
	end)
end

-- ───────────── buildings ─────────────
-- a tiled roof with corners folded up. ridge along x
local function foldRoof(w: W, sx: number, h: number, sz: number, y: number, c: string)
	w:gable(sx + 3, h, sz + 4, 0, y, 0, c)
	w:box(sx + 4, 0.6, 0.9, 0, y + h, 0, "gold")
	w:fine(function()
		for a = -1, 1, 2 do
			w:box(0.7, 2.2, 0.7, a * (sx / 2 + 1.8), y + h + 0.8, 0, "gold", { r = { 0, 0, -a * 26 } })
		end
	end)
	w:on(sx + 1, 0.6, sz + 1.6, 0, y - 0.5, 0, "timber")
end

-- a house folded from one sheet: paper walls, a cloth over the door, a round window
local function house(w: W, sx: number, h: number, sz: number)
	local wall, roof = w:pick(WALLS), w:pick(ROOFS)
	w:on(sx + 1.6, 1, sz + 1.6, 0, 0, 0, "stone")
	w:on(sx, h, sz, 0, 1, 0, wall)
	for a = -1, 1, 2 do
		w:on(0.6, h, 0.6, a * (sx / 2 - 0.1), 1, -sz / 2, "timber")
	end
	local tall = h > 12
	if tall then
		w:on(sx + 2.4, 0.7, sz + 2.6, 0, 1 + h * 0.5, 0, roof)
	end
	-- the door and its cloth
	w:on(3.4, 5, 0.4, -sx * 0.22, 1, -sz / 2, "timber")
	w:put(-sx * 0.22, 6, -sz / 2 - 0.3, 0, function()
		w:moving("cloth", 1, 2, function()
			for i = -1, 1 do
				w:box(1, 2.2, 0.2, i * 1.05, -1.1, 0, if i == 0 then "cream" else "clothRed", { shade = false })
			end
		end, 1, w:tempo())
	end)
	Props.window(w, sx * 0.22, 1 + (if tall then h * 0.26 else h * 0.5), -sz / 2, 1.5, math.min(3.4, h * 0.3), 2)
	if tall then
		Props.window(w, 0, 1 + h * 0.76, -sz / 2, 1.7, h * 0.22, 3)
	end
	foldRoof(w, sx, sx * 0.42, sz, 1 + h, roof)
	w:cyl(2, sx + 0.5, 0, 1 + h + sx * 0.14, 0, "glow", { r = { 0, 0, 90 } })
end

-- tiers of folded roofs
local function pagoda(w: W, d: number, tiers: number, high: number, light: boolean?): number
	local y = 0
	w:on(d + 2, 1.4, d + 2, 0, 0, 0, "stone")
	y = 1.4
	for i = 1, tiers do
		local f = 1 - (i - 1) * 0.14
		local wide = d * f
		w:on(wide * 0.78, high, wide * 0.78, 0, y, 0, if i % 2 == 0 then "wallRose" else "wall")
		w:box(wide * 0.3, high * 0.5, wide * 0.78 + 0.2, 0, y + high * 0.45, 0, "glow")
		w:box(wide * 0.78 + 0.2, high * 0.5, wide * 0.3, 0, y + high * 0.45, 0, "glow")
		y += high
		w:spire(wide * 1.36, high * 0.62, wide * 1.36, 0, y - 0.2, 0, if i % 2 == 0 then "roofTeal" else "roofRed")
		w:on(wide * 1.38, 0.5, wide * 1.38, 0, y - 0.5, 0, "gold")
		y += high * 0.34
	end
	w:post(0.9, high * 0.8, 0, y, 0, "gold")
	w:box(1.8, 1.8, 1.8, 0, y + high * 0.8, 0, "lamp", { r = { 45, 0, 35 } })
	if light then
		w:light(0, high, -d * 0.7, "lamp", 26, 1)
	end
	return y + high
end

local function town(w: W)
	-- rows that look at the nearest circle
	for _, h in {
		{ -48, -3, 11, 0, -60 }, { 50, -3, 15, 0, -60 }, { -72, 4, 15, -115, -60 }, { 74, 4, 11, 115, -60 },
		{ 94, -132, 16, 115, -60 }, { 122, -136, 11, 115, -60 }, { 150, -124, 14, 115, -60 },
		{ -92, -132, 11, -115, -60 }, { -120, -137, 16, -115, -60 }, { -150, -124, 11, -115, -60 },
		{ -68, -188, 15, 0, -175 }, { 70, -166, 11, 0, -175 }, { 66, -198, 16, 0, -175 },
	} do
		w:object(h[1], 0, h[2], Kit.facing(h[1], h[2], h[4], h[5]), function()
			house(w, w:rand(11, 13.5), h[3], 9.5)
		end)
	end
	for _, p in { { -178, -20, 15, 4, 8 }, { 176, -150, 16, 5, 8 }, { -66, -150, 11, 3, 7 } } do
		w:object(p[1], 0, p[2], w:rand(20, 70), function()
			pagoda(w, p[3], p[4], p[5], true)
		end)
	end
	-- ropes of paper lanterns over the road
	for _, z in { -8, -120 } do
		w:object(0, 0, z, 0, function()
			for side = -1, 1, 2 do
				w:post(0.7, 17, side * 24, 0, 0, "bark")
			end
			Props.lanternRope(w, -24, 17, 0, 24, 17, 0, 3.4, 7, { "lamp", "lampRose", "lampTeal" })
		end)
	end
end

-- ───────────── forest ─────────────
local function forest(w: W)
	-- rows of trees that leave the circles and the road free
	for _, t in {
		{ -30, 3, 20 }, { 31, 4, 23 }, { 104, 5, 26 }, { 132, 0, 19 }, { 162, -8, 30 }, { 176, -48, 24 }, { 178, -92, 31 }, { -104, 6, 21 }, { -134, 2, 28 }, { -160, -6, 21 },
		{ -178, -66, 29 }, { -176, -104, 22 }, { 58, -112, 20 }, { -58, -112, 24 }, { 60, -8, 17 }, { -60, -12, 16 }, { -172, -150, 27 }, { -148, -172, 32 }, { -112, -166, 24 }, { -128, -204, 30 },
		{ -92, -214, 25 }, { -164, -218, 33 }, { 112, -168, 25 }, { 146, -186, 32 }, { 100, -206, 28 }, { 134, -224, 26 }, { 168, -214, 31 }, { 60, -226, 19 }, { -58, -228, 21 }, { 34, -232, 16 }, { -34, -233, 17 },
	} do
		tree(w, t[1], t[2], t[3], w:pick({ 1, 1, 2, 3 }) :: any)
	end
	-- giants at the edge of the page
	for _, t in { { -214, -34, 62, 1 }, { -226, -128, 80, 2 }, { -206, -216, 58, 1 }, { 214, -14, 74, 2 }, { 224, -88, 60, 1 }, { 214, -200, 78, 1 }, { 128, -276, 64, 2 }, { -132, -280, 66, 1 }, { 208, -280, 72, 2 }, { -210, -280, 84, 1 } } do
		w:object(t[1], 0, t[2], Kit.facing(t[1], t[2], 0, -80) + w:rand(-18, 18), function()
			TREES[t[4]](w, t[3], w:pick(BRIGHT))
		end)
	end
	-- round the arrival yard
	w:alwaysColour(function()
		for _, t in { { -56, 30, 24, 1 }, { -62, 56, 32, 2 }, { -56, 84, 26, 1 }, { 58, 32, 27, 1 }, { 64, 62, 34, 1 }, { 55, 88, 25, 2 }, { 34, 112, 30, 3 }, { -34, 113, 30, 2 }, { 0, 118, 36, 1 }, { -76, 96, 44, 1 }, { 78, 104, 46, 2 }, { -84, 40, 50, 2 }, { 86, 34, 52, 1 } } do
			w:object(t[1], 0, t[2], Kit.facing(t[1], t[2], 0, 62) + w:rand(-14, 14), function()
				TREES[t[4]](w, t[3], w:pick(BRIGHT))
			end)
		end
	end)
	for side = -1, 1, 2 do
		Stage.meadow(w, side * 60, -34, 10, 60, 6, { "red", "amber", "cream" })
		Stage.meadow(w, side * 150, -112, 50, 16, 6, { "red", "amber", "cream" })
		Stage.meadow(w, side * 62, -140, 20, 40, 5, { "red", "amber", "cream" })
	end
end

-- ───────────── water ─────────────
-- a stream of teal paper between the first and the last circle, with red bridges
local function stream(w: W)
	for side = -1, 1, 2 do
		for i = 0, 3 do
			w:object(side * (34 + i * 38), 0, -117 - (i % 2) * 5, 0, function()
				w:box(44, 0.4, 9, 0, -0.34, 0, "ink", { r = { 0, side * (if i % 2 == 0 then 12 else -12), 0 }, shade = false })
				w:box(44, 0.4, 7.6, 0, -0.28, 0, "inkWater", { r = { 0, side * (if i % 2 == 0 then 12 else -12), 0 }, shade = false })
				w:box(26, 0.4, 0.6, 2, -0.22, 1, "inkShine", { r = { 0, side * (if i % 2 == 0 then 12 else -12), 0 }, shade = false })
			end)
		end
		w:object(side * 104, 0, -121, 0, function()
			Props.bridge(w, 16, 9, 2.2, "stepB", "clothRed", true)
		end)
		-- paper boats that go with the stream, a lantern in each
		w:object(0, 0, 0, 0, function()
			local line = {}
			for i = 0, 5 do
				line[i + 1] = { side * (20 + i * 26), 0, -117 - (i % 2) * 4 }
			end
			Stage.flow(w, line, 4, 3, function(i)
				Props.boat(w, 1.7, if i == 2 then "rose" else "cream")
			end, 0.14)
		end)
	end
end

-- ───────────── the Great Crane ─────────────
local function greatCrane(w: W)
	w:object(0, 0, -330, 180, function()
		w:colourLast()
		-- it faces the forest from a hill of folded sheets
		for i, c in { "teal", "mint", "amber" } do
			w:put(0, 0, 0, i * 27, function()
				w:spire(190 - i * 34, 30 + i * 13, 150 - i * 24, 0, -3, 0, c, { shade = false })
			end)
		end
		w:put(0, 70, 0, 38, function()
			local s = 25
			craneBody(w, s, "cream", "rose")
			w:ball(3.4, 3.4, 3.4, 5.2, 2.72 * s, -2.86 * s, "ink")
			w:ball(3.4, 3.4, 3.4, -5.2, 2.72 * s, -2.86 * s, "ink")
			for i = 1, 2 do
				local side = if i == 1 then -1 else 1
				w:put(side * 0.4 * s, 0.75 * s, 0, 0, function()
					w:moving("swing", side * 5, 9, function()
						w:put(0, 0, 0, 0, function()
							wing(w, side, 4.4 * s, 3.6 * s, 2, "cream", "rose")
							-- a red band and gold tips
							w:box(0.35 * s, 2.4, 1.9 * s, side * 1.5 * s, 0, 0, "clothRed", { shade = false })
							w:box(0.2 * s, 2.5, 1.55 * s, side * 1.86 * s, 0, 0, "gold", { shade = false })
							w:box(0.3 * s, 2.4, 1.3 * s, side * 2.6 * s, 0, 0, "clothTeal", { shade = false })
						end, -44, side * 24)
					end, 0, 0)
				end)
			end
			w:motes(120, 60, 60, 0, 20, 0, 6)
		end)
	end)
	-- the joke: somebody's first try
	w:object(-28, 0, -119, 20, function()
		w:post(4, 3, 0, 0, 0, "stone")
		w:post(4.8, 0.6, 0, 3, 0, "gold")
		w:box(2.2, 1.9, 2, 0, 4.6, 0, "cream", { r = { 20, 30, 14 } })
		w:box(1.9, 2.1, 1.8, 0.2, 4.7, 0.1, "cream", { r = { -30, 10, 40 }, tint = -0.06 })
		w:bar(0, 5.2, -0.6, 0.5, 6.6, -1.3, 0.35, "cream")
		w:bar(0.5, 6.6, -1.3, 0.2, 6.1, -2, 0.3, "clothRed")
		w:ball(0.35, 0.35, 0.35, 0.5, 5.1, -1.1, "ink")
		w:ball(0.35, 0.35, 0.35, -0.4, 5.2, -1.1, "ink")
		w:box(5.6, 1.5, 0.3, 0, 1.6, -2.1, "wall")
		w:sign(5.2, 1.3, 0, 1.6, -2.3, "My first crane", "ink", "label")
	end)
end

-- ───────────── the barrier ─────────────
local function gate(w: W)
	Stage.gate(w, "Paperwood", function(side)
		pagoda(w, 9.4, 4, 7)
		for _, a in { -1, 1 } do
			w:put(0, 0, 0, if a < 0 then 0 else 180, function()
				w:put(0, 26.5, -5.4, 0, function()
					Props.banner(w, 4, 11, if side < 0 then "clothRed" else "clothTeal", "gold", function()
						w:box(2, 2, 0.4, 0, 0, -0.1, "gold", { r = { 0, 0, 45 } })
					end)
				end)
			end)
		end
		w:light(0, 8, 8, "lamp", 30, 1)
	end, "clothRed", "gold", "ink")
	Stage.barrier(w, 6, 2, "glowPaper", function(pw, ph, i)
		-- a folding screen: two leaves at an angle
		for side = -1, 1, 2 do
			local c = if (i + (side + 1) / 2) % 2 == 0 then "screen" else "screenRed"
			w:box(pw / 2 + 0.2, ph - 0.4, 0.8, side * pw / 4, 0, 0, c, { r = { 0, side * 20, 0 }, solid = true })
			w:box(pw / 2 + 0.3, 0.7, 1.1, side * pw / 4, ph / 2 - 0.5, 0, "gold", { r = { 0, side * 20, 0 } })
			w:box(pw / 2 + 0.3, 0.7, 1.1, side * pw / 4, -ph / 2 + 0.5, 0, "gold", { r = { 0, side * 20, 0 } })
			w:cyl(ph * 0.17, 0.5, side * pw / 4, 0, -0.5, if c == "screen" then "clothRed" else "cream", { r = { 90, 0, 0 } })
		end
	end, function()
		-- wax over two ribbons
		w:box(7, 27, 0.5, 0, 0, 0.5, "clothGold", { r = { 0, 0, 62 } })
		w:box(7, 27, 0.5, 0, 0, 0.4, "clothTeal", { r = { 0, 0, -62 } })
		for i = 0, 6 do
			w:cyl(8.4, 1, sin(i * 0.9) * 5, cos(i * 0.9) * 5, -0.2, "wax", { r = { 90, 0, 0 } })
		end
		w:cyl(15.4, 1.2, 0, 0, -0.4, "wax", { r = { 90, 0, 0 } })
		w:cyl(12.4, 1.2, 0, 0, -0.6, "waxDark", { r = { 90, 0, 0 } })
		w:put(0, -1.4, -1.3, 0, function()
			for side = -1, 1, 2 do
				w:box(4.6, 1.5, 0.5, side * 2.2, 1.4, 0, "wax", { r = { 0, 0, side * 32 } })
			end
			w:box(1.7, 5.4, 0.6, 0, 1, 0, "wax")
			w:box(1.1, 2.4, 0.6, 0.7, 4.2, 0, "wax", { r = { 0, 0, -40 } })
		end)
	end)
end

-- ───────────── things that move and answer ─────────────
-- a folded frog that jumps when somebody runs by
local function frog(w: W, x: number, z: number, s: number, a: string)
	w:object(x, 0, z, w:rand(360), function()
		w:moving("hop", 3.4 * s, 1.2, function()
			w:wedge(1.9 * s, 0.9 * s, 1.9 * s, 0, 0.55 * s, -0.4 * s, a)
			w:wedge(1.9 * s, 0.9 * s, 1 * s, 0, 0.55 * s, 1 * s, a, { r = { 0, 180, 0 }, tint = -0.06 })
			for side = -1, 1, 2 do
				w:box(0.5 * s, 0.24 * s, 1.5 * s, side * 1.1 * s, 0.14 * s, 0.6 * s, a, { r = { 0, side * 24, 0 }, tint = -0.08 })
				w:box(0.36 * s, 0.36 * s, 0.36 * s, side * 0.45 * s, 0.95 * s, -0.5 * s, "ink")
			end
		end, 12, 0)
	end)
end

local function play(w: W)
	-- pinwheels where the wind comes through
	for i, p in { { 25, -14 }, { -25, -18 }, { 60, -34 }, { -60, -30 }, { 61, -96 }, { -59, -100 }, { 24, -112 }, { -22, -114 }, { 59, -156 }, { -59, -178 }, { 104, -114 }, { -104, -114 } } do
		w:object(p[1], 0, p[2], Kit.facing(p[1], p[2], 0, -60 - (if i > 8 then 115 else 0)), function()
			Props.pinwheel(w, 5 + i % 3 * 1.6, 5 + i % 2 * 1.6, BRIGHT[i % 3 + 1], if i % 2 == 0 then "cream" else SOFT[BRIGHT[i % 3 + 1]])
		end)
	end
	for i, f in { { 27, -20 }, { -57, -20 }, { 56, -58 }, { -56, -70 }, { 23, -119 }, { -24, -108 }, { 54, -132 }, { 62, -188 }, { -62, -196 } } do
		frog(w, f[1], f[2], 0.9 + i % 3 * 0.2, SOFT[BRIGHT[i % 3 + 1]])
	end
	-- long streamers over the houses
	for i, p in { { -34, -6, 24 }, { 36, -8, 28 }, { 82, -120, 30 }, { -82, -120, 26 }, { 58, -180, 30 }, { -58, -206, 28 } } do
		w:object(p[1], 0, p[2], 0, function()
			Props.pennant(w, p[3], 14, ({ "clothRed", "clothTeal", "clothGold" })[i % 3 + 1], "cream")
		end)
	end
	w:alwaysColour(function()
		for i, p in { { -22, 88 }, { 22, 88 }, { -31, 52 }, { 31, 46 } } do
			w:object(p[1], 0, p[2], Kit.facing(p[1], p[2], 0, 66), function()
				Props.pinwheel(w, 6.5, 6.4, BRIGHT[i % 3 + 1], "cream")
			end)
		end
		for i, p in { { -30, 28, 22 }, { 31, 27, 22 } } do
			w:object(p[1], 0, p[2], 0, function()
				Props.pennant(w, p[3], 12, if i == 1 then "clothRed" else "clothTeal", "cream")
			end)
		end
		frog(w, 14, 78, 1.1, "mint")
		frog(w, -12, 34, 0.9, "honey")
		w:object(-27, 0, 63, Kit.facing(-27, 63, 0, 66), function()
			Props.stall(w, "clothRed", "cream", { "amber", "red", "teal" })
		end)
		w:object(28, 0, 66, Kit.facing(28, 66, 0, 66), function()
			Props.bench(w)
		end)
	end)
end

return function(w: W)
	colours(w)
	ground(w)
	play(w)
	town(w)
	forest(w)
	stream(w)
	greatCrane(w)
	gate(w)
	Stage.home(w, 30, 84)
	-- cranes that wait beside the paths
	for _, c in {
		{ -24, 0, -4, 0.9 }, { 26, 0, -9, 0.8 }, { -62, 0, -38, 0.9 }, { 61, 0, -82, 1 }, { -61, 0, -86, 0.8 }, { 22, 0, -117, 0.9 }, { 56, 0, -150, 0.9 }, { -54, 0, -204, 1 }, { 168, 0, -30, 1 }, { -170, 0, -92, 0.9 }, { 86, 0, -114, 0.8 },
	} do
		shyCrane(w, c[1], c[2] + 0.3, c[3], c[4], w:pick({ "cream", "amber", "rose" }), w:pick({ "honey", "coral", "mint" }))
	end
	w:alwaysColour(function()
		shyCrane(w, -20, 0.3, 40, 1, "cream", "rose")
		shyCrane(w, 24, 0.3, 50, 0.9, "amber", "honey")
	end)
	Stage.sky(w, { base = "sheetEdge" })
	Stage.birds(w, "cream")
	Stage.marks(w)
end
