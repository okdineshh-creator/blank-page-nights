--!strict
-- Black Window: the book of Naberius. Two black shutters, and behind them there is no paper, only a night full of stars.
-- Habit: somebody knocks from the inside. Then the slats lift a little, a narrow white eye looks out, and they shut again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)
local Ease = Kit.Ease

local BLACK, COAL, WHITE = Color3.fromHex("0B0C12"), Color3.fromHex("23252F"), Color3.fromHex("F4F7FF")
local STAR, NIGHT, BLUE = Color3.fromHex("9CC4FF"), Color3.fromHex("2A2F6B"), Color3.fromHex("5C8CFF")
local LINE = Color3.fromHex("CBD6EE") -- paint, not light: white light would drown the night

-- ───── what the pages show ─────
-- the frame of the window. Everything else is outside
local function frame(p: Ink.Pen, k: number)
	for i = -1, 1, 2 do
		p:line(-0.98, i * 1.36 * k, 0.98, i * 1.36 * k, 0.09, LINE, 1, 0.02, "smooth")
		p:line(i * 0.98, -1.36 * k, i * 0.98, 1.36 * k, 0.09, LINE, 1, 0.02, "smooth")
	end
end
local function stars(p: Ink.Pen, seed: number, t: number, k: number, n: number)
	for i = 1, if p.low then n // 2 else n do
		local x, y = Ease.rand(i * 3.1 + seed) * 1.8 - 0.9, Ease.rand(i * 5.7 + seed) * 2.5 - 1.25
		local w = (0.05 + 0.06 * Ease.rand(i * 9.1)) * (0.7 + 0.3 * math.sin(t * (2 + i % 3) + i * 2)) * k
		p:oval(x, y, w, w, 0, if i % 4 == 0 then BLUE else STAR, 1, 0.012, "neon")
	end
end
-- signs that no astronomer has written down: a key, a stair, a chair nobody sits on, a hand
local SIGNS: { { { { number } } } } = {
	{ { { 0, -1.0 }, { 0, 0.1 }, { -0.34, 0.42 }, { -0.2, 0.88 }, { 0.24, 0.88 }, { 0.36, 0.42 }, { 0, 0.1 } }, { { 0, -0.98 }, { 0.42, -0.98 } }, { { 0, -0.64 }, { 0.34, -0.64 } } },
	{ { { -0.78, -0.94 }, { -0.34, -0.94 }, { -0.34, -0.42 }, { 0.08, -0.42 }, { 0.08, 0.12 }, { 0.48, 0.12 }, { 0.48, 0.66 }, { 0.8, 0.66 } } },
	{ { { -0.42, 0.96 }, { -0.42, -0.94 } }, { { -0.42, -0.06 }, { 0.46, -0.06 }, { 0.46, -0.94 } }, { { -0.42, 0.56 }, { -0.1, 0.72 }, { -0.1, 0.1 } } },
	{ { { -0.3, -0.98 }, { -0.42, -0.2 }, { -0.78, 0.22 } }, { { -0.3, 0.02 }, { -0.28, 0.86 } }, { { 0.0, 0.04 }, { 0.06, 0.98 } }, { { 0.28, -0.02 }, { 0.42, 0.78 } }, { { 0.3, -0.98 }, { 0.44, -0.3 }, { 0.74, 0.3 } } },
}
local function sky(p: Ink.Pen, n: number, x: number, k: number, t: number)
	stars(p, n % #SIGNS * 7, t, k, 9)
	local gone = math.clamp((x - 0.8) / 0.18, 0, 1)
	for i, line in SIGNS[n % #SIGNS + 1] do
		local drawn = math.clamp((x - (i - 1) * 0.11) / 0.34, 0, 1) * k
		if drawn > 0.02 and gone < 1 then
			p:trace(line, 0.06 * (1 - gone), BLUE, drawn, 1, 0.02, "neon")
			for j, q in line do
				if (j - 1) / math.max(1, #line - 1) <= drawn + 0.01 then
					local w = (0.19 + 0.04 * math.sin(t * 5 + j * 2 + i)) * (1 + 0.6 * gone)
					p:oval(q[1], q[2] - gone * gone * 0.7, w * (1 - gone), w * (1 - gone * 0.4), 0, STAR, 1, 0.034, "neon")
				end
			end
		end
	end
end
local function heaven(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local a, b = t / 4.2, t / 4.2 + 0.5
	sky(l, math.floor(a), a % 1, k, t)
	sky(r, math.floor(b) + 2, b % 1, k, t)
	-- one star falls through both windows
	local x = (t / 3.1) % 1 * 2.6
	for j = 0, 4 do
		local f = x - j * 0.06
		if f > 0 and f < 1 then
			l:oval(-0.9 + 1.9 * f, 1.2 - 0.6 * f, 0.17 - 0.026 * j, 0.09 - 0.012 * j, -18, if j == 0 then WHITE else BLUE, 1, 0.05, "neon")
		elseif f > 1.1 and f < 2.1 then
			r:oval(-1.0 + 1.9 * (f - 1.1), 0.5 - 0.7 * (f - 1.1), 0.17 - 0.026 * j, 0.09 - 0.012 * j, -18, if j == 0 then WHITE else BLUE, 1, 0.05, "neon")
		end
	end
	frame(l, k)
	frame(r, k)
end

-- the smallest room: a window in a window in a window, and beside it the room folded up, turning in somebody's hand
local CORNERS = { { -1, -1, -1 }, { 1, -1, -1 }, { 1, 1, -1 }, { -1, 1, -1 }, { -1, -1, 1 }, { 1, -1, 1 }, { 1, 1, 1 }, { -1, 1, 1 } }
local EDGES = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }
local function folded(p: Ink.Pen, x: number, y: number, size: number, t: number, width: number, color: Color3)
	local c, s2, e, u = math.cos(t), math.sin(t), math.cos(0.5 + 0.2 * math.sin(t * 0.7)), math.sin(0.5 + 0.2 * math.sin(t * 0.7))
	local q = {}
	for i, v in CORNERS do
		local ax, az = v[1] * c + v[3] * s2, v[3] * c - v[1] * s2
		q[i] = { x + ax * size, y + (v[2] * e - az * u) * size }
	end
	for i, m in EDGES do
		if i % 2 == 0 or not p.low then
			p:line(q[m[1]][1], q[m[1]][2], q[m[2]][1], q[m[2]][2], width, color, 1, 0.03, if color == LINE then "smooth" else "neon")
		end
	end
	if not p.low then
		for _, at in q do
			p:oval(at[1], at[2], width * 1.7, width * 1.7, 0, STAR, 1, 0.045, "neon")
		end
	end
end
local function room(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local n = if l.low then 4 else 6
	for i = 0, n - 1 do
		-- always falling in, never there
		local f = (i / n + t * 0.13) % 1
		local w = 1 - f * f * 0.97
		local hue = if f < 0.4 then LINE elseif f < 0.75 then STAR else BLUE
		local mat = if f < 0.4 then "smooth" else "neon"
		local cx, cy = math.sin(t * 0.5) * 0.14 * f, 0.16 * math.sin(t * 0.37) * f
		for j = -1, 1, 2 do
			l:line(cx - 0.9 * w, cy + j * 1.24 * w, cx + 0.9 * w, cy + j * 1.24 * w, 0.075 * w + 0.015, hue, 1, 0.012 + 0.004 * i, mat)
			l:line(cx + j * 0.9 * w, cy - 1.24 * w, cx + j * 0.9 * w, cy + 1.24 * w, 0.075 * w + 0.015, hue, 1, 0.012 + 0.004 * i, mat)
		end
	end
	-- somebody stands at the very end
	local lean = math.sin(t * 0.5) * 0.14
	l:oval(lean, 0.02, 0.09, 0.26, 0, WHITE, 1, 0.05, "neon")
	stars(r, 3, t, k, 9)
	local breath = 0.52 + 0.1 * math.sin(t * 1.4)
	folded(r, 0, 0.16, breath * k, t * 0.9, 0.07, LINE)
	folded(r, 0, 0.16, breath * 0.42 * k, -t * 1.6, 0.045, BLUE)
	-- the hand under it
	for i = 0, 4 do
		local a = 200 + i * 35
		local open = 0.5 + 0.14 * math.sin(t * 1.4)
		r:petal(math.cos(math.rad(a)) * 0.24, -0.98 + math.sin(math.rad(a)) * 0.1, open * (if i == 0 or i == 4 then 0.72 else 0.5), 0.15, if i < 2 then 118 + i * 10 elseif i > 2 then 62 - (4 - i) * 10 else 90, COAL, 1, 0.026)
	end
	frame(r, k)
end

-- it looks back. While it does, the stars go out
local function eyes(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local x = (t / 5.2) % 1
	local open = math.clamp(math.min((x - 0.22) / 0.1, (0.9 - x) / 0.06), 0, 1)
	if (t * 0.62) % 1 > 0.95 then
		open *= 0.1
	end
	local look = math.sin(t * 1.1) * 0.17
	for i, p in { l, r } do
		stars(p, i * 11, t, k * (1 - 0.85 * open), 14)
		if open > 0.02 then
			local side = if i == 1 then -1 else 1
			-- narrow, white, a little higher outside
			p:oval(look, 0.24, 1.3 * k, 0.42 * open, side * 15, WHITE, 1, 0.03, "neon")
			p:oval(look, 0.24, 1.02 * k, 0.22 * open, side * 15, STAR, 1, 0.045, "neon")
			p:box(look * 1.7, 0.24, 0.16, 0.36 * open, side * 15, BLACK, 1, 0.06)
			for j = 0, 2 do
				p:line(look - 0.5 + j * 0.5, -0.5 - 0.1 * j, look - 0.5 + j * 0.5, -0.5 - 0.1 * j - (0.34 + 0.12 * j) * open, 0.05, BLUE, 1, 0.02, "neon")
			end
		end
		frame(p, k)
	end
end

-- what it earns, seen from the page side
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	for i = 0, math.min(rank, 3) - 1 do
		local a, b = 0.05 + i * 0.15, 0.36 - i * 0.03
		p:line(x - out * a, y - up * a, x - out * (a + b), y - up * a, 0.055, if i == 1 then BLUE else LINE, 1, 0.05, if i == 1 then "neon" else "smooth")
		p:line(x - out * a, y - up * a, x - out * a, y - up * (a + b), 0.055, if i == 1 then BLUE else LINE, 1, 0.05, if i == 1 then "neon" else "smooth")
	end
end
-- a small black cube, its edges white
local function cube(d: any, cf: CFrame, w: number, a: number, plain: boolean?)
	d:box(cf, Vector3.one * w, BLACK, a, "smooth")
	if d.low then
		return
	end
	local h, e = w * 0.5, math.max(w * 0.11, 0.025)
	for i = 0, 3 do
		local turn = cf * CFrame.Angles(0, i * math.pi / 2, 0)
		d:box(turn * CFrame.new(h, 0, h), Vector3.new(e, w * 1.04, e), LINE, a, "smooth")
		if i % 2 == 0 and not plain then
			d:box(turn * CFrame.new(0, h, h), Vector3.new(w * 1.04, e, e), LINE, a, "smooth")
			d:box(turn * CFrame.new(0, -h, h), Vector3.new(w * 1.04, e, e), LINE, a, "smooth")
		end
	end
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	cube(d, at * CFrame.Angles(math.sin(t * 1.3 + i) * 0.8, t * 1.1 + i * 2, 0.5), w * 0.58, a, true)
end
-- a square frame standing in the air
local function pane(d: any, cf: CFrame, w: number, h: number, thick: number, color: Color3, a: number)
	local mat = if color == LINE then "smooth" else "neon"
	for i = -1, 1, 2 do
		d:box(cf * CFrame.new(0, i * h / 2, 0), Vector3.new(w + thick, thick, thick), color, a, mat)
		d:box(cf * CFrame.new(i * w / 2, 0, 0), Vector3.new(thick, h + thick, thick), color, a, mat)
	end
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local barred, lit, framed, awake = rank >= 1, rank >= 2, rank >= 3, rank >= 4
	s:palette({
		black = "14151D", coal = "2A2C38", pale = "4A4D5E", edge = if lit then "D3DDF2" else "A9B1C6", eye = "DCEAFF", star = "9CC4FF", blue = if awake then "7FB0FF" else "5C8CFF", night = "1C2050", deep = "11143A",
		page = "161A42", pageEdge = "090A10", pageLine = "BFE0FF",
	})
	s:grain({ black = "wood", coal = "wood", pale = "metal" })
	local b = Binding.new(s, { w = 1.7, thick = 0.5, pw = 1.36, ph = 2.1, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 }, moment = 6 })
	local glow: any = { mat = "neon", shadow = false, line = false }
	local glow2: any = { mat = "neon", shadow = false, line = false, d = 2 }
	local two: any = { d = 2, shadow = false }
	local paint: any = { mat = "smooth", shadow = false, line = false }
	local paint2: any = { mat = "smooth", shadow = false, line = false, d = 2 }

	b:both(function(p, side)
		local F = if side == 1 then "F" else "B"
		-- the night behind the slats
		p:plate(0.1, -1.16, 1.62, 1.16, 0.02, 0.06, "deep", { mat = "smooth", shadow = false })
		for i, q in { { 0.4, 0.86, 0.09 }, { 1.2, 0.94, 0.12 }, { 0.8, 0.42, 0.08 }, { 1.36, 0.1, 0.1 }, { 0.36, -0.12, 0.12 }, { 0.92, -0.5, 0.1 }, { 1.3, -0.82, 0.08 }, { 0.44, -0.86, 0.1 } } do
			p:dome(q[1], q[2], q[3], 0.08, 0.02, "star", if i % 2 == 0 then glow else glow2)
		end
		-- somebody is in there
		s:bone("Eye" .. F, p.bone, { side * 0.86, 0.12, 0.1 })
		s:ball("Eye" .. F, { 0.72, 0.17, 0.06 }, { 0, 0, 0 }, "eye", { mat = "neon", shadow = false, line = false, rot = { 0, 0, side * 14 } })
		-- the frame of the shutter: four beams, a thin white edge on each
		p:plate(0.0, -1.3, 0.2, 1.3, 0.04, 0.2, "coal")
		p:plate(1.5, -1.3, 1.74, 1.3, 0.04, 0.2, "coal")
		p:plate(0.2, 1.06, 1.5, 1.3, 0.04, 0.19, "coal")
		p:plate(0.2, -1.3, 1.5, -1.06, 0.04, 0.19, "coal")
		p:plate(0.2, -0.06, 1.5, 0.08, 0.06, 0.18, "coal", two)
		p:bar(1.74, -1.32, 1.74, 1.32, 0.05, 0.2, 0.07, "edge", paint)
		p:bar(0.02, 1.31, 1.74, 1.31, 0.05, 0.2, 0.07, "edge", paint)
		p:bar(0.02, -1.31, 1.74, -1.31, 0.05, 0.2, 0.07, "edge", paint)
		p:bar(0.22, -1.04, 0.22, 1.04, 0.03, 0.22, 0.04, "edge", paint2)
		p:bar(1.48, -1.04, 1.48, 1.04, 0.03, 0.22, 0.04, "edge", paint2)
		-- slats that turn
		for i = 1, 6 do
			local y = 0.9 - (i - 1) * 0.36 + (if i > 3 then -0.02 else 0.04)
			local name = `Slat{F}{i}`
			s:bone(name, p.bone, { side * 0.85, y, 0.15 })
			s:box(name, { 1.26, 0.37, 0.05 }, { 0, 0, 0 }, if i % 2 == 0 then "black" else "coal", nil)
			s:box(name, { 1.26, 0.025, 0.07 }, { 0, -0.185, 0 }, "edge", if i % 2 == 0 then paint else paint2)
		end
		-- hinges
		for _, y in { 0.72, -0.72 } do
			p:plate(-0.02, y - 0.1, 0.62, y + 0.1, 0.24, 0.06, "pale", { mat = "metal", d = if y > 0 then 1 else 2 })
			p:spike(0.6, y, 0.92, y, 0.2, 0.27, "pale", { mat = "metal", d = 2, shadow = false }, 0.06)
			p:dome(0.12, y, 0.1, 0.3, 0.04, "edge", paint2)
		end
		if barred then
			-- a cube drawn with one line, set into the middle beam
			p:arc(0.85, 0.01, 0.34, 30, 390, 6, 0.1, 0.25, 0.09, "pale", { mat = "metal" })
			for i = 0, 2 do
				local a = math.rad(90 + 120 * i)
				p:bar(0.85, 0.01, 0.85 + math.cos(a) * 0.32, 0.01 + math.sin(a) * 0.32, 0.05, 0.3, 0.06, "edge", if i == 0 then paint else paint2)
			end
		end
		if lit then
			-- spear points on the outer posts, the kind you find on old fences
			for i, x in { 1.62, 1.2, 0.78 } do
				p:spike(x, 1.26, x, 1.26 + (if i == 1 then 0.62 else 0.4), 0.2, 0.05, "coal", if i == 1 then nil else two, 0.12)
				p:spike(x, -1.26, x, -1.26 - (if i == 1 then 0.5 else 0.3), 0.18, 0.05, "coal", two, 0.12)
			end
		end
		-- pendants on short chains
		local hang = s:chain("Hang" .. F, p.bone, 2, { side * 1.5, -1.34, 0.12 }, { 0, -0.24, 0 })
		s:cyl(hang[1], 0.045, 0.26, { 0, -0.12, 0 }, "edge", paint2)
		s:box(hang[2], { 0.24, 0.24, 0.1 }, { 0, -0.2, 0 }, "black", { rot = { 0, 0, 45 } })
		s:box(hang[2], { 0.13, 0.13, 0.13 }, { 0, -0.2, 0 }, "blue", { mat = "neon", shadow = false, line = false, rot = { 0, 0, 45 } })
		s:sway(hang, { stiff = 46, damp = 4, wind = 5 })
	end)

	-- ───── spine: the post between the shutters, a lintel over it ─────
	s:box("Spine", { 0.44, 2.7, 0.4 }, { 0, 0, 0.12 }, "coal", nil)
	s:box("Spine", { 0.06, 2.4, 0.06 }, { 0, 0, 0.35 }, "edge", paint)
	s:bone("Roof", "Spine", { 0, 1.42, 0.08 })
	s:box("Roof", { 0.94, 0.16, 0.5 }, { 0, 0, 0 }, "black", nil)
	s:box("Roof", { 0.96, 0.035, 0.52 }, { 0, -0.09, 0 }, "edge", paint)
	s:mirror(function(k)
		Binding.pen(s, "Roof", k):corner({ 0, 0.08 }, { 0.46, 0.08 }, { 0, 0.46 }, -0.14, 0.28, "coal", nil)
	end)
	-- the smallest room there is. It turns over the book
	s:bone("Room", "Roof", { 0, 1.0, 0 })
	s:box("Room", { 0.22, 0.22, 0.22 }, { 0, 0, 0 }, "blue", glow)
	for i, m in EDGES do
		local p1, p2 = CORNERS[m[1]], CORNERS[m[2]]
		local size = { 0.05, 0.05, 0.05 }
		for a = 1, 3 do
			if p1[a] ~= p2[a] then
				size[a] = 0.62
			end
		end
		s:box("Room", size, { (p1[1] + p2[1]) * 0.145, (p1[2] + p2[2]) * 0.145, (p1[3] + p2[3]) * 0.145 }, "edge", if i % 3 == 0 then paint2 else paint)
	end
	if framed then
		-- from level 15 a second window stands around the first
		s:bone("Outer", "Spine", { 0, 0.1, 0.5 })
		for i = -1, 1, 2 do
			s:box("Outer", { 4.7, 0.12, 0.1 }, { 0, i * 1.96, 0 }, "black", nil)
			s:box("Outer", { 4.5, 0.035, 0.12 }, { 0, i * 1.9, 0 }, "edge", paint)
			s:box("Outer", { 0.12, 4.0, 0.1 }, { i * 2.3, 0, 0 }, "black", nil)
			s:box("Outer", { 0.035, 3.8, 0.12 }, { i * 2.24, 0, 0 }, "edge", paint)
			for j = -1, 1, 2 do
				s:box("Outer", { 0.34, 0.34, 0.2 }, { i * 2.3, j * 1.96, 0 }, "black", { rot = { 0, 0, 45 } })
				s:box("Outer", { 0.17, 0.17, 0.24 }, { i * 2.3, j * 1.96, 0 }, "blue", { mat = "neon", shadow = false, line = false, rot = { 0, 0, 45 } })
			end
		end
	end

	-- ───── animation ─────
	-- spark: x heat, y ring (0 to 1), z what is thrown: 1 a row of windows, 2 the room that closes. 9 it folds out of a cube
	-- up: how far the slats lift, 0 shut, 1 level. eye: how wide the one inside opens it. turn: the outer frame
	local function win(o: any, up: number, eye: number, turn: number?): any
		for i = 1, 6 do
			for _, F in { "F", "B" } do
				o[`Slat{F}{i}`] = { up * 78, 0, 0 }
			end
		end
		-- an eye that is shut hides behind the lowest edge of the night
		o.EyeF = { 90 * (1 - eye), 0, 0, z = -0.06 * (1 - eye) }
		o.EyeB = { 90 * (1 - eye), 0, 0, z = -0.06 * (1 - eye) }
		o.Roof = b:mid(o.open)
		if framed then
			o.Outer = b:mid(o.open, { 0, 0, turn or 0 })
		end
		return o
	end
	local quiet: { any } = {
		{ 0, win({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 0) },
		-- knock, knock
		{ 0.7, win({ open = 1, pitch = 11, z = 0, spark = { 0, 0, 0 } }, 0, 0) }, { 0.77, { pitch = 14, z = 0.12, open = 1.03, spark = { 0.5, 0, 0 } }, e = "out" }, { 0.9, { pitch = 11, z = 0, open = 1 }, e = "in" },
		{ 1.02, { pitch = 14, z = 0.12, open = 1.03 }, e = "out" }, { 1.16, win({ pitch = 11, z = 0, open = 1, spark = { 0.2, 0, 0 } }, 0, 0), e = "in" },
		-- who is there?
		{ 1.7, win({ open = 1, pitch = 11 }, 0, 0) }, { 1.95, win({ open = 1.04, pitch = 10, spark = { 0.3, 0, 0 } }, 0.5, 1), e = "out" }, { 2.4, win({ open = 1.04, pitch = 10, yaw = 5 }, 0.5, 1), e = "smooth" }, { 2.5, win({ open = 1.04, pitch = 10, yaw = 5 }, 0.5, 0.1) }, { 2.6, win({ open = 1.04, pitch = 10, yaw = 5 }, 0.5, 1) },
		{ 3.0, win({ open = 1.04, pitch = 10, yaw = -5 }, 0.56, 1), e = "smooth" }, { 3.4, win({ open = 1.03, pitch = 11, yaw = -4, spark = { 0.2, 0, 0 } }, 0.5, 1) }, { 3.5, win({ open = 0.98, pitch = 12, yaw = 0, spark = { 0, 0, 0 } }, 0, 0), e = "in" },
		{ 6, win({ open = 1, pitch = 11, spark = { 0, 0, 0 } }, 0, 0), e = "smooth" },
	}
	-- the slats fall one after another, like a row of dominoes
	for i = 1, 6 do
		for _, F in { "F", "B" } do
			local at = 4.2 + i * 0.06
			table.insert(quiet, { at, { [`Slat{F}{i}`] = { 0, 0, 0 } } })
			table.insert(quiet, { at + 0.12, { [`Slat{F}{i}`] = { 46, 0, 0 } }, e = "out" })
			table.insert(quiet, { at + 0.3, { [`Slat{F}{i}`] = { 0, 0, 0 } }, e = "in" })
		end
	end
	table.sort(quiet, function(x: any, y: any)
		return x[1] < y[1]
	end)
	local calm: { { any } } = { { "Room", "y", 0.09, 1.5 }, { "Room", "rx", 24, 3, 0.2 }, { "Room", "rz", 18, 2, 0.1 }, { "Room", "ry", 80, 6 } }
	local function alive(more: { { any } }): { { any } }
		for _, w in calm do
			table.insert(more, w)
		end
		if framed then
			table.insert(more, { "Outer", "rz", 3, 6, 0.3 })
			table.insert(more, { "Outer", "ry", 7, 6 })
		end
		return more
	end
	b:film("idle", { length = 6, loop = true, cues = { { 0.77, "tap" }, { 1.02, "tap" }, { 3.5, "snap" }, { 4.3, "rustle" } }, waves = alive({ { "Book", "y", 0.08, 3 }, { "Book", "ry", 2, 6, 0.1 } }) }, Ink.turning(b, 6, quiet, { { 0.2, 1, 0.8 }, { 4.7, 1, 0.8 } }))
	-- shut it is a small dark house, and sometimes there is a light on
	b:film("rest", { length = 4.5, loop = true, waves = alive({ { "Book", "y", 0.06, 4.5 }, { "Book", "ry", 5, 4.5 } }) }, {
		{ 0, win({ open = 0, spark = { 0, 0, 0 } }, 0, 0) }, { 1.4, win({ open = 0 }, 0, 0) }, { 1.8, win({ open = 0, spark = { 0.4, 0, 0 } }, 0.42, 1), e = "smooth" }, { 2.2, win({ open = 0 }, 0.42, 1) }, { 2.28, win({ open = 0 }, 0.42, 0.1) }, { 2.36, win({ open = 0 }, 0.42, 1) }, { 3.0, win({ open = 0, spark = { 0.4, 0, 0 } }, 0.42, 1) }, { 3.1, win({ open = 0, spark = { 0, 0, 0 } }, 0, 0), e = "in" }, { 4.5, win({ open = 0 }, 0, 0) },
	})
	-- a cube the size of a fist unfolds, and it is a window
	b:film("appear", { length = 1.35, fade = 0, waves = alive({}) }, {
		{ 0, win({ open = 0, y = 1.6, yaw = 360, spark = { 1.4, 0, 9 } }, 0, 0, 180) }, { 0.5, win({ open = 0, y = 0.4, yaw = 90, spark = { 2, 0.55, 9 } }, 0, 0, 90), e = "smooth" }, { 0.72, win({ open = 0, y = -0.12, yaw = 0, spark = { 2.6, 0.95, 9 } }, 0, 0, 0), e = "in" },
		{ 0.84, win({ open = 0, y = 0, spark = { 1.6, 1, 0 } }, 0.9, 1), e = "out" }, { 1.05, win({ open = 1.32, y = 0.12, pitch = 3, spark = { 2.6, 0.1, 0 } }, 1, 1), e = "back" }, { 1.35, win({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- the shutters clap
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, win({ open = 1, pitch = 11 }, 0, 0) }, { 0.09, win({ open = 1.28, pitch = 17, z = 0.12, spark = { 0.5, 0, 0 } }, 0.7, 1), e = "out" }, { 0.17, win({ open = 0.34, pitch = 0, z = -0.3, spark = { 1.5, 0.05, 0 } }, 0, 0), e = "in" }, { 0.27, win({ open = 1.08, pitch = 8, z = -0.1, spark = { 0.9, 0.35, 0 } }, 0.4, 0.6), e = "out" }, { 0.42, win({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0), e = "smooth" },
	})
	-- one window after another opens in the air, all the way to the enemy
	b:film("skill1", { length = 1, hit = 0.42, fade = 0.05, waves = alive({}) }, {
		{ 0, win({ open = 1, pitch = 11 }, 0, 0) }, { 0.25, win({ open = 0.16, pitch = 4, z = 0.4, spark = { 1.2, 0, 1 } }, 0.3, 1, -20), e = "out" }, { 0.4, win({ open = 1.42, pitch = -6, z = -0.36, spark = { 2.4, 0.06, 1 } }, 1, 1, 30), e = "in" }, { 0.72, win({ open = 1.36, pitch = -3, z = -0.3, spark = { 1.8, 0.7, 1 } }, 0.9, 1, 60) }, { 1, win({ open = 1, pitch = 11, spark = { 0, 1, 1 } }, 0, 0, 0), e = "smooth" },
	})
	-- it builds a room around somebody, and makes it smaller
	b:film("skill2", { length = 1.4, hit = 0.45, fade = 0.06, waves = alive({}) }, {
		{ 0, win({ open = 1, pitch = 11 }, 0, 0) }, { 0.3, win({ open = 1.34, pitch = 20, y = 0.4, spark = { 1.4, 0, 2 } }, 1, 1, 45), e = "out" }, { 0.45, win({ open = 0.2, pitch = -8, y = 0.1, z = -0.4, spark = { 2.6, 0.32, 2 } }, 0, 0, 90), e = "in" }, { 0.75, win({ open = 0.26, pitch = -5, z = -0.34, spark = { 2, 0.62, 2 } }, 0.2, 1, 90) }, { 1.0, win({ open = 1.14, pitch = 6, spark = { 0.8, 1, 2 } }, 0.6, 1, 90), e = "back" }, { 1.4, win({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 90), e = "smooth" },
	})
	-- the shutters close, light stands in every slit, somebody pushes, and then the night comes out
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5, waves = alive({}) }, {
		{ 0, win({ open = 1, pitch = 11 }, 0, 0) }, { 0.24, win({ open = 1.18, pitch = 14, y = 0.1, spark = { 0.6, 0, 0 } }, 0.8, 1, 20), e = "out" }, { 0.46, win({ open = 0, y = -0.06, pitch = 0, spark = { 1.2, 0, 0 } }, 0, 0, 0), e = "in" },
		{ 0.66, win({ open = 0, y = -0.02, z = 0, spark = { 1.5, 0, 0 } }, 0.12, 1, -10) }, { 0.74, win({ open = 0.1, y = 0, z = -0.14, spark = { 1.8, 0, 0 } }, 0.3, 1, 10), e = "out" }, { 0.84, win({ open = 0, y = 0.04, z = 0, spark = { 1.8, 0, 0 } }, 0.1, 1, -14), e = "in" }, { 1.0, win({ open = 0.14, y = 0.12, z = -0.18, spark = { 2.2, 0, 0 } }, 0.5, 1, 20), e = "out" }, { 1.1, win({ open = 0, y = 0.2, z = 0, spark = { 2.4, 0, 0 } }, 0.15, 1, -20), e = "in" },
		{ 1.32, win({ open = 0, y = 0.42, z = 0.2, spark = { 2.8, 0, 0 } }, 0, 1, -45), e = "smooth" }, { 1.5, win({ open = 1.44, y = 0.56, z = -0.3, pitch = -10, spark = { 3.6, 0.05, 0 } }, 1, 1, 90), e = "back" }, { 1.95, win({ open = 1.32, y = 0.5, pitch = -4, spark = { 3.2, 0.6, 0 } }, 0.9, 1, 135) }, { 2.5, win({ open = 1, pitch = 11, spark = { 0, 1, 0 } }, 0, 0, 180), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1, waves = alive({}) }, {
		{ 0, win({ open = 1, pitch = 11 }, 0, 0) }, { 0.3, win({ open = 0.1, y = -0.36, pitch = 8, spark = { 0.9, 0, 0 } }, 0, 0), e = "in" }, { 0.5, win({ open = 0.2, y = -0.3, spark = { 1.5, 0, 0 } }, 0.4, 1, 10) }, { 0.66, win({ open = 0.06, y = -0.26, spark = { 1.9, 0, 0 } }, 0.1, 1, -10) },
		{ 0.94, win({ open = 1.42, y = 0.94, pitch = -8, spark = { 3, 0.1, 0 } }, 1, 1, 90), e = "back" }, { 1.5, win({ open = 1.26, y = 1.04, pitch = -2, spark = { 2.8, 0.8, 0 } }, 0.8, 1, 90), e = "smooth" }, { 2.5, win({ open = 1.34, y = 1.14, pitch = -4, spark = { 3, 1, 0 } }, 1, 1, 90), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, {
		{ 0, win({ open = 1, pitch = 11 }, 0, 0) }, { 0.16, win({ open = 1.16, y = 0.08, pitch = 13 }, 0.6, 1), e = "out" }, { 0.36, win({ open = 0, y = -0.05, pitch = 0, spark = { 1, 0, 0 } }, 0.5, 1), e = "in" }, { 0.5, win({ open = 0.04, y = 0.02, spark = { 0.4, 0, 0 } }, 0, 0), e = "out" }, { 0.7, win({ open = 0 }, 0, 0), e = "in" },
	})

	-- ───── aura: cubes that only know straight lines, and a night that leaks ─────
	s:aura(function(d, t, c)
		local heat, ring, throw = Binding.drive(c)
		Ink.show(b, d, t, c, { heaven, room, eyes }, { rank = rank, corner = corner, sign = sign, hot = heat, shine = NIGHT })
		local power, open = c.power, Binding.ajar(c)
		local spine = c.bone("Spine")
		local hot = math.min(heat, 3)
		local coming = throw > 8
		-- they go round in a square, stop at the corners, and turn over
		local n = if d.low then 3 else 4 + rank
		for i = 1, n do
			local x = t * (0.24 + 0.03 * i) * (1 + 0.6 * hot) + i / n * 4
			local leg, f = math.floor(x) % 4, Ease.smooth(math.clamp((x % 1) / 0.72, 0, 1))
			local r = (2.3 + 0.22 * (i % 3)) * (1 - 0.1 * hot) + (if heat > 1.9 and ring > 0.02 and ring < 0.98 and throw < 0.5 then 2.6 * Ease.outCubic(ring) else 0)
			if coming then
				r *= 0.2 + 0.8 * ring
			end
			local ax = if leg == 0 then -1 + 2 * f elseif leg == 1 then 1 elseif leg == 2 then 1 - 2 * f else -1
			local ay = if leg == 0 then 1 elseif leg == 1 then 1 - 2 * f elseif leg == 2 then -1 else -1 + 2 * f
			local at = spine * CFrame.new(ax * r, ay * r * 0.82, 0.5 * math.sin(i * 2.2)) * CFrame.Angles(0, 0, -(math.floor(x) + f) * math.pi / 2)
			cube(d, at, 0.2 + 0.06 * (i % 3), power, i % 3 == 0)
		end
		-- stars drift out of the open window
		if open > 0.4 then
			for i = 1, if d.low then 4 else 12 do
				local x = (t * (0.2 + 0.25 * hot) + i * 0.137) % 1
				local side = Ease.rand(i * 3.3) * 2 - 1
				local at = spine * CFrame.new(side * (1.1 + 0.9 * x), Ease.rand(i * 7.7) * 1.9 - 0.9 + 0.5 * x, -0.3 - 1.7 * x)
				local w = (0.07 + 0.05 * Ease.rand(i * 5.1)) * math.sin(x * math.pi)
				d:ball(at.Position, Vector3.new(w, w * (1 + 0.8 * math.abs(math.sin(t * 6 + i))), w), if i % 3 == 0 then BLUE else STAR, power)
			end
		elseif heat > 0.7 then
			-- shut: blades of light through the slats
			for i = 1, if d.low then 2 else 6 do
				local y = 0.94 - i * 0.32
				local long = (0.5 + 0.5 * Ease.rand(i * 4.1 + math.floor(t * 10))) * hot * 0.8
				for side = -1, 1, 2 do
					local mid = spine * CFrame.new(side * 0.4, y, -0.86)
					d:box(mid * CFrame.new(side * long * 0.5, 0, 0), Vector3.new(long, 0.05, 1.2), if i % 2 == 0 then STAR else BLUE, 0.8 * power)
				end
			end
		end
		if coming then
			-- the cube it comes out of
			local w = 0.4 + 2.6 * Ease.outCubic(math.clamp(ring, 0, 1))
			for i = 0, 3 do
				pane(d, spine * CFrame.new(0, 0, -0.8) * CFrame.Angles(t * 2, i * math.pi / 2 + t * 3, 0) * CFrame.new(0, 0, w / 2), w, w, 0.07, if i % 2 == 0 then LINE else BLUE, (1 - ring * 0.6) * power)
			end
		elseif throw > 0.6 and throw < 1.4 and ring > 0.02 and ring < 0.98 then
			-- a street of windows, each one opens as the last one shuts
			local many = if d.low then 4 else 8
			for i = 0, many - 1 do
				local x = math.clamp((ring - i / many * 0.6) / 0.4, 0, 1)
				if x > 0 and x < 1 then
					local grow = math.sin(x * math.pi)
					local at = spine * CFrame.new(0, 0.1, -1 - i * 0.95) * CFrame.Angles(0, 0, i * 0.2)
					pane(d, at, (1.0 + 0.3 * i) * grow, (1.3 + 0.36 * i) * grow, 0.09, if i % 2 == 0 then LINE else BLUE, power)
				end
			end
		elseif throw > 1.6 and throw < 2.4 and ring > 0.02 and ring < 0.98 then
			-- a room around the place in front of it, and then a smaller one
			local shut = Ease.inCubic(math.clamp(ring / 0.62, 0, 1))
			local w = 3.4 * (1 - shut) + 0.3
			local fade = 1 - math.clamp((ring - 0.7) / 0.28, 0, 1)
			local mid = spine * CFrame.new(0, 0.2, -4.2) * CFrame.Angles(0, t * 2.4, 0)
			for i = 0, 3 do
				pane(d, mid * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, w / 2), w, w, 0.1, LINE, fade * power)
			end
			d:box(mid, Vector3.one * w * 0.94, NIGHT, 0.4 * fade * power, "glass")
			if shut >= 1 and not d.low then
				for i = 1, 8 do
					local a = i * 0.785 + 0.4
					local far = (ring - 0.62) * 5
					d:box(mid * CFrame.new(math.cos(a) * far, math.sin(a) * far, 0) * CFrame.Angles(0, 0, a), Vector3.new(0.6, 0.06, 0.06), STAR, fade * power)
				end
			end
		end
		if heat > 1.9 and throw < 0.5 then
			-- windows open in the air behind it, and in every one of them somebody is awake
			local k = Ease.outCubic(math.clamp((heat - 1.9) / 1.1, 0, 1))
			for i, q in { { -2.7, 1.5, 1.5 }, { 2.7, 1.5, 1.5 }, { 0, 2.9, 1.2 }, { -3.2, -0.6, 1.1 }, { 3.2, -0.6, 1.1 } } do
				if d.low and i > 3 then
					break
				end
				local open2 = math.clamp(k * 1.6 - i * 0.12, 0, 1)
				local at = spine * CFrame.new(q[1], q[2], 1.6) * CFrame.Angles(0, q[1] * -0.07, 0)
				d:box(at * CFrame.new(0, 0, 0.06), Vector3.new(q[3], q[3] * 1.2 * open2, 0.05), NIGHT, power, "smooth")
				pane(d, at, q[3], q[3] * 1.2 * open2, 0.1, LINE, power)
				local blink = if (t * 0.9 + i * 0.37) % 1 > 0.93 then 0.1 else 1
				for side = -1, 1, 2 do
					d:ball(at * CFrame.new(side * q[3] * 0.22, 0, -0.06) * CFrame.Angles(0, 0, side * -0.26), Vector3.new(q[3] * 0.32, 0.12 * open2 * blink, 0.05), WHITE, open2 * power)
				end
			end
		end
		if ring > 0.01 and ring < 0.99 and throw < 0.5 then
			-- where others send rings, this sends squares
			local out = 1 - (1 - ring) ^ 2
			local w = 1.6 + out * (4.2 + hot * 0.7)
			pane(d, spine * CFrame.new(0, 0, -0.4) * CFrame.Angles(0, 0, ring * 0.8), w, w, 0.2 * (1 - ring), BLUE, (1 - ring) * power)
			pane(d, spine * CFrame.new(0, 0, -0.4) * CFrame.Angles(0, 0, -ring * 0.8), w * 0.74, w * 0.74, 0.14 * (1 - ring), LINE, (1 - ring) * power)
		end
		Binding.glow(d, c, STAR, heat + 0.2, power * (0.94 + 0.06 * math.sin(t * 5)))
	end)
end
