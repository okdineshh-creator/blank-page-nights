--!strict
-- Dob the Drum: a siege drummer. A war drum bound to his chest, bronze cymbals for shoulder plates, a war horn on his back.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Human = require(script.Parent.Parent.Knights.Parts.human)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Ease = Kit.Ease

-- the same move on the other side of the body
local function flip(keys: { any }): { any }
	local out = {}
	for i, k in keys do
		out[i] = { k[1], k[2], -(k[3] or 0), -(k[4] or 0), x = -(k.x or 0), y = k.y, z = k.z, e = k.e }
	end
	return out
end

return function(s: Kit.Builder)
	s:palette({
		iron = "3E3D4B", steel = "77798C", bronze = "9A713B", gold = "C99A4A", hide = "D9C6A0", wine = "6E2230", cloth = "33283A",
		leather = "4B3128", flesh = "C08E6C", shade = "8E5F4C", hair = "221A24", fur = "4A3A3C", wood = "4A2F26", glow = "FFC247",
	})
	s.info.height = 11
	s.info.radius = 3.6

	-- ───── bones ─────
	s:bone("Hips", "Root", { 0, 3.57, 0 })
	s:bone("Body", "Hips", { 0, 2.25, -0.1 })
	s:bone("Skin", "Body", { 0, 0, -1.75 })
	s:bone("Head", "Body", { 0, 3.15, -0.55 })
	s:bone("Hat", "Head", { 0, 0.95, 0.05 })
	s:bone("Horn", "Body", { 1.95, 1.75, 1.9 })
	s:mirror(function(side, L)
		s:bone("Leg" .. L, "Hips", { side * 1.15, -0.2, 0 }, { 0, -side * 12, 0 })
		s:bone("Foot" .. L, "Leg" .. L, { side * 0.12, -2.65, 0 })
		s:bone("Arm" .. L, "Body", { side * 2.75, 1.95, 0 }, { 6, 0, side * 52 })
		s:bone("Fore" .. L, "Arm" .. L, { 0, -1.75, 0 }, { 84, side * -34, 0 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.6, 0 }, { 14, side * -20, 0 })
		s:bone("Stick" .. L, "Hand" .. L, { 0, -0.15, 0 })
		s:bone("Cym" .. L, "Body", { side * 2.75, 2.75, 0.1 }, { 0, 0, side * -24 })
	end)

	-- ───── the war drum ─────
	local face = { 90, 0, 0 } -- turns an upright post so it points to the front
	s:cyl("Body", 5.1, 3.2, nil, "wood", { rot = face, mat = "wood" })
	for i, z in { -1.5, 0, 1.45 } do
		s:cyl("Body", if i == 2 then 5.3 else 5.62, if i == 2 then 0.3 else 0.5, { 0, 0, z }, "iron", { rot = face, mat = "metal", d = if i == 2 then 2 else 1 })
	end
	-- rivets on the front hoop, rope pulled tight from hoop to hoop
	for i = 1, 12 do
		local a = i / 12 * 2 * math.pi
		s:cyl("Body", 0.3, 0.12, { math.cos(a) * 2.62, math.sin(a) * 2.62, -1.78 }, "gold", { rot = face, mat = "metal", d = 2, shadow = false, line = false })
		local b, far = a + 0.26, if i % 2 == 0 then -1.25 else 1.25
		if math.sin(a) > -0.86 then
			s:tube("Body", { { math.cos(a) * 2.62, math.sin(a) * 2.62, far }, { math.cos(b) * 2.62, math.sin(b) * 2.62, -far } }, 0.15, 0.15, "hide", { d = 2, mat = "cloth", line = false })
		end
	end
	-- the skin: a ring that lights up on every beat, and his mark in three brush strokes
	s:ball("Skin", { 5.0, 5.0, 1.2 }, nil, "hide")
	s:cyl("Skin", 3.7, 0.1, { 0, 0, -0.53 }, "glow", { rot = face, mat = "neon", line = false })
	s:cyl("Skin", 3.36, 0.12, { 0, 0, -0.55 }, "hide", { rot = face, line = false })
	for i, bar in { { -0.62, 1.5, 16 }, { 0.05, 2.35, 4 }, { 0.72, 1.7, -14 } } do
		s:ball("Skin", { 0.42, bar[2], 0.12 }, { bar[1], (i - 2) * 0.12, -0.62 }, "wine", { rot = { 0, 0, bar[3] }, d = if i == 2 then 1 else 2, line = false, shadow = false })
	end

	-- ───── back, collar and cloak ─────
	s:ball("Body", { 5.2, 5.0, 2.0 }, { 0, 0, 1.55 }, "cloth")
	s:ball("Body", { 5.0, 2.3, 2.9 }, { 0, 2.3, 0.2 }, "cloth")
	s:cyl("Body", 1.7, 0.9, { 0, 3.15, -0.3 }, "leather", { d = 2, rot = { -8, 0, 0 } })
	-- a collar of black fur, longest at the back
	for i = 0, 10 do
		local a = math.rad(-150 + i * 30)
		local back = 0.5 - 0.5 * math.cos(a)
		s:cone("Body", 0.52, 1.25 + 0.75 * back, { math.sin(a) * 1.35, 2.95 + 0.15 * back, -0.15 - math.cos(a) * 1.05 }, "fur", { rot = { -112 + 24 * back, -math.deg(a), 0 }, d = if i % 2 == 0 then 1 else 2, line = false })
	end
	for _, turn in { 38, -38 } do
		s:soft("Body", { 0.6, 5.0, 0.3 }, { 0, 0.1, 2.5 }, "leather", 0.08, { rot = { 0, 0, turn }, d = 2 })
	end
	s:cyl("Body", 1.3, 0.3, { 0, 0.1, 2.62 }, "gold", { rot = face, mat = "metal", d = 2 })
	-- a torn cloak in two long tails
	s:mirror(function(side, L)
		local tail = s:chain("Tail" .. L, "Body", 3, { side * 1.0, -1.5, 2.15 }, { side * 0.06, -1.6, 0 }, { -10, side * 6, side * 4 })
		s:sway(tail, { stiff = 40, damp = 6, lift = 46, wind = 5, hang = -4 })
		s:soft(tail[1], { 1.9, 1.7, 0.2 }, { 0, -0.7, 0 }, "wine", 0.05)
		s:soft(tail[2], { 1.8, 1.7, 0.18 }, { side * 0.03, -0.7, 0 }, "wine", 0.05)
		s:tri(tail[3], { -0.86, 0.12, 0 }, { 0.86, 0.12, 0 }, { side * 0.55, -1.9, 0 }, 0.16, "wine")
		s:tri(tail[3], { side * -0.9, 0.12, 0.02 }, { side * -0.1, 0.12, 0.02 }, { side * -0.6, -1.2, 0 }, 0.16, "wine", { d = 2 })
		s:box(tail[2], { 0.12, 1.7, 0.22 }, { side * 0.88, -0.7, 0 }, "gold", { d = 2 })
	end)

	-- ───── cymbals beaten into shoulder plates ─────
	s:mirror(function(side, L)
		local b = "Cym" .. L
		s:cyl(b, 3.3, 0.14, { side * 0.2, 0.26, 0 }, "iron", { mat = "metal" })
		s:cyl(b, 3.0, 0.14, { side * 0.2, 0.36, 0 }, "bronze", { mat = "metal" })
		s:cyl(b, 2.1, 0.16, { side * 0.2, 0.44, 0 }, "iron", { mat = "metal", d = 2 })
		s:cyl(b, 1.86, 0.18, { side * 0.2, 0.48, 0 }, "bronze", { mat = "metal", d = 2 })
		s:ball(b, { 1.1, 0.8, 1.1 }, { side * 0.2, 0.5, 0 }, "iron", { mat = "metal" })
		s:cone(b, 0.26, 1.15, { side * 0.2, 0.8, 0 }, "steel", { mat = "metal" })
		-- lames under the plate
		s:ball(b, { 2.3, 1.5, 2.3 }, { side * 0.32, -0.32, 0 }, "iron", { mat = "metal", rot = { 0, 0, side * -14 } })
		s:ball(b, { 2.0, 1.3, 2.05 }, { side * 0.62, -0.9, 0 }, "iron", { mat = "metal", rot = { 0, 0, side * -26 }, d = 2 })
	end)

	-- ───── the war horn ─────
	s:tube("Horn", { { -1.2, -3.1, 0.1 }, { 0.0, -3.5, 0.6 }, { 0.95, -2.9, 0.8 }, { 1.4, -1.5, 0.72 }, { 1.5, 0.3, 0.5 }, { 1.42, 1.9, 0.15 } }, 0.36, 0.95, "hair")
	for i, y in { -1.4, 0.2, 1.7 } do
		s:cyl("Horn", 0.92 + i * 0.08, 0.34, { 1.42, y, 0.8 - i * 0.18 }, "gold", { d = 2, mat = "metal" })
	end
	s:bone("Bell", "Horn", { 1.42, 2.2, 0 }, { -58, -14, 0 })
	s:stack("Bell", { { 1.0, 0.5 }, { 1.24, 0.4 }, { 1.56, 0.34 }, { 1.98, 0.28 }, { 2.5, 0.22 } }, { 0, 0, 0 }, "bronze", { mat = "metal" })
	s:cyl("Bell", 2.72, 0.2, { 0, 1.78, 0 }, "gold", { mat = "metal", d = 2 })
	s:cyl("Bell", 2.2, 0.1, { 0, 1.86, 0 }, "hair")
	s:cyl("Bell", 1.0, 0.12, { 0, 1.88, 0 }, "glow", { mat = "neon", d = 2 })

	-- ───── legs in iron ─────
	s:ball("Hips", { 3.6, 1.9, 2.6 }, { 0, 0.1, 0.05 }, "cloth")
	s:box("Hips", { 1.3, 2.5, 0.16 }, { 0, -1.0, -1.35 }, "wine", { rot = { 5, 0, 0 } })
	s:tri("Hips", { -0.65, -2.2, -1.24 }, { 0.65, -2.2, -1.24 }, { 0, -3.0, -1.16 }, 0.16, "wine", { d = 2 })
	s:mirror(function(side, L)
		-- hip plates, one over the other
		s:soft("Hips", { 1.5, 1.0, 0.24 }, { side * 1.5, -0.35, -1.1 }, "iron", 0.08, { rot = { 12, side * -34, side * 6 }, mat = "smooth" })
		s:soft("Hips", { 1.35, 0.9, 0.22 }, { side * 1.62, -1.1, -1.24 }, "iron", 0.08, { rot = { 14, side * -34, side * 6 }, mat = "smooth", d = 2 })
		local l, f = "Leg" .. L, "Foot" .. L
		s:tube(l, { { 0, 0.1, 0 }, { side * 0.06, -1.3, 0 } }, 1.7, 1.35, "cloth")
		s:tube(l, { { side * 0.06, -1.3, 0 }, { side * 0.12, -2.6, 0.06 } }, 1.35, 1.0, "iron", { mat = "metal" })
		s:ball(l, { 1.15, 1.1, 0.8 }, { side * 0.06, -1.25, -0.5 }, "steel", { mat = "metal", d = 2 })
		s:cone(l, 0.2, 0.7, { side * 0.06, -1.25, -0.78 }, "steel", { rot = { -70, 0, 0 }, mat = "metal", d = 2 })
		s:box(l, { 0.2, 1.2, 0.2 }, { side * 0.1, -2.0, -0.6 }, "gold", { rot = { -5, 0, 0 }, mat = "metal", d = 2 })
		s:cyl(f, 1.3, 0.3, { 0, 0.2, 0.05 }, "gold", { d = 2, mat = "metal" })
		s:ball(f, { 1.35, 1.1, 1.5 }, { 0, -0.15, 0.05 }, "iron", { mat = "metal" })
		s:wedge(f, { 1.3, 0.86, 1.5 }, { 0, -0.24, -0.98 }, "iron", { mat = "metal" })
		s:box(f, { 1.4, 0.2, 2.6 }, { 0, -0.62, -0.5 }, "hair", { d = 2 })
	end)

	-- ───── arms and siege mallets ─────
	s:mirror(function(side, L)
		local a, f, h, k = "Arm" .. L, "Fore" .. L, "Hand" .. L, "Stick" .. L
		s:tube(a, { { 0, 0, 0 }, { 0, -1.7, 0 } }, 1.6, 1.25, "flesh")
		s:cyl(a, 1.42, 0.3, { 0, -1.1, 0 }, "leather", { d = 2 })
		s:tube(f, { { 0, 0, 0 }, { 0, -0.7, 0 } }, 1.2, 1.2, "flesh")
		s:cyl(f, 1.36, 0.95, { 0, -0.85, 0 }, "iron", { mat = "metal" })
		s:cyl(f, 1.5, 0.18, { 0, -0.42, 0 }, "gold", { mat = "metal", d = 2 })
		s:cyl(f, 1.5, 0.18, { 0, -1.3, 0 }, "gold", { mat = "metal", d = 2 })
		s:ball(h, { 1.05, 1.05, 1.15 }, { 0, -0.1, 0 }, "leather")
		for i = 1, 3 do
			s:box(h, { 0.5, 0.36, 0.32 }, { side * -0.34, -0.42, 0.34 - i * 0.32 }, "leather", { d = 3 })
		end
		s:ball(h, { 0.38, 0.66, 0.38 }, { side * -0.46, 0.02, -0.42 }, "leather", { d = 2, rot = { -50, 0, 0 } })
		s:tube(k, { { 0, -0.12, 1.3 }, { 0, -0.12, -2.7 } }, 0.3, 0.34, "wood", { mat = "wood" })
		s:cyl(k, 0.46, 0.7, { 0, -0.12, 0 }, "leather", { rot = face, d = 2 })
		s:cyl(k, 1.75, 1.5, { 0, -0.12, -3.3 }, "hide", { rot = face, mat = "cloth" })
		s:cyl(k, 1.95, 0.34, { 0, -0.12, -2.6 }, "iron", { rot = face, mat = "metal" })
		s:cyl(k, 1.95, 0.34, { 0, -0.12, -4.0 }, "iron", { rot = face, mat = "metal" })
		s:cone(k, 0.34, 0.75, { 0, -0.12, -4.1 }, "steel", { rot = { -90, 0, 0 }, mat = "metal" })
		s:cone(k, 0.3, 0.8, { 0, -0.12, 1.2 }, "steel", { rot = { 90, 0, 0 }, mat = "metal", d = 2 })
	end)
	s:trail("StickL", { 0, -0.12, -1.4 }, { 0, -0.12, -4 }, "E6CB84")
	s:trail("StickR", { 0, -0.12, -1.4 }, { 0, -0.12, -4 }, "E6CB84")
	s:socket("Hand", "StickR", { 0, -0.12, -3.3 })
	s:socket("HandL", "StickL", { 0, -0.12, -3.3 })
	s:socket("Belly", "Skin", { 0, 0, -0.8 })
	s:socket("Mouth", "Head", { 0, 0.4, -1.0 })
	s:socket("Top", "Hat", { 0, 1.2, 0 })
	s:socket("Horn", "Bell", { 0, 1.9, 0 })

	-- ───── head ─────
	Human.head(s, 1.7, { skin = "flesh", shade = "shade", eye = "glow", brow = "hair", jaw = 1.2, tilt = 14, lit = true })
	s:cyl("Head", 1.05, 0.9, { 0, -0.1, 0.1 }, "flesh", { d = 2 })
	s:ball("Head", { 1.42, 1.0, 1.4 }, { 0, 1.18, 0.22 }, "hair")
	-- black beard in three heavy plaits bound with gold
	s:ball("Head", { 1.02, 0.72, 0.62 }, { 0, 0.14, -0.42 }, "hair")
	s:mirror(function(side)
		s:ball("Head", { 0.3, 0.95, 0.5 }, { side * 0.56, 0.45, -0.2 }, "hair", { rot = { 12, 0, side * -8 } })
		s:tube("Head", { { side * 0.08, 0.36, -0.78 }, { side * 0.42, 0.2, -0.72 }, { side * 0.62, -0.42, -0.72 } }, 0.3, 0.16, "hair")
		s:cyl("Head", 0.3, 0.16, { side * 0.6, -0.34, -0.72 }, "gold", { rot = { 0, 0, side * 16 }, mat = "metal", d = 2 })
	end)
	s:cone("Head", 0.44, 1.35, { 0, 0.05, -0.55 }, "hair", { rot = { -166, 0, 0 } })
	s:cyl("Head", 0.52, 0.2, { 0, -0.5, -0.68 }, "gold", { rot = { 14, 0, 0 }, mat = "metal", d = 2 })
	-- an open war helm: brow plate, cheek plates, a tall comb and two short horns
	s:ball("Hat", { 1.72, 1.5, 1.86 }, { 0, 0.36, 0.1 }, "iron", { mat = "metal" })
	s:box("Hat", { 1.5, 0.26, 0.3 }, { 0, 0.26, -0.82 }, "gold", { rot = { -10, 0, 0 }, mat = "metal" })
	s:wedge("Hat", { 0.24, 0.62, 0.24 }, { 0, 0.02, -0.9 }, "gold", { rot = { 0, 0, 180 }, mat = "metal", d = 2 })
	s:mirror(function(side)
		s:box("Hat", { 0.16, 1.05, 0.72 }, { side * 0.78, -0.18, -0.2 }, "iron", { rot = { -8, side * 8, side * 4 }, mat = "metal" })
		s:box("Hat", { 0.2, 0.2, 0.8 }, { side * 0.8, 0.24, -0.2 }, "gold", { rot = { 0, side * 8, 0 }, mat = "metal", d = 2 })
		s:tube("Hat", { { side * 0.72, 0.6, -0.15 }, { side * 1.3, 0.85, -0.35 }, { side * 1.55, 1.45, -0.5 } }, 0.4, 0.08, "hide")
	end)
	s:ball("Hat", { 0.34, 0.34, 0.2 }, { 0, 0.5, -0.84 }, "glow", { mat = "neon", d = 2 })
	local plume = s:chain("Plume", "Hat", 3, { 0, 1.0, 0.2 }, { 0, 0.42, 0.34 }, { 10, 0, 0 })
	s:sway(plume, { stiff = 90, damp = 6, lift = 30, wind = 5, hang = -6 })
	s:ball(plume[1], { 0.34, 0.95, 1.0 }, { 0, 0.15, 0.1 }, "wine")
	s:ball(plume[2], { 0.32, 0.9, 1.05 }, { 0, 0.12, 0.24 }, "wine")
	s:cone(plume[3], 0.34, 1.7, { 0, 0.15, 0.1 }, "wine", { rot = { 118, 0, 0 } })

	-- ───── clips ─────
	-- Idle: he cannot keep still. Two light taps on the rim, a nod, a foot that keeps time.
	s:clip("idle", { length = 2.4, loop = true, waves = {
		{ "Body", "y", 0.07, 1.2 }, { "Body", "rx", 1.4, 1.2, 0.2 }, { "Skin", "z", -0.05, 1.2 }, { "Hips", "rz", 1.6, 2.4 },
		{ "Head", "rz", 5, 2.4, 0.1 }, { "CymL", "rz", 1.5, 1.2 }, { "CymR", "rz", 1.5, 1.2, 0.5 }, { "Bell", "rx", 2, 1.2 },
	}, keys = {
		ArmR = { { 0, 0, 0, 0 }, { 0.72, 0, 0, 0 }, { 1.0, -8, 6, 4 }, { 1.1, -17, 27, 7, e = "in" }, { 1.22, -9, 15, 5, e = "out" }, { 1.35, -17, 27, 7, e = "in" }, { 1.6, -4, 4, 0 }, { 2.4, 0, 0, 0 } },
		ForeR = { { 0, 0, 0, 0 }, { 0.72, 0, 0, 0 }, { 1.0, 6, 0, 0 }, { 1.1, -17, 0, 0, e = "in" }, { 1.22, 2, 0, 0, e = "out" }, { 1.35, -17, 0, 0, e = "in" }, { 1.6, 4, 0, 0 }, { 2.4, 0, 0, 0 } },
		HandR = { { 0, 0, 0, 0 }, { 0.72, 0, 0, 0 }, { 1.0, 10, 0, 0 }, { 1.1, -3, 24, 0, e = "in" }, { 1.22, 8, 14, 0, e = "out" }, { 1.35, -3, 24, 0, e = "in" }, { 1.6, 6, 0, 0 }, { 2.4, 0, 0, 0 } },
		HandL = { { 0, 0, 0, 0 }, { 0.3, 9, 0, 0 }, { 0.6, 0, 0, 0 }, { 1.8, 0, 0, 0 }, { 2.05, 12, 0, 10 }, { 2.4, 0, 0, 0 } },
		Head = { { 0, 2, 0, 0 }, { 0.6, 6, 0, 0 }, { 1.1, -5, -8, 0 }, { 1.35, -7, -8, 0 }, { 1.8, 5, 6, 0 }, { 2.4, 2, 0, 0 } },
		FootL = { { 0, 0, 0, 0 }, { 0.3, 16, 0, 0 }, { 0.6, 0, 0, 0, e = "in" }, { 0.9, 16, 0, 0 }, { 1.2, 0, 0, 0, e = "in" }, { 1.5, 16, 0, 0 }, { 1.8, 0, 0, 0, e = "in" }, { 2.1, 16, 0, 0 }, { 2.4, 0, 0, 0, e = "in" } },
	}, cues = { { 1.1, "tap" }, { 1.35, "tap" } } })

	-- Walk: a parade march. Knees high, belly swinging, mallets pumping.
	s:clip("walk", { length = 0.96, loop = true, waves = {
		{ "LegL", "rx", 34, 0.96, 0 }, { "LegR", "rx", 34, 0.96, 0.5 }, { "LegL", "y", 0.5, 0.96, 0.25 }, { "LegR", "y", 0.5, 0.96, 0.75 },
		{ "FootL", "rx", 20, 0.96, 0.3 }, { "FootR", "rx", 20, 0.96, 0.8 },
		{ "Hips", "y", 0.28, 0.48, 0.1 }, { "Hips", "rz", 8, 0.96, 0.25 }, { "Hips", "ry", 7, 0.96, 0 }, { "Body", "rx", 3, 0.48 }, { "Skin", "z", -0.1, 0.48 },
		{ "Head", "rz", -6, 0.96, 0.25 }, { "Head", "rx", 4, 0.48, 0.2 }, { "Hat", "y", 0.1, 0.48, 0.35 },
		{ "ArmL", "rx", -16, 0.96, 0 }, { "ArmR", "rx", -16, 0.96, 0.5 }, { "HandL", "rx", 14, 0.96, 0.1 }, { "HandR", "rx", 14, 0.96, 0.6 },
		{ "CymL", "rz", 4, 0.48 }, { "CymR", "rz", 4, 0.48, 0.5 },
	}, keys = { Hips = { { 0, 0, 0, 0, y = 0.44 }, { 0.96, 0, 0, 0, y = 0.44 } } }, cues = { { 0.24, "step" }, { 0.72, "step" } } })

	-- Boom Boom Boom: right, left, then he jumps and lands both. Hits at 1.2, 2.05, 2.9.
	local upR = { 21.8, -51, 0.5 }
	local function rattle(t0: number, t1: number, t2: number): { any }
		local out = { { 0, 0, 0, 0 } }
		for i, at in { t0, t1, t2 } do
			local k = 6 + i * 4
			table.insert(out, { at, 0, 0, 0, e = "lin" })
			table.insert(out, { at + 0.06, 0, 0, k, y = 0.22, e = "out" })
			table.insert(out, { at + 0.14, 0, 0, -k * 0.8, y = 0.06 })
			table.insert(out, { at + 0.22, 0, 0, k * 0.5, y = 0.1 })
			table.insert(out, { at + 0.32, 0, 0, 0 })
		end
		return out
	end
	s:clip("attack1", { length = 3.7, hit = 1.2, keys = {
		ArmR = { { 0, 0, 0, 0 }, { 0.5, upR[1], upR[2], upR[3], e = "out" }, { 1.02, upR[1] + 6, upR[2] - 10, upR[3] }, { 1.2, -20, 71, 43.8, e = "in" }, { 1.25, -20, 71, 43.8 }, { 1.44, -8, 30, 24, e = "out" }, { 1.9, 4, -20, 4 }, { 2.45, 30, -46, 10, e = "out" }, { 2.72, 34, -56, 12 }, { 2.9, 3.9, 63.6, 12.6, e = "in" }, { 2.96, 3.9, 63.6, 12.6 }, { 3.14, 6, 14, 20, e = "back" }, { 3.7, 0, 0, 0 } },
		ForeR = { { 0, 0, 0, 0 }, { 0.5, -31.8, 0, 0, e = "out" }, { 1.02, -26, 0, 0 }, { 1.2, -1.2, 0, 0, e = "in" }, { 1.42, 14, 0, 0, e = "out" }, { 1.9, -6, 0, 0 }, { 2.45, -20, 0, 0 }, { 2.72, -14, 0, 0 }, { 2.9, -19.3, 0, 0, e = "in" }, { 3.12, 10, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
		HandR = { { 0, 0, 0, 0 }, { 0.5, -44, -38, 0, e = "out" }, { 1.02, -28, -38, 0 }, { 1.2, -59.7, 15, 0, e = "in" }, { 1.25, -59.7, 15, 0 }, { 1.44, 4, 0, 0, e = "out" }, { 1.9, 0, -10, 0 }, { 2.45, -30, -30, 0 }, { 2.72, -16, -30, 0 }, { 2.9, -35.4, 44, 0, e = "in" }, { 2.96, -35.4, 44, 0 }, { 3.14, 24, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
		ArmL = flip({ { 0, 0, 0, 0 }, { 0.6, 8, -14, 2 }, { 1.2, 2, -20, 6 }, { 1.62, upR[1], upR[2], upR[3], e = "out" }, { 1.87, upR[1] + 6, upR[2] - 10, upR[3] }, { 2.05, -20, 71, 43.8, e = "in" }, { 2.1, -20, 71, 43.8 }, { 2.26, -8, 30, 24, e = "out" }, { 2.55, 30, -46, 10, e = "out" }, { 2.72, 34, -56, 12 }, { 2.9, 3.9, 63.6, 12.6, e = "in" }, { 2.96, 3.9, 63.6, 12.6 }, { 3.14, 6, 14, 20, e = "back" }, { 3.7, 0, 0, 0 } }),
		ForeL = { { 0, 0, 0, 0 }, { 1.2, 4, 0, 0 }, { 1.62, -31.8, 0, 0, e = "out" }, { 1.87, -26, 0, 0 }, { 2.05, -1.2, 0, 0, e = "in" }, { 2.24, 14, 0, 0, e = "out" }, { 2.55, -20, 0, 0 }, { 2.72, -14, 0, 0 }, { 2.9, -19.3, 0, 0, e = "in" }, { 3.12, 10, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } },
		HandL = flip({ { 0, 0, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.62, -44, -38, 0, e = "out" }, { 1.87, -28, -38, 0 }, { 2.05, -59.7, 15, 0, e = "in" }, { 2.1, -59.7, 15, 0 }, { 2.26, 4, 0, 0, e = "out" }, { 2.55, -30, -30, 0 }, { 2.72, -16, -30, 0 }, { 2.9, -35.4, 44, 0, e = "in" }, { 2.96, -35.4, 44, 0 }, { 3.14, 24, 0, 0, e = "out" }, { 3.7, 0, 0, 0 } }),
		Body = { { 0, 0, 0, 0 }, { 0.55, 7, -20, 0, e = "out" }, { 1.02, 8, -24, 0 }, { 1.2, -7, 10, 0, y = -0.18, e = "in" }, { 1.36, 3, 4, 0, y = 0.12, e = "out" }, { 1.87, 8, 24, 0 }, { 2.05, -7, -10, 0, y = -0.18, e = "in" }, { 2.2, 3, -4, 0, y = 0.12, e = "out" }, { 2.6, 12, 0, 0, y = -0.1 }, { 2.74, 16, 0, 0, y = 0.25 }, { 2.9, -12, 0, 0, y = -0.5, e = "in" }, { 3.12, 5, 0, 0, y = 0.2, e = "out" }, { 3.4, -2, 0, 0 }, { 3.7, 0, 0, 0 } },
		Skin = { { 0, 0, 0, 0 }, { 1.02, 0, 0, 0, z = -0.15 }, { 1.2, 0, 0, 0, z = 0.2, e = "in" }, { 1.28, 0, 0, 0, z = -0.4, e = "out" }, { 1.4, 0, 0, 0, z = 0.12 }, { 1.52, 0, 0, 0 }, { 1.87, 0, 0, 0, z = -0.15 }, { 2.05, 0, 0, 0, z = 0.2, e = "in" }, { 2.13, 0, 0, 0, z = -0.4, e = "out" }, { 2.25, 0, 0, 0, z = 0.12 }, { 2.37, 0, 0, 0 }, { 2.72, 0, 0, 0, z = -0.25 }, { 2.9, 0, 0, 0, z = 0.2, e = "in" }, { 2.99, 0, 0, 0, z = -0.65, e = "out" }, { 3.12, 0, 0, 0, z = 0.2 }, { 3.26, 0, 0, 0, z = -0.1 }, { 3.7, 0, 0, 0 } },
		Hips = { { 0, 0, 0, 0 }, { 1.02, 0, 0, 0, y = 0.12 }, { 1.2, 0, 0, 0, y = -0.35, e = "in" }, { 1.42, 0, 0, 0, y = 0.05 }, { 1.87, 0, 0, 0, y = 0.12 }, { 2.05, 0, 0, 0, y = -0.35, e = "in" }, { 2.24, 0, 0, 0 }, { 2.48, 0, 0, 0, y = -0.55 }, { 2.6, 0, 0, 0, y = 0.1 }, { 2.9, 0, 0, 0, y = -0.75, e = "in" }, { 3.15, 0, 0, 0, y = 0.12 }, { 3.7, 0, 0, 0 } },
		Root = { { 0, 0, 0, 0 }, { 2.48, 0, 0, 0 }, { 2.72, 0, 0, 0, y = 2.3, e = "out" }, { 2.9, 0, 0, 0, e = "in" }, { 3.7, 0, 0, 0 } },
		LegL = { { 0, 0, 0, 0 }, { 2.48, 0, 0, 0, y = 0.45 }, { 2.72, 26, 0, -14, y = 0 }, { 2.9, 0, 0, -8, y = 0.7, e = "in" }, { 3.15, 0, 0, 0 }, { 3.7, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0 }, { 2.48, 0, 0, 0, y = 0.45 }, { 2.72, 26, 0, 14, y = 0 }, { 2.9, 0, 0, 8, y = 0.7, e = "in" }, { 3.15, 0, 0, 0 }, { 3.7, 0, 0, 0 } },
		Head = { { 0, 0, 0, 0 }, { 0.6, 8, 12, 6 }, { 1.02, 10, 12, 6 }, { 1.2, -14, 0, 0, e = "in" }, { 1.42, 4, 0, 0 }, { 1.87, 10, -12, -6 }, { 2.05, -14, 0, 0, e = "in" }, { 2.3, 4, 0, 0 }, { 2.72, 22, 0, 0 }, { 2.9, -20, 0, 0, y = -0.2, e = "in" }, { 3.15, 10, 0, 0, e = "back" }, { 3.7, 0, 0, 0 } },
		Hat = { { 0, 0, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.3, 0, 0, -6, y = 0.35, e = "out" }, { 1.46, 0, 0, 0, e = "in" }, { 2.05, 0, 0, 0 }, { 2.15, 0, 0, 6, y = 0.35, e = "out" }, { 2.3, 0, 0, 0, e = "in" }, { 2.72, 0, 0, 0 }, { 2.9, 0, 0, 0, y = 0.55 }, { 3.02, 0, 0, 14, y = 0.95, e = "out" }, { 3.24, 0, 0, 0, e = "in" }, { 3.7, 0, 0, 0 } },
		CymL = rattle(1.2, 2.05, 2.9), CymR = flip(rattle(1.2, 2.05, 2.9)),
	}, faces = { { 0, "angry" }, { 2.9, "happy" } }, cues = { { 1.2, "drum" }, { 2.05, "drum" }, { 2.9, "bigdrum" } } })

	-- Belly Bounce: scrapes the ground like an ox, sucks the drum in, throws it at you and bounces off it.
	s:clip("attack2", { length = 2.7, hit = 1.3, keys = {
		Body = { { 0, 0, 0, 0 }, { 0.3, -8, 0, 0, e = "out" }, { 0.95, 20, 0, 0, z = 0.5 }, { 1.12, 24, 0, 0, z = 0.6 }, { 1.3, -26, 0, 0, z = -0.5, e = "in" }, { 1.7, -34, 0, 0, z = -0.4 }, { 1.86, 14, 0, 0, z = 0.3, e = "out" }, { 2.1, -6, 0, 0 }, { 2.3, 4, 0, 0 }, { 2.7, 0, 0, 0 } },
		Skin = { { 0, 0, 0, 0 }, { 0.95, 0, 0, 0, z = 0.2 }, { 1.12, 0, 0, 0, z = 0.2 }, { 1.3, 0, 0, 0, z = -0.75, e = "in" }, { 1.66, 0, 0, 0, z = -0.8 }, { 1.74, 0, 0, 0, z = 0.2, e = "in" }, { 1.86, 0, 0, 0, z = -0.6, e = "out" }, { 2.02, 0, 0, 0, z = 0.2 }, { 2.2, 0, 0, 0, z = -0.08 }, { 2.7, 0, 0, 0 } },
		Hips = { { 0, 0, 0, 0 }, { 0.95, 0, 0, 0, y = -0.6 }, { 1.12, 0, 0, 0, y = -0.75 }, { 1.3, 0, 0, 0, y = 0.3, e = "in" }, { 1.74, 0, 0, 0, y = 0 }, { 2.1, 0, 0, 0, y = -0.6, e = "in" }, { 2.4, 0, 0, 0, y = 0.1 }, { 2.7, 0, 0, 0 } },
		Root = { { 0, 0, 0, 0 }, { 1.15, 0, 0, 0 }, { 1.48, 0, 0, 0, y = 1.9, e = "out" }, { 1.71, 0, 0, 0, y = 0.4, e = "in" }, { 1.9, 0, 0, 0, y = 2.0, e = "out" }, { 2.1, 0, 0, 0, e = "in" }, { 2.7, 0, 0, 0 } },
		ArmR = { { 0, 0, 0, 0 }, { 0.3, 10, -10, 6 }, { 0.95, -30, -60, 18 }, { 1.12, -34, -66, 20 }, { 1.3, -46, -40, 40, e = "in" }, { 1.71, -40, -36, 44 }, { 1.9, 30, -10, 50, e = "out" }, { 2.2, 6, 0, 10 }, { 2.7, 0, 0, 0 } },
		ArmL = flip({ { 0, 0, 0, 0 }, { 0.3, 10, -10, 6 }, { 0.95, -30, -60, 18 }, { 1.12, -34, -66, 20 }, { 1.3, -46, -40, 40, e = "in" }, { 1.71, -40, -36, 44 }, { 1.9, 30, -10, 50, e = "out" }, { 2.2, 6, 0, 10 }, { 2.7, 0, 0, 0 } }),
		ForeR = { { 0, 0, 0, 0 }, { 0.95, 14, 0, 0 }, { 1.3, -60, 0, 0, e = "in" }, { 1.71, -56, 0, 0 }, { 1.9, 0, 0, 0 }, { 2.7, 0, 0, 0 } },
		ForeL = { { 0, 0, 0, 0 }, { 0.95, 14, 0, 0 }, { 1.3, -60, 0, 0, e = "in" }, { 1.71, -56, 0, 0 }, { 1.9, 0, 0, 0 }, { 2.7, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0 }, { 0.2, 22, 0, 0, y = 0.3 }, { 0.36, -30, 0, 0, z = 0.3, e = "in" }, { 0.52, 22, 0, 0, y = 0.3 }, { 0.68, -30, 0, 0, z = 0.3, e = "in" }, { 0.84, 0, 0, 0, y = 0.4 }, { 1.12, -10, 0, 0, y = 0.6 }, { 1.3, -46, 0, 6, y = 0, e = "in" }, { 1.71, -40, 0, 8 }, { 1.9, 34, 0, 10 }, { 2.1, 0, 0, 4, y = 0.5 }, { 2.4, 0, 0, 0 }, { 2.7, 0, 0, 0 } },
		LegL = { { 0, 0, 0, 0 }, { 0.84, 0, 0, 0, y = 0.4 }, { 1.12, 14, 0, 0, y = 0.6 }, { 1.3, -34, 0, -6, y = 0, e = "in" }, { 1.71, -50, 0, -8 }, { 1.9, 26, 0, -10 }, { 2.1, 0, 0, -4, y = 0.5 }, { 2.4, 0, 0, 0 }, { 2.7, 0, 0, 0 } },
		Head = { { 0, 0, 0, 0 }, { 0.3, 6, 0, 0 }, { 0.95, -14, 0, 0 }, { 1.12, -18, 0, 0 }, { 1.3, 26, 0, 0, e = "in" }, { 1.71, 30, 0, 0 }, { 1.9, -10, 0, 0 }, { 2.7, 0, 0, 0 } },
		Hat = { { 0, 0, 0, 0 }, { 1.3, 0, 0, 0 }, { 1.5, -10, 0, 0, y = 0.6, z = 0.4 }, { 1.72, 0, 0, 0, y = 0.1 }, { 1.92, 0, 0, 10, y = 0.7, e = "out" }, { 2.14, 0, 0, 0, e = "in" }, { 2.7, 0, 0, 0 } },
	}, faces = { { 0, "angry" }, { 1.76, "happy" } }, cues = { { 0.36, "scrape" }, { 0.68, "scrape" }, { 1.3, "jump" }, { 1.72, "bigdrum" }, { 2.1, "step" } } })

	-- Stick Rain: throws both mallets out of sight, then conducts while they come down. Hits from 1.2, every 0.28.
	local beats = {}
	for i = 0, 5 do
		local at = 1.2 + i * 0.28
		local k = if i % 2 == 0 then 1 else -1
		table.insert(beats, { at - 0.12, 100 + 14 * k, -22, 30 + 8 * k, e = "out" })
		table.insert(beats, { at, 74, -10, 26, e = "in" })
	end
	local function conduct(first: { any }): { any }
		local out = { { 0, 0, 0, 0 }, { 0.36, -26, -20, -10, e = "out" }, { 0.56, 104, -22, 34, e = "snap" }, { 0.9, 98, -22, 34 } }
		for _, k in first do
			table.insert(out, k)
		end
		table.insert(out, { 2.86, 104, -22, 34, e = "out" })
		table.insert(out, { 3.02, 92, -20, 34, e = "in" })
		table.insert(out, { 3.5, 0, 0, 0 })
		return out
	end
	local stick = { { 0, 0, 0, 0 }, { 0.5, 0, 0, 0 }, { 0.95, 900, 0, 0, y = -34, e = "out" }, { 2.55, 0, 0, 0, y = -34, e = "hold" }, { 3.0, -720, 0, 0, y = 0, e = "in" }, { 3.01, 0, 0, 0, e = "hold" }, { 3.5, 0, 0, 0 } }
	s:clip("attack3", { length = 3.5, hit = 1.2, keys = {
		ArmR = conduct(beats), ArmL = flip(conduct(beats)),
		ForeR = { { 0, 0, 0, 0 }, { 0.36, 20, 0, 0 }, { 0.56, -46, 0, 0, e = "snap" }, { 0.9, -30, 0, 0 }, { 2.7, -20, 0, 0 }, { 2.86, -46, 0, 0 }, { 3.02, -40, 0, 0 }, { 3.5, 0, 0, 0 } },
		ForeL = { { 0, 0, 0, 0 }, { 0.36, 20, 0, 0 }, { 0.56, -46, 0, 0, e = "snap" }, { 0.9, -30, 0, 0 }, { 2.7, -20, 0, 0 }, { 2.86, -46, 0, 0 }, { 3.02, -40, 0, 0 }, { 3.5, 0, 0, 0 } },
		StickR = stick, StickL = stick,
		Body = { { 0, 0, 0, 0 }, { 0.36, -14, 0, 0, y = -0.3, e = "out" }, { 0.56, 16, 0, 0, y = 0.3, e = "snap" }, { 1.0, 10, 0, 0 }, { 2.7, 10, 0, 0 }, { 3.0, 12, 0, 0, y = -0.25 }, { 3.5, 0, 0, 0 } },
		Hips = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 0, y = -0.5 }, { 0.56, 0, 0, 0, y = 0.3, e = "snap" }, { 0.9, 0, 0, 0 }, { 3.0, 0, 0, 0, y = -0.3, e = "in" }, { 3.5, 0, 0, 0 } },
		Head = { { 0, 0, 0, 0 }, { 0.36, -8, 0, 0 }, { 0.56, 30, 0, 0, e = "snap" }, { 1.05, 26, 0, 0 }, { 1.2, 0, 14, 0 }, { 1.76, 0, -14, 0 }, { 2.32, 0, 14, 0 }, { 2.7, 24, 0, 0 }, { 3.0, 18, 0, 0 }, { 3.5, 0, 0, 0 } },
	}, waves = { { "Hips", "y", -0.16, 0.56, 0.2 }, { "Hips", "rz", 5, 1.12 }, { "Skin", "z", 0.14, 0.28 }, { "LegL", "y", 0.22, 0.56 }, { "LegR", "y", 0.22, 0.56, 0.5 } },
		faces = { { 0, "angry" }, { 0.56, "happy" }, { 1.1, "angry" }, { 2.7, "happy" } }, cues = { { 0.5, "throw" }, { 3.0, "catch" } } })

	-- Intro: falls out of the sky, plays himself a drum roll, and one big BOOM.
	local roll = {}
	for i = 0, 8 do
		table.insert(roll, 1.1 + i * 0.1)
	end
	local function drumroll(offset: number): { any }
		local out = { { 0, 34, -56, 12 }, { 0.5, 34, -56, 12 }, { 0.62, 10, 10, 40, e = "out" }, { 1.0, 0, 30, 20 } }
		for i, at in roll do
			local down = (i + offset) % 2 == 0
			table.insert(out, { at, if down then 4 else 14, if down then 62 else 46, if down then 14 else 22, e = "lin" })
		end
		table.insert(out, { 2.2, 34, -56, 12, e = "out" })
		table.insert(out, { 2.42, 34, -60, 14 })
		table.insert(out, { 2.56, 3.9, 63.6, 12.6, e = "in" })
		table.insert(out, { 2.62, 3.9, 63.6, 12.6 })
		table.insert(out, { 2.8, 60, -40, 40, e = "back" })
		table.insert(out, { 3.3, 60, -44, 40 })
		table.insert(out, { 3.8, 0, 0, 0 })
		return out
	end
	local function rollFore(offset: number): { any }
		local out = { { 0, -14, 0, 0 }, { 1.0, -10, 0, 0 } }
		for i, at in roll do
			table.insert(out, { at, if (i + offset) % 2 == 0 then -19 else -4, 0, 0, e = "lin" })
		end
		table.insert(out, { 2.2, -14, 0, 0 })
		table.insert(out, { 2.42, -14, 0, 0 })
		table.insert(out, { 2.56, -19, 0, 0, e = "in" })
		table.insert(out, { 2.8, -30, 0, 0, e = "out" })
		table.insert(out, { 3.8, 0, 0, 0 })
		return out
	end
	local function rollHand(offset: number): { any }
		local out = { { 0, 20, -20, 0 }, { 1.0, 0, 30, 0 } }
		for i, at in roll do
			table.insert(out, { at, if (i + offset) % 2 == 0 then -35 else -6, 44, 0, e = "lin" })
		end
		table.insert(out, { 2.42, 30, -20, 0 })
		table.insert(out, { 2.56, -35, 44, 0, e = "in" })
		table.insert(out, { 2.62, -35, 44, 0 })
		table.insert(out, { 2.8, 0, 0, 0, e = "out" })
		table.insert(out, { 3.8, 0, 0, 0 })
		return out
	end
	s:clip("intro", { length = 3.8, fade = 0, keys = {
		Root = { { 0, 0, 0, 0, y = 46 }, { 0.5, 0, 0, 0, y = 0, e = "in" }, { 0.8, 0, 0, 0, y = 0.8, e = "out" }, { 1.0, 0, 0, 0, e = "in" }, { 2.2, 0, 0, 0 }, { 2.42, 0, 0, 0, y = 1.8, e = "out" }, { 2.56, 0, 0, 0, e = "in" }, { 3.8, 0, 0, 0 } },
		Hips = { { 0, 0, 0, 0, y = 0.2 }, { 0.5, 0, 0, 0 }, { 0.58, 0, 0, 0, y = -1.0, e = "out" }, { 0.85, 0, 0, 0, y = 0.2 }, { 1.1, 0, 0, 0 }, { 2.05, 0, 0, 0, y = -0.5 }, { 2.3, 0, 0, 0, y = 0.2 }, { 2.62, 0, 0, 0, y = -0.8, e = "in" }, { 2.95, 0, 0, 0, y = 0.12 }, { 3.8, 0, 0, 0 } },
		LegL = { { 0, 20, 0, -16 }, { 0.5, 0, 0, -8 }, { 0.58, 0, 0, -10, y = 1.0, e = "out" }, { 0.85, 0, 0, 0 }, { 2.05, 0, 0, 0, y = 0.5 }, { 2.4, 20, 0, -12, y = 0 }, { 2.62, 0, 0, -8, y = 0.8, e = "in" }, { 2.95, 0, 0, 0 }, { 3.8, 0, 0, 0 } },
		LegR = { { 0, 20, 0, 16 }, { 0.5, 0, 0, 8 }, { 0.58, 0, 0, 10, y = 1.0, e = "out" }, { 0.85, 0, 0, 0 }, { 2.05, 0, 0, 0, y = 0.5 }, { 2.4, 20, 0, 12, y = 0 }, { 2.62, 0, 0, 8, y = 0.8, e = "in" }, { 2.95, 0, 0, 0 }, { 3.8, 0, 0, 0 } },
		Body = { { 0, 14, 0, 0 }, { 0.5, 6, 0, 0 }, { 0.58, -16, 0, 0, y = -0.4, e = "out" }, { 0.9, 4, 0, 0 }, { 1.1, -4, 0, 0 }, { 2.05, -8, 0, 0 }, { 2.42, 16, 0, 0 }, { 2.56, -14, 0, 0, y = -0.4, e = "in" }, { 2.8, 14, 0, 0, y = 0.2, e = "back" }, { 3.3, 12, 0, 0 }, { 3.8, 0, 0, 0 } },
		Skin = { { 0, 0, 0, 0 }, { 2.42, 0, 0, 0, z = -0.25 }, { 2.56, 0, 0, 0, z = 0.2, e = "in" }, { 2.65, 0, 0, 0, z = -0.65, e = "out" }, { 2.78, 0, 0, 0, z = 0.2 }, { 2.95, 0, 0, 0 }, { 3.8, 0, 0, 0 } },
		Head = { { 0, -10, 0, 0 }, { 0.5, -10, 0, 0 }, { 0.6, -24, 0, 0, y = -0.3, e = "out" }, { 0.95, 6, 0, 0 }, { 1.1, -8, 0, -8 }, { 2.05, -10, 0, 8 }, { 2.42, 20, 0, 0 }, { 2.56, -18, 0, 0, e = "in" }, { 2.8, 26, 0, 0, e = "back" }, { 3.3, 22, 0, 0 }, { 3.8, 0, 0, 0 } },
		Hat = { { 0, 0, 0, 0, y = 1.4 }, { 0.5, 0, 0, 0, y = 1.6 }, { 0.78, 0, 0, 0, e = "in" }, { 2.42, 0, 0, 0 }, { 2.66, 0, 0, 12, y = 0.9, e = "out" }, { 2.9, 0, 0, 0, e = "in" }, { 3.8, 0, 0, 0 } },
		ArmR = drumroll(0), ArmL = flip(drumroll(1)), ForeR = rollFore(0), ForeL = rollFore(1), HandR = rollHand(0), HandL = flip(rollHand(1)),
		CymR = flip(rattle(0.55, 1.4, 2.56)), CymL = rattle(0.55, 1.4, 2.56),
	}, faces = { { 0, "angry" }, { 2.6, "happy" } }, cues = { { 0.5, "land" }, { 1.1, "roll" }, { 2.56, "bigdrum" } } })

	-- Roar: crashes both cymbals with his own mallets and blows the horn.
	local crash = { { 0, 0, 0, 0 }, { 0.42, 60, -30, 40, e = "out" }, { 0.56, 64, -30, 44 }, { 0.7, -6.5, 4.1, -19.6, e = "in" }, { 0.86, 30, -20, 20, e = "out" }, { 1.0, -6.5, 4.1, -19.6, e = "in" }, { 1.2, 46, -44, 46, e = "back" }, { 1.8, 46, -48, 46 }, { 2.2, 0, 0, 0 } }
	local ring = { { 0, 0, 0, 0 }, { 0.7, 0, 0, 0 }, { 0.76, 0, 0, 16, y = -0.25, e = "out" }, { 0.86, 0, 0, -12, y = 0.2 }, { 0.98, 0, 0, 6 }, { 1.04, 0, 0, 18, y = -0.25, e = "out" }, { 1.14, 0, 0, -14, y = 0.25 }, { 1.26, 0, 0, 10 }, { 1.38, 0, 0, -7 }, { 1.52, 0, 0, 4 }, { 1.7, 0, 0, 0 }, { 2.2, 0, 0, 0 } }
	s:clip("roar", { length = 2.2, keys = {
		ArmR = crash, ArmL = flip(crash), CymR = flip(ring), CymL = ring,
		HandR = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.7, 0, 0, 0, e = "in" }, { 0.86, 18, 0, 0 }, { 1.0, 0, 0, 0, e = "in" }, { 1.2, 20, 0, 0 }, { 2.2, 0, 0, 0 } },
		HandL = { { 0, 0, 0, 0 }, { 0.5, 20, 0, 0 }, { 0.7, 0, 0, 0, e = "in" }, { 0.86, 18, 0, 0 }, { 1.0, 0, 0, 0, e = "in" }, { 1.2, 20, 0, 0 }, { 2.2, 0, 0, 0 } },
		Body = { { 0, 0, 0, 0 }, { 0.5, -8, 0, 0, y = -0.3 }, { 0.7, -4, 0, 0, y = -0.35, e = "in" }, { 1.0, -8, 0, 0, y = -0.35 }, { 1.2, 18, 0, 0, y = 0.3, e = "back" }, { 1.8, 16, 0, 0, y = 0.25 }, { 2.2, 0, 0, 0 } },
		Head = { { 0, 0, 0, 0 }, { 0.7, -16, 0, 0 }, { 1.0, -18, 0, 0 }, { 1.2, 34, 0, 0, e = "back" }, { 1.8, 30, 0, 0 }, { 2.2, 0, 0, 0 } },
		Bell = { { 0, 0, 0, 0 }, { 1.1, 10, 0, 0 }, { 1.2, -14, 0, 0, y = 0.4, e = "out" }, { 1.3, 4, 0, 0, y = 0.1 }, { 1.4, -10, 0, 0, y = 0.3 }, { 1.5, 4, 0, 0, y = 0.1 }, { 1.6, -8, 0, 0, y = 0.2 }, { 1.8, 0, 0, 0 }, { 2.2, 0, 0, 0 } },
		Hat = { { 0, 0, 0, 0 }, { 1.1, 0, 0, 0 }, { 1.3, 0, 180, 0, y = 1.0, e = "out" }, { 1.6, 0, 360, 0, e = "in" }, { 1.61, 0, 0, 0, e = "hold" }, { 2.2, 0, 0, 0 } },
	}, faces = { { 0, "angry" } }, cues = { { 0.7, "cymbal" }, { 1.0, "cymbal" }, { 1.2, "horn" } } })

	-- Stagger: a big hit caves the drum in. He hops back on one leg, the hat pops off, he drops to one knee.
	local flung = { { 0, 0, 0, 0 }, { 0.12, 74, -40, 50, e = "out" }, { 0.5, 52, -30, 62 }, { 0.74, -20, -20, 22, e = "in" }, { 1.1, 0, 0, 0 } }
	s:clip("stagger", { length = 1.1, fade = 0.03, keys = {
		Root = { { 0, 0, 0, 0 }, { 0.1, 16, 0, 7, y = 0.7, z = 0.9, e = "out" }, { 0.32, 10, 0, -9, z = 1.5, e = "in" }, { 0.5, 18, 0, 7, y = 0.4, z = 1.7 }, { 0.72, -12, 0, 0, y = -0.5, z = 1.4, e = "in" }, { 0.86, -8, 0, 0, y = -0.35, z = 1.2 }, { 1.1, 0, 0, 0 } },
		Skin = { { 0, 0, 0, 0 }, { 0.05, 0, 0, 0, z = 0.2, e = "out" }, { 0.15, 0, 0, 0, z = -0.65 }, { 0.27, 0, 0, 0, z = 0.18 }, { 0.4, 0, 0, 0, z = -0.4 }, { 0.54, 0, 0, 0, z = 0.12 }, { 0.7, 0, 0, 0 } },
		LegL = { { 0, 0, 0, 0 }, { 0.1, -24, 0, 0 }, { 0.32, 32, 0, 0 }, { 0.5, -20, 0, 0 }, { 0.72, 40, 0, -8, y = 0.45, e = "in" }, { 0.86, 36, 0, -8, y = 0.35 }, { 1.1, 0, 0, 0 } },
		LegR = { { 0, 0, 0, 0 }, { 0.1, 46, 0, 6 }, { 0.32, 60, 0, 8 }, { 0.5, 26, 0, 4 }, { 0.72, -34, 0, 8, y = 0.45, e = "in" }, { 0.86, -30, 0, 8, y = 0.35 }, { 1.1, 0, 0, 0 } },
		ArmR = flung, ArmL = flip(flung),
		Head = { { 0, 0, 0, 0 }, { 0.1, 30, 0, 0, e = "out" }, { 0.4, 6, 0, 16 }, { 0.72, -24, 0, 0, e = "in" }, { 0.86, -14, -16, 0 }, { 0.98, -8, 16, 0 }, { 1.1, 0, 0, 0 } },
		Hat = { { 0, 0, 0, 0 }, { 0.14, 0, 70, 16, y = 1.7, e = "out" }, { 0.44, 0, 200, 0, y = 1.3 }, { 0.72, 0, 360, 0, y = 0, e = "in" }, { 0.73, 0, 0, 0, e = "hold" }, { 1.1, 0, 0, 0 } },
		CymR = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 24, e = "out" }, { 0.25, 0, 0, -16 }, { 0.4, 0, 0, 10 }, { 0.6, 0, 0, 0 } },
		CymL = { { 0, 0, 0, 0 }, { 0.1, 0, 0, -24, e = "out" }, { 0.25, 0, 0, 16 }, { 0.4, 0, 0, -10 }, { 0.6, 0, 0, 0 } },
	}, faces = { { 0, "hurt" }, { 0.95, "angry" } }, cues = { { 0.02, "bigdrum" }, { 0.1, "cymbal" }, { 0.72, "land" } } })

	-- Fall: staggers, spins on one heel, sits down with a thump and tips over. The hat lands last.
	local drop = { { 0, 0, 0, 0 }, { 0.5, 20, -20, 10 }, { 1.1, 60, -60, 50 }, { 1.5, -20, -20, 20, e = "in" }, { 1.95, 60, -70, 60, e = "out" }, { 2.4, 74, -76, 54, e = "in" }, { 3, 74, -76, 54 } }
	s:clip("fall", { length = 3, hold = true, keys = {
		Root = { { 0, 0, 0, 0 }, { 0.3, 6, 0, 8, x = 0.8 }, { 0.6, -4, 0, -10, x = -0.8 }, { 0.75, 0, 0, 0, x = -0.4 }, { 1.4, 0, 360, 4, x = 0.2 }, { 1.62, 0, 360, 0, y = -2.35, e = "in" }, { 1.74, -4, 360, 0, y = -2.1, e = "out" }, { 1.86, 0, 360, 0, y = -2.35, e = "in" }, { 2.2, 40, 360, 0, y = -1.9, z = 1.6, e = "in" }, { 2.45, 82, 360, 0, y = 1.7, z = 4.0, e = "in" }, { 2.6, 78, 360, 0, y = 1.9, z = 4.0, e = "out" }, { 2.75, 82, 360, 0, y = 1.7, z = 4.0, e = "in" }, { 3, 82, 360, 0, y = 1.7, z = 4.0 } },
		LegL = { { 0, 0, 0, 0 }, { 0.3, 20, 0, 0 }, { 0.6, -16, 0, 0 }, { 1.1, 50, 0, -10 }, { 1.4, 30, 0, -10 }, { 1.62, 84, 0, -12, e = "in" }, { 2.2, 90, 0, -12 }, { 2.45, 70, 0, -16 }, { 2.7, 34, 0, -20 }, { 3, 28, 0, -20 } },
		LegR = { { 0, 0, 0, 0 }, { 0.3, -16, 0, 0 }, { 0.6, 20, 0, 0 }, { 1.4, 10, 0, 10 }, { 1.62, 84, 0, 12, e = "in" }, { 2.2, 90, 0, 12 }, { 2.45, 70, 0, 16 }, { 2.75, 40, 0, 20 }, { 3, 34, 0, 20 } },
		ArmR = drop, ArmL = flip(drop),
		ForeR = { { 0, 0, 0, 0 }, { 1.1, -50, 0, 0 }, { 1.62, -20, 0, 0 }, { 2.4, -70, 0, 0 }, { 3, -70, 0, 0 } },
		ForeL = { { 0, 0, 0, 0 }, { 1.1, -50, 0, 0 }, { 1.62, -20, 0, 0 }, { 2.4, -70, 0, 0 }, { 3, -70, 0, 0 } },
		Head = { { 0, 0, 0, 0 }, { 0.3, 0, 0, -16 }, { 0.6, 0, 0, 16 }, { 1.1, 16, 0, 0 }, { 1.62, -26, 0, 0, e = "in" }, { 1.8, 6, 0, 10 }, { 2.45, 20, 0, 0 }, { 2.6, -6, 0, 0 }, { 3, 10, 0, 8 } },
		Hat = { { 0, 0, 0, 0 }, { 1.62, 0, 0, 0 }, { 1.95, 0, 90, 20, y = 3.4, e = "out" }, { 2.3, 0, 200, 10, y = 2.6 }, { 2.62, 8, 330, 0, y = 0.5, z = -1.2, e = "in" }, { 2.75, 14, 350, 10, y = 0.35, z = -1.3 }, { 3, 14, 350, 10, y = 0.35, z = -1.3 } },
		Skin = { { 0, 0, 0, 0 }, { 1.62, 0, 0, 0 }, { 1.7, 0, 0, 0, z = -0.5, e = "out" }, { 1.86, 0, 0, 0, z = 0.2 }, { 2.45, 0, 0, 0 }, { 2.55, 0, 0, 0, z = -0.6, e = "out" }, { 2.7, 0, 0, 0, z = 0.2 }, { 2.85, 0, 0, 0, z = 0.2 }, { 3, 0, 0, 0, z = 0.2 } },
	}, faces = { { 0, "hurt" } }, cues = { { 1.62, "land" }, { 2.45, "bigdrum" } } })

	Moves.settle(s)

	-- ───── aura: every beat rolls out across the floor and off the skin of the drum, and gold sparks climb ─────
	local GOLD, PALE = Color3.fromHex("F5C542"), Color3.fromHex("E6CB84")
	s:aura(function(d: any, t: number, c: any)
		for i = 0, 1 do
			local x = (t / 1.2 + i * 0.5) % 1
			d:ring(c.root * CFrame.new(0, 0.1 + i * 0.02, 0), 2.6 + 4.4 * Ease.outQuad(x), 0.34 * (1 - x) + 0.05, GOLD, 0.8 * (1 - x) * c.power)
		end
		local x = (t / 1.2) % 1
		d:ring(c.bone("Skin") * CFrame.new(0, 0, -0.9 - 2.6 * x) * CFrame.Angles(1.571, 0, 0), 2.1 + 1.5 * x, 0.2 * (1 - x) + 0.02, GOLD, 0.6 * (1 - x) * c.power)
		local n = if d.low then 3 else 9
		for i = 1, n do
			local up = (t / 2.6 + i / n) % 1
			local a = i * 2.4 + t * 0.35
			local r = 3.2 + 1.4 * math.sin(i * 1.7) + 0.4 * math.sin(t * 1.3 + i)
			local k = Ease.bump(up) * c.power
			d:box(c.root * CFrame.new(math.cos(a) * r, 0.6 + up * 9, math.sin(a) * r) * CFrame.Angles(t + i, i, 0.8), Vector3.new(0.14, 0.34, 0.14) * (0.4 + 0.6 * k), if i % 3 == 0 then PALE else GOLD, k)
		end
		d:light((c.bone("Skin") * CFrame.new(0, -1, -5)).Position, GOLD, 14, 0.18 * c.power)
	end)
end
