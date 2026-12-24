--!strict
-- Serpent Ledger: the account book of Astaroth. No thread holds it together, a snake does. It wrote down everything you did.
-- Habit: the snake reads along, line by line, and weighs what it reads. Whoever walks past behind it is hissed at.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local BLACK, BRONZE, OLD = Color3.fromHex("0E1417"), Color3.fromHex("B8915A"), Color3.fromHex("7A5C34")
local VENOM, PALE, DEEP, DARK = Color3.fromHex("3CF0C0"), Color3.fromHex("B8FFE8"), Color3.fromHex("14806A"), Color3.fromHex("0B4A3F")
local UP = Vector3.new(0, 1, 0)

-- ───── what the pages show ─────
-- the balance. On one side somebody small, on the other everything he did. It never comes to rest
local function balance(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 7) % 1
	local lean = (math.sin(x * 2 * math.pi) * 0.7 + 0.24 * math.sin(t * 2.6) * (1 - x)) * 0.34 * k
	for i, p in { l, r } do
		local side = if i == 1 then 1 else -1
		-- the post stands in the gutter, one arm reaches over each page
		local y = 0.86 + side * lean * 0.9
		p:line(side * 1.02, 0.9, -side * 0.12, y, 0.13, BRONZE, 1, 0.012)
		p:oval(-side * 0.12, y, 0.2, 0.2, 0, VENOM, 1, 0.03, "neon")
		for j = -1, 1, 2 do
			p:line(-side * 0.12, y, -side * 0.12 + j * 0.46, y - 1.0, 0.045, OLD, 1, 0.01)
		end
		p:oval(-side * 0.12, y - 1.06, 1.16 * k, 0.24, 0, BRONZE, 1, 0.02)
		p:oval(-side * 0.12, y - 1.0, 0.9 * k, 0.1, 0, VENOM, 1, 0.03, "neon")
		p:line(side * 1.02, 1.0, side * 1.02, -1.3, 0.12, BRONZE, k, 0.012)
	end
	-- a knight, no bigger than a thumb. He gets smaller when he is found out
	local y = 0.86 + lean * 0.9 - 0.94
	l:oval(-0.12, y + 0.16, 0.26, 0.36, 0, PALE, k, 0.036, "neon")
	l:oval(-0.12, y + 0.44, 0.2, 0.2, 0, PALE, k, 0.04, "neon")
	l:line(0.06, y + 0.06, 0.12, y + 0.56, 0.05, VENOM, k, 0.044, "neon")
	-- and one page after another laid against him
	local yr, sheets = 0.86 - lean * 0.9 - 0.94, math.floor(x * 7)
	for i = 0, sheets do
		local fall = if i == sheets then (1 - (x * 7) % 1) ^ 2 * 0.9 else 0
		r:box(0.12 + 0.05 * math.sin(i * 4), yr + 0.05 + i * 0.09 + fall, 0.6, 0.07, math.sin(i * 7) * 5, if i % 2 == 0 then PALE else VENOM, k, 0.036, "neon")
	end
	-- the tally under it
	for i = 0, 4 do
		local p, n = if i < 2 then l else r, i % 2
		if x > 0.12 + i * 0.16 then
			if i < 4 then
				p:line(-0.6 + n * 0.34 + (if i > 1 then 0.1 else 0), -1.2, -0.52 + n * 0.34 + (if i > 1 then 0.1 else 0), -0.76, 0.09, VENOM, 1, 0.02, "neon")
			else
				r:line(-0.74, -1.14, 0.2, -0.82, 0.09, VENOM, math.clamp((x - 0.76) * 9, 0, 1), 0.03, "neon")
			end
		end
	end
end

-- a snake swims through both pages and eats what is written there. You can see it in its belly
local WAY: { { number } } = {}
for i = 0, 36 do
	local f = i / 36
	WAY[i + 1] = { -1.5 + f * 5.3, math.sin(f * 4.6 * math.pi) * 0.86 * (1 - 0.2 * f) }
end
local function onWay(f: number): (number, number)
	local x = math.clamp(f, 0, 1) * 36
	local i = math.min(math.floor(x), 35)
	local a, b = WAY[i + 1], WAY[i + 2]
	return a[1] + (b[1] - a[1]) * (x - i), a[2] + (b[2] - a[2]) * (x - i)
end
local MEALS = { { 0.16, 3 }, { 0.3, 7 }, { 0.43, 2 }, { 0.62, 9 }, { 0.75, 5 }, { 0.88, 1 } }
local function river(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local head = (t / 6.2) % 1 * 1.6
	local function put(x: number, y: number, fn: (Ink.Pen, number, number) -> ())
		-- left page -1 to 1, gutter, right page from 1.3
		if x > -1 and x < 1 then
			fn(l, x, y)
		elseif x > 1.3 and x < 3.3 then
			fn(r, x - 2.3, y)
		end
	end
	for _, m in MEALS do
		local x, y = onWay(m[1])
		if head < m[1] then
			put(x, y, function(p, px, py)
				p:letter(m[2], px, py, 0.62, VENOM, k, 1, 0.012, "neon")
			end)
		end
	end
	local n = if l.low then 10 else 22
	for i = n, 0, -1 do
		local f = head - i * 0.5 / n
		if f > 0 and f < 1 then
			local x, y = onWay(f)
			local x2, y2 = onWay(f + 0.012)
			local turn = math.deg(math.atan2(y2 - y, x2 - x))
			local fat = 0.27 * (1 - 0.72 * (i / n) ^ 1.6)
			local full = false
			for _, m in MEALS do
				-- a lump wanders down from the mouth
				local down = head - m[1]
				if down > 0 and math.abs((head - f) - down * 0.5) < 0.016 then
					full = true
				end
			end
			put(x, y, function(p, px, py)
				if i == 0 then
					local bite = 0
					for _, m in MEALS do
						bite = math.max(bite, 1 - math.abs(head - m[1]) / 0.05)
					end
					p:oval(px, py, 0.5, 0.36, turn, VENOM, k, 0.05, "neon")
					for j = -1, 1, 2 do
						p:petal(px + math.cos(math.rad(turn)) * 0.14, py + math.sin(math.rad(turn)) * 0.14, 0.34, 0.14, turn + j * (8 + 34 * bite), VENOM, k, 0.046, "neon")
						p:oval(px - math.sin(math.rad(turn)) * 0.1 * j, py + math.cos(math.rad(turn)) * 0.1 * j, 0.09, 0.09, 0, BLACK, k, 0.07)
					end
				else
					p:oval(px, py, 0.36, fat * (if full then 1.7 else 1), turn, if full then VENOM elseif i % 3 == 0 then BRONZE else DEEP, k, 0.03 + 0.0006 * (n - i), if i % 3 == 0 and not full then nil else "neon")
				end
			end)
		end
	end
end

-- what was, what is, what will be: the sand is venom, and it runs both ways
local function hour(p: Ink.Pen, k: number, t: number, x: number)
	local turn = Ease.smooth(math.clamp((x - 0.84) / 0.14, 0, 1)) * 180
	local c, s2 = math.cos(math.rad(turn)), math.sin(math.rad(turn))
	local function at(px: number, py: number): (number, number)
		return px * c - py * s2, px * s2 + py * c
	end
	local function line(ax: number, ay: number, bx: number, by: number, w: number, color: Color3, mat: string?)
		local x0, y0 = at(ax, ay)
		local x1, y1 = at(bx, by)
		p:line(x0, y0, x1, y1, w, color, k, 0.02, mat)
	end
	for i = -1, 1, 2 do
		line(-0.72, i * 1.02, 0.72, i * 1.02, 0.15, BRONZE)
		line(i * 0.56, 0.98, i * 0.07, 0, 0.06, PALE, "neon")
		line(i * 0.56, -0.98, i * 0.07, 0, 0.06, PALE, "neon")
	end
	local run = math.clamp(x / 0.8, 0, 1)
	for i = 0, 4 do
		-- the upper bulb empties from the top, the lower one fills from the floor
		local y = 0.16 + i * 0.17
		local left = math.min((1 - run) * 5 - i, 1)
		if left > 0 then
			local px, py = at(0, y)
			p:box(px, py, (0.1 + y * 0.98) * k, 0.18 * math.max(left, 0.3), turn, VENOM, 1, 0.014, "neon")
		end
		local grown = math.min(run * 5 - i, 1)
		if grown > 0 then
			local px, py = at(0, -0.9 + i * 0.17)
			p:box(px, py, (0.94 - i * 0.19) * grown * k, 0.18, turn, VENOM, 1, 0.014, "neon")
		end
	end
	if run < 1 then
		for i = 0, 2 do
			local f = (t * 2.2 + i / 3) % 1
			p:oval(math.sin(t * 9 + i) * 0.02, -0.7 * f, 0.07, 0.17, 0, PALE, k, 0.03, "neon")
		end
	end
end
local function hours(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	hour(l, k, t, (t / 5) % 1)
	hour(r, k, t, (t / 5 + 0.5) % 1)
end

-- what it earns, seen from the page side: fangs, one more for every rank
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	for i = 0, math.min(rank, 3) - 1 do
		local a = 24 + i * 24
		p:petal(x, y, 0.52 - 0.06 * i, 0.11, math.deg(math.atan2(-up * math.sin(math.rad(a)), -out * math.cos(math.rad(a)))), if i == 1 then BRONZE else VENOM, 1, 0.05, if i == 1 then nil else "neon")
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	-- a drop that does not know which way is down
	d:ball(at, Vector3.new(w * 0.36, w * (0.5 + 0.1 * math.sin(t * 7 + i)), w * 0.36), VENOM, a)
	d:ball(at * CFrame.new(0, w * 0.34, 0), Vector3.new(w * 0.14, w * 0.36, w * 0.14), VENOM, a)
	d:ball(at * CFrame.new(-w * 0.06, -w * 0.05, -w * 0.14), Vector3.new(w * 0.12, w * 0.2, w * 0.08), PALE, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local bound, lit, hooded, three = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		scale = "24332F", scaleDeep = "121A1A", scalePale = "3A5148", back = "182221", belly = "9A7B4C", bronze = "8F6F40", bronzePale = "B8915A", green = "4F8676",
		venom = if three then "5CFFD2" elseif lit then "3CF0C0" else "2AAE8C", venomDeep = "14705E", bone = "D8CDB2", dark = "0A0F11",
		page = "20302D", pageEdge = "0E1615", pageLine = "3CF0C0",
	})
	s:grain({ scale = "smooth", scalePale = "smooth", back = "smooth", bone = "limestone" })
	local b = Binding.new(s, { w = 1.7, thick = 0.52, pw = 1.36, ph = 2.0, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 } })
	local glow: any = { mat = "neon", shadow = false, line = false }
	local glow2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { d = 2, shadow = false }
	local metal: any = { mat = "metal" }
	local metal2: any = { mat = "metal", d = 2, shadow = false }

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		p:plate(0.02, -1.14, 1.68, 1.14, 0.03, 0.12, "scaleDeep")
		-- black scales, row over row, point down
		for row = 0, 4 do
			local y = 1.1 - row * 0.46
			for i = 0, 3 do
				local x = 0.24 + i * 0.42 + (if row % 2 == 1 then 0.18 else 0)
				if x < 1.62 then
					p:spike(x, y, x, y - 0.66, 0.5, 0.15 + 0.012 * (4 - row), if (i + row) % 3 == 0 then "scalePale" elseif (i + row) % 3 == 1 then "scale" else "back", if (i + row) % 2 == 0 then nil else two, 0.07)
				end
			end
		end
		-- a frame of old bronze, green where hands have been
		p:bar(1.7, -1.16, 1.7, 1.16, 0.12, 0.13, 0.12, "bronze", metal)
		p:bar(0.02, 1.16, 1.72, 1.16, 0.12, 0.13, 0.12, "bronze", metal)
		p:bar(0.02, -1.16, 1.72, -1.16, 0.12, 0.13, 0.12, "bronze", metal)
		p:bar(1.7, -0.5, 1.7, 0.2, 0.13, 0.14, 0.13, "green", metal2)
		p:bar(0.5, 1.16, 1.1, 1.16, 0.13, 0.14, 0.13, "green", metal2)
		-- the balance on the cover is a real one
		local x, y = 0.86, 0.5
		p:bar(x, -0.62, x, 0.62, 0.09, 0.3, 0.08, "bronzePale", metal)
		p:corner({ x, -0.62 }, { x + 0.26, -0.62 }, { x, -0.34 }, 0.3, 0.08, "bronzePale", metal2)
		p:corner({ x, -0.62 }, { x - 0.26, -0.62 }, { x, -0.34 }, 0.3, 0.08, "bronzePale", metal2)
		p:dome(x, y + 0.1, 0.22, 0.36, 0.08, "venom", glow)
		s:bone("Beam" .. F, p.bone, { side * x, y, 0.36 })
		local w = Binding.pen(s, "Beam" .. F, side)
		w:bar(-0.58, 0, 0.58, 0, 0.09, 0, 0.07, "bronzePale", metal)
		for i = -1, 1, 2 do
			local pan = `Pan{F}{i + 2}`
			s:bone(pan, "Beam" .. F, { i * 0.56, 0, 0.05 })
			local q = Binding.pen(s, pan, 1)
			q:bar(0, 0, -0.2, -0.46, 0.03, 0, 0.03, "bronze", metal2)
			q:bar(0, 0, 0.2, -0.46, 0.03, 0, 0.03, "bronze", metal2)
			q:oval(-0.26, -0.5, 0.26, -0.5, 0.15, 0, 0.2, "bronzePale", metal)
			q:oval(-0.17, -0.45, 0.17, -0.45, 0.09, 0.02, 0.16, "venom", glow)
		end
		if bound then
			-- bronze corners, each one a fang
			p:corner({ 1.76, 1.22 }, { 1.22, 1.22 }, { 1.76, 0.68 }, 0.24, 0.06, "bronzePale", metal)
			p:corner({ 1.76, -1.22 }, { 1.22, -1.22 }, { 1.76, -0.68 }, 0.24, 0.06, "bronzePale", metal)
			p:spike(1.6, 1.14, 1.98, 1.66, 0.24, 0.1, "bronzePale", metal, 0.1)
			p:spike(1.6, -1.14, 1.98, -1.66, 0.24, 0.1, "bronzePale", metal, 0.1)
		end
		-- ───── the snake lies around it, and holds ─────
		for i, y0 in { 0.86, 0.12, -0.66 } do
			local name = F .. i
			s:bone(name, p.bone, { side * 1.7, y0, 0.1 })
			local q = Binding.pen(s, name, side)
			local fat = 0.42 - 0.05 * i
			-- over the edge, from the back of the cover, and in under the page
			q:vine({ { -1.3, -0.5, 0.26, fat * 0.8 }, { -0.6, -0.26, 0.34, fat }, { -0.06, -0.08, 0.3, fat }, { 0.24, 0.02, 0.06, fat }, { 0.08, 0.1, -0.2, fat }, { -0.3, 0.2, -0.16, fat * 0.9 }, { -0.8, 0.32, 0.02, fat * 0.8 } }, 6, { "scale", "scalePale" }, { mat = "smooth" })
			q:vine({ { 0.32, 0.0, 0.1, fat * 0.44 }, { 0.2, 0.08, -0.26, fat * 0.44 }, { -0.16, 0.18, -0.34, fat * 0.4 } }, 2, "belly", two)
			q:oval(-0.6, -0.24, -0.1, -0.1, 0.09, 0.32 + fat * 0.5, 0.05, "venom", glow2)
			q:dome(0.22, 0.0, fat * 0.5, -0.02 + fat * 0.5, 0.08, "scalePale", two)
		end
	end)

	-- ───── spine: more snake ─────
	for i = 0, 6 do
		local y = 1.02 - i * 0.34
		s:ball("Spine", { 0.62 - 0.02 * i, 0.42, 0.58 }, { if i % 2 == 0 then 0.05 else -0.05, y, 0.14 }, if i % 2 == 0 then "scale" else "scalePale", { mat = "smooth", rot = { 0, 0, if i % 2 == 0 then 14 else -14 } })
		if i % 2 == 1 then
			s:ball("Spine", { 0.1, 0.24, 0.08 }, { 0, y, 0.44 }, "venom", glow2)
		end
	end
	-- the tail hangs out below and never stops
	local tail = s:chain("Tail", "Spine", 4, { 0, -1.24, 0.12 }, { 0, -0.27, 0 })
	for i, bone in tail do
		s:ball(bone, { 0.42 - 0.08 * i, 0.4, 0.4 - 0.08 * i }, { 0, -0.13, 0 }, if i % 2 == 0 then "scale" else "scalePale", { mat = "smooth" })
	end
	Binding.pen(s, "Tail4", 1):spike(0, -0.2, 0, -0.66, 0.16, 0, "bronzePale", metal, 0.08)

	-- a neck and a head. k: which way it leans, size, and how far the hood is out
	local function snake(name: string, at: { number }, k: number, z: number, hood: boolean)
		local last = "Spine"
		local step = { { k * 0.32, 0.34, 0.2 }, { k * 0.2, 0.32, 0.02 }, { k * 0.0, 0.2, -0.27 }, { k * -0.12, 0.0, -0.34 } }
		for i = 1, 4 do
			local from = if i == 1 then at else step[i - 1]
			s:bone(name .. i, last, { from[1] * (if i == 1 then 1 else z), from[2] * (if i == 1 then 1 else z), from[3] * (if i == 1 then 1 else z) })
			last = name .. i
			local to = step[i]
			local fat = (0.44 - 0.035 * i) * z
			s:curve(last, { { 0, -0.04, 0, fat * 1.05 }, { to[1] * z * 0.5, to[2] * z * 0.5, to[3] * z * 0.5, fat }, { to[1] * z, to[2] * z, to[3] * z, fat * 0.94 } }, 1, if i % 2 == 0 then "scalePale" else "scale", { mat = "smooth", long = 1.6 })
			s:ball(last, { fat * 0.66, 0.34 * z, 0.12 * z }, { to[1] * z * 0.5, to[2] * z * 0.5 - 0.04, to[3] * z * 0.5 - fat * 0.44 }, "belly", { d = if i % 2 == 1 then 1 else 2, shadow = false, rot = { math.deg(math.atan2(to[3], to[2])), 0, 0 } })
		end
		local h, j = name .. "Head", name .. "Jaw"
		s:bone(h, last, { step[4][1] * z, step[4][2] * z, step[4][3] * z })
		local function v(x: number, y: number, c: number): { number }
			return { x * z, y * z, c * z }
		end
		s:ball(h, v(0.52, 0.3, 0.6), v(0, 0.04, -0.06), "scale", { mat = "smooth" })
		s:ball(h, v(0.36, 0.2, 0.56), v(0, 0.02, -0.4), "scalePale", { mat = "smooth", rot = { -6, 0, 0 } })
		s:mirror(function(m)
			s:ball(h, v(0.12, 0.13, 0.2), v(m * 0.22, 0.12, -0.22), "venom", { mat = "neon", shadow = false, line = false, rot = { 0, m * -14, m * 24 } })
			s:ball(h, v(0.14, 0.08, 0.44), v(m * 0.2, 0.21, -0.16), "bronzePale", { mat = "metal", shadow = false, rot = { 8, m * -10, m * 20 } })
			-- fangs
			s:ball(h, v(0.06, 0.34, 0.07), v(m * 0.1, -0.16, -0.58), "bone", { shadow = false, rot = { -14, 0, 0 } })
			s:ball(h, v(0.09, 0.1, 0.3), v(m * 0.26, 0.12, 0.22), "bronze", { mat = "metal", d = 2, shadow = false, rot = { 24, m * 20, 0 } })
		end)
		s:bone(j, h, v(0, -0.07, -0.02))
		s:ball(j, v(0.34, 0.1, 0.62), v(0, -0.05, -0.28), "belly", { shadow = false })
		s:ball(j, v(0.2, 0.06, 0.4), v(0, 0.0, -0.26), "venom", glow2)
		s:bone(name .. "Tongue", j, v(0, 0.0, -0.5))
		s:box(name .. "Tongue", v(0.035, 0.025, 0.42), v(0, 0, -0.2), "venom", glow)
		s:box(name .. "Tongue", v(0.03, 0.025, 0.16), v(0.05, 0, -0.45), "venom", { mat = "neon", shadow = false, line = false, d = 2, rot = { 0, -34, 0 } })
		s:box(name .. "Tongue", v(0.03, 0.025, 0.16), v(-0.05, 0, -0.45), "venom", { mat = "neon", shadow = false, line = false, d = 2, rot = { 0, 34, 0 } })
		if hood then
			for m = -1, 1, 2 do
				local side = name .. (if m < 0 then "HoodL" else "HoodR")
				s:bone(side, name .. "3", v(m * 0.08, 0.04, 0.02))
				local q = Binding.pen(s, side, m)
				q:oval(0.0, -0.66 * z, 0.44 * z, 0.34 * z, 0.78 * z, 0.02, 0.1, "scale", { mat = "smooth" })
				q:oval(0.06, -0.46 * z, 0.4 * z, 0.22 * z, 0.46 * z, -0.05, 0.05, "venomDeep", { mat = "neon", shadow = false, line = false })
				q:oval(0.2 * z, -0.2 * z, 0.32 * z, 0.08 * z, 0.16 * z, -0.09, 0.05, "venom", glow)
			end
		end
	end
	snake("Now", { 0, 1.14, 0.12 }, 0, 1.12, hooded)
	if three then
		-- one for what was, one for what will be
		snake("Was", { 0.34, 0.86, 0.36 }, 1.5, 0.92, false)
		snake("Will", { -0.34, 0.86, 0.36 }, -1.5, 0.92, false)
	end

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z what is thrown: 1 a snake of light, 2 two fangs. 9 it uncoils
	-- g: the coils, 1 press, below 0 let go. back: the neck, above 0 it draws back, below 0 it strikes. jaw: how wide. lean: the balance
	type Extra = { yaw: number?, hood: number?, look: number? }
	local function coil(o: any, g: number, back: number, jaw: number, lean: number?, more: Extra?): any
		local e: Extra = more or {}
		for i = 1, 3 do
			o["F" .. i] = { 0, g * (if g < 0 then 40 else 10), g * (5 - 3 * i) }
			o["B" .. i] = { 0, -g * (if g < 0 then 40 else 10), -g * (5 - 3 * i) }
		end
		local a = lean or 0
		o.BeamF, o.BeamB = { 0, 0, a }, { 0, 0, -a }
		o.PanF1, o.PanF3, o.PanB1, o.PanB3 = { 0, 0, -a }, { 0, 0, -a }, { 0, 0, a }, { 0, 0, a }
		for n, name in if three then { "Now", "Was", "Will" } else { "Now" } do
			local yaw = (e.yaw or 0) * (if n == 1 then 1 else 0.6)
			o[name .. 1] = b:mid(o.open, { back * 0.7, if n == 1 then 0 else yaw * 0.3, 0 })
			o[name .. 2] = { back * 0.5, yaw * 0.4, 0 }
			o[name .. 3] = { back * -0.2, yaw * 0.3, 0 }
			o[name .. 4] = { back * -0.5, yaw * 0.3, 0 }
			o[name .. "Head"] = { back * -0.62 + jaw * 0.3 + (e.look or 0), 0, 0 }
			o[name .. "Jaw"] = { -jaw, 0, 0 }
		end
		if hooded then
			local h = e.hood or 0.5
			o.NowHoodL, o.NowHoodR = { 0, -60 * (1 - h), 0 }, { 0, 60 * (1 - h), 0 }
		end
		return o
	end
	local function alive(more: { { any } }, much: number): { { any } }
		for n, name in if three then { "Now", "Was", "Will" } else { "Now" } do
			for i = 1, 4 do
				table.insert(more, { name .. i, "rz", much * (1.6 + 0.8 * i), 3, n * 0.31 - i * 0.16 })
				table.insert(more, { name .. i, "ry", much * 2.2, 2, n * 0.4 - i * 0.12 })
			end
			table.insert(more, { name .. "Head", "rz", -much * 7, 3, n * 0.31 - 0.8 })
		end
		for i = 1, 4 do
			table.insert(more, { "Tail" .. i, "rz", 8 + 4 * i, 1.5, -i * 0.17 })
			table.insert(more, { "Tail" .. i, "rx", 6, 3, -i * 0.13 })
		end
		return more
	end
	-- the tongue: out, tremble, in
	local function lick(list: { any }, name: string, at: number)
		for i, q in { { 0, 0.42 }, { 0.08, 0 }, { 0.14, 0, 16 }, { 0.2, 0, -16 }, { 0.26, 0, 14 }, { 0.36, 0.42 } } do
			table.insert(list, { at + q[1], { [name .. "Tongue"] = { q[3] or 0, 0, 0, z = q[2] }, [name .. "Jaw"] = { if i == 1 or i == 6 then 0 else -9, 0, 0 } } })
		end
	end
	local quiet: { any } = {
		{ 0, coil({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 0, 0, 7, { yaw = 0 }) },
		-- it reads: left page, a line at a time, then the right one
		{ 0.5, coil({ open = 1.02, pitch = 12, spark = { 0, 0, 0 } }, 0.2, -9, 0, 9, { yaw = 40, look = -14 }), e = "smooth" }, { 1.0, coil({ open = 1.02, pitch = 12, spark = { 0, 0, 0 } }, 0.2, -10, 0, 12, { yaw = 14, look = -18 }) }, { 1.1, coil({ open = 1.02, pitch = 12, spark = { 0, 0, 0 } }, 0.2, -12, 0, 10, { yaw = 40, look = -24 }) },
		{ 1.7, coil({ open = 1.02, pitch = 12, spark = { 0, 0, 0 } }, 0.2, -13, 0, 2, { yaw = 14, look = -28 }) }, { 2.0, coil({ open = 1.02, pitch = 12, spark = { 0.1, 0, 0 } }, 0.2, -9, 0, -4, { yaw = -14, look = -14 }), e = "smooth" }, { 2.6, coil({ open = 1.02, pitch = 12, spark = { 0.1, 0, 0 } }, 0.2, -12, 0, -12, { yaw = -40, look = -22 }) },
		-- it has heard something. Up, hood out, all the way round
		{ 2.8, coil({ open = 1, pitch = 11, spark = { 0.6, 0, 0 } }, 0.8, 16, 0, -9, { yaw = -20, hood = 1 }), e = "out" }, { 3.1, coil({ open = 1, pitch = 11, spark = { 0.6, 0, 0 } }, 0.8, 14, 24, -4, { yaw = 130, hood = 1 }), e = "smooth" }, { 3.7, coil({ open = 1, pitch = 11, spark = { 0.6, 0, 0 } }, 0.8, 14, 26, 2, { yaw = 136, hood = 1 }) },
		{ 4.2, coil({ open = 1.03, pitch = 10, spark = { 0.1, 0, 0 } }, 0.1, 4, 0, 6, { yaw = 0, hood = 0.6 }), e = "smooth" }, { 6, coil({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 0, 0, 7, { yaw = 0 }), e = "smooth" },
	}
	lick(quiet, "Now", 1.3)
	lick(quiet, "Now", 4.5)
	lick(quiet, "Now", 5.2)
	if three then
		lick(quiet, "Was", 2.2)
		lick(quiet, "Will", 3.9)
	end
	table.sort(quiet, function(x: any, y: any)
		return x[1] < y[1]
	end)
	b:film("idle", { length = 6, loop = true, cues = { { 1.3, "rustle" }, { 3.12, "drip" }, { 4.5, "rustle" } }, waves = b:flutter(1.8, 1.5, alive({ { "Book", "y", 0.09, 3 }, { "Book", "ry", 3, 6, 0.1 }, { "Book", "rz", 1.4, 3, 0.3 } }, 1.4)) }, Ink.turning(b, 6, quiet, { { 1.9, 1, 0.8 }, { 4.6, 1, 0.8 } }))
	-- shut it sleeps with its chin on the cover
	b:film("rest", { length = 4.5, loop = true, waves = alive({ { "Book", "y", 0.06, 4.5 }, { "Book", "ry", 6, 4.5 } }, 0.6) }, {
		{ 0, coil({ open = 0, spark = { 0, 0, 0 } }, 0.6, -34, 0, 0, { hood = 0, look = 14 }) }, { 2.2, coil({ open = 0, spark = { 0, 0, 0 } }, 0.8, -38, 0, 3, { hood = 0, look = 16 }), e = "smooth" }, { 2.6, coil({ open = 0, spark = { 0.3, 0, 0 } }, 0.8, -24, 0, -3, { hood = 0.3, look = 4, yaw = 20 }), e = "smooth" }, { 3.2, coil({ open = 0, spark = { 0.2, 0, 0 } }, 0.7, -24, 0, 2, { hood = 0.3, look = 4, yaw = -14 }), e = "smooth" }, { 4.5, coil({ open = 0, spark = { 0, 0, 0 } }, 0.6, -34, 0, 0, { hood = 0, look = 14 }), e = "smooth" },
	})
	-- a snake winds itself around nothing, and when it lets go there is a book
	b:film("appear", { length = 1.35, fade = 0, waves = alive({}, 2) }, {
		{ 0, coil({ open = 0, y = -1.8, yaw = 540, spark = { 1.4, 0, 9 } }, 1.4, -40, 0, 0, { hood = 0 }) }, { 0.6, coil({ open = 0, y = 0.24, yaw = 60, spark = { 2, 0.7, 9 } }, 1.4, -30, 0, 0, { hood = 0 }), e = "out" }, { 0.78, coil({ open = 0, y = 0.1, yaw = 0, spark = { 2.4, 1, 9 } }, 1.6, 20, 0, 12, { hood = 0.4 }), e = "smooth" },
		{ 1.02, coil({ open = 1.3, y = 0.12, pitch = 3, spark = { 2.6, 0.1, 0 } }, -0.7, -26, 48, -16, { hood = 1 }), e = "back" }, { 1.35, coil({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0, 7), e = "smooth" },
	})
	-- one bite, faster than you can look
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, coil({ open = 1, pitch = 11 }, 0, 0, 0, 7) }, { 0.1, coil({ open = 1.06, pitch = 16, z = 0.12, spark = { 0.5, 0, 0 } }, 0.8, 36, 10, 12, { hood = 1 }), e = "out" }, { 0.17, coil({ open = 1.0, pitch = -3, z = -0.24, spark = { 1.5, 0.05, 0 } }, 0.2, -52, 58, -14, { hood = 0.7, look = 24 }), e = "in" }, { 0.24, coil({ open = 1.02, pitch = 0, z = -0.18, spark = { 1.0, 0.3, 0 } }, 0.2, -48, 4, -8, { hood = 0.7, look = 24 }) }, { 0.42, coil({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0, 7), e = "smooth" },
	})
	-- the ink on both pages runs together, and it has a head
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05, waves = alive({}, 2) }, {
		{ 0, coil({ open = 1, pitch = 11 }, 0, 0, 0, 7) }, { 0.26, coil({ open = 0.72, pitch = 24, y = 0.1, z = 0.36, spark = { 1.2, 0, 1 } }, 1.4, 40, 20, 14, { hood = 1 }), e = "out" }, { 0.4, coil({ open = 1.36, pitch = -10, z = -0.4, spark = { 2.4, 0.06, 1 } }, -0.8, -44, 56, -18, { hood = 1, look = 20 }), e = "in" }, { 0.72, coil({ open = 1.28, pitch = -5, z = -0.32, spark = { 1.8, 0.7, 1 } }, -0.5, -30, 30, -10, { hood = 1, look = 10 }) }, { 1, coil({ open = 1, pitch = 11, spark = { 0, 1, 1 } }, 0, 0, 0, 7), e = "smooth" },
	})
	-- judged: the balance tips over, and two fangs come down
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06, waves = alive({}, 2) }, {
		{ 0, coil({ open = 1, pitch = 11 }, 0, 0, 0, 7) }, { 0.2, coil({ open = 1.2, pitch = 18, y = 0.3, spark = { 1, 0, 2 } }, -0.6, 30, 0, -24, { hood = 1 }), e = "out" }, { 0.32, coil({ open = 1.26, pitch = 22, y = 0.44, spark = { 1.6, 0.02, 2 } }, -0.8, 42, 64, 26, { hood = 1 }), e = "smooth" }, { 0.45, coil({ open = 0.8, pitch = -18, y = -0.06, z = -0.56, spark = { 2.6, 0.3, 2 } }, 1.6, -54, 60, 38, { hood = 1, look = 28 }), e = "in" }, { 0.62, coil({ open = 0.86, pitch = -12, z = -0.44, spark = { 2, 0.5, 2 } }, 1, -44, 6, 30, { hood = 0.8, look = 18 }) }, { 1.0, coil({ open = 1.1, pitch = 6, spark = { 0.8, 1, 2 } }, -0.2, 10, 0, -6), e = "smooth" }, { 1.4, coil({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0, 7), e = "smooth" },
	})
	-- it presses the book until the book gives everything back
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5, waves = alive({}, 2.4) }, {
		{ 0, coil({ open = 1, pitch = 11 }, 0, 0, 0, 7) }, { 0.22, coil({ open = 1.18, pitch = 14, y = 0.1, spark = { 0.6, 0, 0 } }, -0.7, 26, 20, 16, { hood = 1 }), e = "out" }, { 0.46, coil({ open = 0, y = -0.08, pitch = 0, spark = { 1.2, 0, 0 } }, 1.4, -20, 0, 0, { hood = 0.2 }), e = "in" },
		{ 0.64, coil({ open = 0, y = -0.02, yaw = 14, roll = 3, spark = { 1.5, 0, 0 } }, 2.0, -10, 0, 0, { hood = 0.3 }) }, { 0.8, coil({ open = 0.05, y = 0.04, yaw = -10, roll = -4, spark = { 1.8, 0, 0 } }, 1.5, 0, 0, 0, { hood = 0.5 }) }, { 0.96, coil({ open = 0, y = 0.12, yaw = 16, roll = 5, spark = { 2.1, 0, 0 } }, 2.3, 10, 0, 0, { hood = 0.6 }) }, { 1.12, coil({ open = 0.08, y = 0.24, yaw = -8, roll = -5, spark = { 2.4, 0, 0 } }, 1.6, 22, 14, 0, { hood = 0.8 }) },
		{ 1.32, coil({ open = 0, y = 0.42, z = 0.2, spark = { 2.8, 0, 0 } }, 2.6, 44, 30, 0, { hood = 1 }), e = "smooth" }, { 1.5, coil({ open = 1.42, y = 0.56, z = -0.3, pitch = -12, spark = { 3.6, 0.05, 0 } }, -1.2, -50, 66, 30, { hood = 1, look = 26 }), e = "back" }, { 1.95, coil({ open = 1.3, y = 0.5, pitch = -5, spark = { 3.2, 0.6, 0 } }, -0.8, -26, 44, -14, { hood = 1, look = 10 }) }, { 2.5, coil({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 0, 7), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1, waves = alive({}, 2) }, {
		{ 0, coil({ open = 1, pitch = 11 }, 0, 0, 0, 7) }, { 0.3, coil({ open = 0.22, y = -0.4, pitch = 14, spark = { 0.9, 0, 0 } }, 1.6, -20, 0, 0, { hood = 0.2 }), e = "in" }, { 0.5, coil({ open = 0.3, y = -0.34, roll = 4, spark = { 1.5, 0, 0 } }, 2.0, 0, 0, 10, { hood = 0.5 }) }, { 0.66, coil({ open = 0.22, y = -0.3, roll = -4, spark = { 1.9, 0, 0 } }, 2.3, 24, 10, -10, { hood = 0.8 }) },
		{ 0.94, coil({ open = 1.4, y = 0.96, pitch = -8, spark = { 3, 0.1, 0 } }, -1.2, 30, 60, 24, { hood = 1, look = 14 }), e = "back" }, { 1.5, coil({ open = 1.24, y = 1.06, pitch = -2, spark = { 2.8, 0.8, 0 } }, -0.7, 16, 24, -8, { hood = 1 }), e = "smooth" }, { 2.5, coil({ open = 1.32, y = 1.16, pitch = -4, spark = { 3, 1, 0 } }, -0.9, 24, 34, 8, { hood = 1 }), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, coil({ open = 1, pitch = 11 }, 0, 0, 0, 7) }, { 0.18, coil({ open = 1.18, y = 0.1, pitch = 14 }, -0.7, 20, 10, 12, { hood = 0.8 }), e = "out" }, { 0.38, coil({ open = 0, y = -0.06, pitch = 0, spark = { 1, 0, 0 } }, 1.4, -10, 0, 0, { hood = 0.2 }), e = "in" }, { 0.7, coil({ open = 0 }, 0.6, -34, 0, 0, { hood = 0, look = 14 }), e = "smooth" },
	})

	-- ───── aura: small snakes of light that swim round it, venom that drips up ─────
	-- a rope of light with a head, through a path. f0 to f1: the part of it that is there
	local function rope(d: any, path: (number) -> Vector3, f0: number, f1: number, n: number, fat: number, a: number, jaws: number)
		local last: Vector3? = nil
		for i = 0, n do
			local f = f0 + (f1 - f0) * i / n
			local at = path(f)
			if last and (at - last).Magnitude > 0.01 then
				local w = fat * (0.2 + 0.8 * math.sin(math.min(i / n * 1.25, 1) * math.pi * 0.5))
				local cf = CFrame.lookAt((last + at) / 2, at)
				local long = (at - last).Magnitude
				d:ball(cf, Vector3.new(w, w * 0.86, long * 1.9), if i % 2 == 0 then DEEP else DARK, a)
				d:ball(cf * CFrame.new(0, w * 0.36, 0), Vector3.new(w * 0.36, w * 0.3, long * 1.5), VENOM, a)
			end
			if i == n and last and (at - last).Magnitude > 0.01 then
				local cf = CFrame.lookAt(at, at + (at - last))
				d:ball(cf * CFrame.new(0, fat * 0.16, -fat * 0.3) * CFrame.Angles(jaws * 0.5, 0, 0), Vector3.new(fat * 1.3, fat * 0.6, fat * 1.9), VENOM, a)
				d:ball(cf * CFrame.new(0, -fat * 0.24, -fat * 0.2) * CFrame.Angles(-jaws * 0.7, 0, 0), Vector3.new(fat * 1.0, fat * 0.36, fat * 1.6), DEEP, a)
				if not d.low then
					for m = -1, 1, 2 do
						d:ball(cf * CFrame.new(m * fat * 0.42, fat * 0.36, -fat * 0.5), Vector3.new(0.3, 0.24, 0.5) * fat, PALE, a)
					end
				end
				if jaws > 0.2 and not d.low then
					for m = -1, 1, 2 do
						d:cone(cf * CFrame.new(m * fat * 0.3, -fat * 0.1, -fat * 1.05) * CFrame.Angles(math.pi, 0, 0), fat * 0.12, fat * 0.8, PALE, a)
					end
				end
			end
			last = at
		end
	end
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { river, balance, hours }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = DARK })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local coming = throw > 8
		for i = 1, if d.low then 1 elseif rank >= 2 then 3 else 2 do
			local turn = if i % 2 == 0 then -1 else 1
			local r = (2.3 + 0.2 * i) * (if coming then 0.5 + 0.5 * ring else 1) + (if heat > 1.9 and throw < 0.5 and ring > 0.02 and ring < 0.98 then 2.4 * Ease.outCubic(ring) else 0)
			local function path(f: number): Vector3
				local a = i * 2.1 + turn * (t * (0.7 + 0.5 * hot) + f * 1.5)
				-- in front of the reader they pass below the pages
				local front = math.clamp(-math.sin(a) * 1.6 + 0.3, 0, 1)
				return (spine * CFrame.new(math.cos(a) * r, (math.sin(a * 2 + i) * 0.9) * (1 - front) - 1.75 * front + math.sin(f * 11 + t * 4) * 0.1, math.sin(a) * r * 0.62)).Position
			end
			rope(d, path, 0, 1, if d.low then 6 else 16, 0.19, 0.95 * power, 0.12 + 0.1 * math.sin(t * 5 + i))
		end
		-- a mist that crawls over the lower edge and down
		if not d.low then
			for i = 1, 5 do
				local x = (t * 0.3 + i / 5) % 1
				local at = spine * CFrame.new((i - 3) * 0.62 + 0.1 * math.sin(t + i), -1.05 - 0.9 * x, -0.55 - 0.3 * x)
				d:ball(at, Vector3.new(0.7 + 0.5 * x, 0.2, 0.34), DARK, math.sin(x * math.pi) * 0.34 * power, "smooth")
			end
		end
		-- venom from the fangs falls on the page
		if open > 0.7 and not d.low then
			local x = (t * 0.55) % 1
			local tip = c.bone("NowHead") * CFrame.new(0, -0.36, -0.66)
			d:ball(tip.Position - UP * (x * x * 1.5), Vector3.new(0.08, 0.12 + 0.1 * x, 0.08), VENOM, (1 - x) * power)
		end
		if open < 0.3 and heat > 0.7 then
			for i = 1, if d.low then 2 else 7 do
				local a = i * 0.9 + 0.4
				local long = (0.5 + 0.5 * Ease.rand(i * 4.1 + math.floor(t * 12))) * hot * 0.7
				local mid = spine * CFrame.new(0, math.sin(a) * 0.9, -0.86 + math.cos(a) * 0.86)
				d:beam(mid.Position, (mid * CFrame.new(0, math.sin(a) * long, math.cos(a) * long)).Position, 0.11, if i % 2 == 0 then VENOM else PALE, power)
			end
		end
		if throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- it shoots out of the gutter, bites, and is gone
			local out = Ease.outCubic(math.clamp(ring / 0.5, 0, 1))
			local tailEnd = Ease.inCubic(math.clamp((ring - 0.45) / 0.5, 0, 1))
			local function path(f: number): Vector3
				return (spine * CFrame.new(math.sin(f * 8 - t * 5) * 0.7 * (1 - f * 0.7), 0.2 + math.sin(f * 5) * 0.6, -0.5 - f * 6.4)).Position
			end
			if out - tailEnd > 0.04 then
				rope(d, path, tailEnd, out, if d.low then 8 else 24, 0.52, power, if ring < 0.45 then 1 else 0.2)
			end
		elseif throw > 1.6 and throw < 2.4 and ring < 0.98 then
			-- two fangs as long as a man
			local down = Ease.inCubic(math.clamp(ring / 0.3, 0, 1))
			local fade = 1 - math.clamp((ring - 0.55) / 0.42, 0, 1)
			for side = -1, 1, 2 do
				local last: Vector3? = nil
				for i = 0, 7 do
					local f = i / 7
					local at = (spine * CFrame.new(side * (1.0 - 0.24 * f * f), 3.6 - 2.6 * down - f * 2.7, -2.4 - 1.0 * math.sin(f * 1.4) - 0.6 * down)).Position
					if last then
						local w = 0.6 * (1 - f * 0.94)
						d:ball(CFrame.lookAt((last + at) / 2, at), Vector3.new(w, w, (at - last).Magnitude * 1.5), if i < 3 then BRONZE elseif i < 6 then PALE else VENOM, fade * power)
					end
					last = at
				end
				if down >= 1 and last then
					for i = 1, if d.low then 2 else 6 do
						local a = i * 1.05 + side
						local far = (ring - 0.3) * 2.6
						d:ball((last :: Vector3) + Vector3.new(math.cos(a) * far, far * (1.3 - far * 0.8), math.sin(a) * far), 0.2 * fade, VENOM, fade * power)
					end
					d:ring(CFrame.new(last :: Vector3), 0.4 + (ring - 0.3) * 2, 0.14 * fade, VENOM, fade * power)
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- the ones it is afraid of: they rise behind it, and they are never less than five
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			local strike = Ease.smooth(math.clamp(ring * 2.2, 0, 1))
			for i = -2, 2 do
				if d.low and i % 2 ~= 0 then
					continue
				end
				local function path(f: number): Vector3
					local g = f * k
					local fan = i * 0.42
					return (spine * CFrame.new(math.sin(fan) * 4.4 * g + math.sin(t * 2 + i * 2 + f * 4) * 0.22 * g, -1.4 + 4.6 * g * math.cos(fan) - 1.7 * g * g * g * strike, 1.9 - 0.4 * g - 3.4 * g ^ 4 * (0.45 + 0.55 * strike))).Position
				end
				rope(d, path, 0, 1, if d.low then 8 else 13, 0.62 - 0.07 * math.abs(i), 0.95 * power * math.min(1, k * 2), 0.5 + 0.6 * strike)
			end
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), if throw > 0.5 then 0 else ring, 2.6 + hot * 0.3, VENOM, PALE)
		Binding.seal(d, spine * CFrame.new(0, 0.1, 1.7), 2.9, -t * 0.4, math.clamp((heat - 1.9) / 1.1, 0, 1), OLD, VENOM, 5)
		Binding.glow(d, c, VENOM, heat + 0.2, power * (0.92 + 0.08 * math.sin(t * 3)))
	end)
end
