--!strict
-- Box Knight: a giant who lives in his own strongbox. Dark planks, iron straps, a wax seal; the lids shut when he gets nervous.
-- Habit: hears something, ducks inside, shuts the lids and looks out again.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)

local PAPER, GOLD = Color3.fromHex("CDBB92"), Color3.fromHex("D79A48")

return function(s: Kit.Builder)
	s:palette({
		wood = "5A402E", woodDeep = "35241B", woodLight = "705239", iron = "3A3D42", ironDeep = "24262B", ironEdge = "5E636B", gold = "9C7A3C", wine = "6E1E28", wineDeep = "42131B",
		parch = "B9A984", skin = "B98C70", shade = "74503F", teal = "264850", leather = "33262A", hair = "4B3A30", eye = "D79A48", glow = "FFC97A", ink = "17131C",
	})
	s.info.height, s.info.radius = 7.2, 2

	s:bone("Hips", "Root", { 0, 2.0, 0 })
	s:bone("Chest", "Hips", { 0, 0, 0 })

	-- the strongbox: upright planks, wider at the shoulders
	s:box("Chest", { 2.5, 2.7, 1.9 }, { 0, 1.42, 0 }, "ink")
	for i = -2, 2 do
		local tone = if i % 2 == 0 then "wood" else "woodDeep"
		s:box("Chest", { 0.56, 2.86, 0.16 }, { i * 0.57, 1.46, -1.04 - (if i % 2 == 0 then 0.03 else 0) }, tone, { mat = "wood", rot = { 2.5, 0, i * -1.6 } })
		s:box("Chest", { 0.56, 2.86, 0.16 }, { i * 0.57, 1.46, 1.04 }, tone, { mat = "wood", rot = { -2.5, 0, i * -1.6 }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:mirror(function(side)
		for k = -1, 1 do
			s:box("Chest", { 0.16, 2.86, 0.64 }, { side * 1.4, 1.46, k * 0.64 }, if k == 0 then "wood" else "woodDeep", { mat = "wood", rot = { 0, 0, side * -4 } })
		end
		-- iron on every corner, pulled out to a spike at the shoulder
		s:box("Chest", { 0.34, 3.0, 0.34 }, { side * 1.4, 1.46, -1.02 }, "iron", { mat = "metal", rot = { 2.5, 0, side * -4 } })
		s:box("Chest", { 0.34, 3.0, 0.34 }, { side * 1.4, 1.46, 1.02 }, "iron", { mat = "metal", rot = { -2.5, 0, side * -4 }, d = 2 })
	end)
	-- straps with rivets, a lock plate, and light in the keyhole
	for i, y in { 0.42, 2.3 } do
		s:box("Chest", { 3.0 + i * 0.12, 0.3, 0.12 }, { 0, y, -1.18 + y * 0.02 }, "iron", { mat = "metal", rot = { 2.5, 0, 0 } })
		s:box("Chest", { 3.0 + i * 0.12, 0.3, 0.12 }, { 0, y, 1.18 }, "iron", { mat = "metal", d = 2 })
		s:mirror(function(side)
			s:box("Chest", { 0.12, 0.3, 2.2 }, { side * (1.46 + y * 0.06), y, 0 }, "iron", { mat = "metal", d = 2 })
			for k = 0, 1 do
				s:ball("Chest", { 0.15, 0.15, 0.1 }, { side * (0.62 + k * 0.62), y, -1.27 }, "gold", { mat = "metal", d = 3 })
			end
		end)
	end
	s:tri("Chest", { -0.5, 1.94, -1.24 }, { 0.5, 1.94, -1.24 }, { 0, 0.86, -1.22 }, 0.12, "iron", { mat = "metal" })
	s:tri("Chest", { -0.34, 1.86, -1.3 }, { 0.34, 1.86, -1.3 }, { 0, 1.08, -1.28 }, 0.1, "gold", { mat = "metal", d = 2 })
	s:ball("Chest", { 0.2, 0.2, 0.12 }, { 0, 1.68, -1.34 }, "glow", { mat = "neon" })
	s:box("Chest", { 0.09, 0.32, 0.1 }, { 0, 1.5, -1.34 }, "glow", { mat = "neon" })
	-- the address label, half torn off, with a wax seal
	s:tri("Chest", { -1.16, 1.98, -1.24 }, { -0.56, 1.92, -1.24 }, { -1.08, 1.04, -1.22 }, 0.06, "parch", { d = 2, shadow = false })
	s:tri("Chest", { -0.56, 1.92, -1.24 }, { -1.08, 1.04, -1.22 }, { -0.62, 1.2, -1.22 }, 0.06, "parch", { d = 2, shadow = false })
	s:cyl("Chest", 0.32, 0.1, { -0.86, 1.3, -1.28 }, "wine", { rot = { 90, 0, 0 }, d = 2 })
	-- chains for a belt, a wine cloth under the box
	for i = -3, 3 do
		s:ball("Hips", { 0.36, 0.26, 0.2 }, { i * 0.36, 0.0 - math.abs(i) * -0.03, -1.12 }, "ironEdge", { mat = "metal", rot = { 0, 0, if i % 2 == 0 then 30 else -30 }, d = if i % 2 == 0 then 2 else 3 })
	end
	s:mirror(function(side, L)
		s:bone("String" .. L, "Chest", { side * 0.5, 0.04, -1.0 }, { 0, 0, side * 4 })
		s:tri("String" .. L, { side * -0.46, 0, 0 }, { side * 0.44, 0, 0 }, { side * 0.36, -1.3, 0 }, 0.08, "wine")
		s:tri("String" .. L, { side * -0.46, 0, 0 }, { side * 0.1, 0, 0 }, { side * -0.36, -0.94, 0 }, 0.08, "wineDeep", { d = 2 })
	end)
	s:sway({ "StringL", "StringR" }, { stiff = 60, damp = 5, lift = 50, wind = 5 })
	s:ball("Hips", { 1.9, 1.0, 1.5 }, { 0, -0.1, 0 }, "leather")

	-- four lids: the front one hangs like a bib, the others stand like a collar of shields
	local function lid(bone: string, a: { number }, b: { number }, thick: { number }, inner: { number })
		s:box(bone, a, b, "wood", { mat = "wood" })
		s:box(bone, thick, { b[1], b[2] * 1.86, b[3] }, "iron", { mat = "metal" })
		s:box(bone, { a[1] * 0.9, a[2] * 0.8, a[3] * 0.9 }, inner, "wineDeep", { d = 2 })
	end
	s:bone("FlapF", "Chest", { 0, 2.92, -1.06 }, { -112, 0, 0 })
	lid("FlapF", { 2.7, 0.76, 0.12 }, { 0, 0.4, 0 }, { 2.76, 0.16, 0.18 }, { 0, 0.4, 0.05 })
	s:bone("FlapB", "Chest", { 0, 2.96, 1.06 }, { 12, 0, 0 })
	lid("FlapB", { 2.7, 1.2, 0.12 }, { 0, 0.62, 0 }, { 2.76, 0.16, 0.18 }, { 0, 0.62, -0.05 })
	s:mirror(function(side, L)
		s:tri("FlapB", { side * 0.5, 1.16, 0 }, { side * 1.36, 1.16, 0 }, { side * 1.24, 1.8, 0.04 }, 0.12, "iron", { mat = "metal" })
		s:bone("Flap" .. L, "Chest", { side * 1.44, 2.94, 0 }, { 0, 0, side * -(if side > 0 then 48 else 62) })
		s:box("Flap" .. L, { 0.12, 1.2, 1.96 }, { 0, 0.62, 0 }, "wood", { mat = "wood" })
		s:box("Flap" .. L, { 0.18, 0.16, 2.02 }, { 0, 1.2, 0 }, "iron", { mat = "metal" })
		s:box("Flap" .. L, { 0.1, 1.0, 1.76 }, { side * -0.05, 0.62, 0 }, "wineDeep", { d = 2 })
		s:tri("Flap" .. L, { 0, 1.2, -0.96 }, { 0, 1.2, -0.3 }, { side * 0.04, 1.76, -0.84 }, 0.12, "iron", { mat = "metal", d = 2 })
	end)

	-- head: a heavy, worried face with a short beard, in an open iron helm
	s:bone("Head", "Chest", { 0, 3.0, -0.16 })
	s:cyl("Head", 0.62, 0.8, { 0, -0.2, 0.06 }, "shade")
	Human.head(s, 1.2, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 1.24, tilt = -3, open = 1.28, on = "full", ears = false })
	for i, f in { { 0, -0.42 }, { -0.24, -0.34 }, { 0.24, -0.34 } } do
		s:cone("Head", 0.17, 0.4, { f[1], 0.2, f[2] }, "hair", { rot = { 178, 0, f[1] * -14 }, d = if i == 1 then 1 else 2 })
	end
	s:mirror(function(side)
		s:tube("Head", { { side * 0.52, 0.66, -0.1 }, { side * 0.46, 0.26, -0.2 }, { side * 0.24, 0.1, -0.44 } }, 0.18, 0.2, "hair")
		s:tube("Head", { { side * 0.03, 0.37, -0.57 }, { side * 0.27, 0.27, -0.52 }, { side * 0.38, 0.08, -0.42 } }, 0.13, 0.06, "hair", { d = 2 })
		-- cheek plates
		s:tri("Head", { side * 0.56, 0.92, -0.34 }, { side * 0.6, 0.92, 0.3 }, { side * 0.5, 0.06, -0.12 }, 0.1, "iron", { mat = "metal" })
		s:tri("Head", { side * 0.5, 1.14, -0.3 }, { side * 0.5, 1.02, 0.2 }, { side * 0.98, 1.44, 0.1 }, 0.1, "gold", { mat = "metal" })
	end)
	s:ball("Head", { 1.0, 1.0, 0.7 }, { 0, 0.5, 0.26 }, "hair", { d = 2 })
	s:ball("Head", { 1.26, 1.14, 1.36 }, { 0, 1.02, 0.08 }, "iron", { mat = "metal" })
	s:cyl("Head", 1.34, 0.16, { 0, 0.92, 0.06 }, "ironDeep", { mat = "metal", rot = { 3, 0, 0 } })
	s:tri("Head", { -0.16, 1.16, -0.62 }, { 0.16, 1.16, -0.62 }, { 0, 0.62, -0.68 }, 0.09, "iron", { mat = "metal" })
	s:box("Head", { 0.1, 0.2, 1.14 }, { 0, 1.52, 0.1 }, "gold", { mat = "metal", rot = { -3, 0, 0 } })
	s:cone("Head", 0.13, 0.5, { 0, 1.5, 0.5 }, "gold", { mat = "metal", rot = { 40, 0, 0 } })
	s:mask("Head", { 1.0, 1.16, 0.6 }, { 0, 0.58, -0.32 }, { glow = "glow", drop = 0 })

	s:mirror(function(side, L)
		-- layered iron shoulders with a spike
		s:bone("Arm" .. L, "Chest", { side * 1.66, 2.28, 0 }, { 6, 0, side * 14 })
		local arm = "Arm" .. L
		s:ball(arm, { 1.06, 0.96, 1.14 }, { side * 0.04, 0, 0 }, "iron", { mat = "metal" })
		s:ball(arm, { 1.12, 0.5, 1.2 }, { side * 0.08, -0.24, 0 }, "ironDeep", { mat = "metal", rot = { 0, 0, side * -10 } })
		s:tri(arm, { side * -0.1, 0.4, -0.5 }, { side * -0.1, 0.4, 0.5 }, { side * 1.02, 0.5, 0 }, 0.14, "ironEdge", { mat = "metal" })
		s:tri(arm, { side * 0.16, 0.06, -0.56 }, { side * 0.16, 0.06, 0.56 }, { side * 1.0, -0.2, 0 }, 0.12, "iron", { mat = "metal" })
		s:cone(arm, 0.16, 0.66, { side * 0.26, 0.4, 0 }, "gold", { mat = "metal", rot = { 0, 0, side * -30 } })
		s:tube(arm, { { side * 0.04, 0, 0 }, { side * 0.1, -1.2, 0 } }, 0.7, 0.58, "leather")
		s:bone("Fore" .. L, arm, { side * 0.1, -1.2, 0 }, { 58, 0, side * -16 })
		local fore = "Fore" .. L
		s:ball(fore, { 0.62, 0.62, 0.62 }, { 0, 0, 0 }, "ironDeep", { mat = "metal" })
		s:cone(fore, 0.44, 1.16, { 0, -0.98, 0 }, "wood", { mat = "wood" })
		s:cyl(fore, 0.86, 0.14, { 0, -0.92, 0 }, "iron", { mat = "metal" })
		s:cyl(fore, 0.7, 0.12, { 0, -0.4, 0 }, "iron", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, fore, { 0, -1.12, 0 })
		s:ball("Hand" .. L, { 0.62, 0.64, 0.66 }, { 0, 0, 0 }, "ironDeep", { mat = "metal" })
		s:ball("Hand" .. L, { 0.24, 0.42, 0.26 }, { side * -0.28, 0.06, -0.14 }, "ironDeep", { mat = "metal", rot = { 20, 0, side * 34 }, d = 2 })
		-- legs like posts in iron boots
		s:bone("Leg" .. L, "Hips", { side * 0.72, 0.05, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -1.36, 0 } }, 0.86, 0.68, "leather")
		s:tri("Leg" .. L, { -0.36, -0.5, -0.42 }, { 0.36, -0.5, -0.42 }, { 0, -1.4, -0.36 }, 0.14, "iron", { mat = "metal" })
		s:cyl("Leg" .. L, 0.86, 0.16, { 0, -1.24, 0 }, "gold", { mat = "metal", d = 2 })
		s:bone("Foot" .. L, "Leg" .. L, { 0, -1.58, 0 })
		s:ball("Foot" .. L, { 0.86, 0.8, 0.92 }, { 0, 0.02, 0 }, "iron", { mat = "metal" })
		s:wedge("Foot" .. L, { 0.84, 0.54, 0.98 }, { 0, -0.14, -0.58 }, "iron", { mat = "metal" })
		s:box("Foot" .. L, { 0.88, 0.1, 1.54 }, { 0, -0.41, -0.32 }, "ink", { d = 2 })
	end)

	-- a drum of chain on one fist, the lid of another strongbox on the other
	s:bone("Roll", "ForeR", { 0, -0.62, 0 })
	s:cyl("Roll", 1.36, 0.16, { 0, 0.3, 0 }, "gold", { mat = "metal" })
	s:cyl("Roll", 1.36, 0.16, { 0, -0.3, 0 }, "gold", { mat = "metal" })
	s:cyl("Roll", 1.14, 0.5, { 0, 0, 0 }, "ironEdge", { mat = "metal" })
	for i = 0, 5 do
		local a = math.rad(i * 60)
		s:cone("Roll", 0.13, 0.34, { math.cos(a) * 0.62, -0.3, math.sin(a) * 0.62 }, "iron", { mat = "metal", rot = { 0, -i * 60, -90 }, d = if i % 2 == 0 then 1 else 2 })
	end
	s:bone("Loose", "Roll", { 0.58, 0, 0 }, { 0, 0, 0 })
	for i = 0, 3 do
		s:ball("Loose", { 0.16, 0.3, 0.22 }, { 0, -0.12 - i * 0.24, 0 }, "ironEdge", { mat = "metal", rot = { 0, i * 90, 0 }, d = if i < 2 then 1 else 2 })
	end
	s:cone("Loose", 0.12, 0.34, { 0, -0.94, 0 }, "iron", { mat = "metal", rot = { 180, 0, 0 } })
	s:sway({ "Loose" }, { stiff = 50, damp = 5, lift = 80, wind = 10 })
	s:bone("Lid", "HandL", { -0.1, -0.1, -0.3 }, { -35, 71.2, -46.7 })
	for i = -1, 1 do
		s:box("Lid", { 0.7, 2.7 - math.abs(i) * 0.3, 0.16 }, { i * 0.7, 0, -0.3 }, if i == 0 then "wood" else "woodDeep", { mat = "wood" })
	end
	for i, y in { -0.8, 0.8 } do
		s:box("Lid", { 2.2, 0.24, 0.12 }, { 0, y, -0.4 }, "iron", { mat = "metal" })
		s:mirror(function(side)
			s:ball("Lid", { 0.14, 0.14, 0.1 }, { side * 0.8, y, -0.48 }, "gold", { mat = "metal", d = 2 + i % 2 })
		end)
	end
	s:tri("Lid", { -0.3, 1.34, -0.3 }, { 0.3, 1.34, -0.3 }, { 0, 1.86, -0.3 }, 0.16, "iron", { mat = "metal" })
	s:tri("Lid", { -0.3, -1.34, -0.3 }, { 0.3, -1.34, -0.3 }, { 0, -1.86, -0.3 }, 0.16, "iron", { mat = "metal" })
	s:tri("Lid", { -0.42, 0, -0.44 }, { 0.42, 0, -0.44 }, { 0, 0.56, -0.44 }, 0.1, "gold", { mat = "metal" })
	s:tri("Lid", { -0.42, 0, -0.44 }, { 0.42, 0, -0.44 }, { 0, -0.56, -0.44 }, 0.1, "gold", { mat = "metal", d = 2 })
	s:box("Lid", { 1.7, 0.16, 0.12 }, { 0, 0, -0.14 }, "leather", { d = 2 })

	s:trail("HandR", { 0, 0.6, 0 }, { 0, -0.5, 0 }, "FFC97A")
	s:socket("Hand", "HandR", { 0, -0.4, 0 })
	s:socket("Mouth", "Head", { 0, 0.24, -0.7 })
	s:socket("Top", "Head", { 0, 2.0, 0 })

	-- ───── clips ─────
	-- how each flap turns to lie shut
	local SHUT = { F = { 202, 0, 0 }, B = { -100, 0, 0 }, L = { 0, 0, -150 }, R = { 0, 0, 136 } }
	-- flap keys: closed between the two times, with a small bounce when they fly open
	local function flap(name: string, shut: number, open: number): { any }
		local v = SHUT[name]
		return {
			{ 0, 0, 0, 0 }, { shut - 0.12, v[1] * -0.08, 0, v[3] * -0.08, e = "out" }, { shut, v[1], 0, v[3], e = "in" }, { open, v[1], 0, v[3] },
			{ open + 0.09, v[1] * -0.2, 0, v[3] * -0.3, e = "out" }, { open + 0.24, v[1] * 0.08, 0, v[3] * 0.1 }, { open + 0.38, 0, 0, 0 },
		}
	end
	s:clip("idle", {
		length = 6, loop = true,
		waves = { { "Chest", "rx", 1.2, 3 }, { "Hips", "y", 0.05, 1.5 }, { "FlapB", "rx", 3, 3, 0.2 }, { "FlapL", "rz", 3, 3, 0.4 }, { "FlapR", "rz", 3, 3, 0.6 }, { "ArmL", "rx", 2, 3 }, { "ArmR", "rx", 2, 3, 0.3 } },
		keys = {
			-- left, right, a noise: down he goes. One eye over the edge, then up again
			Head = {
				{ 0, 0, 0, 0 }, { 0.6, 0, 32, 0 }, { 1.2, 0, 32, 0 }, { 1.6, 0, -34, 0 }, { 2.2, 0, -34, 0 }, { 2.4, 16, 0, 0, y = 0.2, e = "out" }, { 2.56, 0, 0, 0, y = -2.35, e = "in" },
				{ 3.5, 0, 0, 0, y = -2.35 }, { 3.85, 0, 0, 0, y = -0.72 }, { 4.1, 0, 26, 0, y = -0.72 }, { 4.4, 0, -26, 0, y = -0.72 }, { 4.7, 0, 0, 0, y = -0.72 }, { 5.0, 6, 0, 0, y = 0.14, e = "back" }, { 5.3, 0, 0, 0 },
			},
			FlapF = flap("F", 2.74, 3.55), FlapB = flap("B", 2.68, 3.6), FlapL = flap("L", 2.6, 3.65), FlapR = flap("R", 2.64, 3.7),
			ArmR = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.42, 30, 0, 24, e = "out" }, { 2.6, 0, 0, -6, e = "in" }, { 5, 0, 0, 0 } },
			Hips = { { 0, 0, 0, 0 }, { 2.3, 0, 0, 0 }, { 2.42, 0, 0, 0, y = 0.24, e = "out" }, { 2.58, 0, 0, 0, y = -0.3, e = "in" }, { 3.7, 0, 0, 0, y = -0.16 }, { 5.1, 0, 0, 0 } },
		},
		faces = { { 0, "open" }, { 2.3, "hurt" }, { 5.0, "open" } }, cues = { { 2.62, "knock" }, { 2.74, "knock" } },
	})
	-- a parcel that waddles: corner, corner, corner
	Moves.walk(s, {
		time = 0.72, stride = 34, bob = 0.14, arms = 16, lean = 4, sway = 7, hold = { "ArmL", "ForeL" }, cue = "stomp",
		waves = { { "FlapB", "rx", 14, 0.36 }, { "FlapL", "rz", 14, 0.36, 0.2 }, { "FlapR", "rz", 14, 0.36, 0.5 }, { "FlapF", "rx", 10, 0.36, 0.3 }, { "Head", "y", 0.1, 0.36, 0.4 }, { "ArmL", "rx", 6, 0.72 } },
	})
	-- ducks, shuts himself up, rocks back, and goes off like a parcel down a chute
	s:clip("attack", {
		length = 2.8, hit = 1.2,
		keys = {
			Head = { { 0, 0, 0, 0 }, { 0.2, 18, 0, 0, y = 0.24, e = "out" }, { 0.36, -6, 0, 0, y = -2.35, e = "in" }, { 1.76, 0, 0, 0, y = -2.35 }, { 1.9, 14, 0, 0, y = 0.5, e = "out" }, { 2.06, -8, 0, 12, y = -0.1, e = "in" }, { 2.26, 0, 0, -14 }, { 2.44, 0, 0, 12 }, { 2.6, 0, 0, -6 }, { 2.75, 0, 0, 0 } },
			FlapL = flap("L", 0.42, 1.74), FlapR = flap("R", 0.47, 1.76), FlapB = flap("B", 0.52, 1.72), FlapF = flap("F", 0.58, 1.7),
			Hips = {
				{ 0, 0, 0, 0 }, { 0.2, 6, 0, 0, y = 0.4, e = "out" }, { 0.36, 0, 0, 0, y = 0.3 }, { 0.5, 0, 0, 0, y = -1.96, e = "in" }, { 0.6, 0, 0, 0, y = -1.9 }, { 0.92, 13, 0, 0, y = -1.8, z = 1.3, e = "out" }, { 1.07, 17, 0, 0, y = -1.74, z = 1.6 },
				{ 1.2, -13, 0, 0, y = -1.7, z = -0.5, e = "in" }, { 1.34, -6, 0, 4, y = -1.55 }, { 1.48, -9, 0, -4, y = -1.8 }, { 1.6, -8, 0, 2, y = -1.7 }, { 1.7, -34, 0, 0, y = -1.4, z = -0.5, e = "out" }, { 1.88, 6, 0, 0, y = 0.2, e = "in" }, { 2.02, 0, 0, 0, y = -0.12 }, { 2.2, 0, 0, 0 },
			},
			Chest = { { 0, 0, 0, 0 }, { 0.6, 0, 0, 0 }, { 0.72, 0, 0, 2 }, { 0.79, 0, 0, -2 }, { 0.86, 0, 0, 2.5 }, { 0.93, 0, 0, -2.5 }, { 1.0, 0, 0, 3 }, { 1.07, 0, 0, -3 }, { 1.2, 0, 0, 0 }, { 2.1, 0, 10, 0 }, { 2.35, 0, -10, 0 }, { 2.7, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.5, 0, 0, 0, y = 1.95, e = "in" }, { 1.68, 0, 0, 0, y = 1.95 }, { 1.88, -14, 0, -6, e = "out" }, { 2.2, 0, 0, 0 } },
			LegR = { { 0, 0, 0, 0 }, { 0.34, 0, 0, 0 }, { 0.5, 0, 0, 0, y = 1.95, e = "in" }, { 1.68, 0, 0, 0, y = 1.95 }, { 1.88, 20, 0, 6, e = "out" }, { 2.2, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 0 }, { 0.2, 34, 0, -40, e = "out" }, { 0.6, 40, 0, 20 }, { 1.07, 34, 0, 20 }, { 1.2, 66, 0, 34, e = "in" }, { 1.6, 64, 0, 34 }, { 1.8, 30, 0, -46, e = "out" }, { 2.4, 10, 0, -8 }, { 2.75, 0, 0, 0 } },
			ForeL = { { 0, 0, 0, 0 }, { 0.6, 10, 0, 0 }, { 1.2, -10, 0, 10, e = "in" }, { 1.6, -10, 0, 10 }, { 1.8, 0, 0, 0 } },
			Lid = { { 0, 0, 0, 0 }, { 0.6, -40.2, 3.2, -30.8 }, { 1.07, -40.2, 3.2, -30.8 }, { 1.2, -29.2, 25.9, -46.4 }, { 1.6, -29.2, 25.9, -46.4 }, { 1.84, 0, 0, 0 } },
			ArmR = { { 0, 0, 0, 0 }, { 0.2, 60, 0, 60, e = "out" }, { 0.6, -20, 0, 10 }, { 1.07, -64, 0, 26 }, { 1.2, -30, 0, 34, e = "in" }, { 1.6, -44, 0, 40 }, { 1.8, 80, 0, 46, e = "out" }, { 2.4, 10, 0, 8 }, { 2.75, 0, 0, 0 } },
			ForeR = { { 0, 0, 0, 0 }, { 0.2, 40, 0, 0 }, { 1.07, -20, 0, 0 }, { 1.2, -40, 0, 0 }, { 1.8, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 1.86, "hurt" }, { 2.6, "open" } },
		cues = { { 0.05, "breath" }, { 0.42, "knock" }, { 0.5, "stomp" }, { 0.58, "knock" }, { 1.2, "scrape" }, { 1.68, "crash" }, { 1.9, "stomp" } },
	})
	local flutter = function(name: string): { any }
		local v = SHUT[name]
		return { { 0, 0, 0, 0 }, { 0.08, v[1] * 0.2, 0, v[3] * 0.28, e = "out" }, { 0.2, v[1] * -0.1, 0, v[3] * -0.16 }, { 0.36, 0, 0, 0 } }
	end
	Moves.hits(s, {
		low = 1.7, heavy = true, fall = "back",
		hurt = { FlapB = flutter("B"), FlapL = flutter("L"), FlapR = flutter("R"), FlapF = flutter("F"), Head = { { 0, 0, 0, 0 }, { 0.08, 20, 0, 0, y = -0.6, e = "out" }, { 0.36, 0, 0, 0 } } },
		launch = { FlapB = flap("B", 0.2, 0.62), FlapL = flap("L", 0.16, 0.6), FlapR = flap("R", 0.18, 0.64), FlapF = flap("F", 0.24, 0.58), Head = { { 0, 0, 0, 0 }, { 0.1, 0, 0, 0, y = -2.3, e = "in" }, { 0.64, 0, 0, 0, y = -2.3 }, { 0.78, 0, 0, 0, y = 0.3, e = "out" }, { 1, 0, 0, 0 } } },
		-- gives up, closes the parcel and tips over
		down = {
			Head = { { 0, 0, 0, 0 }, { 0.14, 20, 0, 0, y = 0.2, e = "out" }, { 0.3, 0, 0, 0, y = -2.35, e = "in" } },
			FlapB = { { 0, 0, 0, 0 }, { 0.42, -100, 0, 0, e = "in" } }, FlapF = { { 0, 0, 0, 0 }, { 0.36, 0, 0, 0 }, { 0.5, 202, 0, 0, e = "in" } }, FlapL = { { 0, 0, 0, 0 }, { 0.34, 0, 0, -150, e = "in" } }, FlapR = { { 0, 0, 0, 0 }, { 0.38, 0, 0, 136, e = "in" } },
		},
	})
	-- delivered from very high up
	s:clip("spawn", {
		length = 1.3, fade = 0,
		keys = {
			Root = { { 0, 0, 0, 0, y = 24 }, { 0.42, 0, 0, 0, e = "fall" }, { 0.56, 0, 0, 0, y = 1.5, e = "out" }, { 0.7, 0, 0, 0, e = "in" } },
			Hips = { { 0, 24, 40, 14, y = -1.9 }, { 0.42, 0, 0, 0, y = -1.96, e = "in" }, { 0.56, 5, 10, 0, y = -1.9 }, { 0.7, 0, 0, 0, y = -1.96 }, { 0.82, 0, 0, 0, y = -1.96 }, { 0.98, 0, 0, 0, y = 0.24, e = "out" }, { 1.12, 0, 0, 0, y = -0.08, e = "in" }, { 1.25, 0, 0, 0 } },
			LegL = { { 0, 0, 0, 0, y = 1.95 }, { 0.82, 0, 0, 0, y = 1.95 }, { 0.96, 0, 0, 0, e = "out" } }, LegR = { { 0, 0, 0, 0, y = 1.95 }, { 0.82, 0, 0, 0, y = 1.95 }, { 0.96, 0, 0, 0, e = "out" } },
			Head = { { 0, 0, 0, 0, y = -2.35 }, { 0.84, 0, 0, 0, y = -2.35 }, { 1.0, 12, 0, 0, y = 0.4, e = "out" }, { 1.2, 0, 0, 0 } },
			FlapB = { { 0, -100, 0, 0 }, { 0.76, -100, 0, 0 }, { 0.86, 20, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } }, FlapF = { { 0, 202, 0, 0 }, { 0.74, 202, 0, 0 }, { 0.86, -30, 0, 0, e = "out" }, { 1.1, 0, 0, 0 } },
			FlapL = { { 0, 0, 0, -150 }, { 0.78, 0, 0, -150 }, { 0.88, 0, 0, 30, e = "out" }, { 1.1, 0, 0, 0 } }, FlapR = { { 0, 0, 0, 136 }, { 0.8, 0, 0, 136 }, { 0.9, 0, 0, -30, e = "out" }, { 1.1, 0, 0, 0 } },
			ArmL = { { 0, 0, 0, 14 }, { 0.8, 0, 0, 14 }, { 0.98, 70, 0, -60, e = "out" }, { 1.25, 0, 0, 0 } }, ArmR = { { 0, 0, 0, -14 }, { 0.8, 0, 0, -14 }, { 0.98, 70, 0, 60, e = "out" }, { 1.25, 0, 0, 0 } },
		},
		faces = { { 0, "hurt" }, { 1.1, "open" } }, cues = { { 0.42, "crash" }, { 0.7, "knock" }, { 0.98, "stomp" } },
	})
	-- hops up and down in his box, flaps clapping
	s:clip("cheer", {
		length = 0.8, loop = true,
		keys = {
			Hips = { { 0, 0, 0, 0, y = -0.2 }, { 0.2, 0, 0, 4, y = 0.7, e = "out" }, { 0.4, 0, 0, 0, y = -0.2, e = "in" }, { 0.6, 0, 0, -4, y = 0.7, e = "out" }, { 0.8, 0, 0, 0, y = -0.2, e = "in" } },
			Head = { { 0, 0, 0, 0, y = -0.5 }, { 0.22, 12, 0, 6, y = 0.3, e = "out" }, { 0.4, 0, 0, 0, y = -0.5 }, { 0.62, 12, 0, -6, y = 0.3, e = "out" }, { 0.8, 0, 0, 0, y = -0.5 } },
			ArmL = { { 0, 40, 0, -20 }, { 0.2, 120, 0, -34, e = "out" }, { 0.4, 40, 0, -20 }, { 0.6, 120, 0, -34, e = "out" } }, ArmR = { { 0, 40, 0, 20 }, { 0.2, 150, 0, 24, e = "out" }, { 0.4, 40, 0, 20 }, { 0.6, 150, 0, 24, e = "out" } },
			LegL = { { 0, 0, 0, 0 }, { 0.2, 20, 0, -8 }, { 0.4, 0, 0, 0 }, { 0.6, -10, 0, -8 } }, LegR = { { 0, 0, 0, 0 }, { 0.2, -10, 0, 8 }, { 0.4, 0, 0, 0 }, { 0.6, 20, 0, 8 } },
		},
		waves = { { "FlapB", "rx", 30, 0.4 }, { "FlapL", "rz", 26, 0.4 }, { "FlapR", "rz", 26, 0.4, 0.5 }, { "FlapF", "rx", 24, 0.4, 0.25 } },
		faces = { { 0, "happy" } }, cues = { { 0.4, "stomp" }, { 0.79, "stomp" } },
	})
	Moves.settle(s)

	-- ───── aura: scraps of unread letters turn slowly round him, some still glowing at the edge ─────
	s:aura(function(d, t, c)
		local n = if c.low then 5 else 10
		for i = 1, n do
			local a = i * 2.4 + t * 0.35
			local r = 2.5 + 0.5 * math.sin(i * 1.7)
			local y = 0.6 + (i * 0.71) % 1 * 5 + math.sin(t * 1.4 + i * 1.3) * 0.35
			local cf = c.root * CFrame.new(math.cos(a) * r, y, math.sin(a) * r) * CFrame.Angles(t * 0.8 + i, t * 0.5, i)
			d:box(cf, Vector3.new(0.42, 0.03, 0.3), PAPER, 0.92 * c.power, "smooth")
			if i % 3 == 0 then
				d:box(cf * CFrame.new(0.2, 0, 0), Vector3.new(0.05, 0.05, 0.32), GOLD, 0.9 * c.power)
			end
		end
		d:ring(c.root * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, t * 0.4, 0), 2.6, 0.12, GOLD, 0.6 * c.power, 300)
	end)
end
