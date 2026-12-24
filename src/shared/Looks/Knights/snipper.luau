--!strict
-- Snipper: a knight who is a pair of scissors. His legs are the blades, his shoulders are the finger loops.
-- Habit: snips the air twice, then grins at what he cut.
local Kit = require(script.Parent.Parent.Parent.Kit)
local Moves = require(script.Parent.Parts.moves)

local PAPER, RED, TEAL = Color3.fromHex("FFF1D0"), Color3.fromHex("D8363F"), Color3.fromHex("2FA39A")

return function(s: Kit.Builder)
	s:palette({
		skin = "F6D2B0", steel = "C9D6DD", edge = "FFFFFF", red = "D8363F", redDeep = "8E1F33", teal = "23857F", tealDeep = "15504F",
		gold = "E2B04A", paper = "FFF1D0", paperDeep = "D9BE8C", hair = "2A2440", glow = "FFE9A8", eye = "E0912A", cheek = "F0937C",
	})
	s.info.height = 5.6

	s:bone("Hips", "Root", { 0, 2.06, 0 })
	s:bone("Chest", "Hips", { 0, 0.62, 0 })
	s:bone("Neck", "Chest", { 0, 0.86, 0 })
	s:bone("Head", "Neck", { 0, 0.08, -0.04 })

	-- the rivet that holds him together
	s:cyl("Hips", 0.74, 0.62, { 0, 0, 0 }, "gold", { mat = "metal", rot = { 90, 0, 0 } })
	s:cyl("Hips", 0.46, 0.72, { 0, 0, 0 }, "redDeep", { rot = { 90, 0, 0 } })
	s:box("Hips", { 0.4, 0.09, 0.76 }, { 0, 0, 0 }, "gold", { mat = "metal", rot = { 0, 0, 35 }, d = 2 })

	s:mirror(function(side, L)
		-- blade legs: wide at the rivet, a point on the floor
		s:bone("Leg" .. L, "Hips", { side * 0.12, 0, side * 0.09 }, { 0, 0, side * 13 })
		local leg = "Leg" .. L
		s:tri(leg, { side * -0.26, 0.24, 0 }, { side * 0.5, 0.1, 0 }, { side * 0.02, -2.06, 0 }, 0.15, "steel", { mat = "metal" })
		s:tri(leg, { side * 0.5, 0.1, 0 }, { side * 0.42, -0.9, 0 }, { side * 0.02, -2.06, 0 }, 0.15, "steel", { mat = "metal" })
		s:tri(leg, { side * -0.26, 0.24, 0 }, { side * -0.04, 0.2, 0 }, { side * 0.02, -2.04, 0 }, 0.2, "edge", { mat = "metal", d = 2 })
		s:box(leg, { 0.05, 1.6, 0.17 }, { side * -0.14, -0.72, 0 }, "glow", { mat = "neon", rot = { 0, 0, side * 7 } })
		s:tri(leg, { side * 0.36, 0, 0 }, { side * 0.44, -0.62, 0 }, { side * 0.2, -0.3, 0 }, 0.2, "red", { d = 2 })
		s:bone("Foot" .. L, leg, { side * 0.02, -2.0, 0 })
		s:ball("Foot" .. L, { 0.24, 0.24, 0.24 }, { 0, 0.02, 0 }, "gold", { mat = "metal", d = 2 })

		-- handles run up from the rivet and end in big loops
		s:bone("Handle" .. L, "Hips", { 0, 0, side * -0.09 })
		local handle = "Handle" .. L
		s:curve(handle, { { side * 0.05, 0.1, 0, 0.42 }, { side * 0.36, 0.6, 0.02, 0.36 }, { side * 0.74, 0.98, 0.02, 0.34 } }, 3, "red")
		local ring = {}
		for i = 0, 8 do
			local a = math.rad(i * 45 - 125)
			ring[i + 1] = { side * 1.12 + math.cos(a) * 0.55 * side, 1.4 + math.sin(a) * 0.6, 0, 0.29 }
		end
		s:curve(handle, ring, 8, "red")
		s:bone("Arm" .. L, handle, { side * 1.12, 1.36, 0 }, { if side > 0 then 12 else -6, 0, side * 16 })
		s:ball("Arm" .. L, { 0.7, 0.72, 0.7 }, { 0, 0, 0 }, "teal")
		s:tube("Arm" .. L, { { 0, 0, 0 }, { side * 0.04, -0.62, 0 } }, 0.44, 0.38, "paper")
		s:bone("Fore" .. L, "Arm" .. L, { side * 0.04, -0.62, 0 }, { 40, 0, 0 })
		s:tube("Fore" .. L, { { 0, 0, 0 }, { 0, -0.5, 0 } }, 0.38, 0.42, "paper")
		-- pointed paper cuffs
		s:cone("Fore" .. L, 0.36, 0.7, { 0, -0.56, 0 }, "teal")
		s:cyl("Fore" .. L, 0.76, 0.08, { 0, -0.55, 0 }, "gold", { mat = "metal", d = 2 })
		s:bone("Hand" .. L, "Fore" .. L, { 0, -0.74, 0 })
		s:ball("Hand" .. L, { 0.44, 0.46, 0.44 }, { 0, 0, 0 }, "redDeep")
		s:ball("Hand" .. L, { 0.16, 0.3, 0.16 }, { side * -0.2, 0.04, -0.12 }, "redDeep", { rot = { 20, 0, side * 30 }, d = 3 })
	end)

	-- a folded waistcoat over a small body
	s:ball("Chest", { 1.24, 1.5, 1.0 }, { 0, 0.16, 0 }, "teal")
	s:tri("Chest", { -0.56, 0.72, -0.42 }, { 0.02, 0.5, -0.56 }, { -0.02, -0.5, -0.5 }, 0.08, "paper")
	s:tri("Chest", { 0.56, 0.72, -0.42 }, { -0.02, 0.5, -0.56 }, { 0.02, -0.5, -0.5 }, 0.08, "paper", { d = 1 })
	s:tri("Chest", { -0.24, 0.8, -0.5 }, { 0.24, 0.8, -0.5 }, { 0, 0.36, -0.64 }, 0.1, "red", { d = 2 })
	-- two paper coat tails
	s:mirror(function(side, L)
		local tail = s:chain("Tail" .. L, "Chest", 2, { side * 0.3, -0.36, 0.36 }, { side * 0.06, -0.66, 0 }, { -20, 0, side * 8 })
		s:tri(tail[1], { side * -0.26, 0.06, 0 }, { side * 0.34, 0.06, 0 }, { side * 0.34, -0.68, 0 }, 0.06, "teal")
		s:tri(tail[1], { side * -0.26, 0.06, 0 }, { side * 0.34, -0.68, 0 }, { side * -0.12, -0.68, 0 }, 0.06, "tealDeep", { d = 2 })
		s:tri(tail[2], { side * -0.18, 0, 0 }, { side * 0.28, 0, 0 }, { side * 0.2, -0.8, 0 }, 0.06, "teal", { d = 2 })
		s:sway(tail, { stiff = 70, damp = 6, lift = 60, wind = 8 })
	end)
	s:cyl("Neck", 0.9, 0.2, { 0, -0.02, 0 }, "paper", { d = 2 })

	-- head: spiky hair, a wild grin
	s:ball("Head", { 1.64, 1.54, 1.5 }, { 0, 0.72, 0 }, "skin")
	s:ball("Head", { 1.74, 1.3, 1.46 }, { 0, 0.98, 0.2 }, "hair")
	s:ball("Head", { 1.5, 1.0, 0.8 }, { 0, 0.62, 0.5 }, "hair", { d = 2 })
	s:mirror(function(side)
		s:cone("Head", 0.34, 0.95, { side * 0.6, 0.72, 0.2 }, "hair", { rot = { 0, 0, side * -112 } })
		s:cone("Head", 0.32, 0.9, { side * 0.5, 0.42, 0.42 }, "hair", { rot = { 24, 0, side * -128 }, d = 2 })
		s:tri("Head", { side * 0.2, 1.24, -0.7 }, { side * 0.62, 1.24, -0.56 }, { side * 0.36, 0.95, -0.7 }, 0.08, "hair", { shadow = false, d = 2 })
		s:ball("Head", { 0.28, 0.14, 0.08 }, { side * 0.54, 0.38, -0.6 }, "cheek", { rot = { 0, side * -26, 0 }, d = 3, shadow = false, on = "full" })
	end)
	s:tri("Head", { -0.2, 1.26, -0.72 }, { 0.24, 1.26, -0.72 }, { 0.1, 0.92, -0.78 }, 0.08, "hair", { shadow = false })
	s:eyes("Head", { 0.34, 0.68, -0.68 }, { 0.32, 0.42 }, "eye", { brow = "hair", tilt = 10, turn = 16, on = "full" })
	s:mask("Head", { 1.52, 1.28, 0.7 }, { 0, 0.64, -0.46 }, { glow = "glow", drop = -0.06 })
	s:box("Head", { 0.5, 0.07, 0.07 }, { 0, 0.3, -0.7 }, "hair", { rot = { 0, 0, 6 }, face = "open|blink", d = 2, shadow = false, on = "full" })
	s:tri("Head", { 0.12, 0.27, -0.72 }, { 0.24, 0.29, -0.7 }, { 0.17, 0.15, -0.72 }, 0.06, "edge", { face = "open|blink", d = 3, shadow = false, on = "full" })
	s:ball("Head", { 0.66, 0.32, 0.12 }, { 0, 0.29, -0.67 }, "redDeep", { face = "angry|happy", d = 2, shadow = false, on = "full" })
	s:box("Head", { 0.52, 0.1, 0.08 }, { 0, 0.36, -0.72 }, "edge", { face = "angry|happy", d = 2, shadow = false, on = "full" })
	s:ball("Head", { 0.26, 0.22, 0.1 }, { 0, 0.28, -0.68 }, "redDeep", { face = "hurt", d = 2, shadow = false, on = "full" })

	-- folded paper hat, worn low on one side
	s:bone("Hat", "Head", { 0, 1.16, 0.04 }, { -8, 0, -9 })
	s:tri("Hat", { -1.16, 0.12, 0 }, { 1.16, 0.12, 0 }, { 0, 1.24, 0.02 }, 0.1, "paperDeep")
	s:tri("Hat", { -1.0, 0.12, -0.02 }, { 0, 0.12, -0.74 }, { 0, 1.2, 0 }, 0.08, "paper", { d = 2 })
	s:tri("Hat", { 1.0, 0.12, -0.02 }, { 0, 0.12, -0.74 }, { 0, 1.2, 0 }, 0.08, "paperDeep", { d = 2 })
	s:tri("Hat", { -1.0, 0.12, 0.02 }, { 0, 0.12, 0.78 }, { 0, 1.2, 0 }, 0.08, "paperDeep", { d = 2 })
	s:tri("Hat", { 1.0, 0.12, 0.02 }, { 0, 0.12, 0.78 }, { 0, 1.2, 0 }, 0.08, "paper", { d = 2 })
	s:mirror(function(side)
		s:box("Hat", { 1.4, 0.42, 0.09 }, { side * 0.58, 0.14, -0.46 }, "paper", { rot = { 0, side * -36, side * 4 } })
		s:box("Hat", { 1.4, 0.42, 0.09 }, { side * 0.58, 0.14, 0.46 }, "paper", { rot = { 0, side * 36, side * 4 }, d = 2 })
		-- lines of print
		s:box("Hat", { 1.1, 0.05, 0.11 }, { side * 0.58, 0.22, -0.46 }, "hair", { rot = { 0, side * -36, side * 4 }, d = 2, shadow = false })
		s:box("Hat", { 0.8, 0.05, 0.11 }, { side * 0.52, 0.1, -0.5 }, "hair", { rot = { 0, side * -36, side * 4 }, d = 3, shadow = false })
	end)
	-- a red feather cut from card
	s:bone("Feather", "Hat", { 0.78, 0.3, -0.1 }, { 0, 0, -28 })
	s:tri("Feather", { -0.16, 0, 0 }, { 0.2, 0.1, 0 }, { 0.1, 1.05, 0.1 }, 0.06, "red")
	s:sway({ "Feather" }, { stiff = 80, damp = 6, lift = 40, wind = 7 })

	s:trail("LegL", { 0, -0.3, 0 }, { 0, -2.05, 0 }, "glow")
	s:trail("LegR", { 0, -0.3, 0 }, { 0, -2.05, 0 }, "glow")
	s:socket("Hand", "Hips", { 0, -1.2, 0 })
	s:socket("Mouth", "Head", { 0, 0.3, -0.8 })
	s:socket("Top", "Head", { 0, 2.2, 0 })

	-- ───── animation ─────
	-- opening the legs opens the handles too, like real scissors
	local function snip(times: { any }): any
		local out: any = { LegL = {}, LegR = {}, HandleL = {}, HandleR = {} }
		for _, k in times do
			table.insert(out.LegL, { k[1], k[3] or 0, 0, -k[2], e = k.e })
			table.insert(out.LegR, { k[1], k[3] or 0, 0, k[2], e = k.e })
			table.insert(out.HandleL, { k[1], 0, 0, k[2] * 0.3, e = k.e })
			table.insert(out.HandleR, { k[1], 0, 0, -k[2] * 0.3, e = k.e })
		end
		return out
	end
	local idle = snip({ { 0, 0 }, { 1.9, 0 }, { 2.1, 16, e = "out" }, { 2.2, -9, e = "in" }, { 2.4, 16, e = "out" }, { 2.5, -9, e = "in" }, { 2.75, 0 } })
	idle.Hips = { { 0, 0, 0, 0 }, { 1.9, 0, 0, 0 }, { 2.1, 0, 0, 0, y = 0.5, e = "out" }, { 2.2, 0, 0, 0, y = 0.55 }, { 2.4, 0, 0, 0, y = 0.6 }, { 2.62, 0, 0, 0, y = -0.05, e = "in" }, { 2.8, 0, 0, 0 } }
	idle.Head = { { 0, 0, 0, 0 }, { 1.0, 4, 16, 0 }, { 1.6, 4, -14, 0 }, { 2.1, -20, 0, 0, e = "out" }, { 2.6, -16, 0, 0 }, { 2.9, 6, 0, 12, e = "back" }, { 3.5, 6, 0, 12 }, { 3.8, 0, 0, 0 } }
	s:clip("idle", {
		length = 4, loop = true, keys = idle,
		waves = { { "Chest", "rx", 2, 2, 0.2 }, { "ArmL", "rz", 4, 2, 0.1 }, { "ArmR", "rz", -4, 2, 0.1 }, { "Hips", "rz", 1.6, 1 }, { "Hat", "rz", 1.5, 2 } },
		faces = { { 0, "open" }, { 2.05, "angry" }, { 2.85, "happy" }, { 3.6, "open" } }, cues = { { 2.2, "snip" }, { 2.5, "snip" } },
	})
	-- runs on the points of his blades, bent forward, arms straight back
	Moves.walk(s, {
		time = 0.42, stride = 46, bob = 0.16, arms = 6, lean = 16, sway = 5,
		keys = { ArmL = { { 0, -46, 0, -26 }, { 0.21, -34, 0, -20 } }, ArmR = { { 0, -34, 0, 20 }, { 0.21, -46, 0, 26 } }, ForeL = { { 0, -16, 0, 0 } }, ForeR = { { 0, -16, 0, 0 } } },
		waves = { { "HandleL", "rz", 5, 0.21 }, { "HandleR", "rz", -5, 0.21 }, { "Hat", "rx", 5, 0.21, 0.3 } }, cue = "tick",
	})
	-- jumps, leans back in the air and cuts everything in front of him with one snip
	local cut = snip({ { 0, 0 }, { 0.2, -6, 14 }, { 0.45, 10 }, { 0.82, 48, e = "out" }, { 0.9, 50 }, { 1.0, -14, e = "in" }, { 1.12, -10 }, { 1.36, 8 }, { 1.7, 0 } })
	cut.Hips = { { 0, 0, 0, 0 }, { 0.2, -14, 0, 0, y = -0.3, e = "out" }, { 0.5, 30, 0, 0, y = 1.7, z = 0.5, e = "out" }, { 0.82, 84, 0, 0, y = 1.2, z = 0.2 }, { 1.0, 96, 0, 0, y = 0.2, z = -1.5, e = "in" }, { 1.12, 96, 0, 0, y = 0.1, z = -1.5 }, { 1.36, 40, 0, 0, y = 0.7, z = -0.8, e = "out" }, { 1.54, -8, 0, 0, y = -0.2, e = "in" }, { 1.8, 0, 0, 0 } }
	cut.Chest = { { 0, 0, 0, 0 }, { 0.2, -16, 0, 0 }, { 0.82, -34, 0, 0 }, { 1.12, -44, 0, 0 }, { 1.54, -10, 0, 0 }, { 1.8, 0, 0, 0 } }
	cut.Head = { { 0, 0, 0, 0 }, { 0.82, -34, 0, 0 }, { 1.12, -40, 0, 0 }, { 1.54, 10, 0, 0 }, { 1.8, 0, 0, 0 } }
	cut.ArmL = { { 0, 0, 0, 0 }, { 0.2, -50, 0, -10 }, { 0.5, 140, 0, -30, e = "out" }, { 0.82, 60, 0, -80 }, { 1.0, 20, 0, -50, e = "in" }, { 1.54, 30, 0, -30 }, { 1.8, 0, 0, 0 } }
	cut.ArmR = Moves.flip(cut.ArmL)
	s:clip("attack", { length = 1.8, hit = 1.0, keys = cut, faces = { { 0, "angry" }, { 1.5, "happy" } }, cues = { { 0.3, "whoosh" }, { 1.0, "snip" }, { 1.54, "tick" } } })
	Moves.hits(s, { low = 1.5, fall = "spin", hurt = { Hat = { { 0, 0, 0, 0 }, { 0.1, 10, 40, 0, y = 0.4, e = "out" }, { 0.36, 0, 0, 0, e = "fall" } } } })
	-- cuts his way in: drops point first and sticks in the floor for a moment
	s:clip("spawn", {
		length = 0.95, fade = 0,
		keys = {
			Hips = { { 0, 0, 540, 0, y = 7 }, { 0.36, 0, 0, 0, y = -0.35, e = "fall" }, { 0.44, 0, 0, 6, y = -0.35 }, { 0.52, 0, 0, -5, y = -0.35 }, { 0.6, 0, 0, 0, y = -0.35 }, { 0.72, 0, 0, 0, y = 0.4, e = "out" }, { 0.88, 0, 0, 0, e = "in" } },
			LegL = { { 0, 0, 0, 13 }, { 0.6, 0, 0, 13 }, { 0.75, 0, 0, 0, e = "back" } }, LegR = { { 0, 0, 0, -13 }, { 0.6, 0, 0, -13 }, { 0.75, 0, 0, 0, e = "back" } },
			ArmL = { { 0, 160, 0, 10 }, { 0.36, 170, 0, 0 }, { 0.6, 60, 0, -60 }, { 0.88, 0, 0, 0 } }, ArmR = { { 0, 160, 0, -10 }, { 0.36, 170, 0, 0 }, { 0.6, 60, 0, 60 }, { 0.88, 0, 0, 0 } },
		},
		faces = { { 0, "angry" }, { 0.7, "open" } }, cues = { { 0.36, "snip" } },
	})
	-- clicks his heels in the air
	local cheer = snip({ { 0, 0 }, { 0.18, 22, e = "out" }, { 0.28, -10, e = "in" }, { 0.4, 18 }, { 0.55, 0 }, { 0.7, 0 } })
	cheer.Hips = { { 0, 0, 0, 0 }, { 0.08, 0, 0, 0, y = -0.16 }, { 0.28, 0, 0, 0, y = 1.1, e = "out" }, { 0.55, 0, 0, 0, y = -0.12, e = "in" }, { 0.7, 0, 0, 0 } }
	cheer.ArmL = { { 0, 120, 0, -30 }, { 0.28, 160, 0, -40, e = "out" }, { 0.55, 110, 0, -24 } }
	cheer.ArmR = Moves.flip(cheer.ArmL)
	s:clip("cheer", { length = 0.7, loop = true, keys = cheer, waves = { { "Head", "rz", 6, 1.4 } }, faces = { { 0, "happy" } }, cues = { { 0.28, "snip" } } })
	Moves.settle(s)

	-- ───── aura: ribbons of cut paper curl around him and never touch the floor ─────
	s:aura(function(d, t, c)
		for i = 1, if d.low then 2 else 4 do
			local a = i * 1.571 + t * 1.5
			local y = 1.2 + i * 0.8 + math.sin(t * 1.3 + i) * 0.3
			local r = 1.7 + 0.2 * math.sin(t + i * 2)
			local color = if i % 3 == 0 then TEAL elseif i % 2 == 0 then RED else PAPER
			-- a curl: four little steps that turn as they go
			for k = 0, 3 do
				local b = a - k * 0.16
				local at = c.root * CFrame.new(math.cos(b) * r, y + k * 0.09, math.sin(b) * r) * CFrame.Angles(k * 0.9 + t * 3, -b, 0.3)
				d:box(at, Vector3.new(0.05, 0.2, 0.3), color, 0.95 * c.power, "smooth")
			end
		end
		d:ring(c.root * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, t * 0.8, 0), 1.7, 0.1, PAPER, 0.8 * c.power, 130)
		d:ring(c.root * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, t * 0.8 + math.pi, 0), 1.7, 0.1, PAPER, 0.8 * c.power, 130)
	end)
end
