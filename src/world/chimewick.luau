--!strict
-- Vigil Hold, the last stronghold of the Ink Knights, and behind its great seal the war fields of Chimewick, where the bell
-- Old Dolour hangs cracked in its tower. The hold is the lobby and never loses its colour.
-- Angles on the square: 0 is toward the great seal, 90 is right. The middle is at 0, 70.
local Content = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Content)
local Kit = require(script.Parent.Kit)
local Plot = require(script.Parent.Lands.chimewick)
local Realm = require(script.Parent.Realm)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local sin, cos, rad = math.sin, math.cos, math.rad

-- an object on the square, far from the middle, facing it
local function place(w: W, turn: number, far: number, fn: () -> ())
	local x, z = sin(rad(turn)) * far, 70 - cos(rad(turn)) * far
	w:object(x, 0, z, Kit.facing(x, z, 0, 70), fn)
end
-- the ground under x, z, never above the square
local function under(x: number, z: number): number
	local h = Plot.at(x, z)
	return h
end

-- ───────────── the square ─────────────
local function square(w: W)
	w:object(0, 0, 70, 0, function()
		w:cyl(86, 0.8, 0, -0.62, 0, "ringDark", { shade = false })
		for _, r in { { 38, 39, 6.8, "ringStone", "ringStoneB" }, { 30, 30.8, 6.4, "ringStoneB", "ringStone" }, { 24, 23.4, 7.4, "ringStone", "ringStoneB" }, { 18, 17, 4.6, "ringStoneB", "ringStone" } } do
			w:around(r[1] :: number, r[2] :: number, function(k)
				local wide = 2 * math.pi * (r[2] :: number) / (r[1] :: number)
				w:box(wide - 0.3, 0.7, (r[3] :: number), 0, -0.47 + w:rand(-0.04, 0.04), 0, (if k % 3 == 0 then r[5] else r[4]) :: string, { shade = false, tint = w:rand(-0.12, 0.06), r = { 0, w:rand(-1, 1), 0 } })
			end)
		end
		w:fine(function()
			w:around(26, 34.4, function()
				w:box(8, 0.7, 0.4, 0, -0.42, 0, "groove", { shade = false })
			end)
		end)
		w:cyl(29, 0.7, 0, -0.44, 0, "ringHeart", { shade = false })
		w:fine(function()
			w:around(20, 14.2, function()
				w:box(4.5, 0.7, 0.6, 0, -0.41, 0, "ringStone", { shade = false })
			end)
		end)
		w:put(0, -0.13, 0, 0, function()
			Stone.emblem(w, 32, "inlay")
		end, -90)
	end)
	-- loose flagstones on the worn ways
	for _, p in { { -34, 46, 34 }, { 36, 46, -36 }, { 0, 118, 0 }, { 0, 30, 0 }, { 60, 78, 84 }, { -48, 92, 70 } } do
		w:object(p[1], 0, p[2], p[3], function()
			w:fine(function()
				Stone.paving(w, 13, 16, 3.4, 0.34)
			end)
		end)
	end
end

-- walls around the square: towers and curtain walls on the cliff edge
local function walls(w: W)
	for side = -1, 1, 2 do
		w:object(side * 88, 6, 10, side * 7, function()
			Stone.wall(w, 50, 32, 9, { piers = 3, slits = 4, moss = 9 })
		end)
		w:object(side * 118, 2, 18, side * 16, function()
			Stone.tower(w, 20, 62, { windows = 1, glass = "lit" })
			for k = -1, 1, 2 do
				w:put(k * 5, 40, -11, 0, function()
					Stone.banner(w, 4.6, 20, if side < 0 then "clothB" else "clothA", function()
						Stone.emblem(w, 2.6, "clothTrim", true)
					end)
				end)
			end
		end)
	end
	-- a low wall on the edge over the valley
	for i = 0, 6 do
		local a = 254 + i * 9
		w:object(sin(rad(a)) * 93, 0, 70 - cos(rad(a)) * 93, 180 - a, function()
			w:on(14.8, 3.2, 3, 0, -0.6, 0, "stone", { tint = (i % 2) * -0.06 })
			w:on(15, 0.8, 3.8, 0, 2.6, 0, "trimStone")
			if i % 2 == 0 then
				w:on(4, 5.4, 4, 0, -0.6, 0, "stoneB")
				w:on(4.8, 0.9, 4.8, 0, 4.8, 0, "trimStone")
				w:put(0, 5.6, 0, 0, function()
					Stone.brazier(w, 4.4, true)
				end)
			end
			Stone.moss(w, 14, 3.4, -1.8, 2)
		end)
	end
end

-- ───────────── places ─────────────
-- the Wall of Names: who is strongest, richest and has come furthest
local function names(w: W)
	w:on(42, 2, 12, 0, -0.6, 1, "base", { solid = true })
	w:on(38, 27, 4, 0, 1, 2, "stoneB", { solid = true })
	w:on(40, 1.6, 5.4, 0, 1.2, 2, "trimStone")
	for _, x in { -19.4, -6.5, 6.5, 19.4 } do
		w:on(2.6, 28, 3, x, 1, -0.4, "stone")
		w:on(3.4, 1.6, 3.8, x, 1.2, -0.4, "trimStone")
		w:on(3.4, 1.4, 3.8, x, 18.4, -0.4, "trimStone")
		w:spire(3, 5, 3, x, 29, -0.4, "slateRoof")
	end
	w:on(41, 2, 6, 0, 28, 1.6, "trimStone")
	w:gable(41, 8, 7, 0, 30, 1.6, "slateRoof")
	for i, x in { -13, 0, 13 } do
		w:put(x, 0, -0.3, 0, function()
			w:box(12.6, 10.6, 0.8, 0, 10.4, 0, "gold")
			w:box(11.8, 9.6, 1, 0, 10.4, 0, "hole", { shade = false })
			w:put(0, 22.2, 0, 0, function()
				Stone.window(w, 0, 0, 0.2, 5.4, 5, "lit")
			end)
		end)
		w:mark(({ "boardInk", "boardPower", "boardWaves" })[i], x, 10.4, -0.9, { 11.6, 9.4, 0.2 })
		w:box(9.4, 2.2, 0.8, x, 16.9, -0.7, "plank")
		w:sign(9, 1.8, x, 16.9, -1.15, ({ "Ink", "Power", "Waves" })[i], "goldText", "title")
	end
	for side = -1, 1, 2 do
		w:put(side * 24.4, 0, -5, 0, function()
			Stone.brazier(w, 7, side == 1)
		end)
	end
	w:light(0, 13, -9, "lamp", 34, 0.9)
end

-- the Endless Library: a tall front with an open door full of light, and pages that fly out of it
local function library(w: W)
	w:on(46, 3, 22, 0, -1.4, 10, "base", { solid = true })
	for k = 0, 2 do
		w:on(20 - k * 2, 0.7, 3, 0, k * 0.7 - 0.6, -3.4 + k * 1.6, "trimStone")
	end
	w:on(42, 40, 16, 0, 1.4, 11, "stone", { solid = true })
	w:on(43.4, 1.6, 17.4, 0, 19, 11, "trimStone")
	w:gable(44, 24, 18, 0, 41.4, 11, "slateRoof")
	-- the middle part stands forward and higher, with a deep doorway
	for side = -1, 1, 2 do
		w:on(5.2, 50, 6, side * 7.4, 1.4, 1.6, "stoneB")
	end
	w:on(9.8, 30.6, 6, 0, 20.8, 1.6, "stoneB")
	w:put(0, 51.4, 1.6, 90, function()
		w:gable(7, 15, 21.6, 0, 0, 0, "slateRoof")
	end)
	w:put(0, 0, -1.5, 0, function()
		w:on(9.8, 20, 0.4, 0, 1.4, 4.2, "doorGlow", { shade = false })
		-- the shelves on both sides, full of books
		for side = -1, 1, 2 do
			w:on(1.4, 19, 3.8, side * 4.2, 1.4, 2.4, "plank")
			for k = 0, 4 do
				w:on(0.5, 2.5, 3.2, side * 3.4, 2 + k * 3.2, 2.4, w:pick({ "clothA", "clothB", "leather", "pages" }), { shade = false, tint = w:rand(-0.2, 0.1) })
			end
		end
		w:put(0, 0, 3.8, 0, function()
			w:cyl(5, 0.3, 0, 12, 0, "lit", { r = { 90, 0, 0 }, shade = false })
			w:on(5, 10.6, 0.3, 0, 1.4, 0, "lit", { shade = false })
		end)
		w:put(0, 15.4, 0, 0, function()
			Stone.arch(w, 10, 5.4, 2.2, 3.4, 9, "trimStone")
			Stone.arch(w, 14.6, 8, 1.2, 2.6, 9, "gold")
		end)
		for side = -1, 1, 2 do
			w:on(2.2, 14, 3.4, side * 6.1, 1.4, 0, "trimStone")
		end
		-- the round window over the door
		w:cyl(13, 1, 0, 34, -0.2, "trimStone", { r = { 90, 0, 0 } })
		w:cyl(11, 1.2, 0, 34, -0.2, "lit", { r = { 90, 0, 0 }, shade = false })
		for k = 0, 5 do
			w:box(0.6, 11.4, 1.5, 0, 34, -0.2, "trimStone", { r = { 0, 0, k * 30 } })
		end
		w:cyl(3.4, 1.7, 0, 34, -0.2, "gold", { r = { 90, 0, 0 } })
	end)
	for side = -1, 1, 2 do
		w:put(side * 15.6, 0, 3, 0, function()
			for k = 0, 1 do
				Stone.window(w, (k - 0.5) * 7.4, 12 + 1.4, 0, 3, 9, "lit")
				Stone.window(w, (k - 0.5) * 7.4, 30, 0, 3, 9, "lit")
			end
		end)
		w:put(side * 22.4, 0, 4, 0, function()
			Stone.tower(w, 8, 50, { windows = 1, glass = "lit" })
		end)
	end
	-- pages that circle over the steps
	for k = 1, 9 do
		w:put(w:rand(-7, 7), 9 + k * 2.6, -9 + w:rand(-3, 3), 0, function()
			w:moving("fly", 5 + (k % 3) * 2, 9 + k, function()
				w:box(1.9, 0.1, 2.5, 0, 0, 0, "pages", { r = { 12, 0, 16 } })
			end)
		end)
	end
	w:light(0, 9, -8, "doorGlow", 40, 1.4)
	w:motes(16, 10, 8, 0, 9, -7, 3)
	w:mark("library", 0, 5, -9, { 12, 10, 8 })
end

-- the Altar of Books, under what is left of a dome
local function altar(w: W)
	w:post(25, 1, 0, -0.5, 0, "base", { solid = true })
	w:post(21, 0.7, 0, 0.5, 0, "trimStone")
	for k = 0, 5 do
		local a = 30 + k * 60
		w:put(sin(rad(a)) * 9.4, 1, cos(rad(a)) * 9.4, 0, function()
			Stone.column(w, 2.1, 17, if k == 2 then 0.42 elseif k == 3 then 0.7 else 1)
		end)
	end
	w:put(0, 19.4, 0, 0, function()
		w:ring(12, 9.4, 2.6, 1.6, 0, "trimStone", nil, -120, 130)
		w:ring(10, 8.6, 1.4, 2.4, 1.6, "stone", nil, -110, 100)
		w:ring(7, 7.2, 1.4, 2.6, 3.8, "stoneB", nil, -80, 60)
	end)
	-- the altar itself, and the great book that turns its own pages
	w:on(9, 3.6, 5, 0, 1.2, 0.6, "stoneB", { solid = true })
	w:on(10.4, 0.8, 6.2, 0, 4.6, 0.6, "trimStone")
	for k = -1, 1 do
		Stone.glyph(w, k * 2.6, 3, -2, 1.5, "sealLight")
	end
	w:put(0, 6.6, 0.4, 0, function()
		for side = -1, 1, 2 do
			w:box(4.6, 0.6, 6, side * 2.2, 0, 0, "clothB", { r = { 0, 0, side * 12 } })
			w:box(4.2, 0.9, 5.4, side * 2.1, 0.6, 0, "pages", { r = { 0, 0, side * 12 } })
		end
		for k = 0, 1 do
			w:moving("page", 156, 5, function()
				w:box(4.1, 0.08, 5.2, 2.05, 1.1, 0, "pages", { r = { 0, 0, 12 } })
			end, 0, k * 0.5)
		end
	end, 14)
	w:put(0, 13, 0.4, 0, function()
		w:moving("bob", 0.5, 4, function()
			w:put(0, 0, 0, 0, function()
				Stone.emblem(w, 3.6, "sealPale", true)
			end)
		end)
	end)
	w:light(0, 11, -2, "sealLight", 28, 1.1)
	w:motes(9, 8, 9, 0, 9, 0, 4)
	w:mark("altar", 0, 5, -6, { 14, 10, 8 })
end

-- the Letter Oak, where skills are learned: letters of light hang in an old tree
local function letterOak(w: W)
	Wild.oak(w, 46, 1)
	for k = 0, 8 do
		local a, far = k * 40, 9 + (k % 3) * 3.4
		w:put(sin(rad(a)) * far, 17 + (k % 4) * 2.4, cos(rad(a)) * far, 0, function()
			w:moving("sway", 7, 3, function()
				w:box(0.14, 6, 0.14, 0, -3, 0, "iron", { shade = false })
				w:box(1.9, 2.8, 0.7, 0, -7.2, 0, "stoneB", { r = { 0, 0, 6 } })
				Stone.glyph(w, 0, -7.2, -0.42, 1.1, "homeGlow")
				Stone.glyph(w, 0, -7.2, 0.42, 1.1, "homeGlow")
			end)
		end)
	end
	w:put(0, 0, -9, 0, function()
		w:post(8, 1.2, 0, -0.4, 0, "base", { solid = true })
		w:post(2.4, 3, 0, 0.8, 0, "stone")
		w:box(5, 0.8, 4, 0, 4.2, 0, "trimStone", { r = { -20, 0, 0 } })
		w:box(3.8, 0.3, 3, 0, 4.7, 0, "pages", { r = { -20, 0, 0 } })
	end)
	w:light(0, 12, -6, "homeGlow", 30, 0.9)
	w:put(3, -0.05, -7, 0, function()
		Stone.dapples(w, 40)
	end)
	w:mark("skills", 0, 5, -12, { 10, 10, 8 })
end

-- where a knight is born again: a small bell over a well of light, inside a ring of old stones
local function rebirth(w: W)
	w:post(20, 0.8, 0, -0.4, 0, "base", { solid = true })
	w:post(9.4, 1.4, 0, 0.2, 0, "trimStone")
	w:post(8, 1.5, 0, 0.2, 0, "homePale", { shade = false })
	w:cyl(7.4, 20, 0, 11, 0, "homeGlow", { a = 0.14, shade = false })
	w:cyl(4.2, 26, 0, 14, 0, "homePale", { a = 0.12, shade = false })
	for k = 0, 6 do
		local a = 40 + k * 46.6
		w:put(sin(rad(a)) * 12, 0, cos(rad(a)) * 12, a + 180, function()
			Relic.stone(w, 9 + (k % 3) * 2.6, "homeGlow")
		end)
	end
	for side = -1, 1, 2 do
		w:bar(side * 7, 0, 0, side * 5.4, 19, 0, 2, "stone")
		w:on(3.4, 1.4, 3.4, side * 7, 0, 0, "trimStone")
	end
	w:box(15, 1.8, 2.4, 0, 19.6, 0, "timber")
	w:box(16.4, 0.7, 3, 0, 20.8, 0, "trimStone")
	w:put(0, 18.7, 0, 0, function()
		w:moving("toll", 9, 34, function()
			Relic.bell(w, 6.4, "homeGlow")
		end, 2.3)
	end)
	w:motes(6, 14, 6, 0, 8, 0, 5)
	w:light(0, 7, -3, "homeGlow", 26, 1)
	w:mark("rebirth", 0, 5, -10, { 14, 10, 8 })
end

local function crate(w: W, x: number, y: number, z: number, s: number, ry: number)
	w:put(x, y, z, ry, function()
		w:on(s, s, s, 0, 0, 0, "plank")
		w:on(s + 0.16, s * 0.16, s + 0.16, 0, 0.02, 0, "timber")
		w:on(s + 0.16, s * 0.16, s + 0.16, 0, s * 0.84, 0, "timber")
	end)
end
local function barrel(w: W, x: number, y: number, z: number, s: number)
	w:post(s, s * 1.3, x, y, z, "plank")
	w:post(s * 1.06, s * 0.14, x, y + s * 0.22, z, "iron")
	w:post(s * 1.06, s * 0.14, x, y + s * 0.94, z, "iron")
end

-- who buys what the knights bring home: a stall under a heavy cloth, with a scale and a strongbox
local function seller(w: W)
	w:on(20, 0.8, 13, 0, -0.5, 1, "base")
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			w:on(0.9, if sz < 0 then 11 else 13.6, 0.9, sx * 8.6, 0, 1 + sz * 5, "timber")
		end
	end
	for k = 0, 5 do
		w:put((k - 2.5) * 3.2, 12.6, 1, 0, function()
			w:box(3.2, 0.3, 13.6, 0, 0, -0.4, if k % 2 == 0 then "clothA" else "clothOld", { r = { -13, 0, 0 } })
			w:moving("cloth", 1, 3, function()
				w:box(3.1, 2.2, 0.16, 0, -2.6, -6.9, if k % 2 == 0 then "clothA" else "clothOld")
			end, 2.2, w:tempo())
		end)
	end
	w:on(15, 3.4, 3.4, 0, 0, -3, "plank", { solid = true })
	w:on(16, 0.5, 4.2, 0, 3.4, -3, "timber")
	-- a scale, coins, and things people brought
	w:put(4.4, 3.9, -3, 0, function()
		w:post(0.4, 3, 0, 0, 0, "gold")
		w:moving("swing", 7, 5, function()
			w:box(4, 0.24, 0.3, 0, 3, 0, "goldBright")
			for side = -1, 1, 2 do
				w:post(1.5, 0.24, side * 1.9, 1.5, 0, "gold")
				w:box(0.1, 1.5, 0.1, side * 1.9, 2.3, 0, "iron", { shade = false })
			end
		end)
	end)
	for k = 0, 4 do
		w:post(0.9, 0.3 + k * 0.16, -1 + k * 0.9, 3.9, -3.6 + (k % 2) * 1.1, "goldBright")
	end
	w:put(-4.6, 3.9, -3, 12, function()
		w:on(3, 1.5, 2, 0, 0, 0, "grip")
		w:box(2.4, 0.5, 0.4, 0.3, 2, 0, "steelEdge", { r = { 0, 20, 14 } })
		w:ball(1.1, 1.1, 1.1, -1, 2, 0.2, "sealLight", { shade = false })
	end)
	crate(w, -7, 0, 4.4, 3.4, 8)
	crate(w, -6.6, 3.4, 4.4, 2.6, -14)
	crate(w, -3, 0, 5.2, 2.8, 20)
	barrel(w, 6.6, 0, 4.6, 2.8)
	barrel(w, 3.4, 0, 5.4, 2.4)
	w:put(0, 10.4, -5.4, 0, function()
		w:moving("sway", 8, 2.4, function()
			w:box(0.8, 1.6, 0.8, 0, -1.4, 0, "lamp", { shade = false })
			w:box(1.1, 0.3, 1.1, 0, -0.5, 0, "iron")
			w:box(1.1, 0.3, 1.1, 0, -2.3, 0, "iron")
			w:light(0, -1.4, -0.6, "lamp", 22, 1)
		end)
	end)
	w:mark("seller", 0, 5, -8, { 14, 10, 8 })
end

-- the forge: a stone smithy with a roof on heavy beams, a hearth that never goes out, and a wheel of water-worn iron
local function forge(w: W)
	w:on(32, 1, 24, 0, -0.5, 4, "base")
	-- hearth and chimney
	w:put(0, 0, 12, 0, function()
		w:on(18, 7, 8, 0, 0, 0, "stoneB", { solid = true })
		w:on(19, 1, 9, 0, 7, 0, "trimStone")
		w:on(8, 3.6, 1, 0, 3.2, -3.8, "fire", { shade = false })
		w:on(5, 2.2, 1.2, 0, 3.4, -3.8, "fireCore", { shade = false })
		w:put(0, 3, -4, 0, function()
			Stone.arch(w, 9.4, 5, 1.8, 2, 7, "trimStone")
		end)
		w:on(11, 13, 7, 0, 8, 0.6, "stoneB")
		w:on(7.6, 18, 5.6, 0, 21, 0.8, "stone")
		w:on(9, 1.4, 7, 0, 38, 0.8, "trimStone")
		w:smoke(0, 40, 0.8, 7)
		w:light(0, 5, -7, "fire", 34, 1.8)
		w:mark("forgeFire", 0, 5, -4, { 8, 4, 2 })
		w:motes(6, 3, 2, 0, 7, -5, 5)
	end)
	-- the roof
	for sx = -1, 1, 2 do
		for sz = 0, 1 do
			w:on(1.8, 15, 1.8, sx * 13, 0, -4 + sz * 14, "timber")
			w:on(3, 1.4, 3, sx * 13, 0, -4 + sz * 14, "base")
		end
		w:bar(sx * 13, 11, -4, sx * 8, 15, -4, 1, "timber")
		w:box(1.6, 1.6, 20, sx * 13, 15.4, 3, "timber")
	end
	w:box(30, 1.6, 1.6, 0, 15.6, -4, "timber")
	w:gable(33, 12, 24, 0, 16.2, 3, "slateRoof")
	w:box(34, 1, 1, 0, 28.3, 3, "ridge")
	-- the anvil on its block, a blade still hot
	w:put(0, 0, -1, 0, function()
		w:post(4.4, 2.6, 0, 0, 0, "timber", { solid = true })
		w:on(1.8, 1.2, 1.5, 0, 2.6, 0, "steelB")
		w:on(5, 1.2, 2, 0, 3.7, 0, "steel")
		w:wedge(2, 1.2, 1.8, 0, 0, 0, "steel", { r = { 0, 90, 0 } })
		w:box(4.6, 0.24, 0.6, 1.2, 5.05, 0, "fire", { r = { 0, 16, 0 }, shade = false })
	end)
	-- a rack of weapons, a trough, bellows
	w:put(-11.6, 0, 3, 90, function()
		w:on(12, 0.5, 1, 0, 3, 0, "timber")
		w:on(12, 0.5, 1, 0, 7, 0, "timber")
		for k = -2, 2 do
			w:put(k * 2.3, 0.4, -0.7, 0, function()
				Relic.sword(w, 10 + (k % 2) * 1.6, "sealLight")
			end, 0, 180)
		end
	end)
	w:put(11.4, 0, 4, 0, function()
		w:on(4, 2.6, 9, 0, 0, 0, "stoneB", { solid = true })
		w:on(3, 0.2, 8, 0, 2.5, 0, "homeGlow", { a = 0.7, shade = false })
	end)
	-- the strongbox
	w:put(-9.6, 0, -9.4, 24, function()
		w:on(6, 2.8, 3.8, 0, 0, 0, "plank", { solid = true })
		w:cyl(3.8, 6, 0, 2.8, 0, "plank", { r = { 0, 0, 90 } })
		for k = -1, 1 do
			w:on(0.7, 3, 4, k * 2.3, 0, 0, "iron")
			w:cyl(4.1, 0.7, k * 2.3, 2.8, 0, "iron", { r = { 0, 0, 90 } })
		end
		w:box(1.3, 1.5, 0.6, 0, 2.6, -2, "goldBright")
		w:mark("chest", 0, 4, -4, { 8, 8, 6 })
	end)
	w:mark("forge", 0, 5, -5, { 12, 10, 8 })
end

-- the six gates to the other lands, in a half circle at the foot of the keep
local GATES = { 146, 158, 170, 190, 202, 214 }
local GLOW = { paperwood = "wayPaper", kilnDeep = "wayFire", saltstair = "wayWater", kiteReach = "wayStorm", mirrorwinter = "wayFrost", sleepingGiant = "wayEarth" }
local function gates(w: W)
	local i = 0
	for _, area in Content.areas do
		local turn = GATES[i]
		if GLOW[area.id] then
			i += 1
			turn = GATES[i]
			place(w, turn, 88, function()
				Realm.waygate(w, area.name, GLOW[area.id], "homePale")
				-- chains across the ones that are still shut
				w:named("Lock_" .. area.id, function()
					w:on(8.4, 12, 0.5, 0, 0.4, 0.1, "hole", { shade = false })
					w:fine(function()
						for side = -1, 1, 2 do
							Stone.chain(w, { side * -4.6, 13, -0.8 }, { side * 4.6, 2.4, -0.8 }, 0.5, 1.7, "lockIron")
						end
					end)
					w:box(2.6, 2.6, 0.8, 0, 7.6, -1.4, "lockIron", { r = { 0, 0, 45 } })
				end)
				w:mark("gate_" .. area.id, 0, 5, -5, { 10, 10, 7 })
			end)
		end
	end
end

-- The Spring of Eight Inks, under the keep between the gates. The first king wrote the kingdom with what comes out of this
-- rock. Every ink still feeds the gate to its own land; the one of the last page only drips
local INKS = { "wayPaper", "wayFire", "wayWater", "sealLight", "wayLast", "wayStorm", "wayFrost", "wayEarth" }
local function spring(w: W)
	w:object(0, 0, 162.4, 0, function()
		-- a tall niche in the cliff
		w:on(19, 27, 2, 0, -0.6, 1.6, "wetRock")
		w:on(17, 8, 2, 0, 25, 1.8, "wetRock")
		for side = -1, 1, 2 do
			w:on(4, 2.4, 5, side * 8.6, -0.6, 0, "base")
			w:on(2.6, 25, 3.4, side * 8.6, 1.8, 0, "stone")
			w:on(3.4, 1.2, 4.2, side * 8.6, 13, 0, "trimStone")
			w:on(3.6, 1.6, 4.4, side * 8.6, 26, 0, "trimStone")
		end
		w:put(0, 27.6, 0, 0, function()
			Stone.arch(w, 15, 7.4, 2.4, 4, 9, "stone")
			Stone.arch(w, 19.4, 9.6, 0.9, 4.6, 9, "trimStone")
		end)
		-- the sill with eight mouths, each with its own letter
		w:on(15, 4.6, 2.6, 0, 22.6, -0.2, "stoneB")
		w:on(15.6, 0.8, 3.6, 0, 27.2, -0.4, "trimStone")
		w:on(15.6, 0.7, 3.4, 0, 22, -0.4, "trimStone")
		for k, ink in INKS do
			local x = (4.5 - k) * 1.8
			Stone.glyph(w, x, 25.4, -1.6, 0.9, ink)
			w:on(1.3, 1.1, 0.5, x, 22.8, -1.5, "hole", { shade = false })
			if ink ~= "wayLast" then
				-- thick ink: a dark sheet that gets wider as it falls, with light in it
				for i = 0, 2 do
					w:on(1.05 + i * 0.22, 8, 0.3 + i * 0.08, x + (i - 1) * 0.1, 15.6 - i * 7, -2.2 - i * 0.12, ink, { m = "glass", a = 0.72, shade = false, tint = -0.42 })
				end
				w:on(0.2, 21.4, 0.5, x - 0.26, 1.6, -2.4, ink, { a = 0.75, shade = false, tint = -0.1 })
				w:fine(function()
					w:on(0.12, 21.4, 0.5, x + 0.3, 1.6, -2.42, ink, { a = 0.6, shade = false, tint = 0.1 })
				end)
			end
			for i = 0, 1 do
				w:fineIf(i == 1, function()
					w:put(x + (i - 0.5) * 0.3, 22.6, -2.7, 0, function()
						w:moving("pour", 21, if ink == "wayLast" then 1.5 else 1.1, function()
							w:box(0.34, if ink == "wayLast" then 0.8 else 4.4, 0.2, 0, 0, 0, ink, { shade = false, tint = 0.3 })
						end, 0, i / 2 + k * 0.13)
					end)
				end)
			end
			-- in the pool the inks run together and turn to white light
			w:bar(x, 1.62, -2.6, x * 0.24, 1.62, -8, 0.7, ink, { tint = -0.3, shade = false }, false, 0.1)
		end
		-- the pool
		w:on(15, 1.5, 6, 0, -0.1, -3.4, "inkPool", { a = 0.9, shade = false })
		w:post(13, 1.5, 0, -0.1, -7.6, "inkPool", { a = 0.9, shade = false })
		for k = 1, 3 do
			w:cyl(1 + k * 1.2, 0.1, 0, 1.68 - k * 0.03, -8.4, "homePale", { a = 0.7 / k, shade = false })
		end
		w:put(0, 0, -7.6, 0, function()
			w:around(10, 7.2, function(k)
				w:on(4.8, 1.7, 1.8, 0, -0.4, 0, if k % 2 == 0 then "stone" else "stoneB", { solid = true, tint = w:rand(-0.08, 0.04) })
				w:on(4.9, 0.4, 2.3, 0, 1.3, 0, "trimStone")
			end, -96, 96)
		end)
		w:put(0, 13, 0.4, 0, function()
			Stone.ripples(w, 17, "ripple", 0.8, true)
		end, -90)
		w:put(0, 0.1, -13, 0, function()
			Stone.ripples(w, 24, "ripple", 0.36)
		end)
		w:mist(14, 7, 0, 2, -5, 0.6)
		w:motes(11, 16, 6, 0, 9, -6, 6)
		w:light(0, 6, -8, "homePale", 30, 1.1)
	end)
	-- a line of ink in the ground to each gate
	w:object(0, 0, 70, 0, function()
		local i = 0
		for _, area in Content.areas do
			local ink = GLOW[area.id]
			if ink then
				i += 1
				local side = if i <= 3 then 1 else -1
				local lane = if side == 1 then 3 - i else i - 4
				local far = 78 - lane * 1.1
				local goal = 180 - GATES[i]
				-- out of the pool, along the arc, and up to the gate
				local from, last = 3 + lane * 0.6, math.abs(goal)
				local n = math.max(1, math.round((last - from) / 7))
				for k = 1, n do
					local a = rad(180 - side * (from + (last - from) * (k - 0.5) / n))
					w:box(far * rad((last - from) / n) + 0.1, 0.5, 0.26, sin(a) * far, -0.34, -cos(a) * far, ink, { r = { 0, -math.deg(a), 0 }, shade = false, tint = -0.3 })
					if lane == 2 then
						-- the worn kerb the three lines are cut into
						for row = 0, 1 do
							w:box(far * rad((last - from) / n) * w:rand(0.86, 0.98), 0.5, 1.9, sin(a) * (far + 0.1 + row * 2), -0.36 - row * 0.02, -cos(a) * (far + 0.1 + row * 2), if (k + row) % 2 == 0 then "ringStone" else "ringStoneB", { r = { 0, -math.deg(a) + w:rand(-1.5, 1.5), 0 }, shade = false, tint = w:rand(-0.2, 0) })
						end
					end
				end
				local a = rad(GATES[i])
				w:bar(sin(a) * far, -0.34, -cos(a) * far, sin(a) * 84, -0.34, -cos(a) * 84, 0.26, ink, { shade = false, tint = -0.3 }, false, 0.5)
			end
		end
	end)
end

-- the keep on the cliff behind the gates
local function keep(w: W)
	w:object(0, 34, 214, 0, function()
		w:on(86, 20, 50, 0, -22, 6, "stoneB")
		Stone.wall(w, 84, 30, 10, { piers = 5, slits = 4, moss = 10 })
		w:put(0, 0, -5, 0, function()
			w:on(15, 19, 3, 0, 0, 0, "trimStone")
			w:on(10, 14, 3.4, 0, 0, 0, "plank")
			w:put(0, 14, -0.6, 0, function()
				Stone.arch(w, 11, 6, 2.4, 4, 9, "stoneB")
			end)
		end)
	end)
	for side = -1, 1, 2 do
		w:object(side * 46, 26, 212, 0, function()
			Stone.tower(w, 22, 62, { windows = 2, glass = "lit", blind = 2 })
		end)
	end
	w:object(0, 34, 238, 0, function()
		Stone.tower(w, 34, 96, { windows = 2, glass = "lit", blind = 2 })
		w:put(0, 62, -18, 0, function()
			Stone.banner(w, 13, 40, "clothB", function()
				Stone.emblem(w, 9, "clothTrim", true)
			end)
		end)
	end)
	for _, t in { { -24, 236, 14, 104 }, { 25, 242, 14, 92 } } do
		w:object(t[1], 40, t[2], 0, function()
			Stone.tower(w, t[3], t[4], { windows = 1, glass = "lit", blind = 2 })
		end)
	end
end

-- ───────────── the training arena ─────────────
local function arena(w: W)
	-- the way in: a tall arch with banners
	w:object(86, 0, 81, 90, function()
		for side = -1, 1, 2 do
			w:put(side * 13, 0, 0, 0, function()
				Stone.tower(w, 9, 38, { windows = 1, glass = "lit" })
				w:put(0, 28, -5.4, 0, function()
					Stone.banner(w, 5, 17, "clothA", function()
						Stone.emblem(w, 3.4, "clothTrim", true)
					end)
				end)
			end)
		end
		w:put(0, 20, 0, 0, function()
			Stone.arch(w, 18, 8.4, 3, 6, 9, "stone")
			w:fine(function()
				Stone.arch(w, 24, 12, 1.2, 7, 9, "trimStone")
			end)
		end)
		w:sign(16, 3.4, 0, 33.4, -1.2, "Training Yard", "sealPale", "title")
		w:box(20, 4.6, 1.4, 0, 33.4, 0, "timber")
	end)
	w:object(150, 0, 84, 0, function()
		w:cyl(122, 0.6, 0, -0.62, 0, "arenaSand", { shade = false })
		w:ring(40, 59.4, 4.4, 0.7, -0.75, "ringStoneB", { shade = false })
		w:fine(function()
			w:ring(20, 40, 0.6, 0.6, -0.56, "groove", { shade = false })
		end)
		-- the sword Last Word, left standing by the first warden
		w:cyl(26, 0.7, 0, -0.5, 0, "ringHeart", { shade = false })
		w:put(0, -7, 0, 28, function()
			Relic.sword(w, 118, "sealLight")
		end, 5, 4)
		Stone.rubble(w, 12, 12, 5)
		w:light(0, 14, 0, "sealLight", 40, 0.8)
		w:motes(14, 20, 14, 0, 16, 0, 4)
		-- twenty places for beasts around the edge, each in front of its own target
		w:around(20, 0, function(k, a)
			w:put(0, 0, -53, 0, function()
				w:named(string.format("Target%02d", k), function()
					-- a straw fighter with an old helmet, a shield and a painted heart to aim at
					w:on(1.3, 3, 1.3, 0, 0, 0, "timber")
					w:post(3.8, 4.6, 0, 2.4, 0, "clothOld")
					w:on(7, 0.9, 0.9, 0, 6, 0, "timber")
					w:ball(2.8, 2.8, 2.8, 0, 8.4, 0, "clothOld")
					w:post(3, 1.1, 0, 8.7, 0, "iron")
					w:cyl(2.6, 0.5, 0, 4.9, 1.8, "clothA", { r = { 90, 0, 0 } })
					w:fine(function()
						w:post(4, 0.7, 0, 4.2, 0, "timber")
						w:cyl(1, 0.6, 0, 4.9, 1.9, "goldBright", { r = { 90, 0, 0 } })
						w:cyl(3.6, 0.5, -3.3, 5.4, 0.7, "steel", { r = { 90, 0, 0 } })
					end)
				end)
				w:fine(function()
					w:post(6, 0.7, 0, -0.5, 0, "ringStoneB", { shade = false })
				end)
			end)
			w:put(0, 0, -41, 0, function()
				w:post(8.4, 0.5, 0, -0.44, 0, "ringStone", { shade = false })
				w:mark(string.format("Train%02d", k), 0, 0, 0, { 9, 0.2, 6 })
			end)
		end)
		-- the wall around it, with fires and banners
		w:around(24, 66, function(k)
			if k ~= 19 and k ~= 18 and k ~= 20 then
				w:on(17.6, 13, 4, 0, -0.6, 0, if k % 3 == 0 then "stoneB" else "stone", { tint = w:rand(-0.06, 0.04) })
				w:on(17.8, 1, 5, 0, 12.4, 0, "trimStone")
				w:on(2.4, 16, 5, 8.6, -0.6, 0, "trimStone")
				if k % 3 == 1 then
					w:put(8.6, 15.4, 0, 0, function()
						Stone.brazier(w, 4.6, true)
					end)
				elseif k % 3 == 2 then
					w:put(0, 12, 2.3, 180, function()
						-- a plain cloth, light enough for a wall of them
						w:moving("cloth", 1, 3, function()
							w:box(4.6, 6, 0.16, 0, -3, 0, if k % 2 == 0 then "clothB" else "clothA")
							for side = -1, 1, 2 do
								w:wedge(0.16, 2.6, 2.3, side * 1.15, -8.6, 0, if k % 2 == 0 then "clothB" else "clothA", { r = { 180, side * -90, 0 }, tint = -0.12 })
							end
						end, 9, w:tempo())
					end)
				end
			end
		end, 7.5, 367.5)
	end)
	-- its own board of names
	w:object(104, 0, 116, Kit.facing(104, 116, 132, 88), function()
		w:on(16, 1.4, 5, 0, -0.5, 0, "base", { solid = true })
		w:on(14.6, 15, 2, 0, 0.8, 0.6, "stoneB")
		w:box(12.6, 10.6, 0.8, 0, 8.4, -0.4, "gold")
		w:box(11.8, 9.6, 1, 0, 8.4, -0.4, "hole", { shade = false })
		w:gable(16, 4, 5, 0, 15.8, 0.6, "slateRoof")
		w:mark("boardTraining", 0, 8.4, -1, { 11.6, 9.4, 0.2 })
	end)
end

-- ───────────── the land around the square ─────────────
local function town(w: W)
	for i, h in { { 122, 92, 26, 18, 22 }, { 135, 96, 22, 18, 25 } } do
		place(w, h[1], h[2], function()
			w:put(0, 0, 11, 0, function()
				Stone.house(w, h[3], h[4], h[5], i)
			end)
		end)
	end
	for i, t in { { -84, 122, 34 }, { 82, 136, 30 }, { -30, 158, 28 }, { 32, 160, 31 }, { -88, 44, 30 } } do
		w:object(t[1], -0.4, t[2], i * 70, function()
			Wild.oak(w, t[3], i)
		end)
	end
	-- lamps along the ways. The last four stand beside a shop or a gate that has its own light
	for i, l in { { -13, 44 }, { 13, 44 }, { -40, 74 }, { -26, 104 }, { 28, 104 }, { 42, 62 }, { -22.2, 147.4 }, { 22.2, 147.4 }, { 60, 92 } } do
		w:object(l[1], 0, l[2], 0, function()
			w:on(2.4, 1.2, 2.4, 0, -0.4, 0, "base")
			w:post(0.8, 9.4, 0, 0.6, 0, "iron")
			w:box(3.6, 0.4, 0.4, 1.2, 9.6, 0, "iron")
			w:put(2.6, 9.5, 0, 0, function()
				w:moving("sway", 6, 2.6, function()
					w:box(1, 1.7, 1, 0, -1.5, 0, "lamp", { shade = false })
					w:box(1.4, 0.4, 1.4, 0, -0.5, 0, "iron")
					w:box(1.4, 0.3, 1.4, 0, -2.4, 0, "iron")
					if i <= 5 then
						w:light(0, -1.5, 0, "lamp", 26, 1)
					end
				end)
			end)
		end)
	end
end

local function forest(w: W)
	-- on the cliffs around the square, always in colour
	w:alwaysColour(function()
		Realm.scatter(w, Plot, { -400, 400, 20, 296 }, 210, function(x, z, h, _, steep)
			local lobby = math.min(math.sqrt(x * x + (z - 70) ^ 2) - 95, math.sqrt((x - 150) ^ 2 + (z - 84) ^ 2) - 70)
			if lobby < 9 or steep > 1.1 or h < -70 or (math.abs(x) < 62 and z > 150 and z < 262) then
				return nil
			end
			local i = math.floor(x + z)
			return function()
				if lobby > 90 then
					w:far(function()
						Wild.farPine(w, w:rand(24, 40))
					end)
				else
					Wild.pine(w, w:rand(24, 42), i)
				end
			end
		end)
	end)
	-- dead and dark ones over the war fields
	Realm.scatter(w, Plot, { -330, 330, -460, 0 }, 150, function(x, z, h, out, steep)
		if out < 9 or steep > 1.1 or h < -70 or (math.abs(x) < 64 and z < -250) then
			return nil
		end
		local i = math.floor(x - z)
		return function()
			if out > 95 then
				w:far(function()
					Wild.farPine(w, w:rand(22, 36))
				end)
			elseif i % 3 == 0 then
				Wild.dead(w, w:rand(20, 34), i)
			else
				Wild.pine(w, w:rand(22, 38), i)
			end
		end
	end)
	-- crags that stand out of the cliffs
	for i, c in { { -146, 26, 30, 64 }, { -194, -120, 34, 84 }, { 196, -20, 38, 96 }, { 206, -104, 34, 78 }, { 152, -152, 36, 92 }, { -140, -160, 32, 70 }, { 88, -196, 30, 74 }, { -92, -204, 34, 88 }, { 122, 12, 22, 46 }, { -128, 10, 20, 40 } } do
		w:object(c[1], under(c[1], c[2]) - 30, c[2], i * 60, function()
			Wild.crag(w, c[3] * 1.2, c[4] + 26)
		end)
	end
end

-- ───────────── the war fields ─────────────
-- the belfry where Old Dolour hangs
local function belfry(w: W)
	w:object(0, 14, -345, 0, function()
		w:colourLast()
		w:far(function()
			for i, p in { { -1, -1, 236 }, { 1, -1, 196 }, { -1, 1, 214 }, { 1, 1, 150 } } do
				w:put(p[1] * 47, 0, p[2] * 40, 0, function()
					local h = p[3]
					w:on(32, 26, 32, 0, -6, 0, "base")
					w:on(27, h * 0.36, 27, 0, 18, 0, "stoneB")
					w:on(29, 4, 29, 0, 18 + h * 0.36, 0, "trimStone")
					w:on(23, h * 0.34, 23, 0, 20 + h * 0.36, 0, "stone")
					w:on(25.4, 3.6, 25.4, 0, 20 + h * 0.7, 0, "trimStone")
					w:on(19, h * 0.2, 19, 0, 22 + h * 0.7, 0, "stoneB")
					for k = 0, 3 do
						w:on(8, h * w:rand(0.03, 0.12), 8, (k % 2 - 0.5) * 10, 20 + h * 0.9, (k // 2 - 0.5) * 10, "stone", { r = { w:rand(-5, 5), w:rand(-9, 9), w:rand(-5, 5) } })
					end
					-- nobody ever sees the back
					for face = 1, 3 do
						w:put(0, 0, 0, face * 90, function()
							w:wedge(9, h * 0.3, 14, 0, 0, -18, "stone")
							w:box(3.4, h * 0.13, 0.8, 0, 18 + h * 0.2, -13.6, "hole")
							w:box(3, h * 0.11, 0.8, 0, 20 + h * 0.52, -11.6, "hole")
						end)
					end
					if i == 1 then
						w:put(0, 22 + h * 0.62, -13, 0, function()
							w:light(0, 0, -4, "sealLight", 60, 1)
						end)
					end
				end)
			end
			-- arches between the towers, most of them broken
			for face = 0, 3 do
				w:put(0, 92, 0, face * 90, function()
					Stone.arch(w, 66, 34, 8, 13, 13, "stoneB", function(i)
						return face == 0 and (i <= 4 or i >= 11) or face == 1 and i <= 5 or face == 2 and i ~= 7 or face == 3 and (i <= 6 or i >= 12)
					end)
				end, 0, 0)
			end
			-- the beam and the bell
			w:box(118, 12, 13, 0, 196, 0, "timber", { r = { 0, 0, -3 } })
			for _, x in { -30, -14, 14, 30 } do
				w:box(5, 14, 15, x, 196 - x * 0.05, 0, "iron", { r = { 0, 0, -3 } })
			end
			for side = -1, 1, 2 do
				Stone.chain(w, { side * 10, 192, 0 }, { side * 7, 182, 0 }, 0, 5)
			end
			w:put(0, 182, 0, 0, function()
				w:moving("toll", 2.4, 40, function()
					Relic.bell(w, 84, "sealLight")
				end, 7)
			end, 0, 2)
			w:light(0, 120, -20, "sealLight", 60, 2)
		end)
	end)
	-- the piece that broke off it
	w:object(47, -1, -216, 40, function()
		w:put(0, 4, 0, 0, function()
			for k = -1, 1 do
				w:box(5.6, 13, 1.6, k * 5.2, 0, math.abs(k) * 1.4, if k == 0 then "bronze" else "bronzeB", { r = { 14, k * 22, 0 } })
				w:box(5.8, 1.6, 2.2, k * 5.2, -5.4, -1.2 + math.abs(k) * 1.4, "bronzeEdge", { r = { 14, k * 22, 0 } })
			end
			Stone.glyph(w, 0, 1.6, -1.1, 3, "groove")
		end, 0, 20)
	end)
end

-- weapons of the last battle, and stones that never came down
local function relics(w: W)
	w:object(196, under(196, -62) - 14, -62, 0, function()
		w:put(0, 0, 0, 0, function()
			Relic.spear(w, 190, "groove")
		end, 12, 24)
	end)
	w:object(-196, -4, -96, Kit.facing(-196, -96, -115, -60), function()
		w:put(0, 0, 0, 0, function()
			Relic.helm(w, 40, "groove")
		end, -10, 8)
	end)
	w:object(142, -9, -131, Kit.facing(142, -131, 108, -60), function()
		w:put(0, 0, 0, 0, function()
			Relic.shield(w, 58, "groove")
		end, 13, -7)
	end)
	w:object(-74, under(-74, -150) - 6, -150, 30, function()
		w:put(0, 0, 0, 0, function()
			Relic.sword(w, 86, "groove")
		end, -9, 13)
	end)
	for i, f in { { -186, 78, 38, 44, 60 }, { -268, 130, -40, 70, 80 }, { 168, 122, -178, 56, 50 }, { -128, 116, -214, 48, 60 }, { 74, 168, -262, 38, 40 } } do
		w:object(f[1], f[2], f[3], w:rand(360), function()
			w:far(function()
				-- weak phones see three of the five
				w:fineIf(i == 2 or i == 5, function()
					Relic.island(w, f[4], f[5], "sealLight", function()
						w:on(f[4] * 0.34, f[4] * 0.26, f[4] * 0.05, 0, 0, 0, "stoneB", { r = { 0, 20, 0 } })
						w:on(f[4] * 0.12, f[4] * 0.42, f[4] * 0.12, f[4] * 0.16, 0, f[4] * 0.05, "stone")
						Wild.farPine(w, f[4] * 0.42)
					end)
				end)
			end)
		end)
	end
end

local function courts(w: W)
	for i = 1, 4 do
		Realm.ring(w, i)
	end
	Realm.walls(w, 5.6)
	Realm.innerSeals(w)
	Realm.around(w, function(kind, i)
		if kind == 1 then
			Stone.column(w, 3, 21, ({ 0.4, 0.75, 1, 0.55 })[i % 4 + 1])
			Stone.rubble(w, 5, 4, 2.2)
		elseif kind == 2 then
			w:on(4.4, 2.6, 4.4, 0, -0.6, 0, "stoneB")
			w:on(5.2, 0.8, 5.2, 0, 2, 0, "trimStone")
			w:put(0, 2.8, 0, 0, function()
				Stone.brazier(w, 5.4)
			end)
		else
			Relic.stone(w, 15, "groove")
		end
	end)
	-- broken watchtowers on the cliffs
	for i, h in { { 92, 20, 15, 44 }, { -168, 8, 15, 40 } } do
		w:object(h[1], under(h[1], h[2]) - 6, h[2], i * 13, function()
			Stone.tower(w, h[3], h[4], { top = "ruin", glass = "hole" })
		end)
	end
	for _, m in { { 0, -96, 90, 26 }, { 112, -108, 90, 20 }, { -112, -12, 90, 20 }, { 0, -214, 100, 24 } } do
		w:object(m[1], 0, m[2], 0, function()
			w:mist(m[3], m[4], 0, 3, 0, 0.7)
		end)
	end
end

-- what the last battle left between the courts, and who comes there now
local function raven(w: W, wide: number?)
	Wild.bird(w, 2.3, "crow", "crowWing", wide)
end

local function field(w: W)
	Realm.meadow(w, Plot, "LeafyGrass", 50, function(i)
		if i % 9 == 0 then
			-- a spear that nobody pulled out. A strip of its flag still flies
			local lean = w:rand(-2, 2)
			w:fine(function()
				w:bar(0, -1, 0, lean, 10, -1.2, 0.36, "timber")
				w:put(lean * 0.98, 9.9, -1.2, 0, function()
					w:moving("flag", 1, 2.4, function()
						w:wedge(0.14, 2.4, 4, 2, -2.4, 0, if i % 2 == 0 then "clothB" else "clothA", { r = { 0, -90, 0 }, shade = false })
					end, 4, w:tempo())
				end)
			end)
		elseif i % 9 == 4 then
			-- lamps that somebody lights for the fallen every evening
			for k = 0, 2 do
				local a = rad(k * 120 + i * 20)
				w:put(sin(a) * 1.5, -0.1, cos(a) * 1.5, k * 50, function()
					w:on(1, 1.1 + k * 0.4, 1, 0, 0, 0, "lamp", { shade = false })
					w:on(1.3, 0.3, 1.3, 0, 1.1 + k * 0.4, 0, "iron", { shade = false })
				end)
			end
		elseif i % 9 == 7 then
			w:fine(function()
				w:cyl(4.6, 0.5, 0, 0.8, 0, "bronzeB", { r = { w:rand(16, 50), 0, 0 }, shade = false })
				w:cyl(1.5, 1, 0, 0.9, 0, "bronzeEdge", { r = { w:rand(16, 50), 0, 0 }, shade = false })
			end)
		elseif i % 18 == 2 then
			w:put(0, 0.9, 0, 0, function()
				w:fine(function()
					raven(w)
				end)
			end)
		else
			Wild.tuft(w, w:rand(2.4, 4), if i % 3 == 0 then "heathDry" else "heath")
		end
	end)
	for _, b in { { -58, 6.9, -18 }, { 57, 6.9, -84 }, { -30, 6.6, -117 }, { 31, 6.6, -117 } } do
		w:object(b[1], b[2], b[3], Kit.facing(b[1], b[3], 0, -60) + 180, function()
			raven(w)
		end)
	end
	w:object(-74, 96, -150, 0, function()
		w:fine(function()
			raven(w, 26)
			raven(w, 38)
		end)
	end)
end

-- ───────────── all of it ─────────────
return function(w: W)
	Realm.palette(w, "chimewick", "paperwood", {
		wayPaper = "4FC98A light neon", wayFire = "FF7A34 light neon", wayWater = "3FC0C8 light neon", wayStorm = "8C9CFF light neon", wayFrost = "BFE8FF light neon", wayEarth = "8FBF62 light neon", wayLast = "A66BEA light neon",
		wetRock = "3A3B42 wall slate", inkPool = "1B3442 water glass",
		arenaSand = "8E7B5E path sand", doorGlow = "E9A44A light neon", leather = "5A3B28 cloth", heath = "5C6136 leaf grass", heathDry = "7A6A44 leaf grass", goldText = "E8C67A keep",
	})
	Realm.marks(w, false)
	w:mark("floor", 0, -2, 90, { 250, 4, 150 })
	w:mark("floor", 160, -2, 84, { 150, 4, 150 })
	w:fence({ { -30, 15 }, { -52, 18 }, { -74, 24 }, { -90, 44 }, { -93, 70 }, { -90, 98 }, { -78, 122 }, { -56, 146 }, { -28, 159 }, { 0, 162 }, { 28, 159 }, { 56, 146 }, { 78, 122 }, { 88, 102 }, { 100, 108 }, { 112, 130 }, { 134, 142 }, { 166, 142 }, { 196, 126 }, { 212, 98 }, { 212, 70 }, { 196, 42 }, { 166, 26 }, { 134, 26 }, { 112, 38 }, { 100, 60 }, { 88, 62 }, { 86, 42 }, { 74, 24 }, { 52, 18 }, { 30, 15 } })

	w:alwaysColour(function()
		square(w)
		walls(w)
		w:object(-73, 0, 36, Kit.facing(-73, 36, -4, 74), function()
			names(w)
		end)
		w:object(73, 0, 35, Kit.facing(73, 35, 4, 74), function()
			library(w)
		end)
		w:object(-66, 0, 74, Kit.facing(-66, 74, 0, 72), function()
			altar(w)
		end)
		w:object(-66, 0, 104, Kit.facing(-66, 104, 0, 78), function()
			letterOak(w)
		end)
		w:object(-48, 0, 133, Kit.facing(-48, 133, 0, 80), function()
			rebirth(w)
		end)
		w:object(70, 0, 63, Kit.facing(70, 63, 0, 72), function()
			seller(w)
		end)
		w:object(62, 0, 113, Kit.facing(62, 113, 10, 78), function()
			forge(w)
		end)
		gates(w)
		keep(w)
		arena(w)
		town(w)
	end)
	Realm.gate(w)
	courts(w)
	Realm.wayOn(w)
	forest(w)
	belfry(w)
	relics(w)
	field(w)
	Realm.sky(w, { back = false })
	w:alwaysColour(function()
		spring(w)
	end)
	Realm.plaque(w, 9.8, 135.4, 3, 110, "The Spring of Eight Inks", { "The first king wrote with it.", "The violet ink only drips now." })
	Realm.plaque(w, 131, 90, 104, 84, "Last Word", { "The sword of the first captain.", "Nobody has asked for it back." })
	Realm.plaque(w, 30, -224, 6, -186, "Old Dolour", { "It was rung once. One army fell,", "and so did the bell." })
	Realm.plaque(w, -168, -84, -115, -60, "The Quiet Helm", { "It was not made", "for people of our size." })
	Realm.plaque(w, 168, -84, 115, -60, "The Long Spear", { "It was thrown before the bell rang,", "and landed after." })
end
