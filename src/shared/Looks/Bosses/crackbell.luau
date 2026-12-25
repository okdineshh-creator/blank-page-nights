--!strict
-- Crackbell: the hermit king of the bell tower. He wears the great bell he broke as armour and fights with its clapper.
-- He can duck inside. The crack glows, and so does the one across his eye.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Human = require(script.Parent.Parent.Knights.Parts.human)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)

-- the bell from the lip up: width, height
local SLICES = { { 9.0, 0.3 }, { 8.5, 0.3 }, { 7.95, 0.36 }, { 7.42, 0.44 }, { 6.94, 0.54 }, { 6.52, 0.62 }, { 6.2, 0.68 }, { 5.96, 0.72 }, { 5.8, 0.74 } }
local LIP = -7.3
local function radiusAt(y: number): number
	local at = LIP
	for i, s in SLICES do
		if y < at + s[2] then
			local nextOne = SLICES[math.min(i + 1, #SLICES)]
			return (s[1] + (nextOne[1] - s[1]) * math.clamp((y - at) / s[2], 0, 1)) / 2
		end
		at += s[2]
	end
	local up = (y - at) / 2.55
	return 2.9 * math.sqrt(math.max(0, 1 - up * up))
end
-- a point on the outside of the bell. turn: degrees from the front, plus = his right
local function onBell(y: number, turn: number, out: number?): { number }
	local r = radiusAt(y) + (out or 0)
	return { math.sin(math.rad(turn)) * r, y, -math.cos(math.rad(turn)) * r }
end

-- a flat strip that follows points on the bell: sharp corners, unlike a tube
local function strip(s: any, points: { { number } }, w0: number, w1: number, color: string, opts: any)
	local n = #points
	for i = 1, n - 1 do
		local a = Vector3.new(points[i][1], points[i][2], points[i][3])
		local b = Vector3.new(points[i + 1][1], points[i + 1][2], points[i + 1][3])
		local mid = (a + b) / 2
		local up = (b - a).Unit
		local back = -Vector3.new(mid.X, 0, mid.Z).Unit -- away from the outside
		local x = up:Cross(back).Unit
		local z = x:Cross(up).Unit
		local w = w0 + (w1 - w0) * (i - 0.5) / (n - 1)
		local o = table.clone(opts)
		o.rot = { math.deg(math.asin(math.clamp(-z.Y, -1, 1))), math.deg(math.atan2(z.X, z.Z)), math.deg(math.atan2(x.Y, up.Y)) }
		s:box("Bell", { w, (b - a).Magnitude + w * 0.55, opts.thick or 0.16 }, { mid.X, mid.Y, mid.Z }, color, o)
	end
end

return function(s: Kit.Builder)
	s:palette({
		bronze = "8F6638", deep = "4E3826", patina = "3E746B", robe = "2B2439", silver = "C4C2CE", gold = "C99C4C",
		flesh = "B8947B", shade = "795B50", iron = "383645", rope = "8A7252", glow = "FFCB45", ink = "15111C",
	})
	s.info.height = 15
	s.info.radius = 4.7

	s:bone("Hips", "Root", { 0, 3.3, 0 })
	s:bone("Bell", "Hips", { 0, 8.2, 0 })
	s:bone("Core", "Bell", { 0, 0, 0 })
	s:bone("Body", "Hips", { 0, 8.15, 0 })
	s:bone("Head", "Body", { 0, 1.15, -0.5 })
	s:mirror(function(side, L)
		s:bone("Leg" .. L, "Hips", { side * 1.35, 0.4, 0 }, { 0, -side * 10, 0 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -3.15, 0 })
	end)
	s:bone("ArmR", "Body", { 2.9, -0.25, -0.1 }, { 14.6, -23.7, 24 })
	s:bone("ForeR", "ArmR", { 0, -2.7, 0 }, { 47.9, -4.8, -28 })
	s:bone("HandR", "ForeR", { 0, -2.5, 0 })
	s:bone("Club", "HandR", { 0, -0.35, -0.15 }, { -53.2, 0, -4.4 })
	s:bone("ArmL", "Body", { -2.9, -0.25, -0.1 }, { 4, 0, -46 })
	s:bone("ForeL", "ArmL", { 0, -2.7, 0 }, { 36, -20, 10 })
	s:bone("HandL", "ForeL", { 0, -2.5, 0 })

	-- ───── the bell ─────
	local y = LIP
	for i, slice in SLICES do
		s:cyl("Bell", slice[1], slice[2] + 0.02, { 0, y + slice[2] / 2, 0 }, "bronze", { mat = "metal", d = if i == 2 or i == 4 or i == 6 then 2 else 1 })
		y += slice[2]
	end
	s:ball("Bell", { 5.8, 5.1, 5.8 }, { 0, y, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 8.4, 0.12, { 0, LIP + 0.06, 0 }, "ink")
	s:cyl("Bell", 9.16, 0.14, { 0, LIP + 0.2, 0 }, "gold", { mat = "metal", d = 2 })
	s:cyl("Bell", 7.3, 0.62, { 0, LIP + 1.72, 0 }, "deep", { mat = "metal" })
	s:cyl("Bell", 7.5, 0.12, { 0, LIP + 1.4, 0 }, "gold", { mat = "metal", d = 2 })
	s:cyl("Bell", 7.16, 0.12, { 0, LIP + 2.06, 0 }, "gold", { mat = "metal", d = 2 })
	s:cyl("Bell", 5.96, 0.34, { 0, LIP + 4.5, 0 }, "patina", { d = 2 })
	-- old writing cut into the dark band
	for i = 0, 10 do
		local turn = -100 + i * 20
		if math.abs(turn) > 12 then
			local at = onBell(LIP + 1.72, turn, 0.06)
			s:box("Bell", { 0.1, 0.36, 0.12 }, at, "gold", { rot = { 0, -turn, if i % 2 == 0 then 0 else 24 }, d = 3, line = false, shadow = false })
			s:box("Bell", { 0.28, 0.08, 0.12 }, { at[1], at[2] + (if i % 3 == 0 then 0.12 else -0.08), at[3] }, "gold", { rot = { 0, -turn, 0 }, d = 3, line = false, shadow = false })
		end
	end
	-- iron ribs, riveted on to hold it together
	for _, turn in { 46, -46, 104, -104, 180 } do
		local points = {}
		for i, up in { 0.3, 1.3, 2.6, 4.2 } do
			points[i] = onBell(LIP + up, turn, 0.05)
		end
		strip(s, points, 0.62, 0.44, "iron", { mat = "metal", d = if turn == 180 then 2 else 1, thick = 0.3 })
		s:ball("Bell", { 0.3, 0.3, 0.3 }, onBell(LIP + 0.75, turn, 0.16), "gold", { mat = "metal", d = 3 })
		s:ball("Bell", { 0.3, 0.3, 0.3 }, onBell(LIP + 3.5, turn, 0.18), "gold", { mat = "metal", d = 3 })
	end
	for i, turn in { 24, 70, -26, -76 } do
		local long = 1.1 + (i % 3) * 0.5
		s:ball("Bell", { 0.5, long, 0.22 }, onBell(LIP + 4.3 - long / 2, turn, -0.03), "patina", { rot = { 6, -turn, 0 }, d = 3, line = false })
	end
	-- the crack: dark edge, light inside
	local line = { { 0.0, 3, 0 }, { 0.8, -9, 0 }, { 1.36, 0, 0.16 }, { 2.1, -4, 0.2 }, { 2.6, -11, 0 }, { 3.3, 6, 0 }, { 4.1, -9, 0 }, { 5.0, 3, 0 }, { 5.9, -4, 0 } }
	local edge, light = {}, {}
	for i, p in line do
		edge[i] = onBell(LIP + p[1], p[2], p[3])
		light[i] = onBell(LIP + p[1], p[2], p[3] + 0.06)
	end
	strip(s, edge, 1.1, 0.36, "ink", { line = false, d = 2 })
	strip(s, light, 0.42, 0.12, "glow", { mat = "neon", line = false })
	for _, twig in { { { 3.3, 6 }, { 2.75, 18 }, { 2.95, 28 } }, { { 3.2, 6 }, { 3.7, 17 }, { 4.3, 22 } }, { { 2.6, -11 }, { 2.35, -23 }, { 2.8, -33 } } } do
		local points = {}
		for i, p in twig do
			points[i] = onBell(LIP + p[1], p[2], 0.05)
		end
		strip(s, points, 0.2, 0.08, "glow", { mat = "neon", line = false, d = 2 })
	end
	-- light kept inside: pushed out through the crack when it opens
	s:ball("Core", { 0.9, 5.4, 1.2 }, { 0, LIP + 3.0, -1.2 }, "glow", { mat = "neon", line = false })

	-- ───── torn robes hanging out of the bell ─────
	for i, p in { { 0, -2.5, 1.5, 0 }, { 0, 2.6, 1.9, 180 }, { 2.35, 0.9, 1.3, 105 }, { -2.35, 0.9, 1.3, -105 }, { 1.9, -1.9, 1.0, 42 }, { -1.9, -1.9, 1.0, -42 } } do
		local strip2 = s:chain("Robe" .. i .. "_", "Hips", 2, { p[1], 1.1, p[2] }, { 0, -1.75, 0 }, { if i == 1 then 3 elseif i == 2 then -3 else 0, -p[4], 0 })
		s:sway(strip2, { stiff = 46, damp = 6, lift = 36, wind = 4 })
		s:soft(strip2[1], { p[3], 1.9, 0.2 }, { 0, -0.85, 0 }, "robe", 0.05)
		s:tri(strip2[2], { -p[3] / 2, 0.1, 0 }, { p[3] / 2, 0.1, 0 }, { if i % 2 == 0 then 0.3 else -0.2, -1.9, 0 }, 0.18, "robe")
		if i <= 2 then
			s:box(strip2[1], { 0.12, 1.9, 0.24 }, { p[3] * 0.4, -0.85, 0 }, "gold", { d = 2 })
			s:box(strip2[1], { 0.12, 1.9, 0.24 }, { p[3] * -0.4, -0.85, 0 }, "gold", { d = 2 })
		end
	end

	-- ───── shoulders: mantle, high collar, the yoke the bell once hung from ─────
	s:ball("Body", { 5.0, 2.0, 4.2 }, { 0, 0.1, 0.1 }, "robe")
	s:mirror(function(side)
		-- a tall collar in two sharp leaves
		s:tri("Body", { side * 0.5, 0.6, 1.5 }, { side * 2.1, 0.8, -0.5 }, { side * 2.0, 3.3, 1.3 }, 0.2, "robe")
		s:tri("Body", { side * 0.62, 0.7, 1.36 }, { side * 2.0, 0.85, -0.42 }, { side * 1.92, 3.05, 1.2 }, 0.16, "patina", { d = 2 })
		s:ball("Body", { 0.8, 0.8, 0.44 }, { side * 1.35, 0.75, -1.72 }, "gold", { mat = "metal", d = 2 })
	end)
	s:mirror(function(side, L)
		local pad = "Pad" .. L
		s:bone(pad, "Body", { side * 3.0, 0.25, 0 }, { 0, 0, side * -28 })
		s:ball(pad, { 2.7, 2.0, 2.9 }, { 0, 0.1, 0 }, "bronze", { mat = "metal" })
		s:cyl(pad, 3.0, 0.24, { 0, -0.2, 0 }, "gold", { mat = "metal" })
		s:cyl(pad, 3.3, 0.36, { 0, -0.5, 0 }, "bronze", { mat = "metal" })
		s:cyl(pad, 3.44, 0.2, { 0, -0.76, 0 }, "iron", { mat = "metal", d = 2 })
		for i = -1, 1 do
			s:cone(pad, 0.24, 1.15 - math.abs(i) * 0.3, { side * 0.5, 0.86 - math.abs(i) * 0.12, i * 0.85 }, "iron", { rot = { i * 24, 0, side * -26 }, mat = "metal", d = if i == 0 then 1 else 2 })
		end
	end)
	s:tube("Body", { { -1.35, 0.7, -1.8 }, { 0, 0.3, -2.0 }, { 1.35, 0.7, -1.8 } }, 0.2, 0.2, "gold", { mat = "metal", d = 2 })
	s:soft("Body", { 11.6, 0.95, 0.95 }, { 0, 0.95, 1.85 }, "deep", 0.16, { mat = "wood" })
	for _, x in { -5.5, -3.4, 3.4, 5.5 } do
		s:box("Body", { 0.42, 1.12, 1.12 }, { x, 0.95, 1.85 }, "iron", { mat = "metal", d = if math.abs(x) > 5 then 1 else 2 })
	end
	-- a bell on one side of the yoke, only a broken chain on the other
	s:mirror(function(side, L)
		local rope = s:chain("Rope" .. L .. "1_", "Body", 3, { side * 5.0, 0.5, 1.85 }, { 0, -0.95, 0 })
		s:sway(rope, { stiff = 60, damp = 3.5, lift = 40, wind = 3 })
		for i = 1, if side > 0 then 2 else 3 do
			s:ball(rope[i], { 0.42, 0.6, 0.2 }, { 0, -0.25, 0 }, "iron", { mat = "metal" })
			s:ball(rope[i], { 0.2, 0.6, 0.42 }, { 0, -0.7, 0 }, "iron", { mat = "metal", d = 2 })
		end
		if side > 0 then
			s:ball(rope[3], { 1.05, 1.15, 1.05 }, { 0, -0.35, 0 }, "bronze", { mat = "metal" })
			s:cyl(rope[3], 1.4, 0.24, { 0, -0.8, 0 }, "bronze", { mat = "metal" })
			s:ball(rope[3], { 0.36, 0.36, 0.36 }, { 0, -1.0, 0 }, "glow", { mat = "neon", d = 3 })
		end
	end)

	-- ───── head ─────
	s:cyl("Head", 0.9, 1.3, { 0, -0.35, 0.25 }, "shade", { d = 2, rot = { -8, 0, 0 } })
	Human.head(s, 2.05, { skin = "flesh", shade = "shade", eye = "glow", brow = "silver", jaw = 0.92, tilt = 11, lit = true })
	-- deep lines of age
	s:mirror(function(side, L)
		s:box("Head", { 0.07, 0.5, 0.06 }, { side * 0.42, 0.62, -0.8 }, "shade", { rot = { 0, side * -24, side * 16 }, d = 3, line = false, shadow = false })
		-- long moustache
		local lip = s:chain("Lip" .. L, "Head", 3, { side * 0.12, 0.62, -0.98 }, { side * 0.42, -0.5, 0.05 })
		s:sway(lip, { stiff = 80, damp = 7, lift = 30, wind = 4 })
		s:tube(lip[1], { { 0, 0, 0 }, { side * 0.42, -0.5, 0.05 } }, 0.3, 0.3, "silver")
		s:tube(lip[2], { { 0, 0, 0 }, { side * 0.22, -1.25, 0 } }, 0.3, 0.1, "silver")
		-- hair: long straight locks swept over the shoulders
		s:tube("Head", { { side * 0.3, 1.95, -0.5 }, { side * 0.86, 1.7, 0.1 }, { side * 1.0, 0.6, 0.5 }, { side * 1.15, -0.8, 0.3 } }, 0.62, 0.3, "silver")
		s:tube("Head", { { side * 0.4, 1.9, 0.3 }, { side * 0.9, 0.9, 0.9 }, { side * 1.0, -0.9, 0.95 } }, 0.85, 0.36, "silver")
		s:cone("Head", 0.2, 1.1, { side * 1.16, -0.75, 0.3 }, "silver", { rot = { 176, 0, side * 6 }, d = 2 })
	end)
	s:ball("Head", { 1.7, 1.2, 1.9 }, { 0, 1.55, 0.3 }, "silver")
	s:ball("Head", { 1.6, 2.6, 0.8 }, { 0, 0.5, 1.0 }, "silver", { rot = { -8, 0, 0 } })
	-- beard, plaited, with a bell on the end
	local beard = s:chain("Beard", "Head", 5, { 0, 0.12, -0.72 }, { 0, -0.86, -0.46 })
	s:sway(beard, { stiff = 70, damp = 6, lift = 30, wind = 3 })
	for i, d in { 1.05, 0.82, 0.58, 0.36 } do
		s:tube(beard[i], { { 0, if i == 1 then 0.35 else 0, 0 }, { 0, -0.86, -0.46 } }, d, d * 0.76, "silver")
	end
	s:mirror(function(side)
		s:tube(beard[1], { { side * 0.42, 0.5, 0.1 }, { side * 0.44, -0.6, -0.2 }, { side * 0.3, -1.5, -0.7 } }, 0.44, 0.12, "silver")
		s:tube(beard[2], { { side * 0.24, 0.2, 0 }, { side * 0.3, -0.9, -0.45 }, { side * 0.14, -1.6, -0.9 } }, 0.36, 0.1, "silver", { d = 2 })
	end)
	s:cyl(beard[3], 0.6, 0.24, { 0, 0.05, -0.2 }, "gold", { d = 2, rot = { 28, 0, 0 }, mat = "metal" })
	s:ball(beard[5], { 0.7, 0.8, 0.7 }, { 0, 0.0, 0.35 }, "bronze", { mat = "metal" })
	s:cyl(beard[5], 0.94, 0.16, { 0, -0.32, 0.35 }, "bronze", { mat = "metal" })
	-- a crown cut from the bell's own rim, two points broken off
	s:cyl("Head", 1.86, 0.3, { 0, 1.72, 0.02 }, "gold", { mat = "metal", rot = { -8, 0, 0 } })
	for i, tall in { 0.7, 0, 1.0, 1.35, 1.0, 0.85, 0 } do
		if tall > 0 then
			local a = math.rad(-90 + (i - 1) * 30)
			s:cone("Head", 0.2, tall, { math.sin(a) * 0.86, 1.8, 0.02 - math.cos(a) * 0.86 }, "gold", { rot = { -10 * math.cos(a), 0, -14 * math.sin(a) }, mat = "metal", d = if i == 4 or i == 3 or i == 5 then 1 else 2 })
		end
	end
	s:ball("Head", { 0.34, 0.46, 0.22 }, { 0, 1.86, -0.92 }, "glow", { mat = "neon", d = 2, line = false })
	-- behind him the iron ring the bell hung from, snapped open
	s:bone("Halo", "Body", { 0, 2.6, 1.55 }, { -6, 0, 0 })
	local ringParts, ringWide = 13, 2.7
	for i = 1, ringParts do
		local turn = (i - 0.5) / ringParts * 360 + 62
		if i > 1 then
			local a = math.rad(turn)
			s:cyl("Halo", 0.4, 2 * ringWide * math.tan(math.pi / ringParts) * 1.06, { math.cos(a) * ringWide, math.sin(a) * ringWide, 0 }, "iron", { rot = { 0, 0, turn }, mat = "metal", d = if turn > 200 and turn < 340 then 2 else 1 })
			if i % 2 == 0 then
				s:cone("Halo", 0.16, 0.8, { math.cos(a) * (ringWide + 0.15), math.sin(a) * (ringWide + 0.15), 0 }, "iron", { rot = { 0, 0, turn - 90 }, mat = "metal", d = 2 })
			end
		end
	end
	for _, turn in { 62, 62 + 360 / ringParts } do
		local a = math.rad(turn)
		s:ball("Halo", { 0.4, 0.4, 0.4 }, { math.cos(a) * ringWide, math.sin(a) * ringWide, 0 }, "glow", { mat = "neon", d = 2, line = false })
	end
	-- the crack goes on across his left eye
	s:tube("Head", { { -0.66, 1.62, -0.72 }, { -0.4, 1.24, -0.98 }, { -0.52, 0.86, -0.9 }, { -0.36, 0.5, -0.8 } }, 0.11, 0.05, "glow", { mat = "neon", line = false, d = 2 })

	-- ───── arms: heavy sleeves, bronze bracers, iron gloves ─────
	s:mirror(function(side, L)
		local a, f, h = "Arm" .. L, "Fore" .. L, "Hand" .. L
		s:ball(a, { 1.9, 1.9, 1.9 }, { 0, -0.1, 0 }, "robe")
		s:tube(a, { { 0, -0.4, 0 }, { 0, -2.7, 0 } }, 1.4, 1.2, "robe")
		s:cyl(a, 1.6, 0.26, { 0, -1.7, 0 }, "gold", { mat = "metal", d = 2 })
		s:tube(f, { { 0, 0, 0 }, { 0, -1.0, 0 } }, 1.25, 1.15, "robe")
		s:stack(f, { { 1.7, 0.7 }, { 1.45, 0.7 } }, { 0, -2.3, 0 }, "bronze", { mat = "metal" })
		s:cyl(f, 1.94, 0.2, { 0, -2.3, 0 }, "gold", { mat = "metal", d = 2 })
		s:wedge(f, { 0.3, 1.1, 0.7 }, { 0, -1.5, 0.95 }, "iron", { rot = { 0, 180, 0 }, mat = "metal", d = 2 })
		s:ball(h, { 1.1, 1.05, 1.1 }, { 0, -0.4, 0 }, "iron", { mat = "metal" })
		s:box(h, { 0.95, 0.5, 0.7 }, { side * -0.1, -0.74, -0.36 }, "iron", { d = 2, rot = { -24, 0, 0 }, mat = "metal" })
		s:ball(h, { 0.36, 0.76, 0.38 }, { side * -0.54, -0.45, -0.2 }, "iron", { d = 2, rot = { -30, 0, side * -20 }, mat = "metal" })
	end)
	-- the clapper of the bell, now a mace
	s:cyl("Club", 0.56, 6.4, { 0, -2.6, 0 }, "iron", { mat = "metal" })
	s:cyl("Club", 0.74, 1.2, { 0, 0, 0 }, "rope", { mat = "cloth", d = 2 })
	s:cone("Club", 0.4, 1.0, { 0, 0.6, 0 }, "gold", { mat = "metal", d = 2 })
	s:ball("Club", { 2.4, 2.6, 2.4 }, { 0, -6.0, 0 }, "iron", { mat = "metal" })
	for i = 1, 6 do
		local a = math.rad(i * 60)
		s:wedge("Club", { 0.32, 1.35, 0.85 }, { math.sin(a) * 1.36, -5.35, -math.cos(a) * 1.36 }, "bronze", { rot = { 0, -i * 60, 0 }, mat = "metal", d = if i % 2 == 0 then 1 else 2 })
		s:wedge("Club", { 0.32, 1.35, 0.85 }, { math.sin(a) * 1.36, -6.65, -math.cos(a) * 1.36 }, "bronze", { rot = { 180, -i * 60 + 180, 0 }, mat = "metal", d = if i % 2 == 0 then 1 else 2 })
	end
	s:cone("Club", 0.42, 1.0, { 0, -7.1, 0 }, "iron", { rot = { 180, 0, 0 }, mat = "metal", d = 2 })
	s:cyl("Club", 1.1, 0.34, { 0, -4.65, 0 }, "gold", { mat = "metal", d = 2 })

	-- ───── legs ─────
	s:mirror(function(side, L)
		local l, f = "Leg" .. L, "Foot" .. L
		s:tube(l, { { 0, 0.6, 0 }, { 0, -1.3, 0 } }, 1.9, 1.5, "robe")
		s:tube(l, { { 0, -1.3, 0 }, { 0, -2.9, 0.08 } }, 1.5, 1.1, "iron", { mat = "metal" })
		s:ball(l, { 1.2, 1.3, 0.8 }, { 0, -1.2, -0.55 }, "bronze", { mat = "metal" })
		s:box(l, { 0.24, 1.3, 0.24 }, { 0, -2.1, -0.68 }, "gold", { mat = "metal", d = 2, rot = { -6, 0, 0 } })
		s:ball(f, { 1.4, 1.1, 1.6 }, { 0, 0.02, 0.05 }, "iron", { mat = "metal" })
		s:wedge(f, { 1.35, 0.86, 1.8 }, { 0, -0.06, -1.2 }, "iron", { mat = "metal" })
		s:box(f, { 1.45, 0.2, 3.0 }, { 0, -0.45, -0.7 }, "ink", { d = 2 })
	end)

	s:trail("Club", { 0, -2.4, 0 }, { 0, -7, 0 }, "E6CB84")
	s:socket("Hand", "Club", { 0, -6.0, 0 })
	s:socket("Grip", "HandR", { 0, -0.4, 0 })
	s:socket("HandL", "HandL", { 0, -0.6, 0 })
	s:socket("Crack", "Bell", { 0, LIP + 2.8, -3.5 })
	s:socket("Mouth", "Head", { 0, 0.4, -1.0 })
	s:socket("Top", "Head", { 0, 3.4, 0 })
	s:socket("Lip", "Bell", { 2.6, LIP + 1.2, -3.6 })
	s:socket("LipL", "Bell", { -2.6, LIP + 1.2, -3.6 })

	-- ───── clips ─────
	-- arms and clapper folded away inside the bell
	local inR = { 0, -40.6, 66.6, 73.8, x = -1.9, y = -0.2, z = 1.8 }
	local inL = { 0, -84.8, 0, 60, x = 0.5, y = -0.3, z = -0.4 }
	local function at(time: number, key: { [any]: any }, ease: string?): { [any]: any }
		local k = table.clone(key)
		k[1] = time
		k.e = ease
		return k
	end
	local none = { 0, 0, 0, 0 }

	-- Idle: leans on the clapper, breathes with his whole coat, then taps the floor and listens.
	s:clip("idle", { length = 4, loop = true, waves = {
		{ "Body", "y", 0.09, 4 }, { "Body", "rx", 1.4, 4, 0.2 }, { "Bell", "rz", 1.5, 4, 0.1 }, { "Bell", "rx", 1.2, 2, 0.3 }, { "Halo", "y", 0.06, 2 }, { "ForeL", "rx", 4, 4, 0.4 }, { "HandL", "rx", 6, 2 },
	}, keys = {
		Head = { { 0, -6, 0, 0 }, { 1.9, -8, 4, 0 }, { 2.35, -2, 4, 0 }, { 2.6, 4, -18, 8 }, { 3.4, 4, -20, 9 }, { 4, -6, 0, 0 } },
		ArmR = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.25, 6, 0, 2, y = 0.12, e = "out" }, { 2.36, 0, 0, 0, e = "in" }, { 4, 0, 0, 0 } },
		Club = { { 0, 0, 0, 0 }, { 2.0, 0, 0, 0 }, { 2.25, -3, 0, 0, y = 0.7, e = "out" }, { 2.36, 0, 0, 0, e = "in" }, { 4, 0, 0, 0 } },
		Core = { { 0, 0, 0, 0 }, { 2.36, 0, 0, 0 }, { 2.5, 0, 0, 0, z = -0.35, e = "out" }, { 3.2, 0, 0, 0 }, { 4, 0, 0, 0 } },
	}, cues = { { 2.36, "tap" } } })

	-- Walk: two slow steps and a thud of the clapper. The bell swings a beat behind his feet.
	s:clip("walk", { length = 1.5, loop = true, waves = {
		{ "LegL", "rx", 26, 1.5, 0 }, { "LegR", "rx", 26, 1.5, 0.5 }, { "LegL", "y", 0.3, 1.5, 0.25 }, { "LegR", "y", 0.3, 1.5, 0.75 }, { "FootL", "rx", 14, 1.5, 0.35 }, { "FootR", "rx", 14, 1.5, 0.85 },
		{ "Hips", "y", 0.16, 0.75, 0.1 }, { "Hips", "rz", 3.5, 1.5, 0.25 }, { "Bell", "rz", 6, 1.5, 0.02 }, { "Bell", "rx", 3, 0.75, 0.2 }, { "Body", "ry", 5, 1.5 },
		{ "Head", "rx", 3, 0.75, 0.3 }, { "Head", "ry", -4, 1.5 }, { "ArmL", "rx", -20, 1.5, 0.5 }, { "ForeL", "rx", 8, 1.5, 0.4 },
	}, keys = {
		Root = { { 0, 0, 0, 0, y = 0.3 }, { 1.5, 0, 0, 0, y = 0.3 } },
		ArmR = { { 0, 0, 0, 0 }, { 0.35, 20, 0, 4, y = 0.1 }, { 0.62, 8, 0, 0, e = "in" }, { 1.5, 0, 0, 0 } },
		Club = { { 0, -12, 0, 0 }, { 0.35, 10, 0, 0, y = 0.9 }, { 0.62, 8, 0, 0, e = "in" }, { 1.5, -12, 0, 0 } },
	}, cues = { { 0.37, "step" }, { 0.62, "tap" }, { 1.12, "step" } } })

	-- Bell Drop: pulls everything inside, leaps, and comes down as nothing but a bell. Hit at 1.6.
	s:clip("attack1", { length = 3.2, hit = 1.6, keys = {
		Hips = { none, { 0.32, 0, 0, 0, y = 0.12 }, { 0.55, 0, 0, 0, y = -3.32, e = "in" }, { 2.3, 0, 0, 0, y = -3.32 }, { 2.62, 0, 0, 0, y = 0.2, e = "out" }, { 2.85, 0, 0, 0 }, { 3.2, 0, 0, 0 } },
		LegL = { none, { 0.35, 0, 0, 0 }, { 0.55, 0, 0, 14, y = 3.3, e = "in" }, { 2.3, 0, 0, 14, y = 3.3 }, { 2.6, 0, 0, 0, y = 0, e = "out" }, { 3.2, 0, 0, 0 } },
		LegR = { none, { 0.35, 0, 0, 0 }, { 0.55, 0, 0, -14, y = 3.3, e = "in" }, { 2.3, 0, 0, -14, y = 3.3 }, { 2.6, 0, 0, 0, y = 0, e = "out" }, { 3.2, 0, 0, 0 } },
		Head = { none, { 0.32, 20, 0, 0, e = "out" }, { 0.52, -14, 0, 0, y = -3.7, z = 0.7, e = "in" }, { 2.0, -14, 0, 0, y = -3.7, z = 0.7 }, { 2.2, 6, 0, 0, y = 0.3, z = 0, e = "back" }, { 2.6, -6, 16, 0 }, { 3.2, 0, 0, 0 } },
		ArmR = { none, { 0.3, 24, -20, 14, e = "out" }, at(0.55, inR, "in"), at(2.25, inR), { 2.6, 20, -10, 10, e = "out" }, { 2.8, 0, 0, 0, e = "in" }, { 3.2, 0, 0, 0 } },
		ForeR = { none, { 0.3, 10, 0, 0 }, { 0.55, 140, 0, 0, e = "in" }, { 2.25, 140, 0, 0 }, { 2.6, 0, 0, 0 }, { 3.2, 0, 0, 0 } },
		Club = { none, { 0.3, 12, 0, 0 }, { 0.55, -40, 0, -20, e = "in" }, { 2.25, -40, 0, -20 }, { 2.6, 20, 0, 0 }, { 2.8, 0, 0, 0, e = "in" }, { 3.2, 0, 0, 0 } },
		ArmL = { none, { 0.3, 24, 20, -20, e = "out" }, at(0.55, inL, "in"), at(2.25, inL), { 2.6, 30, 10, -20, e = "out" }, { 3.2, 0, 0, 0 } },
		ForeL = { none, { 0.55, 7.5, 0, 0 }, { 2.6, 0, 0, 0 }, { 3.2, 0, 0, 0 } },
		Root = { none, { 0.55, 0, 0, 0 }, { 0.62, 0, 0, 3 }, { 0.7, 0, 0, -3 }, { 0.78, 0, 0, 3 }, { 0.86, 0, 0, -4 }, { 0.94, 0, 0, 4 }, { 1.05, 7, 0, 0 }, { 1.38, -8, 0, 0, y = 11, e = "out" }, { 1.6, 0, 0, 0, e = "in" }, { 1.72, 0, 0, 4, y = 0.9, e = "out" }, { 1.84, 0, 0, -3, e = "in" }, { 1.96, 0, 0, 2 }, { 2.08, 0, 0, 0 }, { 3.2, 0, 0, 0 } },
		Bell = { none, { 1.6, 0, 0, 0 }, { 1.7, 0, 0, 5 }, { 1.85, 0, 0, -4 }, { 2.0, 0, 0, 3 }, { 2.2, 0, 0, 0 }, { 2.62, 0, 0, 0 }, { 2.8, 7, 0, 0 }, { 3.0, -4, 0, 0 }, { 3.2, 0, 0, 0 } },
		Core = { none, { 0.9, 0, 0, 0, z = -0.4 }, { 1.6, 0, 0, 0, z = -1.3, e = "in" }, { 2.3, 0, 0, 0 }, { 3.2, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 2.2, "open" } }, cues = { { 0.55, "clank" }, { 1.05, "jump" }, { 1.6, "bigbell" } } })

	-- Long Toll: strikes his own coat, right side, the left on the way back, and the right once more. Hits at 1.3, 2.4 and 3.5.
	s:clip("attack2", { length = 4.4, hit = 1.3, keys = {
		ArmR = { none, { 0.6, 41.7, -29, 20, e = "out" }, { 1.08, 44, -36, 24 }, { 1.3, 49.8, 15.7, 0, e = "in" }, { 1.36, 49.8, 15.7, 0 }, { 1.62, 56, -10, 10, e = "out" }, { 2.0, 98, 40, -30 }, { 2.2, 104, 42, -36 }, { 2.4, 88, 36, -11, e = "in" }, { 2.46, 88, 36, -11 }, { 3.28, 44, -36, 24 }, { 3.5, 49.8, 15.7, 0, e = "in" }, { 3.56, 49.8, 15.7, 0 }, { 3.82, 56, -10, 10, e = "out" }, { 4.4, 0, 0, 0 } },
		ForeR = { none, { 0.6, 7.3, 27.6, 0, e = "out" }, { 1.08, -6, 27.6, 0 }, { 1.3, 8.3, -27, 0, e = "in" }, { 1.36, 8.3, -27, 0 }, { 1.62, 10, 0, 0 }, { 2.0, 20, -40, 0 }, { 2.2, 24, -48, 0 }, { 2.4, -41.3, -6.7, 0, e = "in" }, { 2.46, -41.3, -6.7, 0 }, { 3.28, -6, 27.6, 0 }, { 3.5, 8.3, -27, 0, e = "in" }, { 3.56, 8.3, -27, 0 }, { 3.82, 10, 0, 0 }, { 4.4, 0, 0, 0 } },
		Club = { none, { 0.6, -20, 0, 20, e = "out" }, { 1.08, 6, 0, 20 }, { 1.3, -50.3, 0, 0, e = "in" }, { 1.36, -50.3, 0, 0 }, { 1.62, -20, 0, 0, e = "out" }, { 2.0, 34, 0, 10 }, { 2.2, 44, 0, 14 }, { 2.4, 18.8, 0, -41.5, e = "in" }, { 2.46, 18.8, 0, -41.5 }, { 3.28, 6, 0, 20 }, { 3.5, -50.3, 0, 0, e = "in" }, { 3.56, -50.3, 0, 0 }, { 3.82, -20, 0, 0, e = "out" }, { 4.4, 0, 0, 0 } },
		ArmL = { none, { 0.6, 14, 10, -16 }, { 1.3, -14, -10, -24, e = "in" }, { 2.0, 0, 0, 6 }, { 2.4, 10, 0, -30, e = "in" }, { 3.5, -14, -10, -24, e = "in" }, { 4.4, 0, 0, 0 } },
		Body = { none, { 0.6, 4, -24, 0, e = "out" }, { 1.08, 6, -30, 0 }, { 1.3, -4, 12, -3, e = "in" }, { 1.42, 0, 8, 4, e = "out" }, { 2.0, 4, 26, 0 }, { 2.2, 4, 30, 0 }, { 2.4, -4, 2, 3, e = "in" }, { 2.52, 0, 0, -4, e = "out" }, { 3.28, 6, -30, 0 }, { 3.5, -4, 12, -3, e = "in" }, { 3.62, 0, 8, 4, e = "out" }, { 4.4, 0, 0, 0 } },
		Bell = { none, { 1.08, 0, 0, 3 }, { 1.3, 0, 0, 0 }, { 1.44, 4, 0, -13, e = "out" }, { 1.76, -3, 0, 9 }, { 2.08, 2, 0, -5 }, { 2.4, 0, 0, 0 }, { 2.54, 4, 0, 14, e = "out" }, { 3.28, 0, 0, 3 }, { 3.5, 0, 0, 0 }, { 3.64, 4, 0, -13, e = "out" }, { 3.96, -3, 0, 9 }, { 4.4, 0, 0, 0 } },
		Core = { none, { 1.3, 0, 0, 0 }, { 1.36, 0, 0, 0, z = -1.3, e = "out" }, { 1.8, 0, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.46, 0, 0, 0, z = -1.3, e = "out" }, { 3.5, 0, 0, 0 }, { 3.56, 0, 0, 0, z = -1.3, e = "out" }, { 4.4, 0, 0, 0 } },
		Head = { none, { 0.6, 4, 20, 0 }, { 1.08, 6, 24, 0 }, { 1.3, -14, -8, 0, e = "in" }, { 1.36, -8, -8, 7, e = "lin" }, { 1.44, -8, -8, -7, e = "lin" }, { 1.52, -6, -8, 5, e = "lin" }, { 1.6, -4, -8, -3, e = "lin" }, { 2.2, 4, -22, 0 }, { 2.4, -14, 0, 0, e = "in" }, { 2.46, -8, 0, -7, e = "lin" }, { 2.54, -8, 0, 7, e = "lin" }, { 3.28, 6, 24, 0 }, { 3.5, -14, -8, 0, e = "in" }, { 3.56, -8, -8, 7, e = "lin" }, { 3.64, -8, -8, -7, e = "lin" }, { 3.72, -6, -8, 5, e = "lin" }, { 3.8, -4, -8, -3, e = "lin" }, { 4.4, 0, 0, 0 } },
		Hips = { none, { 1.08, 0, 0, 0, y = 0.1 }, { 1.3, 0, 0, 0, y = -0.3, e = "in" }, { 1.6, 0, 0, 0 }, { 2.2, 0, 0, 0, y = 0.1 }, { 2.4, 0, 0, 0, y = -0.3, e = "in" }, { 3.28, 0, 0, 0, y = 0.1 }, { 3.5, 0, 0, 0, y = -0.3, e = "in" }, { 3.8, 0, 0, 0 }, { 4.4, 0, 0, 0 } },
		Halo = { none, { 1.3, 0, 0, 0 }, { 1.4, 0, 0, 7, e = "out" }, { 1.55, 0, 0, -6 }, { 1.7, 0, 0, 4 }, { 1.9, 0, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.5, 0, 0, -7, e = "out" }, { 3.5, 0, 0, 0 }, { 3.6, 0, 0, 7, e = "out" }, { 3.75, 0, 0, -6 }, { 3.9, 0, 0, 4 }, { 4.4, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 1.32, "hurt" }, { 1.75, "angry" }, { 2.42, "hurt" }, { 2.85, "angry" }, { 3.52, "hurt" }, { 3.95, "open" } }, cues = { { 1.3, "bell" }, { 2.4, "bell" }, { 3.5, "bell" } } })

	-- Broken Note: gets his fingers into the crack, drags it open and lets the note out. Hit at 1.3.
	s:clip("attack3", { length = 2.9, hit = 1.3, keys = {
		ArmL = { none, { 0.4, 69.6, -25.4, 22, e = "out" }, { 0.55, 69.6, -25.4, 22 }, { 0.7, 66, -24, 14 }, { 0.8, 68, -24, 18, e = "lin" }, { 0.95, 62, -21, 6 }, { 1.05, 65, -22, 10, e = "lin" }, { 1.16, 60.8, -19.9, 0 }, { 1.3, 44, 30, -44, e = "in" }, { 1.9, 40, 34, -46 }, { 2.4, 10, 6, -8 }, { 2.9, 0, 0, 0 } },
		ForeL = { none, { 0.4, -32.6, -11.6, 0, e = "out" }, { 1.16, -30.7, -11, 0 }, { 1.3, -26, 20, 0, e = "in" }, { 1.9, -20, 20, 0 }, { 2.9, 0, 0, 0 } },
		HandL = { none, { 0.4, 30, 0, 0 }, { 1.16, 44, 0, 0 }, { 1.3, -30, 0, 0, e = "in" }, { 1.9, -24, 0, 0 }, { 2.9, 0, 0, 0 } },
		Body = { none, { 0.4, -10, 8, 0, e = "out" }, { 1.1, 12, -8, 0 }, { 1.3, -8, 0, 0, z = -0.3, e = "in" }, { 1.9, -6, 0, 0 }, { 2.9, 0, 0, 0 } },
		Bell = { none, { 0.4, -4, 0, 0 }, { 1.1, -10, 0, 2 }, { 1.3, 17, 0, 0, e = "in" }, { 1.42, 13, 0, 1.5, e = "lin" }, { 1.54, 16, 0, -1.5, e = "lin" }, { 1.66, 13, 0, 1.5, e = "lin" }, { 1.78, 16, 0, -1, e = "lin" }, { 1.9, 14, 0, 0, e = "lin" }, { 2.2, -7, 0, 0 }, { 2.5, 4, 0, 0 }, { 2.9, 0, 0, 0 } },
		Core = { none, { 0.4, 0, 0, 0, z = -0.3 }, { 1.1, 0, 0, 0, z = -1.0 }, { 1.3, 0, 0, 0, z = -2.0, e = "in" }, { 1.9, 0, 0, 0, z = -1.8 }, { 2.25, 0, 0, 0, z = 0 }, { 2.9, 0, 0, 0 } },
		Head = { none, { 0.4, -26, -6, 0, e = "out" }, { 1.1, -20, -6, 6 }, { 1.3, 22, 0, 0, e = "in" }, { 1.42, 20, 0, 4, e = "lin" }, { 1.54, 22, 0, -4, e = "lin" }, { 1.66, 20, 0, 3, e = "lin" }, { 1.9, 20, 0, 0, e = "lin" }, { 2.4, -8, 0, 0 }, { 2.9, 0, 0, 0 } },
		Hips = { none, { 1.1, 0, 0, 0, y = -0.35 }, { 1.3, 0, 0, 0, y = 0.12, e = "in" }, { 2.2, 0, 0, 0, y = -0.1 }, { 2.9, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 2.3, "open" } }, cues = { { 0.4, "crack" }, { 1.3, "scream" } } })

	-- Rope Swing: lets the clapper out on its rope, whirls it overhead, then turns with it. Hit at 1.4, 1.1 s long.
	-- The clapper on the rope is drawn by the effect, so the one in his hand waits under the floor.
	s:clip("attack4", { length = 3.5, hit = 1.4, keys = {
		ArmR = { none, { 0.4, 110, -40, 17, e = "out" }, { 0.6, 124, -36, 14 }, { 0.8, 110, -50, 20 }, { 1.0, 124, -30, 12 }, { 1.2, 112, -50, 20 }, { 1.4, 76, -14, -8, e = "in" }, { 2.5, 72, 14, -24, e = "lin" }, { 2.8, 40, 10, 0 }, { 3.1, 10, 0, 6 }, { 3.5, 0, 0, 0 } },
		ForeR = { none, { 0.4, 2, -61, 0, e = "out" }, { 0.6, 22, -40, 0 }, { 0.8, 0, -70, 0 }, { 1.0, 24, -40, 0 }, { 1.2, 0, -70, 0 }, { 1.4, 10, -100, 0, e = "in" }, { 2.5, 24, -130, 0, e = "lin" }, { 3.0, 0, 0, 0 }, { 3.5, 0, 0, 0 } },
		Club = { none, { 0.4, 79, 0, 30, e = "out" }, { 0.5, 79, 0, 30 }, { 0.51, 0, 0, 0, y = -90, e = "hold" }, { 2.85, 0, 0, 0, y = -90 }, { 2.86, 30, 0, 0, y = 1.5, e = "hold" }, { 3.1, 0, 0, 0, e = "in" }, { 3.5, 0, 0, 0 } },
		Root = { none, { 0.5, 0, 0, 0 }, { 1.4, 0, -96, 0, e = "smooth" }, { 2.5, 0, 96, 0, e = "lin" }, { 2.7, 0, 104, 0, e = "out" }, { 3.2, 0, 0, 0 }, { 3.5, 0, 0, 0 } },
		Body = { none, { 0.5, 8, 0, 0 }, { 1.4, 6, 0, 6 }, { 1.6, -6, 0, 8 }, { 2.5, -6, 0, 6 }, { 2.9, 2, 0, 0 }, { 3.5, 0, 0, 0 } },
		Bell = { none, { 1.4, 0, 0, -6 }, { 1.8, 6, 0, -13 }, { 2.5, 5, 0, -12 }, { 2.75, -4, 0, 9 }, { 3.0, 2, 0, -5 }, { 3.5, 0, 0, 0 } },
		ArmL = { none, { 0.5, 20, 20, -30 }, { 1.4, 30, 20, -44 }, { 2.5, 24, 20, -50 }, { 3.5, 0, 0, 0 } },
		Head = { none, { 0.4, 22, 0, 0 }, { 1.2, 20, 0, 0 }, { 1.4, -8, 6, 0, e = "in" }, { 2.5, -8, 10, 0 }, { 3.0, 0, 0, 0 }, { 3.5, 0, 0, 0 } },
		LegL = { none, { 1.3, 0, 0, 0 }, { 1.5, 12, 0, -14 }, { 2.5, 12, 0, -14 }, { 2.9, 0, 0, 0 }, { 3.5, 0, 0, 0 } },
		LegR = { none, { 1.3, 0, 0, 0 }, { 1.5, -12, 0, 14 }, { 2.5, -12, 0, 14 }, { 2.9, 0, 0, 0 }, { 3.5, 0, 0, 0 } },
		Hips = { none, { 1.3, 0, 0, 0, y = -0.25 }, { 2.5, 0, 0, 0, y = -0.3 }, { 2.9, 0, 0, 0 }, { 3.5, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 2.8, "open" } }, cues = { { 0.5, "whirl" }, { 0.95, "whirl" }, { 1.4, "swing" }, { 3.1, "tap" } } })

	-- Little Bells: he shakes his coat like a wet dog, and small bells fly off it into the sky. Hit at 1.1.
	s:clip("attack5", { length = 2, hit = 1.1, keys = {
		Bell = { none, { 0.2, -6, 0, 0, e = "out" }, { 0.34, 4, 0, 14, e = "lin" }, { 0.46, 4, 0, -14, e = "lin" }, { 0.58, 4, 0, 15, e = "lin" }, { 0.7, 4, 0, -15, e = "lin" }, { 0.82, 4, 0, 12, e = "lin" }, { 0.94, 3, 0, -9, e = "lin" }, { 1.1, 0, 0, 5 }, { 1.3, 0, 0, -3 }, { 2, 0, 0, 0 } },
		Body = { none, { 0.2, -8, 0, 0, y = -0.2, e = "out" }, { 0.34, 4, 16, 0, e = "lin" }, { 0.46, 4, -16, 0, e = "lin" }, { 0.58, 4, 18, 0, e = "lin" }, { 0.7, 4, -18, 0, e = "lin" }, { 0.82, 4, 14, 0, e = "lin" }, { 0.94, 4, -8, 0, e = "lin" }, { 1.1, 12, 0, 0, y = 0.2, e = "out" }, { 1.5, 8, 0, 0 }, { 2, 0, 0, 0 } },
		Hips = { none, { 0.2, 0, 0, 0, y = -0.3 }, { 0.94, 0, 0, 0, y = -0.35 }, { 1.1, 0, 0, 0, y = 0.12, e = "out" }, { 2, 0, 0, 0 } },
		Head = { none, { 0.2, -16, 0, 0, e = "out" }, { 0.34, -10, -14, 8, e = "lin" }, { 0.46, -10, 14, -8, e = "lin" }, { 0.58, -10, -16, 9, e = "lin" }, { 0.7, -10, 16, -9, e = "lin" }, { 0.82, -8, -12, 6, e = "lin" }, { 0.94, 0, 8, 0, e = "lin" }, { 1.1, 24, 0, 0, e = "out" }, { 1.5, 20, 0, 0 }, { 2, 0, 0, 0 } },
		ArmL = { none, { 0.2, 20, 0, -10 }, { 0.94, 24, 10, -40 }, { 1.1, 70, 30, -60, e = "back" }, { 1.5, 66, 32, -60 }, { 2, 0, 0, 0 } },
		Core = { none, { 0.5, 0, 0, 0, z = -0.5 }, { 0.9, 0, 0, 0, z = -0.7 }, { 1.1, 0, 0, 0, z = -1.4, e = "out" }, { 1.5, 0, 0, 0, z = -0.6 }, { 2, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 1.5, "open" } }, cues = { { 0.34, "bell" }, { 0.7, "bell" }, { 1.1, "throw" } } })

	-- The Last Toll: lifts the clapper over his head, waits until the great bell hangs over everybody, jumps and strikes. Hit at 2.4.
	s:clip("attack6", { length = 3.6, hit = 2.4, keys = {
		ArmR = { none, { 0.3, -8, 10, 0, e = "out" }, { 0.75, 110, -40, 17, e = "back" }, { 1.3, 114, -44, 20 }, { 1.9, 110, -40, 17 }, { 2.12, 126, -36, 14 }, { 2.4, 2, 0, 0, e = "in" }, { 2.7, 0, 0, 0 }, { 3.6, 0, 0, 0 } },
		ForeR = { none, { 0.75, 2, -61, 0, e = "out" }, { 1.9, 2, -61, 0 }, { 2.12, 24, -40, 0 }, { 2.4, 0, 0, 0, e = "in" }, { 3.6, 0, 0, 0 } },
		Club = { none, { 0.3, -10, 0, 0 }, { 0.75, 79, 0, 30, e = "out" }, { 1.9, 79, 0, 30 }, { 2.12, 92, 0, 26 }, { 2.4, 0, 0, 0, e = "in" }, { 3.6, 0, 0, 0 } },
		ArmL = { none, { 0.75, 60, 40, -56, e = "back" }, { 1.9, 66, 40, -60 }, { 2.12, 90, 20, -40 }, { 2.4, -10, 0, -30, e = "in" }, { 2.9, 0, 0, -10 }, { 3.6, 0, 0, 0 } },
		Root = { none, { 1.92, 0, 0, 0 }, { 2.18, 0, 0, 0, y = 7, e = "out" }, { 2.4, 0, 0, 0, e = "in" }, { 2.52, 0, 0, 3, y = 0.5, e = "out" }, { 2.64, 0, 0, -2, e = "in" }, { 2.78, 0, 0, 0 }, { 3.6, 0, 0, 0 } },
		Hips = { none, { 0.3, 0, 0, 0, y = -0.35 }, { 0.75, 0, 0, 0, y = 0.12 }, { 1.7, 0, 0, 0 }, { 1.92, 0, 0, 0, y = -0.6 }, { 2.1, 0, 0, 0, y = 0.12, e = "out" }, { 2.42, 0, 0, 0, y = -0.8, e = "in" }, { 2.8, 0, 0, 0 }, { 3.6, 0, 0, 0 } },
		LegL = { none, { 1.92, 0, 0, 0, y = 0.4 }, { 2.18, 26, 0, -8 }, { 2.42, 10, 0, -6, y = 0.6, e = "in" }, { 2.8, 0, 0, 0 }, { 3.6, 0, 0, 0 } },
		LegR = { none, { 1.92, 0, 0, 0, y = 0.4 }, { 2.18, -20, 0, 8 }, { 2.42, -10, 0, 6, y = 0.6, e = "in" }, { 2.8, 0, 0, 0 }, { 3.6, 0, 0, 0 } },
		Body = { none, { 0.3, -8, 0, 0 }, { 0.75, 12, 0, 0, y = 0.2, e = "back" }, { 1.9, 14, 0, 0, y = 0.2 }, { 2.12, 20, 0, 0, y = 0.3 }, { 2.4, -24, 0, 0, z = -0.4, e = "in" }, { 2.7, -16, 0, 0, z = -0.3 }, { 3.6, 0, 0, 0 } },
		Bell = { none, { 0.75, 6, 0, 0 }, { 1.05, 4, 0, 5 }, { 1.4, 4, 0, -7 }, { 1.75, 4, 0, 9 }, { 2.05, 4, 0, -4 }, { 2.4, 0, 0, 0 }, { 2.52, 5, 0, 14, e = "out" }, { 2.74, -3, 0, -11 }, { 2.98, 2, 0, 7 }, { 3.24, 0, 0, -3 }, { 3.6, 0, 0, 0 } },
		Core = { none, { 0.75, 0, 0, 0, z = -0.6 }, { 2.1, 0, 0, 0, z = -1.5 }, { 2.4, 0, 0, 0, z = -2, e = "in" }, { 3.0, 0, 0, 0, z = -0.6 }, { 3.6, 0, 0, 0 } },
		Head = { none, { 0.3, -10, 0, 0 }, { 0.75, 30, 0, 0, e = "back" }, { 1.9, 28, 0, 0 }, { 2.4, -20, 0, 0, e = "in" }, { 2.8, -8, 0, 0 }, { 3.6, 0, 0, 0 } },
		Halo = { none, { 0.75, 0, 0, 40, y = 0.6, e = "out" }, { 2.1, 0, 0, 90, y = 0.8 }, { 2.4, 0, 0, 0, e = "in" }, { 3.6, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 2.42, "hurt" }, { 3.0, "open" } }, cues = { { 2.4, "bigbell" } } })

	-- Out of breath: his legs give way, the bell sits on the floor and rocks, his head hangs over the rim. Then he heaves it up.
	s:clip("tired", { length = 2.5, fade = 0.08, keys = {
		Hips = { none, { 0.12, 0, 0, 0, y = 0.1 }, { 0.36, 0, 0, 0, y = -3.32, e = "in" }, { 1.9, 0, 0, 0, y = -3.32 }, { 2.05, 0, 0, 0, y = -2.6 }, { 2.12, 0, 0, 0, y = -2.8 }, { 2.36, 0, 0, 0, y = 0.2, e = "out" }, { 2.5, 0, 0, 0 } },
		LegL = { none, { 0.36, 0, 0, 14, y = 3.3, e = "in" }, { 1.9, 0, 0, 14, y = 3.3 }, { 2.12, 0, 0, 6, y = 2.7 }, { 2.36, 0, 0, 0, e = "out" }, { 2.5, 0, 0, 0 } },
		LegR = { none, { 0.36, 0, 0, -14, y = 3.3, e = "in" }, { 1.9, 0, 0, -14, y = 3.3 }, { 2.12, 0, 0, -6, y = 2.7 }, { 2.36, 0, 0, 0, e = "out" }, { 2.5, 0, 0, 0 } },
		Root = { none, { 0.36, 0, 0, 0 }, { 0.6, 0, 0, 6, y = 0.4, e = "out" }, { 0.95, 0, 0, -5, y = 0.35 }, { 1.3, 0, 0, 4, y = 0.25 }, { 1.62, 0, 0, -3, y = 0.2 }, { 1.9, 0, 0, 0 }, { 2.5, 0, 0, 0 } },
		Head = { none, { 0.36, -30, 0, 0, e = "in" }, { 0.6, -26, 0, 14 }, { 0.95, -30, 0, -12 }, { 1.3, -26, 0, 12 }, { 1.62, -30, 0, -8 }, { 1.9, -24, 0, 0 }, { 2.1, 4, 18, 0, e = "lin" }, { 2.22, 4, -18, 0, e = "lin" }, { 2.36, 0, 0, 0 }, { 2.5, 0, 0, 0 } },
		Body = { none, { 0.36, -20, 0, 0, e = "in" }, { 1.0, -14, 0, 0 }, { 1.5, -20, 0, 0 }, { 1.9, -14, 0, 0 }, { 2.36, 6, 0, 0, e = "out" }, { 2.5, 0, 0, 0 } },
		ArmL = { none, { 0.14, 40, 0, -50, e = "out" }, { 0.4, 6, 0, 30, e = "in" }, { 1.0, 0, 0, 34 }, { 1.6, 8, 0, 28 }, { 1.95, 0, 0, 30 }, { 2.36, 0, 0, -10 }, { 2.5, 0, 0, 0 } },
		ForeL = { none, { 0.4, -24, 0, 0, e = "in" }, { 1.95, -20, 0, 0 }, { 2.5, 0, 0, 0 } },
		Club = { none, { 0.36, 0, 0, 0, y = 3.3, e = "in" }, { 1.9, 0, 0, 0, y = 3.3 }, { 2.36, 0, 0, 0, y = 0.6 }, { 2.5, 0, 0, 0 } },
		Core = { none, { 0.36, 0, 0, 0, z = -1, e = "out" }, { 0.7, 0, 0, 0, z = -0.2 }, { 1.05, 0, 0, 0, z = -0.8 }, { 1.4, 0, 0, 0, z = -0.2 }, { 1.75, 0, 0, 0, z = -0.8 }, { 2.36, 0, 0, 0, z = -1.4 }, { 2.5, 0, 0, 0 } },
		Halo = { none, { 0.4, 0, 0, -14, y = -0.4, e = "in" }, { 1.0, 0, 0, 10, y = -0.3 }, { 1.6, 0, 0, -8, y = -0.4 }, { 2.36, 0, 0, 0 }, { 2.5, 0, 0, 0 } },
	}, faces = { { 0, "hurt" }, { 2.05, "angry" } }, cues = { { 0.36, "bigbell" }, { 0.7, "breath" }, { 1.4, "breath" }, { 2.36, "step" } } })

	-- Intro: a bell falls out of the dusk. Silence. Then the crack lights, legs, arms and at last a face come out.
	s:clip("intro", { length = 4.2, fade = 0, keys = {
		Root = { { 0, 0, 0, 0, y = 60 }, { 0.6, 0, 0, 0, y = 0, e = "in" }, { 0.74, 0, 0, 5, y = 1.0, e = "out" }, { 0.88, 0, 0, -4, e = "in" }, { 1.02, 0, 0, 3 }, { 1.18, 0, 0, 0 }, { 4.2, 0, 0, 0 } },
		Hips = { { 0, 0, 0, 0, y = -3.32 }, { 1.7, 0, 0, 0, y = -3.32 }, { 1.95, 0, 0, 0, y = -1.8, e = "out" }, { 2.1, 0, 0, 0, y = -2.0 }, { 2.45, 0, 0, 0, y = 0.2, e = "out" }, { 2.7, 0, 0, 0 }, { 4.2, 0, 0, 0 } },
		LegL = { { 0, 0, 0, 14, y = 3.3 }, { 1.7, 0, 0, 14, y = 3.3 }, { 1.95, 0, 0, 0, y = 1.8 }, { 2.1, 0, 0, 0, y = 2.0 }, { 2.45, 0, 0, 0, y = 0 }, { 4.2, 0, 0, 0 } },
		LegR = { { 0, 0, 0, -14, y = 3.3 }, { 1.7, 0, 0, -14, y = 3.3 }, { 1.95, 0, 0, 0, y = 1.8 }, { 2.1, 0, 0, 0, y = 2.0 }, { 2.45, 0, 0, 0, y = 0 }, { 4.2, 0, 0, 0 } },
		ArmR = { at(0, inR), at(2.2, inR), { 2.6, 60, -30, 30, e = "out" }, { 2.95, 0, 0, 0, e = "in" }, { 4.2, 0, 0, 0 } },
		ForeR = { { 0, 140, 0, 0 }, { 2.2, 140, 0, 0 }, { 2.6, 0, 0, 0, e = "out" }, { 4.2, 0, 0, 0 } },
		Club = { { 0, -40, 0, -20 }, { 2.2, -40, 0, -20 }, { 2.6, 40, 0, 0, e = "out" }, { 2.95, 0, 0, 0, e = "in" }, { 4.2, 0, 0, 0 } },
		ArmL = { at(0, inL), at(2.1, inL), { 2.4, 40, 20, -30, e = "out" }, { 2.9, 0, 0, 0 }, { 4.2, 0, 0, 0 } },
		ForeL = { { 0, 7.5, 0, 0 }, { 2.4, 0, 0, 0 }, { 4.2, 0, 0, 0 } },
		Head = { { 0, -14, 0, 0, y = -3.7, z = 0.7 }, { 2.7, -14, 0, 0, y = -3.7, z = 0.7 }, { 3.15, -22, 0, 0, y = 0.1, e = "out" }, { 3.4, -20, 0, 0 }, { 3.7, 6, 0, 0, e = "back" }, { 4.2, 0, 0, 0 } },
		Core = { none, { 1.3, 0, 0, 0 }, { 1.45, 0, 0, 0, z = -0.7, e = "out" }, { 1.6, 0, 0, 0, z = -0.2 }, { 1.75, 0, 0, 0, z = -1.0, e = "out" }, { 2.4, 0, 0, 0, z = -0.3 }, { 3.4, 0, 0, 0, z = -0.3 }, { 3.6, 0, 0, 0, z = -1.2, e = "out" }, { 4.2, 0, 0, 0 } },
		Bell = { none, { 2.45, 0, 0, 0 }, { 2.7, 5, 0, 0 }, { 2.95, -3, 0, 0 }, { 3.2, 0, 0, 0 }, { 4.2, 0, 0, 0 } },
	}, faces = { { 0, "blink" }, { 3.45, "angry" } }, cues = { { 0.6, "bigbell" }, { 1.45, "crack" }, { 1.75, "crack" }, { 2.95, "tap" } } })

	-- Roar: one blow on his own chest, head thrown back, light pouring out.
	s:clip("roar", { length = 2.4, keys = {
		ArmR = { none, { 0.35, 41.7, -29, 20, e = "out" }, { 0.6, 49.8, 15.7, 0, e = "in" }, { 0.66, 49.8, 15.7, 0 }, { 1.0, 110, -40, 17, e = "back" }, { 1.8, 112, -42, 18 }, { 2.4, 0, 0, 0 } },
		ForeR = { none, { 0.35, 0, 27.6, 0, e = "out" }, { 0.6, 8.3, -27, 0, e = "in" }, { 0.66, 8.3, -27, 0 }, { 1.0, 2, -61, 0, e = "out" }, { 1.8, 2, -61, 0 }, { 2.4, 0, 0, 0 } },
		Club = { none, { 0.35, -10, 0, 20, e = "out" }, { 0.6, -50.3, 0, 0, e = "in" }, { 0.66, -50.3, 0, 0 }, { 1.0, 79, 0, 30, e = "out" }, { 1.8, 79, 0, 30 }, { 2.4, 0, 0, 0 } },
		ArmL = { none, { 0.6, 20, 0, -10 }, { 1.0, 60, 40, -56, e = "back" }, { 1.8, 58, 42, -58 }, { 2.4, 0, 0, 0 } },
		Body = { none, { 0.35, 0, -20, 0 }, { 0.6, -8, 10, 0, e = "in" }, { 1.0, 12, 0, 0, y = 0.2, e = "back" }, { 1.8, 10, 0, 0, y = 0.2 }, { 2.4, 0, 0, 0 } },
		Bell = { none, { 0.6, 0, 0, 0 }, { 0.72, 0, 0, -10, e = "out" }, { 0.95, 8, 0, 6 }, { 1.05, 6, 0, -3, e = "lin" }, { 1.15, 8, 0, 3, e = "lin" }, { 1.25, 6, 0, -3, e = "lin" }, { 1.35, 8, 0, 3, e = "lin" }, { 1.45, 6, 0, -2, e = "lin" }, { 1.8, 6, 0, 0 }, { 2.4, 0, 0, 0 } },
		Core = { none, { 0.6, 0, 0, 0 }, { 0.75, 0, 0, 0, z = -1.6, e = "out" }, { 1.8, 0, 0, 0, z = -1.6 }, { 2.4, 0, 0, 0 } },
		Head = { none, { 0.6, -16, 0, 0, e = "in" }, { 1.0, 28, 0, 0, e = "back" }, { 1.8, 26, 0, 0 }, { 2.4, 0, 0, 0 } },
		Halo = { none, { 0.6, 0, 0, 0 }, { 1.0, 0, 0, 40, y = 0.6, e = "out" }, { 1.8, 0, 0, 60, y = 0.6 }, { 2.4, 0, 0, 0 } },
	}, faces = { { 0, "angry" } }, cues = { { 0.6, "bell" }, { 1.0, "scream" } } })

	-- Stagger: the blow rings his coat like a bell. He catches himself on the clapper, one knee down.
	s:clip("stagger", { length = 1.2, fade = 0.03, keys = {
		Root = { none, { 0.1, 12, 0, -8, y = 0.4, z = 0.9, e = "out" }, { 0.4, 4, 0, 7, z = 1.4, e = "in" }, { 0.72, -9, 0, 0, y = -0.8, z = 1.2, e = "in" }, { 0.9, -7, 0, 0, y = -0.6, z = 1.0 }, { 1.2, 0, 0, 0 } },
		Bell = { none, { 0.08, -15, 0, 11, e = "out" }, { 0.3, 11, 0, -13 }, { 0.52, -8, 0, 10 }, { 0.74, 5, 0, -7 }, { 0.95, -2, 0, 3 }, { 1.2, 0, 0, 0 } },
		Core = { none, { 0.08, 0, 0, 0, z = -1.4, e = "out" }, { 0.7, 0, 0, 0, z = -0.9 }, { 1.2, 0, 0, 0 } },
		Body = { none, { 0.1, 14, 14, 0, e = "out" }, { 0.4, 6, -10, 0 }, { 0.72, -18, 0, 0, e = "in" }, { 0.92, -14, 0, 0 }, { 1.2, 0, 0, 0 } },
		Head = { none, { 0.1, 28, 0, 0, e = "out" }, { 0.4, 0, 0, -14 }, { 0.72, -22, 0, 0, e = "in" }, { 0.95, -10, 0, 6 }, { 1.2, 0, 0, 0 } },
		ArmL = { none, { 0.12, 44, 0, -60, e = "out" }, { 0.42, 64, -10, -30 }, { 0.74, 30, 0, 10, e = "in" }, { 1.2, 0, 0, 0 } },
		Halo = { none, { 0.12, 0, 0, -34, y = 0.6, e = "out" }, { 0.5, 0, 0, 22, y = 0.25 }, { 0.8, 0, 0, -8 }, { 1.2, 0, 0, 0 } },
		LegL = { none, { 0.1, -20, 0, 0 }, { 0.36, 22, 0, 0 }, { 0.72, 34, 0, -4, y = 0.7, e = "in" }, { 0.92, 30, 0, -4, y = 0.55 }, { 1.2, 0, 0, 0 } },
		LegR = { none, { 0.1, 18, 0, 0 }, { 0.36, -22, 0, 0 }, { 0.72, -30, 0, 4, y = 0.6, e = "in" }, { 0.92, -26, 0, 4, y = 0.5 }, { 1.2, 0, 0, 0 } },
	}, faces = { { 0, "hurt" }, { 1.0, "angry" } }, cues = { { 0.02, "bigbell" }, { 0.72, "land" } } })

	-- Fall: lets go of the clapper, sinks into the bell, and it rocks until there is no sound left.
	s:clip("fall", { length = 3.6, hold = true, keys = {
		Root = { none, { 0.35, 5, 0, 5 }, { 0.7, -4, 0, -6 }, { 1.0, 0, 0, 0 }, { 1.55, 0, 0, 0 }, { 1.8, 0, 0, 13, y = 0.9, e = "out" }, { 2.15, 0, 0, -11, y = 0.8 }, { 2.5, 0, 0, 8, y = 0.55 }, { 2.8, 0, 0, -5, y = 0.35 }, { 3.05, 0, 0, 3, y = 0.2 }, { 3.3, 0, 0, -1 }, { 3.6, 0, 0, 0 } },
		Hips = { none, { 0.7, 0, 0, 0, y = -0.3 }, { 1.05, 0, 0, 0, y = -1.2 }, { 1.2, 0, 0, 0, y = -1.1 }, { 1.55, 0, 0, 0, y = -3.32, e = "in" }, { 3.6, 0, 0, 0, y = -3.32 } },
		LegL = { none, { 0.35, 14, 0, 0 }, { 0.7, -10, 0, 0 }, { 1.05, 0, 0, -10, y = 1.1 }, { 1.55, 0, 0, 14, y = 3.3, e = "in" }, { 3.6, 0, 0, 14, y = 3.3 } },
		LegR = { none, { 0.35, -10, 0, 0 }, { 0.7, 14, 0, 0 }, { 1.05, 0, 0, 10, y = 1.1 }, { 1.55, 0, 0, -14, y = 3.3, e = "in" }, { 3.6, 0, 0, -14, y = 3.3 } },
		ArmR = { none, { 0.4, 30, -20, 30 }, { 1.0, -10, 0, 10 }, at(1.55, inR, "in"), at(3.6, inR) },
		ForeR = { none, { 1.0, -20, 0, 0 }, { 1.55, 140, 0, 0, e = "in" }, { 3.6, 140, 0, 0 } },
		Club = { none, { 0.4, 20, 0, 0 }, { 1.0, 0, 0, 0 }, { 1.55, -40, 0, -20, e = "in" }, { 3.6, -40, 0, -20 } },
		ArmL = { none, { 0.4, 60, -10, 0 }, { 1.0, 66, -20, 20 }, at(1.55, inL, "in"), at(3.6, inL) },
		ForeL = { none, { 0.4, 10, 0, 0 }, { 1.0, -20, 0, 0 }, { 1.55, 7.5, 0, 0 }, { 3.6, 7.5, 0, 0 } },
		Head = { none, { 0.35, 10, 0, 10 }, { 0.7, 0, 0, -10 }, { 1.05, 18, 0, 0 }, { 1.3, 22, 0, 0 }, { 1.62, -10, 0, 0, y = -3.7, z = 0.7, e = "in" }, { 3.6, -10, 0, 0, y = -3.7, z = 0.7 } },
		Core = { none, { 0.3, 0, 0, 0, z = -1.4, e = "out" }, { 1.0, 0, 0, 0, z = -0.6 }, { 1.3, 0, 0, 0, z = -1.3 }, { 2.6, 0, 0, 0, z = 0 }, { 3.6, 0, 0, 0, z = 0.6 } },
		Halo = { none, { 1.55, 0, 0, 0 }, { 1.9, 14, 0, -20, y = -0.6, z = 0.3 }, { 2.4, 34, 0, -40, y = -1.6, z = 0.9, e = "in" }, { 3.6, 34, 0, -40, y = -1.6, z = 0.9 } },
	}, faces = { { 0, "hurt" }, { 1.05, "happy" } }, cues = { { 0.02, "crack" }, { 1.55, "bigbell" }, { 1.98, "bell" }, { 2.33, "bell" } } })

	Moves.settle(s)

	-- ───── aura: broken pieces of the bell drift around him, light leaks from the crack ─────
	local GOLD, PALE, BRONZE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84"), Color3.fromHex("C08434")
	s:aura(function(d: any, t: number, c: any)
		for i = 1, 5 do
			local a = i / 5 * 2 * math.pi + t * 0.35
			local r = 6.6 + 0.5 * math.sin(t * 0.9 + i * 2)
			local place = c.root * CFrame.new(math.cos(a) * r, 5.5 + 2.6 * math.sin(i * 2.3) + 0.4 * math.sin(t * 1.3 + i), math.sin(a) * r) * CFrame.Angles(t * 0.5 + i, -a, i * 1.3)
			local w = 0.75 + 0.35 * (i % 3)
			-- two plates at odd angles make one jagged chip, bright where it broke
			d:box(place, Vector3.new(w, w * 1.3, 0.26), BRONZE, c.power, "metal")
			d:box(place * CFrame.new(0, w * 0.3, 0) * CFrame.Angles(0, 0, 0.8), Vector3.new(w * 0.9, w * 0.9, 0.28), BRONZE, c.power, "metal")
			d:box(place * CFrame.new(w * 0.42, w * 0.62, 0) * CFrame.Angles(0, 0, 0.8), Vector3.new(0.1, w * 0.92, 0.32), GOLD, c.power)
		end
		-- slow rings that hum outward
		for i = 0, 1 do
			local x = (t / 2.6 + i * 0.5) % 1
			d:ring(c.root * CFrame.new(0, 0.1 + i * 0.02, 0), 4.4 + 4.6 * x, 0.3 * (1 - x) + 0.05, GOLD, 0.7 * (1 - x) * c.power)
		end
		-- thin rays from the crack
		local crack = c.socket("Crack")
		for i = 1, if d.low then 2 else 4 do
			local x = 0.5 + 0.5 * math.sin(t * (1.1 + i * 0.37) + i * 2)
			local ray = crack * CFrame.new(0, (i - 2.5) * 1.1, 0.2) * CFrame.Angles(math.rad((i - 2.5) * -12), math.rad(math.sin(t * 0.7 + i) * 24), 0)
			d:beam(ray.Position, (ray * CFrame.new(0, 0, -3.2 - x)).Position, 0.12 + 0.1 * x, PALE, 0.34 * x * c.power)
		end
		d:light((crack * CFrame.new(0, 0, -3)).Position, GOLD, 16, 0.22 * c.power)
	end)
end
