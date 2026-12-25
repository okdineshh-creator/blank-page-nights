--!strict
-- Hollow Hive: the hymn book of Beelzebub. Its covers are the wing cases of something that never hatched, and every word in it has wings.
-- Habit: the head at the top of the spine drinks the ink off its own pages. Before a fight it rubs its front legs together.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local INK, SHEEN = Color3.fromHex("0C1012"), Color3.fromHex("2E5F56")
local ACID, LIME, DEEP, BONE = Color3.fromHex("9BE02E"), Color3.fromHex("DEFF8A"), Color3.fromHex("4E8A1C"), Color3.fromHex("D8CDB2")

-- ───── what the pages show ─────
-- the swarm knows shapes. It takes one, holds it for a breath and falls apart into the next: a crown, an eye, a skull, an hourglass
type Dots = { { number } }
local function along(points: { { number } }, n: number): Dots
	local out: Dots, total, long = {}, 0, {}
	for i = 2, #points do
		long[i] = math.sqrt((points[i][1] - points[i - 1][1]) ^ 2 + (points[i][2] - points[i - 1][2]) ^ 2)
		total += long[i]
	end
	for j = 0, n - 1 do
		local want, i = total * j / n, 2
		while i < #points and want > long[i] do
			want -= long[i]
			i += 1
		end
		local f = want / long[i]
		out[j + 1] = { points[i - 1][1] + (points[i][1] - points[i - 1][1]) * f, points[i - 1][2] + (points[i][2] - points[i - 1][2]) * f }
	end
	return out
end
local function round(x: number, y: number, rx: number, ry: number, n: number, from: number?): Dots
	local out: Dots = {}
	for i = 1, n do
		local a = (from or 0) + i / n * 2 * math.pi
		out[i] = { x + math.cos(a) * rx, y + math.sin(a) * ry }
	end
	return out
end
local function both(...: Dots): Dots
	local out: Dots = {}
	for _, list in { ... } do
		for _, p in list do
			table.insert(out, p)
		end
	end
	return out
end
local N = 24
local SHAPES: { Dots } = {
	along({ { -0.72, -0.7 }, { -0.86, 0.5 }, { -0.4, -0.02 }, { 0, 0.82 }, { 0.4, -0.02 }, { 0.86, 0.5 }, { 0.72, -0.7 }, { -0.72, -0.7 } }, N),
	both(along({ { -0.9, 0 }, { -0.45, 0.5 }, { 0, 0.64 }, { 0.45, 0.5 }, { 0.9, 0 }, { 0.45, -0.5 }, { 0, -0.64 }, { -0.45, -0.5 }, { -0.9, 0 } }, 16), round(0, 0, 0.26, 0.26, 8)),
	both(along({ { -0.34, -0.42 }, { -0.7, 0.0 }, { -0.62, 0.62 }, { 0, 0.94 }, { 0.62, 0.62 }, { 0.7, 0.0 }, { 0.34, -0.42 }, { 0.34, -0.9 }, { -0.34, -0.9 }, { -0.34, -0.42 } }, 14), round(-0.3, 0.2, 0.15, 0.17, 5), round(0.3, 0.2, 0.15, 0.17, 5)),
	along({ { -0.7, 0.9 }, { 0.7, 0.9 }, { 0.06, 0 }, { 0.7, -0.9 }, { -0.7, -0.9 }, { -0.06, 0 }, { -0.7, 0.9 } }, N),
}
local function flock(p: Ink.Pen, n: number, x: number, k: number, t: number)
	local a, b = SHAPES[n % #SHAPES + 1], SHAPES[(n + 1) % #SHAPES + 1]
	local go = Ease.smooth(math.clamp((x - 0.62) / 0.38, 0, 1))
	local loose = math.sin(go * math.pi)
	for i = 1, N, if p.low then 2 else 1 do
		local j = (i * 7) % N + 1
		local px = a[i][1] + (b[j][1] - a[i][1]) * go + math.sin(t * 7 + i * 2.3) * (0.02 + 0.3 * loose)
		local py = a[i][2] + (b[j][2] - a[i][2]) * go + math.cos(t * 8.3 + i * 1.7) * (0.02 + 0.34 * loose)
		local turn = math.deg(math.sin(t * 3 + i)) + i * 30
		local size = (0.235 + 0.03 * math.sin(i * 5)) * k
		p:oval(px, py, size * 1.35, size * 0.8, turn, if i % 5 == 0 then LIME else ACID, 1, 0.02, "neon")
		if not p.low and i % 2 == 0 then
			p:oval(px, py, size * 0.5, size * 1.7 * (0.55 + 0.45 * math.abs(math.sin(t * 31 + i))), turn, BONE, 0.7, 0.012)
		end
	end
end
local function shapes(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local a, b = t / 3.6, t / 3.6 + 0.45
	flock(l, math.floor(a), a % 1, k, t)
	flock(r, math.floor(b) + 1, b % 1, k, t + 9)
end

-- the comb: a cell fills, something in it opens an eye, and it is gone. All that is left is the hole
local CELLS = { { 0, 0 }, { 0.66, 0.38 }, { 0, 0.76 }, { -0.66, 0.38 }, { -0.66, -0.38 }, { 0, -0.76 }, { 0.66, -0.38 } }
local function comb(p: Ink.Pen, k: number, t: number, seed: number)
	for i, at in CELLS do
		local go = (t / 4.4 + i * 0.29 + seed) % 1
		local full = math.clamp(go / 0.45, 0, 1)
		local out = math.clamp((go - 0.62) / 0.3, 0, 1)
		local x, y = at[1], at[2] * 1.16
		p:arc(x, y, 0.4 * k, 30, 390, 6, 0.085, if out > 0 then DEEP else ACID, k, 1, 0.01, "neon")
		if out == 0 then
			p:oval(x, y, 0.56 * full * k, 0.56 * full * k, 0, if full < 1 then DEEP else ACID, 1, 0.016, "neon")
			if full == 1 then
				-- it looks for the way out
				p:oval(x + math.sin(t * 5 + i) * 0.08, y, 0.16, 0.34, 0, INK, 1, 0.03)
			end
		else
			p:oval(x, y, 0.5, 0.5, 0, INK, 1, 0.014)
			local a = i * 1.3 + seed * 5
			local w = 0.2 * (1 - 0.4 * out)
			local fx, fy = x + math.cos(a) * out * 1.1, y + math.sin(a) * out * 1.2 + math.sin(t * 13 + i) * 0.05
			if math.abs(fx) < 1.05 and math.abs(fy) < 1.4 then
				p:oval(fx, fy, w * 1.3, w * 0.8, math.deg(a), LIME, 1, 0.04, "neon")
				p:oval(fx, fy, w * 0.6, w * 2.0 * (0.5 + 0.5 * math.abs(math.sin(t * 33 + i))), math.deg(a), BONE, 0.75, 0.03)
			end
		end
	end
end
local function hive(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	comb(l, k, t, 0.1)
	comb(r, k, t, 0.62)
end

-- a hymn in its own letters. The needle drinks them one by one, and they run to it across the page
local LINES = { { 5, -0.62, 0.8 }, { 2, 0, 0.8 }, { 7, 0.62, 0.8 }, { 3, -0.62, -0.05 }, { 8, 0, -0.05 }, { 1, 0.62, -0.05 }, { 6, -0.62, -0.9 }, { 4, 0, -0.9 }, { 9, 0.62, -0.9 } }
local function drink(p: Ink.Pen, side: number, k: number, t: number)
	local x = (t / 6.4 + (if side == 1 then 0.5 else 0)) % 1
	local gx = side * 1.04 -- the gutter
	for i, one in LINES do
		local born = math.clamp((x * 9 - (i - 1) * 0.42) / 0.9, 0, 1) * k
		local gone = math.clamp((x - 0.55 - i * 0.036) / 0.12, 0, 1)
		if gone <= 0 then
			p:letter(one[1], one[2], one[3], 0.66, if born < 1 then LIME else ACID, born, 1, 0.012, "neon")
		elseif gone < 1 then
			for j = 0, if p.low then 0 else 2 do
				local f = math.clamp(gone * 1.3 - j * 0.14, 0, 1)
				p:oval(one[2] + (gx - one[2]) * f * f, one[3] + (0.6 - one[3]) * f, 0.24 * (1 - 0.6 * f), 0.13, math.deg(math.atan2(0.6 - one[3], gx - one[2])), if j == 0 then LIME else ACID, 1, 0.03, "neon")
			end
		end
	end
end
local function hymn(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	drink(l, 1, k, t)
	drink(r, -1, k, t)
end

-- what it earns, seen from the page side
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	local color = if rank >= 4 then LIME else ACID
	for i, at in { { 0, 0 }, { -0.27, 0.02 }, { -0.12, -0.24 } } do
		if i <= rank then
			p:arc(x + out * (at[1] - 0.06), y + up * (at[2] - 0.04), 0.15, 30, 390, 6, 0.06, color, 1, 1, 0.012, "neon")
		end
	end
end
-- a fly: body, two eyes that shine, and wings too fast to see
local function fly(d: any, cf: CFrame, w: number, t: number, i: number, a: number)
	d:ball(cf, Vector3.new(w * 0.62, w * 0.56, w * 1.1), INK, a, "smooth")
	d:ball(cf * CFrame.new(0, w * 0.06, -w * 0.5), Vector3.new(w * 0.6, w * 0.36, w * 0.34), ACID, a)
	if not d.low then
		local beat = math.sin(t * 47 + i * 3) * 0.7
		for side = -1, 1, 2 do
			d:ball(cf * CFrame.Angles(0, side * 0.5, side * (0.3 + beat)) * CFrame.new(side * w * 0.6, w * 0.16, w * 0.2), Vector3.new(w * 1.1, 0.02, w * 0.5), BONE, 0.55 * a)
		end
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	fly(d, at * CFrame.Angles(0.5 + math.sin(t * 3 + i) * 0.4, math.sin(t * 2.1 + i * 2) * 1.2, math.sin(t * 5 + i) * 0.3), w * 0.62, t, i, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local thorned, lit, winged, crowned = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		shell = "1D2B2B", shellDeep = "0F1617", shellPale = "2F4F4A", sheen = if lit then "3E8274" else "33665C", bone = "CFC3A6", old = "9A8D72", oldDeep = "6E644F",
		acid = if crowned then "B6F03C" elseif lit then "9BE02E" else "6FA82A", acidDeep = if lit then "5E9A1E" else "46701E", lime = "DEFF8A", web = "7FB79A", vein = if crowned then "B6F03C" else "51655A",
		page = "26322B", pageEdge = "131A16", pageLine = "7DB82E",
	})
	s:grain({ shell = "smooth", shellDeep = "smooth", bone = "limestone", old = "limestone" })
	local b = Binding.new(s, { w = 1.72, thick = 0.54, pw = 1.36, ph = 2.0, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 6 })
	local glow: any = { mat = "neon", shadow = false, line = false }
	local glow2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { d = 2, shadow = false }
	local film: any = { mat = "glass", a = 0.45, shadow = false, line = false }

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		-- a wing case: a hard back plate, and over it the shell in rings, the light of the hive between them
		p:poly({ { 0.02, -1.12 }, { 0.7, -1.4 }, { 1.36, -1.2 }, { 1.74, -0.5 }, { 1.8, 0.42 }, { 1.52, 1.12 }, { 0.9, 1.3 }, { 0.02, 1.14 } }, 0.04, 0.1, "shellDeep")
		p:plate(0.36, -0.98, 1.36, 0.96, 0.13, 0.05, "acid", glow)
		-- seven rings, each one slides under the next, and only a thin line of light gets out
		for i, q in { { 1.08, 0.1, 1.56 }, { 0.75, 0.06, 1.72 }, { 0.41, 0.04, 1.78 }, { 0.06, 0.04, 1.78 }, { -0.3, 0.05, 1.74 }, { -0.66, 0.06, 1.6 }, { -1.0, 0.1, 1.34 } } do
			local y, bend = q[1], (i - 4) * -0.045
			p:oval(q[2], y + bend, q[3], y - bend * 0.6 - 0.04, 0.44, 0.15 + 0.012 * i, 0.26, if i % 2 == 1 then "shell" else "shellPale", { mat = "smooth" })
			if i % 2 == 0 then
				p:oval(q[2] + 0.34, y + 0.1 + bend * 0.7, q[3] - 0.3, y + 0.08 - bend * 0.3, 0.07, 0.3 + 0.012 * i, 0.05, "sheen", two)
			end
		end
		-- the seam where it would open to fly
		p:vine({ { 0.1, -1.16, 0.2, 0.1 }, { 0.2, -0.4, 0.34, 0.15 }, { 0.2, 0.5, 0.34, 0.15 }, { 0.1, 1.2, 0.2, 0.1 } }, 3, "old", nil)
		-- the way in: one cell of the comb, and behind it somebody is at home
		local x, y = 1.0, 0.14
		p:disc(x, y, 0.86, 0.35, 0.06, "acid", glow)
		p:arc(x, y, 0.17, 30, 390, 6, 0.06, 0.4, 0.05, "shellDeep", { shadow = false, line = false })
		for i = 1, 6 do
			local a = math.rad(30 + 60 * i)
			p:bar(x + math.cos(a) * 0.17, y + math.sin(a) * 0.17, x + math.cos(a) * 0.47, y + math.sin(a) * 0.47, 0.06, 0.4, 0.05, "shellDeep", { shadow = false, line = false })
		end
		p:arc(x, y, 0.47, 30, 390, 6, 0.13, 0.36, 0.08, "bone", nil)
		for i = 1, 6 do
			local a = math.rad(30 + 60 * i)
			p:spike(x + math.cos(a) * 0.5, y + math.sin(a) * 0.5, x + math.cos(a) * 0.78, y + math.sin(a) * 0.78, 0.2, 0.32, "old", two)
		end
		if thorned then
			-- bone thorns stand along the rim
			for i, q in { { 1.5, 1.06, 1.84, 1.56 }, { 1.06, 1.24, 1.2, 1.74 }, { 1.66, -0.66, 2.1, -0.98 }, { 1.36, -1.12, 1.66, -1.6 }, { 0.84, -1.32, 0.92, -1.86 } } do
				p:spike(q[1], q[2], q[3], q[4], 0.24, 0.06, if i % 2 == 0 then "old" else "bone", if i % 2 == 0 then two else nil, 0.12)
			end
		end
		if lit then
			-- what it has laid along the lower edge glows
			for i, q in { { 0.36, -1.24, 0.24 }, { 0.62, -1.36, 0.3 }, { 1.12, -1.3, 0.26 }, { 1.52, -0.98, 0.22 } } do
				p:dome(q[1], q[2], q[3], 0.02, 0.2, "acid", if i == 2 then glow else glow2)
			end
		end

		-- ───── three legs hold the edge ─────
		for i, y0 in { 0.78, 0.04, -0.7 } do
			local name = F .. i
			local up = if i == 1 then 0.5 elseif i == 2 then 0.12 else -0.42
			s:bone(name, p.bone, { side * 1.6, y0 + side * 0.06, 0.12 })
			local q = Binding.pen(s, name, side)
			q:vine({ { -0.2, 0, 0.08, 0.2 }, { 0.26, up * 0.6, 0.12, 0.2 }, { 0.62, up, 0.02, 0.13 } }, 2, "shell", { mat = "smooth" })
			q:dome(0.62, up, 0.2, -0.07, 0.14, "acid", glow)
			q:spike(0.56, up, 0.92, up + (if up < 0 then -0.26 else 0.3), 0.16, 0, "bone", nil, 0.1)
			s:bone(name .. "b", name, { side * 0.62, up, 0 })
			local w = Binding.pen(s, name .. "b", side)
			w:vine({ { 0, 0, 0, 0.15 }, { -0.16, -up * 0.5 - 0.08, -0.32, 0.12 }, { -0.62, -up - 0.04, -0.46, 0.05 } }, 2, "shellPale", { mat = "smooth" })
			w:spike(-0.5, -up - 0.04, -0.86, -up - 0.12, 0.13, -0.47, "bone", nil, 0.08)
		end

		if winged then
			-- the wings under the case: glass, with veins
			for n = 1, if crowned then 2 else 1 do
				local name = `Wing{F}{n}`
				s:bone(name, p.bone, { side * 1.2, if n == 1 then 0.74 else 0.2, 0.3 + 0.1 * n })
				local w = Binding.pen(s, name, side)
				local tx, ty = if n == 1 then 2.0 else 1.9, if n == 1 then 1.5 else 0.05
				w:oval(0.1, 0.02, tx, ty, if n == 1 then 1.0 else 0.86, 0, 0.05, "web", film)
				w:bar(0, 0, tx * 0.98, ty * 1.02, 0.07, 0.03, 0.05, "vein", if crowned then glow else two)
				for j = -1, 1, 2 do
					local nx, ny = -ty, tx
					local m = math.sqrt(nx * nx + ny * ny)
					nx, ny = nx / m * 0.36 * j, ny / m * 0.36 * j
					w:bar(tx * 0.3, ty * 0.3, tx * 0.62 + nx, ty * 0.62 + ny, 0.05, 0.03, 0.05, "vein", two)
					w:bar(tx * 0.62 + nx, ty * 0.62 + ny, tx * 0.94 + nx * 0.4, ty * 0.94 + ny * 0.4, 0.045, 0.03, 0.05, "vein", if crowned then glow2 else two)
				end
			end
		end
	end)

	-- ───── spine: a body in rings, and the head that reads ─────
	for i, q in { { 1.0, 0.52 }, { 0.6, 0.62 }, { 0.16, 0.68 }, { -0.3, 0.66 }, { -0.74, 0.56 }, { -1.12, 0.42 } } do
		s:ball("Spine", { q[2], 0.56, q[2] * 0.96 }, { 0, q[1], 0.16 }, if i % 2 == 1 then "shell" else "shellPale", { mat = "smooth" })
	end
	s:ball("Spine", { 0.24, 0.7, 0.24 }, { 0, -1.46, 0.14 }, "old")
	s:bone("Head", "Spine", { 0, 1.36, -0.08 })
	s:ball("Head", { 0.74, 0.62, 0.66 }, { 0, 0.08, 0.06 }, "shell", { mat = "smooth" })
	s:ball("Head", { 0.42, 0.5, 0.36 }, { 0, -0.06, -0.24 }, "bone")
	s:mirror(function(k)
		s:ball("Head", { 0.42, 0.52, 0.44 }, { k * 0.34, 0.14, -0.12 }, "acidDeep", { mat = "neon", shadow = false })
		for i, q in { { 0.36, 0.24, -0.3 }, { 0.46, 0.08, -0.28 }, { 0.3, 0.04, -0.32 } } do
			s:ball("Head", { 0.13, 0.13, 0.1 }, { k * q[1], q[2], q[3] }, "lime", if i == 1 then glow else glow2)
		end
		-- jaws, and feelers that never hold still
		s:bone(if k < 0 then "JawL" else "JawR", "Head", { k * 0.14, -0.24, -0.26 })
		local jaw = Binding.pen(s, if k < 0 then "JawL" else "JawR", k)
		jaw:vine({ { 0, 0, 0, 0.13 }, { 0.12, -0.16, -0.08, 0.11 }, { 0.0, -0.36, -0.12, 0.04 } }, 2, "old", nil)
	end)
	for i, k in { -1, 1 } do
		local feel = s:chain(if k < 0 then "FeelL" else "FeelR", "Head", 3, { k * 0.16, 0.36, -0.06 }, { k * 0.13, 0.26, -0.05 })
		for j, bone in feel do
			s:ball(bone, { 0.075 - 0.012 * j, 0.36, 0.075 - 0.012 * j }, { k * 0.065, 0.13, -0.02 }, if j == 3 then "bone" else "shellPale", { rot = { 0, 0, k * -26 }, shadow = false })
		end
		s:ball(feel[3], { 0.13, 0.13, 0.13 }, { k * 0.14, 0.28, -0.05 }, "acid", if i == 1 then glow else glow2)
		s:sway(feel, { stiff = 60, damp = 5, wind = 7 })
	end
	-- the needle, down to the page
	s:bone("Needle", "Head", { 0, -0.26, -0.34 })
	s:cyl("Needle", 0.1, 0.62, { 0, -0.24, 0 }, "old")
	s:cyl("Needle", 0.05, 0.3, { 0, -0.62, 0 }, "acid", glow)
	if crowned then
		-- the crown it was promised
		for i = -2, 2 do
			Binding.pen(s, "Head", 1):spike(i * 0.17, 0.36 - 0.03 * math.abs(i), i * 0.3, 0.96 - 0.12 * math.abs(i), 0.17, 0.16, if i % 2 == 0 then "bone" else "acid", if i % 2 == 0 then nil else glow, 0.1)
		end
	end

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z what is thrown: 1 the swarm, 2 the legs. 9 the book is still a swarm
	-- g: the legs, 0 hold the edge, 1 clench, below 0 let go. nod: the head. w: wings, 0 folded, 1 spread
	local function bug(o: any, g: number, nod: number?, w: number?): any
		for i = 1, 3 do
			local lift = if i == 1 then 1 elseif i == 2 then 0.5 else -0.7
			for k, F in { "F", "B" } do
				local side = if k == 1 then 1 else -1
				o[F .. i] = { 0, side * g * (if g < 0 then 34 else 9), side * g * (if g < 0 then -30 else 8) * lift }
				o[F .. i .. "b"] = { 0, side * g * (if g < 0 then -46 else 12), 0 }
			end
		end
		o.Head = b:mid(o.open, { -(nod or 0), 0, 0 })
		if winged then
			local spread = w or 0.42
			for n = 1, if crowned then 2 else 1 do
				local a = (1 - spread) * (if n == 1 then 84 else 52)
				o["WingF" .. n] = { 0, 10 * spread, -a }
				o["WingB" .. n] = { 0, -10 * spread, a }
			end
		end
		return o
	end
	local function alive(more: { { any } }, buzz: number): { { any } }
		if winged then
			for n = 1, if crowned then 2 else 1 do
				table.insert(more, { "WingF" .. n, "ry", buzz, if buzz > 6 then 0.075 else 1.5, n * 0.3 })
				table.insert(more, { "WingB" .. n, "ry", -buzz, if buzz > 6 then 0.075 else 1.5, n * 0.3 })
			end
		end
		table.insert(more, { "JawL", "rz", 9, 0.75 })
		table.insert(more, { "JawR", "rz", -9, 0.75 })
		return more
	end

	-- it drinks, wipes its mouth, rubs its hands, listens
	local quiet: { any } = {
		{ 0, bug({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 4) }, { 0.5, bug({ open = 1.02, pitch = 12, spark = { 0, 0, 0 } }, 0.2, -10), e = "smooth" }, { 0.8, bug({ open = 1, pitch = 12, spark = { 0.1, 0, 0 } }, 0.3, 24), e = "in" },
	}
	for i = 0, 3 do
		table.insert(quiet, { 1.0 + i * 0.3, { Head = { -20, 0, 0 }, spark = { 0.2 + 0.1 * i, 0, 0 } } })
		table.insert(quiet, { 1.15 + i * 0.3, { Head = { -26, 0, 0 }, spark = { 0.34 + 0.1 * i, 0, 0 } } })
	end
	table.insert(quiet, { 2.5, bug({ open = 1.03, pitch = 9, spark = { 0.5, 0, 0 } }, 0, -14), e = "back" })
	table.insert(quiet, { 2.9, bug({ open = 1, pitch = 11, roll = 1.5, spark = { 0.2, 0, 0 } }, 0, 6), e = "smooth" })
	for i = 0, 6 do
		-- the front legs, one over the other
		local a = if i % 2 == 0 then 1 else -1
		table.insert(quiet, { 3.1 + i * 0.13, { F1 = { a * 9, -26 + a * 5, -24 }, B1 = { a * -9, 26 + a * 5, 24 }, F1b = { 0, 34, 0 }, B1b = { 0, -34, 0 }, Head = { -8, a * 5, 0 } } })
	end
	table.insert(quiet, { 4.3, bug({ open = 1.02, pitch = 11, roll = 0, spark = { 0, 0, 0 } }, 0, 0), e = "smooth" })
	table.insert(quiet, { 4.7, { Head = { -4, 34, -9 } }, e = "out" })
	table.insert(quiet, { 5.0, { Head = { -4, 34, -9 } } })
	table.insert(quiet, { 5.16, { Head = { -4, -30, 8 } }, e = "smooth" })
	table.insert(quiet, { 5.5, { Head = { -4, -30, 8 } } })
	table.insert(quiet, { 6, bug({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 4), e = "smooth" })
	b:film("idle", { length = 6, loop = true, cues = { { 0.95, "drip" }, { 1.55, "drip" }, { 3.1, "buzz" } }, waves = b:flutter(2.2, 1.5, alive({ { "Book", "y", 0.1, 3 }, { "Book", "ry", 3, 6, 0.1 }, { "Book", "rz", 1.6, 3, 0.3 } }, 4)) }, Ink.turning(b, 6, quiet, { { 2.1, 1, 0.8 }, { 4.6, 1, 0.8 } }))
	-- shut it is a beetle asleep. One leg is dreaming
	b:film("rest", { length = 4.5, loop = true, waves = alive({ { "Book", "y", 0.07, 4.5 }, { "Book", "ry", 6, 4.5 } }, 1.5) }, {
		{ 0, bug({ open = 0, spark = { 0, 0, 0 } }, 0.8, 16, 0) }, { 2.2, bug({ open = 0, spark = { 0, 0, 0 } }, 0.8, 18, 0) }, { 2.3, { F2 = { 0, -20, 18 }, B1 = { 0, 12, 14 } }, e = "out" }, { 2.42, bug({ open = 0.02 }, 0.8, 10, 0.05), e = "in" }, { 2.54, { F2 = { 0, -16, 14 } } }, { 2.7, bug({ open = 0, spark = { 0.3, 0, 0 } }, 0.9, 4, 0.1), e = "smooth" }, { 3.4, bug({ open = 0, spark = { 0, 0, 0 } }, 0.8, 16, 0), e = "smooth" }, { 4.5, bug({ open = 0 }, 0.8, 16, 0) },
	})
	-- first there is only a swarm, then it remembers that it is a book
	b:film("appear", { length = 1.35, fade = 0, waves = alive({}, 9) }, {
		{ 0, bug({ open = 0, y = 2.6, yaw = 220, roll = 16, z = 0.6, spark = { 1.4, 0, 9 } }, -0.9, 0, 1) }, { 0.45, bug({ open = 0, y = 0.7, yaw = 40, roll = -8, spark = { 2, 0.5, 9 } }, -0.7, 10, 1), e = "smooth" }, { 0.66, bug({ open = 0, y = -0.16, yaw = 0, roll = 0, spark = { 2.4, 0.9, 9 } }, 1, 24, 0.5), e = "in" },
		{ 0.8, bug({ open = 0.06, y = 0, roll = 4, spark = { 2.2, 0.98, 9 } }, 0.8, 10, 0.3) }, { 1.0, bug({ open = 1.3, y = 0.16, pitch = 2, spark = { 2.6, 0.1, 0 } }, -0.8, -16, 1), e = "back" }, { 1.35, bug({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 4), e = "smooth" },
	})
	-- it spits
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, bug({ open = 1, pitch = 11 }, 0, 4) }, { 0.09, bug({ open = 1.16, pitch = 20, z = 0.14, spark = { 0.5, 0, 0 } }, 0.7, -30, 0.7), e = "out" }, { 0.18, bug({ open = 0.86, pitch = -6, z = -0.34, spark = { 1.5, 0.05, 0 } }, -0.2, 34, 0.2), e = "in" }, { 0.28, bug({ open = 1.05, pitch = 6, z = -0.12, spark = { 0.9, 0.4, 0 } }, 0.2, 10, 0.5), e = "out" }, { 0.42, bug({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 4), e = "smooth" },
	})
	-- the pages empty themselves: every word flies out
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05, waves = alive({}, 12) }, {
		{ 0, bug({ open = 1, pitch = 11 }, 0, 4) }, { 0.24, bug({ open = 0.62, pitch = 24, y = 0.16, z = 0.34, spark = { 1.2, 0, 1 } }, 1, 22, 1), e = "out" }, { 0.4, bug({ open = 1.38, pitch = -10, y = 0.1, z = -0.4, spark = { 2.4, 0.05, 1 } }, -0.9, -24, 1), e = "in" }, { 0.7, bug({ open = 1.3, pitch = -5, z = -0.3, spark = { 1.8, 0.7, 1 } }, -0.7, -12, 1) }, { 1, bug({ open = 1, pitch = 11, spark = { 0, 1, 1 } }, 0, 4), e = "smooth" },
	})
	-- it rears up and strikes with all six
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06, waves = alive({}, 9) }, {
		{ 0, bug({ open = 1, pitch = 11 }, 0, 4) }, { 0.28, bug({ open = 1.34, pitch = 30, y = 0.5, z = 0.36, spark = { 1.4, 0, 2 } }, -1.2, -26, 1), e = "out" }, { 0.45, bug({ open = 0.7, pitch = -22, y = -0.1, z = -0.66, spark = { 2.6, 0.3, 2 } }, 1.5, 34, 0.4), e = "in" }, { 0.6, bug({ open = 0.84, pitch = -14, y = 0, z = -0.5, spark = { 2, 0.5, 2 } }, 0.4, 14, 0.6) }, { 0.95, bug({ open = 1.12, pitch = 5, spark = { 0.8, 1, 2 } }, -0.4, -10, 0.8), e = "smooth" }, { 1.4, bug({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 4), e = "smooth" },
	})
	-- it shuts, it is a beetle again, it hums, it cannot hold them any longer
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5, waves = alive({}, 14) }, {
		{ 0, bug({ open = 1, pitch = 11 }, 0, 4) }, { 0.22, bug({ open = 1.2, pitch = 15, y = 0.12, spark = { 0.6, 0, 0 } }, -0.8, -24, 1), e = "out" }, { 0.46, bug({ open = 0, y = -0.1, pitch = 0, spark = { 1.2, 0, 0 } }, 1.2, 26, 0), e = "in" },
		{ 0.62, bug({ open = 0.04, y = -0.04, roll = 4, spark = { 1.5, 0, 0 } }, 0.9, 20, 0.4) }, { 0.78, bug({ open = 0, y = 0.04, roll = -5, spark = { 1.8, 0, 0 } }, 1.2, 26, 0.2) }, { 0.94, bug({ open = 0.07, y = 0.12, roll = 6, spark = { 2.1, 0, 0 } }, 0.8, 16, 0.7) }, { 1.1, bug({ open = 0, y = 0.24, roll = -7, spark = { 2.4, 0, 0 } }, 1.2, 28, 0.4) },
		{ 1.3, bug({ open = 0.05, y = 0.46, roll = 0, z = 0.2, spark = { 2.8, 0, 0 } }, 1.3, 30, 1), e = "smooth" }, { 1.5, bug({ open = 1.44, y = 0.62, z = -0.3, pitch = -12, spark = { 3.6, 0.05, 0 } }, -1.3, -34, 1), e = "back" }, { 1.95, bug({ open = 1.3, y = 0.55, pitch = -5, spark = { 3.2, 0.6, 0 } }, -0.9, -18, 1) }, { 2.5, bug({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 4), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1, waves = alive({}, 10) }, {
		{ 0, bug({ open = 1, pitch = 11 }, 0, 4) }, { 0.3, bug({ open = 0.2, y = -0.4, pitch = 14, spark = { 0.9, 0, 0 } }, 1.2, 26, 0.2), e = "in" }, { 0.5, bug({ open = 0.28, y = -0.34, roll = 4, spark = { 1.5, 0, 0 } }, 0.9, 18, 0.6) }, { 0.66, bug({ open = 0.2, y = -0.3, roll = -4, spark = { 1.9, 0, 0 } }, 1.2, 26, 0.4) },
		{ 0.94, bug({ open = 1.42, y = 1.0, pitch = -8, spark = { 3, 0.1, 0 } }, -1.3, -30, 1), e = "back" }, { 1.5, bug({ open = 1.24, y = 1.1, pitch = -2, spark = { 2.8, 0.8, 0 } }, -0.8, -12, 1), e = "smooth" }, { 2.5, bug({ open = 1.32, y = 1.2, pitch = -4, spark = { 3, 1, 0 } }, -1, -18, 1), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, bug({ open = 1, pitch = 11 }, 0, 4) }, { 0.18, bug({ open = 1.2, y = 0.1, pitch = 14 }, -0.8, -16, 1), e = "out" }, { 0.38, bug({ open = 0, y = -0.06, pitch = 0, spark = { 1, 0, 0 } }, 1.2, 22, 0.2), e = "in" }, { 0.5, bug({ open = 0.05, y = 0.02, roll = 3, spark = { 0.4, 0, 0 } }, 0.7, 12, 0.1), e = "out" }, { 0.7, bug({ open = 0 }, 0.8, 16, 0), e = "in" },
	})

	-- ───── aura: they never land, not all of them ─────
	local main, light = ACID, LIME
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { shapes, hive, hymn }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = DEEP })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		-- the swarm around it: far out and lazy at rest, close and fast when it is angry. While it arrives, it is all there is
		local coming = throw > 8
		local n = if d.low then 5 else 7 + rank + (if coming or heat > 2 then 8 else 0)
		for i = 1, n do
			local own = Ease.rand(i * 3.7)
			local speed = (1.1 + 0.7 * own) * (1 + 0.5 * hot)
			local a = i * 2.4 + t * speed * (if i % 2 == 0 then 1 else -1)
			local far = (2.1 + 0.7 * math.sin(t * 1.3 + i * 2)) * (1 - 0.12 * hot)
			if coming then
				far += (1 - ring) * 4.4
			elseif heat > 1 and ring > 0.02 and ring < 0.98 and throw < 0.5 then
				far += 3.6 * Ease.outCubic(ring) * own
			end
			local up = math.sin(t * (1.7 + own) + i * 1.9) * 1.5
			local at = spine * CFrame.new(math.cos(a) * far, up, math.sin(a) * far * 0.6 - 0.2)
			fly(d, CFrame.new(at.Position) * CFrame.Angles(0, -a + (if i % 2 == 0 then 0 else math.pi), math.sin(t * 9 + i) * 0.4), 0.2 + 0.1 * own, t, i, power)
		end
		-- a drop falls from the needle, and the page takes it
		if open > 0.7 and not d.low then
			local tip = c.bone("Needle") * CFrame.new(0, -0.8, 0)
			local x = (t * 0.8) % 1
			d:ball(tip.Position - spine.UpVector * (x * x * 1.3) - spine.LookVector * -0.04, Vector3.new(0.09, 0.13 + 0.08 * x, 0.09), light, (1 - x) * power)
			d:ball(tip.Position, Vector3.one * (0.08 + 0.09 * x), main, power)
		end
		-- the comb behind the shell shines through while it is shut
		if open < 0.3 and heat > 0.7 then
			for i = 1, if d.low then 2 else 7 do
				local a = i * 0.9 + 0.4
				local long = (0.5 + 0.5 * Ease.rand(i * 4.1 + math.floor(t * 13))) * hot * 0.7
				local mid = spine * CFrame.new(0, math.sin(a) * 0.9, -0.86 + math.cos(a) * 0.86)
				d:beam(mid.Position, (mid * CFrame.new(0, math.sin(a) * long, math.cos(a) * long)).Position, 0.11, light, power)
			end
		end
		if throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- the swarm goes out in one long rope
			local many = if d.low then 8 else 20
			for i = 0, many - 1 do
				local f = ring * 1.5 - i / many * 0.6
				if f > 0 and f < 1 then
					local w = math.sin(f * 9 + i * 1.3) * (0.3 + 0.7 * f)
					local at = spine * CFrame.new(w, 0.2 + math.cos(f * 7 + i * 2.1) * 0.6 * f, -0.6 - f * 6.4)
					fly(d, at, 0.34, t, i, power * math.min(1, (1 - f) * 4))
				end
			end
			d:ball(spine * CFrame.new(0, 0.1, -0.7), Vector3.new(1.5, 1.3, 0.4) * (1 - ring), main, (1 - ring) * 0.8 * power)
		elseif throw > 1.6 and throw < 2.4 and ring < 0.98 then
			-- six legs that are not on the book: they come down in front of it
			local down = Ease.inCubic(math.clamp(ring / 0.3, 0, 1))
			local fade = 1 - math.clamp((ring - 0.55) / 0.42, 0, 1)
			for i = 1, 6 do
				local side = if i <= 3 then 1 else -1
				local k = (i - 1) % 3
				local root = spine * CFrame.new(side * (1.0 + 0.3 * k), 0.8 - 0.5 * k, 0.4)
				local knee = spine * CFrame.new(side * (2.7 + 0.5 * k), 2.3 - 0.7 * k + (1 - down) * 0.9, -1.0 - 0.5 * k)
				local tip = spine * CFrame.new(side * (0.5 + 0.55 * k) * (1.7 - 0.7 * down), (1 - down) * 2.4 - 1.0, -2.6 - 0.7 * k)
				d:beam(root.Position, knee.Position, 0.24, INK, 0.95 * fade * power, "smooth")
				d:beam(knee.Position, tip.Position, 0.18, SHEEN, fade * power, "smooth")
				d:ball(knee.Position, 0.36, main, fade * power)
				d:beam(knee.Position:Lerp(tip.Position, 0.62), tip.Position, 0.1, light, fade * power)
				if down >= 1 and not d.low then
					d:ring(CFrame.new(tip.Position), 0.3 + ring * 1.1, 0.12 * fade, main, fade * power)
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- what it was before it was a book: two great eyes of a hundred cells open behind it
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			for side = -1, 1, 2 do
				local eye = spine * CFrame.new(side * 2.1, 1.7, 1.7) * CFrame.Angles(0, side * -0.3, side * -0.36)
				d:ball(eye, Vector3.new(2.3, 3.0 * k, 0.6), INK, 0.94 * power, "smooth")
				for ringNo = 0, if d.low then 1 else 2 do
					local cells = if ringNo == 0 then 1 else 6 * ringNo
					for i = 1, cells do
						local a = i / cells * 2 * math.pi + ringNo * 0.5
						local spot = eye * CFrame.new(math.cos(a) * 0.36 * ringNo, math.sin(a) * 0.48 * ringNo * k, -0.32 + 0.05 * ringNo)
						local wink = 0.6 + 0.4 * math.sin(t * 9 + i * 1.7 + ringNo * 2)
						d:ball(spot, Vector3.new(0.3, 0.38 * k, 0.12), if wink > 0.85 then light else main, wink * k * power)
					end
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.3, main, light)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 1.5), 2.9, t * 0.6, math.clamp((heat - 1.9) / 1.1, 0, 1), DEEP, main, 6)
		Binding.glow(d, c, main, heat + 0.2, power * (0.9 + 0.1 * math.sin(t * 17)))
	end)
end
