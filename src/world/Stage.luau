--!strict
-- What every area has in the same place: floors and fences, ground, road, fight circles, the way back to Chimewick, the
-- towers beside the barrier, and the paper skyline. Each area brings its own colours and shapes.
local Kit = require(script.Parent.Kit)
local Props = require(script.Parent.Props)
type W = Kit.Kit

local Stage = {}

-- colours the skyline needs. An area may override them
Stage.palette = {
	cloudNear = "FFFFFF sky2", cloudFar = "F4F6FF sky2", cloudEdge = "B6C8EC trim", moon = "FFF1BE light neon",
	cutNear = "A5C47E sky2", cutMid = "A3BFD6 sky2", cutFar = "C9D5F0 sky2", snow = "FFFFFF sky2",
	ribbon = "CB3B4C cloth", ribbonEdge = "F4C45C trim", goldPale = "FFE3A0 light",
	homeCover = "4A6DB4 roof", homeGlow = "FFE9A0 light neon",
}

-- ───────────── what holds people up and keeps them in ─────────────
-- square = the big square of the hub instead of a small arrival yard
function Stage.marks(w: W, square: boolean?)
	w:mark("floor", 0, -2, -120, { 420, 4, 276 }) -- the fight ground
	if square then
		w:mark("floor", 0, -2, 90, { 250, 4, 150 })
		w:fence({ { 34, 15 }, { 50, 11 }, { 72, 18 }, { 92, 36 }, { 97, 70 }, { 90, 106 }, { 70, 128 }, { 40, 144 }, { 0, 148 }, { -40, 144 }, { -70, 128 }, { -90, 106 }, { -97, 70 }, { -92, 36 }, { -72, 18 }, { -50, 11 }, { -34, 15 } })
	else
		w:mark("floor", 0, -2, 64, { 130, 4, 100 })
		w:fence({ { 34, 15 }, { 48, 24 }, { 54, 52 }, { 48, 84 }, { 28, 102 }, { 0, 107 }, { -28, 102 }, { -48, 84 }, { -54, 52 }, { -48, 24 }, { -34, 15 } })
	end
	w:fence({ { 34, 13 }, { 182, 13 }, { 182, -236 }, { -182, -236 }, { -182, 13 }, { -34, 13 } })
	w:mark("barrier", 0, 17, 15, { 60, 34, 3 }, 180)
end

-- ───────────── ground ─────────────
-- the fight ground and the arrival yard, in tiles so colour can spread over them. each(x, z, i) may add to a tile
function Stage.ground(w: W, color: string, edge: string, each: ((number) -> ())?)
	local i = 0
	for iz = -2, 4 do
		for ix = -3, 3 do
			if iz >= 0 or math.abs(ix) <= 1 then
				i += 1
				local here = i
				w:object(ix * 54, 0, -iz * 54 - 12, 0, function()
					w:box(54, 2, 54, 0, -1.3, 0, color, { tint = ((ix + iz) % 2) * 0.05 - 0.02, shade = false })
					if each then
						each(here)
					end
				end)
			end
		end
	end
	-- a rim around it all, so the ground never just stops
	for side = -1, 1, 2 do
		w:object(side * 214, 0, -120, 0, function()
			w:box(50, 2, 330, side * 0, -1.7, 0, edge, { r = { 0, 0, side * 6 }, shade = false })
		end)
	end
	w:object(0, 0, -276, 0, function()
		w:box(400, 2, 44, 0, -1.7, 0, edge, { shade = false })
	end)
end

-- the ribbon bookmark is the main road of every area
function Stage.road(w: W, side: string)
	for _, r in { { 100, 14 }, { 14, -13 }, { -107, -128 }, { -222, -290 } } do
		w:object(0, 0, (r[1] + r[2]) / 2, 0, function()
			w:colourFirst()
			local long = r[1] - r[2]
			w:box(17, 0.4, long, 0, -0.17, 0, "ribbonEdge", { shade = false })
			w:box(14, 0.4, long, 0, -0.11, 0, "ribbon", { shade = false })
		end)
	end
	for x = -1, 1, 2 do
		w:object(x * 57, 0, -60, 0, function()
			w:colourFirst()
			w:box(22, 0.4, 16, 0, -0.15, 0, side, { shade = false })
		end)
	end
end

export type Circle = { line: string, rim: string, floor: string, inner: string, disc: string, discEdge: string, spokes: number? }
-- The four fight circles. post() draws one of 8 markers around the edge, sign(i) the picture in the middle, about 20 wide
function Stage.circles(w: W, c: Circle, post: (number, number) -> (), sign: (number) -> ())
	for i, at in { { 0, -60 }, { 115, -60 }, { -115, -60 }, { 0, -175 } } do
		w:object(at[1], 0, at[2], 0, function()
			if i == 1 then
				w:colourFirst()
			end
			w:cyl(99, 0.5, 0, -0.39, 0, c.line, { shade = false })
			w:cyl(96.5, 0.5, 0, -0.34, 0, c.rim, { shade = false })
			w:cyl(82, 0.5, 0, -0.30, 0, c.line, { shade = false })
			w:cyl(80.6, 0.5, 0, -0.27, 0, c.floor, { shade = false })
			w:cyl(51, 0.5, 0, -0.24, 0, c.line, { shade = false })
			w:cyl(49.6, 0.5, 0, -0.21, 0, c.inner, { shade = false })
			w:cyl(25, 0.5, 0, -0.18, 0, c.discEdge, { shade = false })
			w:cyl(23.4, 0.5, 0, -0.15, 0, c.disc, { shade = false })
			local spokes = c.spokes or 12
			for k = 1, spokes do
				w:put(0, 0, 0, k * 360 / spokes, function()
					w:box(0.9, 0.5, 14, 0, -0.2, -33, c.line, { shade = false })
				end)
			end
			sign(i)
			w:around(8, 53, post, 22.5, 382.5)
		end)
	end
end

-- ───────────── the way back ─────────────
-- a standing blue book with a lit doorway, facing the arrival point
function Stage.home(w: W, x: number, z: number)
	w:alwaysColour(function()
		w:object(x, 0, z, Kit.facing(x, z, 0, 66), function()
			w:post(13, 0.6, 0, 0, 0, "stone", { solid = true })
			w:on(9, 14, 0.8, 0, 0.6, 1.8, "homeCover", { tint = -0.1 })
			w:on(8.4, 13.4, 2.2, -0.1, 0.9, 0.5, "pages")
			w:on(9, 14, 0.8, 0, 0.6, -0.9, "homeCover")
			w:post(3.2, 14, -4.4, 0.6, 0.5, "homeCover", { tint = -0.14 })
			for _, y in { 2.4, 11.6 } do
				w:post(3.5, 0.6, -4.4, y, 0.5, "gold")
			end
			w:on(5.6, 6.4, 0.4, 0.3, 0.6, -1.3, "gold")
			w:cyl(5.6, 0.4, 0.3, 7, -1.3, "gold", { r = { 90, 0, 0 } })
			w:on(4.5, 6.3, 0.5, 0.3, 0.6, -1.36, "homeGlow")
			w:cyl(4.5, 0.5, 0.3, 6.9, -1.36, "homeGlow", { r = { 90, 0, 0 } })
			w:put(0.3, 12.6, -1.6, 0, function()
				Props.bell(w, 2.2, true)
			end)
			w:box(9, 2.1, 0.5, 0, 1.4, -5, "ink", { r = { 16, 0, 0 } })
			w:sign(8.4, 1.8, 0, 1.4, -5.3, "Chimewick", "goldPale", "title", { 16, 0, 0 })
			w:light(0, 5, -5, "homeGlow", 18, 1)
		end)
	end)
	w:put(x, 0, z, Kit.facing(x, z, 0, 66), function()
		w:mark("home", 0, 5, -5, { 11, 10, 8 })
	end)
end

-- ───────────── the towers beside the barrier ─────────────
-- tower(side) draws one tower around 0, 0, 0, at most 11 wide and about 40 high. arch(f) draws the beam over the barrier,
-- f from -1 to 1; the plate with the name hangs in its middle
function Stage.gate(w: W, name: string, tower: (number) -> (), beam: string, trim: string, plate: string)
	w:alwaysColour(function()
		for side = -1, 1, 2 do
			w:object(side * 35.6, 0, 14, 0, function()
				tower(side)
			end)
		end
		w:object(0, 0, 14, 0, function()
			for i = -4, 4 do
				w:box(7.4, 2.6, 3.4, i * 6.7, 42.4 - i * i * 0.36, 0, beam, { r = { 0, 0, -i * 6.2 } })
				w:box(7.5, 0.6, 3.8, i * 6.7, 43.9 - i * i * 0.36, 0, trim, { r = { 0, 0, -i * 6.2 } })
			end
			for face = 0, 1 do
				w:put(0, 40.2, 0, face * 180, function()
					w:box(27, 5, 0.8, 0, 0, -2.4, plate)
					w:box(28, 0.6, 1, 0, 2.6, -2.4, trim)
					w:box(28, 0.6, 1, 0, -2.6, -2.4, trim)
					w:sign(25, 4.6, 0, 0, -2.9, name, "goldPale", "title")
				end)
			end
		end)
	end)
end

-- the barrier stands in the same place in every area
function Stage.barrier(w: W, columns: number, rows: number, light: string, piece: (number, number, number) -> (), seal: () -> ())
	w:alwaysColour(function()
		w:object(0, 0, 15, 180, function()
			Props.barrier(w, columns, rows, light, piece, seal)
		end)
	end)
end

-- ───────────── skyline ─────────────
local CLOUDS = { { -250, 128, -400, 3.4 }, { -560, 150, -480, 4.4 }, { 70, 178, -500, 4 }, { 330, 214, -440, 3.6 }, { 480, 132, -300, 3.6 }, { -480, 240, -240, 3.2 } }

export type Sky = { base: string, hills: boolean?, peaks: string?, palace: { number }?, giant: boolean?, clouds: { { number } }?, extra: (() -> ())? }
-- Layers of paper hills and mountains, paler the further they are, the palace of The Last Page and the Sleeping Giant.
function Stage.sky(w: W, o: Sky)
	w:far(function()
		w:object(0, -14, -100, 0, function()
			w:box(1900, 8, 1900, 0, 0, 0, o.base, { shade = false })
		end)
		if o.hills ~= false then
			w:object(0, 0, -345, 0, function()
				Props.cutHills(w, 900, 110, 190, "cutNear")
			end)
		end
		w:object(0, 10, -430, 0, function()
			Props.cutPeaks(w, 1050, 120, 210, "cutMid", "snow")
		end)
		w:object(0, 10, -540, 0, function()
			Props.cutPeaks(w, 1250, 200, 330, "cutFar", "snow")
		end)
		for side = -1, 1, 2 do
			w:object(side * 470, 0, -200, side * -62, function()
				if o.hills ~= false then
					Props.cutHills(w, 620, 130, 210, "cutNear")
				end
				w:put(0, 10, -70, 0, function()
					Props.cutPeaks(w, 760, 150, 260, "cutMid", "snow")
				end)
			end)
		end
		-- a great paper sun on a string, with the palace of The Last Page in front of it
		w:object(-640, 262, -640, 42, function()
			w:colourLast()
			w:cyl(226, 3, 0, 0, 0, "moon", { r = { 90, 0, 0 } })
			w:cyl(238, 2, 0, 0, -3, "ribbonEdge", { r = { 90, 0, 0 }, shade = false })
			w:box(1.2, 300, 1.2, 0, 266, 0, "cloudEdge", { shade = false })
		end)
		w:object(-570, 186, -566, 42, function()
			w:colourFirst()
			w:moving("bob", 5, 14, function()
				Props.palace(w, 1.1)
			end)
		end)
		for i, c in o.clouds or CLOUDS do
			w:object(c[1], c[2], c[3], Kit.facing(c[1], c[3], 0, 0) + 180, function()
				w:moving("drift", 7, 40 + i * 7, function()
					Props.cloud(w, c[4], if i % 2 == 0 then "cloudFar" else "cloudNear", "cloudEdge", 260)
				end, 2)
			end)
		end
		-- the Sleeping Giant, asleep on the horizon, breathing
		if o.giant ~= false then
			w:object(560, 0, -500, Kit.facing(560, -500, 0, 0), function()
				w:colourFirst()
				Props.giant(w, 1.15)
			end)
		end
		if o.extra then
			o.extra()
		end
	end)
end

-- paper birds that fly over the area
function Stage.birds(w: W, color: string, list: { { number } }?)
	for _, b in list or { { -30, 62, -40, 60, 24, 2.2 }, { 60, 74, -110, 74, 30, 2.4 }, { -90, 58, -150, 50, 21, 2 }, { 20, 52, 74, 46, 19, 1.8 } } do
		w:object(b[1], b[2], b[3], 0, function()
			w:colourFirst()
			Props.bird(w, b[6], b[4], b[5], color)
		end)
	end
end

-- grass where nobody fights
function Stage.meadow(w: W, x: number, z: number, wide: number, deep: number, n: number, flowers: { string })
	for _ = 1, n do
		w:object(x + w:rand(-wide, wide) / 2, 0, z + w:rand(-deep, deep) / 2, 0, function()
			w:fine(function()
				Props.tuft(w, w:rand(1, 1.7), if w:rand() < 0.4 then w:pick(flowers) else nil)
			end)
		end)
	end
end

return Stage
