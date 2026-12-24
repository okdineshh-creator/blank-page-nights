--!strict
-- Snow Fencer: a rider of the frozen lake. Braided coat, a helm with a long red tail, a short cloak on one shoulder, a rapier of clear ice.
-- Habit: draws a straight line in front of the boots, checks it, and does not let anybody cross it.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)
local Ease = Kit.Ease

local ICE, PALE = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE")

return function(s: Kit.Builder)
	s:palette({
		skin = "DDBBAA", shade = "94706C", navy = "27345A", navyDeep = "171E36", fur = "A7AFC0", furDeep = "6F788E", silver = "A9AFC0", breeches = "B9BDC9",
		ice = "A5D8EC", hair = "D9CDB4", eye = "5FAFD8", glow = "BFF0FF", leather = "2B2733", wine = "7A2840", wineDeep = "4A1626", gold = "C99A4A", ink = "17131C",
	})
	s.info.height, s.info.radius = 5.7, 1.5

	s:bone("Hips", "Root", { 0, 2.42, 0 })
	s:bone("Chest", "Hips", { 0, 0.58, 0 })
	s:bone("Neck", "Chest", { 0, 0.98, 0 })
	s:bone("Head", "Neck", { 0, 0.1, -0.04 })

	-- a tight coat with five silver braids, a sash, a fur collar
	s:ball("Hips", { 0.88, 0.66, 0.72 }, { 0, 0.04, 0 }, "breeches")
	s:ball("Chest", { 0.86, 0.9, 0.7 }, { 0, -0.02, 0 }, "navy")
	s:ball("Chest", { 1.12, 1.16, 0.8 }, { 0, 0.44, 0 }, "navy")
	for i = 0, 4 do
		local w = 0.44 + 0.09 * i - (if i == 4 then 0.06 else 0)
		s:mirror(function(side)
			s:tube("Chest", { { 0, -0.12 + i * 0.2, -0.38 - i * 0.012 }, { side * w * 0.6, -0.04 + i * 0.2, -0.36 }, { side * w, -0.08 + i * 0.2, -0.2 } }, 0.07, 0.05, "silver", { mat = "metal", d = if i % 2 == 0 then 2 else 3 })
		end)
		s:ball("Chest", { 0.1, 0.1, 0.08 }, { 0, -0.12 + i * 0.2, -0.42 - i * 0.012 }, "silver", { mat = "metal", d = 3 })
	end
	s:cyl("Hips", 0.92, 0.2, { 0, 0.3, 0 }, "wine")
	s:tri("Hips", { -0.42, 0.26, -0.18 }, { -0.3, 0.26, -0.36 }, { -0.56, -0.62, -0.3 }, 0.08, "wine", { d = 2 })
	s:cyl("Chest", 0.76, 0.22, { 0, 0.94, 0 }, "furDeep")
	
	-- coat tails: two at the back, one on each side
	for i, a in { 150, -150, 78, -78 } do
		local r = math.rad(a)
		local tail = s:chain("Tail" .. i, "Hips", 2, { math.sin(r) * 0.4, 0.22, -math.cos(r) * 0.34 }, { 0, -0.68, 0 }, { 9, -a, 0 })
		s:box(tail[1], { 0.5, 0.74, 0.07 }, { 0, -0.34, 0 }, "navy", { d = if i > 2 then 2 else 1 })
		s:tri(tail[2], { -0.25, 0.03, 0 }, { 0.25, 0.03, 0 }, { if a > 0 then 0.2 else -0.2, -0.66, 0 }, 0.07, "navyDeep", { d = if i > 2 then 2 else 1 })
		s:sway(tail, { stiff = 44, damp = 6, lift = 60, wind = 5 })
	end

	-- the short cloak hangs from the left shoulder only
	local cloak = s:chain("Cloak", "Chest", 3, { -0.56, 0.9, 0.16 }, { 0, -0.72, 0 }, { 8, 58, 0 })
	for i = 1, 3 do
		-- each piece is bent round her like real cloth
		local wide = 0.4 + i * 0.05
		s:box(cloak[i], { wide, 0.8, 0.08 }, { 0, -0.36, 0.16 }, "navyDeep")
		s:mirror(function(side)
			s:box(cloak[i], { wide, 0.8, 0.08 }, { side * wide * 0.8, -0.36, 0.06 }, if side < 0 then "navy" else "navyDeep", { rot = { 0, side * -32, 0 } })
		end)
	end
	s:curve(cloak[3], { { -0.6, -0.76, -0.06, 0.15 }, { -0.26, -0.78, 0.15, 0.18 }, { 0.26, -0.78, 0.15, 0.18 }, { 0.6, -0.76, -0.06, 0.15 } }, 7, "fur")
	s:curve(cloak[1], { { -0.6, 0.06, -0.16, 0.2 }, { 0, 0.1, 0.12, 0.26 }, { 0.6, 0.06, -0.16, 0.2 } }, 5, "fur")
	s:sway(cloak, { stiff = 30, damp = 4.6, lift = 60, wind = 8 })
	s:ball("Chest", { 0.62, 0.3, 0.66 }, { -0.56, 0.9, 0.02 }, "fur")

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 0.6, 0.74, 0 }, { 0, 0, side * 10 })
		s:ball("Arm" .. L, { 0.44, 0.44, 0.48 }, { side * 0.02, 0, 0 }, "navy")
		s:ball("Arm" .. L, { 0.62, 0.3, 0.64 }, { side * 0.06, 0.2, 0 }, "silver", { mat = "metal", rot = { 0, 0, side * -14 } })
		s:tri("Arm" .. L, { side * 0.2, 0.26, -0.28 }, { side * 0.2, 0.26, 0.28 }, { side * 0.5, -0.24, 0 }, 0.08, "silver", { mat = "metal", d = 2 })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.8, 0 } }, 0.34, 0.28, "navy")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.8, 0 }, { 20, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.27, 0.25, "navy")
		s:cone("Fore" .. L, 0.25, 0.6, { 0, -0.62, 0 }, "leather")
		s:cyl("Fore" .. L, 0.5, 0.09, { 0, -0.6, 0 }, "silver", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.76, 0 })
		s:ball("Hand" .. L, { 0.25, 0.32, 0.27 }, { 0, 0, 0 }, "leather")
		-- white breeches in very high boots
		s:bone("Leg" .. L, "Hips", { side * 0.24, 0, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -1.06, 0 } }, 0.44, 0.33, "breeches")
		s:bone("Shin" .. L, "Leg" .. L, { 0, -1.06, 0 })
		s:cone("Shin" .. L, 0.26, 0.5, { 0, 0.14, -0.02 }, "leather", { rot = { 180, 0, 0 } })
		s:tri("Shin" .. L, { -0.2, 0.12, -0.18 }, { 0.2, 0.12, -0.18 }, { 0, 0.42, -0.2 }, 0.08, "leather", { d = 2 })
		s:tube("Shin" .. L, { { 0, 0, 0 }, { 0, -1.06, 0.03 } }, 0.34, 0.25, "leather")
		s:bone("Foot" .. L, "Shin" .. L, { 0, -1.08, 0 })
		s:ball("Foot" .. L, { 0.28, 0.34, 0.38 }, { 0, -0.02, 0 }, "leather")
		s:wedge("Foot" .. L, { 0.26, 0.24, 0.62 }, { 0, -0.15, -0.32 }, "leather")
		s:box("Foot" .. L, { 0.27, 0.05, 0.76 }, { 0, -0.26, -0.22 }, "silver", { mat = "metal", d = 2 })
	end)

	-- head: a narrow calm face and pale hair
	s:cyl("Neck", 0.3, 0.4, { 0, 0.02, 0 }, "shade", { d = 2 })
	Human.head(s, 0.92, { skin = "skin", shade = "shade", eye = "eye", brow = "hair", jaw = 0.84, tilt = 8, open = 1.1, on = "full" })
	s:ball("Head", { 0.8, 0.7, 0.72 }, { 0, 0.6, 0.12 }, "hair")
	s:mirror(function(side)
		s:tri("Head", { side * 0.3, 0.8, -0.3 }, { side * 0.44, 0.8, -0.08 }, { side * 0.42, 0.12, -0.16 }, 0.08, "hair", { line = false })
	end)
	s:tri("Head", { -0.36, 0.79, -0.34 }, { -0.04, 0.79, -0.42 }, { -0.38, 0.5, -0.38 }, 0.06, "hair", { line = false })
	-- a cuirassier's helm: fur round the brow, a comb, and a long tail of red horsehair
	s:ball("Head", { 0.96, 0.8, 1.06 }, { 0, 0.84, 0.06 }, "silver", { mat = "metal" })
	s:cyl("Head", 1.04, 0.2, { 0, 0.86, 0.05 }, "furDeep", { rot = { -5, 0, 0 } })
	s:tri("Head", { -0.18, 1.06, -0.46 }, { 0.18, 1.06, -0.46 }, { 0, 0.66, -0.52 }, 0.08, "silver", { mat = "metal" })
	s:ball("Head", { 0.11, 0.11, 0.08 }, { 0, 0.98, -0.52 }, "glow", { mat = "neon", d = 2 })
	s:tri("Head", { 0, 1.08, -0.42 }, { 0, 1.1, 0.56 }, { 0, 1.62, 0.36 }, 0.09, "gold", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Head", { side * 0.47, 0.82, -0.2 }, { side * 0.47, 0.82, 0.1 }, { side * 0.4, 0.22, -0.18 }, 0.07, "silver", { mat = "metal", d = 2 })
	end)
	local tail = s:chain("Plume", "Head", 5, { 0, 1.5, 0.34 }, { 0, -0.52, 0 }, { -62, 0, 0 })
	for i, name in tail do
		s:ball(name, { 0.3 + (if i == 3 then 0.06 else 0) - (if i == 5 then 0.12 else 0), 0.68, 0.24 }, { 0, -0.26, 0 }, if i < 5 then "wine" else "wineDeep", { d = if i == 5 then 2 else 1 })
	end
	s:sway(tail, { stiff = 22, damp = 3.6, lift = 70, wind = 10 })
	s:mask("Head", { 0.78, 0.92, 0.5 }, { 0, 0.44, -0.24 }, { glow = "glow", drop = 0 })

	-- the rapier: a guard like a snow crystal and a long clear blade
	s:bone("Blade", "HandR", { 0, 0, 0 })
	s:cyl("Blade", 0.12, 0.52, { 0, 0, 0 }, "wine")
	s:ball("Blade", { 0.18, 0.18, 0.18 }, { 0, -0.3, 0 }, "silver", { mat = "metal" })
	for i = 0, 2 do
		s:box("Blade", { 0.7, 0.06, 0.08 }, { 0, 0.32, 0 }, "silver", { mat = "metal", rot = { 0, i * 60, 0 }, d = if i == 0 then 1 else 2 })
	end
	for i = 0, 5 do
		local r = math.rad(i * 60)
		s:box("Blade", { 0.16, 0.05, 0.16 }, { math.cos(r) * 0.31, 0.32, math.sin(r) * 0.31 }, "ice", { mat = "ice", rot = { 0, 45 - i * 60, 0 }, d = 3 })
	end
	s:cone("Blade", 0.1, 3.7, { 0, 0.36, 0 }, "ice", { mat = "ice" })
	s:box("Blade", { 0.05, 2.7, 0.05 }, { 0, 1.8, 0 }, "glow", { mat = "neon" })
	s:trail("Blade", { 0, 1.2, 0 }, { 0, 4.0, 0 }, "BFF0FF")
	s:socket("Hand", "Blade", { 0, 4.0, 0 })
	s:socket("Mouth", "Head", { 0, 0.2, -0.5 })

	-- ───── clips ─────
	local J = Moves.join
	local HOLD = { Blade = { -84, 0, 0 } }
	local stance = {
		Hips = { -2, 38, 0, 0, -0.22 }, Chest = { 0, 20, 0 }, Head = { 0, -54, 0 }, LegR = { 34, -10, 6 }, ShinR = { -40, 0, 0 }, LegL = { -20, 20, -10 }, ShinL = { -30, 0, 0 }, FootL = { 20, 0, 0 },
		R = { 0.5, 3.3, -1.55 }, L = { -0.36, 2.72, 0.9 },
	}
	local function pose(change: any): any
		return J(stance, change)
	end
	local salute = pose({ Hips = { 0, 16, 0 }, Chest = { 2, 8, 0 }, Head = { 0, -22, 0 }, LegR = { 4, 0, 3 }, ShinR = { -4, 0, 0 }, LegL = { -4, 0, -3 }, ShinL = { -4, 0, 0 }, FootL = { 0, 0, 0 }, R = { 0.34, 3.5, -0.86 }, hold = { Blade = { 0, 0, 0 } } })
	s:clip("idle", {
		length = 6.4, loop = true,
		waves = { { "Hips", "y", 0.05, 0.8 }, { "Chest", "rx", 1.2, 1.6, 0.2 } },
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 1.8, pose({}) },
			-- the line
			{ 2.2, pose({ Hips = { -16, 26, 0, 0, -0.4 }, Head = { -8, -40, 0 }, R = { 1.3, 2.4, -1.3 }, hold = { Blade = { -132, -24, 0 } } }) }, { 2.85, pose({ Hips = { -16, 40, 0, 0, -0.4 }, Head = { -10, -44, 0 }, R = { -0.1, 2.4, -1.6 }, hold = { Blade = { -132, 26, 0 } } }), "smooth" },
			{ 3.3, pose({ Hips = { 2, 38, 0, 0, -0.1, 0.4 }, Head = { -14, -50, 8 }, hold = { Blade = { -120, 10, 0 } } }) }, { 4, pose({ Hips = { 2, 38, 0, 0, -0.1, 0.4 }, Head = { -14, -50, -6 }, hold = { Blade = { -120, 10, 0 } } }) },
			{ 4.4, salute, "back" }, { 5, salute }, { 5.4, pose({}), "back" },
		}, HOLD),
		faces = { { 0, "open" }, { 4.5, "blink" }, { 4.9, "open" } }, cues = { { 2.24, "whoosh" }, { 5.3, "step" } },
	})
	-- short quick steps, sword arm trailing low
	Moves.walk(s, {
		time = 0.42, stride = 46, bob = 0.12, arms = 30, lean = 16, sway = 3,
		keys = J(Moves.act(s, { { 0, { R = { 1.24, 2.5, 0.7 } } } }, { Blade = { 116, 0, -8 } }), {
			Hips = { { 0, 0, 0, 0, y = -0.16 } },
			ShinL = { { 0, -14, 0, 0 }, { 0.105, -8, 0, 0 }, { 0.21, -30, 0, 0 }, { 0.315, -100, 0, 0 } }, ShinR = { { 0, -30, 0, 0 }, { 0.105, -100, 0, 0 }, { 0.21, -14, 0, 0 }, { 0.315, -8, 0, 0 } },
		}),
	})
	-- Long Lunge: salute, coil, and then all of her in one straight line
	local coil = pose({ Hips = { 2, 60, 0, 0, -0.62, 0.62 }, Chest = { 4, 22, 0 }, Head = { 0, -78, 0 }, LegR = { 44, 0, 4 }, ShinR = { -58, 0, 0 }, LegL = { 6, 20, -16 }, ShinL = { -74, 0, 0 }, FootL = { 10, 0, 0 }, R = { 0.9, 3.9, 0.8 }, L = { -0.4, 3.3, -1.5 }, hold = { Blade = { -90, 0, 0 } } })
	local lunge = pose({ Hips = { -10, 52, 0, 0, -1.2, -2.3 }, Chest = { -6, 24, 0 }, Head = { 10, -72, 0 }, LegR = { 88, -30, 10 }, ShinR = { -78, 0, 0 }, FootR = { 0, 0, 0 }, LegL = { -48, 30, -16 }, ShinL = { -6, 0, 0 }, FootL = { 30, 0, 0 }, R = { 0.16, 2.75, -4.2 }, L = { -0.7, 2.7, -0.4 }, hold = { Blade = { -90, 0, 0 } } })
	s:clip("attack", {
		length = 1.75, hit = 0.85,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.2, salute, "out" }, { 0.34, salute }, { 0.6, coil, "back" }, { 0.72, J(coil, { Hips = { 4, 64, 0, 0, -0.7, 0.8 }, R = { 0.95, 3.9, 0.95 } }) },
			{ 0.85, lunge, "in" }, { 1.05, J(lunge, { Hips = { -14, 54, 0, 0, -1.3, -3 }, R = { 0.12, 2.6, -4.95 }, L = { -0.8, 2.7, -1 } }), "out" }, { 1.25, J(lunge, { Hips = { -12, 52, 0, 0, -1.24, -2.9 }, R = { 0.2, 2.9, -4.7 }, L = { -0.8, 2.7, -1 }, hold = { Blade = { -70, 0, 0 } } }) }, { 1.75, pose({}), "back" },
		}, HOLD),
		faces = { { 0, "angry" }, { 1.5, "open" } }, cues = { { 0.18, "ring" }, { 0.8, "whoosh" }, { 0.86, "step" } },
	})
	Moves.hits(s, { low = 1.8, fall = "spin", grip = Moves.grip(s, stance, HOLD), down = { Blade = { { 0, 0, 0, 0 }, { 0.6, -80, 0, 30, e = "in" } } } })
	-- slides in from far away with the point in front and stops on the line
	s:clip("spawn", {
		length = 1.1, fade = 0,
		keys = Moves.act(s, {
			{ 0, J(lunge, { Root = { 0, 0, 0, 0, 0, 17 } }) }, { 0.55, J(lunge, { Root = { 0, 0, 0, 0, 0, 1.6 } }), "out" }, { 0.8, J(coil, { Root = { 0, 0, 0 } }), "out" }, { 1.1, pose({ Root = { 0, 0, 0 } }) },
		}, HOLD),
		faces = { { 0, "angry" }, { 0.9, "open" } }, cues = { { 0.02, "whoosh" }, { 0.6, "step" } },
	})
	-- a salute to the left, a salute to the right, a small bow
	s:clip("cheer", {
		length = 2.4,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.3, salute, "back" }, { 0.7, J(salute, { R = { 1.5, 3.4, -0.7 }, hold = { Blade = { -20, 0, -60 } } }), "out" }, { 1, salute }, { 1.35, J(salute, { R = { -0.5, 3.6, -0.9 }, hold = { Blade = { -20, 0, 60 } } }), "out" }, { 1.6, J(salute, { R = { 1.3, 2.6, -0.3 }, Chest = { -26, 8, 0 }, Head = { -18, -22, 0 }, hold = { Blade = { -150, 0, -20 } } }) }, { 2, J(salute, { R = { 1.3, 2.6, -0.3 }, Chest = { -26, 8, 0 }, Head = { -18, -22, 0 }, hold = { Blade = { -150, 0, -20 } } }) }, { 2.4, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 1.6, "happy" }, { 2.2, "open" } }, cues = { { 0.6, "whoosh" }, { 1.25, "whoosh" } },
	})
	Moves.settle(s)

	-- ───── aura: breath that freezes, snow that falls slowly, and the line on the floor ─────
	s:aura(function(d, t, c)
		local p = c.power
		local breath = (t % 2.6) / 1.1
		if breath < 1 then
			local mouth = c.socket("Mouth")
			for i = 1, if c.low then 1 else 3 do
				d:ball(mouth * CFrame.new(0.16 * (i - 2) * breath, 0.3 * breath - 0.06, -0.5 - breath * (0.4 + 0.3 * i)), 0.04 + 0.24 * breath, PALE, 0.34 * (1 - breath) * p, "smooth")
			end
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0), 1.75, 0.09, ICE, 0.7 * p)
		d:beam((c.root * CFrame.new(-1.5, 0.1, -2)).Position, (c.root * CFrame.new(1.5, 0.1, -2)).Position, 0.05, PALE, (0.65 + 0.25 * math.sin(t * 2)) * p)
		for i = 1, if c.low then 3 else 8 do
			local x = (t * (0.22 + 0.12 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
			local turn = i * 2.4 + t * 0.5
			local out = 0.9 + 1.2 * Ease.rand(i * 7)
			local size = 0.13 * math.sin(math.pi * x)
			d:box(c.root * CFrame.new(math.cos(turn) * out, 5.6 * (1 - x), math.sin(turn) * out) * CFrame.Angles(t + i, t * 1.3, 0), Vector3.new(size, size, 0.03), PALE, 0.9 * p)
		end
	end)
end
