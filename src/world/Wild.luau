--!strict
-- Rocks, mountains, old trees and plants. Everything stands on y = 0.
local Kit = require(script.Parent.Kit)
type W = Kit.Kit

local Wild = {}

local sin, cos, rad = math.sin, math.cos, math.rad

local palette: { [string]: string } = {
	cragA = "716E6B rock rock", cragB = "5E5D61 rock slate", cragC = "7F7972 rock rock", cap = "E6EBF2 rock snow",
	pipeA = "5A5E66 rock slate", pipeB = "686C75 rock slate",
	bark = "43362C wood wood", barkOld = "5B4E42 wood wood", deadWood = "6F665C wood wood",
	pineA = "2F4630 leaf grass", pineB = "263A2B leaf grass", pineC = "3D5535 leaf grass",
	oakA = "4B5F31 leaf leaf", oakB = "5F7038 leaf leaf", oakC = "3A4E2A leaf leaf", leafSun = "8C9440 leaf neon",
	crow = "1C1E26 trim fabric", crowWing = "2A2C37 trim fabric",
	farRock = "6C7486 sky2 slate", farRockB = "828A9C sky2 slate", farSnow = "D9E2F0 sky2 snow", farWood = "3B4C43 sky2 grass", farPlain = "5D6A52 sky2 grass",
}
Wild.palette = palette

-- ───────────── rock ─────────────
-- a jagged rock: sharp blades of stone of different heights that lean together, wide and high studs
function Wild.crag(w: W, wide: number, high: number, n: number?)
	local blades = n or 5
	for i = 1, blades do
		local f = if i == 1 then 1 else w:rand(0.4, 0.82)
		local a, far = i * 137 + w:rand(-20, 20), if i == 1 then 0 else wide * w:rand(0.2, 0.36)
		local d = wide * (if i == 1 then 0.86 else w:rand(0.42, 0.66))
		w:fineIf(i > 3, function()
			w:put(sin(rad(a)) * far, -high * 0.06, cos(rad(a)) * far, w:rand(360), function()
				w:spire(d, high * f * 1.06, d * w:rand(0.6, 0.85), 0, 0, 0, w:pick({ "cragA", "cragB", "cragC" }), { tint = w:rand(-0.1, 0.05) })
			end, w:rand(-9, 9), w:rand(-9, 9))
		end)
	end
	-- slabs that broke off
	for i = 1, 3 do
		w:fineIf(i > 1, function()
			w:box(wide * w:rand(0.2, 0.4), high * w:rand(0.12, 0.26), wide * w:rand(0.16, 0.3), w:rand(-0.42, 0.42) * wide, high * 0.07, w:rand(-0.42, 0.42) * wide, "cragB", { r = { w:rand(-22, 22), w:rand(360), w:rand(-22, 22) } })
		end)
	end
end

-- stone that cooled into columns, like organ pipes: n of them, up to high studs, over a place r wide
function Wild.pipes(w: W, r: number, n: number, high: number)
	for i = 1, n do
		local a, far = i * 2.4, r * math.sqrt((i - 0.5) / n)
		local d = r * 1.62 / math.sqrt(n) * w:rand(0.95, 1.12)
		local h = high * (1 - 0.6 * (far / r) ^ 1.5) * w:rand(0.68, 1.08)
		w:on(d, h + 4, d * 0.87, sin(a) * far, -4, cos(a) * far, if i % 3 == 0 then "pipeB" else "pipeA", { r = { 0, (i % 6) * 30, 0 }, tint = w:rand(-0.12, 0.07) })
	end
end

-- loose boulders in a half circle, r away
function Wild.boulders(w: W, r: number, n: number, size: number)
	for _ = 1, n do
		local a, s = w:rand(360), size * w:rand(0.45, 1)
		w:box(s * 1.3, s * 0.95, s, sin(rad(a)) * r * w:rand(0.4, 1), s * 0.22, cos(rad(a)) * r * w:rand(0.4, 1), w:pick({ "cragA", "cragB", "cragC" }), { r = { w:rand(-30, 30), w:rand(360), w:rand(-30, 30) }, tint = w:rand(-0.08, 0.06) })
	end
end

-- far mountains: a jagged ridge of peaks, with snow from the height where the air is cold
function Wild.mountain(w: W, wide: number, high: number, snow: number?)
	local cold = high * (snow or 1)
	local function peak(k: number)
		local t = k / 4
		local h = high * (1 - 0.74 * math.abs(t) ^ 1.25) * w:rand(0.74, 1.04)
		local d = wide * w:rand(0.24, 0.36)
		local lean = w:rand(-7, 7)
		w:put(t * wide * 0.52 + w:rand(-0.04, 0.04) * wide, -high * 0.04, (k % 2) * wide * 0.14 + w:rand(-0.05, 0.05) * wide, w:rand(360), function()
			w:spire(d, h, d * w:rand(0.62, 0.85), 0, 0, 0, if k % 2 == 0 then "farRock" else "farRockB", { tint = w:rand(-0.07, 0.07) })
			if h > cold then
				-- a cap turned a little against its peak, so the edge of the snow is broken
				local f = (h - cold) / h * 1.04
				w:put(0, h * (1 - f), 0, 9, function()
					w:spire(d * f * 1.04, h * f * 1.02, d * 0.76 * f * 1.04, 0, 0, 0, "farSnow")
				end)
			end
		end, lean, lean * 0.6)
	end
	for k = -4, 4 do
		if k % 2 == 0 then
			peak(k)
		else
			w:fine(function()
				peak(k)
			end)
		end
	end
end

-- ───────────── trees ─────────────
-- a tall dark pine
function Wild.pine(w: W, h: number, i: number)
	local color = ({ "pineA", "pineB", "pineC" })[i % 3 + 1]
	w:post(h * 0.045, h * 0.3, 0, -0.4, 0, "bark")
	w:moving("leaf", 1.1, 5, function()
		for k = 0, 3 do
			local s = h * (0.34 - k * 0.072)
			w:put(0, h * (0.14 + k * 0.2), 0, k * 45 + 10, function()
				w:spire(s, h * (0.36 - k * 0.02), s, 0, 0, 0, color, { tint = -0.08 + k * 0.045 })
			end)
		end
	end, 0, w:tempo())
end

-- one of thousands, for far slopes
function Wild.farPine(w: W, h: number)
	w:spire(h * 0.36, h * 0.72, h * 0.36, 0, 0, 0, "farWood")
	w:fine(function()
		w:spire(h * 0.24, h * 0.6, h * 0.24, 0, h * 0.4, 0, "farWood", { tint = 0.07 })
	end)
end

-- branches from the current place: each one ends at x, y, z
local function limb(w: W, h: number, color: string, list: { { number } })
	for _, b in list do
		w:bar(b[1] * h, b[2] * h, b[3] * h, b[4] * h, b[5] * h, b[6] * h, b[7] * h, color)
	end
end

-- an old broad tree, h studs tall, with roots that grip the ground
function Wild.oak(w: W, h: number, i: number)
	limb(w, h, "barkOld", {
		{ 0, -0.02, 0, 0.02, 0.2, 0.01, 0.12 }, { 0.02, 0.17, 0.01, -0.02, 0.4, 0, 0.095 }, { -0.02, 0.36, 0, 0.05, 0.6, 0.02, 0.066 },
		{ 0, 0.3, 0, -0.24, 0.52, 0.04, 0.05 }, { 0, 0.34, 0, 0.25, 0.54, -0.06, 0.048 }, { 0, 0.32, 0, 0.02, 0.5, -0.24, 0.044 }, { 0, 0.36, 0, -0.04, 0.55, 0.23, 0.042 },
	})
	w:around(6, 0, function(k)
		w:bar(0, h * 0.075, 0, 0, -h * 0.02, -h * w:rand(0.13, 0.22), h * (0.034 + (k % 2) * 0.012), "barkOld")
	end, i * 17, 360 + i * 17)
	w:moving("leaf", 0.9, 6, function()
		for k, c in { { 0, 0.7, 0, 0.36 }, { -0.25, 0.58, 0.05, 0.3 }, { 0.27, 0.6, -0.06, 0.31 }, { 0.03, 0.56, -0.26, 0.28 }, { -0.05, 0.6, 0.25, 0.29 }, { -0.16, 0.77, -0.12, 0.25 }, { 0.17, 0.79, 0.11, 0.26 }, { 0, 0.88, 0, 0.2 } } do
			local s = c[4] * h
			local color = ({ "oakA", "oakB", "oakC" })[(k + i) % 3 + 1]
			w:box(s, s * 0.62, s * 0.86, c[1] * h, c[2] * h, c[3] * h, color, { r = { w:rand(-14, 14), w:rand(360), w:rand(-14, 14) } })
			w:fine(function()
				w:box(s * 0.8, s * 0.8, s * 0.74, c[1] * h, (c[2] + 0.02) * h, c[3] * h, color, { r = { 45 + w:rand(-10, 10), w:rand(360), w:rand(20, 60) }, tint = 0.05 })
			end)
		end
	end, 0, w:tempo())
end

-- a tree older than the kingdom, h studs tall: a trunk like a tower, roots like walls, and leaves far overhead with the sun
-- coming through them
function Wild.titan(w: W, h: number, i: number)
	local d = h * 0.1
	local leaves = { "oakA", "oakB", "oakC" }
	-- a cloud of leaves, s wide, from plates that lie every way
	local function leaf(s: number, color: string)
		w:box(s, s * 0.3, s * 0.72, 0, 0, 0, color, { r = { w:rand(-12, 12), w:rand(360), w:rand(-12, 12) } })
		w:box(s * 0.62, s * 0.4, s * 0.6, s * 0.3, s * 0.12, s * 0.16, color, { r = { w:rand(-24, 24), w:rand(360), w:rand(-24, 24) }, tint = 0.07 })
		w:box(s * 0.6, s * 0.36, s * 0.64, -s * 0.32, s * 0.05, -s * 0.12, color, { r = { w:rand(-24, 24), w:rand(360), w:rand(-24, 24) }, tint = -0.08 })
		w:fine(function()
			w:box(s * 0.5, s * 0.3, s * 0.5, s * 0.06, s * 0.05, -s * 0.44, color, { r = { w:rand(-30, 30), w:rand(360), w:rand(-30, 30) }, tint = 0.03 })
			w:box(s * 0.46, s * 0.3, s * 0.5, -s * 0.1, s * 0.04, s * 0.46, color, { r = { w:rand(-30, 30), w:rand(360), w:rand(-30, 30) }, tint = -0.04 })
			-- thin leaves at the edge, where the light goes through
			w:box(s * 0.36, s * 0.05, s * 0.3, -s * 0.5, -s * 0.1, s * 0.2, "leafSun", { r = { w:rand(-20, 20), w:rand(360), w:rand(-20, 20) }, shade = false })
			w:box(s * 0.3, s * 0.05, s * 0.34, s * 0.4, -s * 0.12, -s * 0.24, "leafSun", { r = { w:rand(-20, 20), w:rand(360), w:rand(-20, 20) }, tint = -0.2, shade = false })
		end)
	end
	w:put(0, 0, 0, i * 47, function()
		-- the trunk, in slabs of bark that twist as they climb
		for k, s in { { 0, 1.24, 0, 0 }, { 0.2, 1.04, 17, 2 }, { 0.39, 0.86, 38, -2 }, { 0.57, 0.66, 61, 2 } } do
			for t = 0, 2 do
				w:on(d * s[2] * (0.94 - t * 0.06), h * 0.23, d * s[2] * (0.6 + t * 0.05), (k - 1) * d * 0.06, h * s[1] - 1, 0, if (t + k) % 2 == 0 then "bark" else "barkOld", { r = { s[4], s[3] + t * 60, 0 }, tint = w:rand(-0.12, 0.05) })
			end
		end
		w:around(8, 0, function(k)
			local far = d * w:rand(1.05, 1.7)
			w:bar(0, h * w:rand(0.09, 0.2), -d * 0.36, 0, -h * 0.012, -far, d * w:rand(0.18, 0.28), if k % 2 == 0 then "bark" else "barkOld", nil, false, d * 0.5)
			w:fine(function()
				w:bar(0, h * 0.012, -far * 0.8, d * w:rand(-0.5, 0.5), -h * 0.016, -far * 1.35, d * 0.17, "barkOld")
				w:box(d * 0.3, h * 0.012, d * 0.5, 0, h * 0.06, -d * 0.72, "moss", { r = { -52, 0, 0 }, shade = false })
			end)
		end)
		-- the bark peels off in sheets, and there is writing on them
		w:fine(function()
			for k = 0, 5 do
				w:put(0, h * (0.07 + k * 0.065), 0, k * 80 + 20, function()
					w:box(d * 0.4, h * w:rand(0.035, 0.06), 0.24, 0, 0, -d * 0.62, "pages", { r = { w:rand(8, 26), 0, w:rand(-8, 8) }, tint = -0.1 })
				end)
			end
		end)
		w:moving("leaf", 0.7, 8, function()
			for k = 1, 6 do
				local a, y, far = rad(k * 137), h * (0.48 + k * 0.05), h * w:rand(0.19, 0.28)
				local x, z = sin(a), cos(a)
				w:bar(0, y, 0, x * far * 0.6, y + h * 0.05, z * far * 0.6, d * 0.32, "bark")
				w:bar(x * far * 0.56, y + h * 0.045, z * far * 0.56, x * far, y + h * 0.13, z * far, d * 0.2, "barkOld")
				w:put(x * far, y + h * 0.15, z * far, w:rand(360), function()
					leaf(h * w:rand(0.15, 0.21), leaves[(k + i) % 3 + 1])
				end)
				w:fine(function()
					for t = 0, 1 do
						local long = h * w:rand(0.06, 0.16)
						w:box(0.5, long, 0.5, x * far * (0.5 + t * 0.4), y + h * (0.05 + t * 0.06) - long / 2, z * far * (0.5 + t * 0.4), "ivy", { shade = false })
					end
				end)
			end
			for k = 0, 2 do
				w:put(w:rand(-0.08, 0.08) * h, h * (0.86 + k * 0.06), w:rand(-0.08, 0.08) * h, k * 70, function()
					leaf(h * (0.24 - k * 0.04), leaves[(k + i) % 3 + 1])
				end)
			end
		end, 0, w:tempo())
	end)
end

-- a bare tree on bad ground
function Wild.dead(w: W, h: number, i: number)
	w:put(0, 0, 0, i * 77, function()
		limb(w, h, "deadWood", {
			{ 0, -0.02, 0, 0.03, 0.3, 0, 0.08 }, { 0.03, 0.27, 0, -0.04, 0.56, 0.03, 0.058 }, { -0.04, 0.53, 0.03, 0.03, 0.8, 0, 0.036 }, { 0.03, 0.78, 0, 0.1, 1, 0.04, 0.02 },
			{ 0.02, 0.32, 0, 0.24, 0.56, 0.05, 0.038 }, { 0.23, 0.54, 0.05, 0.27, 0.78, -0.03, 0.022 }, { 0.2, 0.52, 0.04, 0.38, 0.6, 0.13, 0.018 },
			{ -0.03, 0.44, 0, -0.26, 0.62, -0.08, 0.034 }, { -0.25, 0.6, -0.08, -0.3, 0.82, -0.02, 0.02 }, { -0.03, 0.6, 0.02, 0, 0.74, 0.22, 0.024 },
			{ 0, 0.04, 0, 0.13, -0.03, 0.08, 0.04 }, { 0, 0.04, 0, -0.14, -0.03, 0.04, 0.04 }, { 0, 0.04, 0, 0.01, -0.03, -0.15, 0.04 },
		})
	end)
end

-- a tuft of long grass, up to s studs high and as wide. The wind bends it, and it leans away from whoever walks by
function Wild.tuft(w: W, s: number, color: string)
	w:fine(function()
		w:moving("bend", 24, 2.6, function()
			for k = 1, 8 do
				local a, far = k * 137, s * 0.17 * math.sqrt(k)
				w:wedge(s * 0.07, s * (1.05 - k * 0.06) * w:rand(0.8, 1), s * 0.24, sin(rad(a)) * far, -0.4, cos(rad(a)) * far, color, { r = { -6 - far * 5, a, 0 }, tint = w:rand(-0.16, 0.16), shade = false })
			end
		end, 0, w:tempo())
	end)
end

-- a bird, s studs long, that looks toward +z. With wide it circles that far around this place. Without it, it sits here
-- until somebody comes near, then flies three rounds
function Wild.bird(w: W, s: number, body: string, wing: string, wide: number?)
	local kind, amount, period, phase = if wide then "fly" else "flee", wide or w:rand(9, 14), if wide then 4 + wide * 0.4 else w:rand(6, 8), w:rand()
	w:moving(kind, amount, period, function()
		w:box(s * 0.34, s * 0.34, s * 0.8, 0, 0, 0, body, { r = { if wide then 0 else -24, 0, 0 }, shade = false })
		w:box(s * 0.26, s * 0.27, s * 0.3, 0, if wide then s * 0.06 else s * 0.3, s * 0.44, body, { shade = false })
		w:wedge(s * 0.1, s * 0.12, s * 0.26, 0, if wide then 0 else s * 0.22, s * 0.68, "iron", { r = { 0, 180, 0 }, shade = false })
		w:box(s * 0.24, s * 0.06, s * 0.5, 0, if wide then 0 else -s * 0.16, -s * 0.56, wing, { shade = false })
	end, 0, phase)
	for side = 1, 2 do
		w:moving(kind, amount, period, function()
			local x = if side == 1 then -1 else 1
			w:box(s * 0.6, s * 0.06, s * 0.46, x * s * 0.36, s * 0.12, 0, body, { shade = false })
			w:box(s * 0.7, s * 0.05, s * 0.32, x * s * 0.92, s * 0.12, -s * 0.12, wing, { r = { 0, x * -20, 0 }, shade = false })
		end, side, phase)
	end
end

function Wild.bush(w: W, s: number)
	w:fine(function()
		for k = 0, 2 do
			w:box(s * 1.1, s * 0.8, s, sin(k * 2.1) * s * 0.5, s * 0.28, cos(k * 2.1) * s * 0.5, w:pick({ "oakA", "oakB", "oakC" }), { r = { w:rand(-16, 16), w:rand(360), w:rand(-16, 16) } })
		end
	end)
end

return Wild
