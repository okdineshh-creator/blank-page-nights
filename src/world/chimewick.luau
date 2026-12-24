--!strict
-- Area 1 and the hub. A night city inside a giant open book: book roofs, ink canals, lantern bridges, bells.
-- The square (z above 15) always keeps its colour. The fight ground beyond the barrier starts wiped.
-- Landmark: the Great Bell. Moves: bells, lanterns, paper boats. Joke: the bell in earmuffs.
local Kit = require(script.Parent.Kit)
local Props = require(script.Parent.Props)
type W = Kit.Kit

local COVERS = { "roofRed", "roofTeal", "roofPlum", "roofBlue", "roofOchre" }
local WALLS = { "wallCream", "wallPeach", "wallRose", "wallBlue" }
local LAMPS = { "lamp", "lampRose", "lamp", "lampTeal" }

local function colours(w: W)
	w:palette(Props.palette)
	w:palette({
		roofRed = "C23A48 roof", roofTeal = "1E8A8C roof", roofPlum = "8A3A86 roof", roofBlue = "4A48B0 roof", roofOchre = "E0952F roof",
		wallCream = "F6E6C8 wall", wallPeach = "F2CDA4 wall", wallRose = "EDB9B0 wall", wallBlue = "BFC9EA wall",
		lampRose = "FF8E8A light neon", lampTeal = "7FF0DC light neon",
		page = "CDB690 ground", pageLight = "DCC8A2 ground", street = "8779A8 path", streetLight = "A99BC8 path", pave = "BF8F7C path", paveLight = "F0DAB2 path", desk = "3A2348 sky2", altarFloor = "4A3C78 path", bellMetal = "6E4A34 roof", mosaic = "F0DEB6 path", mosaicBlue = "3C5FA8 path",
		ribbon = "C93348 cloth", ribbonEdge = "F2BE54 trim", text = "4A3A62 trim", initial = "C93348 cloth",
		featherA = "F6E6C8 cloth", featherB = "8FD0D8 cloth", bark = "4A3048 wood",
		leafRed = "E0574A leaf", leafPink = "F08FB0 leaf", leafGold = "F0A23C leaf", leafTeal = "3F9E8E leaf",
		cloudNear = "F2A9B4 sky2", cloudFar = "B07AB8 sky2", cloudEdge = "3A2560 trim", moon = "FFEFC8 light neon", star = "FFE08A light neon",
		cutNear = "4A3478 sky2", cutMid = "6A4A96 sky2", cutFar = "9468AC sky2",
		cover = "5A1F3E roof", coverDark = "431530 roof", glowSound = "F5C542 light neon", glowPink = "FF6FAE light neon",
	})
end

-- ───────────── the page everything stands on ─────────────
local function ground(w: W)
	-- flat middle, in tiles so colour can spread over it
	for ix = -3, 3 do
		for iz = 0, 4 do
			w:object(ix * 54, 0, 0 - iz * 54 - 12, 0, function()
				w:box(54, 2, 54, 0, -1.3, 0, "page", { tint = ((ix + iz) % 2) * 0.05, shade = false })
			end)
		end
	end
	-- the pages rise on both sides like an open book, with lines of writing
	for side = -1, 1, 2 do
		local x, y, wide = 189, -0.3, 52
		for i, tilt in { 7, 15, 25, 38 } do
			local a = math.rad(tilt)
			for part = 0, 1 do
				w:object(side * (x + wide / 2 * math.cos(a)), y + wide / 2 * math.sin(a), 30 - part * 190 - 60, 0, function()
					w:box(wide + 1, 2, 190, 0, -1, 0, "pageLight", { r = { 0, 0, side * tilt }, tint = (i % 2) * 0.04, shade = false })
					for line = 1, 3 do
						local lx = (line - 2) * 14
						w:box(1.6, 0.5, w:rand(110, 168), side * lx * math.cos(a), lx * math.sin(a) + 0.15, w:rand(-10, 10), "text", { r = { 0, 0, side * tilt }, shade = false })
					end
				end)
			end
			x += wide * math.cos(a)
			y += wide * math.sin(a)
		end
	end
	-- the ribbon bookmark is the main road
	local function ribbon(z0: number, z1: number)
		w:object(0, 0, (z0 + z1) / 2, 0, function()
			w:colourFirst()
			local long = z0 - z1
			w:box(17, 0.4, long, 0, -0.16, 0, "ribbonEdge", { shade = false })
			w:box(14, 0.4, long, 0, -0.1, 0, "ribbon", { shade = false })
		end)
	end
	ribbon(14, -13)
	ribbon(-107, -128)
	ribbon(-222, -290)
	-- side roads
	for side = -1, 1, 2 do
		w:object(side * 57, 0, -60, 0, function()
			w:colourFirst()
			w:box(22, 0.4, 16, 0, -0.14, 0, "street", { shade = false })
		end)
	end
end

-- a fight circle: rings like the ripples of a bell
local function circle(w: W, x: number, z: number, first: boolean?)
	w:object(x, 0, z, 0, function()
		if first then
			w:colourFirst()
		end
		w:cyl(99, 0.5, 0, -0.39, 0, "ink", { shade = false })
		w:cyl(96.5, 0.5, 0, -0.34, 0, "street", { shade = false })
		w:cyl(82, 0.5, 0, -0.30, 0, "ink", { shade = false })
		w:cyl(80.6, 0.5, 0, -0.27, 0, "streetLight", { shade = false })
		w:cyl(52, 0.5, 0, -0.24, 0, "ink", { shade = false })
		w:cyl(50.6, 0.5, 0, -0.21, 0, "mosaic", { shade = false })
		w:cyl(24, 0.5, 0, -0.18, 0, "ribbonEdge", { shade = false })
		w:cyl(22.4, 0.5, 0, -0.15, 0, "mosaicBlue", { shade = false })
		-- a bell in the middle
		w:cyl(9, 0.5, 0, -0.12, 0.5, "ribbonEdge", { shade = false })
		w:box(12, 0.5, 5, 0, -0.12, 4, "ribbonEdge", { shade = false })
		w:box(15, 0.5, 1.6, 0, -0.12, 6.6, "ribbonEdge", { shade = false })
		w:cyl(3, 0.5, 0, -0.12, 8.6, "ribbonEdge", { shade = false })
		for i = 1, 16 do
			w:put(0, 0, 0, i * 22.5, function()
				w:box(1, 0.5, 14, 0, -0.2, -33, "ink", { shade = false })
			end)
		end
		-- low posts with ropes of light around the edge
		w:around(8, 53, function(i)
			w:post(1.1, 2.6, 0, 0, 0, "timber")
			w:ball(1.3, 1.3, 1.3, 0, 3, 0, LAMPS[i % 4 + 1])
		end, 22.5, 382.5)
	end)
end

-- ───────────── the hub square ─────────────
local HX, HZ = 0, 70

-- something that stands at x, z and looks at the middle of the square
local function facing(w: W, x: number, z: number, fn: () -> ())
	w:object(x, 0, z, Kit.facing(x, z, HX, HZ), fn)
end

local GATES = {
	{ id = "saltstair", x = -79, z = 88, cover = "gateSea", glow = "gateWater", name = "Saltstair Harbor" },
	{ id = "kilnDeep", x = -83, z = 67, cover = "gateBlack", glow = "gateGlass", name = "Kiln Deep" },
	{ id = "paperwood", x = -77, z = 46, cover = "roofRed", glow = "gatePaper", name = "Paperwood" },
	{ id = "kiteReach", x = 80, z = 50, cover = "gateSky", glow = "gateStorm", name = "Kite Reach" },
	{ id = "mirrorwinter", x = 84, z = 71, cover = "gateIce", glow = "gateFrost", name = "Mirrorwinter" },
	{ id = "sleepingGiant", x = 79, z = 92, cover = "gateMoss", glow = "gateEarth", name = "Sleeping Giant" },
}

-- what pops up on top of each gate
local TOPPERS: { [string]: (W) -> () } = {
	paperwood = function(w)
		for _, t in { { -3.2, 5.5, "roofOchre" }, { 0, 8, "roofRed" }, { 3.2, 6, "roofTeal" } } do
			local x, h, c = t[1] :: number, t[2] :: number, t[3] :: string
			w:post(0.5, 1.4, x, 0, 0, "timber")
			w:spire(3.4, h * 0.6, 3.4, x, 1, 0, c)
			w:spire(2.5, h * 0.55, 2.5, x, h * 0.42, 0, c, { tint = 0.16 })
		end
	end,
	kilnDeep = function(w)
		w:post(6, 3.4, 0, 0, 0, "stoneDark")
		w:post(4.4, 1.8, 0, 3.4, 0, "gateBlack", { tint = 0.12 })
		w:post(2, 4, 0, 5, 0, "stoneDark")
		w:post(2.8, 0.7, 0, 9, 0, "gateGlass")
		w:box(2.4, 2, 0.6, 0, 1.6, -2.8, "gateGlass")
	end,
	saltstair = function(w)
		w:put(0, 1.4, 0, 0, function()
			w:on(6.4, 1.9, 2.8, 0, 0, 0, "bark", { tint = 0.3 })
			w:wedge(2.8, 1.9, 2.2, 4.3, 0, 0, "bark", { r = { 180, 90, 0 }, tint = 0.3 })
			w:wedge(2.8, 1.9, 2.2, -4.3, 0, 0, "bark", { r = { 180, -90, 0 }, tint = 0.3 })
			w:post(0.5, 8, 0, 1.8, 0, "timber")
			w:box(5, 4.4, 0.4, 0, 5.8, -0.4, "wallCream")
			w:box(5.4, 0.4, 0.5, 0, 8.1, -0.4, "timber")
		end)
	end,
	kiteReach = function(w)
		w:put(0, 5.6, 0, 0, function()
			w:box(4.4, 4.4, 0.4, 0, 0, 0, "roofOchre", { r = { 0, 0, 45 } })
			w:box(0.35, 6.2, 0.5, 0, 0, -0.1, "timber")
			w:box(6.2, 0.35, 0.5, 0, 0, -0.1, "timber")
			w:bar(0, -3, 0, 1.6, -4.4, 0, 0.8, "roofRed")
			w:bar(1.6, -4.4, 0, 0.4, -5.6, 0, 0.8, "gateStorm")
		end, 0, 10)
	end,
	mirrorwinter = function(w)
		for _, c in { { 0, 9, 2.4, 0 }, { -2.4, 6, 1.9, 14 }, { 2.4, 6.6, 1.9, -12 }, { -4, 3.4, 1.3, 26 }, { 4, 3.6, 1.3, -26 } } do
			w:put(c[1], 0, 0, 0, function()
				w:on(c[3], c[2] * 0.7, c[3], 0, 0, 0, "gateIce", { m = "ice" })
				w:spire(c[3], c[2] * 0.3, c[3], 0, c[2] * 0.7, 0, "white", { m = "ice" })
			end, 0, c[4])
		end
	end,
	sleepingGiant = function(w)
		w:ball(6, 6, 6, 0, 1.6, 0, "gateMoss")
		w:ball(2.2, 2.2, 2.2, 0, 1.8, -3.1, "gateMoss", { tint = 0.15 })
		for side = -1, 1, 2 do
			w:box(1.7, 0.35, 0.3, side * 1.5, 3, -2.6, "ink")
		end
		w:post(0.4, 2, 1, 4.2, 0, "timber")
		w:ball(2.4, 2.4, 2.4, 1, 7, 0, "leafGold")
	end,
}

-- An area gate: a standing book as tall as a house with a lit doorway cut in its cover.
-- The game hides Lock when the area is open and dims Portal while it is not.
local function gate(w: W, g: any)
	facing(w, g.x, g.z, function()
		local sealed = g.id == "sleepingGiant"
		w:post(17, 0.7, 0, 0, 0, "stone", { solid = true })
		w:post(14.6, 0.6, 0, 0.7, 0, "stoneDark", { solid = true })
		w:put(0, 1.3, 0, 0, function()
			w:on(13, 21, 0.9, 0, 0, 2.4, g.cover, { tint = -0.1 })
			w:on(12, 20, 3, -0.2, 0.5, 0.6, "pages")
			w:on(13, 21, 0.9, 0, 0, -1.2, g.cover)
			w:post(4.6, 21, 6.4, 0, 0.6, g.cover, { tint = -0.14 })
			for _, y in { 2.6, 10, 17.4 } do
				w:post(4.9, 0.7, 6.4, y, 0.6, "gold")
			end
			-- gold frame and corners on the cover
			for _, e in { { 0, 0.6, 12.2, 0.5 }, { 0, 19.9, 12.2, 0.5 } } do
				w:on(e[3], e[4], 0.3, e[1], e[2], -1.75, "gold")
			end
			w:on(0.5, 19.8, 0.3, -5.9, 0.6, -1.75, "gold")
			w:on(0.5, 19.8, 0.3, 5.9, 0.6, -1.75, "gold")
			-- the doorway
			w:on(8, 9.4, 0.4, 0, 0, -1.7, "gold")
			w:cyl(8, 0.4, 0, 9.4, -1.7, "gold", { r = { 90, 0, 0 } })
			w:named("Portal_" .. g.id, function()
				w:on(6.6, 9.3, 0.5, 0, 0, -1.76, if sealed then "ink" else g.glow)
				w:cyl(6.6, 0.5, 0, 9.3, -1.76, if sealed then "ink" else g.glow, { r = { 90, 0, 0 } })
			end)
			w:light(0, 7, -6, g.glow, 22, if sealed then 0.4 else 1.3)
			-- a round jewel above it
			w:cyl(4.4, 0.4, 0, 16.6, -1.75, "gold", { r = { 90, 0, 0 } })
			w:cyl(3.3, 0.5, 0, 16.6, -1.8, g.glow, { r = { 90, 0, 0 } })
			if sealed then
				w:named("Lock_" .. g.id, function()
					for i = -1, 1, 2 do
						w:box(16.5, 0.9, 0.7, 0, 8, -2.3, "stone", { r = { 0, 0, i * 32 } })
					end
					w:box(3.8, 3.4, 1.2, 0, 7.6, -2.7, "gold")
					w:box(0.7, 1.4, 1.3, 0, 7.4, -2.8, "ink")
				end)
			end
			w:put(0, 21, 0.6, 0, function()
				TOPPERS[g.id](w)
			end)
		end)
		w:put(0, 1.4, -7.2, 0, function()
			w:box(12.4, 2.5, 0.5, 0, 0.6, 0, "ink", { r = { 16, 0, 0 } })
			w:sign(11.8, 2.2, 0, 0.6, -0.3, g.name, "goldPale", "title", { 16, 0, 0 })
		end)
		w:mark("gate_" .. g.id, 0, 6, -7, { 14, 12, 9 })
	end)
end

local function plate(w: W, wide: number, z: number, text: string)
	w:put(0, 0, z, 0, function()
		w:box(wide, 2.4, 0.5, 0, 1.4, 0, "ink", { r = { 16, 0, 0 } })
		w:sign(wide - 0.6, 2.1, 0, 1.4, -0.3, text, "goldPale", "title", { 16, 0, 0 })
	end)
end

local function altar(w: W)
	facing(w, -50, 32, function()
		w:post(26, 0.7, 0, 0, 0, "stone", { solid = true })
		w:post(21, 0.7, 0, 0.7, 0, "stoneDark", { solid = true })
		w:post(20, 0.12, 0, 1.4, 0, "glowSound")
		w:post(19, 0.14, 0, 1.44, 0, "altarFloor", { solid = true })
		w:post(12.6, 0.12, 0, 1.5, 0, "glowSound")
		w:post(11.8, 0.14, 0, 1.54, 0, "altarFloor", { tint = 0.1 })
		-- the desk and the great open book
		w:post(6, 1.6, 0, 1.6, 0, "stoneDark")
		w:post(3, 3, 0, 3, 0, "gold")
		w:put(0, 7, 0, 0, function()
			for side = -1, 1, 2 do
				w:box(6.6, 0.4, 8.4, side * 3.1, -0.2, 0, "roofRed", { r = { 0, 0, side * 14 } })
				w:box(6, 1, 7.8, side * 2.95, 0.45, 0, "pages", { r = { 0, 0, side * 14 } })
				for _, z in { -2, -0.4, 1.2 } do
					w:box(4.2, 0.1, 0.55, side * 3, 1.05, z, "glowSound", { r = { 0, 0, side * 14 } })
				end
			end
			w:light(0, 4, 0, "glowSound", 32, 1.7)
		end, 22)
		-- books that circle it
		w:put(0, 13, 0, 0, function()
			w:moving("spin", 1, 26, function()
				w:around(6, 8.4, function(i)
					w:put(0, (i % 2) * 2, 0, 0, function()
						local c = COVERS[(i - 1) % #COVERS + 1]
						w:box(2.6, 3.6, 0.3, 0, 0, -0.55, c)
						w:box(2.3, 3.2, 0.8, 0.05, 0, 0, "pages")
						w:box(2.6, 3.6, 0.3, 0, 0, 0.55, c)
					end, 12)
				end)
			end)
		end)
		-- four great quills around the floor
		w:around(4, 10.4, function()
			w:post(2.6, 1.6, 0, 1.4, 0, "ink")
			w:put(0, 3, 0, 0, function()
				w:post(0.6, 15, 0, 0, 0, "gold")
				w:box(0.25, 10, 2.8, 0, 11.5, 1.2, "featherA", { r = { -8, 0, 0 } })
				w:box(0.25, 7.5, 2, 0, 12, -0.9, "featherB", { r = { 8, 0, 0 } })
			end, -8)
		end, 45, 315)
		w:mark("altar", 0, 4, -8, { 18, 10, 14 })
		plate(w, 10, -12.6, "Book Altar")
	end)
end

local SHELF = { "roofRed", "roofTeal", "roofOchre", "roofBlue", "wallRose", "roofPlum", "wallCream" }
local function shelf(w: W, sx: number, rows: number, high: number, sz: number, dark: string)
	w:on(sx + 1.4, rows * high + 1, sz, 0, 0, sz / 2, dark)
	for r = 1, rows do
		local y = (r - 1) * high + 0.8
		local x = -sx / 2
		while x < sx / 2 - 0.8 do
			local wide = math.min(w:rand(1.4, 3), sx / 2 - x)
			w:on(wide - 0.1, high * w:rand(0.6, 0.84), 0.9, x + wide / 2, y, -0.2, w:pick(SHELF), { shade = false })
			x += wide
		end
		w:on(sx + 1.8, 0.5, 1.5, 0, y - 0.5, -0.2, "timber")
	end
end

local function library(w: W)
	facing(w, 54, 31, function()
		w:on(36, 0.7, 17, 0, 0, 1, "stone", { solid = true })
		w:on(31, 0.7, 13, 0, 0.7, 2.6, "stoneDark", { solid = true })
		-- two towers of shelves
		for side = -1, 1, 2 do
			w:put(side * 11.4, 1.4, 0.6, side * -10, function()
				shelf(w, 8.4, 5, 4.8, 7, "libraryDark")
				w:on(11, 1, 9, 0, 24.8, 3.4, "gold")
				w:put(0, 25.8, 3.4, 0, function()
					Props.bookRoof(w, 9.4, 7, 7, 0, "roofBlue", "libraryDark", 1.4)
					w:cyl(3.4, 0.4, 0, 2.6, -3.5, "libraryGlow", { r = { 90, 0, 0 } })
				end)
			end)
		end
		-- the doorway: a bright wing above, a burning archive below
		w:put(0, 1.4, 1.6, 0, function()
			w:on(14, 17, 2.4, 0, 0, 1.6, "libraryDark")
			w:cyl(14, 2.4, 0, 17, 1.6, "libraryDark", { r = { 90, 0, 0 } })
			w:on(11.4, 16.8, 0.5, 0, 0, 0.3, "gold")
			w:cyl(11.4, 0.5, 0, 16.8, 0.3, "gold", { r = { 90, 0, 0 } })
			w:on(9.8, 16.8, 0.6, 0, 0, 0.15, "libraryGlow")
			w:cyl(9.8, 0.6, 0, 16.8, 0.15, "libraryGlow", { r = { 90, 0, 0 } })
			w:on(9.8, 5, 0.7, 0, 0, 0.1, "libraryFire")
			w:on(9.8, 1, 0.72, 0, 5, 0.1, "lampRose")
			w:light(0, 14, -6, "libraryGlow", 36, 1.7)
			w:light(0, 3, -6, "libraryFire", 24, 1.4)
			for side = -1, 1, 2 do
				w:put(side * 5.4, 0, 0, side * -66, function()
					w:on(5, 17, 0.7, -side * 2.5, 0, 0, "roofBlue")
					for _, y in { 1, 9 } do
						w:on(3.9, 7, 0.9, -side * 2.5, y, 0, "gold")
						w:on(3.2, 6.3, 1, -side * 2.5, y + 0.35, 0, "roofBlue", { tint = 0.12 })
					end
				end)
			end
			-- the eye of the library
			w:put(0, 27, 1.4, 0, function()
				w:ball(4.4, 4.4, 4.4, 0, 0, 0, "libraryGlow")
				w:moving("spin", 1, 18, function()
					w:put(0, 0, 0, 0, function()
						w:ring(12, 4.1, 0.6, 0.6, -0.3, "gold")
					end, 70)
				end)
			end)
		end)
		-- books that climb into the sky
		w:put(0, 33, 4, 0, function()
			w:moving("spin", 1, 48, function()
				for i = 1, 12 do
					w:put(0, i * 5.4, 0, i * 47, function()
						w:put(0, 0, -(13 - i * 0.45), 0, function()
							local c = COVERS[i % #COVERS + 1]
							w:box(4.4, 1.5, 3.2, 0, 0, 0, c, { shade = false })
							w:box(4.2, 1, 3.3, 0.2, 0, 0, "pages", { shade = false })
						end, 14)
					end)
				end
			end)
		end)
		w:mark("library", 0, 6, -9, { 18, 12, 14 })
		plate(w, 15, -9.4, "The Endless Library")
	end)
end

local function rebirthBell(w: W)
	facing(w, -60, 112, function()
		w:post(23, 0.7, 0, 0, 0, "stone", { solid = true })
		w:post(18.6, 0.7, 0, 0.7, 0, "stoneDark", { solid = true })
		w:post(17.4, 0.12, 0, 1.4, 0, "glowPink")
		w:post(16.4, 0.14, 0, 1.44, 0, "altarFloor")
		-- a round moon gate holding the bell
		w:put(0, 15.4, 0, 0, function()
			w:put(0, 0, 0, 0, function()
				w:ring(20, 11.4, 2.6, 3.4, -1.7, "roofPlum")
				w:ring(20, 10.8, 0.6, 3.8, -1.9, "gold")
			end, 90)
			w:put(0, 10.6, 0, 0, function()
				w:moving("swing", 7, 4.6, function()
					w:post(1.2, 2.4, 0, -2.6, 0, "iron")
					w:put(0, -2.4, 0, 0, function()
						Props.bell(w, 12.5)
					end)
				end)
			end)
			w:light(0, -4, -5, "glowPink", 30, 1.2)
			-- two paper wings, one for each life
			for side = -1, 1, 2 do
				for i = 1, 4 do
					w:box(9 - i * 1.1, 2.1, 0.5, side * (15.6 - i * 0.7), 8 - i * 3, 0.6, "pages", { r = { 0, 0, side * (38 - i * 13) } })
				end
			end
		end)
		w:on(7, 2.6, 5, 0, 1.4, 0, "stone")
		w:mark("rebirth", 0, 4, -8, { 16, 10, 12 })
		plate(w, 11, -11.4, "Rebirth Bell")
	end)
end

-- three open scrolls for the leaderboards. The screen thread writes on the marks
local function boards(w: W)
	for _, b in { { "boardPower", "Power", 62, 114 }, { "boardInk", "Ink", 47, 126 }, { "boardWaves", "Waves", 29, 134 } } do
		facing(w, b[3] :: number, b[4] :: number, function()
			w:on(16, 0.7, 5, 0, 0, 0, "stone", { solid = true })
			for side = -1, 1, 2 do
				w:post(1, 18, side * 7.4, 0.7, 0.8, "timber")
				w:ball(2, 2, 2, side * 7.4, 19, 0.8, "gold")
			end
			w:on(13, 14, 0.5, 0, 2.6, 0, "pages")
			w:cyl(2, 15.4, 0, 16.8, 0.2, "roofRed", { r = { 0, 0, 90 } })
			w:cyl(2, 15.4, 0, 2.4, 0.2, "roofRed", { r = { 0, 0, 90 } })
			w:sign(9, 2.6, 0, 14.4, -0.35, b[2] :: string, "ink", "title")
			w:mark(b[1] :: string, 0, 8.2, -0.3, { 11.6, 9.4, 0.2 })
			w:light(0, 12, -5, "lamp", 18, 0.8)
		end)
	end
end

local function plaza(w: W)
	w:put(HX, 0, HZ, 0, function()
		w:object(0, 0, 0, 0, function()
			w:cyl(90, 0.6, 0, -0.55, 0, "inkWater", { shade = false })
			w:cyl(67, 1.6, 0, -1.06, 0, "ink", { shade = false })
			w:cyl(65.4, 1.6, 0, -1.0, 0, "paveLight", { shade = false })
			w:cyl(50, 1.6, 0, -0.96, 0, "ribbonEdge", { shade = false })
			w:cyl(49, 1.6, 0, -0.93, 0, "pave", { shade = false })
			w:cyl(33, 1.6, 0, -0.89, 0, "ribbonEdge", { shade = false })
			w:cyl(31.6, 1.6, 0, -0.86, 0, "mosaicBlue", { shade = false })
			-- an eight pointed star, gold under cream
			for i = 0, 1 do
				w:box(21.6, 0.3, 21.6, 0, -0.17 + i * 0.01, 0, "ribbonEdge", { r = { 0, i * 45, 0 }, shade = false })
			end
			for i = 0, 1 do
				w:box(20, 0.3, 20, 0, -0.13 + i * 0.01, 0, "mosaic", { r = { 0, i * 45, 0 }, shade = false })
			end
			w:cyl(13, 0.3, 0, -0.09, 0, "ribbonEdge", { shade = false })
			w:cyl(11.6, 0.3, 0, -0.06, 0, "ribbon", { shade = false })
			w:cyl(3, 0.3, 0, -0.03, 0, "ribbonEdge", { shade = false })
			w:around(16, 28.8, function()
				w:cyl(2.2, 0.3, 0, -0.12, 0, "mosaicBlue", { shade = false })
			end, 11.25, 371.25)
			w:around(16, 20.6, function(i)
				w:cyl(1.6, 0.3, 0, -0.1, 0, if i % 2 == 0 then "ribbonEdge" else "roofTeal", { shade = false })
			end)
		end)
		-- the terrace around the canal
		w:object(0, 0, 0, 0, function()
			w:ring(24, 71, 54, 2, -2.03, "pave", { shade = false }, 42, 318)
			w:ring(6, 52, 16, 2, -2.03, "pave", { shade = false }, -42, 42)
			w:ring(30, 45.4, 2.2, 2.3, -2.05, "paveLight", { shade = false })
			w:ring(30, 33.6, 1, 1.1, -0.95, "paveLight", { shade = false })
		end)
	end)
	-- coloured roads from the star to every place, over lantern bridges
	for _, s in { { 0, 15, 20, "ribbon", "roofRed" }, { -50, 32, 10, "pathGold", "roofOchre" }, { 54, 31, 10, "pathBlue", "roofBlue" }, { -60, 112, 10, "pathRose", "roofPlum" }, { 47, 126, 10, "pathTeal", "roofTeal" }, { -83, 67, 14, "pathCream", "roofTeal" }, { 84, 71, 14, "pathCream", "roofPlum" } } do
		local tx, tz, wide = s[1] :: number, s[2] :: number, s[3] :: number
		local far = math.sqrt((tx - HX) ^ 2 + (tz - HZ) ^ 2)
		w:object(HX, 0, HZ, Kit.facing(HX, HZ, tx, tz), function()
			w:box(wide + 1.2, 0.3, 9, 0, -0.18, -28.8, "ribbonEdge", { shade = false })
			w:box(wide, 0.3, 9.4, 0, -0.11, -28.8, s[4] :: string, { shade = false })
			local rest = far - 46 - 9
			if rest > 2 then
				w:box(wide + 1.2, 0.3, rest, 0, -0.16, -46 - rest / 2, "ribbonEdge", { shade = false })
				w:box(wide, 0.3, rest, 0, -0.1, -46 - rest / 2, s[4] :: string, { shade = false })
			end
			w:put(0, 0, -39.6, 0, function()
				Props.bridge(w, 14, wide + 1.6, 1.5, "plank", s[5] :: string, true)
			end)
		end)
	end
end

local function hub(w: W)
	plaza(w)
	for _, g in GATES do
		gate(w, g)
	end
	altar(w)
	library(w)
	rebirthBell(w)
	boards(w)
	-- paper boats going round the canal
	w:put(HX, -0.8, HZ, 0, function()
		for i = 1, 5 do
			w:moving("spin", 1, 120, function()
				w:put(0, 0, 0, i * 72, function()
					w:put(0, 0, -39.4, 90, function()
						Props.boat(w, 1.6, if i % 2 == 0 then "wallRose" else "wallCream")
					end)
				end)
			end, 0, 0)
		end
	end)
	for _, t in { { -76, 25, 15 }, { 82, 27, 16 }, { -84, 106, 15 }, { 80, 112, 15 }, { -36, 134, 16 }, { 9, 140, 14 }, { -13, 140, 15 } } do
		w:object(t[1], 0, t[2], w:rand(360), function()
			Props.tree(w, t[3], w:pick({ "leafRed", "leafGold" }), w:pick({ "leafGold", "leafRed", "leafPink" }))
			w:post(6, 1, 0, 0, 0, "stone", { solid = true })
			w:post(5, 0.3, 0, 0.85, 0, "leafTeal", { tint = -0.3 })
		end)
	end
	w:put(HX, 0, HZ, 0, function()
		w:around(6, 31, function()
			w:object(0, 0, 0, 0, function()
				Props.lamp(w, 10, 26)
			end)
		end, 26, 334)
	end)
	-- townsfolk
	for i, f in { { -26, 27, "roofTeal", "leafRed" }, { -21, 25, "roofRed", "roofOchre" }, { 28, 26, "roofBlue", "wallCream" }, { -60, 82, "roofOchre", "roofPlum" }, { 60, 88, "roofPlum", "roofTeal" }, { 63, 84, "roofRed", "roofBlue" }, { 6, 118, "roofTeal", "roofOchre" } } do
		facing(w, f[1] :: number, f[2] :: number, function()
			w:moving("bob", 0.35, 1.3 + i * 0.13, function()
				Props.folk(w, f[3] :: string, f[4] :: string, w:rand(0.85, 1.15))
			end)
		end)
	end
end

-- ───────────── houses ─────────────
local function house(w: W, sx: number, h: number, sz: number, back: boolean)
	Props.house(w, {
		sx = sx, h = h, sz = sz, wall = w:pick(WALLS), roof = w:pick(COVERS), door = w:pick(COVERS), back = back,
		chimney = w:rand() < 0.5, bell = w:rand() < 0.4,
	})
end

local function town(w: W)
	-- behind the area gates, between the square and the fight ground. Seen from both sides
	w:alwaysColour(function()
		for _, h in { { -47, -3, 16 }, { -61, 1, 12 }, { -75, 10, 17 }, { -90, 24, 13 }, { 47, -3, 13 }, { 61, 1, 17 }, { 75, 10, 12 }, { 90, 24, 16 } } do
			facing(w, h[1], h[2], function()
				house(w, 10, h[3], 9, true)
			end)
		end
		-- around the square
		for _, h in { { -100, 44, 18 }, { -104, 62, 13 }, { -103, 81, 20 }, { -98, 100, 14 }, { -87, 118, 19 }, { -71, 132, 14 }, { -53, 143, 20 }, { -33, 151, 15 }, { 101, 44, 14 }, { 106, 64, 20 }, { 103, 84, 13 }, { 97, 103, 19 }, { 85, 121, 14 }, { 68, 135, 20 }, { 50, 146, 13 }, { 31, 152, 18 } } do
			facing(w, h[1], h[2], function()
				house(w, w:rand(10, 13), h[3], 10, false)
			end)
		end
	end)
	-- the wiped part of town: rows that look at the nearest fight circle
	for _, h in {
		{ 92, -134, 16, 115, -60 }, { 113, -138, 12, 115, -60 },
		{ -84, -136, 13, -115, -60 }, { -105, -138, 18, -115, -60 }, { -127, -136, 12, -115, -60 }, { -148, -127, 16, -115, -60 },
		{ -70, -168, 18, 0, -175 }, { -69, -190, 13, 0, -175 }, { -58, -211, 17, 0, -175 },
		{ 70, -196, 16, 0, -175 }, { 57, -214, 13, 0, -175 },
		{ -118, 2, 12, -115, -60 }, { -140, -1, 17, -115, -60 }, { 118, 2, 16, 115, -60 }, { 140, -1, 12, 115, -60 },
	} do
		w:object(h[1], 0, h[2], Kit.facing(h[1], h[2], h[4], h[5]), function()
			house(w, w:rand(10, 13), h[3], 10, false)
		end)
	end
	-- towers of books
	for _, t in { { -106, -172, 5, 21 }, { 170, -14, 4, 18 }, { -180, -100, 5, 19 }, { -82, -230, 4, 19 }, { 30, -246, 4, 18 } } do
		w:object(t[1], 0, t[2], w:rand(360), function()
			local top = Props.stackTower(w, t[3], t[4], t[4] * 0.8, { w:pick(COVERS), w:pick(COVERS), w:pick(COVERS) }, 8)
			w:put(0, top, 0, 0, function()
				w:post(6, 5, 0, 0, 0, "timber")
				w:post(5, 3.6, 0, 0.7, 0, "glow", { })
				w:spire(10, 8, 10, 0, 5, 0, w:pick(COVERS))
			end)
		end)
	end
	-- houses climbing the pages on both sides
	for side = -1, 1, 2 do
		for row, s in { { 214, 2.9 }, { 248, 12 }, { 284, 27 } } do
			local z = 26 - row * 9
			while z > -250 do
				local x = side * (s[1] + w:rand(-5, 5))
				w:object(x, s[2] - 2, z, Kit.facing(x, z, side * 60, z) + w:rand(-14, 14), function()
					Props.farHouse(w, w:rand(13, 17), w:rand(13, 26), 12, w:pick(WALLS), w:pick(COVERS))
				end)
				z -= w:rand(32, 50)
			end
		end
	end
end

-- ───────────── the Great Bell ─────────────
local function greatBell(w: W)
	w:object(176, 0, -166, Kit.facing(176, -166, 20, 40), function()
		w:colourLast()
		w:post(74, 2, 0, -0.6, 0, "stoneDark")
		w:post(66, 1.6, 0, 1.4, 0, "stone")
		for side = -1, 1, 2 do
			w:put(side * 36, 3, 0, 0, function()
				Props.stackTower(w, 9, 21, 21, if side < 0 then { "roofBlue", "roofRed", "roofOchre" } else { "roofPlum", "roofTeal", "roofRed" }, 12.4, 12)
			end)
		end
		w:put(0, 118, 0, 0, function()
			-- the beam is a giant pen
			w:cyl(9, 98, 0, 0, 0, "timber", { r = { 0, 0, 90 } })
			for _, x in { -42, -18, 18, 42 } do
				w:cyl(10.4, 2.8, x, 0, 0, "gold", { r = { 0, 0, 90 } })
			end
			w:put(49, 0, 0, 0, function()
				w:spire(8.6, 19, 6, 0, 0, 0, "gold")
			end, 0, -90)
			-- a book roof over it
			w:put(0, 6, 0, 90, function()
				Props.bookRoof(w, 28, 24, 86, 0, "roofRed", "wallCream", 4)
			end)
			w:moving("swing", 4, 6.5, function()
				w:post(6, 10, 0, -14, 0, "iron")
				w:put(0, -10, 0, 0, function()
					Props.bell(w, 47)
					w:cyl(39.4, 1.9, 0, -27, 0, "goldDeep")
					w:cyl(44.4, 1.6, 0, -36.9, 0, "goldDeep")
				end)
			end)
			w:light(0, -46, -16, "glowSound", 60, 1.6)
		end)
	end)
	-- the joke: one small bell that would rather not
	w:object(27, 0, -121, 150, function()
		w:post(0.8, 9, -2.6, 0, 0, "timber")
		w:post(0.8, 9, 2.6, 0, 0, "timber")
		w:box(7, 0.8, 0.9, 0, 9, 0, "timber")
		w:put(0, 8.6, 0, 0, function()
			Props.bell(w, 3.8, true)
			w:cyl(1.9, 0.9, -1.75, -2.1, 0, "leafRed", { r = { 0, 0, 90 } })
			w:cyl(1.9, 0.9, 1.75, -2.1, 0, "leafRed", { r = { 0, 0, 90 } })
			w:box(3.4, 0.4, 0.5, 0, -0.5, 0, "leafRed")
			w:ball(0.4, 0.4, 0.4, -0.5, -2.2, -1.25, "ink")
			w:ball(0.4, 0.4, 0.4, 0.5, -2.2, -1.25, "ink")
		end)
		w:box(5.4, 2, 0.3, 0, 1.8, -0.3, "wallCream")
		w:sign(5, 1.8, 0, 1.8, -0.5, "Do not ring", "ink", "label")
	end)
end

-- ───────────── canals and small life in the fight town ─────────────
local function canals(w: W)
	for side = -1, 1, 2 do
		w:object(side * 100, 0, -112, 0, function()
			w:box(150, 0.5, 11, side * 22, -0.28, 0, "stone", { r = { 0, side * 6, 0 }, shade = false })
			w:box(150, 0.5, 9, side * 22, -0.2, 0, "inkWater", { r = { 0, side * 6, 0 }, shade = false })
			w:put(side * 14, 0, -0.8, side * 6, function()
				Props.bridge(w, 14, 9, 1.6, "plank", if side < 0 then "roofRed" else "roofTeal", true)
			end)
			w:put(side * -34, 0, 6, side * 6 + 90, function()
				w:moving("bob", 0.25, 3.2, function()
					Props.boat(w, 1.7, "wallCream")
				end)
			end)
		end)
	end
	for _, l in { { 60, -6, 200 }, { -60, -6, 160 }, { 57, -116, 320 }, { -57, -116, 40 }, { 60, -186, 250 }, { -60, -166, 100 }, { 172, -86, 280 }, { -172, -30, 80 } } do
		w:object(l[1], 0, l[2], l[3], function()
			Props.lamp(w, 12, 30)
		end)
	end
	w:object(0, 0, -238, 0, function()
		Props.lanternRope(w, -60, 20, 8, 60, 20, 8, 7, 9, LAMPS)
		w:post(0.8, 20, -60, 0, 8, "timber")
		w:post(0.8, 20, 60, 0, 8, "timber")
	end)
end

-- ───────────── gatehouse on both sides of the barrier ─────────────
local function gatehouse(w: W)
	w:alwaysColour(function()
		for side = -1, 1, 2 do
			w:object(side * 35.4, 0, 14, 0, function()
				w:on(10, 36, 10, 0, 0, 0, "wallCream")
				w:on(11.6, 3, 11.6, 0, 0, 0, "stoneDark")
				for _, y in { 12, 24 } do
					w:on(11, 1, 11, 0, y, 0, "timber")
				end
				for a = -1, 1, 2 do
					for b = -1, 1, 2 do
						w:on(1.2, 36, 1.2, a * 4.9, 0, b * 4.9, "timber")
					end
				end
				for face = 0, 1 do
					w:put(0, 0, 0, face * 180, function()
						Props.window(w, 0, 30.4, -5, 3.4, 5, 1)
						-- a long banner with a gold bell on it
						w:put(0, 10, -5.6, 0, function()
							w:on(5, 15, 0.4, 0, 0, 0, if side < 0 then "ribbon" else "roofBlue")
							w:on(5.6, 0.7, 0.8, 0, 14.6, 0, "gold")
							w:wedge(0.4, 2.5, 2.5, 0, 0, -1.25, if side < 0 then "ribbon" else "roofBlue", { r = { 180, 90, 0 } })
							w:cyl(2.6, 0.5, 0, 9.6, -0.1, "gold", { r = { 90, 0, 0 } })
							w:box(3.6, 0.8, 0.5, 0, 7.9, -0.1, "gold")
							w:cyl(1, 0.5, 0, 7, -0.1, "gold", { r = { 90, 0, 0 } })
						end)
					end)
				end
				w:on(13, 1.4, 13, 0, 36, 0, "gold")
				Props.bookRoof(w, 12, 12, 11, 37.4, if side < 0 then "roofRed" else "roofBlue", "wallCream")
				w:put(side * -1, 35, 8, 0, function()
					w:moving("sway", 5, 3.8, function()
						Props.lantern(w, 3.4, "lamp", 34)
					end)
				end)
			end)
		end
		-- an arch over the barrier, and the name of the area
		w:object(0, 0, 14, 0, function()
			for i = -4, 4 do
				w:box(7.4, 2.6, 3.4, i * 6.7, 42.4 - i * i * 0.36, 0, "timber", { r = { 0, 0, -i * 6.2 } })
				w:box(7.5, 0.6, 3.8, i * 6.7, 43.9 - i * i * 0.36, 0, "gold", { r = { 0, 0, -i * 6.2 } })
			end
			for face = 0, 1 do
				w:put(0, 40.2, 0, face * 180, function()
					w:box(27, 5, 0.8, 0, 0, -2.4, "ink")
					w:box(28, 0.6, 1, 0, 2.6, -2.4, "gold")
					w:box(28, 0.6, 1, 0, -2.6, -2.4, "gold")
					w:sign(25, 4.6, 0, 0, -2.9, "Chimewick", "goldPale", "title")
				end)
			end
		end)
		-- bell-metal shutters with a seal that hums
		w:object(0, 0, 15, 180, function()
			Props.barrier(w, 5, 3, "glowSound", function(pw, ph)
				w:box(pw - 0.3, ph - 0.3, 1.4, 0, 0, 0, "bellMetal", { solid = true })
				w:cyl(ph - 1.6, 0.4, 0, 0, -0.8, "goldDeep", { r = { 90, 0, 0 } })
				w:cyl(ph - 2.6, 0.5, 0, 0, -0.85, "bellMetal", { r = { 90, 0, 0 } })
				w:cyl(3, 0.7, 0, 0, -0.9, "gold", { r = { 90, 0, 0 } })
			end, function()
				w:cyl(19, 0.5, 0, 0, 0, "gold", { r = { 90, 0, 0 } })
				w:cyl(17.6, 0.6, 0, 0, -0.1, "ink", { r = { 90, 0, 0 } })
				w:cyl(13.4, 0.6, 0, 0, -0.2, "glowSound", { r = { 90, 0, 0 } })
				w:cyl(12.4, 0.6, 0, 0, -0.3, "ink", { r = { 90, 0, 0 } })
				w:cyl(8.6, 0.6, 0, 0, -0.4, "glowSound", { r = { 90, 0, 0 } })
				w:cyl(7.6, 0.6, 0, 0, -0.5, "ink", { r = { 90, 0, 0 } })
				-- a bell in the middle
				w:cyl(3.4, 0.6, 0, 1, -0.7, "gold", { r = { 90, 0, 0 } })
				w:box(3.4, 2.2, 0.6, 0, -0.1, -0.7, "gold")
				w:box(4.8, 0.8, 0.7, 0, -1.4, -0.7, "gold")
				w:cyl(1.1, 0.6, 0, -2.1, -0.7, "gold", { r = { 90, 0, 0 } })
			end)
		end)
	end)
	w:mark("barrier", 0, 17, 15, { 60, 34, 3 }, 180)
end

-- ───────────── sky and far away ─────────────
local function cutTown(w: W, z: number, y: number, color: string, high: number)
	w:object(0, y, z, 0, function()
		w:box(900, 24, 2, 0, -12, 0, color, { shade = false })
		local x = -440
		while x < 440 do
			local wide = 30 + w:rand(28)
			local h = high * (0.4 + w:rand(0.7)) * (0.7 + 0.5 * math.abs(x) / 440)
			w:on(wide, h, 2, x + wide / 2, 0, 0, color, { shade = false })
			w:box(wide * 0.74, wide * 0.74, 2, x + wide / 2, h, 0, color, { r = { 0, 0, 45 }, shade = false })
			if w:rand() < 0.7 then
				w:box(3, 5, 2.3, x + wide * 0.4, h * 0.62, 0, "glow")
			end
			x += wide * w:rand(0.95, 1.35)
		end
	end)
end

local function sky(w: W)
	w:far(function()
		w:object(0, -14, -100, 0, function()
			w:box(1900, 8, 1900, 0, 0, 0, "desk", { shade = false })
		end)
		cutTown(w, -330, 0, "cutNear", 40)
		cutTown(w, -400, 10, "cutMid", 62)
		cutTown(w, -480, 24, "cutFar", 88)
		-- a paper moon on a string, with the palace of the last page in front of it
		w:object(-640, 262, -640, 42, function()
			w:colourLast()
			w:cyl(226, 3, 0, 0, 0, "moon", { r = { 90, 0, 0 } })
			w:cyl(236, 2, 0, 0, -3, "cloudEdge", { r = { 90, 0, 0 }, shade = false })
			w:box(1.2, 300, 1.2, 0, 266, 0, "cloudEdge", { shade = false })
		end)
		w:object(-570, 186, -566, 42, function()
			w:colourFirst()
			w:moving("bob", 5, 14, function()
				Props.palace(w, 1.1)
			end)
		end)
		for i, c in { { -250, 120, -440, 3.2 }, { -560, 150, -560, 4.2 }, { 90, 176, -520, 3.6 }, { 330, 214, -480, 3.4 }, { 470, 120, -360, 3.4 }, { -520, 250, -300, 3 } } do
			w:object(c[1], c[2], c[3], Kit.facing(c[1], c[3], 0, 0), function()
				w:moving("drift", 7, 40 + i * 7, function()
					Props.cloud(w, c[4], if i % 2 == 0 then "cloudFar" else "cloudNear", "cloudEdge", 260)
				end, 2)
			end)
		end
		for i = 1, 14 do
			local a = math.rad(-74 + i * 10)
			w:object(math.sin(a) * 460, 150 + w:rand(150), -math.cos(a) * 460, Kit.facing(math.sin(a), -math.cos(a), 0, 0), function()
				w:fine(function()
					w:box(5, 5, 1, 0, 0, 0, "star", { r = { 0, 0, 45 } })
					w:box(9.5, 1.7, 1, 0, 0, 0, "star")
					w:box(1.7, 9.5, 1, 0, 0, 0, "star")
					w:box(0.35, 200, 0.35, 0, 104, 0, "cloudEdge", { shade = false })
				end)
			end)
		end
		-- the Sleeping Giant, asleep on the horizon, breathing
		w:object(560, 0, -520, Kit.facing(560, -520, 0, 0), function()
			w:colourFirst()
			Props.giant(w, 1.15)
		end)
	end)
end

-- the inside of the front cover stands behind the square, with the game's name on it
local function coverWall(w: W)
	w:alwaysColour(function()
		w:object(0, -4, 196, 0, function()
			w:put(0, 0, 0, 0, function()
				w:on(340, 176, 5, 0, 0, 2.5, "cover", { shade = false })
				for _, b in { { 5, 316, 3 }, { 166, 316, 3 }, { 12, 302, 1 }, { 161, 302, 1 } } do
					w:on(b[2], b[3], 1, 0, b[1], -0.4, "gold", { shade = false })
				end
				for side = -1, 1, 2 do
					w:on(3, 164, 1, side * 158, 5, -0.4, "gold", { shade = false })
					w:on(1, 150, 1, side * 151, 12, -0.4, "gold", { shade = false })
				end
				w:sign(236, 48, 0, 116, -0.6, "Blank Page Nights", "goldPale", "title")
				w:cyl(30, 1, 0, 74, -0.6, "gold", { r = { 90, 0, 0 }, shade = false })
				w:cyl(27, 1.2, 0, 74, -0.7, "coverDark", { r = { 90, 0, 0 }, shade = false })
				-- a blank page and a pen
				w:box(12, 16, 1.4, -1, 74, -0.9, "pages", { r = { 0, 0, 6 }, shade = false })
				w:box(1.6, 17, 1.6, 6, 75, -1.2, "gold", { r = { 0, 0, -28 }, shade = false })
			end, 7)
		end)
	end)
end

-- ───────────── what holds people up and keeps them in ─────────────
local function floors(w: W)
	w:mark("floor", 0, -2, -120, { 420, 4, 276 }) -- the fight ground
	w:mark("floor", 0, -2, 90, { 250, 4, 150 }) -- the square
	-- round the square
	w:fence({ { 34, 15 }, { 50, 11 }, { 72, 18 }, { 92, 36 }, { 97, 70 }, { 90, 106 }, { 70, 128 }, { 40, 144 }, { 0, 148 }, { -40, 144 }, { -70, 128 }, { -90, 106 }, { -97, 70 }, { -92, 36 }, { -72, 18 }, { -50, 11 }, { -34, 15 } })
	-- round the fight ground
	w:fence({ { 34, 13 }, { 182, 13 }, { 182, -236 }, { -182, -236 }, { -182, 13 }, { -34, 13 } })
end

return function(w: W)
	colours(w)
	w:palette({
		goldPale = "FFE3A0 light", libraryDark = "33284F wall", libraryGlow = "A9B8FF light neon", libraryFire = "FF8A3C light neon", plank = "B98A5E path",
		pathGold = "E9B44C path", pathBlue = "5C6FD6 path", pathRose = "E07A9A path", pathCream = "EAD9B0 path", pathTeal = "3FA6A0 path",
		gateBlack = "2B2430 roof", gateSea = "17506E roof", gateSky = "5E86D8 roof", gateIce = "8FC4E8 roof", gateMoss = "5F7A3A roof",
		gatePaper = "FF6B5E light neon", gateGlass = "FF8A2E light neon", gateWater = "39B6FF light neon", gateStorm = "B08BFF light neon", gateFrost = "BFF4FF light neon", gateEarth = "B8E05A light neon",
	})
	ground(w)
	circle(w, 0, -60, true)
	circle(w, 115, -60)
	circle(w, -115, -60)
	circle(w, 0, -175)
	w:alwaysColour(function()
		hub(w)
	end)
	gatehouse(w)
	town(w)
	greatBell(w)
	canals(w)
	coverWall(w)
	sky(w)
	floors(w)
end
