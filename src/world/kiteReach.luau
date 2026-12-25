--!strict
-- Kite Reach: a plateau above the clouds where the warden of storms kept a fortress in the sky. It was torn in two in the
-- war. The anchor that held it still stands, and the chain still pulls.
local Kit = require(script.Parent.Kit)
local Plot = require(script.Parent.Lands.kiteReach)
local Realm = require(script.Parent.Realm)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local sin, cos, rad = math.sin, math.cos, math.rad

local function under(x: number, z: number): number
	return (Plot.at(x, z))
end

-- a jagged line of light from a to b, n pieces
local function bolt(w: W, a: { number }, b: { number }, n: number, wide: number, color: string)
	local x, y, z = a[1], a[2], a[3]
	local long = math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
	for k = 1, n do
		local f, off = k / n, if k == n then 0 else long * 0.09
		local nx, ny, nz = a[1] + (b[1] - a[1]) * f + w:rand(-off, off), a[2] + (b[2] - a[2]) * f + w:rand(-off, off) * 0.4, a[3] + (b[3] - a[3]) * f + w:rand(-off, off)
		w:bar(x, y, z, nx, ny, nz, wide * (1.2 - 0.6 * f), color, { shade = false })
		x, y, z = nx, ny, nz
	end
end

-- a torn pennant on an iron pole, flying with the storm
local function pennant(w: W, high: number, long: number, cloth: string)
	w:post(0.9, high, 0, -0.6, 0, "iron")
	w:spire(1.6, 2.6, 1.6, 0, high - 0.6, 0, "bronzeEdge")
	w:on(2.4, 1.6, 2.4, 0, -0.6, 0, "base")
	w:put(0.5, high - 2.4, 0, 0, function()
		for i = 1, 6 do
			w:moving("flag", i, 1.5, function()
				w:box(long / 6 + 0.1, 4.8 * (1.06 - i * 0.12), 0.14, 0, (i % 2) * 0.12, 0, cloth, { tint = -0.03 * i, shade = false })
			end, long / 6, 0)
		end
	end)
end

-- ───────────── the arrival terrace ─────────────
-- a war kite s studs wide that came down. It leans back on what stands behind it, and the wind still pulls at the torn half
local function wreck(w: W, s: number, cloth: string, edge: string)
	w:put(0, s * 0.42, 0, 0, function()
		w:box(s * 0.04, s * 1.16, s * 0.04, 0, -s * 0.06, 0, "timber")
		w:bar(0, s * 0.02, 0, -s * 0.54, s * 0.02, 0, s * 0.035, "timber")
		w:bar(0, s * 0.02, 0, s * 0.24, s * 0.05, 0, s * 0.035, "timber")
		w:bar(s * 0.23, s * 0.05, 0, s * 0.4, -s * 0.24, -s * 0.12, s * 0.035, "timber")
		for t, color in { cloth, edge } do
			local f, z = 0.94 + t * 0.06, (t - 1) * s * 0.02 - s * 0.03
			w:wedge(s * 0.018, s * 0.22 * f, s * 0.5 * f, -s * 0.25 * f, 0, z, color, { r = { 0, 90, 0 }, shade = false })
			w:wedge(s * 0.018, s * 0.62 * f, s * 0.5 * f, -s * 0.25 * f, -s * 0.62 * f, z, color, { r = { 0, 90, 180 }, tint = -0.08, shade = false })
			w:wedge(s * 0.018, s * 0.44 * f, s * 0.2 * f, s * 0.1 * f, -s * 0.44 * f, z, color, { r = { 0, -90, 180 }, tint = -0.14, shade = false })
		end
		w:put(-s * 0.12, -s * 0.12, -s * 0.06, 0, function()
			Stone.emblem(w, s * 0.3, "goldBright", true)
		end)
		for t = 0, 2 do
			w:put(s * (0.06 + t * 0.07), s * (0.02 - t * 0.2), -s * 0.04, 0, function()
				for k = 1, 3 do
					w:moving("flag", k, 1.2 + t * 0.2, function()
						w:box(s * 0.15, s * 0.14 * (1.15 - k * 0.24), 0.14, 0, 0, 0, if t == 1 then edge else cloth, { r = { 0, 0, -12 }, shade = false })
					end, s * 0.14, t * 0.3)
				end
			end)
		end
	end, 46)
	w:rope(s * 0.4, s * 0.16, -s * 0.3, s * 0.66, 0.2, -s * 0.62, 0.6, 0.24, "iron", 4)
end

-- rolled kites on a rack, a coil of rope and a crate, ready for riders who will not come
local function rack(w: W)
	for side = -1, 1, 2 do
		w:bar(side * 6, -0.6, 2.4, side * 6, 7.6, 0, 0.8, "timber")
		w:bar(side * 6, -0.6, -2.4, side * 6, 7.6, 0, 0.8, "timber")
	end
	w:bar(-7.4, 7.2, 0, 7.4, 7.2, 0, 0.7, "timber")
	for k, cloth in { "clothA", "clothOld", "clothB" } do
		w:put(k * 3.6 - 7.6, 0, 0, 0, function()
			w:bar(0, -0.3, -3.4, 0.5, 10.6, 1.6, 1.7, cloth, nil, true)
			w:bar(0.5, 10.4, 1.5, 0.7, 13.6, 2.9, 0.7, "timber")
			w:bar(0.16, 3.1, -1.8, 0.2, 3.7, -1.5, 1.95, "clothTrim", { shade = false }, true)
			w:bar(0.36, 7.4, 0.12, 0.4, 8, 0.4, 1.95, "clothTrim", { shade = false }, true)
		end)
	end
	w:on(3.4, 3.2, 3.4, 9.6, -0.3, 0.4, "plank", { r = { 0, 16, 0 } })
	w:on(3.6, 0.5, 3.6, 9.6, 2.5, 0.4, "iron", { r = { 0, 16, 0 } })
	w:put(9, 0, -4.4, 0, function()
		for k = 0, 2 do
			w:cyl(3.4 - k * 0.5, 0.7, 0, 0.3 + k * 0.62, 0, "clothOld", { tint = -0.1 + k * 0.08 })
		end
		w:cyl(1.5, 0.2, 0, 2, 0, "hole", { shade = false })
	end)
end

-- storm chimes: five bronze pipes in an iron frame, with a stone that wakes and rings for whoever walks by
local function chimes(w: W)
	w:on(12, 1.4, 3.4, 0, -0.6, 0, "base")
	for side = -1, 1, 2 do
		w:on(1, 11.6, 1, side * 4.8, 0.6, 0, "iron")
		w:spire(1.6, 1.8, 1.6, side * 4.8, 12, 0, "bronzeEdge")
		w:bar(side * 4.8, 8.6, 0, side * 2.6, 11.4, 0, 0.4, "iron", { shade = false })
	end
	w:box(12, 0.9, 1, 0, 11.8, 0, "iron")
	for k = -2, 2 do
		w:put(k * 1.5, 11.4, 0, 0, function()
			w:moving("sway", 6, 1.9 + k * 0.16, function()
				local long = 6.6 - (k + 2) * 0.95
				w:bar(0, 0, 0, 0, -1.2, 0, 0.14, "iron", { shade = false })
				w:cyl(0.8, long, 0, -1.2 - long / 2, 0, "bronze", { shade = false })
				w:cyl(0.9, 0.4, 0, -1.7, 0, "bronzeEdge", { shade = false })
			end, 0, 0.1 * (k + 2))
		end)
	end
	w:moving("wake", 0.12, 1, function()
		w:box(1.7, 1.7, 1.7, 0, 13.8, 0, "sealLight", { r = { 45, 0, 45 }, shade = false })
		for k = -1, 1 do
			Stone.glyph(w, k * 3, 0.1, -1.8, 0.9, "sealPale")
		end
	end, 18)
end

local function yard(w: W)
	w:object(-46, 0, 49, Kit.facing(-46, 49, 0, 58), function()
		wreck(w, 24, "clothA", "clothOld")
	end)
	w:object(47, 0, 62, Kit.facing(47, 62, 0, 60), function()
		rack(w)
		w:put(3.4, 7.7, 0, 200, function()
			Wild.bird(w, 1.9, "crow", "crowWing")
		end)
	end)
	for side = -1, 1, 2 do
		w:object(side * 41, 0, 25, Kit.facing(side * 41, 25, 0, 52), function()
			chimes(w)
			w:put(side * 2.4, 12.9, 0, 150, function()
				Wild.bird(w, 1.9, "crow", "crowWing")
			end)
		end)
	end
	-- small kites for the watch, tied to the broken wall
	for i, k in { { -51, 9, 36, -30, 35, 24 }, { -36, 9, 101, -15, 41, 84 }, { 52, 9, 40, 74, 38, 26 } } do
		w:object(0, 0, 0, 0, function()
			Relic.kite(w, { k[1], k[2], k[3] }, { k[4], k[5], k[6] }, 8, 160 + i * 12, if i == 2 then "clothB" else "clothA", "clothOld")
		end)
	end
end

local function terrace(w: W)
	w:object(0, 0, 62, 0, function()
		w:colourFirst()
		Stone.paving(w, 60, 74, 6.4, 0.16, { 0, 4, 11 })
		w:cyl(30, 0.8, 0, -0.32, 4, "ringDark", { shade = false })
		w:cyl(27, 0.8, 0, -0.26, 4, "ringStone", { shade = false })
		w:put(0, 0.18, 4, 0, function()
			Stone.emblem(w, 22, "inlay")
		end, -90)
	end)
	-- what is left of its wall, low toward the player and high at the back
	for _, s in { { -50, 34, 78, 14 }, { 50, 34, -78, 14 }, { -51, 62, 92, 16 }, { 51, 62, -92, 16 }, { -34, 101, 146, 20 }, { 34, 101, -146, 20 } } do
		w:object(s[1], 0, s[2], s[3] + 180, function()
			w:on(s[4] + 1.5, 3, 5, 0, -0.8, 0, "base")
			for k = -1, 1 do
				local h = w:rand(5, 13)
				w:on(s[4] / 3 - 0.2, h, 3.6, k * s[4] / 3, 2, 0, if k == 0 then "stone" else "stoneB", { tint = w:rand(-0.08, 0.04) })
				if h > 9 then
					w:on(s[4] / 3 + 0.4, 1, 4.6, k * s[4] / 3, 2 + h, 0, "trimStone")
				end
			end
			Stone.moss(w, s[4], 3, -2, 2)
		end)
	end
	for _, p in { { -26, 30, 30, 19, "clothA" }, { 26, 30, 30, 19, "clothA" }, { -44, 78, 34, 22, "clothB" }, { 45, 50, 34, 22, "clothB" } } do
		w:object(p[1] :: number, 0, p[2] :: number, 0, function()
			pennant(w, p[3] :: number, p[4] :: number, p[5] :: string)
		end)
	end
	-- the winch that holds the greatest war kite, with its chain on the drum
	w:object(35, 0, 82, Kit.facing(35, 82, 0, 66), function()
		w:on(13, 1.6, 11, 0, -0.5, 0, "base", { solid = true })
		for side = -1, 1, 2 do
			w:on(1.8, 8.6, 6.4, side * 4.8, 1, 0, "stone")
			w:on(2.4, 1, 7.2, side * 4.8, 9.4, 0, "trimStone")
			w:cyl(5.4, 0.8, side * 6.2, 6, 0, "rustIron", { r = { 0, 0, 90 } })
			for k = 0, 2 do
				w:box(0.5, 6.4, 0.5, side * 6.7, 6, 0, "iron", { r = { k * 60, 0, 0 } })
			end
		end
		w:cyl(3.4, 9, 0, 6, 0, "plank", { r = { 0, 0, 90 } })
		for k = -3, 3 do
			w:cyl(4.1, 0.7, k * 1.15, 6, 0, "iron", { r = { 0, 0, 90 }, shade = false })
		end
		w:put(-9, 0, 2, 20, function()
			w:on(3.2, 3, 3.2, 0, 0, 0, "plank")
			w:on(3.4, 0.5, 3.4, 0, 2.6, 0, "iron")
		end)
	end)
	Realm.home(w, -35, 82)
end

-- ───────────── the war courts ─────────────
-- the mark of the storm: three arms of wind that turn into an eye
local function gale(w: W)
	for arm = 0, 2 do
		w:put(0, 0, 0, 0, function()
			local x, y = 0, 3.4
			for k = 1, 11 do
				local a, far = rad(k * 19), 3.4 + k * 1.02
				local nx, ny = sin(a) * far, cos(a) * far
				w:bar(x, y, 0, nx, ny, 0, 0.14, "inlay", { shade = false }, false, 2.4 - k * 0.18)
				x, y = nx, ny
			end
		end, 0, arm * 120)
	end
	w:cyl(5, 0.14, 0, 0, 0, "inlay", { r = { 90, 0, 0 }, shade = false })
	w:cyl(2.8, 0.16, 0, 0, 0, "groove", { r = { 90, 0, 0 }, shade = false })
end

local function courts(w: W)
	for i in Realm.RINGS do
		Realm.ring(w, i, function()
			gale(w)
		end)
	end
	Realm.walls(w, 5.6)
	-- short masts hold the inner seals
	Realm.innerSeals(w, function(side)
		w:on(4.6, 2, 5, 0, -0.3, 0, "base")
		w:on(3, 9, 3.2, 0, 1.7, 0, "stone")
		w:on(3.8, 0.9, 4, 0, 10.4, 0, "trimStone")
		w:post(1.1, 8, 0, 11, 0, "iron")
		for k = 0, 2 do
			w:post(3 - k * 0.6, 0.35, 0, 12.6 + k * 1.7, 0, "bronzeEdge")
			Stone.glyph(w, 0, 3.4 + k * 2.4, -1.65, 1.1, "groove")
		end
		w:box(1.1, 1.1, 1.1, 0, 19.4, 0, "sealPale", { r = { 45, 0, 45 }, shade = false })
		w:put(0, 0, 0, if side > 0 then 0 else 180, function()
			w:wedge(1.6, 6, 3, 0, 1.7, 2.8, "stoneB", { r = { 0, 180, 0 } })
		end)
	end)
	Realm.around(w, function(kind, i, lamp)
		if kind == 1 then
			if i % 3 == 0 then
				pennant(w, 22, 15, if i % 2 == 0 then "clothA" else "clothB")
			else
				Wild.pipes(w, 3.4, 6, ({ 11, 16, 8 })[i % 3 + 1])
			end
			Stone.rubble(w, 5, 4, 2)
		elseif kind == 2 then
			-- a storm lamp: a caged spark on a stone foot
			w:on(4, 3, 4, 0, -0.6, 0, "stoneB")
			w:on(4.8, 0.8, 4.8, 0, 2.4, 0, "trimStone")
			for k = 0, 3 do
				w:put(0, 3.2, 0, k * 90, function()
					w:bar(1.4, 0, 1.4, 0.9, 4.6, 0.9, 0.3, "iron", { shade = false })
				end)
			end
			w:on(2.8, 0.5, 2.8, 0, 7.6, 0, "iron")
			w:spire(3, 1.8, 3, 0, 8.1, 0, "iron")
			w:put(0, 5.4, 0, 0, function()
				w:moving("bob", 0.3, 2.4, function()
					w:box(1.5, 1.5, 1.5, 0, 0, 0, "sealLight", { r = { 45, 0, 45 }, shade = false })
				end)
			end)
			if lamp then
				w:light(0, 5.6, 0, "sealLight", 26, 0.9)
			end
		else
			Relic.stone(w, 15, "groove")
		end
	end)
	-- cloud that blows over the edge and lies between the stones
	for _, m in { { -92, -180, 60, 160 }, { 94, -320, 60, 160 }, { -94, -560, 60, 160 }, { 96, -720, 60, 160 }, { 0, -944, 150, 40 }, { -62, 60, 20, 70 }, { 66, 40, 20, 60 } } do
		w:object(m[1], under(m[1], m[2]) + 2, m[2], 0, function()
			w:mist(m[3], m[4], 0, 4, 0, 1)
		end)
	end
end

-- ───────────── the stormanchor ─────────────
local ANCHOR = { -108, -936 }
local function anchor(w: W)
	w:object(ANCHOR[1], under(ANCHOR[1], ANCHOR[2]) + 12, ANCHOR[2], 28, function()
		w:colourLast()
		w:put(0, 0, 0, 0, function()
			Relic.anchor(w, 176, "sealLight")
		end, 6, -11)
		Wild.crag(w, 46, 40, 6)
		Stone.rubble(w, 40, 8, 12)
		w:light(0, 60, -14, "sealLight", 60, 1.2)
	end)
end

-- the last bolt of the war. It struck the rock and turned to glass, thick where it left the cloud and thin where it hit, and
-- the light is still inside
local function caught(w: W)
	local function branch(a: { number }, b: { number }, wide: number)
		w:bar(a[1], a[2], a[3], b[1], b[2], b[3], wide, "stormGlass", { a = 0.42 })
		w:bar(a[1], a[2], a[3], b[1], b[2], b[3], wide * 0.36, "sealPale", { shade = false })
	end
	local x, z = Realm.niche(3)
	x -= 16
	w:object(x, under(x, z) - 1, z, 24, function()
		w:colourLast()
		local spine = { { 0, -4, 0 }, { 5, 11, -1 }, { -5, 20, 1 }, { 4, 34, 0 }, { -4, 42, -2 }, { 6, 57, 1 }, { 0, 74, 0 } }
		for k = 1, #spine - 1 do
			branch(spine[k], spine[k + 1], 2 + k * 0.75)
		end
		-- its arms, that never reached the ground
		for _, arm in { { { 6, 57, 1 }, { 16, 47, 3 }, { 15, 36, 1 }, { 20, 27, 2 } }, { { -4, 42, -2 }, { -14, 35, -1 }, { -13, 26, 2 }, { -18, 17, 1 } }, { { 4, 34, 0 }, { 11, 25, -3 }, { 10, 17, -4 } } } do
			for k = 1, #arm - 1 do
				branch(arm[k], arm[k + 1], 2.8 - k * 0.6)
			end
		end
		-- splinters over the place where it broke off
		for k = 1, 6 do
			w:put(sin(rad(k * 60)) * (3 + k), 74 + k * 4, cos(rad(k * 60)) * 5, k * 50, function()
				w:moving("bob", 1.6, 4 + k * 0.6, function()
					w:spire(3 - k * 0.3, 7 - k * 0.6, 2, 0, 0, 0, "sealPale", { shade = false })
				end)
			end, k * 23)
		end
		-- the ground burst upward and cooled as black glass
		for k = 1, 11 do
			local a, far = k * 137, 5 + (k % 4) * 2.4
			w:put(sin(rad(a)) * far, -1, cos(rad(a)) * far, a, function()
				w:spire(w:rand(3, 5), w:rand(5, 12), w:rand(2, 3.4), 0, 0, 0, "burnt")
			end, 18 + far * 2)
		end
		for k = 0, 1 do
			w:moving("blink", 1, 3.7 + k * 1.9, function()
				bolt(w, { k * 14 - 7, 40 + k * 8, 1 }, { k * 34 - 17, 0, 9 }, 5, 0.7, "boltPale")
			end)
		end
		w:light(0, 22, 8, "sealLight", 54, 1.8)
	end)
end

-- a tower of the fortress. It came down roof first, and somebody's lamp still burns in it
local function fallen(w: W)
	local d = 18
	local x, z = Realm.niche(4)
	x += 14
	w:object(x, under(x, z) - 1, z, 40, function()
		w:put(8, 35, 0, 0, function()
			for k = 0, 2 do
				w:on(d - (k % 2) * 0.5, 11.6, d - (k % 2) * 0.5, 0, k * 11.5, 0, if k == 1 then "stoneB" else "stone")
				w:on(d + 1.8, 1.3, d + 1.8, 0, k * 11.5 + 10.3, 0, "trimStone")
			end
			w:on(d + 5, 5, d + 5, 0, 34, 0, "stoneB")
			for face = 0, 3 do
				w:put(0, 0, 0, face * 90, function()
					w:on(3.4, 34, 1.8, -d / 2 + 0.9, 0, -d / 2 + 0.2, "trimStone")
					for side = -1, 1, 2 do
						Stone.window(w, side * 3.4 + 0.8, 5, -d / 2, 2.8, 4.4, "lit")
						Stone.window(w, side * 3.4 + 0.8, 16.4, -d / 2, 2.8, 4.4, if side > 0 then "lit" else "hole")
					end
					Stone.relief(w, d * 0.8, 24, 2, -d / 2 + 0.1, 4, "stoneB")
				end)
			end
			-- where it tore off
			w:on(d - 3, 0.8, d - 3, 0, -0.7, 0, "hole", { shade = false })
			for k = 0, 7 do
				local a, long = rad(k * 45 + 20), w:rand(1.5, 8)
				w:on(6.6, long, 4, sin(a) * 7, -long, cos(a) * 7, if k % 2 == 0 then "stone" else "stoneB", { r = { 0, k * 45 + 20, 0 }, tint = w:rand(-0.1, 0.05) })
			end
			for k = -1, 1 do
				w:bar(k * 3, 1, 2, k * 5 + 1, -11 - k * 2, -3, 1, "timber")
			end
		end, 9, 158)
		w:light(8, 12, 14, "lit", 30, 1)
		Wild.crag(w, 22, 7, 6)
		Stone.rubble(w, 22, 12, 5, "stoneB")
		w:put(6, 52, 0, 0, function()
			Wild.bird(w, 2.6, "crow", "crowWing", 17)
			Wild.bird(w, 2.6, "crow", "crowWing", 24)
		end)
	end)
end

-- what grows and lies on the open ground
local function ground(w: W)
	Realm.meadow(w, Plot, "Grass", 180, function(i)
		if i % 9 == 0 then
			Stone.rubble(w, 4, 3, 2.4, "stoneB")
		elseif i % 13 == 0 then
			w:put(0, 0.8, 0, 0, function()
				Wild.bird(w, 1.9, "crow", "crowWing")
			end)
		else
			Wild.tuft(w, w:rand(2.4, 4), if i % 3 == 0 then "heath" else "straw")
		end
	end)
end

-- ───────────── the torn fortress ─────────────
local function farTower(w: W, x: number, y: number, z: number, d: number, h: number, roof: boolean)
	w:put(x, y, z, 0, function()
		w:on(d + 2, h * 0.1, d + 2, 0, 0, 0, "base")
		w:on(d, h * 0.66, d, 0, h * 0.08, 0, if roof then "stone" else "stoneB")
		w:on(d + 2, h * 0.04, d + 2, 0, h * 0.72, 0, "trimStone")
		w:on(d + 0.6, h * 0.2, d + 0.6, 0, h * 0.76, 0, "stoneB")
		w:box(d * 0.2, h * 0.09, d + 0.8, 0, h * 0.86, 0, "lit", { shade = false })
		w:box(d * 0.16, h * 0.08, d + 0.3, 0, h * 0.4, 0, "lit", { shade = false })
		if roof then
			w:on(d + 3, h * 0.03, d + 3, 0, h * 0.96, 0, "trimStone")
			w:spire(d * 1.24, h * 0.52, d * 1.24, 0, h * 0.98, 0, "slateRoof")
		else
			for k = 0, 2 do
				w:on(d * 0.34, h * w:rand(0.05, 0.2), d * 0.34, (k - 1) * d * 0.3, h * 0.95, ((k * 2) % 3 - 1) * d * 0.3, "stone")
			end
		end
	end)
end

-- one half of it. side = -1 the left half, 1 the right half; the torn edge faces the other one
local function half(w: W, side: number)
	-- the rock it stood on
	for k, b in { { 0, 0, 104, 96, 84, 14 }, { side * 22, 6, 64, 150, 58, 50 }, { -side * 24, -8, 60, 74, 56, -18 }, { side * 40, -14, 44, 62, 42, 72 }, { -side * 8, 22, 56, 112, 44, 33 } } do
		w:put(b[1], 2, b[2], b[6], function()
			w:spire(b[3], b[4], b[5], 0, 0, 0, if k % 2 == 0 then "islandRockB" else "islandRock", { tint = -0.04 * k })
		end, 180)
	end
	w:box(108, 12, 80, 0, 1, 0, "islandRock", { r = { 0, 9, 0 } })
	w:box(86, 13, 92, side * 6, 1, 0, "islandRockB", { r = { 0, -14, 0 } })
	w:box(92, 3, 78, 0, 7.6, 0, "islandTop", { r = { 0, 9, 0 }, shade = false })
	-- outer walls
	w:put(0, 8, 0, 0, function()
		for _, s in { { side * 6, -34, 84, 0 }, { side * 6, 34, 84, 0 }, { side * 47, 0, 66, 90 } } do
			w:put(s[1], 0, s[2], s[4], function()
				w:on(s[3], 24, 7, 0, 0, 0, "stoneB")
				w:on(s[3] + 1, 2, 9, 0, 17, 0, "trimStone")
				for k = 1, s[3] // 7, 2 do
					w:on(4, 5, 7, -s[3] / 2 + k * 7, 24, 0, "stone")
				end
			end)
		end
		farTower(w, side * 47, 0, -34, 18, 66, true)
		farTower(w, side * 47, 0, 34, 18, 58, side > 0)
		farTower(w, -side * 34, 0, -36, 15, 44, false)
		-- the great keep, cut open: floors, a stair and lit rooms you can see into
		w:on(44, 92, 46, side * 8, 0, 4, "stone")
		w:on(47, 3, 49, side * 8, 30, 4, "trimStone")
		w:on(47, 3, 49, side * 8, 62, 4, "trimStone")
		w:on(48, 4, 50, side * 8, 91, 4, "trimStone")
		for k = 0, 2 do
			local y = 5 + k * 31
			w:on(3, 23, 34, -side * 14.6, y, 4, "hole", { shade = false })
			w:on(5, 13, 9, -side * 14.9, y + 2, -4 + k * 8, "lit", { shade = false })
			w:box(20 - k * 4, 2, 36, -side * 20, y - 2, 4, "plank", { r = { 0, 0, side * (6 + k * 3) } })
		end
		for k = -1, 1 do
			w:on(5, 14, 48, side * (8 + k * 13), 68, 4, "lit", { shade = false })
			w:on(4, 11, 47.5, side * (8 + k * 13), 40, 4, "lit", { shade = false })
		end
		farTower(w, side * 24, 60, -14, 15, 74, true)
		farTower(w, -side * 6, 78, 16, 13, 50, side < 0)
		-- the bridge that once joined the halves
		w:put(-side * 50, 0, 0, 0, function()
			w:box(34, 5, 16, 0, 1, 0, "stoneB", { r = { 0, 0, side * 5 } })
			w:box(36, 3, 2, 0, 5, -7, "trimStone", { r = { 0, 0, side * 5 } })
			w:box(24, 3, 2, side * 5, 5, 7, "trimStone", { r = { 0, 0, side * 5 } })
			w:box(12, 5, 13, -side * 22, 4, 0, "stone", { r = { 12, 20, side * 16 } })
		end)
		-- banners as long as a street
		for k = -1, 1, 2 do
			w:put(side * 6 + k * 24, 22, -38.4, 180, function()
				Stone.banner(w, 11, 44, if k > 0 then "clothB" else "clothA")
			end)
		end
	end)
	for k = -1, 1 do
		Stone.chain(w, { k * 34, -20, k * 9 }, { k * 38 + side * 4, -96 - (k + 1) * 22, k * 12 }, 0, 11)
	end
end

local HEART = { 5, 166, -1164 }
local function fortress(w: W)
	w:object(0, 0, 0, 0, function()
		w:colourLast()
		w:far(function()
			w:put(-100, 124, -1158, 12, function()
				w:moving("bob", 3, 13, function()
					half(w, -1)
				end)
			end, 2, 7)
			w:put(110, 146, -1176, -14, function()
				w:moving("bob", 3.4, 15, function()
					half(w, 1)
				end)
			end, -2, -9)
			-- the storm that was locked inside, and stones that never fell
			w:put(HEART[1], HEART[2], HEART[3], 0, function()
				w:moving("spin", 1, 14, function()
					for k = 0, 2 do
						w:box(27 - k * 5, 27 - k * 5, 27 - k * 5, 0, 0, 0, if k == 1 then "sealPale" else "sealLight", { r = { 45, k * 30, 45 + k * 15 }, a = if k == 0 then 0.5 else 1, shade = false })
					end
				end)
				w:light(0, 0, 20, "sealLight", 60, 3)
				-- a broken ring that still turns around it
				w:put(0, 0, 0, 0, function()
					w:moving("spin", 1, 40, function()
						for k = 0, 13 do
							if k % 5 ~= 3 then
								w:put(sin(rad(k * 360 / 14)) * 54, 0, cos(rad(k * 360 / 14)) * 54, k * 360 / 14, function()
									w:box(21, 7, 6, 0, 0, 0, if k % 2 == 0 then "stone" else "stoneB")
									w:box(12, 2.4, 6.6, 0, 0, 0, "sealLight", { shade = false })
								end)
							end
						end
					end)
				end, 76, 16)
				for k = 1, 9 do
					local a = rad(k * 40)
					w:put(sin(a) * w:rand(26, 40), cos(a) * w:rand(24, 46), w:rand(-20, 20), w:rand(360), function()
						w:moving("bob", 2.4, 6 + k * 0.7, function()
							w:box(w:rand(6, 13), w:rand(5, 9), w:rand(6, 11), 0, 0, 0, if k % 2 == 0 then "stone" else "stoneB", { r = { w:rand(-40, 40), w:rand(360), w:rand(-40, 40) } })
						end)
					end)
				end
			end)
			for k, b in { { -64, 146, -1154, 3.4 }, { 64, 176, -1170, 4.3 }, { -60, 188, -1156, 5.7 }, { 68, 138, -1170, 6.9 } } do
				w:moving("blink", 1, b[4], function()
					bolt(w, HEART, { b[1], b[2], b[3] }, 6, 2.2, if k % 2 == 0 then "sealPale" else "boltPale")
				end)
			end
		end)
	end)
	-- the chain from the anchor up to the left half
	w:object(0, 0, 0, 0, function()
		w:far(function()
			local x, z = ANCHOR[1], ANCHOR[2]
			Stone.chain(w, { x + 34, under(x, z) + 146, z - 16 }, { -112, 98, -1136 }, 9, 15, "rustIron")
		end)
	end)
end

-- ───────────── in the sky ─────────────
local function sky(w: W)
	-- masts on the horns
	for i, r in { { 92, 70, 40 }, { -90, 94, 34 }, { -100, -118, 58 }, { 102, -174, 62 }, { -117, -406, 60 }, { 104, -702, 56 }, { -120, -864, 62 }, { 102, -928, 52 } } do
		w:object(r[1], under(r[1], r[2]) - 3, r[2], i * 30, function()
			Relic.rod(w, r[3], "sealLight", "boltPale")
		end)
	end
	-- the war kites
	for i, k in { { 35, 8, 82, 104, 112, -24, 46, 164 }, { -47, 6, 96, -104, 84, 30, 34, 214 }, { 60, 6, -117, 116, 92, -200, 40, 146 }, { -60, 6, -232, -118, 104, -318, 46, 206 }, { 60, 6, -347, 124, 100, -432, 44, 150 }, { -60, 6, -462, -98, 118, -552, 38, 192 }, { 60, 6, -692, 128, 116, -752, 40, 160 } } do
		w:object(0, 0, 0, 0, function()
			Relic.kite(w, { k[1], k[2], k[3] }, { k[4], k[5], k[6] }, k[7], k[8], if i % 2 == 0 then "clothB" else "clothA", "clothOld")
		end)
	end
	-- pieces of the land that went up with the storm
	for i, f in { { -236, 60, 40, 62, 50 }, { 240, 96, -140, 74, 70 }, { -240, 132, -330, 58, 60 }, { 190, 150, -480, 50, 50 }, { -170, 168, -640, 40, 30 }, { 152, 134, 60, 40, 40 }, { 230, 90, -800, 70, 50 } } do
		w:object(f[1], f[2], f[3], i * 77, function()
			w:far(function()
				Relic.island(w, f[4], f[5], "sealLight", function()
					if i % 2 == 1 then
						farTower(w, -f[4] * 0.08, 0, 0, f[4] * 0.2, f[4] * 0.8, i % 4 == 1)
						w:on(f[4] * 0.36, f[4] * 0.2, f[4] * 0.06, f[4] * 0.16, 0, f[4] * 0.12, "stoneB")
					else
						Wild.farPine(w, f[4] * 0.46)
						w:on(f[4] * 0.1, f[4] * 0.4, f[4] * 0.1, f[4] * 0.2, 0, 0, "stone", { r = { 6, 20, 9 } })
					end
				end)
			end)
		end)
	end
	-- far lightning
	w:far(function()
		for i, b in { { -560, -900, 7.3 }, { 420, -1400, 9.1 }, { -240, -1500, 11.7 }, { 700, -600, 13.3 } } do
			w:object(b[1], 0, b[2], 0, function()
				w:moving("blink", 1, b[3], function()
					bolt(w, { w:rand(-40, 40), 420, 0 }, { 0, -40, 0 }, 8, 5, "boltPale")
				end, 0, i * 0.23)
			end)
		end
	end)
end

-- ───────────── on the rock ─────────────
local function rocks(w: W)
	for i, c in { { 70, 112, 24, 44 }, { -62, 116, 22, 36 }, { -86, -36, 22, 40 }, { 86, -84, 20, 36 }, { -86, -206, 26, 62 }, { 88, -262, 24, 58 }, { -84, -352, 22, 44 }, { 88, -524, 24, 46 }, { -86, -636, 20, 50 }, { 88, -770, 22, 44 } } do
		w:object(c[1], under(c[1], c[2]) - 12, c[2], i * 60, function()
			if i % 2 == 0 then
				Wild.crag(w, c[3], c[4])
			else
				Wild.pipes(w, c[3] * 0.6, 12, c[4])
			end
		end)
	end
	Realm.scatter(w, Plot, { -200, 200, -1000, 170 }, 190, function(x, z, h, out, steep)
		if out < 9 or steep > 1.2 or h < -50 or (math.abs(x) < 52 and z > 4 and z < 110) then
			return nil
		end
		local i = math.floor(x - z)
		return function()
			if i % 4 == 0 then
				Wild.boulders(w, 8, 4, 5)
			else
				-- the wind has bent every tree the same way
				w:put(0, 0, 0, 0, function()
					if i % 4 == 1 then
						Wild.dead(w, w:rand(14, 24), i)
					else
						Wild.pine(w, w:rand(16, 28), i)
					end
				end, w:rand(-6, 6), w:rand(-14, -7))
			end
		end
	end)
	-- the sea of clouds
	w:object(0, 0, -500, 0, function()
		w:colourFirst()
		w:far(function()
			for k, y in { -74, -66, -57 } do
				w:box(2000, 0.4, 2000, 0, y, 0, "cloudSea", { a = 0.62 - k * 0.13, shade = false })
			end
		end)
	end)
end

return function(w: W)
	Realm.palette(w, "kiteReach", "mirrorwinter", {
		stone = "7F858E wall blocks", stoneB = "6A707B wall darkblocks", base = "525761 wall cobble", trimStone = "A2A8AF wall limestone", slateRoof = "2E3850 roof shingle", rubble = "6C717A rock slate",
		cragA = "62666E rock basalt", cragB = "545861 rock slate", cragC = "6E727A rock basalt", islandRock = "5F636C rock slate", islandRockB = "50545E rock basalt", islandTop = "53644A leaf grass",
		ringDark = "4C515C path slate", ringStone = "8D929A path limestone", ringStoneB = "787D87 path slate", ringHeart = "5F6570 path granite", inlay = "B9A06A trim metal", groove = "8E7CF8 trim neon",
		paving = "787D86 path slate", pavingB = "686D77 path slate", moss = "5A6A44 leaf grass", ivy = "43563C leaf leaf",
		pineA = "2C4238 leaf grass", pineB = "243831 leaf grass", pineC = "37503F leaf grass",
		clothA = "4A2A5E cloth fabric", clothB = "22345A cloth fabric", clothOld = "8C8470 cloth fabric", steel = "5C6470 rock metal", steelB = "4B525E rock metal", rustIron = "57463E rock rust",
		stormGlass = "8F86E8 light glass", burnt = "24222E rock basalt", straw = "6C6B47 leaf grass", heath = "5E5070 leaf grass",
		boltPale = "DCD6FF light neon", cloudSea = "C3CCDD sky2 smooth", farPlain = "A9B4CA sky2 smooth", farRock = "64708A sky2 slate", farRockB = "76829A sky2 slate", farSnow = "A9B8D2 sky2 snow",
	})
	Realm.marks(w, true)
	Realm.gate(w, function(side)
		Relic.wing(w, 74, -side, "sealLight")
	end)
	terrace(w)
	yard(w)
	courts(w)
	ground(w)
	Realm.wayOn(w)
	rocks(w)
	anchor(w)
	caught(w)
	fallen(w)
	fortress(w)
	sky(w)
	Realm.plaque(w, 17, 34, 3, 66, "The Torn Fortress", { "Built too high for any army,", "until an army learned to fly." })
	Realm.plaque(w, -17, 34, -3, 66, "The Stormanchor", { "Its chain holds what is left", "of the fortress in the sky." })
	Realm.plaque(w, 24, 74, 6, 62, "The War Kites", { "Their riders are gone.", "The kites did not notice." })
	Realm.plaque(w, 55, -660, 20, -642, "The Glass Bolt", { "The last strike of the war.", "Its light never got out." })
	Realm.plaque(w, -55, -775, -20, -757, "The Fallen Tower", { "It came down roof first.", "Somebody's lamp still burns in it." })
	Realm.sky(w, { high = 300, snow = 0.5, plain = -84 })
end
