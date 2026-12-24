--!strict
-- Buried Sun: the grievance of Adramelech. Two halves of an iron sun, barred and bolted over something that is still burning.
-- Habit: once a minute of its own it opens a finger wide and the light falls out. Then it remembers, and slams itself shut.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local GOLD, SUN, EMBER = Color3.fromHex("E8962A"), Color3.fromHex("FFC65A"), Color3.fromHex("CF4A1A")
local IRON, SOOT, BRASS = Color3.fromHex("241D1A"), Color3.fromHex("3A2A1E"), Color3.fromHex("8C6A34")

-- ───── what the pages show ─────
-- the sun and its flames
local function sun(p: Ink.Pen, x: number, y: number, size: number, k: number, t: number, sharp: number)
	local n = if p.low then 8 else 14
	for i = 0, n - 1 do
		local a = i / n * 360 + t * 9
		local ca, sa = math.cos(math.rad(a)), math.sin(math.rad(a))
		local long = size * (if i % 2 == 0 then 0.62 else 0.4) * (1 + 0.16 * math.sin(t * 5 + i * 1.9)) * sharp
		local yy = y + sa * (size * 0.5 + long * 0.3)
		if yy > -1.3 then
			p:petal(x + ca * (size * 0.5 + long * 0.3), yy, long * k, size * 0.17, a, if i % 2 == 0 then EMBER else GOLD, 1, 0.014, "neon")
		end
	end
	p:oval(x, y, size * 1.06 * k, size * 1.06 * k, 0, EMBER, 1, 0.022, "neon")
	p:oval(x, y, size * 0.9 * k, size * 0.9 * k, 0, GOLD, 1, 0.032, "neon")
	p:oval(x, y, size * 0.6 * k, size * 0.6 * k, 0, SUN, 1, 0.042, "neon")
end
-- one day, from cover to cover. The sun walks up the left page, over the gutter and down the right one, and is buried there
local function day(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7.2) % 1
	local a = math.pi * (1.08 - 1.16 * x)
	local sx, sy = math.cos(a) * 1.75, -0.72 + math.sin(a) * 1.5 -- the two pages as one picture, -2 to 2
	for i, p in { l, r } do
		local mid = if i == 1 then -1.05 else 1.05
		-- the sky burns where the sun is low
		local low = math.clamp(1 - (sy + 0.7) / 1.3, 0, 1)
		for j, hue in { "9A3C14", "7A2E12", "5C2511", "421B10", "301510" } do
			p:box(0, -0.72 + (j - 1) * 0.42, 1.98, 0.43, 0, Color3.fromHex(hue):Lerp(Color3.fromHex("2A1711"), (1 - low) * 0.55), 1, 0.004 + 0.0015 * (5 - j))
		end
		if math.abs(sx - mid) < 0.94 and sy > -1.05 then
			sun(p, sx - mid, sy, 0.94, k, t, 1)
		end
		-- its road
		for j = 0, if p.low then 3 else 8 do
			local b = math.pi * (0.5 + (if i == 1 then 1 else -1) * (j + 0.7) / 19)
			local x1, y1 = math.cos(b) * 1.75 - mid, -0.72 + math.sin(b) * 1.5
			if math.abs(x1) < 0.95 then
				p:oval(x1, y1, 0.07 * k, 0.07 * k, 0, BRASS, 1, 0.012)
			end
		end
		-- the ground: towers that throw their shadows the other way
		p:box(0, -1.1, 1.98, 0.42 * k, 0, IRON, 1, 0.05)
		p:line(-0.98, -0.88, 0.98, -0.88, 0.035, GOLD, k, 0.064, "neon")
		for j = 0, 3 do
			local tx = -0.72 + j * 0.48 + (if i == 1 then 0 else 0.06)
			local tall = (0.36 + 0.24 * Ease.rand(j * 3 + i * 7)) * k
			p:box(tx, -0.9 + tall / 2, 0.15, tall, 0, IRON, 1, 0.056)
			p:petal(tx, -0.9 + tall, 0.3, 0.17, 90, IRON, 1, 0.056)
			if math.sin(t * 0.9 + j * 2 + i) > -0.2 then
				p:box(tx, -0.9 + tall * 0.68, 0.045, 0.1, 0, SUN, 1, 0.07, "neon")
			end
			local far = math.clamp((mid + tx - sx) * 0.5, -0.8, 0.8)
			p:line(tx, -0.95, math.clamp(tx + far, -0.97, 0.97), -1.24, 0.08, SOOT, k, 0.062)
		end
	end
end

-- the dial. On the left page the shadow walks round the hours; on the right the hours answer in ink
local function dial(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	l:arc(0, 0, 0.9, 0, 360, if l.low then 12 else 24, 0.06, BRASS, k, 1, 0.014)
	l:arc(0, 0, 0.72, 0, 360, if l.low then 10 else 20, 0.03, GOLD, k, 1, 0.014, "neon")
	local turn = -t * 38
	for i = 0, 11 do
		local a = i * 30
		local ca, sa = math.cos(math.rad(a)), math.sin(math.rad(a))
		local near = math.max(0, 1 - math.abs((turn - a + 180) % 360 - 180) / 34)
		l:line(ca * 0.78, sa * 0.78, ca * (0.98 + 0.1 * near), sa * (0.98 + 0.1 * near), 0.07 + 0.06 * near, if near > 0.1 then SUN else BRASS, k, 0.024, if near > 0.1 then "neon" else nil)
	end
	-- the hand is a flame's shadow: long, thin, and it trembles
	local a = math.rad(turn + 2.4 * math.sin(t * 11))
	for i = 1, 3 do
		local b = a + math.rad(i * 9)
		l:line(0, 0, math.cos(b) * (0.66 - 0.06 * i), math.sin(b) * (0.66 - 0.06 * i), 0.05, if i == 1 then EMBER else SOOT, k, 0.022 - 0.003 * i, if i == 1 then "neon" else nil)
	end
	l:line(math.cos(a) * -0.16, math.sin(a) * -0.16, math.cos(a) * 0.7, math.sin(a) * 0.7, 0.09, SUN, k, 0.036, "neon")
	l:oval(0, 0, 0.26, 0.26, 0, IRON, k, 0.046)
	l:oval(0, 0, 0.14, 0.14, 0, SUN, k, 0.058, "neon")
	-- the right page: the light falls through a crack in a door, and the crack gets wider
	local x = (t / 4.4) % 1
	local wide = (0.05 + 0.5 * Ease.smooth(math.clamp(x * 1.6, 0, 1)) * (1 - math.clamp((x - 0.84) / 0.08, 0, 1))) * k
	r:box(0, 0.1, 1.5, 2.2, 0, IRON, 1, 0.01)
	r:box(0, 0.1, wide * 1.2, 2.06, 0, EMBER, 1, 0.018, "neon")
	r:box(0, 0.1, wide * 0.8, 2.06, 0, SUN, 1, 0.026, "neon")
	for side = -1, 1, 2 do
		local leaf = 0.7 - wide * 0.55
		r:box(side * (0.03 + wide * 0.6 + leaf / 2), 0.1, leaf, 2.02, 0, SOOT, 1, 0.036)
		for j = -1, 1 do
			r:box(side * (0.03 + wide * 0.6 + leaf / 2), 0.1 + j * 0.62, leaf, 0.09, 0, BRASS, 1, 0.046)
			r:oval(side * (0.03 + wide * 0.6 + leaf * 0.5), 0.1 + j * 0.62, 0.1, 0.1, 0, GOLD, 1, 0.058)
		end
	end
	for j = 1, if r.low then 3 else 7 do
		local f = (t * 0.6 + j * 0.143) % 1
		local dir = if j % 2 == 0 then 1 else -1
		r:oval(dir * (wide * 0.4 + f * 0.9), 1.0 - 2 * Ease.rand(j * 5) + f * 0.4, 0.09 * (1 - f), 0.09 * (1 - f), 0, SUN, k, 0.07, "neon")
	end
end

-- what is behind the wall. It breathes, and it pulls at the bars
local function cage(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 3.6) % 1
	local pull = if x > 0.55 and x < 0.86 then math.abs(math.sin((x - 0.55) / 0.31 * math.pi * 3)) else 0
	for i, p in { l, r } do
		local side = if i == 1 then 1 else -1
		-- half a sun on every page. The other half is behind an iron wall, and the wall is where the gutter is
		local cx = side * 0.42
		local size = 1.24 + 0.08 * math.sin(t * 2.2) + 0.12 * pull
		local n = if p.low then 6 else 12
		for j = 0, n - 1 do
			local a = 90 + side * (j + 0.5) / n * 180
			local ca, sa = math.cos(math.rad(a)), math.sin(math.rad(a))
			local long = (if j % 2 == 0 then 0.78 else 0.5) * (1 + 0.14 * math.sin(t * 6 + j * 2) + 0.35 * pull)
			local far = size / 2 + long * 0.32
			p:petal(cx + ca * far, sa * far, long * k, 0.21, a, if j % 2 == 0 then EMBER else GOLD, 1, 0.012, "neon")
		end
		p:oval(cx, 0, size * 1.02 * k, size * 1.02 * k, 0, EMBER, 1, 0.022, "neon")
		p:oval(cx, 0, size * 0.84 * k, size * 0.84 * k, 0, GOLD, 1, 0.03, "neon")
		p:oval(cx, 0, size * 0.54 * k, size * 0.54 * k, 0, SUN, 1, 0.038, "neon")
		-- it has an eye, and the eye is looking for the bolt
		p:petal(cx - side * (0.2 + 0.05 * math.sin(t * 1.7)), 0.12 * math.sin(t * 1.1), 0.56 * k, 0.1 + 0.12 * pull, 90, IRON, 1, 0.05)
		p:box(cx + side * 0.29, 0, 0.6, 2.5 * k, 0, IRON, 1, 0.056)
		p:line(cx - side * 0.01, -1.22 * k, cx - side * 0.01, 1.22 * k, 0.05, BRASS, 1, 0.066)
		for j = -2, 2 do
			p:oval(cx + side * 0.14, j * 0.5, 0.11, 0.11, 0, BRASS, 1, 0.07)
		end
		-- bars, and they bend when it pulls
		for j = 0, 2 do
			local bx = side * (0.12 - j * 0.38)
			local bend = pull * 0.1 * (1 - j * 0.25) * side
			p:line(bx, 1.32, bx - bend, 0, 0.12, SOOT, k, 0.07)
			p:line(bx - bend, 0, bx, -1.32, 0.12, SOOT, k, 0.07)
			p:line(bx + 0.03, 1.3, bx + 0.03 - bend, 0, 0.03, BRASS, k, 0.085)
		end
		for j = -1, 1, 2 do
			p:line(-0.98, j * 0.78, 0.98, j * 0.78, 0.12, SOOT, k, 0.09)
			for m = 0, 2 do
				p:oval(side * (0.12 - m * 0.38), j * 0.78, 0.1, 0.1, 0, GOLD, k, 0.1)
			end
		end
	end
end

-- what it earns, seen from the page side: a quarter of a sun in every corner
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	p:oval(x - out * 0.02, y - up * 0.02, 0.24, 0.24, 0, GOLD, 1, 0.05, "neon")
	for i = 0, math.min(rank, 3) do
		local a = 4 + i * 27
		local turn = math.deg(math.atan2(-up * math.sin(math.rad(a)), -out * math.cos(math.rad(a))))
		p:petal(x - out * 0.1 * math.cos(math.rad(a)), y - up * 0.1 * math.sin(math.rad(a)), 0.44 - 0.1 * (i % 2), 0.09, turn, if i % 2 == 0 then GOLD else EMBER, 1, 0.042, "neon")
	end
end
-- a small sun with four long rays
local function spark(d: any, at: CFrame, w: number, a: number, turn: number)
	d:ball(at, w * 0.42, SUN, a)
	for i = 0, if d.low then 1 else 3 do
		d:box(at * CFrame.Angles(0, 0, turn + i * math.pi / 4), Vector3.new(w * 0.07, w * (if i % 2 == 0 then 1.3 else 0.8), w * 0.07), if i % 2 == 0 then GOLD else EMBER, a)
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	spark(d, at, w * 1.1, a, t * 1.2 + i)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local grown, lit, wide, king = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		iron = "2A2321", plate = "3A302B", soot = "191413", brass = if lit then "C08C3A" else "8C6A34", gold = if king then "F0B84C" else "D79B3C", bone = "6E5C44",
		sun = if king then "F7A62E" elseif lit then "EE9A2A" else "D07C22", ember = if lit then "CC4A18" else "A03E18", heart = "FFC352",
		page = "2B1C15", pageEdge = "120C0A", pageLine = "C08C3A",
	})
	s:grain({ iron = "metal", plate = "metal", brass = "metal", gold = "metal", soot = "smooth" })
	local b = Binding.new(s, { w = 1.7, thick = 0.54, pw = 1.36, ph = 2.0, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 } })
	local glow: any = { mat = "neon", shadow = false, line = false }
	local glow2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { mat = "metal", d = 2, shadow = false }
	local metal: any = { mat = "metal" }

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		-- a door of iron plates, bolted. Straight edges only: this was built to hold
		p:poly({ { 0, -1.2 }, { 1.5, -1.2 }, { 1.72, -0.98 }, { 1.72, 0.98 }, { 1.5, 1.2 }, { 0, 1.2 } }, 0.02, 0.12, "soot")
		p:plate(0.0, 0.62, 1.52, 1.16, 0.12, 0.1, "iron", metal)
		p:plate(0.0, -1.16, 1.52, -0.62, 0.12, 0.1, "iron", metal)
		p:plate(1.18, -0.58, 1.7, 0.58, 0.12, 0.1, "iron", metal)
		-- the crack behind the plates where the light gets out
		p:bar(0.02, 0.6, 1.68, 0.6, 0.06, 0.12, 0.05, "ember", glow)
		p:bar(0.02, -0.6, 1.68, -0.6, 0.06, 0.12, 0.05, "ember", glow)
		p:bar(1.16, -0.6, 1.16, 0.6, 0.05, 0.12, 0.05, "ember", glow2)
		for i = -1, 1 do
			p:spike(1.68, i * 0.56, 2.02 - 0.06 * math.abs(i), i * 0.62, 0.3, 0.06, "brass", if i == 0 then metal else two, 0.1)
		end
		for _, at in { { 1.4, 1.02 }, { 1.4, -1.02 }, { 0.2, 1.02 }, { 0.2, -1.02 }, { 1.56, 0.42 }, { 1.56, -0.42 } } do
			p:dome(at[1], at[2], 0.13, 0.18, 0.12, "brass", if at[1] > 1.3 then metal else two)
		end

		-- ───── half a sun, cut at the spine. Shut, the two halves are one ─────
		s:bone("Sun" .. F, p.bone, { side * 0.02, 0, 0.2 })
		local q = Binding.pen(s, "Sun" .. F, side)
		local r = 0.62
		local n = 6
		for i = 0, n - 1 do
			local a0, a1 = math.rad(-90 + i / n * 180), math.rad(-90 + (i + 1) / n * 180)
			q:tri({ 0, 0 }, { math.cos(a0) * r, math.sin(a0) * r }, { math.cos(a1) * r, math.sin(a1) * r }, 0.03, 0.12, if i % 2 == 0 then "gold" else "brass", metal)
		end
		q:arc(0, 0, r + 0.02, -90, 90, 7, 0.1, 0.07, 0.14, "gold", metal)
		-- the fire in the middle, behind a lid
		for i = 0, 3 do
			local a0, a1 = math.rad(-90 + i / 4 * 180), math.rad(-90 + (i + 1) / 4 * 180)
			q:tri({ 0, 0 }, { math.cos(a0) * 0.34, math.sin(a0) * 0.34 }, { math.cos(a1) * 0.34, math.sin(a1) * 0.34 }, 0.12, 0.07, "sun", if i % 3 == 0 then glow2 else glow)
		end
		q:arc(0, 0, 0.38, -90, 90, 5, 0.06, 0.13, 0.08, "iron", metal)
		-- rays: long, short, long, and they can stand up
		s:bone("Ray" .. F, "Sun" .. F, { 0, 0, 0.0 })
		local ray = Binding.pen(s, "Ray" .. F, side)
		local many = if grown then 7 else 5
		for i = 0, many - 1 do
			local a = math.rad(-78 + i / (many - 1) * 156)
			local long = (if i % 2 == 0 then 1.34 else 1.02) + (if wide and i % 2 == 0 then 0.4 else 0)
			ray:spike(math.cos(a) * 0.68, math.sin(a) * 0.68, math.cos(a) * long, math.sin(a) * long, 0.26, 0.05, if i % 2 == 0 then "gold" else "brass", metal, 0.1)
			if lit then
				ray:bar(math.cos(a) * 0.72, math.sin(a) * 0.72, math.cos(a) * (long - 0.16), math.sin(a) * (long - 0.16), 0.035, 0.11, 0.04, "sun", if i % 2 == 0 then glow else glow2)
			end
		end

		-- ───── spears round the door, like the rays of a gate ─────
		if grown then
			for _, at in { { 1.1, 1.18, 0.12, 0.62 }, { 0.62, 1.18, 0.0, 0.5 }, { 1.62, 1.08, 0.5, 0.5 }, { 1.1, -1.18, 0.12, -0.62 }, { 0.62, -1.18, 0.0, -0.5 }, { 1.62, -1.08, 0.5, -0.5 } } do
				p:spike(at[1], at[2], at[1] + at[3] * 1.0, at[2] + at[4], 0.2, 0.08, "brass", metal, 0.1)
			end
		end
		if wide then
			-- a broken outer ring that turns, seen from the page side as a frame of rays
			s:bone("Wheel" .. F, p.bone, { side * 0.2, 0, 0.0 })
			local w = Binding.pen(s, "Wheel" .. F, side)
			w:arc(0, 0, 1.96, -66, 66, 9, 0.13, 0, 0.12, "gold", metal)
			w:arc(0, 0, 1.96, -66, 66, 9, 0.05, 0.0, 0.18, "sun", glow2)
			for i = -3, 3 do
				local a = math.rad(i * 20)
				w:spike(math.cos(a) * 2.0, math.sin(a) * 2.0, math.cos(a) * (if i % 2 == 0 then 2.66 else 2.36), math.sin(a) * (if i % 2 == 0 then 2.66 else 2.36), 0.24, 0, if i % 2 == 0 then "gold" else "brass", metal, 0.1)
			end
		end
		if king then
			-- wings of fire behind the ring
			s:bone("Flare" .. F, p.bone, { side * 1.5, 0.2, -0.02 })
			local w = Binding.pen(s, "Flare" .. F, side)
			for i = 0, 4 do
				local a = math.rad(62 - i * 26)
				local long = 2.1 - 0.16 * i
				w:shard(math.cos(a) * 0.4, math.sin(a) * 0.4, math.cos(a) * long, math.sin(a) * long, 0.26, 0.02 * i, "ember", glow)
				w:shard(math.cos(a) * 0.3, math.sin(a) * 0.3, math.cos(a) * long * 0.94, math.sin(a) * long * 0.94, -0.2, 0.02 * i, "sun", if i % 2 == 0 then glow else glow2)
				w:bar(math.cos(a) * 0.3, math.sin(a) * 0.3, math.cos(a) * long * 1.02, math.sin(a) * long * 1.02, 0.07, 0.02 * i, 0.26, "iron", metal)
			end
		end
	end)

	-- ───── spine: the bar across the gate, two rings, and the lamp that should have been a crown ─────
	s:cyl("Spine", 0.5, 2.5, { 0, 0, 0.1 }, "iron", metal)
	for i, y in { 0.92, 0.3, -0.3, -0.92 } do
		s:cyl("Spine", 0.62, 0.13, { 0, y, 0.1 }, "gold", if i % 3 == 1 then metal else two)
	end
	for i, y in { 0.61, 0, -0.61 } do
		s:box("Spine", { 0.09, 0.4, 0.06 }, { 0, y, 0.36 }, "sun", if i == 2 then glow else glow2)
	end
	local top = Binding.pen(s, "Spine", 1)
	for i = -2, 2 do
		top:spike(i * 0.13, 1.2, i * 0.34, 1.74 - 0.1 * math.abs(i), 0.2, 0.1, if i % 2 == 0 then "gold" else "brass", metal, 0.12)
	end
	-- the little sun that comes up behind the book, and goes down again
	s:bone("Dawn", "Spine", { 0, 0.9, -0.1 })
	s:cyl("Dawn", 1.1, 0.06, { 0, 0, 0 }, "sun", { rot = { 90, 0, 0 }, mat = "neon", shadow = false, line = false })
	s:cyl("Dawn", 0.72, 0.06, { 0, 0, -0.03 }, "heart", { rot = { 90, 0, 0 }, mat = "neon", shadow = false, line = false, d = 2 })
	s:bone("Rays", "Dawn", { 0, 0, 0.04 })
	for i = 0, 7 do
		local a = math.rad(i * 45)
		Binding.pen(s, "Rays", 1):spike(math.cos(a) * 0.52, math.sin(a) * 0.52, math.cos(a) * (if i % 2 == 0 then 1.0 else 0.8), math.sin(a) * (if i % 2 == 0 then 1.0 else 0.8), 0.2, 0, if i % 2 == 0 then "gold" else "ember", if i % 2 == 0 then metal else glow2, 0.07)
	end
	-- broken chains: it was not meant to be opened
	for k = -1, 1, 2 do
		local chain = s:chain(if k < 0 then "ChainL" else "ChainR", "Spine", if wide then 5 else 4, { k * 0.16, -1.2, 0.1 }, { k * 0.02, -0.23, 0 })
		for i, bone in chain do
			local q = Binding.pen(s, bone, 1)
			if i % 2 == 1 then
				q:arc(0, -0.13, 0.11, 0, 360, 5, 0.05, 0, 0.06, "brass", if i < 3 then metal else two)
			else
				s:box(bone, { 0.05, 0.28, 0.16 }, { 0, -0.13, 0 }, "bone", two)
			end
		end
		s:sway(chain, { stiff = 34, damp = 3.0, wind = 6 })
	end

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z what is thrown: 1 a line of sunlight, 2 pillars out of the ground. 9 it is being forged
	-- up: how high the small sun stands (0 buried, 1 risen). out: how far the rays stand out. turn: the ring
	local function gate(o: any, up: number, out: number, turn: number): any
		for k, F in { "F", "B" } do
			local side = if k == 1 then 1 else -1
			o["Sun" .. F] = { 0, 0, 0, z = 0.1 * out }
			o["Ray" .. F] = { 0, 0, side * turn * 0.3, z = 0.12 * out }
			if wide then
				o["Wheel" .. F] = { 0, side * -7 * out, side * turn, x = side * 0.14 * out }
			end
			if king then
				o["Flare" .. F] = { 0, side * -10 * out, side * 9 * out }
			end
		end
		o.Dawn = b:mid(o.open, { 0, 0, 0 })
		o.Dawn.y = (o.Dawn.y or 0) + 1.5 * up - 0.5
		o.Rays = { 0, 0, turn * 3 }
		return o
	end
	local function alive(more: { { any } }, much: number): { { any } }
		for k, F in { "F", "B" } do
			local side = if k == 1 then 1 else -1
			if wide then
				table.insert(more, { "Wheel" .. F, "rz", side * much * 2.2, 6, 0.2 })
			end
			if king then
				table.insert(more, { "Flare" .. F, "rz", side * much * 3, 1.5, 0.1 })
				table.insert(more, { "Flare" .. F, "ry", side * much * 5, 3, 0.4 })
			end
		end
		table.insert(more, { "Rays", "rz", 12, 6, 0 })
		return more
	end
	b:film("idle", { length = 6, loop = true, cues = { { 3.72, "snap" } }, waves = b:flutter(1.4, 1.5, alive({ { "Book", "y", 0.09, 3 }, { "Book", "ry", 2.4, 6, 0.1 } }, 1)) }, Ink.turning(b, 6, {
		{ 0, gate({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0.1, 0, 0) }, { 1.5, gate({ open = 1.02, pitch = 11, spark = { 0.3, 0, 0 } }, 0.5, 0.2, 4), e = "smooth" },
		-- for a moment it is morning
		{ 2.7, gate({ open = 1.12, pitch = 8, spark = { 0.8, 0, 0 } }, 1.0, 0.8, 9), e = "smooth" }, { 3.4, gate({ open = 1.12, pitch = 8, spark = { 0.9, 0, 0 } }, 1.04, 0.9, 10) },
		-- and then it remembers
		{ 3.72, gate({ open = 0.8, pitch = 14, y = -0.12, spark = { 0.2, 0, 0 } }, 0, -0.2, 0), e = "in" }, { 3.95, gate({ open = 0.96, pitch = 11, y = -0.02 }, 0, 0, -2), e = "back" }, { 6, gate({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0.1, 0, 0), e = "smooth" },
	}, { { 0.4, 1, 0.8 }, { 4.5, 1, 0.8 } }))
	-- shut it is a sun with bars, and something inside leans against the door
	b:film("rest", { length = 4.5, loop = true, waves = alive({ { "Book", "y", 0.07, 4.5 }, { "Book", "ry", 6, 4.5 } }, 0.5) }, {
		{ 0, gate({ open = 0, spark = { 0, 0, 0 } }, 0, 0, 0) }, { 2.0, gate({ open = 0, spark = { 0.2, 0, 0 } }, 0.1, 0.3, 6), e = "smooth" }, { 2.12, gate({ open = 0.05, roll = 2, spark = { 0.9, 0, 0 } }, 0.2, 0.7, 7), e = "out" }, { 2.3, gate({ open = 0, spark = { 0.3, 0, 0 } }, 0, 0.1, 7), e = "in" }, { 2.42, gate({ open = 0.07, roll = -2, spark = { 1.1, 0, 0 } }, 0.3, 0.8, 8), e = "out" }, { 2.62, gate({ open = 0, spark = { 0.2, 0, 0 } }, 0, 0, 8), e = "in" }, { 4.5, gate({ open = 0, spark = { 0, 0, 0 } }, 0, 0, 0), e = "smooth" },
	})
	-- light falls down a shaft, and the gate is hammered shut round it. Too late
	b:film("appear", { length = 1.35, fade = 0, waves = alive({}, 2) }, {
		{ 0, gate({ open = 0, y = -3.4, pitch = 40, yaw = 120, spark = { 1.2, 0, 9 } }, 0, 0, -90) }, { 0.5, gate({ open = 0, y = 0.5, pitch = -6, yaw = 0, spark = { 2, 0.5, 9 } }, 0.1, 0, 0), e = "out" }, { 0.76, gate({ open = 0, y = -0.06, pitch = 0, spark = { 2.6, 1, 9 } }, 0, -0.2, 6), e = "in" },
		{ 1.0, gate({ open = 1.34, y = 0.2, pitch = 2, spark = { 2.8, 0.1, 0 } }, 1.2, 1.2, 30), e = "back" }, { 1.35, gate({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0.1, 0, 0), e = "smooth" },
	})
	-- the door is kicked open from the inside
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, gate({ open = 1, pitch = 11 }, 0.1, 0, 0) }, { 0.1, gate({ open = 0.62, pitch = 18, z = 0.16, spark = { 0.7, 0, 0 } }, 0, -0.2, -8), e = "out" }, { 0.18, gate({ open = 1.34, pitch = -5, z = -0.3, spark = { 1.7, 0.05, 0 } }, 0.8, 1, 22), e = "in" }, { 0.28, gate({ open = 1.14, pitch = 5, z = -0.12, spark = { 1, 0.4, 0 } }, 0.5, 0.6, 14), e = "out" }, { 0.42, gate({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0.1, 0, 0), e = "smooth" },
	})
	-- one straight line of noon
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05, waves = alive({}, 2) }, {
		{ 0, gate({ open = 1, pitch = 11 }, 0.1, 0, 0) }, { 0.24, gate({ open = 0.3, pitch = 14, y = 0.1, z = 0.3, spark = { 1.6, 0, 1 } }, 0.3, 0.2, -30), e = "out" }, { 0.4, gate({ open = 1.42, pitch = -10, z = -0.4, spark = { 2.8, 0.06, 1 } }, 1.1, 1.3, 40), e = "in" }, { 0.72, gate({ open = 1.36, pitch = -7, z = -0.34, spark = { 2.4, 0.7, 1 } }, 1.0, 1.1, 60) }, { 1, gate({ open = 1, pitch = 11, spark = { 0, 1, 1 } }, 0.1, 0, 0), e = "smooth" },
	})
	-- it stamps, and what is buried comes up somewhere else
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06, waves = alive({}, 2) }, {
		{ 0, gate({ open = 1, pitch = 11 }, 0.1, 0, 0) }, { 0.26, gate({ open = 0.2, pitch = 4, y = 0.62, spark = { 1.5, 0, 2 } }, 0.2, 0.2, 40), e = "out" }, { 0.42, gate({ open = 0, pitch = 0, y = -0.5, spark = { 2.6, 0.05, 2 } }, 0, -0.2, 46), e = "in" }, { 0.7, gate({ open = 0.1, pitch = 4, y = -0.42, spark = { 2.6, 0.5, 2 } }, 0.2, 0.6, 50), e = "smooth" }, { 1.0, gate({ open = 1.24, pitch = 4, y = 0.05, spark = { 1.0, 1, 2 } }, 0.9, 0.9, 20), e = "back" }, { 1.4, gate({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0.1, 0, 0), e = "smooth" },
	})
	-- the grave opens
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5, waves = alive({}, 2.2) }, {
		{ 0, gate({ open = 1, pitch = 11 }, 0.1, 0, 0) }, { 0.3, gate({ open = 0, y = -0.24, pitch = 4, spark = { 1, 0, 0 } }, 0, 0, 30), e = "in" },
		{ 0.52, gate({ open = 0.1, y = -0.2, roll = 4, spark = { 1.6, 0, 0 } }, 0, 0.6, 60), e = "out" }, { 0.64, gate({ open = 0, y = -0.24, spark = { 1.2, 0, 0 } }, 0, 0, 66), e = "in" }, { 0.82, gate({ open = 0.14, y = -0.16, roll = -4, spark = { 2, 0, 0 } }, 0, 0.8, 100), e = "out" }, { 0.94, gate({ open = 0, y = -0.2, spark = { 1.5, 0, 0 } }, 0, 0, 108), e = "in" }, { 1.1, gate({ open = 0.2, y = -0.06, roll = 4, spark = { 2.4, 0, 0 } }, 0.1, 1, 150), e = "out" }, { 1.22, gate({ open = 0, y = -0.1, spark = { 2, 0, 0 } }, 0, 0.2, 160), e = "in" },
		{ 1.36, gate({ open = 0, y = 0.36, z = 0.2, spark = { 2.8, 0, 0 } }, 0, 0.4, 200), e = "smooth" }, { 1.5, gate({ open = 1.46, y = 0.66, z = -0.3, pitch = -10, spark = { 3.6, 0.05, 0 } }, 1.5, 1.6, 300), e = "back" }, { 1.95, gate({ open = 1.34, y = 0.6, pitch = -4, spark = { 3.2, 0.6, 0 } }, 1.3, 1.2, 340) }, { 2.5, gate({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0.1, 0, 360), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1, waves = alive({}, 2) }, {
		{ 0, gate({ open = 1, pitch = 11 }, 0.1, 0, 0) }, { 0.3, gate({ open = 0, y = -0.36, pitch = 8, spark = { 1, 0, 0 } }, 0, 0, 20), e = "in" }, { 0.5, gate({ open = 0.12, y = -0.3, roll = 4, spark = { 1.8, 0, 0 } }, 0, 0.8, 50), e = "out" }, { 0.64, gate({ open = 0, y = -0.32, spark = { 1.4, 0, 0 } }, 0, 0, 56), e = "in" },
		{ 0.94, gate({ open = 1.42, y = 1.0, pitch = -8, spark = { 3, 0.1, 0 } }, 1.4, 1.5, 160), e = "back" }, { 1.5, gate({ open = 1.3, y = 1.1, pitch = -2, spark = { 2.8, 0.8, 0 } }, 1.2, 1.0, 200), e = "smooth" }, { 2.5, gate({ open = 1.36, y = 1.2, pitch = -4, spark = { 3, 1, 0 } }, 1.3, 1.2, 240), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, gate({ open = 1, pitch = 11 }, 0.1, 0, 0) }, { 0.16, gate({ open = 1.16, y = 0.1, pitch = 13 }, 0.4, 0.5, 8), e = "out" }, { 0.34, gate({ open = 0, y = -0.08, pitch = 0, spark = { 1.4, 0, 0 } }, 0, 0, 0), e = "in" }, { 0.46, gate({ open = 0.06, y = 0, spark = { 0.8, 0, 0 } }, 0, 0.4, 0), e = "out" }, { 0.7, gate({ open = 0 }, 0, 0, 0), e = "in" },
	})

	-- ───── aura: ash that has forgotten which way is down ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { cage, day, dial }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = SOOT })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local coming = throw > 8
		for i = 1, if d.low then 4 else 10 + 2 * rank do
			local x = (t * (0.16 + 0.1 * hot) + i * 0.107) % 1
			local a = i * 2.4 + t * (0.25 + 0.8 * hot)
			local r = 1.5 + 1.1 * Ease.rand(i * 3.3) + (if heat > 1.9 and throw < 0.5 and ring > 0.02 and ring < 0.98 then 3.4 * Ease.outCubic(ring) else 0)
			local z = math.sin(a) * r * 0.7
			if z < 0 and not coming then
				z *= 0.2
				r += 0.8
			end
			local w = 0.05 + 0.06 * Ease.rand(i * 7)
			local at = spine * CFrame.new(math.cos(a) * r, -1.9 + 4.0 * x, z) * CFrame.Angles(t * 2 + i, t + i, i)
			local fade = math.sin(x * math.pi) ^ 0.5 * power
			-- it leaves as an ember and arrives as ash
			d:box(at, Vector3.new(w, w * 1.5, w * 0.4), if x < 0.4 then SUN elseif x < 0.7 then EMBER else IRON, fade, if x < 0.7 then nil else "smooth")
		end
		-- the light that comes out of the page when the little sun is up
		local dawn = c.bone("Dawn")
		local up = math.clamp((spine:PointToObjectSpace(dawn.Position).Y - 0.5) / 1.4, 0, 1)
		if up > 0.25 then
			Binding.rays(d, dawn * CFrame.new(0, 0, 0.16), 0.9, 1.5 + 1.3 * up, 11, 0.1, GOLD, 0.8 * (up - 0.2) * power, t * 0.3)
		end
		if open < 0.35 and heat > 0.5 then
			-- shut and burning: blades of light through the gap
			for i = 1, if d.low then 3 else 8 do
				local a = i * 0.79 + 0.3
				local long = (0.6 + 0.6 * Ease.rand(i * 4.1 + math.floor(t * 8))) * hot * 0.8
				local mid = spine * CFrame.new(0, math.sin(a) * 1.0, -0.88 + math.cos(a) * 0.9)
				d:beam(mid.Position, (mid * CFrame.new(0, math.sin(a) * long, math.cos(a) * long)).Position, 0.13, if i % 2 == 0 then SUN else EMBER, power)
			end
		end
		if throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- noon, in one straight line
			local far = 7.4 * Ease.outCubic(math.clamp(ring / 0.3, 0, 1))
			local fade = 1 - math.clamp((ring - 0.6) / 0.38, 0, 1)
			local from, to = spine * CFrame.new(0, 0, -0.7), spine * CFrame.new(0, 0, -0.7 - far)
			d:beam(from.Position, to.Position, 0.95 * fade, EMBER, 0.75 * power)
			d:beam(from.Position, to.Position, 0.5 * fade, GOLD, power)
			d:beam(from.Position, to.Position, 0.2 * fade, SUN, power)
			for i = 0, if d.low then 1 else 3 do
				local f = (t * 1.7 + i * 0.25) % 1
				local at = spine * CFrame.new(0, 0, -0.7 - far * f) * CFrame.Angles(math.pi / 2, 0, 0)
				d:ring(at, 0.5 + 0.6 * f, 0.1, if i % 2 == 0 then GOLD else EMBER, fade * (1 - f) * power)
			end
			spark(d, to, 1.5 * fade, power, t * 5)
		elseif throw > 1.6 and throw < 2.4 and ring > 0.01 and ring < 0.98 then
			-- pillars, one after another, each a little further away
			for i = 0, if d.low then 2 else 5 do
				local f = math.clamp((ring - i * 0.09) / 0.42, 0, 1)
				if f > 0 and f < 1 then
					local tall = 3.4 * math.sin(f * math.pi) ^ 0.6
					local side = if i % 2 == 0 then 1 else -1
					local at = spine * CFrame.new(side * (0.5 + 0.22 * i), -1.7, -1.6 - i * 1.0)
					d:beam(at.Position, (at * CFrame.new(0, tall, 0)).Position, 0.62 * (1 - 0.5 * f), EMBER, 0.85 * power)
					d:beam(at.Position, (at * CFrame.new(0, tall * 0.94, 0)).Position, 0.3 * (1 - 0.5 * f), SUN, power)
					d:ring(at * CFrame.new(0, 0.05, 0), 0.4 + 0.9 * f, 0.12, GOLD, (1 - f) * power)
				end
			end
		end
		if heat > 1.9 and throw < 0.5 and not coming then
			-- the sun as it was before they buried it
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			local back = spine * CFrame.new(0, 0.7, 2.6) * CFrame.Angles(math.pi / 2, 0, 0)
			d:disc(back, 2.5 * k, SUN, 0.9 * power)
			d:disc(back * CFrame.new(0, 0.08, 0), 2.9 * k, GOLD, 0.85 * power)
			d:disc(back * CFrame.new(0, 0.16, 0), 3.25 * k, EMBER, 0.8 * power)
			local n = if d.low then 8 else 16
			for i = 0, n - 1 do
				local a = i / n * 2 * math.pi + t * 0.25
				local long = (if i % 2 == 0 then 2.3 else 1.3) * k * (1 + 0.1 * math.sin(t * 6 + i * 2))
				local at = spine * CFrame.new(math.cos(a) * (3.3 * k + long / 2), 0.7 + math.sin(a) * (3.3 * k + long / 2), 2.7) * CFrame.Angles(0, 0, a - math.pi / 2)
				d:ball(at, Vector3.new(0.5, long, 0.16), if i % 2 == 0 then GOLD else EMBER, power)
			end
			-- and the bars that held it, flying
			for i = 0, if d.low then 2 else 5 do
				local a = i / 6 * 2 * math.pi + 0.5
				local far = 2.2 + 3.2 * math.clamp(ring, 0, 1)
				local at = spine * CFrame.new(math.cos(a) * far, 0.4 + math.sin(a) * far, 1.4) * CFrame.Angles(t * 5 + i, i, t * 4)
				d:box(at, Vector3.new(0.2, 1.5, 0.2), IRON, (1 - 0.7 * ring) * power, "metal")
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.3, EMBER, SUN)
		Binding.glow(d, c, GOLD, heat + 0.2 + 0.5 * up, power * (0.94 + 0.06 * math.sin(t * 7)))
	end)
end
