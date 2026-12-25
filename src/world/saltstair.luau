--!strict
-- Saltstair Harbor: a town that drowned in one night. The warden of the sea called a leviathan out of the deep, and the sea
-- came with it. One harpoon stopped the beast. The water never went back, so the people live on the roofs, and the duel
-- rings stand on its spine.
local Kit = require(script.Parent.Kit)
local Plot = require(script.Parent.Lands.saltstair)
local Realm = require(script.Parent.Realm)
local Relic = require(script.Parent.Relic)
local Stone = require(script.Parent.Stone)
local Wild = require(script.Parent.Wild)
type W = Kit.Kit

local sin, cos, rad, abs, min, max = math.sin, math.cos, math.rad, math.abs, math.min, math.max

local SEA = Plot.water :: number -- how high the water stands

-- ───────────── water ─────────────
-- falling water, wide and high studs, facing -z: a few strands, foam that runs down on them, and white water at the foot
local function fall(w: W, wide: number, high: number)
	for k, f in { { -0.36, 0.3, 0 }, { -0.1, 0.26, 0.4 }, { 0.14, 0.3, 0.15 }, { 0.38, 0.26, 0.5 } } do
		w:on(wide * f[2], high, 0.7, wide * f[1], 0, -f[3], if k % 2 == 0 then "fallB" else "fallA", { shade = false })
	end
	for k = 0, 2 do
		w:put((k - 1) * wide * 0.3, high, -0.9, 0, function()
			w:moving("pour", high - 1, high / 17, function()
				w:box(wide * w:rand(0.07, 0.15), high * w:rand(0.14, 0.3), 0.3, 0, 0, 0, "foam", { shade = false })
				w:fine(function()
					w:box(wide * 0.05, high * 0.2, 0.3, wide * w:rand(0.1, 0.16), high * w:rand(-0.4, 0.4), 0, "foam", { shade = false })
				end)
			end, 0, k / 3)
		end)
	end
	w:box(wide * 1.06, 0.6, 2.6, 0, 0.2, -1.3, "foam", { shade = false })
end

-- a stair of salt, as wide as a street, with the sea running down over it: n steps, 12 up and 13 back. It faces -z
local function stair(w: W, wide: number, n: number, near: boolean)
	for k = 1, n do
		w:put(0, (k - 1) * 12, (k - 1) * 13, 0, function()
			local long = wide * (1.07 - k * 0.07)
			for c = -1, 1 do
				w:on(long * 0.37, 16.4, 21, c * long * 0.32, -4, 9 + (if c == 0 then 0 else w:rand(-2.6, 1.4)), if (k + c) % 2 == 0 then "salt" else "saltB", { r = { 0, c * -4, 0 }, tint = w:rand(-0.08, 0.02) })
				w:fine(function()
					w:on(long * 0.39, 1.5, 6, c * long * 0.32, 11.2, if c == 0 then 0.4 else w:rand(-2, 0.6), "salt", { r = { 0, c * -4, 0 } })
				end)
			end
			w:on(long * 0.62, 0.5, 9, 0, 12.3, 7, "sea", { shade = false })
			w:put(((k * 7) % 5 - 2) * long * 0.09, 0, -2.6, 0, function()
				fall(w, long * w:rand(0.24, 0.36), 12.6)
			end)
			-- salt that dripped for four hundred years
			w:fine(function()
				for c = -2, 2 do
					w:put(c * long * 0.22 + w:rand(-2, 2), 11.6, -2, 0, function()
						w:wedge(2.4, w:rand(4, 9), 2.6, 0, 0, 0, "saltB")
					end, 180)
				end
			end)
		end)
	end
	if near then
		w:mist(wide, 8, 0, 2, -9, 0.7)
	end
end

-- a gull, s studs long, that circles wide studs around this place
local function gull(w: W, s: number, wide: number, period: number)
	local phase = w:rand()
	w:moving("fly", wide, period, function()
		w:box(0.5 * s, 0.4 * s, 1.8 * s, 0, 0, 0, "gull", { shade = false })
		w:box(0.2 * s, 0.2 * s, 0.5 * s, 0, 0.04 * s, 1.1 * s, "bronzeEdge", { shade = false })
	end, 0, phase)
	for side = 1, 2 do
		w:moving("fly", wide, period, function()
			local x = if side == 1 then -1 else 1
			w:box(1.3 * s, 0.1 * s, 0.62 * s, x * 0.8 * s, 0.1 * s, 0, "gull", { shade = false })
			w:box(1.3 * s, 0.09 * s, 0.4 * s, x * 1.9 * s, 0.1 * s, -0.24 * s, "gullTip", { r = { 0, x * -22, 0 }, shade = false })
		end, side, phase)
	end
end

-- weed that hangs from an edge and moves: n strips up to long studs over wide studs
local function weed(w: W, wide: number, n: number, long: number)
	for k = 1, n do
		w:put(((k - 0.5) / n - 0.5) * wide, 0, 0, 0, function()
			w:moving("sway", 3, w:rand(4, 7), function()
				local l = long * w:rand(0.5, 1)
				w:fineIf(k % 2 == 0, function()
					w:box(w:rand(0.7, 1.5), l, 0.24, 0, -l / 2, 0, if k % 2 == 0 then "ivy" else "moss", { shade = false })
				end)
			end)
		end)
	end
end

-- a ship's lantern on a chain, long studs down
local function lantern(w: W, long: number)
	w:moving("sway", 5, 3.4 + w:rand(0, 1.4), function()
		w:box(0.16, long, 0.16, 0, -long / 2, 0, "iron", { shade = false })
		w:put(0, -long - 1.2, 0, 0, function()
			w:box(1.5, 2, 1.5, 0, 0, 0, "lamp", { shade = false })
			w:box(2.1, 0.4, 2.1, 0, -1.2, 0, "iron")
			w:spire(2.4, 1.2, 2.4, 0, 1, 0, "iron")
			for k = 0, 3 do
				w:put(0, 0, 0, k * 90, function()
					w:box(0.24, 2.2, 0.24, 0.8, 0, 0.8, "iron", { shade = false })
				end)
			end
		end)
	end)
end

-- ───────────── the quay in front of the gate ─────────────
-- the Tide Wheel: two rings of old bronze around a drop of light. The town still reads the hour of the flood from it
local function tideWheel(w: W)
	w:post(20, 1.2, 0, -0.6, 0, "base", { solid = true })
	w:post(17, 0.9, 0, 0.4, 0, "trimStone")
	w:post(14.6, 0.5, 0, 0.95, 0, "sea", { shade = false })
	for side = -1, 1, 2 do
		w:on(3.4, 9, 4, side * 9.4, 0, 0, "stone")
		w:on(4.2, 1.2, 4.8, side * 9.4, 8.6, 0, "trimStone")
		w:on(2.4, 5, 3, side * 9.4, 9.8, 0, "stoneB")
		Stone.glyph(w, side * 9.4, 5, -2.1, 1.7, "groove")
	end
	w:put(0, 12, 0, 0, function()
		w:put(0, 0, 0, 0, function()
			w:moving("spin", 0, 26, function()
				w:put(0, 0, 0, 0, function()
					for k = 0, 15 do
						w:put(0, 0, 0, 0, function()
							w:box(3.5, 1.5, 1.4, 0, 8.6, 0, if k % 4 == 0 then "bronze" else "bronzeB")
							if k % 2 == 0 then
								w:box(1.1, 1.8, 1.8, 0, 9.4, 0, if k % 4 == 0 then "groove" else "bronzeEdge", { r = { 0, 0, 45 }, shade = false })
							end
						end, 0, k * 22.5)
					end
				end, 90)
			end, 0, 0)
		end, -90)
		w:moving("spin", 0, 11, function()
			for k = 0, 11 do
				w:put(0, 0, 0, 0, function()
					w:box(3.4, 1, 1, 0, 6.1, 0, if k % 3 == 0 then "bronzeEdge" else "bronze")
				end, 0, k * 30)
			end
			w:box(0.7, 12.4, 0.7, 0, 0, 0, "bronzeEdge")
		end, 0, 0)
		-- the drop
		w:moving("bob", 0.5, 4, function()
			w:ball(4.4, 4.4, 4.4, 0, -0.4, 0, "fallB", { a = 0.55, shade = false })
			w:spire(3, 3.8, 3, 0, 1, 0, "fallB", { a = 0.55, shade = false })
			w:ball(2, 2, 2, 0, -0.6, 0, "groove", { shade = false })
			w:spire(1.2, 2.2, 1.2, 0, 0, 0, "groove", { shade = false })
		end)
	end)
	-- water that runs from the wheel into the bowl
	for side = -1, 1, 2 do
		w:put(side * 6, 1.3, -1, 0, function()
			w:on(1.1, 8.4, 0.6, 0, 0, 0, "fallA", { a = 0.8, shade = false })
			for k = 0, 1 do
				w:put(0, 8, -0.3, 0, function()
					w:moving("pour", 7.4, 0.9, function()
						w:box(0.4, 1.9, 0.2, k * 0.4 - 0.2, 0, 0, "foam", { a = 0.7, shade = false })
					end, 0, k / 2)
				end)
			end
		end)
	end
	w:light(0, 12, -5, "groove", 26, 1)
	w:motes(12, 6, 8, 0, 6, 0, 2)
end

-- the Pearl of Low Tide. The shell opens when somebody comes close
local function pearl(w: W)
	w:on(24, 1.6, 19, 0, -0.8, 0, "base", { solid = true })
	w:on(20, 1.2, 15, 0, 0.8, 0, "stoneB")
	-- one half of the shell: ribs that fan out from the hinge and curl over at the rim. up = 1 the lid, -1 the bowl
	local function half(up: number)
		for k = -4, 4 do
			local s = 1 - abs(k) * 0.05
			w:put(0, 0, 0, k * 18, function()
				local bend = { { 0, 0 }, { 3.4, 3.3 }, { 7.4, 4.5 }, { 10.6, 3.6 }, { 12.2, 1.4 } }
				for i = 1, 4 do
					local p, q = bend[i], bend[i + 1]
					local wide = 1.2 + i * 0.95
					local lift = if k % 2 == 0 then 0.35 else 0
					w:bar(0, up * (p[2] + lift) * s, -p[1] * s, 0, up * (q[2] + lift) * s, -q[1] * s, wide, if (i + k) % 2 == 0 then "shell" else "shellB", nil, false, 0.9)
					w:fineIf(k % 2 ~= 0, function()
						w:bar(0, up * (p[2] - 0.6) * s, -p[1] * s, 0, up * (q[2] - 0.6) * s, -q[1] * s, wide * 0.94, "shellIn", { shade = false }, false, 0.4)
					end)
				end
			end)
		end
		w:box(7, 1.8, 2.4, 0, up * 0.5, 0.8, "shellB")
	end
	w:put(0, 6, 5.4, 0, function()
		half(-1)
		-- the hinge lies flat, so the door that opens here is a lid
		w:put(0, 0, 0, 0, function()
			w:moving("door", -40, 1, function()
				w:put(0, 0, 0, 0, function()
					w:put(0, 0.4, 0, 0, function()
						half(1)
					end, 24)
				end, 0, 90)
			end, 26, 0)
		end, 0, -90)
		w:moving("bob", 0.2, 5, function()
			w:ball(5, 5, 5, 0, -0.6, -6.6, "pearl", { shade = false })
			w:ball(5.8, 5.8, 5.8, 0, -0.6, -6.6, "groove", { a = 0.1, shade = false })
		end)
	end)
	w:put(0, 0, -7, 0, function()
		for k = -2, 2 do
			Stone.glyph(w, k * 2.8, 1.4, -0.6, 1.1, "groove")
		end
	end)
	for k, s in { { -9.4, -4, 3 }, { 9.6, 1, 4 }, { -8.6, 5, 5 }, { 8, 6.4, 3.4 } } do
		w:put(s[1], 0, s[2], k * 80, function()
			for i = 0, 3 do
				w:bar(0, 0.4, 0, sin(i * 1.7) * s[3] * 0.5, s[3] * (0.8 + (i % 2) * 0.4), cos(i * 1.7) * s[3] * 0.5, 0.7, if i % 2 == 0 then "coral" else "coralB")
			end
		end)
	end
	w:light(0, 7, -5, "pearl", 26, 1)
	w:motes(10, 6, 8, 0, 6, -2, 2)
end

-- where nets are dried and mended: poles, a net like a curtain, crates, a row of catch
local function nets(w: W)
	for side = -1, 1, 2 do
		w:on(1.1, 14, 1.1, side * 8, -0.4, 0, "timber")
		w:bar(side * 8, 10, 0, side * 8, 0, 4, 0.8, "timber")
	end
	w:box(19, 0.8, 0.8, 0, 13, 0, "timber")
	for k = -3, 3 do
		w:put(k * 2.3, 12.6, 0, 0, function()
			for i = 1, 3 do
				w:moving("cloth", i, 5, function()
					for c = -1, 1 do
						w:fineIf(c ~= 0, function()
							w:box(0.14, 3.2, 0.14, c * 0.76, -(i - 0.5) * 3.2, 0, "rope", { r = { 0, 0, c * 5 }, shade = false })
							w:box(2.3, 0.12, 0.12, 0, -(i - 0.5) * 3.2 + c * 1.05, 0, "rope", { r = { 0, 0, k * 2 }, shade = false })
						end)
					end
				end, 3.2, 0.1 * k)
			end
		end)
	end
	for k, b in { { -5, 3, 2.6 }, { -2, 3.6, 2 }, { 5.6, 3, 2.8 }, { -4.4, 3.2, 1.8 } } do
		w:on(b[3] * 1.3, b[3], b[3], b[1], if k == 4 then 2.4 else -0.2, b[2], if k % 2 == 0 then "plank" else "timber", { r = { 0, k * 23, 0 } })
	end
	w:put(8, 12.8, -0.6, 0, function()
		lantern(w, 1.6)
	end)
	w:light(8, 9.4, -2, "lamp", 22, 0.9)
end

-- a warship of the harbour guard that still floats, tied to the quay. Bow toward -z
local function moored(w: W)
	Relic.ship(w, 66)
	for k, z in { -10, 2, 14, 24 } do
		w:put(-9.4 + (if k == 1 then 1 else 0), 8.6, z, 0, function()
			w:post(4, 0.7, 0, 0, 0, "bronze", { r = { 0, 0, 78 } })
			w:post(1.8, 0.9, 0, 0, 0, "groove", { r = { 0, 0, 78 }, shade = false })
		end)
	end
	w:put(0, 16.4, 30, 0, function()
		lantern(w, 0.4)
		w:light(0, -2, 0, "lamp", 26, 0.9)
	end)
	for _, z in { -11, 25 } do
		w:rope(-9, 9, z, -17, 4, z - 4, 1.4, 0.5, "rope", 4)
	end
	w:box(10, 0.5, 3, -13, 6.6, 6, "plank", { r = { 0, 0, 12 } })
end

local function yard(w: W)
	w:object(0, 0, 60, 0, function()
		w:colourFirst()
		for k = 0, 12 do
			w:box(w:rand(8, 10), 0.7, w:rand(4.6, 6.1), w:rand(-1, 1), -0.3, 38 - k * 6.2, if k % 3 == 0 then "pavingB" else "paving", { r = { 0, w:rand(-7, 7), 0 }, tint = w:rand(-0.1, 0.04), shade = false })
		end
		w:cyl(25, 0.7, 0, -0.32, 4, "ringDark", { shade = false })
		w:cyl(20, 0.7, 0, -0.27, 4, "ringStone", { shade = false })
		w:put(0, 0.12, 4, 0, function()
			w:ring(24, 11.2, 0.6, 0.12, 0, "groove", { shade = false })
			w:put(0, 0, 0, 0, function()
				Stone.emblem(w, 15, "inlay")
			end, -90)
		end)
		-- two gutters bring the sea to the gate
		for side = -1, 1, 2 do
			for k = 0, 5 do
				if k ~= 2 then
					local z = 34 - k * 13.6
					w:box(1.7, 0.5, 12.6, side * 8.4, -0.24, z, "sea", { shade = false })
					w:box(0.9, 0.7, 13, side * 7.2, -0.2, z, "trimStone", { r = { 0, w:rand(-1, 1), 0 }, tint = -0.1, shade = false })
					w:box(0.9, 0.7, 13, side * 9.6, -0.2, z, "stoneB", { r = { 0, w:rand(-1, 1), 0 }, shade = false })
					w:fine(function()
						w:put(side * 8.4, 0.06, z + 6, 0, function()
							w:moving("pour", 11, 3, function()
								w:box(0.3, 2.6, 0.06, w:rand(-0.5, 0.5), 0, 0, "foam", { a = 0.45, shade = false })
							end, 0, k * 0.21)
						end, 90)
					end)
				end
			end
		end
	end)
	w:object(35, 0, 95, Kit.facing(35, 95, 2, 62), function()
		pearl(w)
	end)
	Realm.home(w, -35, 82)
	w:object(47, 0, 60, Kit.facing(47, 60, 0, 58), function()
		tideWheel(w)
	end)
	w:object(-45, 0, 57, Kit.facing(-45, 57, 0, 60), function()
		nets(w)
	end)
	-- a rib for the next ship, on trestles
	w:object(-28, 0, 45, 30, function()
		for side = -1, 1, 2 do
			w:bar(side * 2.4, 0, -1, side * 2.4, 2.6, 0, 0.5, "timber")
			w:bar(side * 2.4, 0, 1, side * 2.4, 2.6, 0, 0.5, "timber")
		end
		for k = -3, 2 do
			w:bar(k * 1.5, 2.9 + k * k * 0.16, 0, (k + 1) * 1.5, 2.9 + (k + 1) * (k + 1) * 0.16, 0, 0.9, "plank")
		end
	end)
	w:object(72, SEA, 62, 4, function()
		moored(w)
	end)
	for _, r in { { -20, 40, 12 }, { 22, 86, 13 }, { 24, 38, 12 } } do
		w:object(r[1], 0.1, r[2], w:rand(360), function()
			Stone.ripples(w, r[3])
		end)
	end
end

-- ───────────── the courts ─────────────
-- the mark of the harbour: an anchor
local function mark(w: W)
	w:box(1.7, 23, 0.14, 0, -0.6, 0, "inlay", { shade = false })
	w:box(11, 1.6, 0.15, 0, 7.4, 0, "inlay", { shade = false })
	for side = -1, 1, 2 do
		w:box(2, 2, 0.15, side * 5.8, 7.4, 0, "inlay", { r = { 0, 0, 45 }, shade = false })
		local x, y = 0, -11.4
		for k = 1, 5 do
			local a = rad(k * 15)
			local nx, ny = side * sin(a) * 11.4, 0 - cos(a) * 11.4
			w:bar(x, y, 0, nx, ny, 0, 0.14, "inlay", { shade = false }, false, 1.9 - k * 0.1)
			x, y = nx, ny
		end
		w:box(3.4, 3.4, 0.15, x, y, 0, "inlay", { r = { 0, 0, 45 + side * 14 }, shade = false })
	end
	for k = 0, 7 do
		w:box(2.1, 0.9, 0.14, sin(rad(k * 45)) * 2.3, 13.2 + cos(rad(k * 45)) * 2.3, 0, "groove", { r = { 0, 0, -k * 45 }, shade = false })
	end
end

-- three kinds of old wood and stone around the rings
local function pillar(w: W, i: number)
	if i % 3 == 0 then
		-- a mast without its ship: one yard that slipped down on its side and one with torn sail, a lookout, and the ropes that
		-- still hold it
		w:on(4.6, 1.8, 4.6, 0, -0.5, 0, "base")
		w:put(0, 0.6, 0, 0, function()
			w:post(1.7, 21, 0, 0, 0, "hullB")
			w:box(12, 0.9, 0.9, 4.2, 5.8, -0.9, "hullB", { r = { 0, 0, -52 } })
			w:box(9, 0.8, 0.8, 3.4, 15.4, 0, "hullB", { r = { 0, 0, -24 } })
			w:post(3.7, 2.4, 0, 16.9, 0, "hull")
			w:post(4.2, 0.35, 0, 19.3, 0, "bronzeB")
			for side = -1, 1, 2 do
				w:bar(side * 0.7, 17.4, 0, side * 5.4, -0.8, 2.6, 0.24, "rope", { shade = false })
				w:bar(side * 0.7, 17.4, 0, side * 5.4, -0.8, -2.6, 0.24, "rope", { shade = false })
			end
			for k = -1, 1 do
				w:put(3.4 + k * 2.7, 15 - k * 1.2, -0.2, 0, function()
					for s = 1, if k == 1 then 1 else 2 do
						w:moving("cloth", s, 4, function()
							w:box(2.9 + k * 0.2, 3.1, 0.16, 0, -(s - 0.5) * 3, 0, "sail", { tint = -0.06 * s, shade = false })
						end, 3, 0.12 * k)
					end
				end)
			end
		end, 0, 7 - i % 5 * 3)
	elseif i % 3 == 1 then
		Stone.column(w, 5, 17, 0.45 + (i % 4) * 0.16)
		w:put(0, 6, -2.7, 0, function()
			weed(w, 4, 3, 4)
		end)
	else
		-- coral that grew on a fallen stone
		w:on(6, 2.4, 5, 0, -0.6, 0, "stoneB", { r = { 5, 14, -4 } })
		for k = 0, 5 do
			local a, h = k * 60 + w:rand(-16, 16), w:rand(6, 13) * (if k == 0 then 1.2 else 1)
			local x, z = sin(rad(a)) * 1.3, cos(rad(a)) * 1.3
			local mx, mz = x * 2.2, z * 2.2
			local color = if k % 2 == 0 then "coral" else "coralB"
			w:bar(x, 0, z, mx, h * 0.5, mz, 1.5, color)
			w:bar(mx, h * 0.48, mz, mx * 1.2, h, mz * 1.1, 1.1, color)
			w:bar(mx, h * 0.5, mz, mx * 2, h * 0.86, mz * 1.8, 0.9, color)
		end
	end
end

-- the bow of a ship that did not come home, set up like a gravestone
local function keel(w: W, h: number, lit: boolean)
	w:on(h * 0.5, 1.6, h * 0.42, 0, -0.6, 0, "base")
	w:put(0, 0.6, 0, 0, function()
		for side = -1, 1, 2 do
			w:put(0, 0, -h * 0.1, side * -34, function()
				w:on(h * 0.05, h * 0.92, h * 0.34, 0, 0, h * 0.15, "hull", { r = { 0, 0, 0 } })
				for k = 0, 3 do
					w:box(h * 0.066, h * 0.026, h * 0.35, 0, h * (0.16 + k * 0.2), h * 0.15, "bronzeB")
				end
			end)
		end
		w:on(h * 0.08, h * 1.04, h * 0.1, 0, 0, -h * 0.11, "hullB")
		w:spire(h * 0.12, h * 0.14, h * 0.14, 0, h * 1.03, -h * 0.11, "bronze")
		w:on(h * 0.3, h * 0.24, h * 0.04, 0, h * 0.34, -h * 0.17, "bronzeB")
		for k = -1, 1 do
			Stone.glyph(w, k * h * 0.09, h * 0.46, -h * 0.2, h * 0.075, "groove")
		end
	end, -5)
	for k = -1, 1 do
		w:on(0.8, 1.2 + (k + 1) * 0.3, 0.8, k * 2.2, 1, -h * 0.27, "lamp", { shade = false })
	end
	if lit then
		w:light(0, 4, -h * 0.4, "lamp", 16, 0.6)
	end
end

-- big quay stones along the edge of the water on one side of the line, with a mooring post here and there
local function kerb(w: W, side: number)
	local function edge(z: number): number
		local x = 58
		while Realm.outside(x, z) < 8 do
			x += 0.5
		end
		return x
	end
	for k = 1, 77 do
		local z = -6 - k * 11.6
		if w:rand() > 0.24 then
			local x = edge(z)
			w:object(side * x, 0, z, Kit.facing(0, 0, side * 11.6, side * (edge(z - 5.8) - edge(z + 5.8))) + 90, function()
				w:on(5.4, 6.4, 11.2, 0, -6 + w:rand(-0.4, 0.3), 0, if k % 3 == 0 then "stoneB" else "stone", { r = { w:rand(-1.5, 1.5), w:rand(-3, 3), w:rand(-1.5, 1.5) }, tint = w:rand(-0.1, 0.06) })
				if k % 6 == 1 then
					w:on(2.2, 3.4, 2.2, 0, 0.2, 0, "stoneB")
					w:on(3, 0.9, 3, 0, 3.4, 0, "bronzeB")
				elseif k % 6 == 4 then
					w:put(-2.8, 0.2, 0, 90, function()
						weed(w, 9, 3, 3.4)
					end)
				end
			end)
		end
	end
end

local function courts(w: W)
	for i in Realm.RINGS do
		Realm.ring(w, i, function()
			mark(w)
		end)
	end
	Realm.walls(w, 5.6)
	Realm.innerSeals(w, function(side)
		-- a mooring post as thick as a mast, with a lamp in an iron cage
		w:on(5.6, 1.8, 6, 0, -0.4, 0, "base")
		w:on(3.6, 12, 3.8, 0, 1.2, 0, "stone")
		w:on(4.4, 1, 4.6, 0, 12.6, 0, "bronzeB")
		for k = 0, 2 do
			w:post(5.6 - (k % 2) * 0.3, 0.9, 0, 5 + k * 0.95, 0, "rope")
		end
		w:on(2, 2.8, 2, 0, 13.8, 0, "lamp", { shade = false })
		for k = 0, 3 do
			w:put(0, 0, 0, k * 90, function()
				w:on(0.4, 3, 0.4, 1.4, 13.6, 1.4, "iron")
			end)
		end
		w:spire(4.4, 2.6, 4.4, 0, 16.4, 0, "bronze")
		for face = -1, 1, 2 do
			Stone.glyph(w, 0, 9.6, face * 2, 1.7, "groove")
		end
		w:box(0.8, 0.8, 1.8, side * 2.4, 3.4, 0, "bronze", { r = { 0, 0, 45 } })
	end)
	Realm.around(w, function(kind, i, lamp)
		if kind == 1 then
			pillar(w, i)
		elseif kind == 2 then
			w:on(5, 2.4, 5, 0, -0.6, 0, "stoneB")
			w:on(5.6, 0.8, 5.6, 0, 1.8, 0, "bronzeB")
			w:put(0, 2.6, 0, 0, function()
				Stone.brazier(w, 5.8, not lamp)
			end)
		else
			keel(w, 15, i % 4 == 1)
		end
	end)
	kerb(w, -1)
	kerb(w, 1)
	for _, r in { { 38, -20, 16 }, { -38, -98, 16 }, { 36, -146, 14 }, { -40, -262, 14 }, { 42, -376, 16 }, { -38, -482, 14 }, { 40, -604, 14 }, { -40, -714, 14 }, { 42, -832, 16 } } do
		w:object(r[1], 0.06, r[2], w:rand(360), function()
			Stone.ripples(w, r[3])
		end)
	end
end

-- a jelly of light, s studs wide, that swims through the air. Its arms follow late, like the tail of a kite
local function jelly(w: W, s: number)
	local wide, period, phase = w:rand(5, 9), w:rand(15, 24), w:tempo()
	for k = 0, 4 do
		w:moving("drift", wide, period, function()
			if k == 0 then
				w:ball(s, s, s, 0, 0, 0, "jelly", { a = 0.4, shade = false })
				w:ball(s * 0.46, s * 0.46, s * 0.46, 0, s * 0.06, 0, "groove", { shade = false })
				w:post(s * 1.04, s * 0.12, 0, -s * 0.2, 0, "jellyRim", { shade = false })
			else
				w:fineIf(k > 2, function()
					w:around(5, s * (0.36 - k * 0.04), function()
						w:box(s * 0.09, s * 0.46, s * 0.05, 0, -s * (k * 0.42), 0, if k % 2 == 0 then "jellyRim" else "jelly", { shade = false })
					end, k * 9, 360 + k * 9)
				end)
			end
		end, 1.6, phase - k * 0.011)
	end
end

-- a crab as big as a shield, that walks its round between the stones
local function crab(w: W, x: number, z: number, r: number)
	w:path({ { x - r, 0.7, z }, { x, 0.7, z + r }, { x + r, 0.7, z }, { x, 0.7, z - r } }, 1.5, function()
		w:box(1.3, 0.7, 1.9, 0, 0, 0, "coral", { shade = false })
		w:box(0.9, 0.4, 1.3, 0, 0.4, 0, "coralB", { shade = false })
		for side = -1, 1, 2 do
			w:box(0.5, 0.5, 0.8, 0.9, 0.1, side * 1.1, "coralB", { r = { 0, side * 30, 0 }, shade = false })
			for k = -1, 1 do
				w:box(0.16, 0.7, 0.8, k * 0.5, -0.2, side * 1.2, "coral", { r = { side * 34, 0, 0 }, shade = false })
			end
		end
	end)
end

-- a gull that sits here until somebody comes near
local function sitting(w: W)
	Wild.bird(w, 2, "gull", "gullTip")
end

-- what grows, lies and lives on the wet ground nobody fights on
local function shore(w: W)
	Realm.meadow(w, Plot, "LeafyGrass", 64, function(i)
		Wild.tuft(w, w:rand(2.2, 3.8), if i % 3 == 0 then "reedDry" else "reed")
	end)
	Realm.meadow(w, Plot, "Limestone", 34, function(i)
		if i % 5 == 0 then
			w:put(0, 0.8, 0, 0, function()
				sitting(w)
			end)
		elseif i % 5 == 1 then
			-- driftwood
			w:bar(-3, 0.3, 0, 2.4, 0.9, 0.7, 0.9, "deadWood", nil, true)
			w:bar(0.4, 0.6, 0.2, 2, 2.2, -1.2, 0.5, "deadWood", nil, true)
		elseif i % 5 == 2 then
			-- a fan of shell
			for k = -2, 2 do
				w:box(0.7, 2.7, 0.3, k * 0.36, 0.9, 0, if k % 2 == 0 then "shell" else "shellB", { r = { 24, 0, -k * 17 }, shade = false })
			end
		else
			Stone.rubble(w, 3, 3, 2.6, "stoneB")
		end
	end)
	for _, c in { { 40, 62, 4 }, { -38, 34, 3 }, { -44, -16, 4 }, { 44, -98, 4 } } do
		crab(w, c[1], c[2], c[3])
	end
	for _, b in { { -9, 9.8, 24.4 }, { 56, 6.8, -30 }, { -57, 6.8, -88 }, { 34, 6.6, -117 } } do
		w:object(b[1], b[2], b[3], b[3] * 5, function()
			sitting(w)
		end)
	end
	for i, j in { { -64, 15, 34 }, { 70, 19, 18 }, { -78, 21, -128 }, { 76, 17, -236 }, { -84, 26, -352 }, { 80, 20, -576 }, { -78, 17, -706 } } do
		w:object(j[1], j[2], j[3], 0, function()
			w:colourLast()
			jelly(w, 3.4 + i % 3 * 0.9)
		end)
	end
end

-- ───────────── the drowned town ─────────────
-- the ribs of the beast stand up out of the water on both sides of the last ring
local function ribs(w: W)
	for k, z in { -824, -850, -877, -904 } do
		for side = -1, 1, 2 do
			w:object(side * 97, SEA - 6, z, if side == 1 then 0 else 180, function()
				local s = (1.06 - abs(k - 2.4) * 0.07) * w:rand(0.95, 1.05)
				local bend = { { 0, 0 }, { 10, 26 }, { 9, 52 }, { -4, 75 }, { -22, 90 }, { -38, 96 } }
				local last = if (k + side) % 3 == 0 then 4 else 5
				for i = 1, last do
					local p, q = bend[i], bend[i + 1]
					w:bar(p[1] * s, p[2] * s, (i % 2) * 0.6, q[1] * s, q[2] * s, ((i + 1) % 2) * 0.6, (10.4 - i * 1.4) * s, if i % 2 == 0 then "boneB" else "bone", nil, false, (8.6 - i * 1.1) * s)
				end
				-- what grew on it below the high water line
				w:box(11 * s, 3, 9.6 * s, 2.4 * s, 6.4, 0, "moss", { r = { 0, 0, -21 }, shade = false })
				w:put(4 * s, 14, -4.6 * s, 0, function()
					weed(w, 6, 3, 7)
				end)
				if k % 2 == 0 then
					w:put(-14 * s, 82 * s, 0, 0, function()
						lantern(w, 16)
						w:light(0, -20, 0, "lamp", 40, 0.9)
					end)
				end
			end)
		end
	end
	-- its back, where it comes out of the water beside the way on
	for k = 0, 3 do
		w:object((k % 2 * 2 - 1) * 60, SEA - 5, -944 - k * 9, k * 40, function()
			w:box(17, 13, 13, 0, 3, 0, "boneB", { r = { 0, 0, 12 } })
			w:spire(8, 17, 6, 0, 8, 0, "bone")
			for side = -1, 1, 2 do
				w:bar(side * 6, 5, 0, side * 17, 9, 3, 5, "bone")
			end
		end)
	end
end

-- houses and towers in the water, people on the roofs
local function town(w: W)
	for i, h in { { -96, 30, 16, 13, 24, 5 }, { -120, 52, 15, 14, 26, -7 }, { 122, 46, 17, 14, 25, 6 }, { 98, 28, 14, 12, 22, -4 }, { 96, -70, 17, 14, 26, 9 }, { -98, -262, 16, 14, 24, -8 }, { 98, -500, 16, 14, 27, -6 }, { -96, -650, 17, 13, 24, 10 } } do
		w:object(h[1], SEA - 9, h[2], Kit.facing(h[1], h[2], (h[1] > 0 and 1 or -1) * 40, h[2] - 20), function()
			w:fineIf(i > 5, function()
				Stone.house(w, h[3], h[4], h[5], i, i % 3 == 0)
				-- the water stands in the windows
				w:put(0, 9.6, -h[4] / 2 - 1.2, 0, function()
					weed(w, h[3], 5, 3)
				end)
			end)
		end, h[6], h[6] * 0.5)
	end
	for i, t in { { -108, -8, 17, 76, 7, -9 }, { 110, -170, 16, 68, -6, 11 }, { -112, -470, 15, 62, -8, -7 }, { 112, -640, 15, 58, 9, 5 }, { -92, -954, 17, 72, 8, 9 }, { 112, 62, 13, 52, -5, -8 } } do
		w:object(t[1], SEA - 12, t[2], Kit.facing(t[1], t[2], 0, t[2] + 10), function()
			Stone.tower(w, t[3], t[4], { top = if i % 2 == 0 then "ruin" else "spire", glass = if i % 3 == 0 then "hole" else "lit", base = "moss" })
		end, t[5], t[6])
	end
	-- planks and ropes from roof to roof
	for _, r in { { -96, 34, -120, 49, 15 }, { 98, 32, 122, 44, 15 } } do
		w:object(0, 0, 0, 0, function()
			w:rope(r[1], r[5] + 3, r[2], r[3], r[5] + 4, r[4], 2, 0.5, "rope", 5)
			for k = 1, 9 do
				local f = k / 10
				w:box(4, 0.4, 1.8, r[1] + (r[3] - r[1]) * f, r[5] - 6 * f * (1 - f), r[2] + (r[4] - r[2]) * f, "plank", { r = { 0, Kit.facing(r[1], r[2], r[3], r[4]) + w:rand(-6, 6), w:rand(-5, 5) } })
			end
		end)
	end
end

local function wrecks(w: W)
	-- a warship that the flood left on the reef beside the second court
	local x, z = Realm.niche(1)
	w:object(x - 12, SEA + 1, z, -22, function()
		Relic.ship(w, 104)
		w:put(14, 7, 6, -90, function()
			weed(w, 60, 8, 9)
		end)
	end, -8, -20)
	w:object(-104, SEA - 7, -1000, -52, function()
		Relic.ship(w, 104)
	end, 16, -21)
	w:object(108, SEA - 10, -990, 126, function()
		Relic.ship(w, 92)
	end, 24, 12)
	-- the anchor that was meant to hold the beast, and what is left of its chain
	x, z = Realm.niche(2)
	w:object(x - 6, SEA - 10, z, -45, function()
		Relic.anchor(w, 82, "groove")
	end, -6, 14)
	w:object(x - 6, SEA, z, 0, function()
		Stone.chain(w, { -7, 60, -20 }, { 30, 1, -44 }, 9, 7, "rustIron")
	end)
	-- boats of the people on the roofs
	for i, path in {
		{ { -70, 94 }, { -86, 72 }, { -78, 44 }, { -68, 30 }, { -66, 62 } },
		{ { 98, 74 }, { 84, 96 }, { 66, 112 }, { 84, 118 }, { 104, 96 } },
		{ { -84, -486 }, { -80, -530 }, { -84, -590 }, { -92, -612 }, { -106, -570 }, { -98, -510 } },
		{ { 84, -676 }, { 80, -730 }, { 84, -788 }, { 94, -806 }, { 104, -760 }, { 98, -700 } },
	} do
		local points = {}
		for k, p in path do
			points[k] = { p[1], SEA, p[2] }
		end
		w:object(0, 0, 0, 0, function()
			w:path(points, 4, function()
				w:box(3, 0.5, 9, 0, -0.1, 0, "hullB")
				for side = -1, 1, 2 do
					w:box(0.4, 1.7, 9, side * 1.8, 0.7, 0, "hull", { r = { 0, 0, -side * 16 } })
				end
				w:box(3.6, 1.8, 0.5, 0, 0.8, 4.4, "hull")
				w:wedge(3.4, 1.8, 2.4, 0, -0.1, -5.4, "hull", { r = { 0, 180, 0 } })
				w:box(3.4, 0.3, 1.2, 0, 1, 1, "plank")
				w:bar(0, 0, -4, 0, 4.6, -4.6, 0.3, "timber")
				w:box(1.1, 1.4, 1.1, 0, 4, -4.8, "lamp", { shade = false })
				-- somebody in a hood, with an oar
				w:on(1.7, 2.4, 1.4, 0, 1.1, 1.4, if i % 2 == 0 then "clothB" else "clothOld", { r = { -8, 0, 0 } })
				w:box(1.2, 1.2, 1.2, 0, 4, 1.2, "clothOld", { r = { -8, 0, 0 } })
				w:bar(0.8, 2.8, 0.8, 4, -0.4, 2.4, 0.26, "timber")
			end, 0.05)
		end)
	end
end

local function cliffs(w: W)
	for i, s in Plot.spots :: { { number } } do
		w:object(s[1], SEA - 1, s[2], Kit.facing(s[1], s[2], s[3], s[4]), function()
			stair(w, s[5], s[6], i <= 2)
		end)
	end
	Realm.scatter(w, Plot, { -240, 240, -1040, 230 }, 240, function(x, z, h, out, steep)
		if out < 9 or steep > 1.5 or (abs(x) < 60 and z > 4 and z < 114) then
			return nil
		end
		for _, s in Plot.spots :: { { number } } do
			if (x - s[1]) ^ 2 + (z - s[2]) ^ 2 < 1100 then
				return nil
			end
		end
		local i = math.floor(x - z)
		return function()
			if h < -8 then
				-- sea stacks, only where they do not stand in front of the courts
				if out > 26 and i % 3 == 0 then
					w:put(0, -4, 0, 0, function()
						Wild.crag(w, w:rand(10, 18), w:rand(22, 40), 3)
					end)
				end
			elseif out > 120 then
				w:far(function()
					Wild.farPine(w, w:rand(22, 40))
				end)
			elseif i % 4 == 0 then
				Wild.dead(w, w:rand(14, 22), i)
			elseif i % 4 == 1 then
				Wild.boulders(w, 6, 3, 5)
			elseif i % 4 == 2 then
				Wild.pine(w, w:rand(22, 36), i)
			else
				Wild.crag(w, w:rand(9, 15), w:rand(12, 24), 3)
			end
		end
	end)
	for _, m in { { 0, -950, 190, 50 }, { 92, -350, 40, 160 }, { -92, -580, 40, 160 } } do
		w:object(m[1], SEA, m[2], 0, function()
			w:mist(m[3], m[4], 0, 3, 0, 0.8)
		end)
	end
	for k, g in { { -30, 50, 40 }, { 60, 66, -20 }, { -70, 58, -180 }, { 64, 64, -340 }, { -60, 70, -560 }, { 60, 74, -780 } } do
		w:object(g[1], g[2], g[3], 0, function()
			gull(w, 2.2 + k % 2 * 0.6, 16 + k * 3, 13 + k * 1.7)
			w:fine(function()
				gull(w, 2, 26 + k * 2, 17 + k)
			end)
		end)
	end
end

-- ───────────── the leviathan ─────────────
-- the harpoon that ended it, from the tip at 0, 0, 0 up along +y, long studs
local function harpoon(w: W, long: number)
	w:put(0, 0, 0, 0, function()
		w:spire(26, 34, 7, 0, 0, 0, "steel")
	end, 180)
	w:post(8.6, long, 0, -4, 0, "steelB")
	for k = 0, 4 do
		w:post(11.6, 5, 0, 14 + k * long * 0.2, 0, if k % 2 == 0 then "bronze" else "rustIron")
		Stone.glyph(w, 0, 28 + k * long * 0.2, -4.6, 7, "groove")
	end
	for side = -1, 1, 2 do
		w:box(24, 7, 5, side * 11, long * 0.16, 0, "steel", { r = { 0, 0, side * 38 } })
		w:box(30, 5, 4, side * 13, long * 0.9, 0, "bronzeB", { r = { 0, 0, side * -24 } })
	end
	for k = 0, 9 do
		w:box(7.4, 4, 4, sin(rad(k * 36)) * 10, long + 5 + cos(rad(k * 36)) * 10, 0, "rustIron", { r = { 0, 0, -k * 36 } })
	end
end

-- one bone of its back between two places, s = how big. Its spike grows on the outside of the bend
local function vertebra(w: W, a: { number }, b: { number }, s: number, rib: boolean)
	local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
	w:bar(a[1], a[2], a[3], a[1] + dx * 0.74, a[2] + dy * 0.74, a[3] + dz * 0.74, 26 * s, "bone", nil, false, 24 * s)
	w:bar(a[1] + dx * 0.7, a[2] + dy * 0.7, a[3] + dz * 0.7, b[1], b[2], b[3], 18 * s, "boneB", nil, false, 17 * s)
	local long = math.sqrt(dx * dx + dy * dy)
	local nx, ny = -dy / long, dx / long
	if ny < 0 or (abs(ny) < 0.2 and nx * a[1] < 0) then
		nx, ny = -nx, -ny
	end
	local mx, my, z = a[1] + dx * 0.4, a[2] + dy * 0.4, a[3]
	w:bar(mx + nx * 10 * s, my + ny * 10 * s, z, mx + nx * 34 * s + dx * 0.4, my + ny * 34 * s + dy * 0.4, z, 6 * s, "boneB", nil, false, 15 * s)
	w:bar(mx + nx * 32 * s + dx * 0.36, my + ny * 32 * s + dy * 0.36, z, mx + nx * 52 * s + dx * 0.8, my + ny * 52 * s + dy * 0.8, z, 4 * s, "bone", nil, false, 8 * s)
	if rib then
		for side = -1, 1, 2 do
			w:bar(mx, my, z + side * 9 * s, mx - nx * 34 * s, my - ny * 34 * s, z + side * 30 * s, 8 * s, "bone")
			w:bar(mx - nx * 33 * s, my - ny * 33 * s, z + side * 30 * s, mx - nx * 82 * s, my - ny * 82 * s, z + side * 18 * s, 6 * s, "boneB")
		end
	end
end

-- a row of them along a line of corners
local function spine(w: W, line: { { number } }, n: number, s0: number, s1: number, rib: boolean)
	local function on(f: number): { number }
		local t = f * (#line - 1)
		local i = min(#line - 1, math.floor(t) + 1)
		local p, q, m = line[i], line[i + 1], t - (i - 1)
		-- a soft curve through the corners
		local o, r = line[max(1, i - 1)], line[min(#line, i + 2)]
		local at = {}
		for c = 1, 3 do
			at[c] = 0.5 * (2 * p[c] + (q[c] - o[c]) * m + (2 * o[c] - 5 * p[c] + 4 * q[c] - r[c]) * m * m + (3 * p[c] - o[c] - 3 * q[c] + r[c]) * m * m * m)
		end
		return at
	end
	for k = 0, n - 1 do
		vertebra(w, on(k / n), on((k + 1) / n), s0 + (s1 - s0) * k / n, rib and k % 2 == 0)
	end
end

-- everything is measured from the middle of the brain case, and the face looks along -z
local function skull(w: W)
	w:box(72, 46, 66, 0, 6, 20, "bone")
	w:box(54, 54, 62, 0, 6, 20, "boneB", { r = { 0, 0, 45 } })
	w:box(56, 22, 46, 0, 24, 2, "bone", { r = { -14, 0, 0 } })
	-- the snout: slanted plates that meet in a ridge
	w:bar(0, 34, 6, 0, 22, -44, 11, "boneB", nil, false, 14)
	w:bar(0, 24, -38, 0, 2, -124, 8, "bone", nil, false, 14)
	w:put(0, -9, -116, 0, function()
		w:spire(36, 32, 26, 0, 0, 0, "bone")
	end, -80)
	w:box(48, 4, 112, 0, -24, -60, "hole", { shade = false })
	for side = -1, 1, 2 do
		local function b(p: { number }, q: { number }, wide: number, tall: number, color: string)
			w:bar(side * p[1], p[2], p[3], side * q[1], q[2], q[3], wide, color, nil, false, tall)
		end
		w:put(side * 16, 14, -12, side * 7, function()
			w:box(34, 11, 56, 0, -2, -28, "bone", { r = { -7, 0, side * -26 } })
			w:box(26, 10, 60, side * -2, -12, -80, "boneB", { r = { -11, 0, side * -28 } })
		end)
		b({ 37, -8, -8 }, { 26, -12, -70 }, 12, 28, "boneB")
		b({ 27, -11, -64 }, { 14, -13, -122 }, 12, 22, "bone")
		w:box(5, 6, 18, side * 9, 1, -120, "hole", { r = { -10, 0, side * 26 }, shade = false })
		-- the eyes: deep holes under a heavy brow. Something in them still answers
		w:put(side * 31, 13, -27, side * -30, function()
			w:box(32, 18, 14, 0, 0, 0, "hole", { shade = false })
			w:moving("wake", 0, 1, function()
				w:box(21, 5.6, 5, side * -1, -1, -6, "eyes", { shade = false })
				w:box(9, 4, 6, side * -4, -1, -6, "eyesCore", { shade = false })
			end, 385)
			w:box(48, 12, 20, side * 2, 13, -1, "bone")
			w:box(38, 9, 15, 0, -13, 0, "boneB")
			for k = 0, 2 do
				w:put(side * (6 + k * 9), 17, 1, 0, function()
					w:spire(9, 15 + k * 6, 11, 0, 0, 0, "boneB")
				end, 26, side * -(12 + k * 14))
			end
		end, -10, side * 22)
		-- cheeks, the hinge of the jaw, and spikes behind it
		b({ 45, 4, -8 }, { 60, -16, 20 }, 15, 17, "bone")
		b({ 60, -13, 18 }, { 47, -50, 30 }, 16, 19, "boneB")
		w:box(20, 28, 26, side * 45, -48, 28, "bone", { r = { 16, 0, 0 } })
		for k = 0, 2 do
			w:put(side * (56 - k * 3), -8 - k * 15, 24 + k * 3, 0, function()
				w:spire(13, 42 - k * 7, 10, 0, 0, 0, if k % 2 == 0 then "bone" else "boneB")
			end, 34, side * -(66 + k * 16))
		end
		-- teeth
		for k = 0, 7 do
			local f = k / 7
			w:put(side * (37 - 24 * f), -20 - 3 * f, -10 - 112 * f, 0, function()
				w:spire(if k == 6 then 12 else 9, if k == 6 then 44 else w:rand(14, 24), 9, 0, 0, 0, "tooth")
			end, 176, side * -6)
		end
		-- the lower jaw hangs open
		w:put(0, -48, 30, 0, function()
			b({ 44, 0, 4 }, { 38, -2, -54 }, 13, 26, "boneB")
			b({ 38, -1, -48 }, { 15, -3, -128 }, 13, 21, "bone")
			for k = 0, 6 do
				local f = k / 6
				w:put(side * (39 - 24 * f), 6 - 2 * f, -34 - 94 * f, 0, function()
					w:spire(if k == 5 then 11 else 8.4, if k == 5 then 38 else w:rand(12, 20), 8.4, 0, 0, 0, "tooth")
				end, 4, side * -7)
			end
			w:put(side * 11, -10, -128, 0, function()
				w:spire(9, 30, 9, 0, 0, 0, "boneB")
			end, 160, side * -14)
		end, -24)
		-- horns: a great pair, one of them broken, and a small pair under it
		local horn = { { 28, 26, 28 }, { 58, 58, 52 }, { 94, 78, 50 }, { 122, 108, 26 }, { 128, 146, -6 } }
		for k = 1, if side == 1 then 4 else 3 do
			b(horn[k], horn[k + 1], 23 - k * 4, 23 - k * 4, if k % 2 == 0 then "bone" else "boneB")
		end
		b({ 40, 8, 46 }, { 82, 20, 76 }, 14, 14, "bone")
		b({ 80, 19, 74 }, { 112, 48, 84 }, 9, 9, "boneB")
	end
	w:box(36, 18, 22, 0, -100, -87, "bone", { r = { -24, 0, 0 } })
	-- the dark of the throat, and the light at the end of it
	w:box(84, 60, 4, 0, -46, 34, "hole", { r = { -20, 0, 0 }, shade = false })
	w:box(22, 22, 3, 0, -40, 31, "eyes", { r = { -20, 0, 45 }, a = 0.6, shade = false })
	-- the crest: spines with old skin between them
	for k = -4, 4 do
		local long = 108 - abs(k) * 9
		w:put(0, 22, 48, 0, function()
			w:bar(0, 8, 0, 0, long * 0.62, 6, 8, if k % 2 == 0 then "bone" else "boneB")
			w:bar(0, long * 0.6, 6, 0, long, 24, 5, "bone")
			if k < 4 then
				w:put(0, 0, 4, 0, function()
					for i, f in { 0.62, 0.84 } do
						w:box(long * 0.17 * i, long * (f + w:rand(-0.12, 0.1)) * 0.5, 1.4, (if i == 1 then -0.4 else 0) * long * 0.1, long * (0.2 + i * 0.22), i, if (k + i) % 2 == 0 then "finA" else "finB", { shade = false })
					end
				end, 0, -9.5)
			end
		end, 0, -k * 19)
	end
	-- weed that hangs from the lip
	for k = -3, 3 do
		w:put(k * 8, -22, -108 + abs(k) * 20, 0, function()
			w:put(0, 0, 0, 0, function()
				for i = 1, 3 do
					w:moving("cloth", i, 7, function()
						w:box(5 - i, 17, 1, 0, -(i - 0.5) * 17, 0, if k % 2 == 0 then "ivy" else "moss", { shade = false })
					end, 17, 0.1 * k)
				end
			end, 36)
		end)
	end
end

-- a lighthouse, h studs to its lamp, with a hole in its side. Its beam still goes around
local function lighthouse(w: W, h: number)
	w:put(0, -14, 0, 0, function()
		Wild.crag(w, 74, 46, 6)
	end)
	Relic.shell(w, 10, { { h * 0.13, 0 }, { h * 0.112, h * 0.2 }, { h * 0.095, h * 0.45 }, { h * 0.083, h * 0.7 }, { h * 0.076, h * 0.9 } }, 3, function(i, k)
		return if i == 2 or i == 4 then "stoneB" elseif k % 4 == 0 then "trimStone" else "stone"
	end, function(i, k)
		return not (i == 3 and (k == 9 or k == 10))
	end)
	w:post(h * 0.24, h * 0.03, 0, h * 0.89, 0, "trimStone")
	w:post(h * 0.1, h * 0.14, 0, h * 0.92, 0, "lamp", { shade = false })
	for k = 0, 5 do
		w:put(0, h * 0.92, 0, k * 60, function()
			w:on(h * 0.014, h * 0.14, h * 0.014, 0, 0, -h * 0.074, "iron")
			w:on(h * 0.13, h * 0.012, h * 0.012, 0, h * 0.04, -h * 0.112, "iron")
		end)
	end
	w:spire(h * 0.2, h * 0.14, h * 0.2, 0, h * 1.06, 0, "slateRoof")
	w:put(0, h * 0.99, 0, 0, function()
		w:moving("spin", 1, 15, function()
			for side = 0, 1 do
				w:put(0, 0, 0, side * 180, function()
					w:box(6, 5, 90, 0, 0, -48, "beam", { a = 0.09, shade = false })
					w:box(11, 8, 150, 0, 0, -160, "beam", { a = 0.045, shade = false })
				end)
			end
		end, 0, 0)
	end)
	w:light(0, h, 0, "lamp", 60, 2)
end

local function leviathan(w: W)
	w:object(0, SEA, -1120, 180, function()
		w:colourLast()
		w:far(function()
			w:put(0, 226, 34, 0, function()
				skull(w)
			end, -36, 2)
			w:light(0, 150, -20, "eyes", 60, 1.6)
			-- the sea still runs out of its mouth
			w:put(0, 0, 8, 0, function()
				fall(w, 30, 118)
			end)
			-- its back leaves the water twice, and the end of its tail once
			spine(w, { { 0, 256, 92 }, { -52, 290, 120 }, { -118, 298, 138 }, { -184, 266, 144 }, { -238, 196, 140 }, { -268, 104, 134 }, { -280, -10, 126 } }, 13, 1.16, 1, true)
			spine(w, { { 120, -14, 116 }, { 156, 84, 124 }, { 212, 128, 128 }, { 268, 112, 124 }, { 306, 50, 116 }, { 322, -14, 108 } }, 10, 0.92, 0.74, true)
			spine(w, { { 356, -10, 90 }, { 372, 54, 84 }, { 402, 96, 78 }, { 444, 112, 70 } }, 7, 0.56, 0.34, false)
			-- the harpoon went in over the left eye
			w:put(-24, 246, 12, 0, function()
				harpoon(w, 150)
			end, -30, 40)
			-- the rocks it died on
			for _, r in { { 0, 96, 130, 168 }, { -66, 70, 84, 104 }, { 70, 76, 80, 90 }, { -34, 26, 50, 52 }, { 40, 30, 46, 44 }, { -262, 120, 70, 46 }, { 132, 110, 60, 40 }, { 318, 110, 56, 36 } } do
				w:put(r[1], -8, r[2], w:rand(360), function()
					Wild.crag(w, r[3], r[4], 5)
				end)
			end
			w:mist(170, 60, 0, 6, -70, 1.4)
		end)
	end)
	w:object(166, SEA, -1034, 20, function()
		w:far(function()
			lighthouse(w, 128)
		end)
	end)
end

return function(w: W)
	Realm.palette(w, "saltstair", "kiteReach", {
		stone = "7F8984 wall blocks", stoneB = "667072 wall darkblocks", base = "4B5656 wall cobble", trimStone = "A5A393 wall limestone", rubble = "68736F rock slate",
		slateRoof = "35515E roof shingle", slateRoofB = "46585C roof shingle", ridge = "2B373D trim metal", plaster = "A39F8C wall plaster", timber = "46382F wood wood", plank = "6B594A wood planks",
		cragA = "56625F rock slate", cragB = "465253 rock slate", cragC = "68736E rock limestone", salt = "D3C4B6 wall sandstone", saltB = "B9ABA0 wall sandstone",
		ringDark = "33403F path slate", ringStone = "98A098 path limestone", ringStoneB = "7C8984 path slate", ringHeart = "63716F path granite", inlay = "BE9A54 trim metal", groove = "2FD0D8 trim neon",
		paving = "87908A path limestone", pavingB = "717C79 path slate", moss = "41604A leaf grass", ivy = "2F5142 leaf leaf",
		bronze = "77664A rock metal", bronzeB = "557066 rock rust", bronzeEdge = "A08754 light metal", hull = "4E4038 wood planks", hullB = "3A312C wood planks", sail = "8F8876 cloth fabric",
		bone = "D2C6AC wall sandstone", boneB = "B5A98F wall sandstone", tooth = "E6DCC4 wall limestone", finA = "24505A cloth fabric", finB = "346A6C cloth fabric", eyes = "56E2EE light neon", eyesCore = "D4FBFF light neon",
		coral = "8C4A42 rock sandstone", coralB = "B07A62 rock sandstone", shell = "BFB09C wall limestone", shellB = "9A8C7E wall limestone", shellIn = "D9CBD0 light", pearl = "E9EEF0 light marble",
		rope = "8A775A cloth fabric", gull = "E4E6E2 cloth", gullTip = "4C5558 cloth", jelly = "9CE6E8 light smooth", jellyRim = "C9F6F2 light neon", reed = "4E6A48 leaf grass", reedDry = "8A8560 leaf grass", beam = "FFE6B0 light neon",
		clothA = "23525C cloth fabric", clothB = "2A3A4C cloth fabric", deadWood = "57504A wood wood", pineDark = "24443C leaf leaf",
		farPlain = "2C5D66 sky2", farRock = "54707A sky2 slate", farRockB = "6A8288 sky2 slate",
	})
	Realm.marks(w, true)
	Realm.gate(w, function(side)
		w:put(0, 0, 0, side * 14, function()
			Relic.heron(w, 50, -side, "sealLight")
		end)
	end)
	yard(w)
	courts(w)
	shore(w)
	Realm.wayOn(w)
	ribs(w)
	town(w)
	wrecks(w)
	cliffs(w)
	leviathan(w)
	Realm.plaque(w, 17, 34, 3, 66, "The Leviathan", { "It took the town in one night.", "The rings stand on its back." })
	Realm.plaque(w, -17, 34, -3, 66, "The Stone Herons", { "They watch the sea.", "They bow to whoever walks in." })
	Realm.plaque(w, 33, 70, 10, 62, "The Tide Wheel", { "It counts tides and storms.", "It stopped once, that night." })
	Realm.plaque(w, 22, 86, 4, 64, "The Pearl of Low Tide", { "Its shell opens", "when somebody comes near." })
	Realm.plaque(w, 55, -315, 20, -297, "The Great Anchor", { "It was meant to hold the beast.", "It held forty ships instead." })
	Realm.sky(w, { high = 300, snow = 1.2, plain = SEA - 0.2, sea = true })
end
