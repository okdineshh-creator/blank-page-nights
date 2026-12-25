--!strict
-- Flyleaf: the book of Quillflock. Its covers are wings and its bookmark is the skull of the raven that used to own it. Count the
-- pages in the evening and again in the morning: some of them come home late.
-- Habit: it preens a wing, shakes itself out, looks at the reader with its head on one side and clacks its beak twice.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Dark = require(script.Parent.Shared.Dark)
local Ease = Kit.Ease
local rand, lerp, smooth = Ease.rand, Ease.lerp, Ease.smooth
local INK, SLATE, SOFT, PALE, LINE = Dark.INK, Dark.SLATE, Dark.SOFT, Dark.PALE, Dark.LINE

-- ───── what the pages show ─────
-- a bird far away: two wings and a body
local function speck(p: Ink.Pen, x: number, y: number, size: number, beat: number, tilt: number, color: Color3, lift: number, mat: string?)
	if math.abs(x) > 1.16 or math.abs(y) > 1.44 or size < 0.05 then
		return
	end
	local up = 24 + 34 * math.sin(beat)
	for side = -1, 1, 2 do
		local a = math.rad(tilt + (if side > 0 then up else 180 - up))
		p:petal(x + math.cos(a) * size * 0.4, y + math.sin(a) * size * 0.4, size * 0.9, size * 0.28, math.deg(a), color, 1, lift, mat)
	end
	if not p.low then
		p:petal(x, y, size * 0.66, size * 0.24, tilt, color, 1, lift, mat)
	end
end
-- a feather, black with a white edge
local function quill(p: Ink.Pen, x: number, y: number, long: number, a: number, lift: number)
	if math.abs(x) < 1.2 and math.abs(y) < 1.5 then
		p:petal(x, y, long, long * 0.32, a, LINE, 1, lift, "neon")
		p:petal(x, y, long * 0.78, long * 0.17, a, INK, 1, lift + 0.014)
	end
end
-- a raven that sits, black before a bright moon. way: 1 looks right
local function raven(p: Ink.Pen, x: number, y: number, s: number, way: number, beak: number, nod: number, lift: number)
	p:petal(x - way * 0.42 * s, y - 0.62 * s, 1.0 * s, 0.3 * s, if way > 0 then 52 else 128, INK, 1, lift)
	p:oval(x, y - 0.06 * s, 0.66 * s, 1.02 * s, -30 * way, INK, 1, lift)
	local hx, hy = x + way * (0.26 + nod * 0.05) * s, y + (0.5 - nod * 0.1) * s
	p:oval(hx, hy, 0.46 * s, 0.44 * s, 0, INK, 1, lift)
	for i, side in { 1, -1 } do
		local a = (if way > 0 then -10 else 190) + way * side * beak * 16 - way * nod * 20
		local r = math.rad(a)
		p:petal(hx + math.cos(r) * 0.34 * s, hy + math.sin(r) * 0.34 * s, 0.56 * s, (if i == 1 then 0.19 else 0.13) * s, a, INK, 1, lift)
	end
	p:oval(hx + way * 0.06 * s, hy + 0.06 * s, 0.1 * s, 0.1 * s, 0, LINE, 1, lift + 0.016, "neon")
	p:petal(x - way * 0.12 * s, y - 0.16 * s, 0.84 * s, 0.3 * s, if way > 0 then 58 else 122, SLATE, 1, lift + 0.014)
	p:petal(x - way * 0.2 * s, y - 0.3 * s, 0.62 * s, 0.1 * s, if way > 0 then 58 else 122, SOFT, 1, lift + 0.026, "smooth")
	for i = 0, 1 do
		p:line(x + (i * 0.2 - 0.06) * s, y - 0.5 * s, x + (i * 0.2 - 0.02) * s, y - 0.76 * s, 0.07 * s, INK, 1, lift)
	end
end

-- it is written down, and then it flies away
local function letters(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local s = t % 7
	local round = math.floor(t / 7)
	local rows = if l.low then 4 else 5
	for n, p in { l, r } do
		for i = 0, rows - 1 do
			local y = 1.12 - i * (2.24 / (rows - 1))
			local x, j = -0.95, 0
			while x < 0.78 do
				j += 1
				local long = 0.34 + 0.34 * rand(round * 5 + n * 17 + i * 3.1 + j * 1.7)
				local to = math.min(x + long, 0.95)
				local born = 0.2 + i * 0.22 + j * 0.12 + (n - 1) * 0.35
				local go = math.clamp((s - born) / 0.18, 0, 1)
				local off = s - (2.6 + 1.7 * rand(n * 3.3 + i * 7.7 + j * 2.9 + round))
				local mx = (x + to) / 2
				if off < 0 then
					if go > 0 then
						p:line(x, y, lerp(x, to, go), y, 0.13, LINE, k, 0.012, "neon")
					end
				elseif off < 2.4 then
					-- first it folds in the middle, then it is a bird
					local f = off * off * 0.55
					local beat = off * 13 + i
					speck(p, mx + f * 0.7 + 0.12 * math.sin(off * 5 + j), y + f * 0.9, 0.42 + 0.1 * off, if off < 0.2 then -1.2 else beat, 20, LINE, 0.03 + off * 0.03, "neon")
				end
				x = to + 0.15
			end
		end
	end
end

-- two moons, one raven. It goes from one to the other as a storm of feathers
local function moons(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7) % 1
	-- where it is: on the left, in the air, on the right, in the air
	local here = if x < 0.4 then 1 elseif x < 0.5 or x >= 0.9 then 0 else 2
	local since = if x < 0.4 then x else x - 0.5
	for n, p in { l, r } do
		local mx, my = if n == 1 then -0.02 else 0.04, 0.3
		p:oval(mx, my, 1.86 * k, 1.86 * k, 0, LINE, 1, 0.01, "neon")
		p:oval(mx, my, 1.72 * k, 1.72 * k, 0, PALE, 1, 0.022)
		for _, q in { { -0.4, 0.36, 0.3 }, { 0.5, 0.1, 0.2 }, { 0.1, 0.62, 0.17 } } do
			p:oval(mx + q[1] * k, my + q[2] * k, q[3], q[3], 0, SOFT, k, 0.034)
		end
		-- a bare branch
		local way = if n == 1 then 1 else -1
		Dark.limb(p, { { -way * 1.14, -0.98 }, { -way * 0.4, -0.66 }, { way * 0.3, -0.7 }, { way * 0.98, -0.42 } }, 0.17, k, 0.046, 0.08)
		p:trace({ { way * 0.2, -0.7 }, { way * 0.5, -1.0 }, { way * 0.86, -1.08 } }, 0.08, LINE, k, 1, 0.05, "neon")
		if here == n then
			local grown = Ease.back(math.clamp(since / 0.05, 0, 1))
			local caw = if since > 0.2 and since < 0.34 then math.abs(math.sin((since - 0.2) * 60)) else 0
			local nod = if since > 0.1 and since < 0.2 then math.sin((since - 0.1) * 10 * math.pi) else 0
			raven(p, -way * 0.12, 0.14, 1.06 * grown * k, way, caw, nod, 0.075)
			if caw > 0.3 then
				for i = 1, 2 do
					p:arc(way * 0.62, 0.58, 0.2 + i * 0.16, if way > 0 then -36 else 144, if way > 0 then 36 else 216, 3, 0.06, INK, 1, 1, 0.075)
				end
			end
		end
	end
	-- the feathers cross the fold of the book
	local storm = if x >= 0.4 and x < 0.56 then (x - 0.4) / 0.16 elseif x >= 0.9 then (x - 0.9) / 0.16 elseif x < 0.06 then (x + 0.1) / 0.16 else -1
	if storm >= 0 then
		local back = x >= 0.9 or x < 0.06
		for i = 1, if l.low then 5 else 11 do
			local f = math.clamp(storm * 1.5 - rand(i * 2.3) * 0.5, 0, 1)
			if f > 0 and f < 1 then
				local wide = lerp(-1.2, 1.2, smooth(f)) * (if back then -1 else 1)
				local p = if wide < 0 then l else r
				local px = if wide < 0 then wide * 1.9 + 1.2 else wide * 1.9 - 1.2
				local py = 0.1 + 0.9 * math.sin(f * math.pi) * (rand(i * 5.1) - 0.3) + 0.3 * math.sin(f * 9 + i)
				quill(p, px, py, 0.46, i * 40 + f * 500, 0.1)
			end
		end
	end
end

-- the old one looks over the edge of the page. On the other page the young ones sit on their wire
local function wire(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7) % 1
	local call = if x > 0.4 and x < 0.62 then math.abs(math.sin((x - 0.4) / 0.22 * math.pi * 3)) else 0
	local lean = 0.12 * smooth(math.clamp((x - 0.3) / 0.1, 0, 1)) * (1 - smooth(math.clamp((x - 0.7) / 0.1, 0, 1)))
	local hx, hy = -0.44 + lean, 0.24 + 0.03 * math.sin(t * 2)
	-- the ruff
	for i = 1, if l.low then 4 else 7 do
		local a = math.rad(-46 - i * 17)
		local ex, ey = math.cos(a), math.sin(a)
		local sx, sy = hx + ex * 0.56, hy + ey * 0.56
		l:petal(sx + ex * 0.3, sy + ey * 0.3, 0.92 * k, 0.36, math.deg(a), LINE, 1, 0.012, "neon")
		l:petal(sx + ex * 0.28, sy + ey * 0.28, 0.76 * k, 0.24, math.deg(a), INK, 1, 0.024)
	end
	-- beak, upper and lower
	for i, side in { -1, 1 } do
		local a = math.rad(-7 + side * (4 + call * 13))
		local long = if side > 0 then 1.42 else 1.14
		local wide = if side > 0 then 0.46 else 0.3
		local bx, by = hx + 0.36 + math.cos(a) * long * 0.4, hy + side * 0.1 - 0.02 + math.sin(a) * long * 0.4
		l:petal(bx, by, long * k, wide, math.deg(a), LINE, 1, 0.03 + i * 0.004, "neon")
		l:petal(bx - 0.03, by, (long - 0.16) * k, wide - 0.13, math.deg(a), INK, 1, 0.042 + i * 0.004)
	end
	l:petal(hx + 0.66, hy + 0.17, 0.24, 0.07, -10, SOFT, k, 0.06, "smooth")
	Dark.blot(l, hx, hy, 1.08 * k, 1.06 * k, 0, 0.056, 0.11)
	-- one eye. It looks at the wire, and then at you
	local blink = if (t % 3.1) < 0.14 then 0.1 else 1
	local look = if x > 0.72 and x < 0.95 then 0 else 1
	l:oval(hx + 0.16, hy + 0.12, 0.42, 0.4 * blink, 0, LINE, k, 0.086, "neon")
	if blink == 1 then
		l:oval(hx + 0.16 + 0.08 * look, hy + 0.12, 0.19, 0.21, 0, INK, k, 0.1)
	end
	l:line(hx - 0.1, hy + 0.42, hx + 0.42, hy + 0.27, 0.1, INK, k, 0.104)
	-- the wire
	local function sag(px: number): number
		return 0.02 + 0.16 * px * px + 0.03 * math.sin(t * 2.4)
	end
	r:trace({ { -1.12, sag(-1.12) }, { -0.5, sag(-0.5) }, { 0, sag(0) }, { 0.5, sag(0.5) }, { 1.12, sag(1.12) } }, 0.06, LINE, k, 1, 0.012, "neon")
	r:line(0.94, sag(0.94) + 0.34, 0.86, -1.44, 0.13, SOFT, k, 0.01, "smooth")
	for i = 0, if r.low then 2 else 4 do
		local home = -0.84 + i * 0.38
		local off = math.clamp((x - 0.43 - i * 0.034) / 0.16, 0, 1)
		local back = math.clamp((x - 0.84 - i * 0.022) / 0.06, 0, 1)
		if off <= 0 or back >= 1 then
			local hop = math.max(0, math.sin(t * 2.1 + i * 2.6) - 0.86) * 0.5
			local y = sag(home) + 0.2 + hop
			r:petal(home - 0.1, y - 0.18, 0.36 * k, 0.1, 58, LINE, 1, 0.014, "neon")
			r:oval(home, y, 0.25 * k, 0.36 * k, -16, LINE, 1, 0.018, "neon")
			r:oval(home + 0.06, y + 0.19, 0.2 * k, 0.19 * k, 0, LINE, 1, 0.018, "neon")
			r:petal(home + (if i % 2 == 0 then 0.19 else -0.06), y + 0.18, 0.17 * k, 0.07, 0, LINE, 1, 0.018, "neon")
		elseif off < 1 then
			speck(r, home + off * (0.5 + 0.24 * i), sag(home) + 0.2 + off * off * 1.7, 0.5, t * 17 + i, 24, LINE, 0.05, "neon")
		elseif back > 0 then
			speck(r, home + (1 - back) * 0.7, sag(home) + 0.2 + (1 - back) * 1.3, 0.46, t * 17 + i, -16, LINE, 0.05, "neon")
		end
	end
	if call > 0.4 then
		for i = 1, 2 do
			r:arc(-1.3, 0.24, 0.34 + i * 0.22 + 0.1 * call, -34, 34, 3, 0.07, SOFT, 1, 1, 0.03, "smooth")
		end
	end
end

-- what it earns, seen from the page side: feathers in the corners
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	for i = 1, math.min(rank + 1, 4) do
		local a = math.rad((if up > 0 then -90 else 90) + out * up * -1 * (i - 1) * 27 * -1)
		local long = 0.52 - 0.05 * i
		local cx, cy = x + out * 0.06, y + up * 0.1
		p:petal(cx + math.cos(a) * long * 0.5, cy + math.sin(a) * long * 0.5, long, 0.17, math.deg(a), LINE, 1, 0.05, "neon")
		p:petal(cx + math.cos(a) * long * 0.48, cy + math.sin(a) * long * 0.48, long * 0.76, 0.08, math.deg(a), INK, 1, 0.062)
	end
end
-- a feather in the air
local function plume(d: any, cf: CFrame, long: number, a: number, white: boolean?)
	d:ball(cf, Vector3.new(long * 0.3, long, long * 0.05), LINE, a, "neon")
	if not white then
		d:ball(cf, Vector3.new(long * 0.2, long * 0.86, long * 0.09), INK, a)
	end
	d:post(cf * CFrame.new(0, -long * 0.58, 0), long * 0.05, long * 0.28, SOFT, a, "smooth")
end
-- a raven in the air. It flies along -z of cf
local function bird(d: any, cf: CFrame, size: number, beat: number, a: number)
	local up = 0.2 + math.sin(beat) * 0.7
	for side = -1, 1, 2 do
		local wing = cf * CFrame.Angles(0, 0, side * up) * CFrame.new(side * size * 0.44, 0, size * 0.04) * CFrame.Angles(0, side * -0.25, 0)
		d:ball(wing, Vector3.new(size * 0.98, size * 0.06, size * 0.42), LINE, a, "neon")
		d:ball(wing, Vector3.new(size * 0.86, size * 0.1, size * 0.32), INK, a)
	end
	d:ball(cf, Vector3.new(size * 0.24, size * 0.2, size * 0.8), INK, a)
	if not d.low then
		d:ball(cf * CFrame.new(0, 0, -size * 0.46), Vector3.new(size * 0.1, size * 0.09, size * 0.3), PALE, a, "smooth")
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	plume(d, at * CFrame.Angles(0.3, 0.6 * math.sin(t + i), 0.5 * math.sin(t * 1.3 + i * 2)), w * 0.95, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local ruffed, clawed, vast, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette(Dark.tones)
	s:grain({ white = "smooth", pale = "smooth", steel = "metal", coal = "leather" })
	local b = Binding.new(s, { w = 1.42, thick = 0.5, pw = 1.36, ph = 2.05, lean = 15, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 2.4 })
	local edge, edge2 = Dark.edge, Dark.edge2
	local flat: any = { shadow = false }
	local two: any = { d = 2, shadow = false }

	-- a feather on a wing, from its root to its tip
	local function feather(p: Binding.Pen, x0: number, y0: number, a: number, long: number, wide: number, z: number, fill: string, o: any?)
		local x1, y1 = x0 + math.cos(a) * long, y0 + math.sin(a) * long
		Dark.leaf(p, x0, y0, x1, y1, wide, z, fill, o, 0.04)
		p:bar(lerp(x0, x1, 0.2), lerp(y0, y1, 0.2), lerp(x0, x1, 0.9), lerp(y0, y1, 0.9), 0.025, z + 0.07, 0.02, "steel", { d = 3, shadow = false, mat = "smooth" })
	end
	b:both(function(p, side)
		p:plate(0.03, -1.12, 1.42, 1.12, 0.1, 0.14, "black")
		Dark.rim(p, { { 0.03, 1.12 }, { 1.42, 1.12 }, { 1.42, -1.12 }, { 0.03, -1.12 } }, 0.1, 0.16, { [4] = true }, 0.045)
		-- the outside is covered with feathers that lie like slates
		for row = 0, 2 do
			for i = 0, 2 do
				if row == 1 or i < 2 or rank >= 1 then
					local x = 0.3 + i * 0.44 + (row % 2) * 0.16
					local y = 0.98 - row * 0.6
					p:oval(x, y, x + 0.1, y - 0.78, 0.42, 0.2 + (2 - row) * 0.045, 0.09, if (row + i) % 2 == 0 then "slate" else "coal", if i == 1 then flat else two)
				end
			end
		end
		-- the wing: hand and arm
		local wing = if side == 1 then "WingF" else "WingB"
		local hand = if side == 1 then "HandF" else "HandB"
		s:bone(wing, p.bone, { side * 1.36, 0.5, 0.16 })
		s:bone(hand, wing, { side * 0.36, 0.3, 0.02 })
		local w = Binding.pen(s, wing, side)
		local h = Binding.pen(s, hand, side)
		for i = 1, 4 do
			local a = math.rad(-86 + i * 13)
			feather(w, -0.14 + i * 0.1, -0.1 + i * 0.05, a, 1.5 - i * 0.02, 0.36, 0.03 * (4 - i), if i % 2 == 0 then "coal" else "black", if i % 2 == 0 then nil else flat)
		end
		local far = if vast then 2.1 else 1.5
		for i = 1, if vast then 6 else 4 do
			local a = math.rad(-44 + i * (if vast then 20 else 22))
			feather(h, 0.02, 0, a, far - math.abs(i - 3) * 0.12, 0.34, 0.03 * i, if i % 2 == 0 then "black" else "coal", if i % 2 == 0 then nil else flat)
		end
		h:oval(-0.42, -0.34, 0.22, 0.14, 0.28, 0.2, 0.2, "slate")
		if awake then
			-- the oldest feathers are white
			for i = 1, 3 do
				local a = math.rad(-70 + i * 30)
				h:oval(0.05, 0, 0.05 + math.cos(a) * 1.0, math.sin(a) * 1.0, 0.17, 0.26, 0.05, "edge", edge)
			end
		end
		if clawed then
			-- a foot that holds the lower edge
			for i = -1, 1 do
				p:vine({ { 0.86 + i * 0.16, -0.72, 0.24, 0.13 }, { 0.88 + i * 0.2, -1.1, 0.3, 0.13 }, { 0.9 + i * 0.23, -1.28, 0.1, 0.1 }, { 0.9 + i * 0.22, -1.22, -0.14, 0.05 } }, 4, "pale", { d = if i == 0 then 1 else 2 })
			end
		end
	end)

	-- ───── spine: ribs, a tail, and the skull ─────
	s:box("Spine", { 0.52, 2.24, 0.34 }, { 0, 0, 0.12 }, "coal")
	for i = 0, 4 do
		s:box("Spine", { 0.6, 0.09, 0.4 }, { 0, -0.86 + i * 0.43, 0.12 }, if i % 2 == 0 then "pale" else "ash", if i % 2 == 0 then flat else two)
	end
	s:bone("Tail", "Spine", { 0, -1.05, 0.14 })
	local tail = Binding.pen(s, "Tail", 1)
	for i = -2, 2 do
		feather(tail, i * 0.05, 0.05, math.rad(-90 + i * 17), 1.24 - math.abs(i) * 0.14, 0.3, 0.05 * math.abs(i), if i % 2 == 0 then "black" else "coal", if i % 2 == 0 then nil else flat)
	end
	s:bone("Neck", "Spine", { 0, 1.1, 0.02 })
	s:bone("Skull", "Neck", { 0, 0.46, -0.1 })
	s:bone("Jaw", "Skull", { 0, -0.1, -0.2 })
	local neck = Binding.pen(s, "Neck", 1)
	for i = -3, 3 do
		if ruffed or i % 2 == 0 then
			feather(neck, i * 0.07, 0.02, math.rad(90 - i * 25), 0.86 - math.abs(i) * 0.04, 0.27, 0.14 + 0.03 * math.abs(i), if i % 2 == 0 then "black" else "slate", if i % 2 == 0 then nil else flat)
		end
	end
	-- the skull looks at the reader, which is -z. The beak is folded from sharp plates, like a paper knife
	s:ball("Skull", { 0.8, 0.68, 0.78 }, { 0, 0.1, 0.06 }, "white")
	s:ball("Skull", { 0.56, 0.4, 0.46 }, { 0, 0.04, -0.22 }, "white")
	for side = -1, 1, 2 do
		s:ball("Skull", { 0.18, 0.3, 0.3 }, { side * 0.29, 0.08, -0.22 }, "black", { rot = { 0, side * -34, side * 26 }, shadow = false })
		s:ball("Skull", { 0.07, 0.07, 0.07 }, { side * 0.34, 0.04, -0.36 }, "edge", edge)
		s:box("Skull", { 0.3, 0.08, 0.12 }, { side * 0.22, 0.25, -0.33 }, "pale", { rot = { 0, side * -30, side * 24 }, shadow = false })
		s:box("Skull", { 0.035, 0.035, 0.24 }, { side * 0.115, 0.03, -0.56 }, "black", { rot = { -18, side * -12, 0 }, d = 2, shadow = false })
	end
	s:tri("Skull", { -0.25, 0.04, -0.26 }, { 0.25, 0.04, -0.26 }, { 0, -0.38, -1.34 }, 0.15, "white")
	s:tri("Skull", { 0, 0.27, -0.2 }, { 0, -0.44, -1.4 }, { 0, -0.14, -0.22 }, 0.17, "white")
	s:tri("Jaw", { -0.19, -0.1, -0.02 }, { 0.19, -0.1, -0.02 }, { 0, -0.3, -0.84 }, 0.11, "pale")
	if awake then
		-- the moon it came out of
		s:bone("Moon", "Spine", { 0, 0.62, 0.62 })
		local m = Binding.pen(s, "Moon", 1)
		m:arc(0, 0, 1.72, 0, 360, 18, 0.09, 0, 0.09, "edge", edge)
		m:arc(0, 0, 1.52, 20, 160, 8, 0.04, 0, 0.06, "pale", edge2)
	end

	-- ───── animation ─────
	-- a: wings up, in degrees. b: the head turns to a side, in degrees. c: how far the beak is open
	local own: Dark.Own = {
		stands = { "Neck", "Tail", "Moon" },
		act = function(o, beat, look, caw)
			o.WingF, o.WingB = { 0, -beat * 0.5, beat }, { 0, beat * 0.5, -beat }
			o.HandF, o.HandB = { 0, -beat * 0.4, beat * 0.7 }, { 0, beat * 0.4, -beat * 0.7 }
			o.Skull = { math.abs(look) * 0.25, look, look * 0.5 }
			o.Jaw = { -30 * caw, 0, 0 }
		end,
		alive = { { "Tail", "rx", 7, 3 }, { "Tail", "rz", 4, 6, 0.2 } },
	}
	Dark.films(b, own, {
		idle = {
			flutter = 1.8, waves = { { "Book", "y", 0.08, 3 }, { "Book", "ry", 2, 6, 0.1 } },
			cues = { { 0.95, "rustle" }, { 2.35, "flap" }, { 2.55, "flap" }, { 4.24, "tap" }, { 4.5, "tap" } }, turns = { { 1.9, 1, 0.8 }, { 5.0, 1, 0.8 } },
			{ 0, "o1 p11 a0 b0 c0 h0" }, { 0.7, "o1 a10 b0 c0" }, { 1.0, "o1 p11 l-2 a22 b52 c0", "smooth" }, { 1.2, "o1 a18 b46 c.5" }, { 1.4, "o1 a22 b54 c0" }, { 1.6, "o1 a18 b46 c.4" }, { 1.8, "o1 l0 a10 b30 c0" },
			{ 2.2, "o1.02 p9 a-12 b0 c0", "smooth" }, { 2.35, "o1.06 p13 y.1 l4 a26 b-20 c0 h.4", "out" }, { 2.5, "o1 l-4 y.02 a-14 b20 c0" }, { 2.62, "o1.05 l3 y.1 a24 b-16 c0 h.4" }, { 2.76, "o1 l-2 y.02 a-10 b10 c0" }, { 3.0, "o1 p11 l0 y0 a4 b0 c0 h0", "smooth" },
			{ 3.7, "o1 a2 b0 c0" }, { 3.95, "o1 a2 b-26 c0", "smooth" }, { 4.16, "o1 a2 b-28 c1", "out" }, { 4.24, "o1 a4 b-28 c0 h.6", "in" }, { 4.4, "o1 a2 b-28 c1", "out" }, { 4.5, "o1 a4 b-28 c0 h.6", "in" }, { 5.2, "o1 a0 b-26 c0 h0" }, { 6, "o1 p11 a0 b0 c0", "smooth" },
		},
		rest = { waves = { { "Book", "y", 0.06, 4.5 }, { "Book", "ry", 5, 4.5 } }, { 0, "o0 h0 a-22 b0 c0" }, { 1.6, "o0 a-16 b0 c0", "smooth" }, { 2.0, "o0 a-20 b40 c0", "smooth" }, { 2.9, "o0 a-20 b40 c0" }, { 3.0, "o0 a-14 b40 c.8 h.3" }, { 3.1, "o0 a-20 b40 c0" }, { 3.6, "o0 a-18 b0 c0", "smooth" }, { 4.5, "o0 h0 a-22 b0 c0", "smooth" } },
		-- feathers blow together
		appear = { cues = { { 0.05, "flap" }, { 0.3, "flap" }, { 0.55, "flap" }, { 0.8, "rustle" } }, { 0, "o0 y.9 z.6 l-14 h1 r0 t9 a60 b0 c0" }, { 0.3, "o0 y.5 z.3 l8 h1.4 r.5 t9 a-20 b0 c0" }, { 0.6, "o.4 y.1 z.1 l-4 h2 r1 t9 a56 b0 c0", "smooth" }, { 0.86, "o1.22 y.12 z0 l0 p4 h2 r.3 a-26 b0 c1", "back" }, { 1.35, "o1 y0 p11 h0 r1 a0 b0 c0", "smooth" } },
		-- it pecks
		basic = { { 0, "o1 p11 a0 b0 c0" }, { 0.12, "o1.04 p18 z.24 a30 b0 c1", "out" }, { 0.24, "o.94 p-8 z-.4 a-30 b0 c0 h1.6 r.1 t4", "in" }, { 0.42, "o1 p11 z0 a0 b0 c0 h0 r1 t4", "smooth" } },
		-- quills
		skill1 = { { 0, "o1 p11 a0 b0 c0" }, { 0.28, "o1.1 p20 y.15 z.3 a48 b0 c0 h1.2 r0 t1", "out" }, { 0.4, "o1.2 p-6 y.05 z-.4 a-44 b0 c1 h2.2 r.04 t1", "in" }, { 0.72, "o1.1 p4 z-.2 a-20 b0 c.5 h1.3 r.6 t1" }, { 1, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t1", "smooth" } },
		-- the pages themselves go hunting
		skill2 = { { 0, "o1 p11 a0 b0 c0" }, { 0.26, "o.7 p18 y-.12 a-40 b0 c0 h1", "in" }, { 0.46, "o1.36 p-4 y.3 z-.2 a50 b0 c1 h2.6 r.05 t2", "out" }, { 0.7, "o1.24 y.2 a-20 b20 c1 h2.4 r.36 t2" }, { 0.95, "o1.32 y.3 a44 b-20 c1 h2.4 r.68 t2" }, { 1.4, "o1 p11 y0 z0 a0 b0 c0 h0 r1 t2", "smooth" } },
		-- it wraps itself in its wings, and opens them before the moon
		burst = {
			{ 0, "o1 p11 a0 b0 c0" }, { 0.3, "o.8 p18 y-.1 a-40 b0 c0 h.8", "out" }, { 0.75, "o.1 p10 y.2 l0 a-70 b0 c0 h1.7", "in" }, { 1.32, "o0 p4 y.56 l0 a-86 b0 c0 h2.7" },
			{ 1.5, "o1.42 y.7 p-10 z-.3 a62 b0 c1.3 h3.6 r.05", "back" }, { 1.8, "o1.3 y.62 p-6 a10 b0 c1 h3.4 r.4", "smooth" }, { 2.05, "o1.38 y.7 p-8 a50 b0 c1 h3.2 r.7", "smooth" }, { 2.5, "o1 y0 z0 p11 a0 b0 c0 h0 r1", "smooth" },
		},
		open = { { 0, "o1 p11 a0 b0 c0" }, { 0.3, "o.3 y-.4 p16 a-50 b0 c0 h1", "in" }, { 0.7, "o.1 y-.36 a-80 b0 c0 h2" }, { 0.92, "o1.38 y.94 p-8 a60 b0 c1.2 h3 r.1", "back" }, { 1.3, "o1.2 y.84 p-3 a-6 b0 c.6 h2.8 r.6", "smooth" }, { 1.7, "o1.32 y1.06 p-4 a46 b0 c.4 h2.9 r.9", "smooth" }, { 2.1, "o1.24 y.98 a4 b-14 c0 h3 r1", "smooth" }, { 2.5, "o1.3 y1.08 p-4 a36 b0 c.2 h3", "smooth" } },
		close = { { 0, "o1 p11 a0 b0 c0" }, { 0.16, "o1.1 y.1 a40 b0 c.4", "out" }, { 0.34, "o0 y-.06 p0 a-30 b0 c0 h1", "in" }, { 0.5, "o0 l3 a-14 b0 c0 h.4" }, { 0.7, "o0 l0 a-22 b0 c0", "smooth" } },
	})

	-- ───── aura: feathers that never reach the ground, and one or two ravens that keep an eye on it ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { moons, letters, wire }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = Dark.SHINE })
		local power = c.power
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local n = if d.low then 3 else 5 + rank
		for i = 1, n do
			local f = (t * (0.17 + 0.05 * rand(i * 2.1)) + rand(i * 3.7)) % 1
			local a = i * 2.4 + f * 1.6
			local at = spine * CFrame.new(math.sin(a) * 2.5 + 0.5 * math.sin(f * 14 + i), 1.9 - 3.9 * f, 0.7 + 0.6 * math.cos(a * 1.3))
			local fade = math.min(1, f * 8, (1 - f) * 6)
			plume(d, at * CFrame.Angles(0.6 * math.sin(f * 14 + i), a, 1.1 + 0.7 * math.cos(f * 14 + i)), 0.4 + 0.16 * rand(i * 5), power * fade, awake and i % 3 == 0)
		end
		for i = 1, if d.low then 0 else 1 + math.min(rank, 2) do
			local a = t * (0.75 + 0.6 * hot) + i * 2.1
			local at = spine * CFrame.new(math.sin(a) * 2.9, 1.1 + 0.4 * math.sin(a * 2 + i) + 0.3 * i, 1.1 + math.cos(a) * 1.0)
			bird(d, at * CFrame.Angles(0, a + math.pi / 2 + math.pi, 0.35), 0.62, t * 11 + i * 2, power)
		end
		if throw > 8 then
			local many = if d.low then 6 else 14
			for i = 1, many do
				local f = math.clamp(ring * 1.5 - rand(i * 2.2) * 0.5, 0, 1)
				if f < 1 then
					local a = i * 2.4 + f * 5
					local r = 3.4 * (1 - f) ^ 1.3 + 0.2
					plume(d, spine * CFrame.new(math.sin(a) * r - 0.6, math.cos(a * 1.2) * r * 0.7, math.cos(a) * r * 0.5) * CFrame.Angles(a, f * 8, a), 0.7, power)
				end
			end
		elseif throw > 3.6 then
			if ring > 0.02 and ring < 0.98 then
				plume(d, spine * CFrame.new(0, 0.9 - ring * 0.5, -1.2 - Ease.outQuad(ring) * 4.4) * CFrame.Angles(-math.pi / 2, 0, t * 18), 1.2, power)
			end
		elseif throw > 1.6 then
			-- the flock turns round its prey, tighter and tighter, and dives
			local many = if d.low then 5 else 12
			local at = spine * CFrame.new(0, 0.4, -4)
			for i = 1, many do
				local late = rand(i * 3.3) * 0.18
				local f = math.clamp((ring - late) / (0.98 - late), 0, 1)
				if f > 0.01 and f < 0.98 then
					local out = Ease.outCubic(math.clamp(f / 0.25, 0, 1))
					local dive = math.clamp((f - 0.62) / 0.36, 0, 1)
					local a = i * math.pi * 2 / many + f * 11
					local r = 2.3 * (1 - dive * 0.9)
					local goal = at * CFrame.new(math.sin(a) * r, 1.3 * math.sin(i * 2.6) * (1 - dive) + 0.6 * dive, math.cos(a) * r)
					local from = spine * CFrame.new(0, 0.3, -0.6)
					local p0 = from.Position:Lerp(goal.Position, out)
					bird(d, CFrame.new(p0) * at.Rotation * CFrame.Angles(0, a + math.pi / 2 + math.pi, 0.5), 0.85, t * 16 + i * 1.7, power * math.min(1, (1 - f) * 8))
				end
			end
		elseif throw > 0.6 then
			for i = -2, 2 do
				if i % 2 == 0 or not d.low then
					local f = math.clamp(ring * 1.25 - math.abs(i) * 0.09, 0, 1)
					if f > 0.02 and f < 0.98 then
						local out = Ease.outQuad(f)
						local at = spine * CFrame.new(i * (0.35 + out * 0.55), 0.3 - math.abs(i) * 0.08, -0.8 - out * 5.6)
						plume(d, at * CFrame.Angles(-math.pi / 2, 0, i * 0.1), 1.35, power)
						d:box(at * CFrame.new(0, 0, 1.3), Vector3.new(0.05, 0.05, 1.7 * (1 - f)), SOFT, power * 0.8, "neon")
					end
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- the whole flock is one raven in front of a white moon
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			local moon = spine * CFrame.new(0, 1.1, 2.6)
			d:ring(moon * CFrame.Angles(math.pi / 2, 0, 0), 3.5 * k, 0.16, LINE, power)
			d:disc(moon * CFrame.new(0, 0, 0.08) * CFrame.Angles(math.pi / 2, 0, 0), 3.36 * k, PALE, power * 0.55)
			local beat = math.sin(t * 5)
			for side = -1, 1, 2 do
				local count = if d.low then 4 else 7
				for i = 1, count do
					local u = i / count
					local root = Vector3.new(side * (0.4 + 2.3 * u), 0.9 + math.sin(u * 2.4) * (0.9 + 0.4 * beat), 0) * k
					local a = side * lerp(0.05, 1.25, u ^ 1.4) + side * 0.12 * beat
					local long = (1.7 + 1.5 * u) * k
					local cf = spine * CFrame.new(root.X, root.Y, 1.9 - 0.02 * i) * CFrame.Angles(0, 0, a) * CFrame.new(0, -long * 0.46, 0)
					d:ball(cf, Vector3.new(0.74, long, 0.07), LINE, power, "neon")
					d:ball(cf, Vector3.new(0.6, long * 0.95, 0.12), INK, power)
				end
			end
			for i = 1, if d.low then 2 else 6 do
				local a = t * 3 + i * math.pi / 3
				bird(d, spine * CFrame.new(math.sin(a) * 3.7 * k, 1 + math.cos(a) * 2.4 * k, 1.4) * CFrame.Angles(0, math.pi / 2, a), 0.8, t * 15 + i, power)
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.4, Dark.SOFT, LINE)
		Binding.glow(d, c, LINE, heat * 0.7 + 0.08, power)
	end)
end
