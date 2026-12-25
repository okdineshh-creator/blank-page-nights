--!strict
-- Mirrorwinter: the valley where the warden of frost stopped a whole battle between two heartbeats. The army still stands
-- where it ran, and the wave that the sea sent against it still hangs over the last ring.
local Kit = require(script.Parent.Kit)
local Plot = require(script.Parent.Lands.mirrorwinter)
local Realm = require(script.Parent.Realm)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local sin, cos, rad, abs, max = math.sin, math.cos, math.rad, math.abs, math.max

local function under(x: number, z: number): number
	return (Plot.at(x, z))
end

-- ───────────── the outline of the held wave ─────────────
-- It came from the left. This is its outline against the sky, in ten steps from the sea to the tip: the hollow side, and
-- the back. The way on stands in the hollow
local FACE = { { 330, 0 }, { 200, 2 }, { 80, 6 }, { -24, 22 }, { -84, 64 }, { -102, 112 }, { -80, 158 }, { -28, 188 }, { 38, 194 }, { 96, 174 }, { 134, 134 } }
local BACK = { { 330, -26 }, { 160, -30 }, { 0, -34 }, { -180, -36 }, { -340, -20 }, { -270, 84 }, { -182, 172 }, { -80, 234 }, { 30, 254 }, { 114, 226 }, { 146, 130 } }
local BANDS = { "waveC", "waveA", "waveB", "waveA", "waveC", "waveB" }

-- a place on the wave: step 1 to 11, and how far from the hollow side (0) to the back (1)
local function on(step: number, f: number): (number, number)
	return FACE[step][1] + (BACK[step][1] - FACE[step][1]) * f, FACE[step][2] + (BACK[step][2] - FACE[step][2]) * f
end

-- ───────────── the mirror pool ─────────────
local function stags(w: W)
	for side = -1, 1, 2 do
		w:put(side * 47, -1, 11, 180, function()
			Relic.stag(w, 46, -side, "sealLight")
		end)
	end
end

-- Roblox cannot mirror a scene in a floor, so the gate stands a second time under the clear ice, upside down
local function pool(w: W)
	w:object(0, 0, 0, 0, function()
		w:colourFirst()
		w:box(118, 0.6, 104, 0, -0.34, 62, "mirrorIce", { a = 0.34, shade = false })
		-- the threshold, and what the stags stand on
		w:box(70, 1.6, 23, 0, -0.78, -1.5, "ringStoneB", { shade = false })
		for side = -1, 1, 2 do
			w:box(34, 1.6, 40, side * 50, -0.74, 7, "stoneB", { shade = false })
			w:box(33, 0.5, 1, side * 49, 0.1, 27, "frost", { shade = false })
		end
		w:fine(function()
			w:put(0, -0.9, 0, 0, function()
				stags(w)
				w:put(0, 0, 14, 0, function()
					Realm.arch(w)
				end)
				-- it breaks together with the real one
				w:seal(1, function()
					w:named("Seal", function()
						w:put(0, 17, 14, 180, function()
							Stone.seal(w, 15.3, "sealLight", "sealPale")
						end)
						w:box(60, 0.5, 1.4, 0, 0.6, 15, "sealPale", { shade = false })
					end)
				end)
			end, 0, 180)
		end)
		-- the sky it shows, from the pale edge down to the deep
		local y = -0.9
		for k, high in { 7, 8, 10, 13, 18, 36 } do
			w:box(126, high, 2, 0, y - high / 2, -5, "deep" .. k, { shade = false })
			y -= high
		end
		w:box(130, 2, 126, 0, -91, 56, "deep6", { shade = false })
		-- the great wave, small and far away in it
		for step = 4, 10 do
			for k = 0, 2 do
				local x0, y0 = on(step, k / 3 + 0.16)
				local x1, y1 = on(step + 1, k / 3 + 0.16)
				y0, y1 = 9.4 - y0 * 0.178, 9.4 - y1 * 0.178
				if max(y0, y1) < -1.4 then
					w:bar(x0 * 0.178, y0, -3.6, x1 * 0.178, y1, -3.6, 0.6, if k == 1 then "deepIceB" else "deepIce", { shade = false }, false, 10.5 - step * 0.74)
				end
			end
		end
		-- the cliffs at both sides, and the hall
		for side = -1, 1, 2 do
			w:box(2, 40, 82, side * 47.6, -21, 66, "deepRock", { shade = false })
			w:box(2, 52, 82, side * 47.6, -66, 66, "deepRockB", { shade = false })
			for k, high in { 24, 14, 27 } do
				w:post(4, high, side * 45, -high - 1, 14 + k * 20, "deepStone", { shade = false })
				w:box(6.4, 1.8, 6.4, side * 45, -high - 1.6, 14 + k * 20, "deepStone", { shade = false })
			end
		end
		-- long cracks, and snow that drifted in from the edge
		for k = 1, 9 do
			local a, x, z = w:rand(360), w:rand(-34, 34), w:rand(32, 92)
			for _ = 1, 3 do
				local nx, nz = x + sin(rad(a)) * 9, z + cos(rad(a)) * 9
				w:bar(x, 0.02, z, nx, 0.02, nz, 0.26, "crackIce", { shade = false }, false, 0.1)
				x, z, a = nx, nz, a + w:rand(-50, 50)
			end
			if k % 2 == 0 then
				w:cyl(w:rand(7, 13), 0.24, (if k % 4 == 0 then 1 else -1) * w:rand(36, 44), -0.02, w:rand(30, 96), "snowDrift", { shade = false })
			end
		end
	end)
	-- what is left of the hall around it
	for i, c in { { -50, 34, 0.9 }, { 50, 34, 1 }, { -52, 54, 0.5 }, { 52, 54, 0.8 }, { -50, 74, 1 }, { 50, 74, 0.45 }, { -26, 106, 1 }, { 26, 106, 0.7 }, { 0, 110, 1 } } do
		w:object(c[1], 0, c[2], i * 31, function()
			w:on(7.6, 3, 7.6, 0, -2, 0, "base")
			Stone.column(w, 4, 27, c[3])
			w:on(6.6, 0.9, 6.6, 0, 1, 0, "frost", { shade = false })
			w:put(3.4, 0, 2, 0, function()
				Relic.shards(w, 2.4, 3, 7)
			end)
			if c[3] == 1 then
				w:on(6.9, 1.2, 6.9, 0, 28.2, 0, "frost")
			end
		end)
	end
	-- two of the fallen still guard it, and a fire that is really warm
	for _, s in { { -30, 28, 28 }, { 30, 28, -28 } } do
		w:object(s[1], 0, s[2], 180 + s[3], function()
			w:on(6, 1.8, 6, 0, -0.4, 0, "stoneB")
			w:put(0, 1.4, 0, 0, function()
				Relic.still(w, 12, 2)
			end)
		end)
	end
	w:object(34, 0, 84, Kit.facing(34, 84, 0, 62), function()
		w:cyl(9, 0.8, 0, -0.1, 0, "stoneB")
		w:put(0, 0.3, 0, 0, function()
			for k = 0, 5 do
				w:box(3.6, 0.7, 0.7, sin(rad(k * 60)) * 0.7, 0.5, cos(rad(k * 60)) * 0.7, "timber", { r = { 0, k * 60, 24 } })
			end
			w:put(0, 1.9, 0, 0, function()
				w:moving("sway", 7, 0.5, function()
					w:box(1.7, 1.7, 1.7, 0, 0, 0, "campFire", { r = { 35, 20, 45 }, shade = false })
					w:box(1, 2.2, 1, 0, 0.9, 0, "campCore", { r = { 0, 45, 8 }, shade = false })
				end)
			end)
			w:light(0, 3.4, 0, "campFire", 34, 1)
			w:motes(3, 3, 3, 0, 4, 0, 3)
			w:smoke(0, 4, 0, 2)
		end)
		w:put(6, 0, 3, 30, function()
			w:on(3.4, 2, 7, 0, 0, 0, "timber")
			w:on(3.8, 0.4, 7.4, 0, 2, 0, "clothA")
		end)
	end)
	Realm.home(w, -35, 82)
end

-- ───────────── the courts ─────────────
-- the mark of the frost: six arms, each with its small branches
local function star(w: W)
	for arm = 0, 5 do
		w:put(0, 0, 0, 0, function()
			w:box(1, 14, 0.14, 0, 7.6, 0, "inlay", { shade = false })
			for k, y in { 5.4, 9, 12 } do
				for side = -1, 1, 2 do
					w:box(0.8, 5.4 - k * 1.1, 0.14, side * (1.9 - k * 0.38), y + 1.6 - k * 0.3, 0, "inlay", { r = { 0, 0, -side * 52 }, shade = false })
				end
			end
		end, 0, arm * 60)
	end
	w:cyl(3, 0.16, 0, 0, 0, "groove", { r = { 90, 0, 0 }, shade = false })
end

local function courts(w: W)
	for i in Realm.RINGS do
		Realm.ring(w, i, function()
			star(w)
		end)
	end
	Realm.walls(w, 5.6)
	-- blades of ice hold the inner seals
	Realm.innerSeals(w, function(side)
		w:on(5, 2, 5.4, 0, -0.3, 0, "base")
		w:on(3, 12, 3.2, 0, 1.7, 0, "stone")
		w:on(3.8, 0.9, 4, 0, 13.4, 0, "frost")
		w:spire(3, 6, 3, 0, 14.2, 0, "iceB")
		w:put(side * 1.6, 0, 0, 0, function()
			w:spire(3, 11, 3.4, 0, 0, 1.2, "iceA")
			w:spire(2.4, 8, 2.6, 0, 0, -1.6, "iceC")
		end, 0, -side * 12)
		for k = 0, 2 do
			Stone.glyph(w, -side * 0.2, 4 + k * 2.8, -1.65, 1.1, "groove")
		end
	end)
	Realm.around(w, function(kind, i, lamp)
		if kind == 1 then
			if i % 3 == 0 then
				Stone.column(w, 3.2, 21, ({ 0.5, 0.8, 1, 0.4 })[i % 4 + 1])
				w:on(5.8, 0.8, 5.8, 0, 0.8, 0, "frost", { shade = false })
			else
				Relic.shards(w, 4.4, 5, ({ 12, 19, 9 })[i % 3 + 1])
			end
		elseif kind == 2 then
			w:on(4.4, 2.6, 4.4, 0, -0.6, 0, "stoneB")
			w:on(5.2, 0.8, 5.2, 0, 2, 0, "frost")
			w:put(0, 2.8, 0, 0, function()
				Stone.brazier(w, 5.4, not lamp)
			end)
		else
			Relic.stone(w, 15, "groove")
		end
	end)
	for _, m in { { 0, -117, 90, 24 }, { 0, -347, 90, 24 }, { 0, -692, 90, 24 }, { 0, -946, 160, 40 } } do
		w:object(m[1], 0, m[2], 0, function()
			w:mist(m[3], m[4], 0, 3, 0, 0.8)
		end)
	end
end

-- a waterfall that stopped, in three steps up the cliff behind it (+z)
local function fall(w: W, wide: number, high: number)
	local function step(tier: number)
		local n = math.floor(wide / 6.5) - tier
		for i = 1, n do
			local x, back, tall = (i - (n + 1) / 2) * 6.5, tier * 15 + w:rand(0, 4), high * w:rand(0.86, 1.06)
			w:on(6.9, tall + 8, 7 + w:rand(4), x, tier * high * 0.94 - 8, back, ({ "waveB", "waveC", "waveA" })[(i + tier) % 3 + 1], { tint = w:rand(-0.08, 0.08) })
			w:on(7.4, 1.6, 9, x, tier * high * 0.94 + tall - 0.6, back, "frost", { r = { w:rand(-8, 8), 0, w:rand(-8, 8) }, shade = false })
			w:put(x + w:rand(-2, 2), tier * high * 0.94 + tall * w:rand(0.5, 0.98), back - 4.4, 0, function()
				if i % 2 == 0 then
					w:spire(w:rand(3, 5.5), tall * w:rand(0.3, 0.6), 3.4, 0, 0, 0, "iceB")
				else
					w:fine(function()
						w:spire(w:rand(3, 5.5), tall * w:rand(0.2, 0.4), 3.4, 0, 0, 0, "iceA")
					end)
				end
			end, 180)
		end
	end
	step(0)
	step(1)
	w:fine(function()
		step(2)
	end)
	for side = -1, 1, 2 do
		w:put(side * wide * 0.36, 0, -4, 0, function()
			Relic.shards(w, 7, 4, 12)
		end)
	end
	w:mist(wide * 0.7, 12, 0, 2, -8, 0.6)
end

-- ───────────── the Still Army ─────────────
-- two hosts that ran at each other: one from the left cliffs, one from the right
local function army(w: W)
	local n = 0
	local function host(x: number, z: number, turn: number, rows: number, cols: number, tall: number)
		for row = 1, rows do
			for col = 1, cols do
				local a, b = (col - (cols + 1) / 2) * tall * 0.86 + w:rand(-1.6, 1.6), (row - (rows + 1) / 2) * tall * 0.95 + w:rand(-2, 2)
				local px, pz = x + cos(rad(turn)) * a + sin(rad(turn)) * b, z - sin(rad(turn)) * a + cos(rad(turn)) * b
				if Realm.outside(px, pz) > 6 then
					n += 1
					local i = n
					w:object(px, under(px, pz) - 0.6, pz, turn, function()
						if i % 2 == 0 then
							w:fine(function()
								Relic.still(w, tall * w:rand(0.92, 1.1), i)
							end)
						else
							Relic.still(w, tall * w:rand(0.92, 1.1), i)
						end
					end)
				end
			end
		end
	end
	-- they come out of the open places in the cliffs, always outside the rings
	for k, n in Realm.NICHES do
		host(n[1] * 80, Realm.RINGS[n[2]][2] - 2, n[1] * 90, 2, if k > 2 then 5 else 4, 12)
	end
	host(-80, -954, -62, 2, 5, 12)
	host(82, -956, 62, 2, 5, 12)
	-- captains, twice as tall, on the ledges beside the rings of the bosses
	for i, c in { { -86, -388, -90, 26 }, { 86, -424, 90, 28 }, { -90, -846, -90, 24 }, { 90, -888, 90, 24 } } do
		w:object(c[1], under(c[1], c[2]) - 1, c[2], c[3], function()
			w:put(0, 0.2, c[4] * 0.4, 0, function()
				Relic.shards(w, c[4] * 0.3, 4, c[4] * 0.6)
			end)
			Relic.still(w, c[4], i)
		end)
	end
end

-- an arrow from its tail at x, y, z along dx, dy, dz, seven studs long
local function arrow(w: W, x: number, y: number, z: number, dx: number, dy: number, dz: number)
	w:bar(x, y, z, x + dx * 7, y + dy * 7, z + dz * 7, 0.34, "grip")
	w:bar(x + dx * 6.6, y + dy * 6.6, z + dz * 6.6, x + dx * 8.4, y + dy * 8.4, z + dz * 8.4, 0.9, "steelEdge", { shade = false }, false, 0.4)
	w:bar(x, y, z, x + dx * 1.7, y + dy * 1.7, z + dz * 1.7, 0.16, "clothA", { shade = false }, false, 1.5)
end

-- the Volley: a cloud of arrows that stopped in the air over the sixth court, points down
local function volley(w: W)
	w:object(0, 0, Realm.RINGS[6][2], 0, function()
		w:colourLast()
		for k = 1, 48 do
			local along, across, up = w:rand(-52, 52), w:rand(-34, 34), w:rand(-9, 9)
			w:fineIf(k % 2 == 0, function()
				arrow(w, along * 0.62 - across * 0.78, 47 - along * 0.34 + up, along * 0.78 + across * 0.62, 0.52 + w:rand(-0.05, 0.05), -0.56 + w:rand(-0.05, 0.05), 0.64)
			end)
		end
	end)
end

-- the captain who gave the order, in a block of clear ice. His eyes light up when somebody comes near
local function captain(w: W)
	w:post(17, 0.8, 0, -0.5, 0, "ringStoneB")
	w:put(0, 0.2, 1, 0, function()
		Relic.still(w, 10.5, 7)
	end)
	w:light(0, 9, -9, "sealPale", 24, 1.1)
	-- one clear crystal around him, with bright ice at his back so that he stands out dark
	w:put(0, 0, 0, 0, function()
		w:box(9.6, 14, 9, 0, 6.6, 0, "mirrorIce", { a = 0.46, shade = false })
		w:put(0, 13.6, 0, 0, function()
			w:spire(9.6, 6.4, 9, 0, 0, 0, "mirrorIce", { a = 0.46, shade = false })
		end)
	end, 0, 3)
	for k, t in { { 0, 17, 6.4 }, { -4.6, 12, 4.6 }, { 4.8, 14, 5 } } do
		w:put(t[1], -0.6, 5.6, k * 24, function()
			w:spire(t[3], t[2], 3.6, 0, 0, 0, if k == 1 then "frost" else "iceA", { shade = false })
		end, 5, -t[1] * 2)
	end
	for k = -1, 1, 2 do
		w:put(k * 5.8, -0.6, -4.4, k * 30, function()
			w:spire(3, 5 + k, 2.4, 0, 0, 0, "iceC", { shade = false })
		end, -10, -k * 12)
	end
end

local function raven(w: W, wide: number?)
	Wild.bird(w, 2.1, "crow", "crowWing", wide)
end

-- what is left on the field: arrows that did land, shields under the snow, dry grass and ravens
local function field(w: W)
	Realm.meadow(w, Plot, "Snow", 120, function(i)
		if i % 6 == 0 then
			for k = -1, 1 do
				local lean = w:rand(-0.2, 0.2)
				arrow(w, k * 1.9 - 1.5 - lean * 7, 5.4 + w:rand(-0.6, 0.6), w:rand(-1.5, 1.5) - 3, 0.24 + lean, -0.86, 0.42)
			end
		elseif i % 6 == 1 then
			w:cyl(4.4, 0.5, 0, 0.7, 0, "stillPlate", { r = { w:rand(20, 60), 0, 0 } })
			w:cyl(1.4, 0.9, 0, 0.8, 0, "bronze", { r = { w:rand(20, 60), 0, 0 }, shade = false })
			w:box(5.4, 1.2, 4.4, 0.6, -0.1, 1.6, "frost", { r = { 6, 20, 0 }, shade = false })
		elseif i % 12 == 2 then
			w:put(0, 0.8, 0, 0, function()
				raven(w)
			end)
		elseif i % 6 == 3 then
			Relic.shards(w, 2.4, 3, w:rand(3, 6))
		else
			Wild.tuft(w, w:rand(2.2, 3.6), "dryGrass")
		end
	end)
	for _, b in { { -58, 6.9, -18 }, { 57, 6.9, -84 }, { -30, 6.6, -117 } } do
		w:object(b[1], b[2], b[3], b[3] * 7, function()
			raven(w)
		end)
	end
	w:object(-70, 74, -150, 0, function()
		raven(w, 30)
		raven(w, 42)
	end)
end

-- ───────────── the held wave ─────────────
local function wave(w: W)
	w:object(0, -8, -1160, 0, function()
		w:colourLast()
		w:far(function()
			-- the wall that faces the valley, in bands that follow the water, thin and pale towards the crest
			local function band(step: number, k: number, of: number, deep: number, color: string)
				local x0, y0 = on(step, (k - 0.5) / of)
				local x1, y1 = on(step + 1, (k - 0.5) / of)
				local ax, ay = on(step, k / of)
				local bx, by = on(step + 1, k / of)
				local thick = math.sqrt(((ax + bx) - (x0 + x1)) ^ 2 + ((ay + by) - (y0 + y1)) ^ 2)
				w:bar(x0, y0, 0, x1, y1, 0, deep, color, { tint = step * 0.045 - 0.26 + w:rand(-0.05, 0.05) }, false, thick * 1.12)
				w:box(thick * 1.1, thick * 1.1, deep - 0.4, x1, y1, 0, color, { tint = step * 0.045 - 0.26, r = { 0, 0, 45 } })
			end
			for step = 1, 10 do
				for k, color in BANDS do
					band(step, k, #BANDS, 60 + (k % 2) * 7, color)
				end
			end
			-- light that is caught between the bands
			for step = 3, 9 do
				for k = 2, 4, 2 do
					local x0, y0 = on(step, k / 6)
					local x1, y1 = on(step + 1, k / 6)
					w:bar(x0, y0, 32, x1, y1, 32, 3, if k == 2 then "sealPale" else "sealLight", { shade = false }, false, 2.6 - step * 0.14)
				end
			end
			-- the tunnel goes on behind it
			local function tunnel(deep: number)
				w:put(deep * 26, -deep * 5, -deep * 62, 0, function()
					for step = 2, 10 do
						band(step, 1, 5, 62, if deep % 2 == 0 then "waveC" else "waveB")
						band(step, 2, 5, 62, "waveA")
					end
				end)
			end
			tunnel(1)
			tunnel(2)
			w:fine(function()
				tunnel(3)
			end)
			-- foam along the crest, and claws where it breaks
			for step = 6, 10 do
				for _ = 1, 4 do
					local f = w:rand()
					local x0, y0 = on(step, 1)
					local x1, y1 = on(step + 1, 1)
					local size = w:rand(9, 17)
					w:box(size * 1.5, size, w:rand(30, 66), x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, w:rand(-8, 10), "frost", { r = { w:rand(-14, 14), w:rand(-20, 20), w:rand(-40, 40) } })
				end
			end
			for i = 0, 13 do
				local f = i / 13
				local step = 8 + math.floor(f * 2.99)
				local g = f * 2.99 % 1
				local x0, y0 = on(step, 0.1)
				local x1, y1 = on(math.min(11, step + 1), 0.1)
				w:put(x0 + (x1 - x0) * g, y0 + (y1 - y0) * g, w:rand(-26, 28), 0, function()
					w:spire(w:rand(9, 15), w:rand(26, 40) + f * 34, 11, 0, 0, 0, if i % 2 == 0 then "waveC" else "iceB")
				end, w:rand(-16, 16), 186 + w:rand(-12, 12) + f * 34)
			end
			-- the spray, stopped in the air
			w:fine(function()
				for _ = 1, 18 do
					local size = w:rand(2.5, 8)
					w:box(size, size, size, w:rand(120, 236), w:rand(70, 236), w:rand(-20, 50), if size > 5 then "iceB" else "frost", { r = { w:rand(90), w:rand(90), w:rand(90) } })
				end
			end)
			-- the ships it carried up the valley: one on the crest, one in the wall, one in the hollow
			w:put(-30, 250, 0, -90, function()
				Relic.ship(w, 92)
			end, 10, 9)
			w:put(-138, 92, 44, 212, function()
				Relic.ship(w, 118)
			end, -16, 22)
			w:put(152, 20, 26, 96, function()
				Relic.ship(w, 112)
			end, 17, -11)
			-- and the first rank it had already taken
			for i, s in { { -150, 26, 52, 34 }, { -58, 22, 60, 42 }, { 28, 10, 58, 36 }, { 96, 16, 62, 44 }, { 230, 10, 46, 38 } } do
				w:put(s[1], s[2], s[3], 180 + i * 23, function()
					Relic.still(w, s[4], i)
				end, 14)
			end
			w:light(0, 60, 80, "sealLight", 60, 3)
		end)
	end)
	-- broken plates of the sea at its foot
	for i = 1, 16 do
		local x, z = w:rand(-210, 210), w:rand(-1082, -976)
		if abs(x) > 34 or z < -1020 then
			w:object(x, -3, z, i * 50, function()
				if i % 3 == 0 then
					Relic.shards(w, 9, 6, w:rand(18, 34))
				else
					w:box(w:rand(16, 30), 4, w:rand(12, 22), 0, 2, 0, if i % 2 == 0 then "iceA" else "iceC", { r = { w:rand(-26, 26), 0, w:rand(-26, 26) } })
				end
			end)
		end
	end
end

-- ───────────── on the cliffs and in the sky ─────────────
local function wild(w: W)
	Realm.scatter(w, Plot, { -200, 200, -930, 230 }, 220, function(x, z, h, out, steep)
		if out < 9 or steep > 1.2 or (abs(x) < 56 and z > 10 and z < 114) then
			return nil
		end
		local i = math.floor(x - z)
		local function grow()
			if i % 5 == 0 then
				Relic.shards(w, 5, 5, w:rand(12, 26))
			elseif i % 5 == 1 then
				Wild.dead(w, w:rand(18, 30), i)
			else
				Wild.pine(w, w:rand(22, 38), i)
			end
		end
		return function()
			if out > 95 then
				w:far(function()
					Wild.farPine(w, w:rand(22, 36))
				end)
			elseif i % 2 == 0 then
				w:fine(grow)
			else
				grow()
			end
		end
	end)
	for i, c in { { 84, 104, 26, 52 }, { -86, 108, 26, 58 }, { -92, -58, 28, 58 }, { 94, -178, 30, 66 }, { -96, -296, 32, 76 }, { 96, -474, 30, 72 }, { -96, -636, 28, 66 }, { 96, -756, 32, 80 } } do
		w:object(c[1], under(c[1], c[2]) - 24, c[2], i * 60, function()
			Wild.crag(w, c[3], c[4])
			w:put(c[3] * 0.5, 14, c[3] * 0.2, 0, function()
				Relic.shards(w, 9, 4, 30)
			end)
		end)
	end
	-- what the mountain poured into two of the open places
	local x, z, tx, tz = Realm.niche(2)
	w:object(x + 18, -1, z, Kit.facing(x, z, tx, tz), function()
		fall(w, 60, 27)
	end)
	x, z, tx, tz = Realm.niche(1)
	w:object(x - 18, -1, z, Kit.facing(x, z, tx, tz), function()
		fall(w, 46, 24)
	end)
	-- a watchtower of the old host, and weapons that never landed
	w:object(116, under(116, -118) - 6, -118, 20, function()
		Stone.tower(w, 17, 52, { top = "ruin", glass = "hole" })
	end)
	w:object(-104, under(-104, -512) - 12, -512, 0, function()
		w:put(0, 0, 0, 0, function()
			Relic.spear(w, 170, "groove")
		end, 10, -22)
	end)
	x, z = Realm.niche(3)
	w:object(x + 6, -7, z, 0, function()
		w:put(0, 0, 0, 30, function()
			Relic.sword(w, 92, "groove")
		end, 8, -14)
	end)
	-- curtains of cold light that hang across the whole sky, lower on the left, brightest at their hem
	w:far(function()
		for r, o in { { -1080, 400, 0.4, 190, -0.34 }, { -1280, 680, 2.1, 240, 0.22 } } do
			local color = if r == 1 then "auroraA" else "auroraB"
			local function at(k: number): (number, number, number)
				return k * 116, o[2] + k * 15 + sin(k * 1.1 + o[3]) * 11, o[1] + k * 116 * o[5] + sin(k * 0.95 + o[3]) * 66
			end
			w:object(0, 0, 0, 0, function()
				w:colourFirst() -- the first thing you see here, and the picture on the game's page
				w:moving("drift", 18, 46, function()
					for k = -8, 8 do
						local x0, y0, z0 = at(k)
						local x1, y1, z1 = at(k + 1)
						local long = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
						w:put((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, math.deg(math.atan2(-(z1 - z0), x1 - x0)), function()
							local lean = math.deg(math.atan2(y1 - y0, long))
							for band, a in { 0.34, 0.2, 0.1 } do
								w:box(long + 0.6, o[4] * (0.1 + band * 0.14), 1.4, 0, o[4] * ({ 0, 0.24, 0.62 })[band], 0, color, { a = a, r = { 0, 0, lean }, shade = false })
							end
							w:box(w:rand(4, 9), o[4] * w:rand(0.7, 1.3), 1, w:rand(-0.4, 0.4) * long, o[4] * 0.42, 2, color, { a = 0.16, shade = false })
						end)
					end
				end, 3)
			end)
		end
	end)
end

return function(w: W)
	Realm.palette(w, "mirrorwinter", "sleepingGiant", {
		stone = "8C95A6 wall blocks", stoneB = "707A8E wall darkblocks", base = "4C5466 wall cobble", trimStone = "B4BECD wall limestone", slateRoof = "34405A roof shingle", rubble = "6E788A rock slate",
		cragA = "4E5668 rock slate", cragB = "444B5C rock rock", cragC = "5C6578 rock slate", ringDark = "4A5264 path slate", ringStone = "B2BBC9 path limestone", ringStoneB = "98A2B4 path slate", ringHeart = "66718A path granite",
		inlay = "C9D4E4 trim metal", groove = "72C8F4 trim neon", moss = "DCE7F3 leaf snow", ivy = "B9D3E8 leaf glacier",
		pineA = "33483F leaf grass", pineB = "2A3C38 leaf grass", pineC = "8FA5B0 leaf snow", deadWood = "565563 wood wood", farWood = "4A5C66 sky2 grass",
		fire = "3C9CF0 light neon", fireCore = "BFE9FF light neon", lamp = "8CCBFF light neon", campFire = "FF8A34 light neon", campCore = "FFD78A light neon",
		clothA = "5E2A36 cloth fabric", clothB = "274A5E cloth fabric",
		mirrorIce = "A9CBE8 path glass", crackIce = "EAF4FC path smooth", snowDrift = "E2EAF5 ground snow", dryGrass = "66645A leaf grass", deep1 = "D9B8A6 sky2 neon", deep2 = "BFB0B8 sky2 neon", deep3 = "9BA4C6 sky2 neon", deep4 = "728BBE sky2 neon", deep5 = "4C68A2 sky2 neon", deep6 = "2C427A sky2 neon", deepIce = "A9C8E0 sky2 neon", deepIceB = "7299C2 sky2 neon",
		deepRock = "3E4860 rock slate", deepRockB = "2A3350 rock slate", deepStone = "7F8AA0 wall limestone", bone = "D9E7F3 wall ice", boneB = "B4CFE4 wall ice",
		waveA = "2F5F8A rock glacier", waveB = "5E98C4 rock glacier", waveC = "A6D0EA rock ice", auroraA = "5CE8C0 light neon", auroraB = "8C7CFA light neon",
		farPlain = "C6D2E4 sky2 snow", farRock = "66738E sky2 slate", farRockB = "7886A2 sky2 slate", farSnow = "DDE6F4 sky2 snow",
	})
	Realm.marks(w, true)
	Realm.gate(w, function(side)
		Relic.stag(w, 46, -side, "sealLight")
	end)
	pool(w)
	courts(w)
	field(w)
	volley(w)
	Realm.wayOn(w)
	army(w)
	wild(w)
	wave(w)
	w:object(37, 0, 55, Kit.facing(37, 55, 4, 68), function()
		captain(w)
	end)
	Realm.plaque(w, 25, 58, 4, 68, "The Captain", { "He gave the order to charge.", "Watch his eyes as you pass." })
	Realm.plaque(w, 55, -660, 20, -642, "The Volley", { "Nine hundred arrows.", "They are still on their way." })
	Realm.plaque(w, 17, 38, 3, 66, "The Held Wave", { "The sea rose against the mountain.", "It never arrived." })
	Realm.plaque(w, -17, 38, -3, 66, "The Still Army", { "It was charging.", "It is still charging." })
	Realm.plaque(w, -27, 64, -6, 62, "The Mirror", { "It shows this gate before the war.", "Do not look for yourself in it." })
	Realm.sky(w, { high = 400, snow = 0.28, plain = -40, palace = true })
end
