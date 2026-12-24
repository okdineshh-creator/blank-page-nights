--!strict
-- Glacier Guard: he stood on watch so long that a glacier grew on his back, with an old banner and a lost sword frozen into it.
-- Habit: leans on the maul and falls asleep. The ice cracks, he wakes up, and looks round slowly as if it was somebody else.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)
local Human = require(script.Parent.Parts.human)
local Ease = Kit.Ease

local ICE, PALE = Color3.fromHex("6FB4CC"), Color3.fromHex("A6D0DE")

return function(s: Kit.Builder)
	s:palette({
		skin = "9FB0C0", shade = "596A80", iron = "434756", ironDeep = "262935", ice = "86BCD8", iceDeep = "3F7098", icePale = "BCDDEB", fur = "8F98AC", leather = "3A2C2C",
		bronze = "8F6638", wine = "5E2034", glow = "BFF0FF", eye = "BFF0FF", ink = "14121A", steel = "8D93A6",
	})
	s.info.height, s.info.radius = 7.4, 2.4

	s:bone("Hips", "Root", { 0, 2.72, 0 })
	s:bone("Chest", "Hips", { 0, 0.72, 0 })
	s:bone("Neck", "Chest", { 0, 1.42, -0.24 })
	s:bone("Head", "Neck", { 0, 0.04, -0.12 })

	-- a barrel of a man in black iron
	s:ball("Hips", { 1.9, 1.3, 1.5 }, { 0, 0, 0 }, "ironDeep")
	s:cyl("Hips", 1.96, 0.34, { 0, 0.42, 0 }, "leather")
	s:ball("Hips", { 0.56, 0.56, 0.26 }, { 0, 0.42, -0.96 }, "bronze", { mat = "metal" })
	s:ball("Chest", { 2.3, 1.9, 1.7 }, { 0, 0.5, 0 }, "iron", { mat = "metal" })
	s:tri("Chest", { -1.0, 1.1, -0.62 }, { 1.0, 1.1, -0.62 }, { 0, -0.3, -0.94 }, 0.24, "iron", { mat = "metal" })
	s:tri("Chest", { -0.62, 0.94, -0.82 }, { 0.62, 0.94, -0.82 }, { 0, 0.04, -1.04 }, 0.12, "bronze", { mat = "metal", d = 2 })
	s:box("Chest", { 0.14, 0.62, 0.08 }, { 0, 0.6, -1.0 }, "glow", { mat = "neon", rot = { -12, 0, 0 } })
	-- plates and icicles round the waist
	for i, a in { 0, 58, -58, 118, -118, 180 } do
		local r = math.rad(a)
		s:box("Hips", { 0.96, 1.16, 0.2 }, { math.sin(r) * 1.02, -0.42, -math.cos(r) * 0.86 }, "iron", { mat = "metal", rot = { 13, -a, 0 }, d = if i > 3 then 2 else 1 })
		for k = -1, 1 do
			s:cone("Hips", 0.12, 0.42 + 0.2 * ((i + k) % 3), { math.sin(r) * 1.16 + math.cos(r) * k * 0.28, -0.96, -math.cos(r) * 0.99 + math.sin(r) * k * 0.28 }, "icePale", { mat = "ice", rot = { 180, 0, 0 }, d = if k == 0 then 2 else 3 })
		end
	end

	-- the glacier: slabs that lean on each other, higher than his head
	local slabs: { { any } } = {
		{ 0, 1.5, 1.0, 1.7, 2.9, 0.9, 14, 0, 0, "ice" }, { -0.9, 1.3, 0.86, 1.1, 2.4, 0.8, 10, 24, 12, "iceDeep" }, { 0.96, 1.2, 0.88, 1.1, 2.0, 0.84, 12, -26, -16, "icePale" },
		{ 0.34, 2.5, 1.24, 0.8, 1.9, 0.7, 20, 8, -8, "icePale" }, { -0.5, 2.3, 1.3, 0.7, 1.6, 0.6, 18, 30, 14, "ice" }, { 0, 0.3, 1.1, 1.9, 1.3, 0.8, 4, 0, 0, "iceDeep" },
	}
	for i, g in slabs do
		s:box("Chest", { g[4], g[5], g[6] }, { g[1], g[2], g[3] }, g[10], { mat = "ice", rot = { -g[7], g[8], g[9] }, d = if i > 4 then 2 else 1 })
	end
	for i, g in { { 0.1, 2.7, 1.3, 0.44, 1.7, 16, -4 }, { -0.86, 2.3, 1.0, 0.34, 1.4, 12, 16 }, { 0.94, 2.0, 1.0, 0.36, 1.3, 14, -20 }, { 0.6, 3.1, 1.4, 0.26, 1.1, 24, -12 } } do
		s:cone("Chest", g[4], g[5], { g[1], g[2], g[3] }, if i % 2 == 0 then "ice" else "icePale", { mat = "ice", rot = { -g[6] + 20, 0, g[7] }, d = if i > 2 then 2 else 1 })
	end
	-- things the ice has kept: a sword hilt and a torn banner
	s:cyl("Chest", 0.14, 1.1, { -1.2, 3.0, 1.1 }, "leather", { rot = { 10, 0, 28 } })
	s:box("Chest", { 0.86, 0.12, 0.16 }, { -1.02, 2.62, 1.06 }, "bronze", { mat = "metal", rot = { 10, 0, 28 } })
	s:ball("Chest", { 0.26, 0.26, 0.26 }, { -1.48, 3.52, 1.18 }, "bronze", { mat = "metal", d = 2 })
	s:cyl("Chest", 0.12, 2.6, { 0.98, 3.0, 1.2 }, "leather", { rot = { 8, 0, -16 } })
	local rag = s:chain("Banner", "Chest", 3, { 1.3, 4.1, 1.36 }, { 0, -0.62, 0 }, { -40, 20, 0 })
	s:box(rag[1], { 0.07, 0.68, 0.86 }, { 0, -0.3, 0.1 }, "wine")
	s:box(rag[2], { 0.07, 0.68, 0.7 }, { 0, -0.3, 0.06 }, "wine")
	s:tri(rag[3], { 0, 0.04, -0.28 }, { 0, 0.04, 0.4 }, { 0, -0.8, -0.1 }, 0.07, "wine")
	s:sway(rag, { stiff = 40, damp = 5, lift = 40, wind = 10 })

	s:mirror(function(side, L)
		s:bone("Arm" .. L, "Chest", { side * 1.34, 0.98, -0.06 }, { 0, 0, side * 12 })
		-- shoulders under snow
		s:ball("Arm" .. L, { 1.2, 0.96, 1.24 }, { side * 0.1, 0.1, 0 }, "iron", { mat = "metal" })
		s:ball("Arm" .. L, { 1.12, 0.36, 1.1 }, { side * 0.1, 0.44, 0.04 }, "icePale", { mat = "ice", rot = { 0, 0, side * -10 } })
		s:cone("Arm" .. L, 0.26, 0.86, { side * 0.44, 0.34, 0.06 }, "ice", { mat = "ice", rot = { 0, 0, side * -34 } })
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.05, -1.06, 0 } }, 0.68, 0.56, "ironDeep")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.05, -1.06, 0 }, { 24, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.92, 0 } }, 0.6, 0.54, "ironDeep")
		s:cyl("Fore" .. L, 0.78, 0.6, { 0, -0.6, 0 }, "iron", { mat = "metal" })
		s:cyl("Fore" .. L, 0.86, 0.16, { 0, -0.34, 0 }, "fur", { d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -1.14, 0 })
		s:ball("Hand" .. L, { 0.6, 0.62, 0.6 }, { 0, 0, 0 }, "leather")
		s:bone("Leg" .. L, "Hips", { side * 0.58, -0.3, 0 })
		s:tube("Leg" .. L, { { 0, 0, 0 }, { 0, -1.3, 0 } }, 0.9, 0.74, "ironDeep")
		s:ball("Leg" .. L, { 0.8, 0.7, 0.72 }, { 0, -1.12, -0.12 }, "iron", { mat = "metal", d = 2 })
		s:cyl("Leg" .. L, 1.02, 0.24, { 0, -1.36, 0 }, "fur")
		s:bone("Foot" .. L, "Leg" .. L, { 0, -2.0, 0 })
		s:cyl("Foot" .. L, 0.86, 0.8, { 0, 0.14, 0 }, "iron", { mat = "metal" })
		s:wedge("Foot" .. L, { 0.92, 0.56, 1.3 }, { 0, -0.14, -0.32 }, "ironDeep", { mat = "metal" })
		s:cone("Foot" .. L, 0.2, 0.6, { side * 0.36, 0.1, -0.2 }, "ice", { mat = "ice", rot = { 0, 0, side * -30 }, d = 2 })
	end)
	-- the left arm has frozen into a shield
	s:box("ForeL", { 0.34, 1.7, 1.2 }, { -0.46, -0.42, 0 }, "ice", { mat = "ice", rot = { 0, 0, 6 } })
	s:box("ForeL", { 0.3, 1.1, 0.9 }, { -0.62, -0.2, -0.24 }, "icePale", { mat = "ice", rot = { 20, 0, 10 }, d = 2 })
	s:cone("ForeL", 0.24, 0.9, { -0.52, -1.1, 0.3 }, "iceDeep", { mat = "ice", rot = { 172, 0, 0 }, d = 2 })

	-- head: a frozen face under a plain old helm, beard of icicles
	s:cyl("Neck", 0.9, 0.4, { 0, 0, 0.06 }, "fur")
	Human.head(s, 1.16, { skin = "skin", shade = "shade", eye = "eye", brow = "icePale", jaw = 1.12, tilt = 5, open = 0.86, lit = true, on = "full" })
	s:ball("Head", { 1.14, 0.94, 1.2 }, { 0, 0.98, 0.06 }, "iron", { mat = "metal" })
	s:cyl("Head", 1.2, 0.16, { 0, 0.92, 0.04 }, "bronze", { mat = "metal", rot = { -4, 0, 0 } })
	s:tri("Head", { -0.14, 0.98, -0.56 }, { 0.14, 0.98, -0.56 }, { 0, 0.4, -0.64 }, 0.1, "iron", { mat = "metal" })
	s:mirror(function(side)
		s:tri("Head", { side * 0.58, 0.96, -0.26 }, { side * 0.58, 0.96, 0.2 }, { side * 0.52, 0.16, -0.3 }, 0.1, "iron", { mat = "metal" })
	end)
	s:cone("Head", 0.3, 0.9, { 0.26, 1.24, 0.14 }, "ice", { mat = "ice", rot = { 14, 0, -20 } })
	s:cone("Head", 0.2, 0.6, { -0.14, 1.3, 0.3 }, "icePale", { mat = "ice", rot = { 30, 0, 14 }, d = 2 })
	for i = -2, 2 do
		s:cone("Head", 0.17 - math.abs(i) * 0.02, 1.0 - math.abs(i) * 0.22, { i * 0.17, 0.2 + math.abs(i) * 0.05, -0.47 + math.abs(i) * 0.05 }, if i % 2 == 0 then "icePale" else "ice", { mat = "ice", rot = { 174, 0, i * 5 } })
	end
	s:curve("Head", { { -0.42, 0.3, -0.38, 0.2 }, { 0, 0.33, -0.56, 0.27 }, { 0.42, 0.3, -0.38, 0.2 } }, 5, "icePale", { mat = "ice" })
	s:mask("Head", { 0.94, 1.1, 0.56 }, { 0, 0.56, -0.32 }, { glow = "glow", drop = 0 })

	-- the maul: a block cut out of the lake, with something dark inside it
	s:bone("Maul", "HandR", { 0, 0, 0 })
	s:cyl("Maul", 0.26, 5.0, { 0, 1.0, 0 }, "leather")
	s:cyl("Maul", 0.36, 0.2, { 0, -1.4, 0 }, "bronze", { mat = "metal" })
	s:box("Maul", { 2.3, 1.4, 1.4 }, { 0, 3.5, 0 }, "ice", { mat = "ice", a = 0.82 })
	s:box("Maul", { 0.34, 1.5, 1.5 }, { -0.5, 3.5, 0 }, "iron", { mat = "metal" })
	s:box("Maul", { 0.34, 1.5, 1.5 }, { 0.5, 3.5, 0 }, "iron", { mat = "metal" })
	s:box("Maul", { 1.5, 0.2, 0.36 }, { 0.1, 3.5, 0.1 }, "ink", { rot = { 0, 0, 28 }, d = 2 })
	for i = -1, 1 do
		s:cone("Maul", 0.17, 0.62, { i * 0.8, 2.82, 0.2 * i }, "icePale", { mat = "ice", rot = { 180, 0, 0 }, d = 2 })
	end
	s:trail("Maul", { 0, 2.8, 0 }, { 0, 4.3, 0 }, "6FB4CC")
	s:socket("Hand", "Maul", { 0, 4.2, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.7 })
	s:socket("Peak", "Chest", { 0.2, 4.2, 1.6 })

	-- ───── clips ─────
	local J = Moves.join
	local HOLD = { Maul = { 180, 0, -4 } }
	local stance = { Hips = { -4, 8, 0 }, Chest = { -10, 0, 0 }, Head = { 10, -8, 0 }, LegL = { 6, 0, -6 }, LegR = { -4, 0, 7 }, R = { 1.3, 4.2, -1.9 }, L = { -1.9, 2.9, -0.8 } }
	local function pose(change: any): any
		return J(stance, change)
	end
	local lean = { Hips = { -10, 6, 0, 0, -0.1, 0.1 }, Chest = { -20, 0, 0 }, Head = { -8, 0, 0 }, R = { 0.5, 4.3, -2.1 }, L = { -0.5, 4.5, -2.1 }, hold = { Maul = { 180, 0, 0 } } }
	s:clip("idle", {
		length = 9, loop = true,
		waves = { { "Hips", "y", 0.05, 4.5 }, { "Chest", "rx", 1.6, 4.5, 0.2 }, { "ArmL", "rz", 1.6, 4.5 } },
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 1.4, pose({}) }, { 2.4, pose(lean) }, { 4.6, pose(J(lean, { Hips = { -14, 6, 4, 0, -0.2, 0.1 }, Chest = { -26, 0, 4 }, Head = { -30, 0, 10 } })) }, { 5.2, pose(J(lean, { Hips = { -18, 6, 8, 0, -0.3, 0 }, Chest = { -30, 0, 6 }, Head = { -38, 0, 14 } })), "in" },
			{ 5.34, pose(J(lean, { Hips = { 2, 6, 0, 0, 0.06, 0.2 }, Chest = { 6, 0, 0 }, Head = { 20, 0, 0 } })), "out" }, { 5.9, pose({ Head = { 6, 0, 0 } }) }, { 6.7, pose({ Head = { 4, 56, 0 } }) }, { 7.1, pose({ Head = { 4, 56, 0 } }) }, { 7.9, pose({ Head = { 4, -52, 0 } }) }, { 8.6, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 2.6, "blink" }, { 5.3, "open" } }, cues = { { 5.28, "creak" } },
	})
	-- one step, then the other, and the maul scrapes along behind
	Moves.walk(s, {
		time = 1.5, stride = 22, bob = 0.14, arms = 8, lean = 8, sway = 7,
		keys = Moves.act(s, { { 0, { R = { 1.9, 3.0, 0.8 } } } }, { Maul = { 112, 0, -8 } }),
	})
	-- Ice Slam: takes his time going up, takes no time coming down, and then the maul is stuck
	local high = { Hips = { 12, 0, 0, 0, 0.06, 0.2 }, Chest = { 18, 0, 0 }, Head = { 14, 0, 0 }, LegL = { 18, 0, -10 }, LegR = { -14, 0, 12 }, R = { 0.7, 6.3, 0.2 }, L = { -0.4, 5.7, 0.2 }, hold = { Maul = { 24, 0, 0 } } }
	local down = { Hips = { -30, 0, 0, 0, -0.5, -0.4 }, Chest = { -26, 0, 0 }, Head = { 34, 0, 0 }, LegL = { 46, 0, -14 }, LegR = { 6, 0, 16 }, R = { 0.44, 2.0, -3.0 }, L = { -0.4, 2.5, -2.4 }, hold = { Maul = { -106, 0, 0 } } }
	s:clip("attack", {
		length = 2.7, hit = 1.1,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.3, pose({ Hips = { -14, 0, 0, 0, -0.3 }, Chest = { -20, 0, 0 }, R = { 0.7, 3.4, -2.1 }, L = { -0.4, 3.0, -2 }, hold = { Maul = { 180, 0, 0 } } }) }, { 0.8, pose(high) }, { 0.97, pose(J(high, { Hips = { 18, 0, 0, 0, 0.16, 0.3 }, hold = { Maul = { 44, 0, 0 } } })) },
			{ 1.1, pose(down), "in" }, { 1.2, pose(J(down, { Hips = { -34, 0, 0, 0, -0.62, -0.5 } })), "out" }, { 1.6, pose(J(down, { Hips = { -28, 0, 0, 0, -0.44, -0.3 } })) },
			{ 1.76, pose(J(down, { Hips = { -10, 0, 0, 0, -0.3, 0.5 }, Chest = { -8, 0, 0 }, Head = { 0, 0, 0 } })), "out" }, { 1.9, pose(J(down, { Hips = { -26, 0, 0, 0, -0.44, -0.2 } })) }, { 2.06, pose(J(down, { Hips = { 6, 0, 0, 0, -0.1, 0.8 }, Chest = { 6, 0, 0 }, Head = { 10, 0, 0 }, R = { 0.6, 3.6, -1.7 }, L = { -0.4, 3.6, -1.6 }, hold = { Maul = { -60, 0, 0 } } })), "back" },
			{ 2.4, pose({ R = { 1.4, 4.0, -1.5 }, hold = { Maul = { -20, 0, -10 } } }) }, { 2.7, pose({ hold = { Maul = { 180, 0, -4 } } }) },
		}, HOLD),
		faces = { { 0, "angry" }, { 1.6, "hurt" }, { 2.2, "open" } }, cues = { { 0.2, "creak" }, { 1.0, "whoosh" }, { 1.1, "land" }, { 1.74, "creak" }, { 2.04, "clank" } },
	})
	Moves.hits(s, { low = 1.9, heavy = true, fall = "front", grip = Moves.grip(s, stance, HOLD), down = { Maul = { { 0, 0, 0, 0 }, { 0.3, 66, 0, 30 }, { 0.7, 60, 0, 30 }, { 0.95, 74, 0, 20, e = "in" } } } })
	-- a block of ice stands up and turns out to be him
	s:clip("spawn", {
		length = 1.4, fade = 0,
		keys = Moves.act(s, {
			{ 0, pose(J(lean, { Root = { 0, 0, 0, 0, -8.4 }, Head = { -40, 0, 0 } })) }, { 0.7, pose(J(lean, { Root = { 0, 0, 0 }, Head = { -40, 0, 0 } })), "out" }, { 0.86, pose(J(lean, { Root = { 0, 0, 5 }, Head = { -40, 0, 0 } })), "out" }, { 1, pose(J(lean, { Root = { 0, 0, -3 }, Head = { 10, 0, 0 } })) }, { 1.35, pose({ Root = { 0, 0, 0 } }) },
		}, HOLD),
		faces = { { 0, "blink" }, { 0.95, "open" } }, cues = { { 0.02, "creak" }, { 0.7, "land" } },
	})
	-- thumps the floor twice, and some of the ice falls off
	s:clip("cheer", {
		length = 2.6,
		keys = Moves.act(s, {
			{ 0, pose({}) }, { 0.4, pose({ R = { 1.2, 5.3, -1.9 }, Chest = { 2, 0, 0 } }), "out" }, { 0.58, pose({ Chest = { -16, 0, 0 } }), "in" }, { 1, pose({ R = { 1.2, 5.3, -1.9 }, Chest = { 2, 0, 0 } }), "out" }, { 1.18, pose({ Chest = { -16, 0, 0 } }), "in" }, { 1.6, pose({ Head = { 24, 0, 0 }, Chest = { 10, 0, 0 }, L = { -2.6, 5.4, -0.6 } }) }, { 2.1, pose({ Head = { 24, 0, 0 }, Chest = { 10, 0, 0 }, L = { -2.6, 5.4, -0.6 } }) }, { 2.6, pose({}) },
		}, HOLD),
		faces = { { 0, "open" }, { 1.4, "happy" }, { 2.4, "open" } }, cues = { { 0.58, "land" }, { 1.18, "land" } },
	})
	Moves.settle(s)

	-- ───── aura: cold air rolls down from the glacier and freezes the floor ─────
	s:aura(function(d, t, c)
		local p = c.power
		local floor = c.root * CFrame.new(0, 0.1, 0)
		d:disc(floor * CFrame.new(0, -0.03, 0), 2.5 + 0.12 * math.sin(t), ICE, 0.22 * p)
		d:ring(floor, 2.55 + 0.12 * math.sin(t), 0.1, PALE, 0.6 * p)
		for i = 1, if c.low then 1 else 3 do
			-- frost creeps out from his boots and melts again
			local x = (t * 0.2 + i / 3) % 1
			d:ring(floor, 1 + 2.4 * x, 0.34 * (1 - x) + 0.02, ICE, 0.4 * math.sin(math.pi * x) * p)
		end
		for i = 1, if c.low then 3 else 8 do
			local turn = i * 0.785 + 0.3
			local grow = 0.5 + 0.5 * math.sin(t * 0.8 + i * 2.1)
			d:cone(c.root * CFrame.new(math.cos(turn) * 2.35, 0, math.sin(turn) * 2.35) * CFrame.Angles(0, -turn, -0.3), 0.13, 0.75 * grow + 0.05, ICE, 0.8 * p)
		end
		for i = 1, if c.low then 3 else 7 do
			local x = (t * (0.2 + 0.1 * Ease.rand(i)) + Ease.rand(i * 3)) % 1
			local turn = i * 2.4 + t * 0.3
			local size = 0.16 * math.sin(math.pi * x)
			d:box(c.socket("Peak") * CFrame.new(math.cos(turn) * 1.6, 0.6 - 6 * x, math.sin(turn) * 1.6) * CFrame.Angles(t + i, t, 0), Vector3.new(size, size, 0.04), PALE, 0.9 * p)
		end
		d:light(c.socket("Peak").Position, ICE, 9, 0.18 * p)
	end)
end
