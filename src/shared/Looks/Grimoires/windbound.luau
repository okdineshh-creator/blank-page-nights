--!strict
-- Windbound: a book with real wings for covers and a paper wheel on top.
-- Habit: it cannot stop reading itself. Pages turn one after another for as long as it is open.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Binding = require(script.Parent.Shared.Binding)
local Ink = require(script.Parent.Shared.Ink)

local AIR, WHITE, TEAL = Color3.fromHex("7FE3C4"), Color3.fromHex("E3FFF4"), Color3.fromHex("2FA08F")
-- long feathers: angle while spread, angle while folded, length
local LONG = { { 24, -22, 1.02 }, { 2, -40, 1.14 }, { -21, -56, 1.16 }, { -45, -70, 1.08 }, { -68, -82, 0.96 } }

local INK, POPPY, LINE = Color3.fromHex("2F5375"), Color3.fromHex("EC5A4E"), Color3.fromHex("6F93A8")

-- ───── what the pages show ─────
local function gull(p: Ink.Pen, x: number, y: number, size: number, t: number, color: Color3, k: number)
	if x > -0.95 and x < 0.95 then
		local beat = math.sin(t * 9 + y * 7)
		local tip = y + size * (0.28 + 0.4 * beat)
		p:trace({ { x - size, tip }, { x - size * 0.5, y + size * 0.3 }, { x, y }, { x + size * 0.5, y + size * 0.3 }, { x + size, tip } }, 0.14, color, 1, k)
	end
end
-- 1: a windmill turns, gulls cross the other page
local function mill(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	l:line(-0.95, -0.92, -0.95 + 1.9 * k, -0.92, 0.12, TEAL)
	l:line(-0.36, -0.86, -0.17, 0.15 * k, 0.2, INK)
	l:line(0.36, -0.86, 0.17, 0.15 * k, 0.2, INK)
	l:box(0, -0.42, 0.46 * k, 0.9 * k, 0, LINE, 1, -0.004)
	for i = 1, 4 do
		local a = i * math.pi / 2 - t * 2.6
		local cx, sy = math.cos(a), math.sin(a)
		l:line(0, 0.22, cx * 0.86 * k, 0.22 + sy * 0.86 * k, 0.08, INK, 1, 0.02)
		l:box(cx * 0.55 - sy * 0.12, 0.22 + sy * 0.55 + cx * 0.12, 0.56 * k, 0.24, math.deg(a), POPPY, 1, 0.014)
	end
	l:oval(0, 0.22, 0.24, 0.24, 0, INK, k, 0.036)
	for i, g in { { 0, 0.55, 0.34 }, { 0.36, -0.05, 0.44 }, { 0.7, -0.6, 0.3 } } do
		gull(r, ((t / 3.4 + g[1]) % 1) * 2.6 - 1.3, g[2] + math.sin(t * 1.7 + i) * 0.1, g[3], t, if i == 2 then INK else TEAL, k)
	end
end
-- 2: a dandelion lets go of its seeds, and they sail over to the other page
local function clockFlower(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	local sway = math.sin(t * 1.8) * 0.08
	l:trace({ { -0.4, -1.05 }, { -0.36, -0.6 }, { -0.42 + sway, -0.05 } }, 0.11, TEAL, k)
	l:petal(-0.38, -0.95, 0.5 * k, 0.17, 40, TEAL)
	for i = 1, 8 do
		local a = i * math.pi / 4 + t * 0.2
		l:line(-0.42 + sway, 0.05, -0.42 + sway + math.cos(a) * 0.4 * k, 0.05 + math.sin(a) * 0.4 * k, 0.07, INK, 0.9, 0.01)
	end
	l:oval(-0.42 + sway, 0.05, 0.22, 0.22, 0, POPPY, k, 0.03)
	for i = 1, 5 do
		local x = (t / 3.6 + i * 0.2) % 1
		local at, y = -0.2 + x * 3.4, 0.05 + x * 0.5 + math.sin(t * 2.4 + i * 2) * 0.22 - (i % 3) * 0.22
		local p, px = l, at
		if at > 1.05 then
			p, px = r, at - 2.15
		end
		if px > -0.9 and px < 0.9 and y < 1 then
			p:line(px, y, px + 0.05, y - 0.26, 0.05, INK, k)
			for j = -1, 1 do
				p:line(px, y, px + j * 0.15, y + 0.17, 0.05, INK, k)
			end
		end
	end
end
-- 3: gusts draw their own curls
local CURL: { { number } } = { { -1, 0 }, { -0.5, 0.05 }, { 0, 0 }, { 0.42, 0.06 }, { 0.66, 0.3 }, { 0.5, 0.54 }, { 0.22, 0.46 }, { 0.26, 0.26 }, { 0.42, 0.28 } }
local function gusts(l: Ink.Pen, r: Ink.Pen, k: number, t: number)
	for n, p in { l, r } do
		for i = 0, 1 do
			local x = (t / 1.9 + i * 0.5 + n * 0.23) % 1
			local points = {}
			for j, q in CURL do
				points[j] = { q[1] * (1 - i * 0.24), -0.72 + i * 0.86 + q[2] * (1 - i * 0.2) }
			end
			p:part(points, x * 1.7 - 0.7, x * 1.7, 0.15, if (i + n) % 2 == 0 then INK else TEAL, k)
		end
	end
end

-- what it earns, seen from the page side: corners from level 5, small things that rise from level 10
local function corner(p: Ink.Pen, x: number, y: number, out: number, up: number, rank: number)
	-- a feather
	local color = if rank >= 4 then Color3.fromHex("FFC94D") else TEAL
	local turn = if out > 0 then 180 + up * 24 else -up * 24
	p:petal(x + out * 0.04, y, 0.78, 0.27, turn, color)
	p:petal(x + out * 0.04, y - up * 0.02, 0.44, 0.17, turn, AIR, 1, 0.012)
	p:petal(x + out * 0.04, y, 0.3, 0.2, turn - up * out * 52, color, 1, 0.004)
end
local function sign(d: any, at: CFrame, w: number, a: number, i: number, t: number)
	local cf = at * CFrame.Angles(0.3, math.sin(t * 2 + i) * 0.6, math.sin(t * 2.4 + i * 1.7) * 0.8)
	d:ball(cf, Vector3.new(w * 0.42, w * 1.3, 0.05), WHITE, a, "smooth")
	d:ball(cf * CFrame.new(0, w * 0.42, 0.02), Vector3.new(w * 0.3, w * 0.46, 0.05), AIR, a)
end

return function(s: Kit.Builder, tier: number?)
	local rank = tier or 0
	local bright = rank >= 2
	s:palette({
		plume = "D9E6E8", plume2 = "B9D9E2", plume3 = "94C7D8", tip = if rank >= 1 then "F6BE4E" else "5CC4C6", tip2 = if rank >= 1 then "FFE09A" else "8EDBDA", quill = if bright then "7FE3C4" else "9CC9D6",
		board = "35527E", boardDeep = "223A5E", gold = if rank >= 4 then "FFC83F" else "E3A63C", goldPale = "FFE7A8", gem = "7FE3C4", wood = "B98350", red = "FF7466", cream = "FFF3D2",
		page = "D6CCAB", pageEdge = "B9B79F", pageLine = "6F93A8", ink = "35527E", sash = "FF7466",
	})
	local b = Binding.new(s, { w = 1.9, thick = 0.5, pw = 1.46, ph = 1.84, py = -0.06, lean = 16, leaves = { 0.985, 0.9, -0.9, -0.985 } })

	-- one feather: root, direction, length. Body, coloured tip and quill
	local function feather(p: Binding.Pen, x: number, y: number, deg: number, long: number, wide: number, z: number, body: string, tip: string, detail: number)
		local a = math.rad(deg)
		local c, n = math.cos(a), math.sin(a)
		p:oval(x - c * 0.08, y - n * 0.08, x + c * long, y + n * long, wide, z, 0.11, body, { d = detail })
		p:oval(x + c * long * 0.58, y + n * long * 0.58, x + c * long * 1.05, y + n * long * 1.05, wide * 0.68, z + 0.005, 0.105, tip, { d = math.max(detail, 2), shadow = false })
		p:bar(x + c * long * 0.2, y + n * long * 0.2, x + c * long * 0.86, y + n * long * 0.86, 0.03, z + 0.058, 0.02, "quill", { d = 3, shadow = false, line = false, mat = if bright then "neon" else "smooth" })
	end

	b:both(function(p, side)
		-- blue leather board under the feathers
		p:plate(0.04, -1.12, 1.36, 0.92, 0.05, 0.1, "board")
		p:plate(1.3, -0.86, 1.62, 0.92, 0.05, 0.1, "board")
		p:disc(1.34, -0.84, 0.56, 0.05, 0.1, "board")
		p:bar(0.08, -1.08, 1.34, -1.08, 0.09, 0.09, 0.08, "gold", { mat = "metal" })
		p:arc(1.34, -0.84, 0.245, -90, 0, 3, 0.09, 0.09, 0.08, "gold", { mat = "metal", d = 2 })
		-- the shoulder and arm of the wing
		p:vine({ { 0.02, 0.8, 0.13, 0.36 }, { 0.5, 1.1, 0.15, 0.46 }, { 1.02, 1.14, 0.15, 0.44 }, { 1.42, 0.98, 0.13, 0.36 } }, 5, "plume")
		-- middle feathers hang over the board, short ones over those
		for i = 0, 4 do
			feather(p, 0.22 + i * 0.28, 0.66 + 0.06 * math.min(i, 3), -92 + i * 6, 1.5 - i * 0.07, 0.42, 0.18 - i * 0.012, "plume2", "tip2", 1)
		end
		for i = 0, 3 do
			p:oval(0.26 + i * 0.32, 1.06, 0.28 + i * 0.35, 0.42 + 0.03 * i, 0.4, 0.25, 0.13, if i % 2 == 0 then "plume" else "plume3", { d = 2, shadow = false })
		end
		-- long feathers, each on its own joint
		local letter = if side == 1 then "F" else "B"
		for j, f in LONG do
			local name = "Quill" .. letter .. j
			s:bone(name, p.bone, { side * 1.4, 0.94, 0.15 - j * 0.02 })
			feather(Binding.pen(s, name, side), 0, 0, f[1], f[3] * (if rank >= 3 then 1.1 else 1), 0.38, 0, if j % 2 == 0 then "plume2" else "plume", "tip", 1)
			if rank >= 3 and j < 5 then
				-- a second, longer row behind the first
				feather(Binding.pen(s, name, side), 0, 0, f[1] - 11, f[3] * 1.42, 0.32, -0.06, "plume3", "gold", 2)
			end
		end
		-- jewel on the wrist
		p:disc(1.4, 0.98, 0.42, 0.33, 0.1, "gold", { mat = "metal" })
		p:dome(1.4, 0.98, 0.28, 0.37, 0.1, "gem", { mat = "neon", shadow = false })
		if rank >= 1 then
			p:vine({ { 0.3, 1.24, 0.3, 0.07 }, { 0.72, 1.36, 0.34, 0.08 }, { 1.16, 1.28, 0.32, 0.07 } }, 3, "gold", { mat = "metal", d = 2 })
		end
	end)

	-- spine: a rolled sash with gold rings
	s:cyl("Spine", 0.42, 2.0, { 0, -0.1, 0.12 }, "boardDeep")
	for i = -1, 1 do
		s:cyl("Spine", 0.5, 0.13, { 0, -0.1 + i * 0.72, 0.12 }, "gold", { mat = "metal", d = if i == 0 then 1 else 2 })
	end
	s:ball("Spine", { 0.4, 0.4, 0.4 }, { 0, 0.98, 0.12 }, "gold", { mat = "metal" })

	-- the paper wheel on its stick
	s:bone("Mast", "Spine", { 0, 1.0, 0.12 })
	s:cyl("Mast", 0.09, 0.8, { 0, 0.42, 0 }, "wood")
	s:bone("Wheel", "Mast", { 0, 0.92, -0.12 })
	local wheel = Binding.pen(s, "Wheel", 1)
	for i = 0, 5 do
		local a = math.rad(i * 60)
		local c, n = math.cos(a), math.sin(a)
		wheel:corner({ 0, 0 }, { c * 0.62, n * 0.62 }, { -n * 0.27, c * 0.27 }, if i % 2 == 0 then 0.02 else -0.02, 0.05, if i % 2 == 0 then "red" else "cream", { mat = if bright and i % 2 == 0 then "neon" else "smooth", shadow = i % 2 == 0 })
	end
	wheel:dome(0, 0, 0.2, -0.05, 0.08, "gold", { mat = "metal" })

	-- tail
	s:bone("Tail", "Spine", { 0, -1.1, 0.12 })
	local tail = Binding.pen(s, "Tail", 1)
	for i, f in { { -90, 0.98 }, { -66, 0.78 }, { -114, 0.78 } } do
		feather(tail, 0, 0.1, f[1], f[2] * (if rank >= 4 then 1.7 else 1), 0.34, if i == 1 then 0 else 0.03, if i == 1 then "plume" else "plume3", "tip", if i == 1 then 1 else 2)
	end
	if rank >= 4 then
		for _, f in { { -48, 1.2 }, { -132, 1.2 } } do
			feather(tail, 0, 0.1, f[1], f[2], 0.28, 0.05, "plume2", "gold", 2)
		end
	end
	s:sway({ "Tail" }, { stiff = 70, damp = 6, lift = 26, wind = 4 })
	b:ribbon("Sash", { 0.12, -1.02, -0.06 }, 5, 0.27, 0.2, "sash", { stiff = 26, damp = 3, lift = 80, wind = 16 })

	-- ───── animation ─────
	-- spark: x wind, y ring (0 to 1), z down feathers
	-- spread: 1 as built, 0 folded, above 1 every feather stretched. bend: tips swept back
	local function wing(o: any, spread: number, bend: number?): any
		for j, f in LONG do
			local turn = if spread <= 1 then (f[2] - f[1]) * (1 - spread) else (spread - 1) * (30 - j * 11)
			o["QuillF" .. j] = { 0, (bend or 0), turn }
			o["QuillB" .. j] = { 0, -(bend or 0), -turn }
		end
		return o
	end
	local function shut(o: any, spread: number?): any
		o.open = o.open or 0
		o.Mast = b:mid(o.open, { y = o.mast or 0 })
		return wing(o, spread or 0.05)
	end
	local waves: { { any } } = { { "CoverF", "ry", 11, 2 }, { "CoverB", "ry", -11, 2 }, { "Book", "y", 0.16, 2, 0.3 }, { "Book", "rz", 2.5, 4 }, { "Book", "rx", 3, 2, 0.1 }, { "Mast", "rz", 3, 2, 0.4 } }
	for j = 1, 5 do
		table.insert(waves, { "QuillF" .. j, "ry", 9 + j, 2, -0.13 - j * 0.03 })
		table.insert(waves, { "QuillB" .. j, "ry", -9 - j, 2, -0.13 - j * 0.03 })
		table.insert(waves, { "QuillF" .. j, "rz", 5 - j, 2, 0.1 })
		table.insert(waves, { "QuillB" .. j, "rz", j - 5, 2, 0.1 })
	end
	-- the wind reads it: a page goes over every second or two, and sometimes two at once
	b:film("idle", { length = 6, loop = true, cues = { { 2.3, "gust" } }, waves = waves }, Ink.turning(b, 6, {
		{ 0, { pitch = 10, Wheel = { 0, 0, 0 } } }, { 6, { pitch = 10, Wheel = { 0, 0, -1440, e = "lin" } } },
	}, { { 0.7, 1, 0.65 }, { 2.4, 2, 0.6 }, { 4.6, 1, 0.65 } }))
	local still: { { any } } = { { "Book", "y", 0.1, 4 }, { "Book", "ry", 6, 4 } }
	for j = 1, 5 do
		table.insert(still, { "QuillF" .. j, "rz", 3, 2, j * 0.1 })
		table.insert(still, { "QuillB" .. j, "rz", -3, 2, j * 0.1 })
	end
	b:film("rest", { length = 4, loop = true, waves = still }, {
		{ 0, shut({ Wheel = { 0, 0, 0 } }) }, { 1.8, shut({}) }, { 2.1, shut({ open = 0.1, y = 0.08 }, 0.4), e = "out" }, { 2.5, shut({}), e = "smooth" }, { 4, shut({ Wheel = { 0, 0, -360, e = "lin" } }) },
	})
	-- dives in with its wings folded and catches itself
	b:film("appear", { length = 1.3, fade = 0 }, {
		{ 0, shut({ x = 1.6, y = 4, z = 1, roll = -50, spark = { 1.4, 0, 0 }, Wheel = { 0, 0, 0 } }) }, { 0.42, shut({ x = 0.2, y = -0.9, roll = -20, spark = { 1.4, 0, 0 } }), e = "in" }, { 0.62, wing({ open = 1.3, y = -0.5, pitch = 20, spark = { 1.6, 0.1, 1 }, Mast = { 0, 0, 0 } }, 1.5, -20), e = "back" },
		{ 0.86, wing({ open = 0.6, y = 0.5, pitch = 2, spark = { 1, 0.5, 0.5 } }, 0.9, 24), e = "smooth" }, { 1.06, wing({ open = 1.14, y = 0.2, pitch = 12, spark = { 0.5, 0.8, 0.2 } }, 1.2, -14), e = "smooth" }, { 1.3, wing({ open = 1, pitch = 10, spark = { 0, 1, 0 }, Wheel = { 0, 0, -1440, e = "out" } }, 1), e = "smooth" },
	})
	-- one sharp beat
	b:film("basic", { length = 0.42, hit = 0.26, fade = 0.03 }, {
		{ 0, wing({ open = 1, pitch = 10, Wheel = { 0, 0, 0 } }, 1) }, { 0.06, wing({ open = 1.24, pitch = 16, z = 0.12 }, 1.3, -16), e = "out" }, { 0.15, wing({ open = 0.52, pitch = -4, z = -0.26, spark = { 1.2, 0, 0.6 }, leaves = { 0.5, 0.3, -0.3, -0.5 } }, 1.4, 26), e = "in" }, { 0.28, wing({ open = 1.08, pitch = 9, spark = { 0.5, 0, 0 } }, 1, -8), e = "out" }, { 0.42, wing({ open = 1, pitch = 10, Wheel = { 0, 0, -360, e = "out" } }, 1), e = "smooth" },
	})
	-- leans far back, then sweeps both wings through
	b:film("skill1", { length = 1.0, hit = 0.42, fade = 0.05 }, {
		{ 0, wing({ open = 1, pitch = 10, Wheel = { 0, 0, 0 } }, 1) }, { 0.26, wing({ open = 1.46, pitch = 28, y = 0.42, z = 0.5, yaw = 16, spark = { 0.6, 0, 0 } }, 1.6, -26), e = "out" }, { 0.41, wing({ open = 0.36, pitch = -20, y = -0.1, z = -0.6, yaw = -12, spark = { 2.2, 0, 1.6 }, leaves = { 0.4, 0.2, -0.2, -0.4 } }, 1.3, 34), e = "in" },
		{ 0.62, wing({ open = 1.2, pitch = -4, y = 0.2, z = -0.3, spark = { 1.4, 0.5, 0.6 }, leaves = { 0.9, 0.5, -0.5, -0.9 } }, 1.4, -20), e = "out" }, { 1.0, wing({ open = 1, pitch = 10, spark = { 0, 1, 0 }, Wheel = { 0, 0, -1440, e = "out" } }, 1), e = "smooth" },
	})
	-- wraps itself in its wings and spins up a twister
	b:film("skill2", { length = 1.45, hit = 0.45, fade = 0.06 }, {
		{ 0, wing({ open = 1, pitch = 10, Wheel = { 0, 0, 0 }, Mast = { 0, 0, 0 } }, 1) }, { 0.18, shut({ open = 0.14, pitch = 0, yaw = 40, y = -0.3, spark = { 0.8, 0, 0 } }, 0.2), e = "out" }, { 0.45, shut({ open = 0.1, yaw = -260, y = 0.2, spark = { 2.2, 0, 1.4 } }, 0.35), e = "in" }, { 0.98, shut({ open = 0.2, yaw = -900, y = 0.9, spark = { 2.4, 0.2, 1.4 } }, 0.6), e = "lin" },
		{ 1.18, wing({ open = 1.3, yaw = -1080, y = 0.6, pitch = 4, spark = { 1.6, 0.6, 1 }, Mast = { 0, 0, 0 } }, 1.5, -20), e = "out" }, { 1.45, wing({ open = 1, yaw = -1080, pitch = 10, spark = { 0, 1, 0 }, Wheel = { 0, 0, -2160, e = "out" } }, 1), e = "smooth" },
	})
	-- three beats, each higher, then everything forward
	b:film("burst", { length = 2.5, hit = 1.7, fade = 0.08, peak = 1.5 }, {
		{ 0, wing({ open = 1, pitch = 10, Wheel = { 0, 0, 0 } }, 1) }, { 0.2, wing({ open = 1.3, pitch = 16, y = -0.2, spark = { 0.6, 0, 0 } }, 1.4, -22), e = "smooth" }, { 0.38, wing({ open = 0.6, pitch = 4, y = 0.4, spark = { 1, 0, 0.4 }, leaves = { 0.6, 0.3, -0.3, -0.6 } }, 1.1, 26), e = "in" }, { 0.62, wing({ open = 1.36, pitch = 18, y = 0.3, spark = { 1.2, 0, 0.4 } }, 1.5, -24), e = "smooth" },
		{ 0.8, wing({ open = 0.52, pitch = 2, y = 0.95, spark = { 1.6, 0, 0.8 }, leaves = { 0.5, 0.2, -0.2, -0.5 } }, 1.1, 28), e = "in" }, { 1.24, wing({ open = 1.5, pitch = 30, y = 1.2, z = 0.6, spark = { 2, 0, 0.8 } }, 1.7, -30), e = "out" }, { 1.32, wing({ open = 1.52, pitch = 31, y = 1.22, z = 0.62, spark = { 2, 0, 0.8 } }, 1.7, -30) },
		{ 1.5, wing({ open = 0.3, pitch = -24, y = 0.3, z = -0.7, spark = { 3.4, 0, 3 }, leaves = { 0.3, 0.1, -0.1, -0.3 } }, 1.2, 40), e = "in" }, { 1.76, wing({ open = 1.34, pitch = -8, y = 0.5, z = -0.3, spark = { 3.2, 0.35, 2 }, leaves = { 0.9, 0.5, -0.5, -0.9 } }, 1.6, -24), e = "back" }, { 2.5, wing({ open = 1, pitch = 10, spark = { 0, 1, 0 }, Wheel = { 0, 0, -3600, e = "smooth" } }, 1), e = "smooth" },
	})
	b:film("open", { length = 2.5, hold = true, fade = 0.1 }, {
		{ 0, wing({ open = 1, pitch = 10, Wheel = { 0, 0, 0 }, Mast = { 0, 0, 0 } }, 1) }, { 0.3, shut({ open = 0.2, y = -0.6, spark = { 1, 0, 0.4 } }, 0.2), e = "in" }, { 0.72, wing({ open = 1.36, y = 1.0, pitch = -4, spark = { 2.4, 0.1, 2 }, Mast = { 0, 0, 0 } }, 1.8, -26), e = "back" }, { 1.12, wing({ open = 0.86, y = 1.3, pitch = 2, spark = { 2.6, 0.7, 0.8 } }, 1.5, 22), e = "smooth" },
		{ 1.52, wing({ open = 1.32, y = 1.15, pitch = -2, spark = { 3, 0.95, 1 } }, 1.8, -20), e = "smooth" }, { 2.0, wing({ open = 0.92, y = 1.4, pitch = 2, spark = { 3, 1, 0.8 } }, 1.6, 18), e = "smooth" }, { 2.5, wing({ open = 1.26, y = 1.3, pitch = 0, spark = { 3.2, 1, 0.8 }, Wheel = { 0, 0, -3600, e = "lin" } }, 1.75, -10), e = "smooth" },
	})
	b:film("close", { length = 0.7, hold = true, fade = 0.05 }, { { 0, wing({ open = 1, pitch = 10, Mast = { 0, 0, 0 } }, 1) }, { 0.16, wing({ open = 1.24, y = 0.2, pitch = 6 }, 1.4, -18), e = "out" }, { 0.46, shut({ y = -0.1, spark = { 0.3, 0, 0.6 } }, 0.2), e = "in" }, { 0.58, shut({ open = 0.05, y = 0.03 }, 0.1), e = "out" }, { 0.7, shut({}), e = "smooth" } })

	-- ───── aura: down feathers, thin lines of wind, and wings of light when it gives everything ─────
	s:aura(function(d, t, c)
		local wind, ring, down = Binding.drive(c)
		Ink.show(b, d, t, c, { mill, clockFlower, gusts }, { rank = rank, corner = corner, sign = sign, hot = wind, shine = AIR, words = LINE })
		local power = c.power
		local spine, wheel0 = c.bone("Spine"), c.bone("Wheel")
		-- lines of wind bend round the wings
		for i = 1, if d.low then 2 else 4 do
			local x = (t * (0.5 + 0.22 * math.min(wind, 3)) + i * 0.25) % 1
			local side = if i % 2 == 0 then 1 else -1
			local points = {}
			for k = 0, 6 do
				local u = x * 1.7 - 0.35 - k * 0.055
				points[7 - k] = (spine * CFrame.new(side * (2.5 - 1.1 * math.sin(math.clamp(u, 0, 1) * math.pi)), 0.8 - (i % 3) * 0.7 + math.sin(u * 6 + i) * 0.1, 2.2 - u * 4.6)).Position
			end
			d:path(points, 0.01, 0.05 + 0.02 * math.min(wind, 2), WHITE, 0, Kit.Ease.bump(x) * power)
		end
		-- small down feathers drift, or fly off when it beats
		local n = (if d.low then 3 else 5) + math.floor(math.min(down, 3) * 4)
		for i = 1, n do
			local x = (t * (0.22 + 0.3 * math.min(down, 2)) + i * 0.381) % 1
			local a = i * 2.4
			local r = 1.2 + x * (0.8 + 1.4 * math.min(down, 2))
			local at = spine.Position + Vector3.new(math.cos(a) * r + math.sin(t * 2.4 + i) * 0.2, 1.2 - x * 2.6 + math.min(down, 2) * x * 1.8, math.sin(a) * r * 0.7)
			d:ball(CFrame.new(at) * CFrame.Angles(math.sin(t * 2 + i), a, math.cos(t * 2.6 + i) * 0.8), Vector3.new(0.3, 0.05, 0.13), WHITE, math.min(1, (1 - x) * 3) * power, "smooth")
		end
		-- the wheel hums
		local face = wheel0 * CFrame.new(0, 0, -0.1) * CFrame.Angles(math.rad(90), 0, 0)
		if bright or wind > 0.4 then
			d:ring(face, 0.72, 0.045, AIR, 0.85 * power, 250)
			d:ring(face, 0.84 + 0.1 * math.min(wind, 2), 0.03, WHITE, math.min(1, wind) * 0.7 * power)
		end
		local great = math.clamp((wind - 1.9) / 1.1, 0, 1)
		if great > 0.02 then
			for _, side in { 1, -1 } do
				for i = 1, if d.low then 3 else 6 do
					local a = math.rad(46 - i * 15 + math.sin(t * 2.4 - i * 0.3) * 6)
					local long = (3.0 - math.abs(i - 2.5) * 0.24) * great
					local cf = spine * CFrame.new(side * 0.8, 0.5, 0.8 + i * 0.02) * CFrame.Angles(0, 0, if side == 1 then a else math.pi - a) * CFrame.new(long * 0.5, 0, 0)
					d:ball(cf, Vector3.new(long, 0.34, 0.06), if i % 2 == 0 then AIR else WHITE, 0.6 * great * power)
				end
			end
		end
		if rank >= 4 then
			local halo = spine * CFrame.new(0, 0.3, 0.75) * CFrame.Angles(math.rad(90), 0, 0)
			d:ring(halo * CFrame.Angles(0, t * 0.8, 0), 2.1, 0.06, AIR, 0.8 * power, 280)
			d:ring(halo * CFrame.Angles(0, -t * 1.1, 0), 2.28, 0.035, WHITE, 0.7 * power, 200)
		end
		Binding.wave(d, spine * CFrame.new(0, 0, -0.4), ring, 3, AIR, WHITE)
		Binding.seal(d, spine * CFrame.new(0, 0.2, 1.1), 2.6, t * 1.2, great, TEAL, WHITE, 3)
		Binding.glow(d, c, AIR, wind + 0.2, power)
	end)
end
