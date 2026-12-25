--!strict
-- Kiln Deep: the forges inside a burning mountain. The warden of fire built an iron soldier as big as a hill and gave it a
-- heart of fire, the Emberheart. The heart beats. The soldier has not opened its eyes yet, and the chains are old.
local Kit = require(script.Parent.Kit)
local Plot = require(script.Parent.Lands.kilnDeep)
local Realm = require(script.Parent.Realm)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local sin, cos, rad, abs, min = math.sin, math.cos, math.rad, math.abs, math.min

local LAVA = -3.4 -- how high the lava stands

local function under(x: number, z: number): number
	return (Plot.at(x, z))
end

-- ───────────── fire ─────────────
-- falling lava, wide and high studs, facing -z: strands that run side by side, with pieces of crust that ride down on them
local function fall(w: W, wide: number, high: number)
	for k, f in { { -0.4, 0.24, 0 }, { -0.18, 0.26, 0.5 }, { 0.06, 0.3, 0.2 }, { 0.3, 0.24, 0.6 }, { 0.45, 0.14, 0.1 } } do
		w:on(wide * f[2], high * (1 - (k * 3 % 5) * 0.012), 1.2 + f[3], wide * f[1], 0, -f[3] / 2, ({ "lavaDeep", "lava", "lava", "lava", "lavaDeep" })[k], { shade = false })
	end
	w:on(wide * 0.07, high, 2.2, wide * 0.14, 0, 0, "lavaCore", { shade = false })
	w:on(wide * 0.04, high * 0.9, 2, wide * -0.2, 0, 0, "lavaCore", { shade = false })
	for k = 0, 4 do
		w:put((k % 3 - 1) * wide * 0.3, high, -1, 0, function()
			w:moving("pour", high - 2, high / 13, function()
				w:box(wide * w:rand(0.06, 0.16), high * w:rand(0.06, 0.16), 0.5, 0, 0, 0, if k % 2 == 0 then "crust" else "lavaCore", { shade = false })
			end, 0, k / 5)
		end)
	end
end

-- a lava fall between walls of cooled columns, standing in the moat. It faces -z
local function spout(w: W, wide: number, high: number)
	fall(w, wide, high)
	for side = -1, 1, 2 do
		w:put(side * (wide * 0.5 + 6), 0, 3, 0, function()
			Wild.pipes(w, 7.5, 9, high * 1.24)
		end)
	end
	w:put(0, 0, 6, 0, function()
		Wild.pipes(w, wide * 0.6, 6, high * 1.1)
	end)
	w:on(wide + 4, 2.4, 9, 0, high - 0.6, 3, "pipeB", { r = { -4, 0, 0 } })
	w:on(wide * 0.84, 1, 9, 0, high + 1.2, 1.6, "lava", { r = { -4, 0, 0 }, shade = false })
	w:light(0, high * 0.35, -7, "fire", 56, 1.7)
end

-- pieces of cooled crust that float on the lava
local function crust(w: W)
	local n = 0
	for _ = 1, 1500 do
		local x, z = w:rand(-125, 125), w:rand(-1120, 124)
		if n < 150 and under(x, z) < -14 and under(x + 9, z) < -12 and under(x - 9, z) < -12 and under(x, z + 9) < -12 and under(x, z - 9) < -12 then
			n += 1
			w:object(x, LAVA, z, w:rand(360), function()
				local s = if z < -940 then w:rand(14, 30) else w:rand(6, 13)
				w:fineIf(n % 2 == 0, function()
					w:moving(if n % 3 == 0 then "drift" else "bob", if n % 3 == 0 then 2.4 else 0.35, w:rand(7, 13), function()
						w:box(s, 1.3, s * 0.72, 0, 0.5, 0, "crust", { r = { w:rand(-3, 3), 0, w:rand(-3, 3) }, shade = false })
						w:box(s * 0.7, 1.5, s * 0.66, s * 0.32, 0.4, s * 0.2, "crust", { r = { w:rand(-3, 3), 38, 0 }, tint = -0.14, shade = false })
					end, 0.1)
				end)
			end)
		end
	end
end

local function lava(w: W)
	w:object(0, LAVA - 1.5, -595, 0, function()
		w:box(640, 3, 1470, 0, 0, 0, "lava", { shade = false })
	end)
	crust(w)
	-- light that comes from below
	for i, p in { { -73, 40 }, { 74, 40 }, { -78, -118 }, { 78, -470 }, { -78, -640 }, { 0, -952 } } do
		w:object(p[1], LAVA + 6, p[2], 0, function()
			w:light(0, 0, 0, "fire", 70, 2)
			if i < 5 then
				w:motes(40, 6, 50, 0, 2, 0, 6)
			end
		end)
	end
end

-- ───────────── glass ─────────────
-- molten glass that splashed out of the ground in the war and froze: n blades up to high studs around a place r wide
local function splash(w: W, r: number, n: number, high: number, a: string, b: string, far: boolean?)
	local function blade(k: number, h: number, far: number, lean: number)
		w:put(0, 0, 0, k * 137 + w:rand(-14, 14), function()
			w:put(0, -h * 0.1, -far, 0, function()
				-- only the two greatest blades are clear: seeing through costs a phone more than seeing
				w:spire(h * w:rand(0.13, 0.2), h * 1.1, h * w:rand(0.05, 0.08), 0, 0, 0, if k % 3 == 0 then b else a, { a = if k < 3 and not far then 0.8 else 1, tint = w:rand(-0.2, 0.08), shade = false })
			end, -lean, w:rand(-7, 7))
		end)
	end
	for k = 1, n do
		blade(k, high * (1.06 - 0.5 * (k - 1) / n), r * (k - 1) / n, 6 + 30 * (k - 1) / n)
	end
	-- the sun comes through the glass and draws on the ground
	if not far then
		w:put(0, 0.06, 0, 0, function()
			Stone.ripples(w, r * 2 + high * 1.5, b, 0.5)
		end)
	end
	w:fine(function()
		for k = 1, 4 do
			blade(k + n, high * w:rand(0.2, 0.34), r * 1.1, w:rand(38, 58))
		end
	end)
end

-- a slab of stone with the shape of a sword cut into it, full of glowing metal
local function mould(w: W, h: number)
	w:put(0, -1, 0, 0, function()
		w:on(h * 0.46, h, h * 0.13, 0, 0, 0, "stoneB")
		w:on(h * 0.54, h * 0.1, h * 0.24, 0, 0, 0, "base")
		w:on(h * 0.5, h * 0.05, h * 0.17, 0, h, 0, "scaleC")
		for side = -1, 1, 2 do
			w:on(h * 0.035, h * 0.96, h * 0.16, side * h * 0.23, h * 0.03, 0, "scaleC")
		end
		-- it leans and its guard is bent, so that nobody takes it for a cross
		w:put(0, h * 0.5, -h * 0.068, 0, function()
			w:on(h * 0.09, h * 0.42, h * 0.02, 0, -h * 0.27, 0, "groove", { shade = false })
			w:box(h * 0.064, h * 0.064, h * 0.02, 0, -h * 0.27, 0, "groove", { r = { 0, 0, 45 }, shade = false })
			for side = -1, 1, 2 do
				w:box(h * 0.13, h * 0.036, h * 0.02, side * h * 0.07, h * 0.15, 0, "groove", { r = { 0, 0, side * -28 }, shade = false })
			end
			w:on(h * 0.034, h * 0.14, h * 0.02, 0, h * 0.19, 0, "groove", { shade = false })
			w:box(h * 0.07, h * 0.07, h * 0.02, 0, h * 0.35, 0, "groove", { r = { 0, 0, 45 }, shade = false })
		end, 0, 24)
	end, -7)
end

-- ───────────── the forge yard ─────────────
-- a wheel in the x-y plane, r wide to its rim, with buckets that the lava fills
local function wheel(w: W, r: number)
	for k = 0, 9 do
		w:put(0, 0, 0, 0, function()
			w:box(r * 0.66, r * 0.11, 2.6, 0, r * 0.93, 0, "scaleB")
			w:box(r * 0.3, r * 0.3, 3.6, r * 0.05, r * 1.06, 0, "scaleC", { r = { 0, 0, 18 } })
			w:box(r * 0.22, r * 0.1, 3.2, r * 0.04, r * 1.2, 0, "lava", { r = { 0, 0, 18 }, shade = false })
			if k % 2 == 0 then
				w:box(r * 0.09, r * 0.92, 1.6, 0, r * 0.46, 0, "timber")
			end
		end, 0, k * 36)
	end
	w:cyl(r * 0.4, 4.4, 0, 0, 0, "scaleA", { r = { 90, 0, 0 } })
end

-- The oldest forge: a lava fall turns the wheel, the wheel lifts the hammer, and the hammer has never stopped
local function forge(w: W)
	w:on(34, 1, 22, 2, -0.7, 2, "base")
	-- the anvil, and the blade that lies on it
	w:on(8, 4.4, 6.4, -5, 0.2, -2, "stoneB")
	w:on(9, 0.9, 7.2, -5, 4.2, -2, "scaleC")
	w:on(5, 2.6, 3.4, -5, 5, -2, "scaleB")
	w:on(11, 2.6, 4.6, -5, 7.4, -2, "scaleA")
	w:put(-10.4, 8.8, -2, 0, function()
		w:spire(2.4, 4.4, 3.4, 0, 0, 0, "scaleA")
	end, 0, 90)
	w:on(9.6, 0.5, 1.2, -5, 10, -2, "lavaCore", { shade = false })
	w:on(3, 0.6, 1.8, -5, 10, -2, "fireCore", { shade = false })
	-- the hammer
	w:put(8, 13, -2, 0, function()
		w:moving("strike", -34, 4.4, function()
			w:box(22, 2, 2, -4, 0, 0, "timber")
			w:box(1.2, 2.6, 2.6, -8, 0, 0, "scaleC")
			w:box(1.2, 2.6, 2.6, 2, 0, 0, "scaleC")
			w:box(6, 7, 6, -13, 0.8, 0, "scaleA")
			w:box(6.6, 1.4, 6.6, -13, -2, 0, "scaleC")
			w:box(5, 1.6, 5, -13, 4.8, 0, "scaleB")
			Stone.glyph(w, -13, 1, -3.1, 2.6, "groove")
		end, 0, 0)
	end)
	for k = 0, 8 do
		w:put(-5, 10.6, -2, 0, function()
			w:moving("blink", 0, 4.4, function()
				local a = rad(k * 40 + 12)
				w:bar(cos(a) * 1.6, 0.4, sin(a) * 1.6, cos(a) * w:rand(5, 9), w:rand(1.4, 5), sin(a) * w:rand(5, 9), 0.34, "fireCore", { shade = false })
			end, 0, 0)
		end)
	end
	for side = -1, 1, 2 do
		w:on(2.2, 17, 2.2, 8, 0, -2 + side * 2.6, "timber")
		w:bar(8, 12, -2 + side * 2.6, 13, 0, -2 + side * 2.6, 1.6, "timber")
	end
	w:box(3.2, 2, 9, 8, 17, -2, "timber")
	-- the wheel, the stone channel that feeds it, and the fire hole behind the anvil
	w:put(17, 11, 5, 0, function()
		w:moving("spin", 0, 11, function()
			w:put(0, 0, 0, 0, function()
				wheel(w, 9)
			end, 90)
		end, 0, 0)
	end, -90)
	w:on(3, 12, 3, 17, -0.4, 8.6, "stoneB")
	w:box(5, 3.4, 20, 23.6, 23, 14, "stoneB", { r = { 5, 0, 0 } })
	w:box(3, 1, 20.4, 23.6, 24.6, 14, "lava", { r = { 5, 0, 0 }, shade = false })
	w:on(5.6, 24, 5, 23.6, -1, 18, "stone")
	w:on(2.4, 24, 1.2, 24.4, -0.6, 3.9, "lava", { shade = false })
	for k = 0, 2 do
		w:put(24.4, 23, 3.2, 0, function()
			w:moving("pour", 21, 1.1, function()
				w:box(1.4, 2.6, 0.5, w:rand(-0.4, 0.4), 0, 0, if k == 1 then "crust" else "lavaCore", { shade = false })
			end, 0, k / 3)
		end)
	end
	w:put(-6, 0, 9, 0, function()
		w:on(20, 16, 6, 0, -0.6, 2, "stone")
		w:on(21.4, 1.6, 7.4, 0, 15, 2, "trimStone")
		w:on(9, 7, 1.6, 0, 1, -1.4, "lavaCore", { shade = false })
		w:cyl(9, 1.6, 0, 8, -1.4, "lavaCore", { r = { 90, 0, 0 }, shade = false })
		w:put(0, 8, -1.6, 0, function()
			Stone.arch(w, 10, 5.4, 2, 2, 9, "trimStone")
		end)
		for side = -1, 1, 2 do
			w:on(2.2, 8.6, 2.2, side * 5.8, -0.4, -1.6, "trimStone")
		end
		w:on(8.4, 26, 6, 3, 16, 2.4, "stoneB", { r = { 0, 0, 0 } })
		w:on(9.6, 1.6, 7.2, 3, 32, 2.4, "trimStone")
		w:on(7, 3, 5, 3, 41, 2.4, "stone")
		w:smoke(3, 45, 2.4, 9)
		w:light(0, 6, -6, "fire", 30, 1.4)
	end)
	w:motes(20, 6, 8, -5, 10, -2, 5)
end

-- a great pot on chains, tipped over a mould in the floor. The metal never stops running
local function crucible(w: W)
	for side = -1, 1, 2 do
		w:on(2.6, 25, 2.6, side * 10, -0.6, 2, "timber")
		w:on(4, 2, 4, side * 10, -0.4, 2, "base")
		w:bar(side * 10, 16, 2, side * 4, 24, 2, 1.4, "timber")
	end
	w:box(26, 2.8, 3, 0, 25, 2, "timber")
	w:box(3, 3.8, 4, 0, 25, 2, "scaleC")
	w:put(0, 24, 2, 0, function()
		w:moving("sway", 2, 5, function()
			for side = -1, 1, 2 do
				w:bar(0, 0, 0, side * 4.4, -8.6, 0, 0.6, "scaleC")
			end
			w:put(0, -9.6, 0, 0, function()
				Relic.shell(w, 9, { { 2.6, -5.6 }, { 4, -4 }, { 4.7, 0 }, { 5, 3 } }, 0.9, function(i, k)
					return if i == 3 then "scaleC" elseif k % 3 == 0 then "scaleA" else "scaleB"
				end)
				w:cyl(9, 0.8, 0, 2, 0, "lavaCore", { shade = false })
				w:cyl(5, 1, 0, -5.4, 0, "scaleB")
				w:box(2.6, 0.7, 3, 0, 3, -5.4, "scaleC")
				Stone.glyph(w, 0, -1, -5, 2.6, "groove")
			end, -24)
		end)
	end)
	-- the stream, and the sword that is being cast
	w:on(1.2, 14.4, 1, 0, 0.4, -4.2, "lava", { shade = false })
	for k = 0, 2 do
		w:put(0, 14, -4.8, 0, function()
			w:moving("pour", 13, 0.9, function()
				w:box(0.6, 1.8, 0.3, 0, 0, 0, "lavaCore", { shade = false })
			end, 0, k / 3)
		end)
	end
	w:put(0, 0, -6, 0, function()
		w:on(26, 1, 10, 0, -0.5, 0, "stoneB")
		w:box(20, 0.24, 1.8, -1, 0.56, 0, "lava", { shade = false })
		w:box(1.2, 0.24, 6, 7, 0.56, 0, "lava", { shade = false })
		w:box(4.4, 0.24, 1, 10, 0.56, 0, "lava", { shade = false })
		w:box(2, 0.28, 2, 0, 0.6, 1.4, "lavaCore", { r = { 0, 45, 0 }, shade = false })
	end)
	w:light(0, 4, -6, "fire", 26, 1.1)
	w:motes(8, 4, 6, 0, 3, -5, 4)
end

-- a glass oven like a beehive, with the glass that was saved around it
local function oven(w: W)
	w:on(17, 1, 17, 0, -0.6, 0, "base", { r = { 0, 45, 0 } })
	Relic.shell(w, 10, { { 6.6, 0 }, { 6.8, 3 }, { 6, 6.4 }, { 4, 9.4 }, { 1.8, 11 } }, 1.2, function(i, k)
		return if (i + k) % 3 == 0 then "stoneRed" else "stone"
	end, function(i, k)
		return not (i <= 2 and k == 10)
	end)
	w:on(5, 5.4, 1, 0, 0.6, -4.6, "lavaCore", { shade = false })
	w:put(0, 4.4, -6.6, 0, function()
		Stone.arch(w, 5.4, 2.8, 1.4, 1.8, 7, "trimStone")
	end)
	w:on(3.4, 9, 3.4, 0, 10, 0, "stoneRed")
	w:on(4.4, 1, 4.4, 0, 18.6, 0, "trimStone")
	w:smoke(0, 20.6, 0, 4)
	w:light(0, 4, -9, "fire", 24, 1.1)
end

local function yard(w: W)
	w:object(0, 0, 60, 0, function()
		w:colourFirst()
		for k = 0, 12 do
			w:box(w:rand(7.6, 9.6), 0.7, w:rand(4.4, 6), w:rand(-1, 1), -0.3, 38 - k * 6.2, if k % 3 == 0 then "pavingB" else "paving", { r = { 0, w:rand(-8, 8), 0 }, tint = w:rand(-0.1, 0.04), shade = false })
		end
		w:cyl(23, 0.7, 0, -0.32, 4, "ringDark", { shade = false })
		w:cyl(18.6, 0.7, 0, -0.27, 4, "ringStone", { shade = false })
		w:ring(24, 10, 0.7, 0.7, -0.62, "lava", { shade = false })
		w:put(0, 0.12, 4, 0, function()
			Stone.emblem(w, 15, "inlay")
		end, -90)
		-- two veins of fire run beside the way to the gate
		for side = -1, 1, 2 do
			for k = 0, 11 do
				if k ~= 5 and k ~= 6 then
					local x, z = side * (6.6 + sin(k * 1.3) * 0.8), 38 - k * 7
					w:bar(x, -0.1, z + 3.5, side * (6.6 + sin((k + 1) * 1.3) * 0.8), -0.1, z - 3.5, 0.7, "lava", { shade = false }, false, 0.5)
					w:fine(function()
						w:box(1.4, 0.6, 6.4, x + side * 1.2, -0.14, z, "stoneB", { r = { 0, w:rand(-7, 7), 0 }, shade = false })
						w:box(1.4, 0.6, 6.4, x - side * 1.2, -0.14, z, "base", { r = { 0, w:rand(-7, 7), 0 }, shade = false })
					end)
				end
			end
		end
	end)
	w:object(35, 0, 95, Kit.facing(35, 95, 2, 62), function()
		forge(w)
	end)
	Realm.home(w, -35, 82)
	w:object(48, 0, 60, Kit.facing(48, 60, 0, 58), function()
		crucible(w)
	end)
	w:object(-41, 0, 57, Kit.facing(-41, 57, 0, 60), function()
		oven(w)
	end)
	-- a small anvil for the smith who works outside
	w:object(-28, 0, 45, 30, function()
		w:on(3, 2, 3, 0, -0.2, 0, "timber")
		w:on(4.4, 1.1, 1.7, 0, 1.8, 0, "scaleA")
		w:on(3, 0.2, 0.6, 0, 2.9, 0, "lavaCore", { shade = false })
	end)
	for i, s in { { -47, 37, 4, 6, 17 }, { -26, 101, 3, 5, 12 }, { 46, 40, 3, 5, 12 }, { -50, 72, 3, 5, 14 } } do
		w:object(s[1], 0, s[2], w:rand(360), function()
			splash(w, s[3], s[4], s[5], if i % 2 == 0 then "glassB" else "glassA", if i % 3 == 0 then "glassC" else "glassA")
		end)
	end
end

-- ───────────── the courts ─────────────
-- the mark of the forge: two crossed hammers
local function mark(w: W)
	for side = -1, 1, 2 do
		w:put(0, 0, 0, 0, function()
			w:box(1.1, 26, 0.14, 0, -1, 0, "inlay", { shade = false })
			w:box(10, 4.6, 0.14, 0, 11.4, 0, "inlay", { shade = false })
			w:box(2.6, 6.4, 0.15, 0, 11.4, 0, "inlay", { shade = false })
			w:box(2.4, 1, 0.14, 0, -13.4, 0, "inlay", { shade = false })
		end, 0, side * 40)
	end
	w:cyl(4, 0.16, 0, 0, 0, "groove", { r = { 90, 0, 0 }, shade = false })
end

local function courts(w: W)
	for i in Realm.RINGS do
		Realm.ring(w, i, function()
			mark(w)
		end)
	end
	Realm.walls(w, 5.6)
	-- furnaces with iron doors hold the inner seals
	Realm.innerSeals(w, function(side)
		w:on(5.6, 1.8, 6, 0, -0.4, 0, "base")
		w:on(4.4, 11, 4.8, 0, 1.2, 0, "stone")
		w:on(5.2, 1.2, 5.6, 0, 11.6, 0, "scaleC")
		w:on(3.2, 3.6, 3.6, 0, 12.8, 0, "stoneB")
		w:on(3.8, 0.8, 4.2, 0, 16, 0, "scaleC")
		for face = -1, 1, 2 do
			w:box(2.4, 5, 0.4, 0, 5.4, face * 2.4, "lavaCore", { shade = false })
			for k = -1, 1 do
				w:box(0.4, 5.6, 0.7, k * 0.8, 5.4, face * 2.5, "scaleB", { shade = false })
			end
		end
		w:box(0.6, 2, 2, side * 2.4, 9, 0, "scaleC", { r = { 45, 0, 0 } })
	end)
	Realm.around(w, function(kind, i, lamp)
		if kind == 1 then
			if i % 3 == 0 then
				Wild.pipes(w, 4.6, 7, 17)
			elseif i % 3 == 1 then
				splash(w, 2.2, 6, w:rand(12, 17), if i % 2 == 0 then "glassA" else "glassB", if i % 2 == 0 then "glassC" else "glassA")
			else
				-- a chimney without its forge
				w:on(6.4, 1.6, 6.4, 0, -0.5, 0, "base")
				w:on(5, 9, 5, 0, 1, 0, "stoneRed", { r = { 0, 0, 1.5 } })
				w:on(5.8, 1, 5.8, 0, 9.6, 0, "trimStone", { r = { 0, 0, 1.5 } })
				w:on(4.2, 5 + i % 4, 4.2, 0, 10.4, 0, "stone", { r = { 0, 8, 2 } })
				w:on(2.2, 3, 0.6, 0, 1.6, -2.4, "lavaCore", { shade = false })
			end
		elseif kind == 2 then
			w:on(5, 2.4, 5, 0, -0.6, 0, "stoneB")
			w:on(5.6, 0.8, 5.6, 0, 1.8, 0, "scaleC")
			w:put(0, 2.6, 0, 0, function()
				Stone.brazier(w, 5.8, true)
				if lamp and i % 2 == 0 then
					w:light(0, 7, 0, "lamp", 26, 0.9)
				end
			end)
		else
			mould(w, 17)
		end
	end)
	for _, m in { { 0, -347, 90, 30 }, { 0, -692, 90, 30 }, { 0, -944, 170, 40 } } do
		w:object(m[1], -4, m[2], 0, function()
			w:mist(m[3], m[4], 0, 3, 0, 0.8)
		end)
	end
	-- the fingers of an iron hand reach out of the moat beside the third court. There were two soldiers once
	local x, z, tx, tz = Realm.niche(2)
	w:object(x - 12, LAVA - 4, z, Kit.facing(x, z, tx, tz), function()
		w:light(0, 12, -14, "fire", 44, 2)
		w:put(0, 0, 0, 0, function()
			w:box(24, 34, 13, 0, 8, 3, "scaleB")
			w:box(26, 4, 15, 0, 22, 3, "bronzeB")
			w:box(20, 3, 13.6, 0, 10, 3, "lava", { shade = false })
			for k = -1, 2 do
				local x = k * 6.6 - 3.3
				w:bar(x, 24, 3, x * 1.2, 37 - abs(k - 0.5) * 2, 1, 5.4, "scaleA", nil, false, 6.4)
				w:bar(x * 1.2, 37 - abs(k - 0.5) * 2, 1, x * 1.3, 45 - abs(k - 0.5) * 3, -8, 4.8, "scaleB", nil, false, 5.6)
				w:bar(x * 1.3, 45 - abs(k - 0.5) * 3, -8, x * 1.3, 42 - abs(k - 0.5) * 3, -17, 4.2, "scaleC", nil, false, 5)
				w:box(5.8, 1.6, 6.8, x * 1.2, 37 - abs(k - 0.5) * 2, 0.6, "lava", { shade = false })
			end
			w:bar(-13, 8, 2, -21, 22, -4, 6.4, "scaleA", nil, false, 7)
			w:bar(-21, 22, -4, -19, 32, -11, 5.4, "scaleB", nil, false, 6)
		end, -8, 7)
	end)
end

-- ───────────── what the masters left ─────────────
-- a stump of black columns that stands in the moat, wide studs across and level with the courts
local function rock(w: W, wide: number)
	for k = 0, 2 do
		w:on(wide - k * 2, 30, wide * 0.72 - k * 2, 0, -30 - k * 0.6, 0, if k == 1 then "pipeB" else "pipeA", { r = { 0, k * 60, 0 } })
	end
	w:around(7, wide * 0.56, function(k)
		w:on(5.4, 24 + (k * 5) % 7, 4.8, 0, -30, 0, if k % 2 == 0 then "pipeA" else "pipeB", { r = { 0, k * 30, 0 }, tint = w:rand(-0.1, 0.05) })
	end)
end

-- the Last Breath: a vessel of glass as big as a house, held by an iron claw. The fire inside still rises and sinks
local function breath(w: W)
	local x, z, tx, tz = Realm.niche(3)
	w:object(x - 12, 1, z, Kit.facing(x, z, tx, tz), function()
		w:colourLast()
		rock(w, 25)
		w:on(20, 4, 20, 0, -1, 0, "base")
		w:on(16, 2.4, 16, 0, 3, 0, "scaleC")
		w:put(0, 3.8, -8.1, 0, function()
			w:moving("wake", 0.1, 1, function()
				for k = -1, 1 do
					Stone.glyph(w, k * 4, 0.4, 0, 1.6, "glassGlow")
				end
			end, 90)
		end)
		for k = 0, 4 do
			w:put(0, 0, 0, k * 72 + 36, function()
				w:bar(0, 4, -5, 0, 12, -14.4, 2.4, "scaleA", nil, false, 2)
				w:bar(0, 12, -14.4, 0, 23, -15, 2, "scaleB", nil, false, 1.7)
				w:bar(0, 23, -15, 0, 31.4, -9, 1.4, "scaleA", nil, false, 1.2)
			end)
		end
		w:ball(25, 25, 25, 0, 20, 0, "glassB", { a = 0.34 })
		w:post(6.6, 8, 0, 31.4, 0, "glassB", { a = 0.5 })
		w:post(9.6, 1.3, 0, 38.6, 0, "glassB")
		-- the pipe it was blown with, broken off
		w:bar(0, 39, 0, 7, 55, 3, 1.7, "bronzeEdge", nil, true)
		w:bar(4.6, 49.5, 2, 5.2, 51, 2.2, 2.6, "scaleC", nil, true)
		w:put(0, 19, 0, 0, function()
			w:moving("bob", 2.6, 7, function()
				w:moving("spin", 1, 11, function()
					for k = 1, 12 do
						local a, up = rad(k * 47), k * 1.35 - 9
						local far = 7.4 * cos(rad((k - 5) * 13))
						local size = 3.4 - abs(k - 5) * 0.22
						w:box(size * 1.7, size * 0.6, size * 0.7, sin(a) * far, up, cos(a) * far, if k % 3 == 0 then "lavaCore" elseif k % 3 == 1 then "lava" else "hearth", { r = { 0, k * 47 + 90, 24 }, shade = false })
					end
				end)
				-- a drop of white fire: wide and round below, a long point above
				w:spire(5.4, 11, 5.4, 0, -1, 0, "lavaCore", { shade = false })
				w:put(0, -0.9, 0, 0, function()
					w:spire(5.4, 4, 5.4, 0, 0, 0, "lavaCore", { shade = false })
				end, 180)
			end)
		end)
		w:light(0, 22, -16, "glassGlow", 46, 1.4)
	end)
end

-- the Split Anvil. One blow went through it, and the cut has never cooled
local function anvil(w: W)
	local x, z, tx, tz = Realm.niche(4)
	w:object(x + 12, 8, z, Kit.facing(x, z, tx, tz), function()
		w:colourLast()
		rock(w, 33)
		w:on(36, 3, 22, 0, -1.6, 0, "base")
		for side = -1, 1, 2 do
			w:put(side * 1.5, 1, 0, 0, function()
				w:on(13, 4.4, 16, side * 7.4, 0, 0, "scaleA")
				w:on(9, 6, 10, side * 5, 4.2, 0, "scaleB")
				w:on(15, 7, 13, side * 8, 10, 0, "scaleA")
				w:on(15.4, 1, 13.6, side * 8, 16.6, 0, "steelB")
				-- the hot side of the cut
				w:on(0.8, 16.8, 9.6, side * 0.3, 0.3, 0, "lavaCore", { shade = false })
				w:on(0.8, 6.2, 12.4, side * 0.4, 10.4, 0, "lava", { shade = false })
				if side < 0 then
					-- the horn
					w:put(-15.4, 13.6, 0, 0, function()
						w:spire(6.4, 15, 11, 0, 0, 0, "scaleA")
					end, 0, 90)
				else
					w:on(5, 4, 12.6, 17.6, 13, 0, "scaleB")
					w:on(2.2, 0.3, 2.2, 12, 17.5, 0, "hole", { shade = false })
				end
				for k = -1, 1 do
					Stone.glyph(w, side * 8 + k * 3.6, 12.6, -6.7, 1.5, "groove")
				end
			end, 0, side * -8)
		end
		-- the crack ran on through the ground, and the point of the sword is still in it
		local x, z = 0, 8
		for k = 1, 7 do
			local nx, nz = (k % 2) * 3 - 1.5, 8 - k * 5
			w:bar(x, 1.2 - k * 0.14, z, nx, 1 - k * 0.14, nz, 1.6 - k * 0.12, "lava", { shade = false }, false, 0.8)
			x, z = nx, nz
		end
		w:put(0.6, -1, -17, 24, function()
			w:on(4, 13, 0.9, 0, 0, 0, "steelEdge")
			w:on(1, 13, 1.3, 0, 0, 0, "steelB")
			w:wedge(0.9, 4, 4, 0, 13, 0, "steelEdge", { r = { 0, 90, 0 } })
		end, 0, -13)
		Stone.rubble(w, 21, 8, 5, "crust")
		w:light(0, 12, -14, "fire", 44, 1.6)
	end)
end

-- a bird with coals for wing tips
local function cinderBird(w: W)
	Wild.bird(w, 2.1, "crust", "hearth")
end

-- glass, coal and small cracks of fire on the ground nobody fights on
local function ground(w: W)
	Realm.meadow(w, Plot, "Basalt", 90, function(i)
		if i % 4 == 0 then
			for k = 1, 3 do
				w:fineIf(k > 1, function()
					w:put(0, 0, 0, k * 137, function()
						w:put(0, -0.4, -k * 0.5, 0, function()
							w:spire(w:rand(0.7, 1.2), w:rand(2.4, 5.4), 0.6, 0, 0, 0, ({ "glassA", "glassB", "glassC" })[(i // 4 + k // 3) % 3 + 1], { shade = false })
						end, -k * 12)
					end)
				end)
			end
		elseif i % 4 == 1 then
			w:put(0, 0, 0, 0, function()
				w:bar(-3.4, 0.1, 0, -0.6, 0.1, 1.2, 0.5, "lava", { shade = false }, false, 0.3)
				w:bar(-0.6, 0.1, 1.2, 1.2, 0.1, -0.6, 0.6, "lavaCore", { shade = false }, false, 0.3)
				w:bar(1.2, 0.1, -0.6, 4, 0.1, 0.3, 0.4, "lava", { shade = false }, false, 0.3)
				w:box(4, 0.7, 2.8, -1.4, 0, -1.6, "crust", { r = { 5, 12, 3 } })
				w:box(3.2, 0.8, 3, 1.6, 0, 1.6, "crust", { r = { -6, 40, 4 } })
			end)
		elseif i % 12 == 2 then
			w:put(0, 0.8, 0, 0, function()
				cinderBird(w)
			end)
		else
			w:fineIf(i % 8 > 3, function()
				Wild.pipes(w, w:rand(1.6, 2.6), 4, w:rand(2, 4.6))
			end)
		end
	end)
	for _, b in { { -28, 4.4, 45 }, { 41, 1.4, -98 }, { -53, 1.2, -20 }, { 36, 18.4, 94 } } do
		w:object(b[1], b[2], b[3], b[1] * 3, function()
			cinderBird(w)
		end)
	end
end

-- ───────────── the soldier ─────────────
-- a plate of armour with an edge of old bronze along its foot
local function plate(w: W, sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, r: { number }?)
	local t = r or { 0, 0, 0 }
	w:put(x, y, z, t[2], function()
		w:box(sx, sy, sz, 0, 0, 0, color)
		w:box(sx * 1.03 + 1, sy * 0.1, sz * 1.03 + 1, 0, -sy * 0.45, 0, "bronzeB")
	end, t[1], t[3])
end

-- the Emberheart, hanging in its cage of ribs: a dark shell, the fire in it, and the white heat in the middle
local function heart(w: W)
	for layer, f in { { 1, 4, "lavaDeep" }, { 0.74, -8, "lava" }, { 0.44, -17, "lavaCore" } } do
		local s, color = f[1] :: number, f[3] :: string
		w:put(0, 0, f[2] :: number, 0, function()
			w:spire(46 * s, 27 * s, 34 * s, 0, 4 * s, 0, color, { shade = false })
			w:put(0, 4.1 * s, 0, 0, function()
				w:spire(46 * s, 42 * s, 34 * s, 0, 0, 0, color, { shade = false })
			end, 180)
		end)
	end
	-- sparks of itself that never got away
	for k = 0, 4 do
		w:put(0, 0, -10, k * 72, function()
			w:moving("beat", 5, 2.4, function()
				w:put(0, (k % 3 - 1) * 15, -25, 0, function()
					w:spire(7, 9, 7, 0, 0, 0, "lava", { shade = false })
					w:put(0, 0.1, 0, 0, function()
						w:spire(7, 12, 7, 0, 0, 0, "lava", { shade = false })
					end, 180)
				end)
			end, 0, 0.02 * k)
		end)
	end
	-- iron bands, pushed apart by every beat
	for k = -1, 1, 2 do
		w:put(0, -2, -22, 0, function()
			w:moving("beat", 4, 2.4, function()
				w:box(66, 5, 3.4, 0, 0, 0, if k == 1 then "scaleB" else "scaleC", { r = { 0, 0, k * 38 } })
				for side = -1, 1, 2 do
					w:box(7, 7, 5, side * 23, k * side * 18, 0, "bronze", { r = { 0, 0, 45 + k * 38 } })
				end
			end, 0, 0)
		end)
	end
	-- the pipes that feed the body
	for _, p in { { -9, 16, 2, -30, 44, 6 }, { 10, 16, 0, 26, 46, 4 }, { -14, -12, 2, -34, -30, 8 }, { 14, -10, 2, 34, -26, 8 }, { 0, 20, 6, 2, 46, 10 } } do
		w:bar(p[1], p[2], p[3], p[4], p[5], p[6], 6.4, "scaleC", nil, true)
		w:bar(p[1] * 0.7, p[2] * 0.7, p[3] - 1, (p[1] + p[4]) / 2, (p[2] + p[5]) / 2, (p[3] + p[6]) / 2 - 1, 7, "lava", { shade = false }, true)
	end
	w:light(0, 0, -34, "fire", 60, 3)
end

local function head(w: W)
	w:box(36, 40, 38, 0, 15, 3, "scaleB")
	w:box(30, 42, 40, 0, 16, 2, "scaleA", { r = { 0, 45, 0 } })
	w:box(8, 44, 9, 0, 14, -25, "bronzeB", { r = { -5, 0, 0 } })
	w:box(5, 16, 40, 0, 40, 0, "bronzeB")
	for side = -1, 1, 2 do
		-- deep eyes under a heavy brow. It opens them when somebody stands in the last ring
		w:box(15, 9, 5, side * 10.6, 17, -21, "hole", { r = { 0, side * -16, side * 16 }, shade = false })
		w:moving("wake", 0, 1, function()
			w:box(11.6, 3, 4, side * 10.4, 16.4, -23, "eyes", { r = { 0, side * -16, side * 16 }, shade = false })
		end, 385)
		w:box(22, 7, 11, side * 11, 25, -21, "scaleC", { r = { 0, side * -14, side * 19 } })
		-- cheek plates that meet in a point
		w:box(17, 36, 6, side * 11, -3, -21, "scaleA", { r = { 6, side * -24, side * -15 } })
		w:box(4, 38, 7, side * 4.6, -4, -25, "bronzeB", { r = { 6, side * -24, side * -13 } })
		w:box(8, 40, 30, side * 20, 6, -2, "scaleC", { r = { 0, side * -8, side * 5 } })
		-- horns, one of them broken
		local horn = { { 20, 26, 0 }, { 40, 34, 4 }, { 54, 52, 0 }, { 54, 74, -10 }, { 44, 92, -20 } }
		for i = 1, if side == 1 then 4 else 3 do
			local p, q = horn[i], horn[i + 1]
			w:bar(side * p[1], p[2], p[3], side * q[1], q[2], q[3], 15 - i * 2.6, if i % 2 == 0 then "boneB" else "bone")
		end
	end
	-- a beard of iron plates
	for k = -3, 3 do
		w:box(7, 34 - abs(k) * 5, 4, k * 5.6, -28 + abs(k) * 4, -20 + abs(k) * 2.4, if k % 2 == 0 then "scaleC" else "scaleA", { r = { 14, k * -7, k * 4 } })
	end
	-- a crown with teeth missing
	w:around(12, 21, function(k)
		if k ~= 4 and k ~= 9 then
			w:put(0, 33, 0, 0, function()
				w:spire(7, 14 + (k * 5) % 12, 4.4, 0, 0, 0, if k % 2 == 0 then "bronze" else "bronzeB")
			end, -10)
		end
	end)
end

local function arm(w: W, side: number)
	local function at(a: { number }, b: { number }, thick: number, color: string)
		w:bar(side * a[1], a[2], a[3], side * b[1], b[2], b[3], thick, color, nil, false, thick * 1.05)
	end
	-- the shoulder in three layers, with spikes
	w:put(side * 80, 178, 0, 0, function()
		plate(w, 66, 24, 78, 0, 4, 0, "scaleA", { 0, 0, -side * 15 })
		plate(w, 58, 20, 68, side * 9, -15, 0, "scaleB", { 0, 0, -side * 30 })
		plate(w, 46, 18, 60, side * 15, -32, 0, "scaleC", { 0, 0, -side * 44 })
		for k = -1, 1 do
			w:put(side * (6 + k * 4), 13, k * 22, 0, function()
				w:spire(13, 32 - abs(k) * 7, 13, 0, 0, 0, "bronze")
			end, k * 12, -side * 24)
		end
	end)
	at({ 88, 164, 0 }, { 132, 128, -10 }, 29, "scaleB")
	at({ 97, 157, -2 }, { 114, 143, -6 }, 34, "scaleA")
	-- the elbow, and the forearm that the chain pulls up
	w:put(side * 135, 126, -11, 0, function()
		w:box(34, 32, 34, 0, 0, 0, "scaleC", { r = { 0, 0, 40 } })
		w:put(side * 5, -10, 0, 0, function()
			w:spire(18, 32, 18, 0, 0, 0, "bronze")
		end, 0, side * -160)
	end)
	at({ 135, 128, -11 }, { 192, 158, -22 }, 25, "scaleB")
	at({ 148, 135, -14 }, { 166, 144.5, -17 }, 33, "scaleA")
	at({ 170, 146, -18 }, { 176, 149.5, -19 }, 31, "bronzeB")
	w:put(side * 192, 159, -22, 0, function()
		-- the shackle, and the hand that hangs out of it
		w:box(15, 40, 40, 0, 0, 0, "rustIron", { r = { 0, 0, side * 28 } })
		w:box(5, 43, 43, 0, 0, 0, "scaleC", { r = { 0, 0, side * 28 } })
		w:bar(side * 5, 2, 0, side * 27, -9, -1, 27, "scaleA", nil, false, 14)
		for k = -1, 2 do
			local z = (k - 0.5) * 8
			w:bar(side * 25, -8, z, side * 38, -25, z - 1, 6.8, "scaleB")
			w:bar(side * 38, -25, z - 1, side * (37 - abs(k)), -43 + abs(k - 0.5) * 3, z - 3, 6, "scaleC")
		end
		w:bar(side * 12, -2, -14, side * 20, -20, -23, 7.4, "scaleB")
	end)
	-- the chains come down to the cliffs beside the last ring
	local x, z = -side * 150, -926
	local y = under(x, z) - LAVA
	Stone.chain(w, { side * 190, 178, -34 }, { -x, y + 40, -(z + 1120) }, 5, 26, "chainIron")
	w:put(-x, y - 8, -(z + 1120), 0, function()
		w:post(12, 56, 0, 0, 0, "rustIron")
		w:post(16, 5, 0, 38, 0, "scaleC")
		w:post(16, 5, 0, 52, 0, "scaleC")
	end, 12)
	Stone.chain(w, { side * 196, 146, -20 }, { side * 262, 84, 20 }, 10, 26, "chainIron")
	-- iron that melted, ran down and froze
	for _, d in { { 108, 136, 22 }, { 121, 124, 40 }, { 146, 124, 30 }, { 158, 132, 13 }, { 172, 138, 24 } } do
		w:put(side * d[1], d[2], w:rand(-16, -4), 0, function()
			w:spire(6.4, d[3], 6.4, 0, 0, 0, "scaleB")
		end, 180)
	end
end

-- what is left of its cloak: strips as wide as a road
local function cloak(w: W)
	for k = -3, 3 do
		local pieces = if abs(k) == 2 then 4 else 5
		w:put(k * 27, 190 - abs(k) * 3, 40 - abs(k) * 2, k * -5, function()
			for i = 1, pieces do
				w:moving("cloth", i, 8, function()
					w:box(27.6 - (if i == pieces then 9 else 0), 34.6, 1.6, (if i == pieces then (k % 2) * 6 - 3 else 0), -(i - 0.5) * 34, 0, if k % 2 == 0 then "cloakA" else "cloakB", { tint = -0.05 * i, shade = false })
				end, 34, 0.12 * k)
			end
		end)
	end
end

local function soldier(w: W)
	w:object(0, LAVA, -1120, 180, function()
		w:colourLast()
		w:far(function()
			-- the hips stand in the lava, under a skirt of plates
			plate(w, 96, 44, 68, 0, 12, 0, "scaleB")
			for k = -2, 2 do
				plate(w, 21, 46, 6, k * 21, 16, -38 + abs(k) * 3, if k % 2 == 0 then "scaleA" else "scaleC", { 9, -k * 7, 0 })
			end
			for side = -1, 1, 2 do
				plate(w, 7, 44, 30, side * 51, 16, -14, "scaleA", { 0, 0, side * 10 })
			end
			-- three rings around the belly, with light between them
			for k = 0, 2 do
				w:box(60 + k * 8, 4, 46 + k * 4, 0, 40 + k * 18, 0, "lava", { shade = false })
				plate(w, 66 + k * 9, 14, 52 + k * 5, 0, 49 + k * 18, 0, if k % 2 == 0 then "scaleA" else "scaleB", { 0, 0, w:rand(-2, 2) })
			end
			-- the chest is open
			w:box(118, 82, 22, 0, 140, 26, "scaleB")
			w:box(66, 74, 5, 0, 140, 13, "hole", { shade = false })
			plate(w, 84, 16, 60, 0, 103, 0, "scaleC")
			plate(w, 116, 22, 64, 0, 184, 2, "scaleA")
			w:box(30, 9, 68, 0, 184, 0, "bronze")
			for side = -1, 1, 2 do
				plate(w, 34, 76, 62, side * 48, 140, 2, "scaleA", { 0, side * 7, side * -5 })
				w:box(5, 60, 5, side * 33, 140, -30, "bronzeB", { r = { 0, 0, side * -5 } })
				Stone.glyph(w, side * 49, 158, -31, 13, "groove")
				Stone.glyph(w, side * 48, 132, -31, 13, "groove")
				-- ribs, bent outward from the inside
				for r = 0, 4 do
					local y = 113 + r * 13
					w:bar(side * 32, y, 4, side * 34, y + 3, -34, 5, "bronze", nil, false, 6)
					w:bar(side * 34, y + 3, -34, side * (15 + (r * 7) % 9), y + 7, -50 - (r * 5) % 8, 4.6, "bronzeB", nil, false, 5.4)
				end
				-- cracks where the heat comes through
				local x, y = side * 38, 118
				for k = 1, 5 do
					local nx, ny = side * (38 + (k * 11) % 23), 118 + k * 13
					w:bar(x, y, -31.4, nx, ny, -31.4, 1, "lava", { shade = false }, false, 2.2)
					x, y = nx, ny
				end
				-- the smiths' scaffolds still hang on it, with a lamp here and there
				for k = 0, 2 do
					local sx, sy = side * (62 - k * 4), 92 + k * 30
					w:box(24, 1.2, 9, sx, sy, -38, "plank", { r = { 0, 0, w:rand(-3, 3) } })
					w:bar(sx - 10, sy, -41, sx - 10, sy + 9, -41, 0.9, "timber")
					w:bar(sx + 10, sy, -41, sx + 10, sy + 9, -41, 0.9, "timber")
					w:bar(sx - side * 8, sy, -38, sx - side * 4, sy + 30, -36, 0.8, "timber")
					w:box(2.2, 2.6, 2.2, sx + 10, sy + 9, -41, "lamp", { shade = false })
				end
				arm(w, side)
			end
			w:put(0, 140, -12, 0, function()
				heart(w)
			end)
			cloak(w)
			-- what the heart loses runs down into the lake
			w:put(0, -2, -36, 0, function()
				fall(w, 12, 104)
			end)
			w:bar(0, 188, 4, 0, 216, -12, 34, "scaleC")
			w:bar(0, 196, 0, 0, 204, -4, 38, "lava", { shade = false })
			w:put(0, 216, -22, 0, function()
				head(w)
			end, -13)
			w:motes(120, 40, 60, 0, 20, -50, 8)
			w:smoke(-60, 200, 20, 26)
			w:smoke(74, 196, 26, 22)
		end)
	end)
end

-- ───────────── the mountain ─────────────
-- arches that carry lava from one forge to the next. The last one broke, and the lava falls into the moat
local function aqueduct(w: W, n: number)
	for k = 1, n do
		w:put((k - 1) * 24, 0, 0, 0, function()
			w:on(7, 34, 8, 0, -4, 0, if k % 2 == 0 then "stone" else "stoneB")
			w:on(8.4, 3, 9.4, 0, -4, 0, "base")
			w:on(8.4, 1.6, 9.4, 0, 28, 0, "trimStone")
			w:put(12, 28, 0, 0, function()
				Stone.arch(w, 17, 8.4, 3, 7, 7, "stone")
			end)
			w:on(24, 5, 8, 12, 38, 0, "stone")
			w:on(24, 1.4, 9.4, 12, 43, 0, "trimStone")
			w:on(24, 1, 4, 12, 44, 0, "lava", { shade = false })
			w:fine(function()
				w:put(20, 45, 0, 0, function()
					w:moving("pour", 18, 3, function()
						w:box(2.4, 3, 0.5, 0, 0, 0, "crust", { shade = false })
					end)
				end, 90, 90)
			end)
		end)
	end
	w:put(-1.6, 0, 0, 90, function()
		fall(w, 4, 44)
	end)
	w:light(-6, 10, 0, "fire", 44, 1.4)
end

local function mountain(w: W)
	for _, s in { { -78, 96, 11, 30, 0, 66 }, { 82, 100, 11, 32, 0, 66 }, { 95, -62, 14, 40, 0, -60 }, { -95, -294, 15, 44, 0, -290 }, { 112, -405, 14, 42, 0, -405 }, { -95, -522, 13, 40, 0, -520 }, { 95, -752, 13, 38, 0, -750 }, { -116, -865, 15, 46, 0, -865 } } do
		w:object(s[1], LAVA - 1, s[2], Kit.facing(s[1], s[2], s[5], s[6]), function()
			spout(w, s[3], s[4])
		end)
	end
	w:object(-82, LAVA, -176, 90, function()
		aqueduct(w, 5)
	end)
	-- forge towers on the cliffs, with fires that never go out
	for i, t in { { -118, 4, 16, 62 }, { 118, -138, 15, 58 }, { 122, -560, 17, 70 }, { -120, -400, 15, 56 }, { 120, 74, 14, 52 }, { -118, 78, 14, 50 }, { -122, -690, 16, 66 }, { 128, -880, 15, 60 } } do
		local foot = min(under(t[1] - 9, t[2]), under(t[1] + 9, t[2]), under(t[1], t[2] - 9), under(t[1], t[2] + 9))
		w:object(t[1], foot - 3, t[2], Kit.facing(t[1], t[2], 0, t[2] + 20), function()
			local function build()
				Stone.tower(w, t[3], t[4], { top = if i % 3 == 0 then "ruin" else "flat", glass = "lit" })
				if i <= 2 then
					w:smoke(0, t[4] + 6, 0, 10)
				end
			end
			if i > 4 then
				w:fine(build)
			else
				build()
			end
		end)
	end
	-- glass as tall as trees on the slopes
	for i, g in { { -100, -64, 38 }, { 102, -214, 36 }, { -106, -444, 40 }, { 104, -505, 44 }, { -92, 40, 30 }, { 96, 42, 32 }, { -104, -800, 42 }, { 102, -690, 36 } } do
		w:object(g[1], under(g[1], g[2]) - 3, g[2], w:rand(360), function()
			splash(w, g[3] * 0.2, 6, g[3], ({ "glassA", "glassB", "glassC" })[i % 3 + 1], ({ "glassC", "glassA", "glassB" })[i % 3 + 1], true)
		end)
	end
	Realm.scatter(w, Plot, { -230, 230, -1040, 230 }, 230, function(x, z, h, out, steep)
		if out < 6 or steep > 1.4 or h < -7 or (abs(x) < 58 and z > 4 and z < 112) then
			return nil
		end
		local i = math.floor(x - z)
		return function()
			if out > 110 then
				w:far(function()
					Wild.crag(w, w:rand(22, 40), w:rand(30, 64), 4)
				end)
			elseif i % 4 == 0 then
				Wild.pipes(w, w:rand(7, 11), 9, w:rand(16, 34))
			elseif i % 4 == 1 then
				Wild.boulders(w, 6, 3, 5)
			elseif i % 4 == 2 then
				Wild.crag(w, w:rand(9, 16), w:rand(14, 30), 4)
			else
				Wild.dead(w, w:rand(14, 24), i)
			end
		end
	end)
end

-- the mouth of the great fire mountain, behind the soldier
local function volcano(w: W)
	w:object(-470, -60, -1590, 0, function()
		for k = 0, 7 do
			w:put(sin(k * 0.8) * 60, 0, cos(k * 0.8) * 40, k * 45, function()
				w:wedge(230, 400, 330, 0, 0, -190, if k % 2 == 0 then "farRock" else "farRockB", { shade = false })
			end)
		end
		w:on(170, 60, 170, 0, 370, 0, "lava", { r = { 0, 22, 0 }, shade = false })
		for k, x in { -90, -20, 70, 130 } do
			local y, sx = 392, x * 0.5
			for i = 1, 4 do
				local ny, nx = y - 66, sx + w:rand(-24, 34)
				w:bar(sx, y, 60 + (400 - y) * 0.86, nx, ny, 60 + (400 - ny) * 0.86, 16 - i * 2 - k, "lava", { shade = false }, false, 6)
				sx, y = nx, ny
			end
		end
	end)
end

return function(w: W)
	Realm.palette(w, "kilnDeep", "saltstair", {
		stone = "605C60 wall basalt", stoneB = "4E4B51 wall darkblocks", base = "3E3B40 wall cobble", trimStone = "7D7570 wall granite", stoneRed = "5E4038 wall brick", rubble = "4A474C rock basalt",
		cragA = "454248 rock basalt", cragB = "37353B rock slate", cragC = "544E50 rock basalt", pipeA = "444248 rock basalt", pipeB = "545058 rock slate",
		ringDark = "2E2C31 path basalt", ringStone = "8E8682 path granite", ringStoneB = "77706F path slate", ringHeart = "645E60 path basalt", inlay = "B98A4A trim metal", groove = "FF7A2C trim neon",
		paving = "7A7270 path slate", pavingB = "68605F path granite", moss = "5A4038 leaf basalt", ivy = "3A3436 leaf basalt",
		deadWood = "2E2A2B wood wood", bark = "2E2A2B wood wood", barkOld = "3A3434 wood wood", timber = "56412F wood wood", plank = "5E4A3A wood planks",
		bronze = "7A5230 rock metal", bronzeB = "664530 rock rust", bronzeEdge = "9A6A3A light metal",
		glassA = "B8661F light glass", glassB = "1E7472 light glass", glassC = "5E3F8C light glass", chainIron = "8A6A4C rock rust", cloakA = "5E1B1C cloth fabric", cloakB = "4A1518 cloth fabric", glassGlow = "54D8CC light neon", eyes = "FFE9B0 light neon",
		clothA = "6A2A1E cloth fabric", clothB = "3A3038 cloth fabric", hearth = "FF8A3A light neon",
		farPlain = "3A2E34 sky2 basalt", farRock = "4C3E4A sky2 slate", farRockB = "5E4A54 sky2 slate",
	})
	Realm.marks(w, true)
	Realm.gate(w, function(side)
		w:put(0, 0, 0, side * 14, function()
			Relic.drake(w, 58, "sealLight")
		end)
	end)
	lava(w)
	yard(w)
	courts(w)
	ground(w)
	breath(w)
	anvil(w)
	Realm.wayOn(w)
	mountain(w)
	soldier(w)
	Realm.plaque(w, 17, 34, 3, 66, "The Iron Soldier", { "It is as big as a hill.", "The heart in its chest still beats." })
	Realm.plaque(w, -17, 34, -3, 66, "The Fire Drakes", { "They drink from the mountain", "and pour it out at this gate." })
	Realm.plaque(w, 21, 84, 6, 64, "The Hammer", { "The lava drives it. It has not", "stopped for four hundred years." })
	Realm.plaque(w, 55, -660, 20, -642, "The Last Breath", { "A master blew it and fell.", "The fire inside is still breathing." })
	Realm.plaque(w, -55, -775, -20, -757, "The Split Anvil", { "One blow. The sword was lost,", "and the cut has never cooled." })
	Realm.plaque(w, 55, -315, 20, -297, "The Iron Hand", { "There were two soldiers.", "The lava took this one." })
	Realm.sky(w, { high = 320, snow = 1.2, plain = -60, palace = false, giant = false, extra = function()
		volcano(w)
	end })
end
