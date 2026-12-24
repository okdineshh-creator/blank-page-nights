--!strict
-- Crackbell: an old bell keeper who wears the bell he broke as a coat and leans on its clapper.
-- He can duck inside. The crack glows, and so does the one across his eye.
local Kit = require(script.Parent.Parent.Parent.Kit)

-- the bell from the lip up: width, height
local SLICES = { { 9.3, 0.42 }, { 8.9, 0.3 }, { 8.5, 0.34 }, { 8.12, 0.4 }, { 7.78, 0.48 }, { 7.48, 0.58 }, { 7.22, 0.72 }, { 7.0, 0.86 }, { 6.84, 0.9 } }
local LIP = -8.2
local function radiusAt(y: number): number
	local at = LIP
	for i, s in SLICES do
		if y < at + s[2] then
			local nextOne = SLICES[math.min(i + 1, #SLICES)]
			return (s[1] + (nextOne[1] - s[1]) * math.clamp((y - at) / s[2], 0, 1)) / 2
		end
		at += s[2]
	end
	local up = (y - at) / 2.9
	return 3.42 * math.sqrt(math.max(0, 1 - up * up))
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
		s:box("Bell", { w, (b - a).Magnitude + w * 0.55, 0.16 }, { mid.X, mid.Y, mid.Z }, color, o)
	end
end

return function(s: Kit.Builder)
	s:palette({
		bronze = "C08434", deep = "7E5220", patina = "3F9087", robe = "31244A", silver = "DAD8E2",
		flesh = "DDBFA3", iron = "3B3747", rope = "CDA66C", glow = "FFD75E", ink = "17131F", shade = "A98A78",
	})
	s.info.height = 15
	s.info.radius = 4.7

	s:bone("Hips", "Root", { 0, 3.3, 0 })
	s:bone("Bell", "Hips", { 0, 8.2, 0 })
	s:bone("Core", "Bell", { 0, 0, 0 })
	s:bone("Body", "Hips", { 0, 8.15, 0 })
	s:bone("Head", "Body", { 0, 0.95, -0.55 })
	s:mirror(function(side, L)
		s:bone("Leg" .. L, "Hips", { side * 1.5, 0.4, 0 }, { 0, -side * 10, 0 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -3.15, 0 })
	end)
	s:bone("ArmR", "Body", { 2.9, -0.25, -0.1 }, { 14.6, -23.7, 24 })
	s:bone("ForeR", "ArmR", { 0, -2.7, 0 }, { 47.9, -4.8, -28 })
	s:bone("HandR", "ForeR", { 0, -2.5, 0 })
	s:bone("Club", "HandR", { 0, -0.35, -0.15 }, { -53.2, 0, -4.4 })
	s:bone("ArmL", "Body", { -2.9, -0.25, -0.1 }, { 4, 0, -46 })
	s:bone("ForeL", "ArmL", { 0, -2.7, 0 }, { 36, -20, 10 })
	s:bone("HandL", "ForeL", { 0, -2.5, 0 })

	-- ───── the bell coat ─────
	local y = LIP
	for i, slice in SLICES do
		s:cyl("Bell", slice[1], slice[2] + 0.02, { 0, y + slice[2] / 2, 0 }, "bronze", { mat = "metal", d = if i == 2 or i == 4 or i == 6 then 2 else 1 })
		y += slice[2]
	end
	s:ball("Bell", { 6.84, 5.8, 6.84 }, { 0, y, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 8.7, 0.12, { 0, LIP + 0.1, 0 }, "ink")
	s:cyl("Bell", 9.42, 0.16, { 0, LIP + 0.3, 0 }, "deep", { mat = "metal", d = 2 })
	s:cyl("Bell", 8.36, 0.2, { 0, LIP + 1.32, 0 }, "deep", { mat = "metal", d = 2 })
	s:cyl("Bell", 7.42, 0.62, { 0, LIP + 3.1, 0 }, "patina")
	s:cyl("Bell", 7.52, 0.14, { 0, LIP + 2.78, 0 }, "deep", { mat = "metal", d = 2 })
	s:cyl("Bell", 7.46, 0.14, { 0, LIP + 3.44, 0 }, "deep", { mat = "metal", d = 2 })
	s:cyl("Bell", 7.02, 0.2, { 0, LIP + 5.1, 0 }, "deep", { mat = "metal", d = 2 })
	s:cyl("Bell", 6.72, 0.34, { 0, LIP + 6.0, 0 }, "patina", { d = 2 })
	-- patina that ran down from the band
	for i, turn in { 44, 66, -40, -72 } do
		local long = 1.1 + (i % 3) * 0.5
		s:ball("Bell", { 0.5, long, 0.22 }, onBell(LIP + 2.75 - long / 2, turn, -0.03), "patina", { rot = { 7, -turn, 0 }, d = 3, line = false })
	end
	-- the crack: dark edge, light inside
	local line = { { 0.1, 3 }, { 1.0, -9 }, { 1.8, 4 }, { 2.7, -11 }, { 3.7, 5 }, { 4.7, -9 }, { 5.6, 3 }, { 6.6, -4 } }
	local edge, light = {}, {}
	for i, p in line do
		edge[i] = onBell(LIP + p[1], p[2], 0.0)
		light[i] = onBell(LIP + p[1], p[2], 0.06)
	end
	strip(s, edge, 1.35, 0.4, "ink", { line = false, d = 2 })
	strip(s, light, 0.52, 0.12, "glow", { mat = "neon", line = false })
	for _, twig in { { { 1.8, 4 }, { 2.35, 16 }, { 2.2, 25 } }, { { 3.7, 5 }, { 4.3, 15 }, { 4.9, 19 } }, { { 2.7, -11 }, { 2.3, -22 }, { 2.7, -31 } } } do
		local points = {}
		for i, p in twig do
			points[i] = onBell(LIP + p[1], p[2], 0.05)
		end
		strip(s, points, 0.2, 0.08, "glow", { mat = "neon", line = false, d = 2 })
	end
	-- light kept inside: pushed out through the crack when it opens
	s:ball("Core", { 1.7, 6.4, 1.4 }, { 0, LIP + 3.3, -1.9 }, "glow", { mat = "neon", line = false })

	-- ───── shoulders: mantle, high collar, the yoke the bell once hung from ─────
	s:ball("Body", { 5.6, 2.2, 4.6 }, { 0, 0.15, 0.1 }, "robe")
	s:ball("Body", { 6.1, 1.0, 5.0 }, { 0, -0.45, 0.1 }, "ink", { d = 2 })
	s:mirror(function(side)
		s:ball("Body", { 0.6, 2.6, 2.3 }, { side * 1.45, 1.75, 0.35 }, "robe", { rot = { -10, side * 22, side * -20 } })
		s:ball("Body", { 0.3, 2.5, 2.2 }, { side * 1.3, 1.75, 0.22 }, "patina", { rot = { -10, side * 22, side * -20 }, d = 2 })
		s:ball("Body", { 0.9, 0.9, 0.5 }, { side * 1.5, 0.75, -1.75 }, "bronze", { mat = "metal", d = 2 })
	end)
	s:mirror(function(side, L)
		s:bone("Pad" .. L, "Body", { side * 3.0, 0.25, 0 }, { 0, 0, side * -28 })
		s:ball("Pad" .. L, { 2.9, 2.5, 2.9 }, { 0, 0.1, 0 }, "bronze", { mat = "metal" })
		s:cyl("Pad" .. L, 3.1, 0.3, { 0, -0.25, 0 }, "bronze", { mat = "metal" })
		s:cyl("Pad" .. L, 3.4, 0.24, { 0, -0.5, 0 }, "patina", { d = 2 })
		s:ball("Pad" .. L, { 0.5, 0.6, 0.5 }, { 0, 1.35, 0 }, "deep", { mat = "metal", d = 2 })
	end)
	s:tube("Body", { { -1.5, 0.7, -1.85 }, { 0, 0.35, -2.1 }, { 1.5, 0.7, -1.85 } }, 0.24, 0.24, "bronze", { mat = "metal", d = 2 })
	s:soft("Body", { 11.6, 0.95, 0.95 }, { 0, 0.95, 1.75 }, "deep", 0.16, { mat = "wood" })
	for _, x in { -5.5, -3.4, 3.4, 5.5 } do
		s:box("Body", { 0.42, 1.12, 1.12 }, { x, 0.95, 1.75 }, "iron", { mat = "metal", d = 2 })
	end
	-- bells on ropes at both ends of the yoke
	s:mirror(function(side, L)
		for n, far in { 5.0 } do
			local drop = if n == 1 then 1.35 else 0.8
			local rope = s:chain("Rope" .. L .. n .. "_", "Body", 2, { side * far, 0.5, 1.75 }, { 0, -drop, 0 })
			s:sway(rope, { stiff = 60, damp = 3.5, lift = 40, wind = 3 })
			s:cyl(rope[1], 0.2, drop, { 0, -drop / 2, 0 }, "rope", { mat = "cloth", d = n })
			local big = if n == 1 then 1 else 0.72
			s:ball(rope[2], { 0.95 * big, 1.05 * big, 0.95 * big }, { 0, -0.35 * big, 0 }, "bronze", { mat = "metal", d = n })
			s:cyl(rope[2], 1.25 * big, 0.22, { 0, -0.75 * big, 0 }, "bronze", { mat = "metal", d = n })
			s:ball(rope[2], { 0.34, 0.34, 0.34 }, { 0, -0.95 * big, 0 }, "glow", { mat = "neon", d = 3 })
		end
	end)

	-- ───── head ─────
	s:cyl("Head", 1.0, 1.0, { 0, -0.1, 0.25 }, "shade", { d = 2 })
	s:ball("Head", { 2.1, 2.45, 2.15 }, { 0, 1.35, 0 }, "flesh")
	s:ball("Head", { 1.42, 1.5, 1.4 }, { 0, 0.55, -0.28 }, "flesh")
	s:wedge("Head", { 0.36, 0.86, 0.42 }, { 0, 1.18, -1.14 }, "flesh", { rot = { 0, 0, 0 } })
	s:mirror(function(side, L)
		-- cheekbones, tired eyes, ears
		s:ball("Head", { 0.62, 0.6, 0.14 }, { side * 0.47, 1.38, -0.98 }, "shade", { rot = { 0, side * -20, 0 }, d = 2, line = false })
		s:ball("Head", { 0.3, 0.8, 0.12 }, { side * 0.8, 0.78, -0.66 }, "shade", { rot = { 0, side * -44, side * 14 }, d = 2, line = false })
		s:ball("Head", { 0.26, 0.66, 0.44 }, { side * 1.06, 1.25, 0.1 }, "flesh", { rot = { 0, 0, side * -10 }, d = 2 })
		-- long moustache
		local lip = s:chain("Lip" .. L, "Head", 3, { side * 0.16, 0.86, -1.12 }, { side * 0.5, -0.62, 0 })
		s:sway(lip, { stiff = 80, damp = 7, lift = 30, wind = 4 })
		s:tube(lip[1], { { 0, 0, 0 }, { side * 0.5, -0.62, 0 } }, 0.42, 0.38, "silver")
		s:tube(lip[2], { { 0, 0, 0 }, { side * 0.36, -0.95, -0.1 } }, 0.34, 0.24, "silver")
		-- brows that nearly reach his ears
		s:tube("Head", { { side * 0.16, 1.62, -1.16 }, { side * 0.62, 1.86, -1.0 }, { side * 1.2, 1.78, -0.62 } }, 0.3, 0.14, "silver")
		-- hair swept back
		s:ball("Head", { 0.9, 2.3, 1.0 }, { side * 0.85, 1.75, 0.62 }, "silver", { rot = { -58, side * 16, 0 } })
		s:ball("Head", { 0.8, 2.9, 0.8 }, { side * 0.95, 0.95, 1.05 }, "silver", { rot = { -28, side * 14, side * 10 } })
		s:ball("Head", { 0.6, 1.9, 0.6 }, { side * 1.12, 0.65, 0.3 }, "silver", { rot = { -10, 0, side * 10 }, d = 2 })
	end)
	s:ball("Head", { 1.5, 2.8, 1.1 }, { 0, 2.0, 0.75 }, "silver", { rot = { -64, 0, 0 } })
	s:ball("Head", { 1.7, 2.6, 0.9 }, { 0, 0.9, 1.15 }, "silver", { rot = { -16, 0, 0 } })
	-- beard, plaited, with a bell on the end
	local beard = s:chain("Beard", "Head", 5, { 0, 0.15, -1.0 }, { 0, -0.86, -0.5 })
	s:sway(beard, { stiff = 70, damp = 6, lift = 30, wind = 3 })
	s:ball(beard[1], { 1.34, 1.9, 0.86 }, { 0, -0.34, -0.12 }, "silver", { rot = { 28, 0, 0 } })
	s:ball(beard[2], { 1.02, 1.9, 0.76 }, { 0, -0.34, -0.16 }, "silver", { rot = { 30, 0, 0 } })
	s:ball(beard[3], { 0.8, 1.8, 0.64 }, { 0, -0.34, -0.16 }, "silver", { rot = { 30, 0, 0 } })
	s:ball(beard[4], { 0.58, 1.5, 0.52 }, { 0, -0.2, -0.05 }, "silver", { rot = { 18, 0, 0 } })
	for _, side in { -1, 1 } do
		s:ball(beard[1], { 0.5, 1.9, 0.5 }, { side * 0.5, -0.35, 0.0 }, "silver", { rot = { 26, 0, side * -10 }, d = 2 })
	end
	s:cyl(beard[3], 0.72, 0.24, { 0, 0.05, 0 }, "patina", { d = 2, rot = { 28, 0, 0 } })
	s:ball(beard[5], { 0.86, 0.96, 0.86 }, { 0, -0.2, 0.25 }, "bronze", { mat = "metal" })
	s:cyl(beard[5], 1.12, 0.2, { 0, -0.58, 0.25 }, "bronze", { mat = "metal" })
	-- a plain circlet, and behind him the iron ring the bell hung from, snapped open
	s:cyl("Head", 2.16, 0.24, { 0, 2.02, -0.02 }, "bronze", { mat = "metal", rot = { -7, 0, 0 } })
	s:ball("Head", { 0.42, 0.5, 0.26 }, { 0, 2.12, -1.08 }, "glow", { mat = "neon", d = 2, line = false })
	s:bone("Halo", "Body", { 0, 2.6, 1.35 }, { -6, 0, 0 })
	local ringParts, ringWide = 13, 2.7
	for i = 1, ringParts do
		local turn = (i - 0.5) / ringParts * 360 + 62
		if i > 1 then
			local a = math.rad(turn)
			s:cyl("Halo", 0.44, 2 * ringWide * math.tan(math.pi / ringParts) * 1.06, { math.cos(a) * ringWide, math.sin(a) * ringWide, 0 }, "bronze", { rot = { 0, 0, turn }, mat = "metal", d = if turn > 200 and turn < 340 then 2 else 1 })
		end
	end
	for _, turn in { 62, 62 + 360 / ringParts } do
		local a = math.rad(turn)
		s:ball("Halo", { 0.46, 0.46, 0.46 }, { math.cos(a) * ringWide, math.sin(a) * ringWide, 0 }, "glow", { mat = "neon", d = 2, line = false })
	end

	-- the crack goes on across his left eye
	s:tube("Head", { { -0.78, 2.2, -0.62 }, { -0.52, 1.78, -1.04 }, { -0.66, 1.3, -1.02 }, { -0.44, 0.78, -1.06 } }, 0.16, 0.08, "glow", { mat = "neon", line = false, d = 2 })
	-- mouth
	s:ball("Head", { 0.5, 0.14, 0.16 }, { 0, 0.42, -0.98 }, "ink", { face = "open", shadow = false, d = 2 })
	s:ball("Head", { 0.74, 0.5, 0.2 }, { 0, 0.36, -0.94 }, "ink", { face = "angry", shadow = false })
	s:box("Head", { 0.54, 0.12, 0.12 }, { 0, 0.52, -1.02 }, "FFFFFF", { face = "angry", shadow = false, d = 2 })
	s:ball("Head", { 0.46, 0.4, 0.2 }, { 0, 0.36, -0.94 }, "ink", { face = "hurt", shadow = false, d = 2 })
	s:eyes("Head", { 0.46, 1.42, -1.02 }, { 0.44, 0.42 }, "E0A020", { tilt = -6, turn = 18 })

	-- ───── arms: sleeves shaped like bells ─────
	s:mirror(function(side, L)
		local a, f, h = "Arm" .. L, "Fore" .. L, "Hand" .. L
		s:ball(a, { 2.3, 2.3, 2.3 }, { 0, -0.1, 0 }, "robe")
		s:tube(a, { { 0, -0.4, 0 }, { 0, -2.7, 0 } }, 1.5, 1.3, "robe")
		s:tube(f, { { 0, 0, 0 }, { 0, -1.3, 0 } }, 1.35, 1.35, "robe")
		s:stack(f, { { 2.7, 0.34 }, { 2.05, 0.5 } }, { 0, -2.3, 0 }, "robe")
		s:cyl(f, 2.86, 0.16, { 0, -2.3, 0 }, "patina", { d = 2 })
		s:cyl(f, 2.4, 0.1, { 0, -2.4, 0 }, "ink", { d = 2 })
		s:cyl(f, 0.86, 0.9, { 0, -2.55, 0 }, "silver", { mat = "cloth", d = 2 })
		s:ball(h, { 1.15, 1.1, 1.15 }, { 0, -0.4, 0 }, "flesh")
		s:ball(h, { 1.0, 0.6, 0.86 }, { side * -0.1, -0.74, -0.38 }, "flesh", { d = 2, rot = { -24, 0, 0 } })
		s:ball(h, { 0.4, 0.8, 0.42 }, { side * -0.58, -0.45, -0.2 }, "flesh", { d = 2, rot = { -30, 0, side * -20 } })
	end)
	-- the clapper he leans on
	s:cyl("Club", 0.62, 6.4, { 0, -2.6, 0 }, "iron", { mat = "metal" })
	s:cyl("Club", 0.8, 0.9, { 0, 0, 0 }, "rope", { mat = "cloth", d = 2 })
	s:ball("Club", { 1.1, 1.1, 0.5 }, { 0, 0.95, 0 }, "iron", { mat = "metal", d = 2 })
	s:ball("Club", { 0.5, 0.5, 0.56 }, { 0, 0.95, 0 }, "ink", { d = 2 })
	s:ball("Club", { 2.7, 2.7, 2.7 }, { 0, -6.0, 0 }, "iron", { mat = "metal" })
	s:cyl("Club", 2.78, 0.5, { 0, -6.0, 0 }, "bronze", { mat = "metal", d = 2 })
	s:ball("Club", { 1.1, 1.0, 1.1 }, { 0, -7.3, 0 }, "iron", { mat = "metal", d = 2 })
	s:cyl("Club", 1.2, 0.3, { 0, -4.65, 0 }, "bronze", { mat = "metal", d = 2 })

	-- ───── legs ─────
	s:mirror(function(side, L)
		s:tube("Leg" .. L, { { 0, 0.2, 0 }, { 0, -2.6, 0 } }, 2.0, 1.5, "robe")
		s:ball("Leg" .. L, { 1.5, 2.2, 1.0 }, { 0, -1.9, -0.45 }, "bronze", { mat = "metal" })
		s:ball("Foot" .. L, { 1.7, 1.2, 3.0 }, { 0, -0.05, -0.6 }, "iron", { mat = "metal" })
		s:ball("Foot" .. L, { 1.2, 0.9, 1.2 }, { 0, -0.1, -1.7 }, "bronze", { mat = "metal", d = 2 })
		s:box("Foot" .. L, { 1.6, 0.3, 2.6 }, { 0, -0.4, -0.55 }, "ink", { d = 2 })
	end)

	s:trail("Club", { 0, -2.4, 0 }, { 0, -7, 0 }, "FFF0B3")
	s:socket("Hand", "Club", { 0, -6.0, 0 })
	s:socket("Grip", "HandR", { 0, -0.4, 0 })
	s:socket("HandL", "HandL", { 0, -0.6, 0 })
	s:socket("Crack", "Bell", { 0, LIP + 3.2, -3.9 })
	s:socket("Mouth", "Head", { 0, 0.4, -1.1 })
	s:socket("Top", "Head", { 0, 3.4, 0 })
	s:socket("Lip", "Bell", { 2.6, LIP + 1.2, -3.9 })
	s:socket("LipL", "Bell", { -2.6, LIP + 1.2, -3.9 })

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

	-- Long Toll: strikes his own coat, right side, then the left on the way back. Hits at 1.3 and 2.4.
	s:clip("attack2", { length = 3.4, hit = 1.3, keys = {
		ArmR = { none, { 0.6, 41.7, -29, 20, e = "out" }, { 1.08, 44, -36, 24 }, { 1.3, 49.8, 15.7, 0, e = "in" }, { 1.36, 49.8, 15.7, 0 }, { 1.62, 56, -10, 10, e = "out" }, { 2.0, 98, 40, -30 }, { 2.2, 104, 42, -36 }, { 2.4, 88, 36, -11, e = "in" }, { 2.46, 88, 36, -11 }, { 2.8, 50, 6, 4, e = "out" }, { 3.4, 0, 0, 0 } },
		ForeR = { none, { 0.6, 7.3, 27.6, 0, e = "out" }, { 1.08, -6, 27.6, 0 }, { 1.3, 8.3, -27, 0, e = "in" }, { 1.36, 8.3, -27, 0 }, { 1.62, 10, 0, 0 }, { 2.0, 20, -40, 0 }, { 2.2, 24, -48, 0 }, { 2.4, -41.3, -6.7, 0, e = "in" }, { 2.46, -41.3, -6.7, 0 }, { 2.8, 0, 0, 0 }, { 3.4, 0, 0, 0 } },
		Club = { none, { 0.6, -20, 0, 20, e = "out" }, { 1.08, 6, 0, 20 }, { 1.3, -50.3, 0, 0, e = "in" }, { 1.36, -50.3, 0, 0 }, { 1.62, -20, 0, 0, e = "out" }, { 2.0, 34, 0, 10 }, { 2.2, 44, 0, 14 }, { 2.4, 18.8, 0, -41.5, e = "in" }, { 2.46, 18.8, 0, -41.5 }, { 2.8, -10, 0, 0 }, { 3.4, 0, 0, 0 } },
		ArmL = { none, { 0.6, 14, 10, -16 }, { 1.3, -14, -10, -24, e = "in" }, { 2.0, 0, 0, 6 }, { 2.4, 10, 0, -30, e = "in" }, { 3.4, 0, 0, 0 } },
		Body = { none, { 0.6, 4, -24, 0, e = "out" }, { 1.08, 6, -30, 0 }, { 1.3, -4, 12, -3, e = "in" }, { 1.42, 0, 8, 4, e = "out" }, { 2.0, 4, 26, 0 }, { 2.2, 4, 30, 0 }, { 2.4, -4, 2, 3, e = "in" }, { 2.52, 0, 0, -4, e = "out" }, { 2.9, 0, 0, 2 }, { 3.4, 0, 0, 0 } },
		Bell = { none, { 1.08, 0, 0, 3 }, { 1.3, 0, 0, 0 }, { 1.44, 4, 0, -13, e = "out" }, { 1.76, -3, 0, 9 }, { 2.08, 2, 0, -5 }, { 2.4, 0, 0, 0 }, { 2.54, 4, 0, 14, e = "out" }, { 2.84, -3, 0, -9 }, { 3.12, 2, 0, 4 }, { 3.4, 0, 0, 0 } },
		Core = { none, { 1.3, 0, 0, 0 }, { 1.36, 0, 0, 0, z = -1.3, e = "out" }, { 1.8, 0, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.46, 0, 0, 0, z = -1.3, e = "out" }, { 2.95, 0, 0, 0 }, { 3.4, 0, 0, 0 } },
		Head = { none, { 0.6, 4, 20, 0 }, { 1.08, 6, 24, 0 }, { 1.3, -14, -8, 0, e = "in" }, { 1.36, -8, -8, 7, e = "lin" }, { 1.44, -8, -8, -7, e = "lin" }, { 1.52, -6, -8, 5, e = "lin" }, { 1.6, -4, -8, -3, e = "lin" }, { 2.2, 4, -22, 0 }, { 2.4, -14, 0, 0, e = "in" }, { 2.46, -8, 0, -7, e = "lin" }, { 2.54, -8, 0, 7, e = "lin" }, { 2.62, -6, 0, -5, e = "lin" }, { 2.7, -4, 0, 3, e = "lin" }, { 3.4, 0, 0, 0 } },
		Hips = { none, { 1.08, 0, 0, 0, y = 0.1 }, { 1.3, 0, 0, 0, y = -0.3, e = "in" }, { 1.6, 0, 0, 0 }, { 2.2, 0, 0, 0, y = 0.1 }, { 2.4, 0, 0, 0, y = -0.3, e = "in" }, { 2.8, 0, 0, 0 }, { 3.4, 0, 0, 0 } },
		Halo = { none, { 1.3, 0, 0, 0 }, { 1.4, 0, 0, 7, e = "out" }, { 1.55, 0, 0, -6 }, { 1.7, 0, 0, 4 }, { 1.9, 0, 0, 0 }, { 2.4, 0, 0, 0 }, { 2.5, 0, 0, -7, e = "out" }, { 2.65, 0, 0, 6 }, { 2.8, 0, 0, -4 }, { 3.0, 0, 0, 0 }, { 3.4, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 1.32, "hurt" }, { 1.75, "angry" }, { 2.42, "hurt" }, { 2.85, "open" } }, cues = { { 1.3, "bell" }, { 2.4, "bell" } } })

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

	-- ───── aura: broken pieces of the bell drift around him, light leaks from the crack ─────
	local GOLD, PALE, BRONZE = Color3.fromHex("F5C542"), Color3.fromHex("FFF0B3"), Color3.fromHex("C08434")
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
