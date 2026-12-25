--!strict
-- Cinderbound: the book that burnt the first library and was never let go of. Two charred hands hold it open; every five levels they glow brighter.
-- Habit: the claws drum on its cover, and now and then it tries to snap shut on whoever reads it. Something looks out through the holes in the pages.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local SOOT, RUST, EMBER, CRIMSON = Color3.fromHex("140B0E"), Color3.fromHex("A8452A"), Color3.fromHex("FF5A26"), Color3.fromHex("E3203C")
local HOT, WHITE, SMOKE = Color3.fromHex("FFB347"), Color3.fromHex("FFF0CC"), Color3.fromHex("3A2E36")

-- ───── what the pages show ─────
-- the paper burns through, something looks out, and the hole grows shut again
local function hole(p: Ink.Pen, x: number, y: number, turn: number, t: number)
	local go = (t / 4.2 + turn) % 1
	local wide = math.sin(math.min(go * 1.25, 1) * math.pi) ^ 0.5 * 0.46
	if wide < 0.06 then
		return
	end
	p:oval(x, y, wide * 1.7, wide * 1.32, 14, EMBER, 1, 0.034, "neon")
	p:oval(x, y, wide * 1.46, wide * 1.08, 14, SOOT, 1, 0.046)
	if wide > 0.34 then
		local lid = if math.abs(go - 0.46) < 0.02 then 0.15 else 1
		local look = math.sin(t * 2.2 + turn * 9) * 0.05
		for i = -1, 1, 2 do
			p:oval(x + i * 0.13 + look, y + 0.02, 0.15, 0.17 * lid, i * -20, HOT, 1, 0.062, "neon")
		end
	end
end

-- the shelves of the first library. They burn from the floor up, every night, and every night they are back
local SPINES = { CRIMSON, HOT, RUST, Color3.fromHex("C77B3A"), Color3.fromHex("8E3B5E") }
local function shelves(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 5.5) % 1
	local fire = -0.95 + 2.7 * math.clamp(x / 0.62, 0, 1)
	local back = math.clamp((x - 0.72) / 0.22, 0, 1) * 10
	for row = 0, 1 do
		local y = -0.72 + row * 0.98
		l:line(-0.92, y - 0.05, 0.92, y - 0.05, 0.11, RUST, k)
		for i = 0, 4 do
			local n = row * 5 + i
			local h = 0.52 + 0.2 * Ease.rand(n * 3.3)
			local bx, tilt = -0.68 + i * 0.34, if n == 3 then -14 elseif n == 6 then 9 else 0
			local burnt = y + h * 0.7 < fire and back < n + 1
			l:box(bx, y + h / 2, 0.24 * k, h * k, tilt, if burnt then SOOT else SPINES[(n * 2) % 5 + 1], 1, 0.008)
			if burnt then
				l:box(bx + 0.05, y + h * 0.45, 0.05, h * 0.7, tilt + 6, EMBER, 0.6 + 0.4 * math.sin(t * 9 + n * 2), 0.02, "neon")
			end
		end
	end
	if fire < 1.35 and back == 0 then
		for i = -1, 1 do
			l:flame(i * 0.5, math.max(fire, -0.8) - 0.1, (0.62 + 0.14 * math.sin(t * 6 + i * 2)) * k, t + i, CRIMSON, EMBER, WHITE)
		end
	end
	hole(l, 0.16, -1.34, 0.1, t)
	-- its back door. Nobody has gone in since
	r:oval(0, 0.3, 1.24 * k, 1.5 * k, 0, SOOT, 1, 0.006)
	r:box(0, -0.42, 1.24 * k, 1.3 * k, 0, SOOT, 1, 0.006)
	r:arc(0, 0.32, 0.68, 0, 180, 6, 0.14, RUST, k)
	r:line(-0.68, 0.32, -0.68, -1.04, 0.14, RUST, k)
	r:line(0.68, 0.32, 0.68, -1.04, 0.14, RUST, k)
	r:line(-0.94, -1.1, 0.94, -1.1, 0.12, RUST, k)
	local out = math.clamp(math.sin(t * 0.9) * 2, 0, 1) -- how near it has come
	local look = math.sin(t * 1.3) * 0.13
	local lid = if (t * 0.4) % 1 > 0.94 then 0.12 else 1
	for i = -1, 1, 2 do
		local ex, ey = i * (0.2 + 0.05 * out) + look, 0.06 + 0.22 * out
		r:oval(ex, ey, (0.24 + 0.09 * out) * k, (0.2 + 0.08 * out) * lid * k, i * -24, HOT, 1, 0.024, "neon")
		r:oval(ex + look * 0.4, ey, 0.07, (0.2 + 0.06 * out) * lid * k, 0, SOOT, 1, 0.04)
		-- fingers round the door post
		for j = 0, 1 do
			r:petal(i * (0.78 - 0.06 * out), -0.24 - j * 0.24 + 0.1 * out, 0.34 * out, 0.12, if i == 1 then 196 else -16, EMBER, 1, 0.03, "neon")
		end
	end
	hole(r, -0.2, 1.4, 0.6, t)
end

-- everything it burnt is still inside: a house, a ship, a crown, a key. Drawn in fire, gone in ash
local KEPT: { { { { number } } } } = {
	{ { { -0.66, -0.8 }, { -0.66, 0.14 }, { 0, 0.82 }, { 0.66, 0.14 }, { 0.66, -0.8 }, { -0.66, -0.8 } }, { { -0.16, -0.8 }, { -0.16, -0.26 }, { 0.18, -0.26 }, { 0.18, -0.8 } } },
	{ { { -0.84, -0.3 }, { -0.5, -0.82 }, { 0.5, -0.82 }, { 0.84, -0.3 }, { -0.84, -0.3 } }, { { 0, -0.3 }, { 0, 0.92 }, { 0.62, -0.06 }, { 0, -0.06 } } },
	{ { { -0.64, -0.62 }, { -0.84, 0.46 }, { -0.36, -0.04 }, { 0, 0.72 }, { 0.36, -0.04 }, { 0.84, 0.46 }, { 0.64, -0.62 }, { -0.64, -0.62 } } },
	{ { { 0, -0.9 }, { 0, 0.16 }, { -0.36, 0.44 }, { -0.24, 0.86 }, { 0.24, 0.86 }, { 0.36, 0.44 }, { 0, 0.16 } }, { { 0, -0.84 }, { 0.38, -0.84 } }, { { 0, -0.56 }, { 0.3, -0.56 } } },
}
local function thing(p: Ink.Pen, n: number, x: number, k: number, t: number)
	local gone = math.clamp((x - 0.66) / 0.26, 0, 1)
	for i, stroke in KEPT[n % #KEPT + 1] do
		local drawn = math.clamp((x - (i - 1) * 0.12) / 0.3, 0, 1) * k
		if gone < 1 and drawn > 0.02 then
			p:trace(stroke, 0.13, if gone > 0.1 then RUST else EMBER, drawn, 1 - gone, 0.012, "neon")
			if gone < 0.05 and i == 1 then
				p:trace(stroke, 0.05, WHITE, drawn, 1, 0.03, "neon")
			end
		end
		if gone > 0 then
			for j, q in stroke do
				if j % 2 == 1 or not p.low then
					local w = 0.16 * (1 - gone)
					p:oval(q[1] + math.sin(j * 3 + t * 3) * 0.2 * gone, q[2] + gone * (0.5 + 0.4 * Ease.rand(j * 7)), w, w, 0, if j % 2 == 0 then HOT else SMOKE, 1, 0.03)
				end
			end
		end
	end
end
local function kept(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local a, b = t / 3.4, t / 3.4 + 0.5
	thing(l, math.floor(a), a % 1, k, t)
	thing(r, math.floor(b) + 2, b % 1, k, t)
	hole(l, 0.2, 1.36, 0.35, t)
	hole(r, -0.16, -1.34, 0.85, t)
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- three scratches of the same claw
	local color = if rank >= 4 then Color3.fromHex("FFC98A") elseif rank >= 3 then HOT else EMBER
	for i = 0, 2 do
		local a = 18 + i * 27
		local long = if i == 1 then 0.62 else 0.44
		p:petal(x + out * 0.04, y + up * 0.04, long, 0.1, math.deg(math.atan2(-up * math.sin(math.rad(a)), -out * math.cos(math.rad(a)))), color, 1, 0.012, "neon")
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- a scrap of page that is still burning
	local cf = at * CFrame.Angles(math.sin(t * 2.4 + i) * 0.6, math.sin(t * 1.7 + i * 2) * 0.8, t * 0.9 + i)
	d:box(cf, Vector3.new(w * 0.66, w * 0.84, 0.03), SMOKE, a, "smooth")
	d:box(cf * CFrame.new(w * 0.32, 0, 0), Vector3.new(w * 0.12, w * 0.9, 0.05), if i % 2 == 0 then EMBER else HOT, a)
	d:box(cf * CFrame.new(-w * 0.06, w * 0.38, 0), Vector3.new(w * 0.7, w * 0.1, 0.05), EMBER, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local bound, lit, crowned, white = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		char = "2B2127", charPale = "43343B", charDeep = "1A1216", skin = "382A30", skinPale = "55414A",
		crack = if white then "FF8A24" elseif lit then "FF5A26" else "B83A22", iron = "57505A", ironPale = "7A7280",
		link = if white then "FF9A2A" elseif bound then "E2592E" else "6A4A48", claw = if white then "FF9C2E" elseif lit then "FF8A30" else "F0642C", clawHot = if white then "FFE3A0" else "FFC66B",
		iris = if white then "FFA22E" elseif lit then "FF6A2A" else "D9432A", crimson = "C21E3A",
		page = "6E3034", pageEdge = "2A1B1D", pageLine = "FF6A2A",
	})
	local b = Binding.new(s, { w = 1.72, thick = 0.54, pw = 1.36, ph = 2.0, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 2 })
	local wood: any = { mat = "wood" }
	local wood2: any = { mat = "wood", d = 2, shadow = false }
	local metal: any = { mat = "metal" }
	local glow: any = { mat = "neon", shadow = false, line = false }
	local glow2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local hot: any = { mat = "neon", shadow = false }
	local chainLook: any = if bound then { mat = "neon", shadow = false } else { mat = "metal", shadow = false }
	local chainLook2: any = if bound then { mat = "neon", shadow = false, d = 2 } else { mat = "metal", shadow = false, d = 2 }

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		-- a board burnt to charcoal: black blocks, and the fire still showing between them. The lower corner is gone
		p:plate(0.06, -1.1, 1.36, 1.1, 0.06, 0.07, "crack", glow)
		p:plate(1.3, -0.5, 1.62, 1.02, 0.06, 0.07, "crack", glow)
		for i, q in {
			{ 0.02, 0.74, 0.54, 1.14 }, { 0.6, 0.8, 1.1, 1.16 }, { 1.16, 0.7, 1.7, 1.08 },
			{ 0.02, 0.06, 0.38, 0.69 }, { 0.44, -0.44, 1.22, 0.75 }, { 1.28, 0.02, 1.76, 0.65 },
			{ 0.02, -0.6, 0.38, 0.01 }, { 1.28, -0.58, 1.68, -0.03 },
			{ 0.02, -1.16, 0.46, -0.65 }, { 0.52, -1.18, 0.96, -0.5 }, { 1.02, -1.04, 1.4, -0.63 },
		} do
			p:plate(q[1], q[2], q[3], q[4], 0.06 + (if i % 3 == 0 then 0.02 else 0), 0.17, if i % 4 == 2 then "charPale" elseif i % 3 == 0 then "charDeep" else "char", if i == 1 or i == 4 or i == 7 or i == 9 or i == 11 then wood2 else wood)
		end
		-- no straight edge is left: splinters all round
		for i, q in {
			{ { 0.52, 1.1 }, { 0.14, 1.1 }, { 0.5, 1.46 } }, { { 0.62, 1.12 }, { 1.12, 1.12 }, { 0.68, 1.62 } }, { { 1.7, 1.04 }, { 1.14, 1.04 }, { 1.76, 1.5 } },
			{ { 0.46, -1.12 }, { 0.06, -1.12 }, { 0.42, -1.42 } }, { { 0.54, -1.14 }, { 0.98, -1.14 }, { 0.6, -1.58 } },
		} do
			if i > 3 or not crowned then
				p:corner(q[1], q[2], q[3], 0.06, 0.15, if i % 2 == 0 then "charPale" else "char", if i == 1 or i == 4 then wood2 else wood)
			end
		end
		-- where the corner burnt away the edge is still alight
		for i, q in { { 1.42, -1.02, 1.62, -0.62, 0.17 }, { 1.0, -1.2, 1.36, -1.02, 0.13 } } do
			p:oval(q[1], q[2], q[3], q[4], q[5], 0.06, 0.12, "crack", if i == 1 then glow else glow2)
		end
		-- its lock is an eye, and the keyhole looks around
		local x, y = 0.83, 0.15
		p:disc(x, y, 1.02, 0.17, 0.08, "iron", metal)
		p:disc(x, y, 0.8, 0.2, 0.08, "charDeep")
		p:disc(x, y, 0.62, 0.225, 0.07, "iris", hot)
		s:bone("Pupil" .. F, p.bone, { side * x, y, 0.27 })
		local pupil = Binding.pen(s, "Pupil" .. F, side)
		pupil:disc(0, 0.09, 0.2, 0, 0.04, "charDeep", { shadow = false, line = false })
		pupil:tri({ 0, 0.14 }, { -0.1, -0.22 }, { 0.1, -0.22 }, 0, 0.04, "charDeep", { shadow = false, line = false })
		-- the chain runs through it from corner to corner
		for i, q in { { 0.2, -0.98 }, { 0.42, -0.62 }, { 1.24, 0.72 }, { 1.44, 1.06 } } do
			local flat = i % 2 == 0
			p:oval(q[1] - 0.12, q[2] - 0.2, q[1] + 0.12, q[2] + 0.2, if flat then 0.11 else 0.27, 0.21, if flat then 0.2 else 0.09, "link", if i == 1 or i == 4 then chainLook else chainLook2)
			if not flat then
				p:oval(q[1] - 0.07, q[2] - 0.12, q[1] + 0.07, q[2] + 0.12, 0.11, 0.225, 0.09, "charDeep", { shadow = false, line = false })
			end
		end
		if bound then
			-- iron corners with a nail in each
			p:corner({ 0.04, 1.22 }, { 0.62, 1.22 }, { 0.04, 0.62 }, 0.17, 0.05, "ironPale", metal)
			p:corner({ 1.74, 1.18 }, { 1.2, 1.18 }, { 1.74, 0.56 }, 0.17, 0.05, "ironPale", metal)
			p:corner({ 0.04, -1.24 }, { 0.62, -1.24 }, { 0.04, -0.66 }, 0.17, 0.05, "ironPale", metal)
			p:dome(0.22, 1.05, 0.13, 0.19, 0.06, "link", chainLook2)
			p:dome(1.56, 1.0, 0.13, 0.19, 0.06, "link", chainLook2)
		end

		-- ───── the hand ─────
		-- back of the hand on the cover, wrist going down into nothing
		p:oval(1.46, -0.72, 1.6, 0.6, 0.52, 0.24, 0.24, "skin", wood)
		p:vine({ { 1.5, -0.5, 0.2, 0.52 }, { 1.7, -1.1, 0.16, 0.44 }, { 1.62, -1.86, 0.12, 0.46 } }, 2, "skin", wood)
		p:oval(1.64, -0.86, 1.72, -1.26, 0.09, 0.34, 0.08, "crack", glow2)
		-- the cuff did not hold it either
		p:rod(1.695, -1.44, 1.655, -1.7, 0.62, 0.12, "iron", metal)
		p:rod(1.69, -1.5, 1.68, -1.56, 0.68, 0.12, "ironPale", { mat = "metal", d = 2, shadow = false })
		p:oval(1.4, -0.5, 1.46, 0.36, 0.08, 0.35, 0.05, "crack", glow2)
		for i = 1, 4 do
			local fy = 0.94 - i * 0.44 + side * 0.07 -- the two hands fold into each other when the book is shut
			local name = F .. i
			s:bone(name, p.bone, { side * 1.84, fy, 0.08 })
			local q = Binding.pen(s, name, side)
			local long = if i == 2 or i == 3 then 1 else 0.86
			q:oval(-0.36, -0.03, 0.18, 0.03, 0.21, 0.09, 0.2, "skin", wood2)
			q:vine({ { 0.09, 0.03, 0.06, 0.23 }, { 0.03, 0.0, -0.4, 0.18 } }, 1, "skin", wood)
			q:dome(0.08, 0.03, 0.26, 0.02, 0.16, if lit then "crack" else "skinPale", if lit then glow2 else wood2)
			q:spike(0.08, 0.02, -0.62 * long, -0.12, 0.24, -0.4, "claw", hot)
			q:spike(-0.02, 0.0, -0.5 * long, -0.095, 0.09, -0.47, "clawHot", glow2)
		end
		-- thumb, up over the lower edge
		s:bone(F .. "5", p.bone, { side * 1.12, -1.34, 0.06 })
		local q = Binding.pen(s, F .. "5", side)
		q:vine({ { 0.5, 0.2, 0.16, 0.24 }, { 0.12, -0.14, 0.04, 0.26 }, { 0.0, -0.02, -0.3, 0.18 } }, 2, "skin", wood2)
		q:spike(0.02, -0.08, -0.14, 0.52 , 0.24, -0.38, "claw", hot)

		if crowned then
			-- black flames stand on the top edge
			for i, c in { { 0.3, 1.1, 0.12, 1.86, 0.36 }, { 0.84, 1.26, 0.9, 2.3, 0.44 }, { 1.42, 1.06, 1.78, 1.94, 0.4 } } do
				p:spike(c[1], c[2], c[3], c[4], c[5], 0.02, "char", wood, 0.16)
				p:spike(c[1], c[2] + 0.04, c[1] + (c[3] - c[1]) * 0.72, c[2] + (c[4] - c[2]) * 0.72, c[5] * 0.42, 0.02, "crack", { mat = "neon", shadow = false, line = false, d = if i == 2 then 1 else 2 }, 0.2)
			end
		end
		if white then
			-- wings of pages that never finished burning
			s:bone("Wing" .. F, p.bone, { side * 1.5, 0.1, 0.36 })
			local w = Binding.pen(s, "Wing" .. F, side)
			for i, c in { { 1.7, 1.62, 0.78 }, { 2.05, 0.66, 0.74 }, { 1.78, -0.3, 0.62 } } do
				w:spike(0.1, 0.12 - i * 0.12, c[1], c[2], c[3], 0.07 * i, if i % 2 == 0 then "charPale" else "char", wood, 0.09)
				w:shard(0.5, 0.2 - i * 0.12 + c[2] * 0.2, c[1] * 1.02, c[2] * 1.02, -0.16, 0.07 * i - 0.07, "crack", { mat = "neon", shadow = false, line = false, d = if i < 3 then 1 else 2 })
			end
		end
	end)

	-- spine: one burnt beam in iron bands
	s:cyl("Spine", 0.56, 2.42, { 0, 0, 0.1 }, "char", wood)
	for i, y in { 1.08, 0.38, -0.38, -1.08 } do
		s:cyl("Spine", 0.66, 0.15, { 0, y, 0.1 }, "iron", { mat = "metal", d = if i == 1 or i == 4 then 1 else 2 })
	end
	b.S:bar(0, 0.46, 0.05, 1.0, 0.05, 0.38, 0.04, "crack", glow2)
	b.S:bar(-0.03, -0.3, 0.02, 0.3, 0.05, 0.38, 0.04, "crack", glow2)
	b.S:bar(0.02, -1.0, -0.05, -0.46, 0.05, 0.38, 0.04, "crack", glow2)

	-- the end of the chain it broke
	local chain = s:chain("Chain", "Spine", 4, { 0, -1.24, 0.1 }, { 0, -0.25, 0 })
	for i, bone in chain do
		s:ball(bone, { if i % 2 == 0 then 0.1 else 0.22, 0.34, if i % 2 == 0 then 0.22 else 0.1 }, { 0, -0.12, 0 }, "link", chainLook)
	end
	local lock = Binding.pen(s, "Chain4", 1)
	lock:arc(0, -0.38, 0.17, -20, 130, 4, 0.09, 0, 0.1, "iron", { mat = "metal", d = 2 })
	lock:plate(-0.24, -0.84, 0.24, -0.42, 0, 0.18, "iron", metal)
	lock:disc(0, -0.6, 0.15, -0.09, 0.03, "crack", glow2)
	s:sway(chain, { stiff = 42, damp = 4.2, lift = 46, wind = 6 })

	if crowned then
		-- from level 15 two more ends have found out how to stand up by themselves
		for side = -1, 1, 2 do
			local F = if side == 1 then "SnakeF" else "SnakeB"
			s:bone(F .. 1, "Spine", { side * 0.2, -1.36, 0.34 })
			s:bone(F .. 2, F .. 1, { side * 0.98, -0.62, 0.04 })
			s:bone(F .. 3, F .. 2, { side * 1.06, 0.26, 0 })
			for i, run in { { 0.98, -0.62 }, { 1.06, 0.26 }, { 0.5, 1.1 } } do
				local bone = F .. i
				for j = 0, 1 do
					local f = (j + 0.5) / 2
					local flat = j == 1
					local a = math.deg(math.atan2(run[2], side * run[1]))
					s:ball(bone, { 0.58, if flat then 0.11 else 0.25, if flat then 0.25 else 0.11 }, { side * run[1] * f, run[2] * f, 0 }, "link", { mat = "neon", shadow = false, rot = { 0, 0, a } })
				end
			end
			local tip = Binding.pen(s, F .. 3, side)
			tip:spike(0.48, 1.0, 0.42, 1.66, 0.26, 0, "claw", hot, 0.1)
			tip:spike(0.52, 1.06, 0.12, 1.24, 0.17, 0, "claw", { mat = "neon", shadow = false, d = 2 }, 0.1)
		end
	end

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z what is thrown: 1 the chain, 2 three claws
	-- how hard the hands hold on: 0 as built, 1 clenched, below 0 let go
	local function grip(o: any, g: number): any
		for i = 1, 4 do
			local a = g * (if g < 0 then 62 else 16) * (1 + 0.1 * i)
			o["F" .. i] = { 0, a, 0 }
			o["B" .. i] = { 0, -a, 0 }
		end
		o.F5 = { g * (if g < 0 then -58 else -12), 0, 0 }
		o.B5 = { g * (if g < 0 then -58 else -12), 0, 0 }
		return o
	end
	-- fingers that wait: four taps of one hand
	local function drum(list: { any }, hand: string, at: number, round: number)
		local k = if hand == "F" then 1 else -1
		for n = 0, round - 1 do
			for i = 4, 1, -1 do
				local when = at + n * 0.46 + (4 - i) * 0.075
				table.insert(list, { when, { [hand .. i] = { 0, 0, 0 } } })
				table.insert(list, { when + 0.1, { [hand .. i] = { 0, -30 * k, 0 } }, e = "out" })
				table.insert(list, { when + 0.17, { [hand .. i] = { 0, 5 * k, 0 } }, e = "in" })
				table.insert(list, { when + 0.23, { [hand .. i] = { 0, 0, 0 } } })
			end
		end
	end
	local eyes: { { any } } = { { "PupilF", "x", 0.09, 3 }, { "PupilB", "x", 0.09, 3 }, { "PupilF", "y", 0.05, 1.5, 0.2 }, { "PupilB", "y", 0.05, 1.5, 0.2 } }
	local function alive(more: { { any } }): { { any } }
		for _, w in eyes do
			table.insert(more, w)
		end
		if white then
			for i, bone in { "WingF", "WingB" } do
				local k = if i == 1 then 1 else -1
				table.insert(more, { bone, "ry", 9 * k, 3, 0.1 })
				table.insert(more, { bone, "rz", 5 * k, 3 })
			end
		end
		if crowned then
			for i, bone in { "SnakeF", "SnakeB" } do
				for j = 1, 3 do
					table.insert(more, { bone .. j, "rz", 5 + 3 * j, 3, i * 0.5 - j * 0.14 })
					table.insert(more, { bone .. j, "ry", 6 + 2 * j, 2, i * 0.3 - j * 0.12 })
				end
			end
		end
		return more
	end

	local quiet: { any } = {
		{ 0, { open = 1, pitch = 11, spark = { 0, 0, 0 } } }, { 1.5, { open = 1.05, pitch = 13, y = 0.04, spark = { 0.1, 0, 0 } }, e = "smooth" }, { 3, { open = 1, pitch = 11, spark = { 0, 0, 0 } }, e = "smooth" },
	}
	drum(quiet, "B", 1.5, 2)
	drum(quiet, "F", 2.7, 1)
	-- it wants to shut. The hands think about it
	for _, m in {
		{ 4.55, { open = 1.02, pitch = 11, spark = { 0, 0, 0 } }, e = "smooth" }, { 4.72, grip({ open = 0.62, pitch = 5, z = -0.1, roll = 2, spark = { 0.9, 0, 0 } }, 0.2), e = "in" }, { 4.86, grip({ open = 0.78, pitch = 8, roll = -2, spark = { 0.6, 0, 0 } }, 1), e = "out" },
		{ 5.0, grip({ open = 0.68, pitch = 6, roll = 1.5, spark = { 0.7, 0, 0 } }, 0.9), e = "in" }, { 5.3, grip({ open = 1.12, pitch = 13, roll = 0, spark = { 0.3, 0, 0 } }, 1), e = "back" }, { 6, grip({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0), e = "smooth" },
	} do
		table.insert(quiet, m)
	end
	b:film("idle", { length = 6, loop = true, cues = { { 1.65, "tap" }, { 1.72, "tap" }, { 1.80, "tap" }, { 1.88, "tap" }, { 2.11, "tap" }, { 2.19, "tap" }, { 2.26, "tap" }, { 2.33, "tap" }, { 2.85, "tap" }, { 2.93, "tap" }, { 3.00, "tap" }, { 3.08, "tap" }, { 4.68, "snap" }, { 4.84, "chain" } }, waves = b:flutter(2.4, 1.5, alive({ { "Book", "y", 0.09, 3 }, { "Book", "ry", 3, 6, 0.1 }, { "Book", "rz", 1.2, 3, 0.3 } })) }, Ink.turning(b, 6, quiet, { { 0.5, 1, 0.8 }, { 3.3, 1, 0.8 } }))

	-- shut: the hands are folded over it, and drum
	local shut: { any } = { { 0, grip({ open = 0 }, 0.3) } }
	drum(shut, "F", 0.8, 2)
	for _, m in { { 2.6, grip({ open = 0, spark = { 0, 0, 0 } }, 0.3) }, { 2.75, grip({ open = 0.1, roll = 2, spark = { 0.9, 0, 0 } }, -0.1), e = "out" }, { 2.9, grip({ open = 0, roll = -1, spark = { 0.5, 0, 0 } }, 1), e = "in" }, { 3.6, grip({ open = 0, spark = { 0, 0, 0 } }, 0.3) }, { 4.5, grip({ open = 0 }, 0.3) } } do
		table.insert(shut, m)
	end
	b:film("rest", { length = 4.5, loop = true, waves = alive({ { "Book", "y", 0.07, 4.5 }, { "Book", "ry", 5, 4.5 } }) }, shut)

	-- falls out of the sky like something thrown out of heaven, and the hands tear it open
	b:film("appear", { length = 1.35, fade = 0 }, {
		{ 0, grip({ open = 0, y = 7, yaw = -40, roll = 70, spark = { 2.6, 0, 0 } }, 1) }, { 0.34, grip({ open = 0, y = -0.55, yaw = 0, roll = 0, spark = { 2.6, 0, 0 } }, 1), e = "in" }, { 0.42, grip({ open = 0, y = -0.62, roll = 5, spark = { 2, 0.15, 0 } }, 1) }, { 0.62, grip({ open = 0, y = 0.1, roll = -4, spark = { 1.6, 0.6, 0 } }, 1), e = "out" },
		{ 0.76, grip({ open = 0.06, y = 0.12, roll = 5, spark = { 2, 0.8, 0 } }, 1) }, { 0.86, grip({ open = 0, y = 0.12, roll = -5, spark = { 2.2, 0.95, 0 } }, 1) }, { 1.02, grip({ open = 1.3, y = 0.1, pitch = 2, spark = { 3, 0, 0 } }, 0.6), e = "back" }, { 1.35, grip({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0), e = "smooth" },
	})
	-- one bite
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, grip({ open = 1, pitch = 11 }, 0) }, { 0.08, grip({ open = 1.24, pitch = 20, z = 0.16 }, -0.45), e = "out" }, { 0.17, grip({ open = 0.3, pitch = -4, z = -0.34, spark = { 1.4, 0, 0 } }, 1), e = "in" }, { 0.28, grip({ open = 1.06, pitch = 8, z = -0.1, spark = { 0.8, 0.3, 0 } }, 0.3), e = "out" }, { 0.42, grip({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- lashes out with its own chain
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05 }, {
		{ 0, grip({ open = 1, pitch = 11 }, 0) }, { 0.26, grip({ open = 0.7, pitch = 26, yaw = 24, z = 0.4, spark = { 1, 0, 1 } }, 0.8), e = "out" }, { 0.4, grip({ open = 1.32, pitch = -12, yaw = -16, z = -0.5, spark = { 2.2, 0.3, 1 } }, -0.3), e = "in" }, { 0.62, grip({ open = 1.2, pitch = -6, yaw = -8, z = -0.36, spark = { 1.8, 0.7, 1 } }, 0.4) }, { 1, grip({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- lets go of itself for one swipe
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06 }, {
		{ 0, grip({ open = 1, pitch = 11 }, 0) }, { 0.26, grip({ open = 1.36, pitch = 24, roll = -26, y = 0.24, z = 0.3, spark = { 1.2, 0, 2 } }, -1), e = "out" }, { 0.45, grip({ open = 0.86, pitch = -14, roll = 38, z = -0.6, spark = { 2.4, 0.2, 2 } }, 1), e = "in" }, { 0.7, grip({ open = 1.26, pitch = -4, roll = 22, z = -0.4, spark = { 1.6, 0.6, 2 } }, -0.6), e = "out" }, { 1.0, grip({ open = 1.08, pitch = 6, roll = -4, spark = { 0.6, 1, 0 } }, 0.8), e = "smooth" }, { 1.4, grip({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	-- the hands press it shut, it cracks, and they rip it open from both sides
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5 }, {
		{ 0, grip({ open = 1, pitch = 11 }, 0) }, { 0.2, grip({ open = 1.2, pitch = 14, y = 0.1, spark = { 0.4, 0, 0 } }, -0.7), e = "out" }, { 0.4, grip({ open = 0, y = -0.1, pitch = 0, spark = { 1, 0, 0 } }, 1), e = "in" },
		{ 0.56, grip({ open = 0.05, y = -0.08, roll = 5, spark = { 1.3, 0, 0 } }, 0.8) }, { 0.7, grip({ open = 0, y = -0.06, roll = -6, spark = { 1.6, 0, 0 } }, 1) }, { 0.84, grip({ open = 0.08, y = 0, roll = 7, spark = { 1.9, 0, 0 } }, 0.7) }, { 0.96, grip({ open = 0, y = 0.06, roll = -7, spark = { 2.2, 0, 0 } }, 1) }, { 1.12, grip({ open = 0.12, y = 0.2, roll = 6, spark = { 2.6, 0, 0 } }, 0.6) },
		{ 1.32, grip({ open = 0, y = 0.34, roll = 0, z = 0.2, spark = { 2.8, 0, 0 } }, 1), e = "smooth" }, { 1.5, grip({ open = 1.42, y = 0.5, z = -0.3, pitch = -12, spark = { 3.6, 0.05, 0 } }, -1), e = "back" }, { 1.95, grip({ open = 1.3, y = 0.45, pitch = -5, spark = { 3.2, 0.6, 0 } }, -0.7) }, { 2.5, grip({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, grip({ open = 1, pitch = 11 }, 0) }, { 0.3, grip({ open = 0.3, y = -0.5, pitch = 14, spark = { 0.8, 0, 0 } }, 1), e = "in" }, { 0.5, grip({ open = 0.36, y = -0.46, roll = 4, spark = { 1.4, 0, 0 } }, 1) }, { 0.66, grip({ open = 0.3, y = -0.42, roll = -4, spark = { 1.8, 0, 0 } }, 1) },
		{ 0.94, grip({ open = 1.4, y = 0.9, pitch = -8, spark = { 3, 0.1, 0 } }, -1), e = "back" }, { 1.5, grip({ open = 1.22, y = 1.0, pitch = -2, spark = { 2.8, 0.8, 0 } }, -0.5), e = "smooth" }, { 2.5, grip({ open = 1.3, y = 1.1, pitch = -4, spark = { 3, 1, 0 } }, -0.7), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, grip({ open = 1, pitch = 11 }, 0) }, { 0.18, grip({ open = 1.2, y = 0.1, pitch = 14 }, -0.8), e = "out" }, { 0.36, grip({ open = 0, y = -0.08, pitch = 0, spark = { 1, 0, 0 } }, 1), e = "in" }, { 0.48, grip({ open = 0.05, y = 0.02, roll = 3, spark = { 0.5, 0, 0 } }, 0.6), e = "out" }, { 0.7, grip({ open = 0 }, 0.3), e = "in" },
	})

	-- ───── aura: embers that eat along the paper, smoke, and what it throws ─────
	local UP = CFrame.Angles(math.pi / 2, 0, 0)
	local main, light = if white then HOT else EMBER, if white then WHITE else HOT
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { shelves, kept }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = CRIMSON })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		-- embers eat along the outer edges of both pages, up one side and down the other
		for _, side in { 1, -1 } do
			local cover = c.bone(if side == 1 then "CoverF" else "CoverB")
			for i = 1, if d.low then 1 else 3 do
				local x = (t * 0.16 + i / 3 + side * 0.12) % 1
				local y = (x - 0.5) * 1.94
				local w = 0.06 + 0.02 * math.sin(t * 11 + i * 3)
				d:box(cover * CFrame.new(side * 1.36, y, -0.22), Vector3.new(w, 0.34, 0.2), main, power)
			end
			-- smoke comes off the wrist: there is nobody below it
			local wrist = (cover * CFrame.new(side * 1.63, -1.96, 0.12)).Position
			for i = 1, if d.low then 1 else 2 do
				local x = (t * 0.5 + i / 2 + side * 0.2) % 1
				d:ball(wrist + Vector3.new(math.sin(t + i * 3) * 0.14 * x, -0.5 * x, 0), 0.3 * (1 - x) + 0.08, SMOKE, (1 - x) * 0.7 * power, "smooth")
			end
			d:ball(wrist, Vector3.new(0.3, 0.16 + 0.05 * math.sin(t * 9 + side), 0.3), main, power)
			if lit and not d.low then
				-- the tips of the claws burn
				for i = 1, 4 do
					local tip = (c.bone((if side == 1 then "F" else "B") .. i) * CFrame.new(-side * 0.5, -0.06, -0.46)).Position
					d:cone(CFrame.new(tip) * CFrame.Angles(0, 0, math.sin(t * 8 + i * 2) * 0.2), 0.07, 0.26 + 0.08 * math.sin(t * 13 + i * 2.4) + 0.12 * math.min(heat, 2), main, 0.8 * power)
				end
			end
		end
		-- fire in the gutter, as high as it is angry
		local size = 0.55 + 0.4 * math.min(heat, 3) + 0.05 * rank
		if open > 0.3 then
			Binding.flame(d, (spine * CFrame.new(0, -0.92, -0.5)).Position, size, t, 1, main, light, power * open)
			if heat > 0.5 and not d.low then
				Binding.flame(d, (spine * CFrame.new(0.3, -0.86, -0.55)).Position, size * 0.7, t, 4, CRIMSON, main, power * open)
				Binding.flame(d, (spine * CFrame.new(-0.3, -0.86, -0.55)).Position, size * 0.74, t, 7, CRIMSON, main, power * open)
			end
		elseif heat > 0.7 then
			-- shut, and it shows through every crack
			for i = 1, if d.low then 2 else 6 do
				local a = i * 1.05 + 0.4
				local long = (0.5 + 0.5 * Ease.rand(i * 4.1 + math.floor(t * 14))) * math.min(heat, 3) * 0.7
				local mid = spine * CFrame.new(0, math.sin(a) * 0.9, -0.86 + math.cos(a) * 0.86)
				d:beam(mid.Position, (mid * CFrame.new(0, math.sin(a) * long, math.cos(a) * long)).Position, 0.12, light, power)
			end
		end
		-- sparks and smoke above it
		d:motes(spine * CFrame.new(0, -0.4, 0), t, { n = 5 + rank, radius = 1.9, height = 3, color = main, size = 0.1, period = 2.2, alpha = power })
		for i = 1, if d.low then 1 else 3 do
			local x = (t * 0.36 + i / 3) % 1
			local from = (spine * CFrame.new((i - 2) * 0.9, 1.2, 0.2)).Position
			d:ball(from + Vector3.new(math.sin(t * 0.8 + i * 2) * 0.3 * x, x * 1.3, 0), Vector3.new(0.3 + 0.4 * x, 0.26 + 0.3 * x, 0.3 + 0.4 * x), SMOKE, math.sin(x * math.pi) * 0.45 * power, "smooth")
		end

		if throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- the chain, thrown: it runs out, cracks, and is pulled back
			local out = math.sin(math.min(ring * 1.25, 1) * math.pi)
			local n = if d.low then 5 else 11
			for i = 0, n - 1 do
				local f = i / (n - 1) * out
				local wave = math.sin(f * 7 - t * 16) * 0.42 * (1 - f)
				local at = spine * CFrame.new(wave, 0.1 + wave * 0.4, -0.6 - f * 5.4)
				d:ball(at * CFrame.Angles(0, 0, i * 1.57), Vector3.new(0.36, 0.14, 0.52), if i % 3 == 0 then light else main, power)
			end
			d:cone((spine * CFrame.new(0, 0.1, -0.6 - out * 5.5)) * CFrame.Angles(-math.pi / 2, 0, 0), 0.26, 0.8, light, power)
		elseif throw > 1.6 and ring > 0.02 and ring < 0.98 then
			-- three cuts, side by side
			for i = -1, 1 do
				local go = math.clamp(ring * 2.2 - (i + 1) * 0.12, 0, 1)
				local cf = spine * CFrame.new(i * 0.5, i * -0.34, -1.5 - 0.7 * go) * CFrame.Angles(0, 0, math.rad(-34)) * UP
				d:ring(cf, 1.7 + 0.5 * go, 0.36 * (1 - ring), main, (1 - ring) * power, 140 * go + 10)
				d:ring(cf, 1.72 + 0.5 * go, 0.12 * (1 - ring), light, (1 - ring) * power, 130 * go + 8)
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- the hands it really belongs to
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.2, 0, 1))
			local shut = Ease.smooth(math.clamp(ring * 2, 0, 1)) -- they close when it strikes
			for _, side in { 1, -1 } do
				for i = 1, if d.low then 2 else 4 do
					local y = -1.5 + i * 0.8
					local far = 3.5 - 0.3 * math.abs(i - 2.6) + 0.12 * math.sin(t * 5 + i)
					local last: Vector3? = nil
					for j = 0, 5 do
						local f = j / 5 * k
						local over = math.sin(f * math.pi * 0.8)
						local at = (spine * CFrame.new(side * (far + 0.6 * over - (1.3 + 0.8 * shut) * f * f), y + 0.7 * over - 0.4 * f, 1.4 - 3.2 * f)).Position
						if last and (at - last).Magnitude > 0.02 then
							local w = 0.5 * (1 - j / 5.6)
							d:ball(CFrame.lookAt((last + at) / 2, at), Vector3.new(w, w, (at - last).Magnitude * 1.5), if j < 3 then CRIMSON elseif j < 5 then main else light, 0.92 * power * math.min(1, k * 2))
						end
						last = at
					end
				end
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + math.min(heat, 3) * 0.3, main, light)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 1.5), 2.9, -t * 0.5, math.clamp((heat - 1.9) / 1.1, 0, 1), CRIMSON, light, 7)
		Binding.glow(d, c, main, heat + 0.3, power * (0.9 + 0.1 * math.sin(t * 12)))
	end)
end
