--!strict
-- Weathervane Rook: a walking castle tower with battlements for a collar. A bronze arrow turns on his helm and he trusts it more than his eyes.
-- Habit: the arrow swings round, he looks where it points, and his whole body follows.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parent.Knights.Parts.moves)
local Human = require(script.Parent.Parent.Knights.Parts.human)
local Ease = Kit.Ease

local AIR, PALE = Color3.fromHex("5FB89C"), Color3.fromHex("A9D8CA")

return function(s: Kit.Builder)
	s:palette({
		skin = "B99C88", shade = "6B5048", stone = "A6A5AD", stoneDeep = "706E80", teal = "24555A", tealDeep = "16363D", bronze = "8F6638", bronzePale = "C99A4A",
		green = "4E8F7E", iron = "3E3D4B", hair = "CFCBC4", glow = "9FF5DC", ink = "17131C", leather = "3B2C2A",
	})
	s.info.height, s.info.radius = 11, 2.8

	s:bone("Hips", "Root", { 0, 4.75, 0 })
	s:bone("Chest", "Hips", { 0, 1.2, 0 })
	s:bone("Neck", "Chest", { 0, 2.3, 0 })
	s:bone("Head", "Neck", { 0, 0.2, -0.1 })

	-- the tower: a stone drum that narrows to the waist, bronze bands, lit arrow slits
	s:cyl("Hips", 1.6, 1.0, { 0, 0.1, 0 }, "tealDeep")
	s:cone("Chest", 1.16, 3.3, { 0, 1.06, 0 }, "stone", { mat = "stone", rot = { 180, 0, 0 } })
	s:cyl("Chest", 2.32, 0.9, { 0, 1.42, 0 }, "stone", { mat = "stone" })
	s:cyl("Chest", 2.44, 0.18, { 0, 1.0, 0 }, "bronze", { mat = "metal" })
	s:cyl("Chest", 1.62, 0.16, { 0, -0.2, 0 }, "bronze", { mat = "metal" })
	s:cyl("Hips", 1.76, 0.4, { 0, 0.62, 0 }, "leather")
	s:ball("Hips", { 0.6, 0.6, 0.3 }, { 0, 0.62, -0.84 }, "bronzePale", { mat = "metal" })
	for i, x in { 0, -0.52, 0.52 } do
		s:box("Chest", { 0.16, if i == 1 then 1.0 else 0.72, 0.16 }, { x, 0.62 + math.abs(x) * 0.2, -0.98 + math.abs(x) * 0.36 }, "glow", { mat = "neon", rot = { -14, x * -46, 0 }, d = if i == 1 then 1 else 2 })
	end
	for i = 1, 6 do
		local r = math.rad(i * 60 + 12)
		s:box("Chest", { 0.62, 0.3, 0.12 }, { math.sin(r) * 1.13, 1.28 + (i % 2) * 0.36, -math.cos(r) * 1.13 }, "stoneDeep", { rot = { 0, -math.deg(r), 0 }, d = 3, mat = "stone" })
	end
	-- battlements round the neck
	s:cyl("Chest", 2.86, 0.44, { 0, 2.06, 0 }, "stone", { mat = "stone" })
	s:cyl("Chest", 2.94, 0.12, { 0, 1.86, 0 }, "bronze", { mat = "metal" })
	s:cyl("Chest", 2.3, 0.08, { 0, 2.28, 0 }, "ink", { d = 2 })
	for i = 0, 7 do
		local r = math.rad(i * 45 + 22.5)
		s:box("Chest", { 0.62, 0.62, 0.3 }, { math.sin(r) * 1.27, 2.52, -math.cos(r) * 1.27 }, "stone", { mat = "stone", rot = { 0, -math.deg(r), 0 }, d = if i % 2 == 0 then 1 else 2 })
	end

	-- two flag poles behind the battlements
	s:mirror(function(side, L)
		s:bone("Pole" .. L, "Chest", { side * 1.0, 2.3, 0.86 }, { -8, 0, side * -14 })
		s:cyl("Pole" .. L, 0.13, 3.2, { 0, 1.6, 0 }, "bronze", { mat = "metal" })
		s:cone("Pole" .. L, 0.14, 0.5, { 0, 3.16, 0 }, "bronzePale", { mat = "metal", d = 2 })
		local flag = s:chain("Flag" .. L, "Pole" .. L, 3, { 0, 2.7, 0.06 }, { 0, -0.96, 0 }, { -58, side * 24, 0 })
		s:box(flag[1], { 0.08, 1.04, 0.86 }, { 0, -0.48, 0.1 }, "teal")
		s:box(flag[2], { 0.08, 1.04, 0.64 }, { 0, -0.48, 0.1 }, "teal")
		s:tri(flag[3], { 0, 0.04, -0.2 }, { 0, 0.04, 0.4 }, { 0, -1.2, 0.1 }, 0.08, "teal")
		s:sway(flag, { stiff = 30, damp = 4, lift = 50, wind = 14 })
	end)

	-- plates over the hips, long torn cloth in front
	for i, a in { 46, -46, 104, -104, 180 } do
		local r = math.rad(a)
		s:box("Hips", { 1.02, 1.5, 0.2 }, { math.sin(r) * 0.98, -0.42, -math.cos(r) * 0.92 }, if i % 2 == 0 then "stone" else "stoneDeep", { mat = "stone", rot = { 11, -a, 0 }, d = if i > 3 then 2 else 1 })
		s:box("Hips", { 1.06, 0.13, 0.26 }, { math.sin(r) * 1.12, -1.12, -math.cos(r) * 1.06 }, "bronze", { mat = "metal", rot = { 11, -a, 0 }, d = 2 })
	end
	local front = s:chain("Tab", "Hips", 3, { 0, 0.4, -0.94 }, { 0, -1.16, 0 }, { 5, 0, 0 })
	s:box(front[1], { 0.96, 1.24, 0.1 }, { 0, -0.56, 0 }, "teal")
	s:box(front[2], { 0.9, 1.24, 0.1 }, { 0, -0.56, 0 }, "teal")
	s:tri(front[3], { -0.45, 0.06, 0 }, { 0.12, 0.06, 0 }, { -0.3, -1.3, 0 }, 0.1, "teal")
	s:tri(front[3], { -0.1, 0.06, 0 }, { 0.45, 0.06, 0 }, { 0.26, -0.86, 0 }, 0.1, "teal", { d = 2 })
	-- the arrow sign on the cloth
	s:tri(front[1], { -0.3, -0.3, -0.07 }, { 0.3, -0.3, -0.07 }, { 0, 0.16, -0.07 }, 0.06, "bronzePale", { d = 2, shadow = false })
	s:box(front[1], { 0.12, 0.72, 0.06 }, { 0, -0.62, -0.07 }, "bronzePale", { d = 2, shadow = false })
	s:sway(front, { stiff = 50, damp = 7, lift = 40, wind = 5 })

	s:mirror(function(side, L)
		-- shoulders: two small turrets, each with a pennant
		s:bone("Arm" .. L, "Chest", { side * 1.62, 1.62, 0 }, { 0, 0, side * 11 })
		s:cyl("Arm" .. L, 1.36, 1.0, { side * 0.12, 0.1, 0 }, "stone", { mat = "stone" })
		s:cyl("Arm" .. L, 1.46, 0.13, { side * 0.12, -0.36, 0 }, "bronze", { mat = "metal" })
		s:cone("Arm" .. L, 0.66, 0.8, { side * 0.12, -0.4, 0 }, "stoneDeep", { mat = "stone", rot = { 180, 0, 0 }, d = 2 })
		for i = 0, 4 do
			local r = math.rad(i * 72 + 36)
			s:box("Arm" .. L, { 0.4, 0.4, 0.2 }, { side * 0.12 + math.sin(r) * 0.57, 0.78, -math.cos(r) * 0.57 }, "stone", { mat = "stone", rot = { 0, -math.deg(r), 0 }, d = if i < 3 then 1 else 2 })
		end
		s:tube("Arm" .. L, { { 0, -0.3, 0 }, { side * 0.06, -1.72, 0 } }, 0.62, 0.5, "tealDeep")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.06, -1.72, 0 }, { 20, 0, 0 })
		s:ball("Fore" .. L, { 0.62, 0.62, 0.62 }, { 0, 0, 0 }, "green", { mat = "metal" })
		s:cone("Fore" .. L, 0.17, 0.5, { 0, 0.0, 0.22 }, "bronzePale", { mat = "metal", rot = { 70, 0, 0 }, d = 2 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -1.4, 0 } }, 0.46, 0.42, "tealDeep")
		s:cone("Fore" .. L, 0.42, 1.5, { 0, -1.24, 0 }, "green", { mat = "metal" })
		s:cyl("Fore" .. L, 0.88, 0.1, { 0, -1.24, 0 }, "bronzePale", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.62, 0 })
		s:ball("Hand" .. L, { 0.52, 0.6, 0.56 }, { 0, 0, 0 }, "iron", { mat = "metal" })
		s:ball("Hand" .. L, { 0.2, 0.4, 0.2 }, { side * -0.24, 0.04, -0.14 }, "iron", { mat = "metal", rot = { 20, 0, side * 30 }, d = 2 })

		-- long legs in green bronze
		s:bone("Leg" .. L, "Hips", { side * 0.56, -0.1, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -2.05, 0 } }, 0.86, 0.6, "tealDeep")
		s:bone("Shin" .. L, "Leg" .. L, { 0, -2.05, 0 })
		s:ball("Shin" .. L, { 0.7, 0.76, 0.64 }, { 0, 0.02, -0.1 }, "green", { mat = "metal" })
		s:cone("Shin" .. L, 0.2, 0.5, { 0, 0.16, -0.3 }, "bronzePale", { mat = "metal", rot = { -60, 0, 0 }, d = 2 })
		s:tube("Shin" .. L, { { 0, 0, 0 }, { 0, -1.98, 0.04 } }, 0.62, 0.42, "green", { mat = "metal" })
		s:box("Shin" .. L, { 0.12, 1.5, 0.14 }, { 0, -0.96, -0.27 }, "bronzePale", { mat = "metal", rot = { 3, 0, 0 }, d = 2 })
		s:bone("Foot" .. L, "Shin" .. L, { 0, -2.12, 0 })
		s:ball("Foot" .. L, { 0.62, 0.66, 0.72 }, { 0, -0.02, 0.04 }, "iron", { mat = "metal" })
		s:wedge("Foot" .. L, { 0.6, 0.46, 1.3 }, { 0, -0.22, -0.74 }, "iron", { mat = "metal" })
		s:cone("Foot" .. L, 0.14, 0.5, { 0, -0.28, -1.3 }, "bronzePale", { mat = "metal", rot = { -84, 0, 0 }, d = 2 })
	end)

	-- a long cloak in three strips
	for i = -1, 1 do
		local name = if i == 0 then "CloakM" elseif i < 0 then "CloakL" else "CloakR"
		local strip = s:chain(name, "Chest", 4, { i * 0.78, 1.7, 1.14 - math.abs(i) * 0.24 }, { 0, -1.7, 0 }, { -8, i * 16, 0 })
		for k = 1, 3 do
			s:box(strip[k], { 0.98 + k * 0.1, 1.84, 0.12 }, { 0, -0.84, 0 }, if i == 0 then "tealDeep" else "teal")
		end
		s:tri(strip[4], { -0.68, 0.06, 0 }, { 0.68, 0.06, 0 }, { i * 0.3 + 0.1, -1.5 + math.abs(i) * 0.4, 0 }, 0.12, if i == 0 then "tealDeep" else "teal")
		s:sway(strip, { stiff = 24, damp = 5, lift = 50, wind = 7 })
	end

	-- head: a gaunt grey face in the shadow of a pointed helm
	s:cyl("Neck", 0.66, 0.9, { 0, 0.02, 0 }, "shade", { d = 2 })
	Human.head(s, 1.56, { skin = "skin", shade = "shade", eye = "glow", brow = "hair", jaw = 0.9, tilt = 12, open = 1, lit = true })
	s:ball("Head", { 1.3, 1.4, 0.9 }, { 0, 0.62, 0.34 }, "hair", { d = 2 })
	s:mirror(function(side)
		s:tri("Head", { side * 0.44, 1.02, -0.4 }, { side * 0.7, 1.02, -0.1 }, { side * 0.6, -0.36, -0.36 }, 0.1, "hair", { line = false })
		s:tri("Head", { side * 0.5, 0.9, 0.2 }, { side * 0.62, 0.9, 0.6 }, { side * 0.74, -0.5, 0.6 }, 0.1, "hair", { d = 2, line = false })
		s:box("Head", { 0.12, 0.8, 0.6 }, { side * 0.74, 0.98, 0.1 }, "green", { mat = "metal", rot = { 8, side * 8, 0 }, d = 2 })
	end)
	s:tri("Head", { -0.16, 0.06, -0.58 }, { 0.16, 0.06, -0.58 }, { 0, -0.56, -0.56 }, 0.14, "hair")
	s:ball("Head", { 1.54, 1.1, 1.66 }, { 0, 1.28, 0.08 }, "green", { mat = "metal" })
	s:cyl("Head", 1.7, 0.16, { 0, 1.14, 0.08 }, "bronzePale", { mat = "metal", rot = { 3, 0, 0 } })
	s:cone("Head", 0.62, 1.1, { 0, 1.52, 0.08 }, "green", { mat = "metal" })
	s:tri("Head", { -0.22, 1.16, -0.78 }, { 0.22, 1.16, -0.78 }, { 0, 0.72, -0.86 }, 0.1, "bronzePale", { mat = "metal" })
	-- the vane: arrow in front, feathers behind, a ring with four rods below it
	s:cyl("Head", 0.12, 0.9, { 0, 2.7, 0.08 }, "bronze", { mat = "metal" })
	for i = 0, 3 do
		local r = math.rad(i * 90 + 45)
		s:box("Head", { 0.07, 0.07, 0.86 }, { math.sin(r) * 0.44, 2.56, 0.08 - math.cos(r) * 0.44 }, "bronze", { mat = "metal", rot = { 0, -math.deg(r), 0 }, d = 2 })
		s:ball("Head", { 0.18, 0.18, 0.18 }, { math.sin(r) * 0.88, 2.56, 0.08 - math.cos(r) * 0.88 }, "bronzePale", { mat = "metal", d = 2 })
	end
	s:bone("Vane", "Head", { 0, 3.0, 0.08 })
	s:cyl("Vane", 0.15, 3.0, { 0, 0, 0 }, "bronzePale", { mat = "metal", rot = { 90, 0, 0 } })
	s:tri("Vane", { -0.62, 0, -1.3 }, { 0.62, 0, -1.3 }, { 0, 0, -2.7 }, 0.14, "bronzePale", { mat = "metal" })
	s:tri("Vane", { 0, -0.5, -1.3 }, { 0, 0.5, -1.3 }, { 0, 0, -2.6 }, 0.12, "bronze", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Vane", { 0, 0, 0.7 }, { 0, 0, 1.5 }, { side * 0.66, 0, 1.9 }, 0.09, "teal")
		s:tri("Vane", { 0, 0, 1.1 }, { 0, 0, 1.7 }, { 0, side * 0.6, 2.0 }, 0.09, "teal", { d = 2 })
	end)
	s:ball("Vane", { 0.36, 0.36, 0.36 }, { 0, 0, 0 }, "glow", { mat = "neon" })
	s:mask("Head", { 1.34, 1.6, 0.86 }, { 0, 0.78, -0.4 }, { glow = "glow", drop = 0 })

	-- his spear is an arrow made for a siege bow
	s:bone("Spear", "HandR", { 0, 0, 0 })
	s:cyl("Spear", 0.26, 8.4, { 0, 0.5, 0 }, "leather")
	s:cyl("Spear", 0.38, 0.9, { 0, 0, 0 }, "teal", { d = 2 })
	s:cyl("Spear", 0.5, 0.24, { 0, 4.5, 0 }, "bronzePale", { mat = "metal" })
	s:tri("Spear", { -0.86, 4.7, 0 }, { 0.86, 4.7, 0 }, { 0, 7.1, 0 }, 0.2, "stoneDeep", { mat = "metal" })
	s:tri("Spear", { 0, 4.7, -0.5 }, { 0, 4.7, 0.5 }, { 0, 6.8, 0 }, 0.16, "bronzePale", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Spear", { side * 0.86, 4.7, 0 }, { side * 0.1, 4.7, 0 }, { side * 1.02, 4.0, 0 }, 0.2, "stoneDeep", { mat = "metal" })
		s:tri("Spear", { 0, -2.4, 0 }, { 0, -3.6, 0 }, { side * 0.8, -4.2, 0 }, 0.12, "teal")
		s:tri("Spear", { 0, -2.4, 0 }, { 0, -3.6, 0 }, { 0, -4.2, side * 0.8 }, 0.12, "teal", { d = 2 })
	end)
	s:box("Spear", { 0.1, 1.4, 0.24 }, { 0, 5.5, 0 }, "glow", { mat = "neon" })
	s:trail("Spear", { 0, 3.6, 0 }, { 0, 7.1, 0 }, "A9D8CA")
	s:socket("Hand", "Spear", { 0, 6.6, 0 })
	s:socket("Vane", "Vane", { 0, 0, -2.6 })
	s:socket("Mouth", "Head", { 0, 0.34, -0.8 })
	s:socket("Top", "Head", { 0, 3.4, 0 })

	-- ───── clips ─────
	local J = Moves.join
	local HOLD = { Spear = { 0, 0, 0 } }
	local stance = { Hips = { 0, -14, 0, 0, -0.1 }, Chest = { 0, 0, 0 }, Head = { 0, 14, 0 }, LegL = { 8, 0, -7 }, LegR = { -8, 0, 7 }, ShinL = { -6, 0, 0 }, ShinR = { -6, 0, 0 }, R = { 2.5, 5.2, -1.3 }, L = { -2.3, 4.6, -0.9 } }
	local function pose(change: any): any
		return J(stance, change)
	end
	-- the arrow on the helm; every clip says how it turns. `length`: full turns are taken off just before the clip ends
	local function vane(keys: { any }, length: number?): any
		if length then
			table.insert(keys, { length - 0.01, 0, 0, 0, e = "hold" })
		end
		return { Vane = keys }
	end
	s:clip("idle", {
		length = 7, loop = true,
		waves = { { "Hips", "y", 0.07, 3.5 }, { "Chest", "rx", 1.3, 3.5, 0.2 }, { "Vane", "ry", 5, 0.7 }, { "ArmL", "rz", 2, 3.5, 0.1 } },
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 1.6, pose({}) }, { 2, pose({ Head = { 10, 60, 0 } }), "back" }, { 2.5, pose({ Head = { 6, 62, 0 } }) }, { 3.1, pose({ Root = { 0, 58, 0 }, Hips = { 0, 4, 0, 0, -0.1 }, Head = { 0, 0, 0 }, LegL = { 20, 0, -7 }, L = { -2.4, 5.2, -1.6 } }) },
			{ 4.2, pose({ Root = { 0, 58, 0 }, Head = { 0, 4, 0 }, L = { -1.2, 6.6, -2.8 } }) }, { 4.5, pose({ Root = { 0, 58, 0 }, Head = { 4, -58, 6 } }), "back" }, { 5, pose({ Root = { 0, 58, 0 }, Head = { 4, -58, 0 } }) }, { 5.7, pose({ Root = { 0, 0, 0 }, LegR = { 14, 0, 7 } }) }, { 6.4, pose({}) },
		}, HOLD), vane({ { 0, 0, 0, 0 }, { 1.2, 0, 0, 0 }, { 1.75, 0, 86, 0, e = "back" }, { 2.6, 0, 74, 0 }, { 3.1, 0, 16, 0 }, { 4.1, 0, 0, 0 }, { 4.35, 0, -70, 0, e = "back" }, { 5.1, 0, -60, 0 }, { 5.7, 0, 0, 0, e = "back" } })),
		faces = { { 0, "open" }, { 1.9, "blink" }, { 2, "open" }, { 4.4, "blink" }, { 4.52, "open" } }, cues = { { 1.3, "creak" }, { 4.14, "creak" }, { 3.1, "step" }, { 5.7, "step" } },
	})
	-- long, stiff strides like a tower that learned to walk; the arrow leads
	Moves.walk(s, {
		time = 1.02, stride = 30, bob = 0.16, arms = 16, lean = 5, sway = 4,
		keys = J(Moves.act(s, { { 0, { R = { 2.4, 5.6, -1.7 } } } }, { Spear = { -14, 0, -6 } }), {
			Hips = { { 0, 0, 0, 0, y = -0.2 } },
			ShinL = { { 0, -6, 0, 0 }, { 0.26, -4, 0, 0 }, { 0.51, -16, 0, 0 }, { 0.77, -62, 0, 0 } }, ShinR = { { 0, -16, 0, 0 }, { 0.26, -62, 0, 0 }, { 0.51, -6, 0, 0 }, { 0.77, -4, 0, 0 } },
		}),
		waves = { { "Vane", "ry", 14, 1.02 } },
	})

	-- He Points: the arrow spins, stops, and the spear goes where it points; then the same again from the other side
	local aimed = { Hips = { 6, -58, 0, 0, -0.5, 0.5 }, Chest = { 4, -28, 0 }, Head = { -4, 80, 0 }, LegL = { 40, 0, -10 }, ShinL = { -30, 0, 0 }, LegR = { -22, 0, 14 }, ShinR = { -20, 0, 0 }, R = { 2.3, 7.3, 1.8 }, L = { -1.2, 6.9, -2.9 }, hold = { Spear = { -92, 0, 0 } } }
	local thrust = { Hips = { -14, 40, 0, 0, -0.95, -1.5 }, Chest = { -8, 28, 0 }, Head = { 14, -62, 0 }, LegL = { 62, 0, -8 }, ShinL = { -52, 0, 0 }, LegR = { -40, 0, 10 }, ShinR = { -12, 0, 0 }, FootR = { 30, 0, 0 }, R = { 0.6, 6.0, -4.7 }, L = { -2.8, 5.0, 1.0 }, hold = { Spear = { -91, 0, 0 } } }
	local aimedAgain = J(aimed, { Hips = { 8, -78, 0, 0, -0.6, 0.5 }, Head = { -4, 98, 0 }, R = { 2.2, 7.7, 2.1 } })
	s:clip("attack1", {
		length = 3.2, hit = 1.15,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.26, pose({ Head = { 20, 0, 0 }, Hips = { 4, -10, 0, 0, -0.06 } }) }, { 0.5, pose({ Head = { -6, 14, 0 } }), "in" }, { 0.8, aimed, "back" }, { 1.0, J(aimed, { Hips = { 8, -66, 0, 0, -0.56, 0.66 }, Head = { -4, 88, 0 }, R = { 2.3, 7.4, 2.1 } }) },
			{ 1.15, thrust, "in" }, { 1.23, J(thrust, { Hips = { -16, 46, 0, 0, -1.05, -1.7 }, R = { 0.5, 5.9, -5 } }), "out" }, { 1.5, aimedAgain, "out" }, { 1.6, aimedAgain },
			{ 1.7, thrust, "in" }, { 1.78, J(thrust, { Hips = { -16, 46, 0, 0, -1.05, -1.7 }, R = { 0.5, 5.9, -5 } }), "out" }, { 2.03, J(aimedAgain, { Hips = { 10, -84, 0, 0, -0.7, 0.7 } }), "out" }, { 2.15, J(aimedAgain, { Hips = { 12, -88, 0, 0, -0.76, 0.9 } }) },
			{ 2.25, thrust, "in" }, { 2.35, J(thrust, { Hips = { -20, 52, 0, 0, -1.16, -1.9 }, R = { 0.4, 5.7, -5.2 } }), "out" }, { 2.7, J(thrust, { Hips = { -16, 46, 0, 0, -1.05, -1.7 } }) }, { 3.1, pose({}), "back" },
		}, HOLD), vane({ { 0, 0, 0, 0, e = "lin" }, { 0.1, 0, 40, 0, e = "lin" }, { 0.48, 0, 900, 0, e = "lin" }, { 0.64, 0, 1080, 0, e = "back" }, { 1.25, 0, 1080, 0 }, { 1.45, 0, 1440, 0, e = "back" }, { 1.8, 0, 1440, 0 }, { 2, 0, 1800, 0, e = "back" } }, 3.2)),
		faces = { { 0, "angry" }, { 2.8, "open" } }, cues = { { 0.12, "creak" }, { 0.64, "clank" }, { 1.07, "whoosh" }, { 1.62, "whoosh" }, { 2.17, "whoosh" } },
	})

	-- Hard Gust: turns the spear in front of him until it hums, then pushes the whole wind out
	local function propel(turn: number, low: number): any
		return { Hips = { 4, 0, 0, 0, -0.3 - low }, Chest = { 4, 0, 0 }, Head = { 4, 0, 0 }, LegL = { 24, 0, -14 }, ShinL = { -30, 0, 0 }, LegR = { 10, 0, 14 }, ShinR = { -30, 0, 0 }, R = { 0.5, 6.8, -2.7 }, L = { -0.4, 6.8, -2.6 }, hold = { Spear = { 0, 0, turn } } }
	end
	local push = { Hips = { -18, 0, 0, 0, -0.9, -1.2 }, Chest = { -14, 0, 0 }, Head = { 26, 0, 0 }, LegL = { 60, 0, -12 }, ShinL = { -56, 0, 0 }, LegR = { -30, 0, 12 }, ShinR = { -16, 0, 0 }, FootR = { 26, 0, 0 }, R = { 1.1, 6.1, -4.6 }, L = { -1.1, 6.1, -4.6 }, hold = { Spear = { 0, 0, 90 } } }
	s:clip("attack2", {
		length = 2.2, hit = 1,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.2, propel(0, 0), "out" }, { 0.4, propel(400, 0.1), "in" }, { 0.72, propel(1530, 0.25), "lin" }, { 0.73, propel(90, 0.25), "hold" },
			{ 0.87, J(propel(90, 0.3), { Hips = { 18, 0, 0, 0, -0.5, 1 }, Chest = { 16, 0, 0 }, Head = { -26, 0, 0 }, R = { 1.1, 6.9, -0.9 }, L = { -1.1, 6.9, -0.9 } }), "out" }, { 1, push, "in" }, { 1.1, J(push, { Hips = { -22, 0, 0, 0, -1, -1.5 } }), "out" }, { 1.6, J(push, { Hips = { -16, 0, 0, 0, -0.86, -1.1 } }) }, { 2.1, pose({}), "back" },
		}, HOLD), vane({ { 0, 0, 0, 0 }, { 0.87, 0, 0, 0 }, { 1.1, 0, 22, 0, e = "out" }, { 1.3, 0, -16, 0 }, { 1.5, 0, 9, 0 }, { 1.8, 0, 0, 0 } })),
		faces = { { 0, "angry" }, { 1.8, "open" } }, cues = { { 0.36, "whoosh" }, { 0.56, "whoosh" }, { 0.7, "whoosh" } },
	})

	-- Full Spin: winds himself up to the right as far as a tower can, then goes all the way round
	local function out(turn: number, tip: number): any
		return { Root = { 0, turn, 0 }, Hips = { -4, 0, tip, 0, -0.7 }, Chest = { -4, 24, -tip }, Head = { 6, -24, 0 }, LegL = { 26, 0, -16 }, ShinL = { -40, 0, 0 }, LegR = { 0, 0, 22 }, ShinR = { -18, 0, 0 }, R = { 0.5, 6, -4.5 }, L = { -3.6, 7.4, 0.6 }, hold = { Spear = { -90, turn, 0 } } }
	end
	s:clip("attack3", {
		length = 3.7, hit = 1.1,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.35, pose({ Root = { 0, -60, 0 }, Hips = { 6, -30, 0, 0, -0.4 }, Head = { 0, 60, 0 }, R = { 2.8, 6.4, 0 }, hold = { Spear = { -50, -90, 0 } } }), "out" }, { 0.75, J(out(-140, -6), { Head = { 6, 60, 0 } }) }, { 0.97, J(out(-196, -10), { Hips = { 2, -16, -10, 0, -0.5 }, Head = { 6, 70, 0 } }) },
			{ 1.1, out(-180, 0), "in" }, { 1.5, out(-90, 9), "lin" }, { 1.9, out(0, 9), "lin" }, { 2.3, out(90, 9), "lin" }, { 2.7, out(180, 6), "lin" },
			-- the tower stops, the arrow does not
			{ 2.94, J(out(268, -8), { Hips = { 8, 0, -8, 0, -0.3 } }), "out" }, { 3.2, J(pose({}), { Root = { 0, 340, 0 }, Hips = { 4, 0, 5, 0, -0.1 }, LegR = { 16, 0, 7 }, hold = { Spear = { 0, 0, 0 } } }) }, { 3.4, J(pose({}), { Root = { 0, 360, 0 }, Hips = { 0, -14, -4, 0, -0.1 } }) }, { 3.69, J(pose({}), { Root = { 0, 360, 0 } }) }, { 3.7, pose({}), "hold" },
		}, HOLD), vane({ { 0, 0, 0, 0, e = "lin" }, { 1.1, 0, -360, 0, e = "in" }, { 2.7, 0, -2520, 0, e = "lin" }, { 3.6, 0, -3240, 0, e = "out" } }, 3.7)),
		faces = { { 0, "angry" }, { 2.8, "hurt" }, { 3.4, "blink" }, { 3.55, "open" } }, cues = { { 0.4, "creak" }, { 1.1, "whoosh" }, { 1.5, "whoosh" }, { 1.9, "whoosh" }, { 2.3, "whoosh" }, { 2.7, "whoosh" }, { 3.4, "step" } },
	})

	-- Wind Rose: stamps the spear into the floor and turns on it like a clockwork, a quarter with every stamp
	local function rise(turn: number, high: number): any
		return { Root = { 0, turn, 0, 0, high, 0 }, Hips = { 8, 0, 0, 0, 0.1 }, Chest = { 12, 0, 0 }, Head = { 6, 0, 0 }, LegL = { 14, 0, -10 }, ShinL = { -40, 0, 0 }, LegR = { 4, 0, 10 }, ShinR = { -30, 0, 0 }, R = { 1.2, 9.2, -2 }, L = { -0.6, 8.4, -2.4 }, hold = { Spear = { 0, turn, 0 } } }
	end
	local function stamp(turn: number, low: number): any
		return { Root = { 0, turn, 0 }, Hips = { -8, 0, 0, 0, -1 - low }, Chest = { -16, 0, 0 }, Head = { 20, 0, 0 }, LegL = { 40, 0, -20 }, ShinL = { -62, 0, 0 }, LegR = { 34, 0, 20 }, ShinR = { -58, 0, 0 }, R = { 0.9, 5.6 - low, -2.6 }, L = { -0.6, 6.6 - low, -2.8 }, hold = { Spear = { 0, turn, 0 } } }
	end
	local rose: { any } = { { 0, pose({}) }, { 0.35, pose({ Hips = { -6, 0, 0, 0, -0.7 }, Head = { 14, 0, 0 }, R = { 1.8, 4.9, -2 }, L = { -0.4, 5.4, -2.2 } }), "out" }, { 0.9, rise(0, 0.6), "out" }, { 1.24, rise(0, 1.2) } }
	local needle: { any } = { { 0, 0, 0, 0, e = "lin" }, { 1.24, 0, 1440, 0, e = "out" } }
	for i = 0, 3 do
		local at = 1.4 + i * 0.75
		table.insert(rose, { at, stamp(i * 90, 0.3), "in" })
		table.insert(rose, { at + 0.1, stamp(i * 90, 0), "out" })
		if i < 3 then
			table.insert(rose, { at + 0.44, rise((i + 1) * 90, 0.9), "out" })
			table.insert(rose, { at + 0.62, rise((i + 1) * 90, 1.3) })
			table.insert(needle, { at + 0.1, 0, 1440 + i * 315, 0 })
			table.insert(needle, { at + 0.4, 0, 1440 + (i + 1) * 315, 0, e = "back" })
		end
	end
	table.insert(rose, { 4.2, stamp(270, 0.4) })
	table.insert(rose, { 4.6, J(pose({}), { Root = { 0, 360, 0 }, hold = { Spear = { 0, 360, 0 } } }), "back" })
	table.insert(rose, { 4.79, J(pose({}), { Root = { 0, 360, 0 }, hold = { Spear = { 0, 360, 0 } } }) })
	table.insert(rose, { 4.8, pose({}), "hold" })
	s:clip("attack4", {
		length = 4.8, hit = 1.4, keys = J(Moves.act(s, rose, HOLD), vane(needle, 4.8)), faces = { { 0, "angry" }, { 4.3, "blink" }, { 4.5, "open" } },
		cues = { { 0.3, "creak" }, { 1.4, "clank" }, { 1.8, "creak" }, { 2.15, "clank" }, { 2.55, "creak" }, { 2.9, "clank" }, { 3.3, "creak" }, { 3.65, "clank" }, { 4.4, "step" } },
	})
	-- no wind left: he hangs on his spear like a flag on a still day, and the arrow on his helm tips over
	local function lull(k: number): any
		return { Hips = { -14 - 3 * k, 0, 0, 0, -1.6 + 0.25 * k, 0.5 }, Chest = { -32 + 16 * k, 0, 4 - 8 * k }, Head = { -8 + 26 * k, 0, 6 - 12 * k }, LegL = { 50, 0, -14 }, ShinL = { -76, 0, 0 }, LegR = { 24, 0, 14 }, ShinR = { -70, 0, 0 }, R = { 1.1, 5.4 + 0.3 * k, -2.9 }, L = { -0.1, 4.7 + 0.3 * k, -3 }, hold = { Spear = { 4, 0, -3 } } }
	end
	s:clip("tired", {
		length = 2.5, fade = 0.06,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.12, pose({ Hips = { 10, 0, 0, 0, -0.1, 0.4 }, Chest = { 12, 0, 0 }, Head = { 14, 0, 0 }, L = { -3.2, 6.4, -0.4 } }), "out" }, { 0.36, lull(0), "in" }, { 0.48, lull(0.4), "out" }, { 0.6, lull(0.1) },
			{ 0.88, lull(1) }, { 1.16, lull(0) }, { 1.46, lull(1) }, { 1.76, lull(0) }, { 1.98, lull(0.4) }, { 2.24, pose({ Hips = { 4, -14, 0, 0, 0.1 }, Chest = { 6, 0, 0 }, Head = { 8, 14, 0 } }), "back" }, { 2.48, pose({}) },
		}, HOLD), { Vane = { { 0, 0, 0, 0 }, { 0.4, 0, 260, 0, e = "out" }, { 0.7, 0, 300, 24, e = "back" }, { 1.9, 0, 306, 24 }, { 2.2, 0, 360, 0, e = "back" }, { 2.49, 0, 360, 0 }, { 2.5, 0, 0, 0, e = "hold" } } }),
		faces = { { 0, "hurt" }, { 0.6, "blink" }, { 0.9, "hurt" }, { 2.1, "angry" }, { 2.4, "open" } }, cues = { { 0.34, "clank" }, { 0.7, "creak" }, { 1.46, "creak" }, { 2.2, "clank" } },
	})

	-- "Wind's from... there."
	s:clip("intro", {
		length = 3.4,
		keys = J(Moves.act(s, {
			{ 0, pose({ Head = { -24, 14, 0 }, Hips = { -4, -14, 0, 0, -0.1 }, R = { 1.2, 6, -2 }, L = { -0.6, 6.6, -2 } }) }, { 0.9, pose({ Head = { -24, 14, 0 }, Hips = { -4, -14, 0, 0, -0.1 }, R = { 1.2, 6, -2 }, L = { -0.6, 6.6, -2 } }) }, { 1.3, pose({ Head = { 24, 10, 0 }, Hips = { 4, -10, 0 } }) }, { 1.7, pose({ Head = { 10, 70, 0 } }) }, { 2, pose({ Head = { 10, 72, 0 }, L = { -3.4, 6.8, -1.6 } }) },
			{ 2.3, J(thrust, { Hips = { -4, 20, 0, 0, -0.4, -0.4 }, Head = { 4, -34, 0 }, LegL = { 26, 0, -8 }, ShinL = { -20, 0, 0 }, LegR = { -20, 0, 10 }, R = { 1.2, 7.2, -4 }, hold = { Spear = { -90, 0, 0 } } }), "back" }, { 2.95, J(thrust, { Hips = { -4, 20, 0, 0, -0.4, -0.4 }, Head = { 4, -34, 0 }, LegL = { 26, 0, -8 }, ShinL = { -20, 0, 0 }, LegR = { -20, 0, 10 }, R = { 1.2, 7.2, -4 }, hold = { Spear = { -90, 0, 0 } } }) }, { 3.4, pose({}) },
		}, HOLD), vane({ { 0, 0, 0, 0, e = "lin" }, { 0.9, 0, 180, 0, e = "in" }, { 1.5, 0, 1440, 0, e = "lin" }, { 1.72, 0, 1512, 0, e = "back" }, { 2.1, 0, 1510, 0 }, { 2.3, 0, 1440, 0, e = "back" } }, 3.4)),
		faces = { { 0, "blink" }, { 1.1, "open" }, { 2.2, "angry" }, { 3.2, "open" } }, cues = { { 0.7, "creak" }, { 1.68, "clank" }, { 2.26, "whoosh" } },
	})
	-- plants the spear and calls every wind at once
	s:clip("roar", {
		length = 2,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.4, pose({ Hips = { -16, 0, 0, 0, -0.5 }, Chest = { -20, 0, 0 }, Head = { -10, 0, 0 }, LegL = { 40, 0, -12 }, ShinL = { -54, 0, 0 }, LegR = { 30, 0, 12 }, ShinR = { -54, 0, 0 }, R = { 1.4, 5.4, -2 }, L = { -1, 5, -2 } }), "out" },
			{ 0.6, pose({ Hips = { 8, 0, 0, 0, 0.1 }, Chest = { 18, 0, 0 }, Head = { 20, 0, 0 }, LegL = { 6, 0, -14 }, LegR = { 6, 0, 14 }, R = { 3.4, 7.2, -0.6 }, L = { -4, 8, 0 } }), "in" }, { 1.5, pose({ Hips = { 10, 0, 0, 0, 0.14 }, Chest = { 20, 0, 0 }, Head = { 24, 0, 0 }, LegL = { 6, 0, -14 }, LegR = { 6, 0, 14 }, R = { 3.4, 7.3, -0.6 }, L = { -4.1, 8.2, 0 } }) }, { 2, pose({}) },
		}, HOLD), vane({ { 0, 0, 0, 0, e = "lin" }, { 0.5, 0, 360, 0, e = "in" }, { 1.5, 0, 2880, 0, e = "lin" }, { 1.95, 0, 3240, 0, e = "out" } }, 2)),
		faces = { { 0, "angry" }, { 1.8, "open" } }, cues = { { 0.55, "roar" }, { 0.6, "shake", 0.5 } },
	})
	-- the arrow is knocked loose; he catches it with one hand
	s:clip("stagger", {
		length = 1.4, fade = 0.05,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.1, pose({ Hips = { 20, 10, 6, 0, -0.3, 0.6 }, Chest = { 24, 0, 0 }, Head = { 24, 0, 10 }, LegL = { 10, 0, -10 }, LegR = { -30, 0, 10 }, ShinR = { -40, 0, 0 }, L = { -3.4, 6.4, -0.6 } }), "out" }, { 0.3, pose({ Hips = { 14, 6, 8, 0, -0.4, 0.8 }, Chest = { 14, 0, 0 }, Head = { 10, -14, 14 }, LegR = { -30, 0, 10 }, ShinR = { -36, 0, 0 } }) },
			{ 0.6, pose({ Hips = { -8, 0, -4, 0, -0.4, 0.4 }, Chest = { -10, 0, 0 }, Head = { -10, 0, -6 }, L = { -0.9, 10.2, -0.9 } }) }, { 0.76, pose({ Hips = { -4, 0, 0, 0, -0.2, 0.2 }, Head = { -8, 0, 0 }, L = { -0.4, 10.2, -1.2 } }), "in" }, { 1.05, pose({ Head = { -6, 0, 0 }, L = { -0.4, 10.1, -1.2 } }) }, { 1.4, pose({}) },
		}, HOLD), vane({ { 0, 0, 0, 0, e = "lin" }, { 0.74, 0, 1500, 0, e = "lin" }, { 0.8, 0, 1440, 0 } }, 1.4)),
		faces = { { 0, "hurt" }, { 0.8, "blink" }, { 1.05, "angry" }, { 1.3, "open" } }, cues = { { 0.76, "clank" } },
	})
	-- "Wrong way round." The arrow points behind him, he turns to look, and the tower comes down
	s:clip("fall", {
		length = 2.8, hold = true, fade = 0.08,
		keys = J(Moves.act(s, {
			{ 0, pose({}) }, { 0.14, pose({ Hips = { 16, 0, 0, 0, -0.2, 0.4 }, Chest = { 20, 0, 0 }, Head = { 20, 0, 0 }, L = { -3.4, 6.6, -0.8 } }), "out" }, { 0.5, pose({ Head = { 14, 0, 0 } }) }, { 0.9, pose({ Head = { 10, 74, 0 }, Hips = { 0, 24, 0, 0, -0.1 } }), "back" }, { 1.3, pose({ Head = { -6, 40, 0 }, Hips = { 0, 10, 0, 0, -0.2 } }) },
			{ 1.65, pose({ Hips = { -4, 0, 0, 0, -2.14, 0.2 }, Chest = { -14, 0, 0 }, Head = { -24, 0, 0 }, LegL = { 4, 0, -9 }, ShinL = { -90, 0, 0 }, FootL = { -30, 0, 0 }, LegR = { 4, 0, 9 }, ShinR = { -90, 0, 0 }, FootR = { -30, 0, 0 }, R = { 2.4, 3.6, -1.4 }, L = { -2, 2.6, -1 } }), "in" },
			{ 2.05, pose({ Hips = { 4, 0, 4, 0, -2.14, 0.2 }, Chest = { 2, 0, 0 }, Head = { -14, 0, 0 }, LegL = { -4, 0, -9 }, ShinL = { -90, 0, 0 }, FootL = { -30, 0, 0 }, LegR = { -4, 0, 9 }, ShinR = { -90, 0, 0 }, FootR = { -30, 0, 0 }, R = { 2.4, 3.6, -1.4 }, L = { -2, 2.6, -1 } }) },
			{ 2.45, pose({ Hips = { -4, 20, -84, 0.6, -3.8, 0.2 }, Chest = { -6, 0, -4 }, Head = { -20, 0, -10 }, LegL = { 30, 0, -4 }, ShinL = { -70, 0, 0 }, LegR = { 10, 0, 6 }, ShinR = { -50, 0, 0 }, R = { 4.4, 0.4, -2.6 }, L = { 3.6, 1.4, -2.7 }, hold = { Spear = { -88, 40, 0 } } }), "in" },
			{ 2.56, pose({ Hips = { -4, 20, -78, 0.6, -3.6, 0.2 }, Chest = { -6, 0, -4 }, Head = { -10, 0, -4 }, LegL = { 34, 0, -4 }, ShinL = { -70, 0, 0 }, LegR = { 14, 0, 6 }, ShinR = { -50, 0, 0 }, R = { 4.4, 0.4, -2.6 }, L = { 3.6, 2, -2.8 }, hold = { Spear = { -88, 40, 0 } } }), "out" },
			{ 2.68, pose({ Hips = { -4, 20, -84, 0.6, -3.8, 0.2 }, Chest = { -6, 0, -4 }, Head = { -20, 0, -10 }, LegL = { 30, 0, -4 }, ShinL = { -70, 0, 0 }, LegR = { 10, 0, 6 }, ShinR = { -50, 0, 0 }, R = { 4.4, 0.4, -2.6 }, L = { 3.6, 1.4, -2.7 }, hold = { Spear = { -88, 40, 0 } } }), "in" },
		}, HOLD), vane({ { 0, 0, 0, 0, e = "lin" }, { 0.55, 0, 1080, 0, e = "lin" }, { 0.8, 0, 1260, 0, e = "back" }, { 2.3, 0, 1256, 0 }, { 2.8, 0, 1290, 0, e = "out" } })),
		faces = { { 0, "hurt" }, { 0.9, "open" }, { 1.4, "blink" }, { 1.7, "hurt" } }, cues = { { 0.78, "clank" }, { 1.64, "land" }, { 2.45, "land" }, { 2.45, "shake", 0.7 } },
	})
	Moves.settle(s)

	-- ───── aura: four winds go round the battlements, a long pennant of air follows the arrow ─────
	s:aura(function(d, t, c)
		local p = c.power
		local n = if c.big then 1.35 else 1
		for i = 0, if c.low then 1 else 3 do
			local x = (t * 0.32 + i * 0.25) % 1
			d:ring(c.root * CFrame.new(0, 0.3 + 9 * x, 0) * CFrame.Angles(math.rad(5 * math.sin(t + i)), t * 2.6 + i * 1.6, 0), (3.2 - 1.2 * math.sin(math.pi * x)) * n, 0.16, if i % 2 == 0 then PALE else AIR, math.sin(math.pi * x) * 0.85 * p, 130)
		end
		d:ring(c.root * CFrame.new(0, 0.12, 0), 3.4 * n + 0.15 * math.sin(t * 2), 0.16, AIR, 0.7 * p)
		-- the arrow writes a circle in the air
		local tip = c.socket("Vane")
		c.path = c.path or {}
		table.insert(c.path, 1, tip.Position)
		if #c.path > (if c.low then 5 else 9) then
			table.remove(c.path)
		end
		for i = 1, #c.path - 1 do
			d:beam(c.path[i], c.path[i + 1], 0.24 * (1 - i / #c.path), PALE, 0.8 * (1 - i / #c.path) * p)
		end
		for i = 1, if c.low then 3 else 7 do
			local turn = t * 1.7 + i * 0.9
			local out = (2.6 + 1.1 * Ease.rand(i)) * n
			d:box(c.root * CFrame.new(math.cos(turn) * out, 1 + 8 * Ease.rand(i * 3) + 0.4 * math.sin(t * 2 + i), math.sin(turn) * out) * CFrame.Angles(0, -turn, 0), Vector3.new(0.08, 0.08, 1.3), if i % 2 == 0 then PALE else AIR, 0.7 * p)
		end
		d:light((c.root * CFrame.new(0, 7, 0)).Position, AIR, 16, 0.25 * p)
	end)
end
